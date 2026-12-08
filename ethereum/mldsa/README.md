# ML-DSA-44 verification for EVM

On-chain verification of `SchemeMLDSA44` signatures, as specified in
[whitepaper 0018](../../whitepapers/0018_post_quantum_cryptography.md):
FIPS 204 ML-DSA-44 in pure mode, over the 32-byte VAA digest, with the context
string `wormhole_vaa`.

> [!WARNING]
> This is unaudited research code, and it is not yet used by the Core contracts.

## Contents

| Path | What |
| --- | --- |
| `src/WormholeMLDSA44Verifier.sol` | The verifier. Derived from the vendored verifier, with Wormhole's context string. |
| `src/MLDSA44KeyRegistry.sol` | Publishes public keys and stores their prepared form by commitment. |
| `src/MLDSA44Prepare.sol` | The on-chain derivation of a prepared key from a 1,312-byte public key. |
| `src/MLDSA44PreparedKey.sol` | The prepared key layout and shared constants. |
| `vendor/fireblocks/` | Third-party code, unmodified (see [Vendored code](#vendored-code)). |
| `test/WormholeMLDSA44.t.sol` | Tests against NIST, Wycheproof and Wormhole vectors. |
| `test/fixtures/` | The test vectors and the script that builds them. |

## How it works

Verifying ML-DSA needs the public key in an expanded, "prepared" form of
20,545 bytes: the key's hash `tr`, the NTT of `t1`, and the matrix `Ahat`
expanded from the key's seed. The verifier reads it from the code of a data
contract.

Guardian Sets commit to each Guardian's key as `keccak256(pk)` of the
1,312-byte key (see `GuardianSetUpgradeV2`). So that the prepared form is
always the true expansion of a committed key, the registry derives it on-chain:

1. Anyone calls `MLDSA44KeyRegistry.publish(pk)` with a 1,312-byte key.
2. The registry derives the prepared key, deploys it with CREATE2 (salted with
   the commitment), and stores its address and code hash under
   `keccak256(pk)`.
3. To verify a signature from Guardian `i` of a Guardian Set, Core takes that
   Guardian's commitment from the set and calls
   `MLDSA44KeyRegistry.verify(commitment, digest, signature)`.

Storing by commitment is an EVM implementation detail. It means:

- Publishing authorizes nothing. A key is only used when a Guardian Set commits
  to it, so the registry doesn't need to know about Guardian Sets, and anyone
  can publish.
- A key kept across Guardian Sets is published once.
- Publication still happens after the `GuardianSetUpgradeV2` that commits to the
  key, as the whitepaper's Key Publication section describes. It can also happen
  earlier, since the key's own hash is the lookup key.

## Gas

Measured with the tests here (`forge test -vv --match-test test_gas`):

| Operation | Gas |
| --- | ---: |
| `publish`, once per key | ~10.9M |
| `WormholeMLDSA44Verifier.verify` | ~1.26M |
| `MLDSA44KeyRegistry.verify` | ~1.24M–1.26M |

`publish` fits in a single transaction under the 2²⁴ (16.78M) gas cap of
EIP-7825. A full Guardian Set of 19 new keys costs about 207M gas, on each EVM
chain that verifies `SchemeMLDSA44`.

Breakdown of `publish`:

| Step | Gas |
| --- | ---: |
| Deploy the 20,545-byte prepared key | ~4.1M |
| Expand `Ahat` (16 polynomials, 80 Keccak permutations) | ~4.65M |
| Pack coefficients into words | ~0.76M |
| NTT of `t1` (4 rows) | ~0.75M |
| `tr = SHAKE256(pk, 64)` | ~0.42M |

The derivation favors being easy to check against FIPS 204 over gas: of the
4.65M for `Ahat`, only about 1M is Keccak. Roughly 2M could be saved by moving
the squeeze, rejection sampling and packing loops into assembly.

The verifier's runtime is 24,165 bytes, 411 bytes under the EIP-170 limit of
24,576. `test_codeSizes` checks this.

### A quorum of 13 signatures

Verifying a VAA from a 19-Guardian set needs 13 `SchemeMLDSA44` signatures.
Each Guardian's key is different, so no work is shared between them.

| Part | Gas |
| --- | ---: |
| 13 × `MLDSA44KeyRegistry.verify` with 13 distinct keys, in one call (measured by `test_gasQuorum13`) | 16.15M |
| Calldata: the VAA v2, ~32.5 KB, mostly 13 × 2,421-byte ML-DSA signatures, at 16 gas per byte | ~0.52M |
| Transaction base cost | 0.021M |
| VAA parsing, Core overhead, and secp256k1 verification if also required | ~0.1M–0.2M |
| **Total** | **~16.8M–16.9M** |

That is over the 16,777,216 (2²⁴) gas cap per transaction of EIP-7825, before
any integrator logic, so a VAA v2 that must be verified with `SchemeMLDSA44`
cannot be verified in a single transaction on Ethereum. The signature checks
alone leave only ~0.63M under the cap. Chains with a higher per-transaction
limit are less constrained.

## Caveats

- **A precompile would remove the gas problem, but the current draft doesn't
  fit.** An ML-DSA precompile would cost thousands of gas per signature instead
  of ~1.2M. The [EIP-8051 draft](https://github.com/ethereum/EIPs/blob/097e4a9c8648aab13c15b417dbddb2c68a1155f7/EIPS/eip-8051.md)
  verifies over a 32-byte message without FIPS 204's context-string
  formatting, so it cannot verify `SchemeMLDSA44` signatures, which use the
  `wormhole_vaa` context. Either the scheme or the EIP would have to change.
- **Until ML-DSA is required, integrators can rely on secp256k1.** While
  `SchemeMLDSA44` is only accepted on an EVM chain, VAAs still verify there
  with secp256k1 alone, and the gas cost above only applies once a chain
  requires `SchemeMLDSA44`. That leaves ordinary VAAs on that chain without
  post-quantum protection. Governance VAAs are the exception: they must reach
  quorum in every accepted scheme, so they need `SchemeMLDSA44` verification
  as soon as it is accepted on the chain.

## Safety requirements

The upstream [SAFETY.md](vendor/fireblocks/SAFETY.md) lists requirements that
any deployment must meet (section 3). This is how each is met:

| Requirement | How |
| --- | --- |
| 3.1 (1): the prepared key is exactly `prepare(pk)` | Derived on-chain from `pk`. Tests check it byte for byte against `prepare.py` for 77 keys. |
| 3.1 (2): reject degenerate keys | **Not checked on-chain.** A key is only used if Guardians committed to it in a `GuardianSetUpgradeV2`, so Guardians must vet keys before signing an upgrade. A degenerate key only weakens the Guardian who supplied it, which is no worse than that Guardian leaking its key. |
| 3.1 (3): bind the prepared key by code hash | The registry records the code hash at publication and checks it on every lookup. |
| 3.1 (4): canonical coefficients | The derivation only produces values below q. |
| 3.1 (5): `pk` is exactly 1,312 bytes | `publish` reverts otherwise. |
| 3.1 (6): `tr` is fixed at 64 bytes | Fixed by the layout. |
| 3.1 (7): EIP-3541 | The prepared key starts with `0x00`. |
| 3.2: bind external calls by code hash | The verifier and registry check the Keccak helper's code hash at construction and on every call. |
| 3.3: no test scaffolding | The general-context entry point is a test-only harness. The vendored NTT's gas markers are kept, as upstream explains. |

## Vendored code

`vendor/fireblocks/` is a byte-for-byte copy of part of
[fireblocks-labs/evm-ml-dsa-verifier](https://github.com/fireblocks-labs/evm-ml-dsa-verifier)
at commit
[`cca262b537a5ac2ee55efb427e5c61de0308e566`](https://github.com/fireblocks-labs/evm-ml-dsa-verifier/tree/cca262b537a5ac2ee55efb427e5c61de0308e566)
(2026-09-02), under the MIT license (`vendor/fireblocks/LICENSE`).

| Vendored path | Upstream path |
| --- | --- |
| `src/` | `src/` |
| `helpers/` | `helpers/` |
| `prepare/` | `prepare/` |
| `LICENSE`, `README.md` | `LICENSE`, `README.md` |
| `SAFETY.md` | `docs/SAFETY.md` |

To check the copy:

```bash
git clone https://github.com/fireblocks-labs/evm-ml-dsa-verifier /tmp/fb
git -C /tmp/fb checkout cca262b537a5ac2ee55efb427e5c61de0308e566
for d in src helpers prepare; do diff -r /tmp/fb/$d vendor/fireblocks/$d; done
diff /tmp/fb/docs/SAFETY.md vendor/fireblocks/SAFETY.md
```

`src/WormholeMLDSA44Verifier.sol` is derived from
`vendor/fireblocks/src/MLDSA44Verifier.sol`. Its header lists the changes: the
`wormhole_vaa` context in place of the empty context, and `_verify` taking the
formatted message `M'` so that tests can check other contexts. The arithmetic,
decoding and hashing all come from the vendored files.

Upstream tests the verifier with 320 tests, Z3 and Lean proofs of the
arithmetic, and a mutation campaign; those are not vendored. Its `README.md`
and `SAFETY.md` describe what is and isn't covered. Note that its
`helpers/f1600_core.hex`, the Keccak permutation, cannot be rebuilt from
anything in that repository (see `vendor/fireblocks/helpers/README.md`).

## Deployment

The contracts need solc 0.8.30 with via-IR, and an EVM with Cancun support
(the vendored code uses `mcopy`). A chain without Cancun needs a patched build.

1. Deploy `vendor/fireblocks/helpers/f1600_170.hex` as raw runtime code. Its
   code hash must be `F1600_CODEHASH` in `src/MLDSA44PreparedKey.sol`.
2. Deploy `WormholeMLDSA44Verifier(helper)`.
3. Deploy `MLDSA44KeyRegistry(verifier, helper)`.

`test/WormholeMLDSA44.t.sol` shows a raw deployment of the helper.

## Testing

```bash
cd ethereum/mldsa
forge test -vv
```

The tests use [`forge-std` from `ethereum/lib`](../lib), installed by
`make forge_dependencies` in `ethereum/`.

`test/fixtures/vectors.json` holds 253 vectors (133 valid) over 81 keys:

- NIST ACVP ML-DSA-44 pure-mode `sigVer` and `sigGen` vectors, most with
  non-empty contexts, as stored upstream.
- Google's [Wycheproof](https://github.com/C2SP/wycheproof)
  `mldsa_44_verify_test.json` (Apache License 2.0), as stored upstream,
  including keys of the wrong length that `publish` must refuse.
- Wormhole vectors from [`node/hack/mldsa44_vectors`](../../node/hack/mldsa44_vectors),
  signed with Go's `crypto/mldsa` using the `wormhole_vaa` context. They include
  signatures under other contexts that must be rejected, and one digest signed
  by 13 keys for `test_gasQuorum13`.

For each key, the fixture records the SHA-256 of the prepared key built by
the vendored `prepare.py`, which the tests compare with the registry's
deployed code.

To rebuild the fixtures:

```bash
# Wormhole vectors (needs Go 1.27 for crypto/mldsa)
cd node/hack/mldsa44_vectors
go run . > ../../../ethereum/mldsa/test/fixtures/wormhole_vectors.json

# vectors.json, from a checkout of the pinned upstream commit
cd ethereum/mldsa
python3 test/fixtures/generate.py --upstream /tmp/fb
```

## Open items

- Audit, and an independent cryptographic review.
- Integration with the Core contracts: Guardian Set storage of commitments,
  the verification policy, and VAA v2 parsing.
- Reducing `publish` gas (see [Gas](#gas)).

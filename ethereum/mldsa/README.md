# ML-DSA-44 verification for EVM

On-chain verification of `SchemeMLDSA44` signatures, as specified in [whitepaper 0018](../../whitepapers/0018_post_quantum_cryptography.md): FIPS 204 ML-DSA-44 in pure mode with the empty context string, over the 32-byte message `keccak256("vaa_digest_00000000000000000000000|" ‖ digest)`, where `digest` is the VAA digest and the prefix comes from the [Guardian Signer](../../whitepapers/0009_guardian_signer.md) whitepaper.

> [!WARNING]
> This is unaudited research code.

`MLDSA44KeyRegistry` implements Core's verifier interface, [`ISchemeVerifier`](../contracts/interfaces/ISchemeVerifier.sol), so a `SetVerificationPolicy` can name it as the `SchemeMLDSA44` verifier. It is also where Guardians read full ML-DSA-44 public keys.

## Contents

| Path                              | What                                                                                                        |
| --------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `src/MLDSA44KeyRegistry.sol`      | Publishes public keys, stores them and their prepared form by commitment, and verifies signatures for Core. |
| `src/MLDSA44Prepare.sol`          | The on-chain derivation of a prepared key from a 1,312-byte public key.                                     |
| `src/MLDSA44PreparedKey.sol`      | The prepared key layout and shared constants.                                                               |
| `vendor/fireblocks/`              | Third-party code, unmodified, including the verifier (see [Vendored code](#vendored-code)).                 |
| `src/PreVerifiedSchemeVerifier.sol` | Proof of concept: a verifier that only accepts signatures pre-verified in earlier transactions (see [Pre-verification](#pre-verification-proof-of-concept)). |
| `test/WormholeMLDSA44.t.sol`      | Tests against NIST, Wycheproof and Wormhole vectors.                                                        |
| `test/PreVerifiedMLDSA44.t.sol`   | The same vectors through `PreVerifiedSchemeVerifier`, and its gas.                                          |
| `test/fixtures/`                  | The test vectors and the script that builds them.                                                           |

## How it works

The verifier is the vendored `MLDSA44Verifier`, deployed unmodified. It verifies with the empty context string, which is what `SchemeMLDSA44` uses: the registry passes it the message `keccak256(prefix ‖ digest)`.

Verifying ML-DSA needs the public key in an expanded, "prepared" form of 20,545 bytes: the key's hash `tr`, the NTT of `t1`, and the matrix `Ahat` expanded from the key's seed. The verifier reads it from the code of a data contract.

Guardian Sets commit to each Guardian's key as `keccak256(pk)` of the 1,312-byte key (see `GuardianSetUpgradeV2`). So that the prepared form is always the true expansion of a committed key, the registry derives it on-chain:

1. Anyone calls `MLDSA44KeyRegistry.publish(pk)` with a 1,312-byte key.
2. The registry derives the prepared key and deploys it, and the key itself, as two data contracts with CREATE2 (salted with the commitment). It stores their addresses, and the prepared key's code hash, under `keccak256(pk)`.
3. To verify a signature from Guardian `i` of a Guardian Set, Core takes that Guardian's commitment from the set and calls `MLDSA44KeyRegistry.verify(commitment, digest, signature)`, the `ISchemeVerifier` interface. The registry computes `keccak256(VAA_DIGEST_PREFIX ‖ digest)` and asks the verifier whether the signature is valid for it.
4. To get Guardian `i`'s full key, a Guardian reads the commitment from Core (`getGuardianSetCommitments(index, 2)[i]`) and calls `MLDSA44KeyRegistry.publicKey(commitment)`. The registry checks the key against the commitment on every lookup, and the Guardian checks it again.

The prepared key cannot be turned back into the public key (`Ahat` is expanded from the seed `rho` with SHAKE128), so the public key is stored as well, rather than leaving Guardians to find it in the `publish` transaction's calldata, which is not contract state and is subject to history expiry.

Storing by commitment is an EVM implementation detail. It means:

- Publishing authorizes nothing. A key is only used when a Guardian Set commits to it, so the registry doesn't need to know about Guardian Sets, and anyone can publish.
- A key kept across Guardian Sets is published once.
- The whitepaper's Key Publication section describes publishing a key for a Guardian Set index, scheme and Guardian index. Looking the commitment up in Core first gives the same result. Publication can still happen after the `GuardianSetUpgradeV2` that commits to the key, and can also happen earlier, since the key's own hash is the lookup key.

## Gas

Measured with the tests here (`forge test -vv --match-test test_gas`):

| Operation                        |          Gas |
| -------------------------------- | -----------: |
| `publish`, once per key          |       ~11.2M |
| `MLDSA44Verifier.verify`         |       ~1.26M |
| `MLDSA44KeyRegistry.verify`      | ~1.24M–1.26M |

`publish` fits in a single transaction under the 2²⁴ (16.78M) gas cap of EIP-7825. A full Guardian Set of 19 new keys costs about 213M gas, on each EVM chain that verifies `SchemeMLDSA44`.

Breakdown of `publish`:

| Step                                                   |    Gas |
| ------------------------------------------------------ | -----: |
| Deploy the 20,545-byte prepared key                    |  ~4.1M |
| Deploy the 1,313-byte public key (`0x00 ‖ pk`)         | ~0.29M |
| Expand `Ahat` (16 polynomials, 80 Keccak permutations) | ~4.65M |
| Pack coefficients into words                           | ~0.76M |
| NTT of `t1` (4 rows)                                   | ~0.75M |
| `tr = SHAKE256(pk, 64)`                                | ~0.42M |

The derivation favors being easy to check against FIPS 204 over gas: of the 4.65M for `Ahat`, only about 1M is Keccak. Roughly 2M could be saved by moving the squeeze, rejection sampling and packing loops into assembly.

The verifier's runtime is 24,032 bytes, 544 bytes under the EIP-170 limit of 24,576. `test_codeSizes` checks this.

### A quorum of 13 signatures

Verifying a VAA from a 19-Guardian set needs 13 `SchemeMLDSA44` signatures. Each Guardian's key is different, so no work is shared between them.

| Part                                                                                                 |              Gas |
| ---------------------------------------------------------------------------------------------------- | ---------------: |
| 13 × `MLDSA44KeyRegistry.verify` with 13 distinct keys, in one call (measured by `test_gasQuorum13`) |           16.15M |
| Calldata: the VAA v2, ~32.5 KB, mostly 13 × 2,421-byte ML-DSA signatures, at 16 gas per byte         |           ~0.52M |
| Transaction base cost                                                                                |           0.021M |
| VAA parsing, Core overhead, and secp256k1 verification if also required                              |       ~0.1M–0.2M |
| **Total**                                                                                            | **~16.8M–16.9M** |

That is over the 16,777,216 (2²⁴) gas cap per transaction of EIP-7825, before any integrator logic, so a VAA v2 that must be verified with `SchemeMLDSA44` cannot be verified in a single transaction on Ethereum. The signature checks alone leave only ~0.62M under the cap. Chains with a higher per-transaction limit are less constrained.

### Pre-verification (proof of concept)

`PreVerifiedSchemeVerifier` splits a quorum's verification across transactions without any change to Core. It wraps another verifier (here the registry) and is named in its place in a `SetVerificationPolicy`:

1. Anyone calls `preVerify(digest, commitments, signatures)`, in as many transactions as needed. It checks each signature with the wrapped verifier and records `(commitment, digest)` for each that is valid, skips any already recorded, and reverts if any is invalid.
2. The VAA v2 then carries the 1-byte marker `0x00` in place of each `SchemeMLDSA44` signature. Core still checks guardian indices, quorum, guardian set expiry and the policy, and calls `verify` for each guardian. `verify` accepts only the marker, and only for a recorded `(commitment, digest)`; it never checks a full signature itself.

The records are the verifier's own, so a policy that names a different verifier starts with none, and records are keyed by key commitment, so they carry across guardian sets that keep a key. The VAA's digest is unchanged, since signatures are not part of the body.

Measured by `test_gasQuorum13` here (the ML-DSA-44 part, on the quorum vectors) and `testGas_Quorum13` in `forge-test/PreVerifiedSchemeVerifier.t.sol` (Core's part, with 19 Guardians and a 133-byte payload), with every account cold. Transaction figures add the base cost and the EIP-7623 calldata cost to the measured execution.

| Path, quorum of 13 of 19                                   |  VAA bytes | Transactions | Gas to verify the VAA                    |
| ---------------------------------------------------------- | ---------: | -----------: | ---------------------------------------- |
| Today: VAA v1, secp256k1                                   |      1,048 |            1 | 0.17M (0.13M in `parseAndVerifyVM`)      |
| VAA v2, 13 full `SchemeMLDSA44` signatures                 |     31,669 |            1 | ~17.3M: over the 16.78M cap              |
| VAA v2, pre-verified                                       |        222 |            3 | 9.83M + 8.46M to pre-verify, then 0.16M  |
| VAA v2, secp256k1 and pre-verified `SchemeMLDSA44` required |      1,086 |            3 | 9.83M + 8.46M to pre-verify, then 0.29M  |

- **The VAA itself costs about what it does today.** With markers, `parseAndVerifyVM` takes 0.14M against 0.13M for a VAA v1, since Core reads 13 cold storage slots through the verifier where it would run 13 `ecrecover`s. Integrators keep calling `parseAndVerifyVM` in one transaction, as now.
- **Pre-verifying costs about 7% more than verifying inline**, ~18.45M against ~17.3M in all, counting the transaction that verifies the VAA, because of the extra transactions, recording each signature (~22K) and handling the signatures twice. Each batch fits under the cap: 7 signatures take 9.83M and 6 take 8.46M, so a quorum needs two batches. An inline VAA does not fit at all.
- **Inline verification breaks down** as 16.15M for the 13 ML-DSA-44 verifications, 0.63M for Core to parse and pass on 13 full-size signatures, and ~0.5M of calldata.
- **The relayer pays for state.** Each pre-verified signature leaves a permanent record of one storage slot; Core cannot clear it, since `parseAndVerifyVM` is a `view` function and any number of integrators may verify the same VAA.

Every signature in a block has the same length, so a VAA's `SchemeMLDSA44` block is either all markers or all full signatures. Core requires signatures of at least one byte, which is why the marker is one byte and not empty.

## Caveats

- **A precompile would remove the gas problem, but the current draft doesn't fit.** An ML-DSA precompile would cost thousands of gas per signature instead of ~1.2M. The [EIP-8051 draft](https://github.com/ethereum/EIPs/blob/097e4a9c8648aab13c15b417dbddb2c68a1155f7/EIPS/eip-8051.md) takes a 32-byte message, which `SchemeMLDSA44`'s prefixed digest is, but it computes μ without pure mode's `0x00 ‖ len(ctx) ‖ ctx` formatting (even for the empty context) and with a 32-byte `tr` where FIPS 204 has 64, so it cannot verify FIPS 204 pure-mode signatures. The EIP would have to change.
- **Until ML-DSA is required, integrators can rely on secp256k1.** While `SchemeMLDSA44` is only accepted on an EVM chain, VAAs still verify there with secp256k1 alone, and the gas cost above only applies once a chain requires `SchemeMLDSA44`. That leaves ordinary VAAs on that chain without post-quantum protection. Governance VAAs also need `SchemeMLDSA44` verification once the chain's policy makes it governance-required, which can happen separately from, and before, requiring it for every VAA.
- **A broken verifier can lock governance** (see the whitepaper's Security Considerations). Once `SchemeMLDSA44` is governance-required or required on a chain, governance VAAs must reach quorum in it, so if the verifier named for it rejects valid signatures (a bug, a wrong deployment, or a broken Keccak helper), no governance VAA can pass on that chain: not the `SetVerificationPolicy` that would replace the verifier, and not a Core upgrade. While it is only accepted, a secp256k1 governance VAA can still replace a broken verifier. Before a policy names a verifier, test the deployed registry independently on the target chain: publish the current Guardian Set's keys, check `publicKey` against Core's commitments, and verify real Guardian signatures over a test digest, and this repository's vectors, through `verify`. Then confirm that real VAAs verify through Core while `SchemeMLDSA44` is only accepted, before making it governance-required.

## Safety requirements

The upstream [SAFETY.md](vendor/fireblocks/SAFETY.md) lists requirements that any deployment must meet (section 3). This is how each is met:

| Requirement                                        | How                                                                                                                                                                                                                                                                            |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 3.1 (1): the prepared key is exactly `prepare(pk)` | Derived on-chain from `pk`. Tests check it byte for byte against `prepare.py` for 77 keys.                                                                                                                                                                                     |
| 3.1 (2): reject degenerate keys                    | **Not checked on-chain.** A key is only used if Guardians committed to it in a `GuardianSetUpgradeV2`, so Guardians must vet keys before signing an upgrade. A degenerate key only weakens the Guardian who supplied it, which is no worse than that Guardian leaking its key. |
| 3.1 (3): bind the prepared key by code hash        | The registry records the code hash at publication and checks it on every lookup.                                                                                                                                                                                               |
| 3.1 (4): canonical coefficients                    | The derivation only produces values below q.                                                                                                                                                                                                                                   |
| 3.1 (5): `pk` is exactly 1,312 bytes               | `publish` reverts otherwise.                                                                                                                                                                                                                                                   |
| 3.1 (6): `tr` is fixed at 64 bytes                 | Fixed by the layout.                                                                                                                                                                                                                                                           |
| 3.1 (7): EIP-3541                                  | The prepared key starts with `0x00`.                                                                                                                                                                                                                                           |
| 3.2: bind external calls by code hash              | The verifier and registry check the Keccak helper's code hash at construction and on every call.                                                                                                                                                                               |
| 3.3: no test scaffolding                           | The vendored verifier is deployed unmodified, and nothing test-only is deployed. The vendored NTT's gas markers are kept, as upstream explains.                                                                                                                                 |

## Vendored code

`vendor/fireblocks/` is a byte-for-byte copy of part of [fireblocks-labs/evm-ml-dsa-verifier](https://github.com/fireblocks-labs/evm-ml-dsa-verifier) at commit [`cca262b537a5ac2ee55efb427e5c61de0308e566`](https://github.com/fireblocks-labs/evm-ml-dsa-verifier/tree/cca262b537a5ac2ee55efb427e5c61de0308e566) (2026-09-02), under the MIT license (`vendor/fireblocks/LICENSE`).

| Vendored path          | Upstream path          |
| ---------------------- | ---------------------- |
| `src/`                 | `src/`                 |
| `helpers/`             | `helpers/`             |
| `prepare/`             | `prepare/`             |
| `LICENSE`, `README.md` | `LICENSE`, `README.md` |
| `SAFETY.md`            | `docs/SAFETY.md`       |

To check the copy:

```bash
git clone https://github.com/fireblocks-labs/evm-ml-dsa-verifier /tmp/fb
git -C /tmp/fb checkout cca262b537a5ac2ee55efb427e5c61de0308e566
for d in src helpers prepare; do diff -r /tmp/fb/$d vendor/fireblocks/$d; done
diff /tmp/fb/docs/SAFETY.md vendor/fireblocks/SAFETY.md
```

The verifier, `vendor/fireblocks/src/MLDSA44Verifier.sol`, is deployed as is. `SchemeMLDSA44` uses the empty context string so that it could be: Wormhole's domain separation is in the signed message instead (see the whitepaper's Alternatives Considered). The code here only derives prepared keys, stores keys and computes the message.

Upstream tests the verifier with 320 tests, Z3 and Lean proofs of the arithmetic, and a mutation campaign; those are not vendored. Its `README.md` and `SAFETY.md` describe what is and isn't covered. Note that its `helpers/f1600_core.hex`, the Keccak permutation, cannot be rebuilt from anything in that repository (see `vendor/fireblocks/helpers/README.md`).

## Deployment

The contracts need solc 0.8.30 with via-IR, and an EVM with Cancun support (the vendored code uses `mcopy`). A chain without Cancun needs a patched build.

1. Deploy `vendor/fireblocks/helpers/f1600_170.hex` as raw runtime code. Its code hash must be `F1600_CODEHASH` in `src/MLDSA44PreparedKey.sol`.
2. Deploy `vendor/fireblocks/src/MLDSA44Verifier.sol` as `MLDSA44Verifier(helper)`.
3. Deploy `MLDSA44KeyRegistry(verifier, helper)`.
4. Publish the keys of the Guardian Set that commits to them, and test the registry (see [Caveats](#caveats)).
5. Name the registry as the `SchemeMLDSA44` verifier in a `SetVerificationPolicy` that accepts `SchemeMLDSA44` without making it governance-required.
6. Once real VAAs verify through Core, make `SchemeMLDSA44` governance-required with another `SetVerificationPolicy`, and later required.

`test/WormholeMLDSA44.t.sol` shows a raw deployment of the helper.

The tests import `ISchemeVerifier` from the Core contracts through the `wormhole-core/` remapping in `foundry.toml`.

## Testing

```bash
cd ethereum/mldsa
forge test -vv
```

The tests use [`forge-std` from `ethereum/lib`](../lib), installed by `make forge_dependencies` in `ethereum/`.

`test/fixtures/vectors.json` holds 253 vectors (132 valid) over 81 keys:

- NIST ACVP ML-DSA-44 pure-mode `sigVer` and `sigGen` vectors, most with non-empty contexts, as stored upstream.
- Google's [Wycheproof](https://github.com/C2SP/wycheproof) `mldsa_44_verify_test.json` (Apache License 2.0), as stored upstream, including keys of the wrong length that `publish` must refuse.
- Wormhole vectors from [`node/hack/mldsa44_vectors`](../../node/hack/mldsa44_vectors), signed with Go's `crypto/mldsa` over `keccak256(prefix ‖ digest)` with the empty context. They include signatures that must be rejected (of the digest without the prefix, with another prefix, or with a context string), and one digest signed by 13 keys for `test_gasQuorum13`. The generator uses `golang.org/x/crypto/sha3` for Keccak-256, since Go's `crypto/sha3` is SHA-3.

The vendored verifier only supports the empty context, so the tests verify the 205 vectors with an empty context and skip the 48 others, which are mostly ACVP. Every key still goes through the prepared-key check: the fixture records the SHA-256 of the prepared key built by the vendored `prepare.py`, which the tests compare with the registry's deployed code.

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
- Reducing `publish` gas (see [Gas](#gas)).
- Guardian support for reading keys from `publicKey`.

# NEAR Core

The Wormhole Core contract for NEAR. This document covers its support for VAA v2 and post-quantum signatures, as specified in [whitepaper 0018](../../../whitepapers/0018_post_quantum_cryptography.md). The post-quantum scheme on NEAR is `SchemeMLDSA65` (SchemeID 3): ML-DSA-65 in FIPS 204 pure mode with the empty context string, over `keccak256("vaa_digest_00000000000000000000000|" ‖ digest)`.

## How it works

Core verifies ML-DSA-65 itself, with the `ml_dsa_verify` host function of nearcore 2.14 (protocol 87). It supports only ML-DSA-65, which is why NEAR uses `SchemeMLDSA65` rather than `SchemeMLDSA44`.

NEAR has no scheme verifiers. A verifier would be another contract, and calls between contracts are asynchronous, which `verify_vaa` and the bridges that call it cannot wait for. So both secp256k1 and ML-DSA-65 are native, a `SetVerificationPolicy` for NEAR may accept only those two, and it must name no verifiers. ML-DSA-44 commitments in a `GuardianSetUpgradeV2` are kept, so that the guardian set index advances with every chain, but never verified.

Guardian sets refer to ML-DSA-65 keys by commitment, `keccak256(pk)`. Verification needs the full 1,952-byte keys, so anyone can publish them with `publish_public_key(scheme_id, public_key)`, attaching a deposit for their storage (about 0.02 NEAR); the excess is refunded. Keys are stored by commitment, so publishing a key authorizes nothing, and a key kept across guardian sets is published once. A signature by a guardian whose key has not been published is invalid.

A VAA v2 is valid if every required scheme, and at least one accepted scheme, reaches quorum against its guardian set. Governance VAAs must also reach quorum in every governance-required scheme. A VAA v1 is treated as a VAA v2 with only a secp256k1 block. Each ML-DSA-65 signature costs about 0.7 Tgas to verify, including reading its key, so a quorum of 13 should cost roughly 10 Tgas.

## Interface

New governance actions, through `submit_vaa`:

- `GuardianSetUpgradeV2` (action 6, chain 0 or 15)
- `SetVerificationPolicy` (action 7, chain 15)

Once a scheme other than secp256k1 is accepted, the original guardian set upgrade (action 2) is rejected.

New methods:

| Method | Description |
| --- | --- |
| `verify_vaa_with_required_schemes(vaa, additional_required_schemes)` | `verify_vaa`, also requiring quorum in the given SchemeIDs, which must be accepted |
| `publish_public_key(scheme_id, public_key)` | Publishes a hex-encoded ML-DSA-65 key; payable. Returns its commitment |
| `get_public_key(commitment)` | The published key with this commitment, or null |
| `get_verification_policy()` | The policy index, and the accepted, required and governance-required SchemeIDs |
| `get_guardian_set_index()` | The current guardian set index |
| `get_guardian_set_schemes(index)` | The SchemeIDs with keys in a guardian set |
| `get_guardian_set_size(index)` | The number of guardians in a guardian set |
| `get_guardian_set_commitments(index, scheme_id)` | A guardian set's commitments for a scheme, in guardian index order |

`verify_vaa` and `submit_vaa` accept VAA v1 and v2.

### Integrators

`verify_vaa` returns nothing of the VAA, so an integrator parses the bytes it verified itself, and accepting VAA v2 in `verify_vaa` is safe only if every integrator parses the version it verifies:

- A parser of VAA v1 must reject any other version. Otherwise it would misread a VAA v2: it would find the body inside the signature blocks, possibly in a block of a scheme that Core never verifies, and act on a body that Core did not verify.
- A parser of VAA v2 must find the body exactly as `ParsedVAA::parse` in `src/state.rs` does. Core rejects malformed signature blocks, so a correct parser finds the body Core verified; the safest is to use that parser.
- Replay protection must use the body hash, never a hash of the whole VAA. A message has many encodings: VAA v1, and VAA v2 with any set of signature blocks.

Integrators must move to a parser of VAA v1 and v2 before a scheme other than secp256k1 is required, after which Core rejects every VAA v1.

`ParsedVAA::parse` accepts versions 1 and 2. The token and NFT bridges share it with Core through symlinks, so it also builds on their near-sdk 4 and Rust 1.63. The token bridge accepts VAA v1 and v2. The NFT bridge still checks for VAA v1 itself, and accepts only that.

#### Why a parser must check the version

On EVM, `parseAndVerifyVM` returns the VAA that Core parsed, so an integrator acts on the body that Core verified. Here, the integrator acts on its own parse, and nothing makes the two agree.

A parser of VAA v1 finds the body at `6 + 66 × byte[5]`, reading byte 5 as the number of signatures. In VAA v2, byte 5 is the number of signature blocks. Core skips blocks of schemes it does not accept, which only need to be well-formed, and anyone can add or remove blocks without changing the body that Core verifies. So an attacker controls both byte 5 and the bytes at the offset a parser of VAA v1 computes.

For example, as soon as Core accepts VAA v2, and before any post-quantum rollout, an attacker can take any signed VAA and re-encode it as a VAA v2:

1. Keep its secp256k1 block of 13 signatures, which spans bytes 6 to 870.
2. Add 13 blocks of schemes 2 to 14, which this chain does not accept, so that byte 5 is 14 and a parser of VAA v1 finds the body at `6 + 66 × 14 = 930`.
3. Give the first of them, of scheme 2, one long "signature" from byte 877, with a forged body at byte 930. The other 12 can be empty.

Core verifies the secp256k1 block over the real body and succeeds. A parser of VAA v1 that does not check the version acts on the forged body instead: its emitter, sequence and payload, followed by the rest of the VAA, which payload parsers that read fixed offsets ignore. Its hash is new, so replay protection does not stop it, and the attacker can repeat it with another sequence.

A parser that rejects any version other than 1 never reads a VAA v2, and for a VAA v1 it finds the same body that Core verified. The token and NFT bridges have always checked the version.

## Building

This contract uses near-sdk 5, which needs Rust 1.95 or later: `rust-toolchain.toml` pins its own toolchain, separate from the other NEAR contracts. near-sdk 5 uses NEAR's host functions only under `cfg(near)`, which `.cargo/config.toml` sets for wasm builds, so the usual command builds the contract:

```sh
cargo build --target wasm32-unknown-unknown --release
```

A wasm build without `cfg(near)` fails to compile, rather than producing a contract with off-chain fallbacks.

## Upgrading

The new code's `migrate` reads the state written before VAA v2 and adds the scheme state, with the initial policy: accept secp256k1 and require it for governance. Once deployed, a later upgrade must change `migrate` to read the current state.

## Tests

The unit tests run nearcore's own `ml_dsa_verify`, through near-sdk's unit-testing environment:

```sh
cargo test --lib
```

The sandbox tests download a nearcore 2.14.0 sandbox. `mldsa65_on_sandbox` deploys the release wasm and rolls out ML-DSA-65. `upgrade_from_deployed_contract` deploys the contract from before VAA v2, upgrades it through governance and does the same. It needs that contract's wasm, built from `main` with its toolchain (Rust 1.63), in `OLD_WORMHOLE_WASM`:

```sh
cargo build --target wasm32-unknown-unknown --release
OLD_WORMHOLE_WASM=/path/to/old/near_wormhole.wasm cargo test --test sandbox -- --ignored
```

Every signature in the tests comes from `src/tests/fixtures.json`. [`node/hack/mldsa65_vectors`](../../../node/hack/mldsa65_vectors/main.go) generates it with Go's `crypto/mldsa`, independently of nearcore. It signs VAA bodies, mostly governance actions, with four test guardians in both schemes, and the tests assemble VAA v1 and v2 from them, since the signed digest covers only the body. To regenerate it:

```sh
cd node/hack/mldsa65_vectors
go run . > ../../../near/contracts/wormhole/src/tests/fixtures.json
```

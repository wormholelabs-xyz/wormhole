# Sui Wormhole Core Bridge Design

## State

The `State` object is created exactly once during the initialisation of the
contract. Normally, run-once functionality is implemented in the special `init`
function of a module (this code runs once, when the module is first deployed),
but this function takes no arguments, while our initialisation code does (to
ease deployment to different environments without recompiling the contract).

To allow configuring the state with arguments, it's initialised in the
`init_and_share_state` function, which also shares the state object. To ensure
this function can only be called once, it consumes a `DeployerCap` object
which in turn is created and transferred to the deployer in the `init` function.
Since `init_and_share_state` consumes this object, it won't be possible to call
it again.

## Dynamic fields

TODO: up to date notes on where and how we use dynamic fields.

## Epoch Timestamp

Sui currently does not have fine-grained timestamps, so we use
`tx_context::epoch(ctx)` in place of on-chain time in seconds.

## VAA v2 and post-quantum signatures

Version 0.3.0 implements [whitepaper 0018](../../whitepapers/0018_post_quantum_cryptography.md) with ML-DSA-65 (`SchemeMLDSA65`), verified by Sui's native `sui::mldsa::mldsa65_verify`.

### Design

- `vaa::parse_and_verify` accepts VAA v1 and v2 and applies this chain's verification policy. A VAA v1 is treated as a VAA v2 with only a secp256k1 block. Both versions have the same digest, so `consume` protects every encoding of a message.
- `vaa::parse_and_verify_with_required_schemes` also requires quorum in the integrator's schemes, for hybrid verification. These are the only functions that return a `VAA`.
- `VAA` cannot record which schemes verified it, since an upgrade cannot change its layout. So `parse_and_verify` itself requires the governance-required schemes of any VAA from the governance emitter, which covers every module's governance.
- `State` cannot get new fields either, so the verification policy, the key commitments of guardian sets from `GuardianSetUpgradeV2` and the published ML-DSA-65 keys are dynamic fields of `State`. Guardian sets from the original upgrade, or from setup, have no commitments and only secp256k1 keys.
- Sui verifies every scheme it accepts natively: a policy cannot name verifiers, since Move cannot call a package chosen at runtime. The native schemes are secp256k1 and ML-DSA-65.
- Integrators receive a verified `VAA` from Core, never bytes to parse themselves, so accepting VAA v2 changes nothing for them.

### Interface

- `update_guardian_set_v2`: `GuardianSetUpgradeV2` (action 6), for every chain (target chain 0). The secp256k1 address of each guardian is the last 20 bytes of its secp256k1 commitment, and a set without secp256k1 keys has no addresses.
- `set_verification_policy`: `SetVerificationPolicy` (action 7), for Sui (target chain 21). A policy may accept only native schemes and names no verifiers.
- `update_guardian_set` (action 2) is rejected once a scheme other than secp256k1 is accepted.
- `public_keys::publish_mldsa65_public_key`: anyone may publish a key, which is stored by its commitment, keccak256(pk). A guardian set refers to keys only by commitment, so publishing authorizes nothing, and a key kept across guardian sets is published once.
- `state::verification_policy`, `state::guardian_set_schemes`, `state::guardian_set_size`, `state::guardian_set_keys_at`, `state::has_public_key` and `state::public_key` read the new state.

### Transaction size

Sui caps each pure argument of a transaction at 16 KiB, and a VAA v2 with a quorum of 13 ML-DSA-65 signatures is about 43 KiB. Pass it in chunks of at most 16 KiB: a `MakeMoveVec<vector<u8>>` of the chunks, then a call to `0x1::vector::flatten<u8>`, whose result is the argument of `parse_and_verify`. A transaction is capped at 128 KiB.

### Upgrading

The upgrade bumps the version to `V__0_3_0`, so that only this build verifies VAAs: an earlier build would ignore the policy. `migrate` adds the initial policy, which accepts secp256k1 and requires it for governance, as before.

`sui::mldsa` is new in the Sui framework, so the package can only be built, published and upgraded against a framework that has it. `Move.lock` pins Sui `main` at `d69b1eaaf411a8323a073c2dd15689fcf94549eb`, which has it, and tests need a `sui` CLI built from that commit. Re-pin `Move.lock` (here and in `token_bridge`) to the first Sui release that includes `sui::mldsa`. `mldsa65_verify` aborts on networks where it is not enabled, initially mainnet, so governance must not accept ML-DSA-65 there until it is.

### Tests

`sources/test/pqc_tests.move` covers parsing, the policy, governance and the rollout from secp256k1 to ML-DSA-65 with 7 guardians (quorum 5). It runs the real `mldsa65_verify` on fixtures in `sources/test/pqc_fixtures.move`, which are signed with Go's `crypto/mldsa`:

```sh
cd ../../node/hack/mldsa65_vectors
go run . -sui > ../../../sui/wormhole/sources/test/pqc_fixtures.move
```

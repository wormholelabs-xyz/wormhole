# Vendored Canton Network token-standard interface DARs

CIP-0056 (Token Standard V1) interface packages consumed by `wormhole-core`
for fee payments (see the main README §4.2). These are **interface-only**
packages — small, stable (frozen at 1.0.0), and network-vetted: the
package-ids must match what participants on the Canton Network have vetted,
so each DAR comes verbatim from an official Splice release bundle and
must never be rebuilt from source (a different compiler produces different
package-ids). All three MUST come from the same bundle (damlc dedupes
transitive DALFs by package-id; mixing bundles risks conflicting copies).

Provenance: `0.6.12_splice-node.tar.gz` from
https://github.com/digital-asset/decentralized-canton-sync/releases/tag/v0.6.12
(path `splice-node/dars/` inside the bundle).

| DAR | sha256 |
| --- | --- |
| `splice-api-token-metadata-v1-1.0.0.dar` | `455eb160cb5abd4ae9918a6fbb9dad471f721adda39f0e5c76feef08d05637fc` |
| `splice-api-token-holding-v1-1.0.0.dar` | `ef75f8eb41a65810221784fdb78bb9dfac7cb22245aba14fa7cb7f69c34e0175` |
| `splice-api-token-allocation-v1-1.0.0.dar` | `c3f3b447142577ea4fa7d912ca11cd6821de7588e324e8877425932a02fccaa1` |

Splice builds them with `--target=2.1`. Our packages target LF 2.3.
A package of LF 2.3 can data-depend on lower LF 2.x versions. Token Standard V2 (CIP-0112) ships as a
parallel `-v2` interface family — adopting it is additive, not a replacement
(see README Open Questions).

NOTE: these dependencies make `wormhole-core` 0.2.0 SCU-incompatible with
0.1.0. The fee fields and arguments do the same. A participant that holds
0.1.0 rejects the upload.

## Previous `wormhole-core` releases

This directory holds no `wormhole-core` DAR.
No participant vetted a version of the current `wormhole-core` line, so `core/daml.yaml` has no `upgrades:` line.
No participant outside LocalNet vetted the DARs of 0.6.0 to 0.8.2, so this directory no longer has them.
The tag `canton/core-0.6-0.8.2-dars` (commit `1e5bf52f07`) has these DARs.

| Removed DAR | Baseline for | Source commit of `canton/core` | Main package id |
| --- | --- | --- | --- |
| `wormhole-core-0.6.0.dar` | 0.7.0 | `926e55310`, SDK 3.5.1 | `701a57c867e02d962f231bd9f0ff5186e16462a77289aa1b7aaba7fe95074c15` |
| `wormhole-core-0.7.0.dar` | 0.8.0 | `cfff39977`, SDK 3.5.1 | `7a22a1c4026b2a037b021063c4ff2bd5506be2e748aa9de8b7a6057c90c356eb` |
| `wormhole-core-0.8.0.dar` | 0.8.1 | `b1ed0c5f6`, SDK 3.5.1 | `03a65dc33bc2e08ad04318e300227e3f4dc6b983be09b650b59f2676f43a22b6` |
| `wormhole-core-0.8.1.dar` | 0.8.2 | `3e9747594`, SDK 3.5.1 | `4a214c8015945441a74dcc2a702f0652b3136e8f7488ab13d8196313c4d47d89` |
| `wormhole-core-0.8.2.dar` | 0.8.3 | `250021718`, SDK 3.5.1 | `132d32bfdba695df16b78b1c2250579d9369b13fe030d951973293f4e23b70c1` |

0.8.0 adds `guardianGovernance` as a signatory of `EmitterRegistry` (A14-3) and of `Emitter` (A14-2).
`damlc` reports these changes as the warning `upgraded-template-expression-changed`.
A 0.7.0 registry or `Emitter` cannot run under 0.8.0.
Thus 0.8.0 starts from a fresh genesis (`../A14_EMITTER_ID_UNIQUENESS.md`).

0.8.1 changes the `ReplayNode` precondition: the namespace must not be empty.
`damlc` reports this change as the warning `upgraded-template-expression-changed`.
A 0.8.0 `ReplayNode` with an empty namespace cannot run under 0.8.1.
No participant outside LocalNet vetted 0.8.0.

0.8.2 adds the `CoreState` precondition on the guardian sets, and genesis takes the guardian set index.
`damlc` reports the precondition change as the warning `upgraded-template-expression-changed`.
It reports the same warning for the `EmitterRegistry` precondition: only a compiler-generated name changed.
Each 0.8.1 `CoreState` of a LocalNet genesis or rotation satisfies the new precondition.
No participant outside LocalNet vetted 0.8.1.

0.8.3 adds `feeRecipient` (`feeCustody`) as a signatory of `CoreState`.
0.8.3 also adds preconditions to `CoreState`: the fee instrument admin is not `guardianGovernance` and not the `operator`.
`damlc` reports these changes as the warning `upgraded-template-expression-changed`.
A 0.8.2 `CoreState` cannot run under 0.8.3.
Thus 0.8.3 starts from a fresh genesis (`../A14_EMITTER_ID_UNIQUENESS.md`).
0.8.0, 0.8.1 and 0.8.2 are withdrawn: their fee registry code runs as `guardianGovernance`.
The 0.8.3 main package id is `9d546b11014d1272be6b09a0ff9f6204a3401333829531d360e20fabd1b4163d`.
A later 0.8.3 build replaces the first 0.8.3 build, `b5613c61c1aac18db84a87e2eb13cde6d544dd953d10c40de0440747e92a7e69`.
It accepts `guardianGovernance` as the fee instrument admin. Do not deploy it.

The 0.15.0 main package id is `1c9e2ffadec1637c8f908688643948a71527a58c00a41964fb0ca650acfb0225` (Daml SDK 3.7.3).
Version 0.15.0 replaces 0.14.0. It moves the `guardianGovernance` tries to `GuardianGovernanceReplayNode`.

The 0.14.0 main package id was `019a56e725ea0f84f0a5de9aa48a07da7a056a4020c65276cc110f7a64e87e3a` (Daml SDK 3.7.3).
Version 0.14.0 replaces 0.13.0. It adds `Emitter.RetireEmitter`.

The 0.13.0 main package id was `2b142817d7d68c507498823771c9fa0b9ed5c660cb9233a33b0d19ce5537399f` (Daml SDK 3.7.3).
0.13.0 replaces 0.12.6. It records governance digests in the core governance trie, not in `CoreState`. It is not an SCU upgrade of 0.12.6.

The 0.12.6 main package id was `929e95cebd3dd71c3c463d9886f952e1bd256e99ecc045c05d43e0284dc40eee` (Daml SDK 3.7.3).
0.12.6 replaces 0.12.5 (`f70f3e6a121d9bf26fd3018a211e5400536712902ffbcdba458d981357a41a16`). It adds `FeeChargeAuthorityScope`.

The 0.12.5 main package id was `f70f3e6a121d9bf26fd3018a211e5400536712902ffbcdba458d981357a41a16` (Daml SDK 3.7.3).
0.12.5 replaces 0.12.4 (`c927dd912428fd4f67152376d6d0ba11b3d196d8e122d94a1bfb75251aebf467`). It is not an SCU upgrade of 0.12.4.

The 0.12.4 main package id was `c927dd912428fd4f67152376d6d0ba11b3d196d8e122d94a1bfb75251aebf467` (Daml SDK 3.7.3).
0.12.4 replaces 0.12.3 (`32abbcd2a6b5ebc2530f8e2cfc3fd1b853ed496443c6a0125fd2cea617b33371`).

0.12.3 `ClaimReplayRoot` takes the argument `claimedRootsNodeCid`.
It refuses a second root for one (consumer, namespace) pair.
The 0.12.3 main package id is `32abbcd2a6b5ebc2530f8e2cfc3fd1b853ed496443c6a0125fd2cea617b33371` (Daml SDK 3.7.3).
0.12.3 replaces 0.12.2 (`e162e0c0d15b9e884378ee346a2d57f07e0680ac58f9c2c4bf82a86a25fb5ccd`). No participant vetted 0.12.2.

0.12.2 adds `tryGovernanceReplayRecordForRegenesisFromRecords`, the re-genesis replay merge over earlier replay records.
The `CoreState` variants of the merge call it. Templates and choices do not change.
Daml SDK 3.7.3 builds 0.12.2. Its main package id is `e162e0c0d15b9e884378ee346a2d57f07e0680ac58f9c2c4bf82a86a25fb5ccd`.
0.12.2 replaces 0.12.1 (`2ebee1d99f4bb435c025fd1d63d4c0646a081498b403a6a83f8b17646bc92ef4`). No participant vetted 0.12.1.

0.12.1 `TransferFees` accepts chain 0 as well as chain 75.
The 0.12.1 main package id is `2ebee1d99f4bb435c025fd1d63d4c0646a081498b403a6a83f8b17646bc92ef4` (Daml SDK 3.7.3).
0.12.1 replaces 0.12.0 (`aec76d21ac140c49f91754db4667e0572d24d3b1cacd85b69dc76c92ae38087b`). No participant vetted 0.12.0.

0.12.0 keeps the guardian public keys in `CoreState`. The verification choices take the VAA bytes only.
It changes the `GuardianSet` type and the choice arguments, so it is not an SCU upgrade of 0.11.1.
The 0.12.0 main package id is `aec76d21ac140c49f91754db4667e0572d24d3b1cacd85b69dc76c92ae38087b` (Daml SDK 3.7.3).
0.12.0 replaces 0.11.1 (`019609a33c112e13fa98642f1d5b4dd75e8ab7bfa00a14fcf57caa510ed1b9d5`). No participant vetted 0.11.1.

0.11.1 parses the SetMessageFee fee and the TransferFees amount only below 2^63.
A larger value aborts with a range error, not with `ArithmeticError`.
The 0.11.1 main package id is `019609a33c112e13fa98642f1d5b4dd75e8ab7bfa00a14fcf57caa510ed1b9d5` (Daml SDK 3.7.3).
0.11.1 replaces 0.11.0 (`3e555cc2975764a29323906d74ab513025a3ba96376210b69daa542b294352bc`). No participant vetted 0.11.0.

0.11.0 sets a capacity on the `CoreState` governance collections.
`consumedGovernance` holds at most 32 digests, with a timestamp floor for evicted digests.
`guardianSets` holds at most 4 sets, and each governance transition removes expired sets.
It changes `CoreState` field types, so it is not an SCU upgrade of 0.10.0, and it starts a new `wormhole-core` line.
The 0.11.0 main package id is `3e555cc2975764a29323906d74ab513025a3ba96376210b69daa542b294352bc` (Daml SDK 3.7.3).
0.11.0 replaces 0.10.0 (`bf75fd518ed8f524832ac25c65a353215bb472a531d7ef745bf050848936eddb`).
Its governance collections grow without a bound.

0.10.0 replaces the `Text` byte aliases with constrained byte types (`../README.md` §4.8).
It changes template field types, so it is not an SCU upgrade of 0.9.0, and it starts a new `wormhole-core` line.
The 0.10.0 main package id is `bf75fd518ed8f524832ac25c65a353215bb472a531d7ef745bf050848936eddb` (Daml SDK 3.7.3).
0.10.0 replaces the SDK 3.7.3 0.9.0 build, `a562ac78ce2617dda9dc1ccd8c7500b4e523ff7ae1d216e28f8836b1fb264034`. Do not deploy it.

0.9.0 removes the `operator` party from each core template and choice.
It removes template fields, so it is not an SCU upgrade of 0.8.x.
Thus `core/daml.yaml` has no `upgrades:` line, and 0.9.0 starts a new `wormhole-core` line.
0.9.0 preconditions on `CoreState`: the fee instrument admin is neither `guardianGovernance` nor `feeCustody`.
The 0.9.0 main package id is `a562ac78ce2617dda9dc1ccd8c7500b4e523ff7ae1d216e28f8836b1fb264034` (Daml SDK 3.7.3).
The third 0.9.0 build, `bba94798a73c0fafadd836ec6754cab75205cb09556d13263813151bd748006a`, uses Daml SDK 3.5.1. The SDK 3.7.3 build replaces it. Do not deploy it.
A later 0.9.0 build replaces the first 0.9.0 build, `dd75f77780f2b93e5a30f12a04f54f9e4577c12ebcaf1720a413f09cc229af1d`.
It accepts `guardianGovernance` as the fee instrument admin. Do not deploy it.
The second 0.9.0 build is `ec382591e253d8e5c9e8cd4f1de5fd3c40cb655c9f78da2d9de15af74958d66a`. A later build replaces it.
Its `TransferFees` accepts chain 0, and its fee choices have no explicit bound asserts. Do not deploy it.
0.8.3 is withdrawn: the operator signs its core contracts.


To check the package id, run
`dpm damlc inspect-dar --json dars/<dar>` and read `main_package_id`.
The DAR file hash is not reproducible across builds; the package id is reproducible.
Before a release that is an SCU upgrade of a deployed `wormhole-core` version, vendor the DAR of the deployed version here.
Then set `upgrades:` in `core/daml.yaml` to that DAR. `damlc` then checks that the new version is a valid smart contract upgrade (SCU).

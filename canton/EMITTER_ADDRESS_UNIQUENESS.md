# Emitter Address Uniqueness

## Summary

Wormhole needs a unique message id on every runtime.
The message id is the tuple (chain, emitter address, sequence).
On Canton, `wormhole-core-bridge` enforces these properties:

- Owner binding: the owner signs each `Emitter`, so no other party creates an `Emitter` of that owner.
- No owner rewind: the owner and `guardianGovernance` sign each `Emitter`, so the owner alone cannot rewind it.
- No registry reset: `guardianGovernance` is the sole signatory of `EmitterRegistry`.
  A registry reset needs `guardianGovernance` alone, that is the k-of-n guardian ceremony.

No core template has an `operator` party.
`guardianGovernance` is the registrar of each emitter address.

## Threat

The Canton emitter address is `keccak256(tag, registrar, owner, emitterId)`.
`emitterAddressFor` in `canton/core/daml/Wormhole/Core/State.daml` computes it.
The watcher computes the same value (`DeriveEmitterAddress` in `node/pkg/watchers/canton/watcher.go`).
The `emitterId` comes from the `nextId` field of `EmitterRegistry`.

A second `Emitter` of an issued identity gives two messages with one message id.
The processor signs each digest independently (`handleMessage` in `node/pkg/processor/message.go`).
Thus both messages can reach quorum.
Two paths give such an `Emitter`:

- A registry reset: a new `EmitterRegistry` starts at an issued `nextId`.
  An honest owner that registers through it gets an issued address with sequence 0.
- An owner rewind: a direct create of an `Emitter` with an issued identity and a lower sequence.

Each path needs the `guardianGovernance` signature.

## NTT

NTT mints each transceiver `Emitter` through `RegisterManager` (NTT repository, `Wormhole/Ntt/Governance.daml`).
The requester is `guardianGovernance` for every deployment.
Thus all NTT transceivers have the same owner.
`RegisterManager` passes `expectedGuardianGovernance = guardianGovernance` (a `Party`) to `RegisterEmitter`.

A destination chain that accepts a transceiver peer by address alone depends on this uniqueness.
The NTT manager address in the payload uses the `NttGovernance` counter.
That counter has `guardianGovernance` as a signatory.
Thus the manager peer check on the destination is a second control against a forged transfer.

## Enforcement

- `EmitterRegistry` has the fields `guardianGovernance`, `onboardingFeeAdmin`, `registrationFee` and `nextId`.
  `guardianGovernance` is its sole signatory.
- `Emitter` signatories are `owner, guardianGovernance`.
  `guardianGovernance` is a signatory, not an observer.
- The registrar of each emitter address is `guardianGovernance`: `emitterAddressFor guardianGovernance requester nextId`.
  The preimage uses the tag `wormhole:emitter:v1`.
- `RegisterEmitter` has the controllers `requester, payer`.
  The choice body inherits the `guardianGovernance` signature from the registry.
- `RegisterEmitter` takes `expectedGuardianGovernance : Party` as its last argument.
  The registration fails with "registry guardianGovernance mismatch" unless the registry names that party.
  The check runs before the fee charge. Clients and NTT `RegisterManager` pass `gg`.
- `SetRegistrationFee` is a consuming choice on `EmitterRegistry`.
  Its controller is `onboardingFeeAdmin`, a plain field and not a signatory.
  It creates the successor with the new fee, the same `nextId` and the same admin.
  The choice rejects a fee below `minimumRegistrationFee` (1) and a fee above `maxOnboardingFee`.
- `ReplaceEmitterRegistryFeeAdmin` is a consuming choice with the controller `guardianGovernance`.
  It is the emergency ceremony that replaces the admin.
- Template preconditions bound the counters:
  - `EmitterRegistry`: `0 <= nextId <= maxEmitterId + 1` and `minimumRegistrationFee <= registrationFee <= maxOnboardingFee`.
  - `Emitter`: `0 <= emitterId <= maxEmitterId` and `0 <= sequence <= maxEmitterSequence`.
  - `maxEmitterId` is 2^53 - 1, so every tool reads an id exactly. `maxEmitterSequence` is one below the `Int` maximum.
  - `maxOnboardingFee` is 10^16 units of 10^-10, that is 10^6 fee-instrument units. It bounds the registration fee and the claim fee.
  - A registry at `maxEmitterId + 1` issues no more ids: the next registration fails on the `Emitter` precondition.
- The watcher drops each `PublishMessage` event that is not consuming.
  It accepts a consuming event with `acs_delta` true. The participant sets `acs_delta` only when the read-as party is a stakeholder of a contract that existed before the transaction.
  The participant sets `acs_delta` false when the same transaction creates the `Emitter`.
  Examples: two publishes in one transaction, or `RegisterEmitter` with a publish.
  For such an event, the watcher finds the `CreatedEvent` with the same contract id in the transaction.
  The watcher accepts the event only if that `CreatedEvent` is of the pinned `Emitter` template and package.
  Its signatories must include the read-as party.
  The ledger effects shape of the stream and of `GetUpdateById` includes these `CreatedEvent`s.
  Each drop increments `wormhole_canton_publish_without_read_party_stakeholder_total` and writes a WARN log with the update id.
  The check applies to the stream and to reobservation.
- The watcher rejects an `emitterId` above `cantonclient.MaxEmitterID` (2^53 - 1).
  `TestMaxEmitterIDMatchesDaml` pins it to `maxEmitterId`.
- `Test.TestCore:setup` creates `CoreState` and `EmitterRegistry` in one transaction.
  `guardianGovernance` and `feeCustody` sign that transaction.
- `canton/devnet/genesis_guardian_governance.sh` and `canton/localnet/gg_genesis.sh` use the `wormhole-core-genesis` package.
  A local operator party creates one `WormholeGenesisOffer`.
  `guardianGovernance`, `feeCustody` and `nttCustody` accept it in one prepared transaction, each with the owner threshold.
  `AcceptGenesis` creates `CoreState`, `EmitterRegistry` with `nextId = 0`, `ReplayRootRegistry`, `NttGovernance` and the
  `guardianGovernance` `CoinFactory`. When a `CoreState` of `guardianGovernance` is active, the scripts stop.
- A re-genesis (`ReGenesisReplacing`) sets `firstEmitterId` to the `nextId` of the earlier registry.
  Thus a re-genesis issues no emitter id a second time.

`SetRegistrationFee` uses a delegated admin, not a governance VAA.
The core governance actions in `sdk/vaa/payloads.go` have no registration fee action.
The admin changes only the fee. `guardianGovernance`, the guardian threshold party, replaces the admin.

A change to the signatories of a template is not a valid smart contract upgrade (SCU).
Canton recomputes the signatories when a choice runs on a contract under a newer package.
If the recomputed set differs from the stored set, the choice fails with `INTERPRETATION_UPGRADE_ERROR_VALIDATION_FAILED`.
`damlc` reports such a change only as the warning `upgraded-template-expression-changed`.

## Tests

- `testRedTeamA14PartyWithNoRoleCannotResetEmitterRegistry` (`Test/TestRedTeamCore.daml`).
  A party with no role tries to create a registry that names the real `guardianGovernance`.
  The ledger rejects it with an authorization failure.
  After the attempts, the real registry is the same contract with the same `nextId`.
  A second registration of the same owner gets emitter id 1 and a different address.
- `testPartyWithNoRoleHasNoCorePower` (`Test/TestOperatorIndependence.daml`).
  A party with no role cannot create an `EmitterRegistry` that names the real `guardianGovernance`, and cannot archive one.
- `testRedTeamA14PartyWithNoRoleCannotForgeThirdPartyEmitter` (`Test/TestRedTeamCore.daml`).
  A party with no role, alone or with an accomplice or `guardianGovernance`, cannot create the `Emitter` of a victim owner.
- `testRedTeamA14ColludingOwnerCannotDuplicateEmitter` (`Test/TestRedTeamCore.daml`).
  These parties try to create a rewound `Emitter`:
  - the owner alone;
  - a party with no role with the owner;
  - a party with no role as its own owner;
  - a party with no role with `guardianGovernance`.

  Each attempt fails with an authorization failure.
- `testGovernanceSignsEveryEmitter` (`Test/TestGuardianVisibility.daml`) and `testCoreTemplateSignatoriesAndObservers` (`Test/TestOperatorIndependence.daml`).
  The signatories of an `Emitter` are exactly the owner and `guardianGovernance`.
- `testEmitterAddressUsesGuardianGovernanceAsRegistrar` (`Test/TestOperatorIndependence.daml`).
- `testEmitterIdBounds` (`Test/TestCore.daml`). A table over each precondition bound, including the exhausted registry.
- `testRegisterEmitterChecksExpectedGuardianGovernance` (`Test/TestFees.daml`).
- `testSetRegistrationFee` (`Test/TestFees.daml`).
  `guardianGovernance` alone and an outsider cannot change the fee.
  A negative fee, a zero fee and a fee above `maxOnboardingFee` fail.
  The onboarding fee admin changes the fee.
  `nextId` stays 2.
  The next registration pays the new fee and gets emitter id 2.
- `testOnboardingFeeAdminChangesOnlyOnboardingFees` (`Test/TestOperatorIndependence.daml`).
- `testRogueGovernanceEmitterCannotPublishOnRealCoreState` (`Test/TestGuardianVisibility.daml`).
  A rogue `guardianGovernance` creates a registry.
  An emitter from that registry cannot publish against the real `CoreState`.
- `testGovernanceSeesRegistry` (`Test/TestGuardianVisibility.daml`).
  `guardianGovernance` is a stakeholder of the registry. An outsider is not.
- `testArchives` (`Test/TestCore.daml`). A stranger cannot archive the registry. `guardianGovernance` alone can.
- `TestMessagesFromTxRequiresReadPartyStakeholder` and `TestGetTransactionByUpdateIDRequiresReadPartyStakeholder` (`node/pkg/cantonclient`).
- `TestReadPartySignsExercisedEmitter`, `TestGetTransactionByUpdateIDOnTransientEmitters`, and `TestSubscribeUpdatesOnTransientEmitters` (`node/pkg/cantonclient`).
  A `CreatedEvent` of another package, template or contract id does not unlock a publish.
  A `CreatedEvent` without the read-as party as a signatory does not unlock it either.
- `TestCantonWatcherPublishesOnTransientEmitters` (`node/pkg/watchers/canton`, tag `integration`, fixture `Test/WatcherTransientEmitter.daml`).
  One transaction has two publishes on one `Emitter`. Another transaction has `RegisterEmitter` with a publish.
  The watcher emits each message with its sequence, on the stream and on reobservation.
  The watcher drops the same transaction shape on a rogue registry, on the stream and on reobservation.
- `TestCantonWatcherDropsWitnessOnlyPublish` (`node/pkg/watchers/canton`, tag `integration`).
  The real `guardianGovernance` witnesses a nested publish on an `Emitter` of a rogue registry.
  The forged message has the identity and sequence of a trusted emitter.
  The watcher emits the trusted message.
  The watcher drops the forged message on the stream and on reobservation.
- `canton/tools/emitter_id_scan_test.sh`. A table-driven test of the scan against a JSON Ledger API stub.
  CI runs it in the job `canton-tools`.
  Each rule in [Scan](#scan) has a failing row and a passing row.

## Contention and liveness

The registry is one contract. Each `RegisterEmitter` consumes it, so registrations contend on it.

`guardianGovernance` is a signatory of the consumed registry and of its successor.
Thus each participant that hosts `guardianGovernance` is an informee of each `RegisterEmitter`.
Each host with the confirmation permission is also a confirmer.
A registration completes only when the confirmation threshold of `guardianGovernance` approves it.

Effect on liveness:

- If fewer guardian participants than the threshold are available, registrations stop.
- Publishes depend on the same threshold, because `PublishMessage` exercises choices on `CoreState`.
- The `guardianGovernance` signature on `Emitter` adds no confirmation: each `PublishMessage` already needs the threshold through `CoreState`.
- The onboarding fee admin changes `registrationFee` with `SetRegistrationFee`.
  The choice keeps `nextId`, so the admin does not enter `nextId` by hand.
- If the admin is offline, only fee changes stop. A `guardianGovernance` ceremony replaces the admin.

## Deployment

Every emitter address includes the registrar, and the registrar is `guardianGovernance`.
One `guardianGovernance` is one deployment.
Thus two deployments never share an emitter address.

1. Build the dependents on the current `wormhole-core-bridge` version. Build NTT first.
2. Upload the current DAR and the dependent DARs to each guardian participant.
3. Vet these DARs on each guardian participant.
   Do not vet another `wormhole-core-bridge` version on a guardian participant.
4. Allocate `feeCustody` and `nttCustody` in the `guardianGovernance` namespace, each with the hosts, the
   confirmation threshold and the signing keys of `guardianGovernance`.
5. Select the onboarding fee admin party.
6. Run the genesis ceremony: the operator offers genesis, and the guardians accept the offer once (`AcceptGenesis`).
   It creates `CoreState`, `EmitterRegistry` with `nextId = 0`, `ReplayRootRegistry`, `NttGovernance` and the
   `guardianGovernance` `CoinFactory`.
   `guardianGovernance` signs each contract. `feeCustody` also signs the `CoreState` and is its `feeRecipient`.
7. Run the scan (refer to [Scan](#scan)) on each guardian participant.
   Use begin offset 0, `EXPECT_ACTIVE_REGISTRIES=1`, and `EXPECTED_CORE_PACKAGE_ID` set to the current package id.
   Each scan must pass with `firstId` 0. Stop if a scan fails.
8. Set `--cantonPackageID` to the current package id and `--cantonPackageVersion` to its version on each guardian.
9. Announce `guardianGovernance`, the package id, and the registry to integrators (refer to [Integrator onboarding](#integrator-onboarding)).

> **WARNING:** A guardian participant that vets another `wormhole-core-bridge` version lets a submitter run choices under that version.
> The scan fails on such a participant.

> **CAUTION:** The prepared-transaction check of the ceremony is not yet implemented.
> Each owner signs the hash that the preparing participant returns.
> An owner that does not trust that participant must decode the prepared transaction and compare the hash with an independent computation before it signs.

## Integrator onboarding

1. Integrators that depend on `wormhole-core-bridge` build on the current version. NTT is the first dependent.
2. Each integrator registers an `Emitter` through the registry, with `expectedGuardianGovernance = gg` (a `Party`).
3. Integrators register the emitter address with their peers on other chains.
4. Integrators get the disclosure of the registry and `CoreState` from the disclosure service (README §4.7).

## Scan

`canton/tools/emitter_id_scan.sh` reads the ledger as `guardianGovernance`.
The token must belong to a user with exactly one right: `CanReadAs(guardianGovernance)`.
The script stops if the user has a different set of rights.
Each Ledger API call has a time limit (`CURL_MAX_TIME_SECONDS`, default 60).

The script reads the vetted packages of its participant with the name prefix `wormhole-core-bridge`.
It reads each update from a begin offset to the ledger end, with the ledger effects shape.
It records each `Emitter` and `EmitterRegistry` create of `guardianGovernance`, archived or active, whose package name is exactly `wormhole-core-bridge`.
It also reads the active contracts at the same ledger end, with the same filter.

Use begin offset 0 to read from genesis.
A pruned participant needs a begin offset and the `historyMaxEmitterId` of an earlier scan that ended at that offset.

`firstId` is the highest history `emitterId` + 1.
The `nextId` of a history registry has no effect on `firstId`. The summary reports it only.

The script fails if one of these conditions occurs:

- The participant vets a `wormhole-core-bridge` package other than `EXPECTED_CORE_PACKAGE_ID`, or does not vet `EXPECTED_CORE_PACKAGE_ID`.
- Two active `Emitter` contracts have the same (`guardianGovernance`, owner, emitterId).
- An `emitterId` is not a canonical decimal integer in 0 to 2^53 - 1, or a registry `nextId` is not one in 0 to 2^53.
- An active `Emitter` is not in the update history from genesis.
- An active `Emitter` has an id at or above `firstId`.
- The number of active registries is not `EXPECT_ACTIVE_REGISTRIES` (default 1, minimum 1). Thus the scan fails when it finds no registry.
- An active registry has `nextId` other than `firstId`.

## Open items

These items need no Daml change:

- `canton/devnet/genesis_guardian_governance.sh` skips a create when a contract already exists. It does not compare the arguments of that contract. Before the ceremony, compare each argument of an existing `CoreState` and `EmitterRegistry` with the expected value. Do not run two genesis runs at the same time.
- The Tilt devnet watcher has no read-as party and no package pin. It drops each publish on an `Emitter` that the same transaction creates. Production requires both values.

## Related contracts

Each core counter needs the `guardianGovernance` signature.

| Contract | Signatories | Reset or duplicate path |
| - | - | - |
| `CoreState` | `guardianGovernance`, `feeCustody` | None. It has no emitter counter. |
| `ReplayRootRegistry` | `guardianGovernance` | None. It has no counter. Each claim needs the consumer signature and the `expectedGuardianGovernance` pin. |
| `ReplayNode` | consumer, `guardianGovernance` | None. Only the consumer claims a root for itself. |
| `Emitter` | owner, `guardianGovernance` | A rewind needs the guardian threshold. |
| NTT `NttGovernance` | `guardianGovernance`, `nttCustody` (NTT repository) | The `nextId` counter needs the `guardianGovernance` signature. `AcceptGenesis` creates it. |
| NTT `NttManager`, `LockedLedger` | include `guardianGovernance` | None. Only `RegisterManager` creates them. |

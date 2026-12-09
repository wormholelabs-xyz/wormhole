# NTT isolation: TLA+ model (phase 2, Part A)

## Result

The model checks NTT `9095d12a` (ntt 0.13.0) against an attacker that controls its own managers. No property fails in scope. The attacker cannot do these actions:

- Mint the instrument of a different deployment.
- Publish on the transceiver `Emitter` of a different deployment.
- Change the peers or the factory of an honest manager.
- Move the reserve of an honest manager or an `nttCustody` holding.
- Run its interface code with guardianGovernance (gg) authority.

This also applies after the quorum accepts custody of an attacker manager on a vetted registry.

On the old rule (`bceac13d`), the model finds REDTEAM.md F1 (test N1). The gg authority that F1 leaks also lets the attacker registry publish on a different emitter and change the peer of an honest manager. The model finds these two effects as well.

Run: `TLA2TOOLS_JAR=<path> ./run_ntt_tlc.sh`. It gives 44 of 44 expected results and exits 0.

An independent fidelity review found nine issues in the first version (F1 to F9). This version fixes all of them.

## Scope

- The attacker controls the managers it registers: admin role, factory, registry, interface code and peers.
- Vetted packages are honest. The quorum signs `AcceptAdminToGovernance` only for a vetted registry.
- Crypto and Daml authorization hold.
- Phase 1 results hold: replay isolation per (gg, namespace), and emitter identity per (gg, emitterId).

## Model

- Each action is one top-level transaction that completes. Its guard is the conjunction of the Daml asserts on its path.
- Attacker interface code runs with an authority set S. S is the implementing contract signatories plus the interface controllers.
  - For `TransferFactory_Transfer`, the controller is `transfer.sender`. NTT sets the sender: the user, the custodian or the donor. The executor is never the sender.
  - For `BurnMintFactory_BurnMint`, the controllers are the view admin plus `extraActors`. The implementer sets the view admin, thus an attacker factory can name gg.
- For each call, the attacker code does one effect that S authorizes. Calls repeat, thus this set of effects is complete:

| Effect | Necessary authority |
|---|---|
| Mint a gg instrument through the canonical CoinFactory | gg |
| Move the holding of party o through the honest registry | o |
| PublishMessage on an NTT emitter | gg |
| Credit a LockedLedger | gg |
| Admin choice on an honest manager (peer hijack) | the admin of that manager |

- All other ledger actions need gg or `nttCustody` in S. If S contains one of them, a property already fails.
- Managers in the model:
  - mQ: lock/unlock, held by the quorum.
  - mP: lock/unlock with an honest admin.
  - mB: honest burn/mint.
  - mA: attacker lock/unlock.
  - mBA: burn/mint that the quorum registers by VAA for the attacker admin.
- Instruments: luH (honest registry), luA (attacker registry, value not tracked), bmH and bmA (gg is the admin).
- `MaxBalance` is 3.
- State: balances per owner and instrument, ledger balances, a flag per ledger for a non-empty tracked holding list, issued supply per gg instrument, manager configuration, and step tags.

### Why the Current run depends on the authority set

In Current, S for each attacker factory call is a subset of {attacker}. Thus the only attacker effect is "none", and the attacker-code actions add no states. The result therefore depends on the computation of S. That computation matches Daml for these reasons:

- The transfer sender is never gg. The custodian is `reserveCustodianFor` (`Manager.daml:394`), and the ensure clause (`:582`) rejects gg as custodian.
- Each burn/mint factory is the canonical CoinFactory. `requireCanonicalFactory` applies at registration (`Governance.daml:193`, `:285`), at `SetFactory` (`Manager.daml:698`) and at `SetFactoryByVaa` (`:935`).
- `CoinFactory` accepts only `Coin` templates as inputs (`CoinFactory.daml:36-43`, `CoinTransfer.daml:129-150`).

The pin mutations show the opposite direction. When a pin is removed, S contains gg and the properties fail.

### Fake receipts

Holdings carry no marker of the transaction that created them (`Cip56.daml:33-44`). An attacker factory can thus report existing receiver holdings as received and move nothing. The flag `AttackerRegistryReportsExistingHoldings` adds this outcome to each factory transfer: lock, top-up, donation and the custody hand-off.

- With a vetted registry, the flag changes nothing. Before acceptance, the custodian of mA is the attacker, so a fake receipt is the same as a real self-move. After acceptance, the factory is honest, and the attacker cannot change it.
- With an unvetted registry, a fake receipt at the hand-off makes mA claim `nttCustody` holdings that back mQ. This needs no authority. `Inv_HonestReservesCoverLedgers` finds it.

### Choices in the model

| Daml choice | Model action | Note |
|---|---|---|
| `Transfer` (`Manager.daml:963-1083`) | AttackerTransfer | Lock, merge, burn, publish. |
| `Release` (`:1093-1135`) | AttackerRelease, HonestInboundRelease | Needs a non-empty tracked list (`:1114`). |
| `Mint` (`:1256-1284`), `Deposit` (`Deposit.daml:28-47`) | AttackerMint, HonestInboundMint | |
| `ConsolidateCustody` (`:1141-1160`) | AttackerConsolidate | Needs a non-empty tracked list (`:1151`). |
| `TopUpCustody` (`:1165-1182`) | AttackerTopUp | The donor sends; then the custodian merges. |
| `ReplaceCustodyByDonation` (`:1189-1205`) | AttackerReplaceByDonation | The donor sends at least the ledger balance. |
| `ReplaceCustodyHoldings`, `AdoptCustodyHoldings` (`:1211-1253`) | AttackerAdoptOwnHoldings | Admin only; the admin is not gg (`:1219`, `:1241`). No registry call. |
| `SetPeer` (`:598-641`) | AttackerSetPeer | |
| `SetFactory` (`:690-700`) | AttackerSetFactory | |
| `ProposeAdminTransfer` (`:778-786`) | AttackerProposeAdminToGg | |
| `AcceptAdminTransferByVaa`, `TransferAdmin` (`:727-773`, `:816-844`) | QuorumAcceptsCustody | Vetted registry, or unvetted with the scenario flag. |
| `SetFactoryByVaa` (`:916-936`) | AttackerRelaysHonestRotation | |
| `RegisterManagerByVaa` (`Governance.daml:138-224`) | AttackerRegistersBurnMint | |

Choices not in the model, and the reason:

- `RetractAdminTransfer` (`:789`): clears `pendingAdmin` only. No registry call and no authority change.
- `AcceptAdminTransfer` and `TransferAdmin` to a party that is not gg: the attacker gives its own manager to a party it controls. That is the same as mA. A transfer to an honest party needs that party as controller.
- `ProposeAdminTransferByVaa` (`:853`) and `SetPeerByVaa` (`:875`): quorum actions on managers that gg administers. The quorum is honest.
- `SetPaused` and `SetPausedByVaa` (`:647`, `:659`): a pause only blocks actions.
- `RegisterManager` for a second attacker lock/unlock manager: the same as mA. `resolveLedger` and the emitter pin bind each call to its own deployment.
- The 24-hour consolidation interval (`:1154-1157`): the model has no time, so consolidation can repeat. This is an over-approximation.

## Properties

Tag invariants check that an action did not add a step tag. State invariants read the state directly.

| Invariant | Kind | Statement |
|---|---|---|
| Inv_NoForeignMint | tag | Only `Mint` on its own manager mints a gg instrument, with a VAA from the configured peer. |
| Inv_NoForeignMessage | tag | A message on an honest transceiver comes only from a choice of its own manager. |
| Inv_HonestReservesUnchanged | tag | Only its own choices change the ledger and reserve of an honest manager. |
| Inv_NttCustodyHoldingsMoveOnlyByTheirManager | tag | Attacker code does not move an `nttCustody` holding. |
| Inv_GgAuthorityReachesOnlyAllowedActions | tag | Each action that gg authorizes is a manager that acts on its own ledger, emitter or instrument. |
| Inv_AttackerLossesStayInside | tag | The attacker takes no value from a different party. |
| Inv_HonestManagerConfigChangesOnlyByItsAdmin | tag | Only the admin of an honest manager changes its peers. |
| Inv_HonestReservesCoverLedgers | state | Each honest custodian holds at least the sum of the ledgers it backs. This includes mA after it joins the `nttCustody` pot. |
| Inv_GgSupplyMatchesOwnManagerIssuance | state | The supply of each gg instrument equals its initial supply, plus mints, minus burns, on its own manager from a trusted peer. |
| Inv_HonestPeersStayHonest | state | Each honest manager keeps honest peers. |
| Inv_HonestFactoriesUnchanged | state | Each honest manager keeps its initial factory. |
| TypeOK | state | Balances and ledgers stay in range. Pin names are valid. |

TypeOK has no mutation row, because no Daml check controls it. A violation shows a bug in the model. Each run that holds also checks TypeOK.

## Runs

| Run | Scenario | Expected | Result | Distinct states |
|---|---|---|---|---|
| Current | mA on luH, all pins | holds | holds | 110,040 |
| CurrentOwnInstrument | mA on luA, all pins | holds | holds | 55,020 |
| VettedQuorumCustody | the quorum accepts custody of mA on the vetted registry | holds | holds | 118,950 |
| VettedQuorumCustody_Reached | same, coverage check | violated | violated | - |
| VettedQuorumCustody_FakeReceipts | same, with fake receipts | holds | holds | 118,950 |
| UnvettedQuorumCustody_GgSealed | the quorum accepts custody of an unvetted mA | holds (gg properties) | holds | 219,360 |
| UnvettedQuorumCustody_Residual | same | violated | violated | - |
| UnvettedHonestRegistryCode | same; attacker code uses no authority; no fake receipts | holds | holds | 127,860 |
| UnvettedFakeReceipts | same; attacker code uses no authority; fake receipts | violated | violated | - |
| OldRule_NoForeignMint | old rule | violated | violated | - |
| OldRule_NoForeignMessage | old rule | violated | violated | - |
| OldRule_HonestManagerConfig | old rule | violated | violated | - |
| OldRule_GgSupply | old rule | violated | violated | - |
| OldRule_HonestPeers | old rule | violated | violated | - |

"gg properties" are TypeOK, Inv_NoForeignMint, Inv_NoForeignMessage, Inv_GgAuthorityReachesOnlyAllowedActions, Inv_HonestManagerConfigChangesOnlyByItsAdmin and the three new state invariants.

### Old rule

The old rule is the current model without the five custody pins, with the quorum that accepts custody of mA. Trace:

1. Lock on mA.
2. `ProposeAdminTransfer` to gg.
3. The quorum accepts custody.
4. `Release` sends as gg. This gives gg authority to the attacker registry. The red team used `ConsolidateCustody` at this step. F1 lists both causes.
5. The registry mints bmH, publishes on the emitter of mB, or sets a peer on mQ.

The model only approximates `bceac13d`. Each difference makes the attack more difficult, thus the model can still find F1:

- In `bceac13d`, `ConsolidateCustody` took holdings that the caller supplied, with no balance condition. The red-team steps need no lock. The model trace must lock first.
- `Release` took explicit inputs. The model uses the tracked list.
- The hand-off moved the full pot. The model moves the ledger balance.
- The admin controlled `SetFactoryByVaa`. The model keeps the current pin set for it.
- `AcceptAdminTransferByVaa` pinned only `factoryEpoch`. The model pins the full configuration.
- The old manager had an `operator` signatory and no `nttCustody` party. The model has `nttCustody` and makes gg the custodian when the custody pins are removed.

### Residual runs (outside scope)

Both residual runs need the quorum to accept an unvetted registry. The 2026-12-08 vetting decision puts them out of scope.

- UnvettedQuorumCustody_Residual: the attacker registry runs as `nttCustody` and moves other reserves that the quorum holds. gg authority stays sealed in this run.
- UnvettedFakeReceipts: the attacker registry uses no authority. It reports the `nttCustody` holdings of mQ as received at the hand-off. mA then claims reserves that back mQ. Thus the residual does not need `nttCustody` authority.

UnvettedHonestRegistryCode holds all properties. Thus the two residuals come only from attacker code in the registry, not from the hand-off itself.

Coverage: each attacker action and each honest action occurs in the Current, Vetted or Unvetted runs. Three actions occur only with their pin disabled or the scenario flag set: SetPeer to a foreign emitter, rotation hijack and acceptance of an unvetted registry.

## Pin mutations

"holds" means that a different pin still stops the attack. Each row disables the named pins and checks the named invariants.

| Disabled pins | Daml location | Invariant | Result |
|---|---|---|---|
| custodyPartyHoldsQuorumReserves | `Manager.daml:394` | gg properties | holds |
| managerEnsureCustodianIsNotGg | `Manager.daml:582` | gg properties | holds |
| transferAdminCustodianIsNotGg | `Manager.daml:741` | gg properties | holds |
| registrationCustodianIsNotGg | `Governance.daml:329` | gg properties | holds |
| transferSenderIsNotGg | `Cip56.daml:109` | gg properties | holds |
| custodyParty, managerEnsure | | gg properties | holds |
| custodyParty, sender | | gg properties | holds |
| custodyParty, the three custodian checks | | gg properties | holds |
| the three custodian checks, sender | | gg properties | holds |
| custodyParty, managerEnsure, registration, sender | | gg properties | holds |
| custodyParty, managerEnsure, transferAdmin, sender | | Inv_GgAuthorityReachesOnlyAllowedActions | violated |
| all five custody pins | | Inv_GgAuthorityReachesOnlyAllowedActions | violated |
| setPeerEmitterIsThisDeployments | `Manager.daml:627` | Inv_NoForeignMessage | violated |
| transferEmitterIsThisDeployments | `Manager.daml:1005` | Inv_NoForeignMessage | violated |
| lockedLedgerBelongsToThisDeployment | `Manager.daml:419` | Inv_HonestReservesUnchanged, Inv_HonestReservesCoverLedgers | violated |
| inboundEmitterIsConfiguredPeer | `Manager.daml:540` | Inv_HonestReservesUnchanged, Inv_NoForeignMint, Inv_AttackerLossesStayInside, Inv_GgSupplyMatchesOwnManagerIssuance | violated |
| depositPreapprovalMatchesInstrument | `Manager.daml:1274` | Inv_NoForeignMint, Inv_GgSupplyMatchesOwnManagerIssuance | violated |
| rotateRequiresCanonical | `Manager.daml:935` | Inv_NoForeignMint, Inv_HonestFactoriesUnchanged | violated |
| registerByVaaRequiresCanonical | `Governance.daml:193` | Inv_NoForeignMint | holds |
| registerBodyRequiresCanonical | `Governance.daml:285` | Inv_NoForeignMint | holds |
| both register pins | | Inv_NoForeignMint | violated |
| burnMintSetFactoryNeedsGg | `Manager.daml:693` | Inv_NoForeignMint | holds |
| setFactoryRequiresCanonical | `Manager.daml:698` | Inv_NoForeignMint | holds |
| both SetFactory pins | | Inv_NoForeignMint | violated |

In the old-rule runs, all five custody pins are off. These runs also violate Inv_GgSupplyMatchesOwnManagerIssuance and Inv_HonestPeersStayHonest.

Load-bearing single checks:

- `Manager.daml:627`, the SetPeer emitter pin. Without it, SetPeer on mA publishes on an honest emitter.
- `Manager.daml:1005`, the Transfer emitter pin. Without it, a Transfer on mA publishes on an honest emitter.
- `Manager.daml:419`, the ledger pin. Without it, a Transfer on mA credits the ledger of mQ.
- `Manager.daml:540`, the inbound peer check.
- `Manager.daml:1274`, the preapproval instrument. Without it, Mint on mBA mints bmH.
- `Manager.daml:935`, the canonical factory check on `SetFactoryByVaa`. The VAA does not carry the factory. Thus any executor can relay a valid rotation VAA with an attacker factory.

Redundant groups:

- The custody layers: `nttCustody` as custodian (`:394`), the custodian checks (`:582`, `:741`, `Governance.daml:329`) and the sender check (`Cip56.daml:109`). Each layer alone keeps gg out of registry code.
- Inside the custodian checks, `:741` alone keeps gg out of registry code, because mQ uses the honest factory. `Governance.daml:329` alone does not. Without the other checks, the hand-off of mA then gives gg custody of an attacker registry.
- The two register pins.
- The gg controller on burn/mint SetFactory and its canonical check.

## Hardening note

`Manager.daml:935` is the only barrier that stops an executor from replacing the factory on `SetFactoryByVaa`. A second guard makes it fail-safe. One option: commit the factory in the `RotateToCanonicalFactory` VAA payload.

## Limits

- Small bounds: 5 managers, 4 instruments, 5 parties, balances up to 3. Part B gives the unbounded authority proof.
- One effect for each call. The effect list is complete only for authority sets without gg or `nttCustody`. This covers each run that holds.
- The tracked holding list is a flag (empty or not). The model does not track which holdings are in the list.
- The model does not track registry fees, the consolidation interval, or the cap per ledger (`Ledger.daml:7-10`).
- Not in the model: package upgrades, contention between transactions, topology changes.
- A user who calls Transfer on an attacker manager gives the attacker registry the authority of that user. This is normal CIP-56 registry trust and is outside the isolation scope.

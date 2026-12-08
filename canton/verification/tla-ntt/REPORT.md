# NTT isolation: TLA+ model (phase 2, Part A)

## Result

The model checks NTT `9095d12a` (ntt 0.13.0) against an attacker that controls its own managers. No property fails. The attacker cannot do these actions:

- Mint the instrument of a different deployment.
- Publish on the transceiver `Emitter` of a different deployment.
- Change the peers of an honest manager.
- Move the reserve of an honest manager or an `nttCustody` holding.
- Run its interface code with guardianGovernance (gg) authority.

On the old rule (`bceac13d`), the model finds REDTEAM.md F1 and N1a.

Run: `TLA2TOOLS_JAR=<path> ./run_ntt_tlc.sh`. It gives 27 of 27 expected results and exits 0.

## Scope

- The attacker controls the managers it registers: admin role, factory, registry, interface code and peers.
- Vetted packages are honest. The quorum signs `AcceptAdminToGovernance` only for a vetted registry.
- Crypto and Daml authorization hold.
- Phase 1 results hold: replay isolation per (gg, namespace), and emitter identity per (gg, emitterId).

## Model

- Each action is one top-level transaction that completes. Its guard is the conjunction of the Daml asserts on its path.
- Attacker interface code runs with an authority set S. S is the implementing contract signatories plus the interface controllers.
  - For `TransferFactory_Transfer`, the controller is `transfer.sender`. NTT sets the sender.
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
- luH value moves for every factory, because NTT accepts only holdings that the instrument admin signs (`Cip56.daml:155-165`).

## Properties

| Invariant | Statement |
|---|---|
| Inv_NoForeignMint | Only `Mint` on its own manager mints a gg instrument, with a VAA from the configured peer. |
| Inv_NoForeignMessage | A message on an honest transceiver comes only from a choice of its own manager. |
| Inv_HonestReservesUnchanged | Only its own choices change the ledger and reserve of an honest manager. |
| Inv_NttCustodyHoldingsMoveOnlyByTheirManager | Attacker code does not move an `nttCustody` holding. |
| Inv_GgAuthorityReachesOnlyAllowedActions | Each action that gg authorizes is a manager that acts on its own ledger, emitter or instrument. |
| Inv_AttackerLossesStayInside | The attacker takes no value from a different party. |
| Inv_HonestManagerConfigChangesOnlyByItsAdmin | Only the admin of an honest manager changes its peers. |
| Inv_HonestReservesCoverLedgers | State check: each honest custodian holds at least the ledgers it backs. |

## Runs

| Run | Scenario | Expected | Result | Distinct states |
|---|---|---|---|---|
| Current | mA on luH, all pins | holds | holds | 10,560 |
| CurrentOwnInstrument | mA on luA, all pins | holds | holds | 5,280 |
| UnvettedQuorumCustody_GgSealed | quorum takes custody of an unvetted mA | holds (gg properties) | holds | 22,020 |
| UnvettedQuorumCustody_Residual | same | violated | violated | - |
| OldRule_NoForeignMint | old rule | violated | violated | - |
| OldRule_NoForeignMessage | old rule | violated | violated | - |
| OldRule_HonestManagerConfig | old rule | violated | violated | - |

The old rule is the current model without the three custody pins, with the quorum that accepts custody of mA. Old-rule trace:

1. Lock on mA.
2. `ProposeAdminTransfer` to gg.
3. The quorum accepts custody.
4. `Release` sends as gg. This gives gg authority to the attacker registry. The red team used `ConsolidateCustody` at this step. F1 lists both causes.
5. The registry mints bmH, publishes on the emitter of mB, or sets a peer on mQ.

Residual run: without the vetting assumption, the attacker registry runs as `nttCustody` and moves other reserves that the quorum holds. REDTEAM.md already accepts this residual. gg authority stays sealed in this run. The user decision on 2026-12-08 puts this case out of scope.

Coverage: each attacker action and each honest action occurs in Current or Unvetted. Three actions occur only with their pin disabled or the scenario flag set: SetPeer to a foreign emitter, rotation hijack and quorum accept.

## Pin mutations

"holds" means that a different pin still stops the attack.

| Disabled pins | Daml location | Invariant | Result |
|---|---|---|---|
| custodyPartyHoldsQuorumReserves | `Manager.daml:394` | gg properties | holds |
| ensureCustodianIsNotGg | `Manager.daml:582`, `:741`; `Governance.daml:329` | gg properties | holds |
| transferSenderIsNotGg | `Cip56.daml:109` | gg properties | holds |
| two of the three above | | gg properties | holds |
| all three above | | Inv_GgAuthorityReachesOnlyAllowedActions | violated |
| transceiverEmitterIsThisDeployments | `Manager.daml:627`, `:1005` | Inv_NoForeignMessage | violated |
| lockedLedgerBelongsToThisDeployment | `Manager.daml:419` | Inv_HonestReservesUnchanged, Inv_HonestReservesCoverLedgers | violated |
| inboundEmitterIsConfiguredPeer | `Manager.daml:540` | Inv_HonestReservesUnchanged, Inv_NoForeignMint | violated |
| depositPreapprovalMatchesInstrument | `Manager.daml:1274` | Inv_NoForeignMint | violated |
| rotateRequiresCanonical | `Manager.daml:935` | Inv_NoForeignMint | violated |
| registerByVaaRequiresCanonical | `Governance.daml:193` | Inv_NoForeignMint | holds |
| registerBodyRequiresCanonical | `Governance.daml:285` | Inv_NoForeignMint | holds |
| both register pins | | Inv_NoForeignMint | violated |
| burnMintSetFactoryNeedsGg | `Manager.daml:693` | Inv_NoForeignMint | holds |
| setFactoryRequiresCanonical | `Manager.daml:698` | Inv_NoForeignMint | holds |
| both SetFactory pins | | Inv_NoForeignMint | violated |

Load-bearing single checks:

- `Manager.daml:627` and `:1005`, the emitter pin. Without it, a Transfer on mA publishes on an honest emitter.
- `Manager.daml:419`, the ledger pin. Without it, a Transfer on mA credits the ledger of mQ.
- `Manager.daml:540`, the inbound peer check.
- `Manager.daml:1274`, the preapproval instrument. Without it, Mint on mBA mints bmH.
- `Manager.daml:935`, the canonical factory check on `SetFactoryByVaa`. The VAA does not carry the factory. Thus any executor can relay a valid rotation VAA with an attacker factory.

Redundant groups:

- The custody triple: `nttCustody` as custodian, the ensure clause, and the sender check. Each one alone keeps gg out of registry code.
- The two register pins.
- The gg controller on burn/mint SetFactory and its canonical check.

## Hardening note

`Manager.daml:935` is the only barrier that stops an executor from replacing the factory on `SetFactoryByVaa`. A second guard makes it fail-safe. One option: commit the factory in the `RotateToCanonicalFactory` VAA payload.

## Limits

- Small bounds: 5 managers, 4 instruments, 5 parties, balances up to 3. Part B gives the unbounded proof.
- One effect for each call. The effect list is complete only for authority sets without gg or `nttCustody`. This covers each run that holds.
- Not in the model: package upgrades, contention between transactions, topology changes.
- A user who calls Transfer on an attacker manager gives the attacker registry the authority of that user. This is normal CIP-56 registry trust and is outside the isolation scope.

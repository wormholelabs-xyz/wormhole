# Audit: Splice Amulet 0.10.2 against VettedBodiesKeep

## Result

Splice Amulet 0.10.2 satisfies `VettedBodiesKeep` on the three NTT paths that give nttCustody authority to `TransferFactory_Transfer`:

- `Release` (`Manager.daml:1093`, caller: the executor).
- `ConsolidateCustody` (`Manager.daml:1141`, caller: any party).
- The merge in `Transfer` (`Manager.daml:963`, caller: the user).

While nttCustody authority is in scope, Amulet runs no code that the caller selects. It archives only the input holdings. The canonical CoinFactory (`CantonExamples/tokens/cip0056`) also passes.

Source root: `wt/vendor/splice-0.10.2/daml/splice-amulet/daml/Splice/`.

## Authority in scope

- `TransferFactory_Transfer` runs on `ExternalPartyAmuletRules` (signatory dso). The body holds dso and nttCustody (`transfer.sender`).
- The V1 entry passes `actors = [transfer.sender]` (`ExternalPartyAmuletRules.daml:139-140`). It checks the actors at `:367`.
- Inside `TransferPreapproval_SendV2`, the receiver and the preapproval provider are also in scope (`AmuletRules.daml:2173`).

## Contract ids from the context

Each context entry decodes through `FromAnyValue (ContractId t)`. That instance needs `Template t` and does only `coerceContractId` (`TokenApiUtils.daml:346-347`). Thus each id is a contract id of a concrete Splice template. The engine checks the template id at the first fetch or exercise. `fetchChecked` also checks the dso, owner or provider fields (`Util.daml:72-77`). Each of these templates has dso as a signatory, thus the caller cannot make a false one.

| Context key or argument | Read at | Use | Pinned | Authority in scope |
|---|---|---|---|---|
| `external-party-config-state` | `AmuletRules.daml:2467` | `fetchChecked ForDso @ExternalPartyConfigState` (`:2468`, `:1353`) | Template and dso | dso, nttCustody |
| same id, as event log | `:1373`, exercise at `:1253` | Interface `EventLog` on the dso-signed `ExternalPartyConfigState`. The body only checks the admin field (`ExternalPartyConfigState.daml:39-45`) | Splice code | dso, nttCustody |
| `transfer-preapproval` | `ExternalPartyAmuletRules.daml:375` | `fetchChecked (ForOwner dso receiver) @TransferPreapproval` (`:377`). Template exercise `TransferPreapproval_SendV2` (`:492`) | Template, receiver and dso | dso, nttCustody, receiver, provider |
| `featured-app-right` | `AmuletRules.daml:2452` | `fetchReferenceData (ForOwner dso provider) @FeaturedAppRight` (`:1359`). It only creates a `FeaturedAppActivityMarker` (`:1676-1682`) | Template and provider | as above |
| `open-round` | `ExternalPartyAmuletRules.daml:415` | `fetchChecked ForDso @OpenMiningRound` (`:421`) | Template | dso, nttCustody |
| `transfer.inputHoldingCids` | `TwoStepTransfer.daml:52-62` | `fetchCheckedInterface @Holding` (`:55`), then a template exercise or a template-typed `fetchAndArchive` (`AmuletRules.daml:1412`) | Archive is template-pinned | dso, nttCustody |

Other inputs that the caller controls:

- `extraArgs.meta`: the V1 factory path does not read it.
- Disclosed contracts: they only make contracts visible. Each use goes through the pinned fetches above.
- `executeTransfer'` creates the receiver and change holdings (`AmuletRules.daml:1690-1715`). It archives only the inputs (`:1412`).

## Branches on the NTT paths

- `ConsolidateCustody` and the `Transfer` merge (receiver nttCustody): self-transfer branch (`ExternalPartyAmuletRules.daml:447-466`). The featured app right is off (`AmuletRules.daml:2459-2461`).
- `Release` without a preapproval: two-step branch (`:468-485`). It returns Pending. NTT aborts at `Cip56.daml:122`.
- `Release` with a preapproval from the executor: `:487-505`. The executor can only select the dso-signed preapproval of the recipient. The executor controls only one effect: whether the provider gets an activity marker.
- `Release` to a special receiver (`lockManagerParty`, `trafficPurchaseReceiver`): both branches need a memo in `transfer.meta`. NTT sends `emptyMetadata` (`Cip56.daml:116`). The parsers fail (`GovernanceLock/Request.daml:474`, `DecentralizedSynchronizer.daml:114-115`). Only that `Release` aborts.

## CoinFactory baseline

- Inputs: `fetchFromInterface @Coin`, then owner and instrument checks before the archive (`CoinTransfer.daml:134-144`).
- Preapproval: coerced to the concrete `TransferPreapproval` template (`:20-24`). Template exercise `TransferPreapproval_Receive` (`:166`). It only creates a Coin (`:39-49`).
- Burn/mint inputs are pinned to Coin (`CoinFactory.daml:36-43`).

## Notes

- The interface fetch of inputs runs the pure `view` of a holding that nttCustody owns. It can only abort.
- The executor of a `Release` controls the activity marker of the preapproval provider. This affects reward attribution only.
- This result applies to splice-amulet 0.10.2 only. Do the audit again when the vetted factory package changes.

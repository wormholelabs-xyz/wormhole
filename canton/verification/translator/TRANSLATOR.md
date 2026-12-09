# Daml-LF to Lean 4 translator

## Purpose

The translator reads the Daml-LF packages of a DAR and writes Lean 4 code.
The Lean code has the same behavior as the Daml code that Canton runs.
Proofs about the Lean code then apply to the deployed Daml code.
The phase 1 hand models stay as the specification.
Refinement theorems connect the generated code to the hand models.

## Components

| Path | Function |
| --- | --- |
| `translate.py` | Command line entry point. |
| `lf/protobuf_wire.py`, `lf/proto_schema.py`, `lf/decode.py` | Protobuf decoder for Daml-LF 2. It uses the Python standard library only. |
| `lf/ast.py`, `lf/types.py`, `lf/walk.py` | Daml-LF syntax tree, type operations and dependency walk. |
| `lf/lean_*.py` | Lean back end: names, types, expressions, programs. |
| `lean/DamlLF/` | Hand-written runtime: values, builtins, ledger, crypto runtime, rewrite lemmas. |
| `lean/Generated/Core/` | Generated Lean for core 0.15.0 and its dependencies. |
| `lean/Generated/Ntt/` | Generated Lean for NTT 0.13.0, genesis and their dependencies. |
| `lean/Differential/` | Lean programs for the differential tests. |
| `lean/Refinement/` | Refinement theorems against the phase 1 hand model. |
| `differential/` | Differential runner, choice scenarios and the Daml Script harness. |
| `audit_proofs.sh` | Proof gates: forbidden proof escapes and the axiom set. |

## Semantics of the translation

| Daml-LF | Lean |
| --- | --- |
| Pure value of type `τ` | `DamlLF.M τ`, where `M` is `Except DamlError`. |
| Function `a -> b` | `a → DamlLF.M b`. A failure can occur at each application. |
| Type abstraction | `∀ (a : Type) [DamlType a], DamlLF.M τ`. |
| Type variable of a higher kind | An explicit instance family argument. Each call passes `(fun _ _ => inferInstance)`. |
| Term variable `x` | `xᵥ`. The suffix keeps term names apart from type names. |
| Record, variant, enum | Lean `structure` or `inductive`. |
| Recursive value group | A `mutual` block with a `fuel : Nat` argument. Fuel `0` gives the error `outOfFuel`. |
| `Update τ` | `ReaderT UpdateContext (StateT LedgerState M) τ`. |
| Template | A record, a precondition, signatories, observers and one body for each choice. |
| Interface call | A dispatch table entry. A proof can use an arbitrary implementation. |
| `keccak256`, `secp256k1` | `opaque` constants. `@[implemented_by]` gives a pure Lean version for execution. |

Generated code is computable.
The differential tests run it with `lake env lean --run`.
The crypto builtins have no definition in proofs.
Proofs use them through hypotheses, as in phase 1.

## Coverage

The decoder reads every construct in the core DAR and its dependencies.
The back end translates every value, type, template and choice of core 0.15.0.
The generated core builds with zero errors and zero warnings.

The back end also translates every value, type, template and choice of NTT 0.13.0.
NTT needs no construct that core does not use.
NTT uses 8 interfaces, 28 interface methods, 17 templates, 90 choices and `Numeric 10`.
A call to an interface method on a template that is not a known implementer goes to a foreign instance slot.
The generated NTT builds with zero errors and zero warnings.

The output order is independent of the Python hash seed.
The back end sorts definitions with the same module and name in different packages by package ID.

The back end rejects these constructs with `UnsupportedExpression`:

- contract keys;
- `unsafe_from_required_interface`;
- `exercise_interface` with a guard;
- experimental builtins;
- recursive type synonyms.

Core, NTT and their dependencies use none of these constructs.

## Builtins

The runtime has 50 builtins:

- comparison: `EQUAL`, `LESS`, `LESS_EQ`, `GREATER`, `GREATER_EQ`, `EQUAL_LIST`;
- Int64: `ADD`, `SUB`, `MUL`, `DIV`, `MOD`, `INT64_TO_TEXT`, with overflow as an error;
- Numeric: `ADD`, `SUB`, `MUL`, `DIV`, `CAST`, `INT64_TO_NUMERIC`, `NUMERIC_TO_INT64`, `NUMERIC_TO_TEXT`;
- Text: `APPEND`, `EXPLODE`, `IMPLODE`, `TEXT_TO_CODE_POINTS`, `CODE_POINTS_TO_TEXT`, `TEXT_TO_HEX`;
- crypto: `KECCAK256_TEXT`, `SECP256K1_WITH_ECDSA_BOOL`;
- party and contract ID: `PARTY_TO_TEXT`, `TEXT_TO_PARTY`, `CONTRACT_ID_TO_TEXT`, `COERCE_CONTRACT_ID`;
- time: `TIMESTAMP_TO_TEXT`, `DATE_TO_TEXT`, `DATE_TO_UNIX_DAYS`, `UNIX_DAYS_TO_DATE`, `TIMESTAMP_TO_UNIX_MICROSECONDS`, `UNIX_MICROSECONDS_TO_TIMESTAMP`;
- folds: `FOLDL`, `FOLDR`;
- maps: `TEXTMAP_EMPTY`, `TEXTMAP_LOOKUP`, `TEXTMAP_TO_LIST`, `GENMAP_EMPTY`, `GENMAP_INSERT`, `GENMAP_LOOKUP`, `GENMAP_DELETE`, `GENMAP_KEYS`, `GENMAP_VALUES`, `GENMAP_SIZE`;
- `ERROR`.

The back end rejects a builtin that is not in this list.
Core and NTT use no other builtin.
`SHA256_TEXT` and the remaining Daml-LF builtins are not in the runtime.

## Differential results

Run `differential/run_translator_differential.sh`.
The runner does these steps:

1. It regenerates the Lean from the core and NTT DARs. Then it compares the result with the committed trees.
2. It builds the Lean.
3. It runs the generated `parseVAA` and `parseGovernance` on the Go vectors.
4. It runs 51 choice scenarios on the Daml Script IDE ledger.
5. It runs the same scenarios through the generated choices and compares the outcomes.
6. It changes one Daml outcome and makes sure that step 5 fails.
7. It runs 47 NTT cases on the Daml Script IDE ledger.
8. It runs the same NTT cases through the generated Lean. Then it compares the outcomes and does a mutation check.
9. It runs 29 NTT choice steps on the Daml Script IDE ledger and records each transaction tree.
10. It runs the same steps through the generated Lean ledger runtime. It compares the outcomes and the transaction trees with step 9.
11. It disables the pin at `Manager.daml:540` in a copy of the generated Lean. Then it makes sure that step 10 fails.
12. It compiles `Refinement/NttPins.lean` against the same copy. Only the `Manager.daml:540` lemma `ranOk_verifyInboundTransfer` must fail. Lean keeps a failed theorem as `sorryAx`, so the theorems that use it do not show an error.

The runner builds the NTT DAR from a copy of `NTT_CANTON_DIR`.
It writes nothing to that directory.

Results on core 0.15.0 and NTT 0.13.0:

| Test | Result |
| --- | --- |
| VAA parser vectors | 164 of 164 agree (16 accept). |
| Governance parser vectors | 63 of 63 agree (14 accept). |
| Choice scenarios | 51 of 51 agree. |
| Core mutation check | Step 5 fails as expected. |
| NTT cases | 47 of 47 agree (27 decoded, 20 rejected). |
| NTT mutation check | Step 8 fails as expected. |
| NTT choice steps | 29 of 29 agree (22 accepted, 7 rejected, 217 tree lines). |
| Generated-Lean pin mutation | Step 10 fails as expected. |
| Pin proofs on the mutation | Only `ranOk_verifyInboundTransfer` fails. |

The choice scenarios use `ParseAndVerifyVAA`, `SubmitGovernance` and `VerifyAndConsume`.
They include bad signatures, a short quorum, unsorted indices, an expired set, a replay, a wrong namespace and a wrong consumer.
A Lean rejection must give a message that the Daml rejection message contains.

The NTT cases use six wire codecs and four amount conversions.
The codecs are NativeTokenTransfer, NttManagerMessage, WormholeTransceiverMessage, NTT governance, TransceiverRegistration and TransceiverInit.
The conversions are `trimToDecimals`, `untrimToDecimals`, `untrimToDecimal` and `trimmedToDecimal`.
Each case compares the encoded hex, the `Show` text, the error message and the Decimal text.

The NTT choice steps are in `ChoiceScenarios.daml` and `Differential/NttChoices.lean`.
They use these choices:

- `RegisterManager` and `RegisterManagerByVaa`;
- `SetPeer`, `SetFactory`, `SetFactoryByVaa`, `ProposeAdminTransfer` and `AcceptAdminTransferByVaa`;
- `Transfer` in lock mode and in burn mode;
- `Release`, `Mint` and `ConsolidateCustody`;
- `TopUpCustody`, `ReplaceCustodyByDonation`, `ReplaceCustodyHoldings` and `AdoptCustodyHoldings`;
- `SetPaused`.

Seven steps make each load-bearing pin reject:

| Pin | Step |
| --- | --- |
| `Manager.daml:419` | `Release` with a ledger of a different manager. |
| `Manager.daml:540` | `Release` from an emitter that is not the peer transceiver. |
| `Manager.daml:627` | `SetPeer` with an emitter of a different manager. |
| `Manager.daml:935` | `SetFactoryByVaa` with a factory that is not canonical. |
| `Manager.daml:1005` | `Transfer` with an emitter of a different manager. |
| `Manager.daml:1274` | `Mint` with a deposit pre-approval of a different manager. |
| `Cip56.daml:109` | `Transfer` with the guardian governance party as sender. |

Each tree line gives the depth, the created template or the exercised template and choice.
The last step compares the balances of all coins, ledgers and managers.

## Refinement status

| Theorem | Statement | Status |
| --- | --- | --- |
| `Refinement.verifyVAA_refines` | The generated `verifyVAA` always returns a result. The result is `Right ()` exactly when the hand model `VaaGovernance.verifyVAA` returns `ok ()`. | Proven. |
| `Refinement.generatedSignatureCheck_agrees` | The same property for `verifyGuardianSignature`. | Proven. |
| `Refinement.checkIsStrictlyAscending_refines` | The generated check is equal to the hand model check. | Proven. |
| `Refinement.isActiveAt_eq`, `truncateToWholeSecond_eq`, `quorum_eq` | The generated time and quorum functions are equal to the hand model functions. | Proven. |
| `Refinement.consumeDigestIntoTrieNode_refines` | The generated `consumeDigestIntoTrieNode` gives the outcome of `ReplayRegistry.consumeDigestIntoTrieNode` under the abstraction `hexOf`. Refer to the list after this table. | Proven. |
| `Refinement.generatedConsume_rejects_malformed_digest_text` | A digest text that is not 64 lowercase hex characters gets the malformed-digest `Left`. | Proven. |
| `Refinement.exists_digest_of_wellFormed_digest_text` | Each digest text of 64 lowercase hex characters is `hexOf` of a 64-nibble list. | Proven. |
| `Refinement.generated_split_has_16_children_and_cover` | A generated split gives 16 children. One child has the covering prefix. | Proven. |
| `Refinement.applyGovernance_refines` | For each of the four governance actions, the generated `applyGovernance` agrees with the hand model `VaaGovernance.applyGovernance`. See the outcome relation below. | Proven. |
| `Refinement.checkGuardianAddressesAreWellFormed_agrees`, `checkGuardianSetMembersAreWellFormed_agrees`, `guardianSetMembersWithKnownKeys_agrees` | The generated guardian set checks and the key lookup agree with the hand model. | Proven. |
| `Refinement.governanceOutcomeFor_refines` | The generated `governanceOutcomeFor` agrees with the hand model `VaaGovernance.governanceOutcomeFor` under `OutcomeAgrees` and the abstraction `handGovernanceOutcome`. | Proven, with the parser hypothesis below. |
| `Refinement.currentGuardianSetOf_present`, `currentGuardianSetOf_absent`, `pruneStoredGuardianSets_generated`, `handGuardianSets_pruned` | The generated guardian set lookup and prune agree with the hand model. | Proven. |
| `Refinement.checkGovernanceKeepsGenesisFields_agrees`, `checkOnlySetMessageFee_agrees`, `checkGovernanceBoundsGuardianSets_agrees` | The three generated post-checks agree with the hand model checks. | Proven. |

The abstraction of `consumeDigestIntoTrieNode_refines` is as follows:

- `hexOf` changes a nibble list to lowercase hex `Text`, one character for each nibble.
- `suffixSetOf` changes a nibble-list suffix list to a `DA.Set` value with the same order.
- A grown node agrees when the generated set has the same members as the hand list.
- A split agrees when each of the 16 generated children agrees with the hand child at the same position.
- An `assertMsg` failure agrees when the generated `Left` has the Daml message.
- A `parseHexTextOrAbort` failure agrees with a thrown `GeneralError`.

The hypotheses of `consumeDigestIntoTrieNode_refines` are:

- `checkTrieNodeShapeIsWellFormed`: the template `ensure` of the node is true.
- `SuffixesAreSorted`: the suffix list is in ascending `Text` order. Each `DA.Set` value has this order.
- The digest has at most 2^63 - 1 nibbles. `T.length` gives an `Int64`, and Daml also fails on longer text.
- The node has at most 999999 suffixes. `Set.toList` uses `zip`, and the translator fuel is 1000000.
  Part D (`part-d/lean`, `node_holds_at_most_190`) proves that a reachable node holds at most 190 suffixes.

The hypotheses of `verifyVAA_refines` are:

- `GeneratedCryptoAgrees crypto`: the generated crypto wrappers succeed and give the values of the hand model primitives;
- `VerifyVaaInputsInRange`: the input bounds that the generated code needs:
  - fewer than 1000000 guardians;
  - fewer than 1000000 signatures;
  - signature indices in the Int64 range;
  - timestamps in the Daml-LF range.

The theorem ignores error messages.
The hand model uses shorter messages than the Daml code.

`applyGovernance_refines` uses the relation `OutcomeAgrees`:

- when the hand model accepts, the generated code returns `Right` with a state;
- the function `handCoreState` maps that state to the state of the hand model;
- when the hand model rejects, the generated code returns `Left` or a Daml-LF error.

The hypotheses of `applyGovernance_refines` are:

- `GeneratedCryptoAgrees crypto`, as for `verifyVAA_refines`;
- `ApplyGovernanceInputsInRange`, which applies only to a guardian set upgrade:
  - the current guardian set index plus 1 is in the Int64 range;
  - the time of the call and the expiry of the replaced set are in the Daml-LF range;
  - the count of new guardian keys and each address length are at most the Int64 maximum;
  - each stored public key length is at most the Int64 maximum.

The Daml-LF length builtin counts with Int64 addition.
The text and list bounds make sure that this count does not overflow.

The hypotheses of `governanceOutcomeFor_refines` are:

- `GeneratedCryptoAgrees crypto`, as for `verifyVAA_refines`;
- `GeneratedParsersAgree parsers`: the generated `parseVAA` and `parseGovernance` agree with `WireFormatParsers`:
  - when both parsers succeed, the abstraction of the generated value is equal to the hand value;
  - when one parser fails, the other parser also fails;
- `GovernanceOutcomeInputsInRange`, the input bounds that the generated code needs:
  - the time of the call and the expiry of a replaced guardian set are in the Daml-LF range;
  - the stored guardian sets have strictly ascending keys and expiry times in the Daml-LF range;
  - the count of stored guardian sets is at most 999990;
  - the parsed VAA satisfies `VerifyVaaInputsInRange` for the current guardian set;
  - the parsed action satisfies `ApplyGovernanceInputsInRange`.

The parser hypothesis is not a proof.
The generated parsers do byte-level decoding, and `WireFormatParsers` is an abstract interface.
The count bound keeps two inserts and the map builtins below the fuel of 1000000.
`applyGovernance_keeps_guardianSetsWellFormed` proves that `applyGovernance` keeps the key order and the expiry range.

### NTT child actions

`Refinement/NttLedgerEmits.lean` relates generated NTT choices to `Emits` in `lean/DamlLedger/DamlLedger/Conformance.lean`.
`Refinement/UpdateRun.lean` gives run lemmas for the `Update` monad.
Each lemma splits a successful run of a composite into successful runs of its parts.

| Theorem | Statement | Status |
| --- | --- | --- |
| `credit_refines_emits` | A successful `LockedLedger.Credit` run logs one `LockedLedger` creation. `Emits` allows this child (`ledgerSucceeds`). | Proven. |
| `debit_refines_emits` | The same property for `LockedLedger.Debit`. | Proven. |
| `setCustodyHoldings_refines_emits` | The same property for `LockedLedger.SetCustodyHoldings`. | Proven. |
| `recordConsolidation_refines_emits` | The same property for `LockedLedger.RecordConsolidation`. | Proven. |
| `setAdmin_refines_emits` | The same property for `LockedLedger.SetAdmin`. The new admin is the choice argument. | Proven. |
| `ledgerChoiceControllers` | The generated controllers of the five choices are the guardian governance party. The model gives the same controllers. | Proven. |

The conclusion `RecreatesLedgerWithinEmits` states these facts:

- the run adds exactly one event to the log;
- the event creates a `LockedLedger` with the guardian governance party as its only signatory;
- the new contract keeps the guardian governance party and the manager address;
- the abstract creation satisfies `Emits` for the abstract choice.

The hypotheses are:

- the generated body, applied to the contract id, the payload and the argument, gives an action;
- the action runs to a result on the ledger state.

The abstraction maps parties with `partyCode` and manager addresses with `addressCode`.
The theorems apply to all values of these two maps.

`Refinement/DirectChildren.lean` and `Refinement/NttManagerEmits.lean` cover the other NTT choices with gg or nttCustody authority.
`DirectChildrenWithin allowed update` states these facts for each successful run of `update`:

- the run only appends events to the log;
- each new event is at the depth of the run or deeper;
- each new event at the depth of the run satisfies `allowed`.

The events at the depth of the run are the direct children of the choice body.
The events of a nested choice body are deeper.
`ComputedChildrenWithin` states the same property for each update that an `M` computation returns.

The `children_step` tactic proves this property for a generated choice body.
It applies one lemma for each ledger operation and unfolds generated definitions when necessary.
`exerciseTemplate_within` and `createTemplate_within` require the logged event to satisfy `allowed`.
`foldr_computed` covers `mapA` and `forA` on `Update`.

`ChildKinds exercises creates` is the `allowed` predicate of a choice.
An exercise must match a template and choice entry, from the child kinds in `emits_kinds.json`.
An entry with no template is an interface choice.
A creation must satisfy `creates`.

| Theorem | Direct children | Status |
| --- | --- | --- |
| `setFactoryByVaa_children_within_emits` | The two `CoreState` choices. One `NttManager` creation: same deployment, admin, reserve custodian; new factory. | Proven. |
| `setFactory_children_within_emits` | One `NttManager` creation: same deployment, admin, reserve custodian; new factory. | Proven. |
| `setPeer_children_within_emits` | `PublishMessage`. One `NttManager` creation: same deployment, admin, reserve custodian, factory. | Proven. |
| `transfer_children_within_emits` | `PublishMessage`, `LockedLedger.Credit`, `BurnMintFactory_BurnMint`, `TransferFactory_Transfer`. | Proven. |
| `release_children_within_emits` | The two `CoreState` choices, `LockedLedger.Debit`, `TransferFactory_Transfer`. | Proven. |
| `mint_children_within_emits` | The two `CoreState` choices, `DepositPreapproval.Deposit`. | Proven. |
| `deposit_children_within_emits` | `BurnMintFactory_BurnMint`. | Proven. |
| `acceptAdminTransferByVaa_children_within_emits` | The two `CoreState` choices, `NttManager.TransferAdmin`. | Proven. |
| `acceptAdminTransfer_children_within_emits` | `NttManager.TransferAdmin`. | Proven. |
| `consolidateCustody_children_within_emits` | `LockedLedger.RecordConsolidation`, `TransferFactory_Transfer`. | Proven. |
| `topUpCustody_children_within_emits` | `LockedLedger.SetCustodyHoldings`, `TransferFactory_Transfer`. | Proven. |
| `replaceCustodyByDonation_children_within_emits` | `LockedLedger.SetCustodyHoldings`, `TransferFactory_Transfer`. | Proven. |
| `replaceCustodyHoldings_children_within_emits` | `LockedLedger.SetCustodyHoldings`. | Proven. |
| `adoptCustodyHoldings_children_within_emits` | `LockedLedger.SetCustodyHoldings`. | Proven. |
| `transferAdmin_children_within_emits` | `LockedLedger.SetAdmin`, `LockedLedger.SetCustodyHoldings`, `TransferFactory_Transfer`, an `NttManager` creation. | Proven. |
| `registerManager_children_within_emits` | `PublishMessage`, `RegisterEmitter`, `ClaimGuardianGovernanceReplayRoot`. Creations of `NttGovernance`, `LockedLedger`, `NttManager`. | Proven. |
| `registerManagerByVaa_children_within_emits` | The `RegisterManager` children and the two `CoreState` choices. | Proven. |

No generated body has a direct child that `Emits` does not allow.
The `CoreState` choices are `GetGuardianGovernance` and `VerifyAndConsumeGuardianGovernanceVAA`.
The theorems hold for all values of `self`, `this` and the choice argument.

### Load-bearing pins

An exercised event records the exercised contract id, its stored payload and the encoded choice argument.
The differential gives the same trees before and after this change.

`RanOk action result` states that a run of `action` gave `result`.
`bind_within_after` gives this fact to the continuation of a bind, and `children_step` uses it at each bind.
`exerciseInterfaceChoice_within` gives the controllers computation of an interface choice.
In `Refinement/NttPins.lean`, the `harvest_facts` tactic changes each `RanOk` fact to a plain form:

- a fetch gives `FetchedAs templateId target payload`: a fetch of `target` returned `payload`;
- an assertion gives `condition = .ok true`;
- `resolveLedger`, `requireCanonicalFactory` and `verifyInboundTransfer` give the facts of their assertions.

Each pin is the pinned-argument premise of an `Emits` rule in `DamlLedger/Conformance.lean`.
The theorems hold for all values of `self`, `this` and the choice argument.

| Pin | `Emits` rule | Statement |
| --- | --- | --- |
| `Manager.daml:419` | `managerWritesLedger` | Each `LockedLedger` choice is on a ledger that `resolveLedger` fetched. The ledger has the gg and the address of the manager. |
| `Manager.daml:540` | None | Each direct child that is not a `CoreState` exercise comes after the peer check. |
| `Manager.daml:627` | `managerPublishes` | `PublishMessage` is on a fetched emitter of the gg, with the transceiver emitter id of the manager. |
| `Manager.daml:1005` | `managerPublishes` | The same statement for `Transfer`. |
| `Manager.daml:935` | `managerRotatesFactory` | Each created `NttManager` has a factory that `requireCanonicalFactory` accepted. |
| `Manager.daml:1274` | `managerDeposits` | `Deposit` is on a fetched pre-approval of the recipient for the instrument of the manager. |
| `Cip56.daml:109` | `managerSpendsReserve`, `managerTakesDeposit` | No `TransferFactory_Transfer` child has the gg of the manager as a controller. |

The peer check of `Manager.daml:540` compares the emitter of the consumed VAA with the configured peer transceiver.
The `Pins` fields are `ledgerIsOwn`, `transceiverEmitterIsOwn`, `canonicalFactoryOnRotation`, `depositInstrumentIsOwn` and `transferSenderIsNotGuardianGovernance`.

The theorems are:

- `Manager.daml:419`: `*_writes_own_ledger` for seven choices. The choices are `Transfer`, `Release`, `ConsolidateCustody`, `TopUpCustody`, `ReplaceCustodyByDonation`, `ReplaceCustodyHoldings` and `AdoptCustodyHoldings`.
- `Manager.daml:540`: `release_pays_out_only_from_configured_peer` and `mint_pays_out_only_from_configured_peer`.
- `Manager.daml:627`: `setPeer_publishes_on_own_transceiver` and `setPeerByVaa_publishes_on_own_transceiver`.
- `Manager.daml:1005`: `transfer_publishes_on_own_transceiver`.
- `Manager.daml:935`: `setFactoryByVaa_commits_canonical_factory`.
- `Manager.daml:1274`: `mint_deposits_on_own_instrument`.
- `Cip56.daml:109`: `*_transfer_sender_is_not_guardianGovernance` for the seven choices above and `TransferAdmin`.

The creation checks go past the template id:

- `transferAdmin_creates_successor` (`managerTransfersAdmin`): the new `NttManager` is the same deployment, with the new admin and the same factory. Its reserve custodian is the custodian for the new admin.
- `registerManager_registers_under_own_root` and `registerManagerByVaa_registers_under_own_root`:
  - the new `NttManager` has the gg, the custody party and the next id of the root (`governanceCreatesManager`);
  - the new `NttManager` has epoch 0 and no pending admin;
  - the new `LockedLedger` has the gg of the root (`governanceCreatesLedger`);
  - the new root keeps the gg and the custody party (`governanceSucceeds`);
  - the next id of the new root is the next id of the root plus 1;
  - `TransceiverInit` is on a fetched emitter with the gg of the root as owner and gg (`governancePublishesTransceiverInit`).

A `FetchedAs` fact is about the payload that the fetch returned.
`DamlLedger` keeps one contract for each contract id (`World.store`).
Thus the exercised contract is the fetched contract.

`withBodyAuthorizers` keeps the parent's events and puts each event of a nested body below the parent.
This has no effect on bodies that use the ledger operations of `Ledger.lean`.
The differential gives the same trees before and after this change.

`AxiomAuditNtt.lean` audits these theorems.
The core and NTT generated trees share structure names, so one file cannot import the two trees.

The proof gates are:

- no `sorry`, `admit`, `native_decide` or `axiom` declaration;
- each theorem depends only on `propext`, `Classical.choice` and `Quot.sound`.

Run `audit_proofs.sh` to check the gates.

## Trust base

The translator removes these items from the trust base:

- the manual transliteration of `verifyVAA`, `verifyGuardianSignature`, `checkIsStrictlyAscending`, `isActiveAt` and `quorum` in the phase 1 hand model;
- the assumption that the hand model and the Daml code agree on these functions.

The translator adds these items to the trust base:

- the protobuf decoder and the Lean back end;
- the hand-written runtime semantics of the 50 builtins and of the ledger operations;
- the crypto runtime in `CryptoRuntime.lean`, for execution only;
- the Lean compiler for the differential runs.

The differential tests check the decoder, the back end and the runtime against Canton.
They do not prove them.

## Remaining gaps

1. The replay trie consume choices have no refinement theorem for the ledger part.
   `consumeDigestIntoTrieNode` has a refinement theorem.
   The two pure checks of `createTrieConsumeResult` have a proof.
   The `create` and `archive` steps of the choice bodies have no proof.
2. `governanceOutcomeFor_refines` uses the hypothesis `GeneratedParsersAgree`.
   No theorem links the generated `parseVAA` and `parseGovernance` to the byte-level wire format.
3. The ledger model in `Ledger.lean` does not model hosting, disclosure or party replication.
4. The pin theorems use the `DamlLedger` rule of one contract for each contract id.
   The runtime does not prove that a stored payload stays the same between a fetch and an exercise.
   A foreign interface instance can change the ledger state in `runForeign`.
   Other limits of the pin theorems:
   - `TransferAdmin` exercises `SetAdmin` on the ledger that `SetCustodyHoldings` returns. No pin theorem covers this target.
   - `setFactoryByVaa_commits_canonical_factory` states that `requireCanonicalFactory` accepted the factory. No theorem relates this to `W.store newFactory = some (.canonicalCoinFactory gg)`.
   - The `RegisterManager` checks do not cover the manager address, the namespace, the factory, the instrument or the transceiver emitter id.
   - No theorem maps runtime events to `DamlLedger` transaction nodes. The pin table gives the relation.
5. The NTT choice differential has no step for `SetPausedByVaa`, `SetPeerByVaa`, `ProposeAdminTransferByVaa`, `RetractAdminTransfer` and `Revoke`.
6. A Daml `error` stops the whole Daml Script. The differential cannot include such a case, for example a `configEpoch` of 2^63.
7. Fuel is an upper bound on recursion depth. A run that hits the bound gives `outOfFuel`, and Canton gives a result.
   No differential scenario reaches the bound.

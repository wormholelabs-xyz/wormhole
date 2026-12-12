----------------------------- MODULE CoreLedger -----------------------------
(***************************************************************************)
(* Daml ledger model of the Wormhole core bridge on Canton                 *)
(* (canton/core, integration/canton 2fa9782f3). Properties P9 and P10 of   *)
(* the formal-verification plan.                                           *)
(*                                                                         *)
(* The active contract set is a bag of contract records: identical         *)
(* contracts are interchangeable, the multiplicity is kept. A failed       *)
(* transaction has no effect, so each action models one successful         *)
(* top-level transaction; its guard is the conjunction of every Daml       *)
(* assert, ensure, activeness and authorization check on its path.         *)
(*                                                                         *)
(* Authorization (Daml-LF): an exercise needs its controllers in the       *)
(* current authority; a create needs its signatories; a fetch needs one    *)
(* stakeholder. Inside a choice body the authority is the signatories of   *)
(* the exercised contract plus the choice controllers.                     *)
(*                                                                         *)
(* TRUST ASSUMPTION (NTT): NTT package bodies are not in this repository.  *)
(* Every result assumes that an NTT body uses guardianGovernance authority *)
(* only to exercise VerifyAndConsumeGuardianGovernanceVAA and              *)
(* ClaimGuardianGovernanceReplayRoot (NttCallerStep, with every argument   *)
(* chosen by the adversary). An NTT body that exercises                    *)
(* ConsumeGuardianGovernanceDigest directly, archives a gg-signed contract *)
(* or creates one is outside the model.                                    *)
(***************************************************************************)
EXTENDS Integers, Sequences, FiniteSets, Bags, TLC

CONSTANTS
    OperatorMode,            \* "adversarial" or "offline"
    NttCallerEnabled,        \* honest NTT bodies exercise the two gg-controlled core choices
    PinChecksEnabled,        \* FALSE only in the all-pins mutation configs: drops every gg pin (GgPinNames)
    DisabledPins,            \* per-pin mutation: names of the pins and guards dropped (AllPinNames)
    VictimEnabled,           \* honest integrator "victim", distinct from every adversary party
    EnabledGroups,           \* action groups of this configuration
    EnabledVaaNames,         \* subset of the VAA catalog
    ShadowTemplates,         \* templates the adversary may create directly
    ClaimConsumers,          \* integrator consumers of ClaimReplayRoot
    MaxTime,                 \* abstract clock bound
    GuardianSetExpiry,       \* guardianSetExpirySeconds, in clock ticks
    MaxStoredGuardianSets,   \* maxStoredGuardianSets
    MaxEmitterId,            \* maxEmitterId
    MaxEmitterSequence,      \* maxEmitterSequence
    MaxOnboardingFee,        \* maxOnboardingFee
    SplitThreshold,          \* replayNodeSplitThreshold
    OperatorFeeCandidates    \* fees the fee admin may submit, in and out of bounds

VARIABLES
    acs,                 \* bag of active contracts
    now,                 \* ledger time; only rises
    violations,          \* names of the step properties a transition broke
    everConsumed,        \* history: <<trieKey, digest>> consumed in a real-gg trie
    appliedGovernance,   \* history: digests of governance VAAs applied to the real CoreState
    rootedTries,         \* history: keys of real-gg tries whose root was created
    issuedEmitters,      \* history: <<owner, emitterId>> of real-gg emitters
    retiredEmitters,     \* history: <<owner, emitterId>> of retired real-gg emitters
    publishedMessages,   \* history: <<owner, emitterId, sequence>> with registrar real gg
    victimAccepted       \* history: <<namespace, digest>> the victim accepted through VerifyAndConsumeVAA

vars == <<acs, now, violations, everConsumed, appliedGovernance, rootedTries,
          issuedEmitters, retiredEmitters, publishedMessages, victimAccepted>>

----------------------------------------------------------------------------
(* Parties *)

RealGg     == "gg"
FeeCustody == "feeCustody"
Operator   == "operator"
Attacker   == "attacker"
ConsumerA  == "consumerA"
ShadowGg   == "shadowGg"
\* Honest integrator: acts with {victim} only, trusts only its configured gg, takes any cid it is handed.
Victim     == "victim"

AdversaryAuthority ==
    {Attacker, ConsumerA, ShadowGg}
        \cup (IF OperatorMode = "adversarial" THEN {Operator} ELSE {})

\* Worst case for an NTT body that holds gg authority: the adversary picks every argument.
NttCallerAuthority == AdversaryAuthority \cup {RealGg}

HonestUserAuthority == {ConsumerA}

----------------------------------------------------------------------------
(* Namespaces (Replay.daml) *)

NsApp             == "app"
NsNttManager      == "ntt:m"
NsNttGovernance   == "ntt-governance:g"
NsCoreGovernance  == "wormhole-core:governance"
NsClaimedRoots    == "wormhole-core:replay-roots"

\* checkReplayNamespaceIsOutsideTheCore, over the finite namespace set
IsCoreNamespace(namespace) == namespace \in {NsCoreGovernance, NsClaimedRoots}
\* checkReplayNamespaceIsNttGuardianGovernanceTrie
IsNttGgNamespace(namespace) == namespace \in {NsNttManager, NsNttGovernance}
\* checkReplayNamespaceIsGuardianGovernanceOwned
IsGgOwnedNamespace(namespace) == IsCoreNamespace(namespace) \/ IsNttGgNamespace(namespace)

----------------------------------------------------------------------------
(* Digests: words over a 2-letter alphabet (real: 64 nibbles over 16).     *)
(* One length for every digest, as in Daml (all 32 bytes). VAA digests    *)
(* take numbers below ClaimDigestOffset, claim digests the numbers above:  *)
(* the two ranges are disjoint (collision resistance).                     *)

DigestLetters     == {"a", "b"}
DigestLength      == 5
ClaimDigestOffset == 16
NoExpiry          == -1
NoTimestamp       == -1

LetterOfBit(bit) == IF bit = 0 THEN "a" ELSE "b"

DigestOfNumber(number, length) ==
    [position \in 1..length |-> LetterOfBit((number \div (2 ^ (length - position))) % 2)]

\* claimedRootDigest: injective over the pairs the model can claim (collision resistance)
ClaimPairs ==
    << <<RealGg, NsCoreGovernance>>, <<RealGg, NsNttGovernance>>, <<RealGg, NsNttManager>>,
       <<ShadowGg, NsNttGovernance>>, <<ShadowGg, NsNttManager>>,
       <<Attacker, NsApp>>, <<ConsumerA, NsApp>>,
       <<Attacker, NsNttManager>>, <<ConsumerA, NsNttManager>>,
       <<Victim, NsApp>>, <<Victim, NsNttManager>>, <<ShadowGg, NsApp>>,
       <<ConsumerA, NsCoreGovernance>>, <<ConsumerA, NsClaimedRoots>>, <<RealGg, NsApp>> >>

ASSUME ClaimDigestOffset + Len(ClaimPairs) <= 2 ^ DigestLength

HasClaimDigest(consumer, namespace) ==
    \E position \in 1..Len(ClaimPairs) : ClaimPairs[position] = <<consumer, namespace>>

ClaimedRootDigest(consumer, namespace) ==
    LET position == CHOOSE p \in 1..Len(ClaimPairs) : ClaimPairs[p] = <<consumer, namespace>>
    IN DigestOfNumber(ClaimDigestOffset + position - 1, DigestLength)

----------------------------------------------------------------------------
(* VAA catalog. The digest covers the body only, so a body re-signed by    *)
(* another guardian set keeps its digest.                                  *)

MakeVaa(name, bodyNumber, setIndex, signer, isGovernance, action, newIndex, newMembers, fee, timestamp) ==
    [name |-> name, digest |-> DigestOfNumber(bodyNumber, DigestLength),
     setIndex |-> setIndex,
     signer |-> signer,            \* "guardians" (quorum of set setIndex), "partial" (no quorum), "attacker" (attacker keys)
     isGovernance |-> isGovernance, \* governance emitter chain and address
     action |-> action, newIndex |-> newIndex, newMembers |-> newMembers,
     fee |-> fee, timestamp |-> timestamp]

VaaCatalog == {
    MakeVaa("gsu01",   0, 0, "guardians", TRUE,  "GuardianSetUpgrade", 1, "real", 0, 0),
    MakeVaa("gsu12",   1, 1, "guardians", TRUE,  "GuardianSetUpgrade", 2, "real", 0, 0),
    MakeVaa("fee0",    2, 0, "guardians", TRUE,  "SetMessageFee",      0, "none", 1, 5),
    MakeVaa("fee1",    2, 1, "guardians", TRUE,  "SetMessageFee",      0, "none", 1, 5),
    MakeVaa("xfer0",   3, 0, "guardians", TRUE,  "TransferFees",       0, "none", 0, 0),
    MakeVaa("fakeGsu", 4, 0, "attacker",  TRUE,  "GuardianSetUpgrade", 1, "fake", 0, 0),
    MakeVaa("msg0",    5, 0, "guardians", FALSE, "none",               0, "none", 0, 0),
    MakeVaa("msg1",    5, 1, "guardians", FALSE, "none",               0, "none", 0, 0),
    MakeVaa("partial", 6, 0, "partial",   FALSE, "none",               0, "none", 0, 0),
    \* own digest, older timestamp than fee0: after fee0 only the timestamp guard rejects it
    MakeVaa("feeOld",  8, 0, "guardians", TRUE,  "SetMessageFee",      0, "none", 2, 3) }

ASSUME \A vaa \in VaaCatalog : vaa.digest \in {DigestOfNumber(k, DigestLength) : k \in 0..(ClaimDigestOffset - 1)}

Vaas == {vaa \in VaaCatalog : vaa.name \in EnabledVaaNames}

----------------------------------------------------------------------------
(* Guardian sets and verifyVAA (VAA.daml, GuardianSet.daml)               *)
(* A stored set: [index, members ("real" | "fake"), expiry, keyed].       *)
(* keyed abstracts "each signer's public key is attached".                *)

IsActiveAt(guardianSet, time) == guardianSet.expiry = NoExpiry \/ time <= guardianSet.expiry

HasStoredSet(coreState, index) == \E stored \in coreState.guardianSets : stored.index = index
StoredSet(coreState, index) == CHOOSE stored \in coreState.guardianSets : stored.index = index

\* verifyVAA: set active, quorum of valid signatures under attached keys
VerifyVaa(guardianSet, vaa, time) ==
    /\ guardianSet.keyed
    /\ IsActiveAt(guardianSet, time)
    /\ \/ guardianSet.members = "real" /\ vaa.signer = "guardians"
       \/ guardianSet.members = "fake" /\ vaa.signer = "attacker"

\* verifyEncoded: the set the VAA names
VerifyEncoded(coreState, vaa, time) ==
    /\ HasStoredSet(coreState, vaa.setIndex)
    /\ VerifyVaa(StoredSet(coreState, vaa.setIndex), vaa, time)

\* pruneStoredGuardianSets: drop inactive sets, then the lowest indices above the cap
PruneStoredGuardianSets(time, storedSets) ==
    LET activeSets == {stored \in storedSets : IsActiveAt(stored, time)}
        excessCount == Cardinality(activeSets) - MaxStoredGuardianSets
    IN IF excessCount <= 0 THEN activeSets
       ELSE {stored \in activeSets :
               Cardinality({lower \in activeSets : lower.index < stored.index}) >= excessCount}

----------------------------------------------------------------------------
(* Contracts *)

Signatories(contract) ==
    CASE contract.tmpl = "CoreState" -> {contract.gg, contract.feeRecipient}
      [] contract.tmpl = "ReplayNode" -> {contract.consumer, contract.gg}
      [] contract.tmpl = "Emitter" -> {contract.owner, contract.gg}
      [] OTHER -> {contract.gg}

FetchAuthorized(contract, authority) == Signatories(contract) \cap authority # {}
CreateAuthorized(contract, authority) == Signatories(contract) \subseteq authority
IsRealGg(contract) == contract.gg = RealGg

\* Named pins and guards, each a Daml assertMsg that a mutation config can drop.
GgPinNames ==
    {"govNodeGg", "verifyNodeGg", "nttNodeGg", "claimNodeGg",
     "claimCoreGgBeforeCharge", "claimCoreGgAfterCharge",
     "registerCoreGgBeforeCharge", "registerCoreGgAfterCharge",
     "publishCoreGgBeforeCharge", "publishCoreGgAfterCharge"}
ConsumerPinNames == {"verifyNodeConsumer", "verifyConsumerIsNotGg", "claimConsumerIsNotGg"}
NamespacePinNames ==
    {"govNodeNs", "verifyNsOutsideCore", "verifyNodeNs", "nttNsIsNttTrie", "nttNodeNs",
     "claimNodeNs", "claimNsOutsideCore", "ggClaimNsIsNttTrie"}
ExpectedGgPinNames == {"claimExpectedGg"}
GuardNames == {"feeTimestampRises"}
AllPinNames == GgPinNames \cup ConsumerPinNames \cup NamespacePinNames \cup ExpectedGgPinNames \cup GuardNames

ASSUME DisabledPins \subseteq AllPinNames

PinHolds(pinName, condition) ==
    \/ pinName \in DisabledPins
    \/ ~PinChecksEnabled /\ pinName \in GgPinNames
    \/ condition

ActiveContracts == BagToSet(acs)
ActiveOf(tmpl) == {contract \in ActiveContracts : contract.tmpl = tmpl}
RealActiveOf(tmpl) == {contract \in ActiveOf(tmpl) : IsRealGg(contract)}

Without(bag, contract) == bag (-) SetToBag({contract})
WithAll(bag, contracts) == bag (+) SetToBag(contracts)

GgNode(gg, namespace, prefix, consumed) ==
    [tmpl |-> "GuardianGovernanceReplayNode", gg |-> gg, namespace |-> namespace,
     prefix |-> prefix, consumed |-> consumed]

ReplayRoot(consumer, gg, namespace) ==
    [tmpl |-> "ReplayNode", consumer |-> consumer, gg |-> gg, namespace |-> namespace,
     prefix |-> << >>, consumed |-> {}]

IsTrieNode(contract) == contract.tmpl \in {"ReplayNode", "GuardianGovernanceReplayNode"}

TrieKeyOf(node) ==
    << node.tmpl,
       IF node.tmpl = "ReplayNode" THEN node.consumer ELSE node.gg,
       node.gg,
       node.namespace >>

TrieKeyIsReal(trieKey) == trieKey[3] = RealGg

----------------------------------------------------------------------------
(* Trie consume (consumeDigestIntoTrieNode): check before split *)

IsPrefixOf(prefix, digest) ==
    Len(prefix) <= Len(digest) /\ SubSeq(digest, 1, Len(prefix)) = prefix

SuffixOf(node, digest) == SubSeq(digest, Len(node.prefix) + 1, Len(digest))

\* The length check stands for "a well-formed 64-nibble VaaDigest".
TrieConsumeAllowed(node, digest) ==
    /\ Len(digest) = DigestLength
    /\ IsPrefixOf(node.prefix, digest)
    /\ SuffixOf(node, digest) \notin node.consumed

TrieSuccessors(node, digest) ==
    LET suffix == SuffixOf(node, digest)
        recorded == node.consumed \cup {suffix}
    IN IF Cardinality(node.consumed) < SplitThreshold \/ Len(node.prefix) = Len(digest) - 1
       THEN {[node EXCEPT !.consumed = recorded]}
       ELSE {[node EXCEPT !.prefix = Append(node.prefix, letter),
                          !.consumed = {Tail(entry) : entry \in {e \in recorded : e[1] = letter}}]
             : letter \in DigestLetters}

ConsumeIntoBag(bag, node, digest) == WithAll(Without(bag, node), TrieSuccessors(node, digest))

NodeRecordsDigest(node, digest) ==
    IsPrefixOf(node.prefix, digest) /\ SuffixOf(node, digest) \in node.consumed

----------------------------------------------------------------------------
(* Template ensure clauses; each create re-checks them *)

CoreStateEnsure(coreState) ==
    /\ coreState.feeRecipient # coreState.gg
    /\ coreState.messageFee >= 0
    /\ Cardinality({stored.index : stored \in coreState.guardianSets}) = Cardinality(coreState.guardianSets)
    /\ HasStoredSet(coreState, coreState.gsIndex)
    /\ StoredSet(coreState, coreState.gsIndex).expiry = NoExpiry
    /\ \A stored \in coreState.guardianSets :
          /\ stored.index <= coreState.gsIndex
          /\ (stored.index = coreState.gsIndex \/ stored.expiry # NoExpiry)
    /\ Cardinality(coreState.guardianSets) <= MaxStoredGuardianSets
    /\ coreState.gsIndex >= 0

TrieShapeIsWellFormed(node) ==
    \A suffix \in node.consumed :
        Len(suffix) = DigestLength - Len(node.prefix)

Ensure(contract) ==
    CASE contract.tmpl = "CoreState" -> CoreStateEnsure(contract)
      [] contract.tmpl = "EmitterRegistry" ->
            /\ contract.nextId >= 0 /\ contract.nextId <= MaxEmitterId + 1
            /\ contract.registrationFee >= 1 /\ contract.registrationFee <= MaxOnboardingFee
      [] contract.tmpl = "ReplayRootRegistry" ->
            contract.claimFee >= 1 /\ contract.claimFee <= MaxOnboardingFee
      [] contract.tmpl = "ReplayNode" ->
            contract.consumer # contract.gg /\ TrieShapeIsWellFormed(contract)
      [] contract.tmpl = "GuardianGovernanceReplayNode" ->
            IsGgOwnedNamespace(contract.namespace) /\ TrieShapeIsWellFormed(contract)
      [] contract.tmpl = "Emitter" ->
            /\ contract.emitterId >= 0 /\ contract.emitterId <= MaxEmitterId
            /\ contract.sequence >= 0 /\ contract.sequence <= MaxEmitterSequence
      [] OTHER -> TRUE

----------------------------------------------------------------------------
(* Genesis (Setup.daml) *)

GenesisCoreState ==
    [tmpl |-> "CoreState", gg |-> RealGg, feeRecipient |-> FeeCustody, gsIndex |-> 0,
     guardianSets |-> {[index |-> 0, members |-> "real", expiry |-> NoExpiry, keyed |-> TRUE]},
     messageFee |-> 0, feeTs |-> NoTimestamp]

GenesisEmitterRegistry ==
    [tmpl |-> "EmitterRegistry", gg |-> RealGg, admin |-> Operator, registrationFee |-> 1, nextId |-> 0]

GenesisReplayRootRegistry ==
    [tmpl |-> "ReplayRootRegistry", gg |-> RealGg, admin |-> Operator, claimFee |-> 1]

\* mkInitialClaimedRootsNode gg [NsNttGovernance]
GenesisClaimedRootsNode ==
    GgNode(RealGg, NsClaimedRoots, << >>,
           {ClaimedRootDigest(RealGg, NsCoreGovernance), ClaimedRootDigest(RealGg, NsNttGovernance)})

GenesisCoreGovernanceRoot == GgNode(RealGg, NsCoreGovernance, << >>, {})
\* mkInitialGovernanceReplayNode gg NsNttGovernance (NTT genesis, gg-signed)
GenesisNttGovernanceRoot == GgNode(RealGg, NsNttGovernance, << >>, {})

GenesisContracts ==
    {GenesisCoreState, GenesisEmitterRegistry, GenesisReplayRootRegistry,
     GenesisClaimedRootsNode, GenesisCoreGovernanceRoot, GenesisNttGovernanceRoot}

----------------------------------------------------------------------------
(* Events of one transaction, inputs to the step properties *)

\* accepts: VAAs the victim accepted ([namespace (its argument), digest, signer, anchorGg])
NoEvents == [consumes |-> {}, charges |-> {}, messages |-> {}, governance |-> {}, accepts |-> {}]

ConsumeEvent(node, digest, anchorGg, signer, path) ==
    [trieKey |-> TrieKeyOf(node), digest |-> digest, anchorGg |-> anchorGg,
     signer |-> signer, path |-> path]

ChargeEvent(kind, isRealPath, coreState, amount) ==
    [kind |-> kind, isRealPath |-> isRealPath, anchorGg |-> coreState.gg,
     receiver |-> coreState.feeRecipient, amount |-> amount]

----------------------------------------------------------------------------
(* Step properties, evaluated on each committed transaction *)

CreatedIn(newAcs) == BagToSet(newAcs (-) acs)
ArchivedIn(newAcs) == BagToSet(acs (-) newAcs)

RealCoreStatesIn(bag) == {contract \in BagToSet(bag) : contract.tmpl = "CoreState" /\ IsRealGg(contract)}

\* The one core path that may consume into a real trie of this key; "none" for a trie no path owns.
OwningPathOfTrie(trieKey) ==
    CASE trieKey[1] = "ReplayNode" /\ ~IsCoreNamespace(trieKey[4]) -> "verify"
      [] trieKey[1] = "GuardianGovernanceReplayNode" /\ trieKey[4] = NsCoreGovernance -> "governance"
      [] trieKey[1] = "GuardianGovernanceReplayNode" /\ trieKey[4] = NsClaimedRoots -> "claim"
      [] trieKey[1] = "GuardianGovernanceReplayNode" /\ IsNttGgNamespace(trieKey[4]) -> "ntt"
      [] OTHER -> "none"

ReplayStepViolations(events) ==
    LET realConsumes == {event \in events.consumes : TrieKeyIsReal(event.trieKey)}
    IN  (IF \E event \in realConsumes : <<event.trieKey, event.digest>> \in everConsumed
           THEN {"NoReplayPerTrie"} ELSE {})
        \cup (IF \E event \in realConsumes : event.anchorGg # RealGg
                THEN {"ShadowContractsAreHarmless"} ELSE {})
        \cup (IF \E event \in realConsumes :
                    \/ event.path # OwningPathOfTrie(event.trieKey)
                    \/ event.path \in {"verify", "ntt", "governance"} /\ event.signer # "guardians"
                THEN {"RealTrieConsumesOnlyViaItsPath"} ELSE {})

\* The victim accepts only guardian-signed VAAs verified on the real CoreState, each digest at most
\* once per namespace it asks for, whatever CoreState and node cids it is handed.
VictimStepViolations(events) ==
    (IF \E accept \in events.accepts : accept.signer # "guardians" \/ accept.anchorGg # RealGg
       THEN {"VictimAcceptsOnlyRealVaas"} ELSE {})
    \cup (IF \E accept \in events.accepts : <<accept.namespace, accept.digest>> \in victimAccepted
            THEN {"VictimAcceptsOnce"} ELSE {})

GovernanceStepViolations(events) ==
    LET realGovernance == {event \in events.governance : event.anchorGg = RealGg}
    IN  (IF \E event \in realGovernance : event.digest \in appliedGovernance
           THEN {"GovernanceAppliedOnce"} ELSE {})
        \cup (IF \E event \in realGovernance :
                    event.vaaSetIndex # event.coreStateIndexBefore \/ event.signer # "guardians"
                THEN {"GovernanceOnlyCurrentSet"} ELSE {})

KeysOnlyChange(before, after) ==
    /\ [after EXCEPT !.guardianSets = before.guardianSets] = before
    /\ \E target \in before.guardianSets :
          /\ ~target.keyed
          /\ after.guardianSets = (before.guardianSets \ {target}) \cup {[target EXCEPT !.keyed = TRUE]}

CoreStateStepViolations(actionName, newAcs, events) ==
    IF Cardinality(RealCoreStatesIn(acs)) # 1 \/ Cardinality(RealCoreStatesIn(newAcs)) # 1
    THEN {"ExactlyOneRealCoreState"}
    ELSE
      LET before == CHOOSE coreState \in RealCoreStatesIn(acs) : TRUE
          after == CHOOSE coreState \in RealCoreStatesIn(newAcs) : TRUE
          realGovernance == {event \in events.governance : event.anchorGg = RealGg}
      IN  (IF \/ after.gsIndex \notin {before.gsIndex, before.gsIndex + 1}
              \/ after.gsIndex = before.gsIndex + 1
                   /\ ~\E event \in realGovernance : event.action = "GuardianSetUpgrade"
             THEN {"GuardianSetIndexRisesByOne"} ELSE {})
          \cup (IF after # before
                   /\ ~(actionName = "SubmitGovernanceVAA" /\ realGovernance # {})
                   /\ ~(actionName = "AttachGuardianPublicKeys" /\ KeysOnlyChange(before, after))
                  THEN {"RealCoreStateChangesOnlyByGovernanceOrKeys"} ELSE {})
          \cup (IF after.feeRecipient # FeeCustody THEN {"FeesGoToFeeCustody"} ELSE {})
          \cup (IF after.feeTs < before.feeTs THEN {"FeeTimestampOnlyRises"} ELSE {})

RootStepViolations(newAcs) ==
    LET createdRoots == {contract \in CreatedIn(newAcs) :
                            IsTrieNode(contract) /\ IsRealGg(contract)
                            /\ contract.prefix = << >> /\ contract.consumed = {}}
    IN  IF \/ \E root \in createdRoots : TrieKeyOf(root) \in rootedTries
           \/ Cardinality({TrieKeyOf(root) : root \in createdRoots}) # Cardinality(createdRoots)
        THEN {"OneRootPerConsumerNamespace"} ELSE {}

IdentityOf(emitter) == <<emitter.owner, emitter.emitterId>>

RealEmittersIn(contracts) == {contract \in contracts : contract.tmpl = "Emitter" /\ IsRealGg(contract)}

IsPublishSuccessor(emitter, archivedEmitters) ==
    \E archived \in archivedEmitters :
        IdentityOf(archived) = IdentityOf(emitter) /\ emitter.sequence = archived.sequence + 1

FreshRealEmitters(newAcs) ==
    {emitter \in RealEmittersIn(CreatedIn(newAcs)) :
        ~IsPublishSuccessor(emitter, RealEmittersIn(ArchivedIn(newAcs)))}

RetiredRealEmitters(newAcs) ==
    {archived \in RealEmittersIn(ArchivedIn(newAcs)) :
        ~\E created \in RealEmittersIn(CreatedIn(newAcs)) : IdentityOf(created) = IdentityOf(archived)}

MessageKey(message) == <<message.owner, message.emitterId, message.sequence>>

EmitterStepViolations(newAcs, events) ==
    LET fresh == FreshRealEmitters(newAcs)
        realMessages == {message \in events.messages : message.registrar = RealGg}
    IN  (IF \/ \E emitter \in fresh : IdentityOf(emitter) \in issuedEmitters
            \/ Cardinality({IdentityOf(emitter) : emitter \in fresh}) # Cardinality(fresh)
           THEN {"EmitterIdentityUnique"} ELSE {})
        \cup (IF \E emitter \in fresh, issued \in issuedEmitters : issued[2] >= emitter.emitterId
                THEN {"EmitterIdsStrictlyIncrease"} ELSE {})
        \cup (IF \E created \in RealEmittersIn(CreatedIn(newAcs)) : IdentityOf(created) \in retiredEmitters
                THEN {"RetireEmitterIsFinal"} ELSE {})
        \cup (IF \E message \in realMessages : MessageKey(message) \in publishedMessages
                THEN {"PublishedSequenceUnique"} ELSE {})

FeeStepViolations(events) ==
    LET realCharges == {charge \in events.charges : charge.isRealPath}
    IN  (IF \E charge \in realCharges : charge.anchorGg # RealGg
           THEN {"ShadowContractsAreHarmless"} ELSE {})
        \cup (IF \E charge \in realCharges : charge.amount > 0 /\ charge.receiver # FeeCustody
                THEN {"FeesGoToFeeCustody"} ELSE {})
        \cup (IF \E charge \in realCharges :
                    charge.kind \in {"registration", "claim"}
                    /\ (charge.amount < 1 \/ charge.amount > MaxOnboardingFee)
                THEN {"OperatorOnlyReprices"} ELSE {})

RealRegistriesIn(contracts) ==
    {contract \in contracts : contract.tmpl \in {"EmitterRegistry", "ReplayRootRegistry"} /\ IsRealGg(contract)}

\* Each real registry transition keeps gg and admin; nextId moves only by RegisterEmitter.
RegistryStepViolations(actionName, newAcs) ==
    LET archived == RealRegistriesIn(ArchivedIn(newAcs))
        created == RealRegistriesIn(CreatedIn(newAcs))
        isAllowedTransition(before, after) ==
            /\ before.tmpl = after.tmpl
            /\ after.admin = before.admin
            /\ IF after.tmpl = "EmitterRegistry"
               THEN \/ actionName = "SetRegistrationFee" /\ after = [before EXCEPT !.registrationFee = after.registrationFee]
                    \/ actionName = "RegisterEmitter" /\ after = [before EXCEPT !.nextId = before.nextId + 1]
               ELSE actionName = "SetClaimFee" /\ after = [before EXCEPT !.claimFee = after.claimFee]
    IN  IF \/ Cardinality(archived) # Cardinality(created)
           \/ \E after \in created : ~\E before \in archived : isAllowedTransition(before, after)
        THEN {"OperatorOnlyReprices"} ELSE {}

StepViolations(actionName, newAcs, events) ==
    ReplayStepViolations(events)
        \cup VictimStepViolations(events)
        \cup GovernanceStepViolations(events)
        \cup CoreStateStepViolations(actionName, newAcs, events)
        \cup RootStepViolations(newAcs)
        \cup EmitterStepViolations(newAcs, events)
        \cup FeeStepViolations(events)
        \cup RegistryStepViolations(actionName, newAcs)

\* One successful top-level transaction: every created contract passes its ensure.
Commit(actionName, newAcs, events) ==
    /\ \A contract \in CreatedIn(newAcs) : Ensure(contract)
    /\ acs' = newAcs
    /\ violations' = violations \cup StepViolations(actionName, newAcs, events)
    /\ everConsumed' = everConsumed \cup
          {<<event.trieKey, event.digest>> : event \in {e \in events.consumes : TrieKeyIsReal(e.trieKey)}}
    /\ appliedGovernance' = appliedGovernance \cup
          {event.digest : event \in {e \in events.governance : e.anchorGg = RealGg}}
    /\ rootedTries' = rootedTries \cup
          {TrieKeyOf(root) : root \in {contract \in CreatedIn(newAcs) :
                IsTrieNode(contract) /\ IsRealGg(contract) /\ contract.prefix = << >> /\ contract.consumed = {}}}
    /\ issuedEmitters' = issuedEmitters \cup {IdentityOf(emitter) : emitter \in FreshRealEmitters(newAcs)}
    /\ retiredEmitters' = retiredEmitters \cup {IdentityOf(emitter) : emitter \in RetiredRealEmitters(newAcs)}
    /\ publishedMessages' = publishedMessages \cup
          {MessageKey(message) : message \in {m \in events.messages : m.registrar = RealGg}}
    /\ victimAccepted' = victimAccepted \cup {<<accept.namespace, accept.digest>> : accept \in events.accepts}
    /\ UNCHANGED now

----------------------------------------------------------------------------
(* CoreState choices (State.daml) *)

\* governanceOutcomeFor: current set only, governance emitter, applicable action
GovernanceApplies(coreState, vaa, time) ==
    /\ vaa.setIndex = coreState.gsIndex
    /\ HasStoredSet(coreState, coreState.gsIndex)
    /\ VerifyVaa(StoredSet(coreState, coreState.gsIndex), vaa, time)
    /\ vaa.isGovernance
    /\ CASE vaa.action = "GuardianSetUpgrade" -> vaa.newIndex = coreState.gsIndex + 1
         [] vaa.action = "SetMessageFee" ->
               PinHolds("feeTimestampRises", coreState.feeTs = NoTimestamp \/ vaa.timestamp > coreState.feeTs)
         [] vaa.action = "TransferFees" -> TRUE
         [] OTHER -> FALSE

\* applyGovernance, then pruneStoredGuardianSets. A new set waits for AttachGuardianPublicKeys.
GovernanceSuccessor(coreState, vaa, time) ==
    LET applied ==
          CASE vaa.action = "GuardianSetUpgrade" ->
                 [coreState EXCEPT
                    !.gsIndex = vaa.newIndex,
                    !.guardianSets =
                        {IF stored.index = coreState.gsIndex
                         THEN [stored EXCEPT !.expiry = time + GuardianSetExpiry]
                         ELSE stored : stored \in coreState.guardianSets}
                        \cup {[index |-> vaa.newIndex, members |-> vaa.newMembers,
                               expiry |-> NoExpiry, keyed |-> FALSE]}]
            [] vaa.action = "SetMessageFee" ->
                 [coreState EXCEPT !.messageFee = vaa.fee, !.feeTs = vaa.timestamp]
            [] OTHER -> coreState
    IN [applied EXCEPT !.guardianSets = PruneStoredGuardianSets(time, applied.guardianSets)]

SubmitGovernanceVaa(authority, submitter, coreState, vaa, node) ==
    /\ "governance" \in EnabledGroups
    /\ submitter \in authority
    /\ GovernanceApplies(coreState, vaa, now)
    /\ node.tmpl = "GuardianGovernanceReplayNode"
    /\ LET bodyAuthority == {coreState.gg, coreState.feeRecipient, submitter}
           successor == GovernanceSuccessor(coreState, vaa, now)
           withdrawals == IF vaa.action = "TransferFees"
                          THEN {[tmpl |-> "FeeWithdrawalAuthorization", gg |-> coreState.gg,
                                 vaaDigest |-> vaa.digest]}
                          ELSE {}
           afterArchive == Without(acs, coreState)
       IN /\ FetchAuthorized(node, bodyAuthority)                 \* consumeGovernanceDigest fetch
          /\ PinHolds("govNodeGg", node.gg = coreState.gg)
          /\ PinHolds("govNodeNs", node.namespace = NsCoreGovernance)
          /\ TrieConsumeAllowed(node, vaa.digest)
          /\ {node.gg} \subseteq bodyAuthority                      \* ConsumeGuardianGovernanceDigest
          /\ \A withdrawal \in withdrawals : CreateAuthorized(withdrawal, bodyAuthority)
          /\ CreateAuthorized(successor, bodyAuthority)
          /\ Commit("SubmitGovernanceVAA",
                WithAll(ConsumeIntoBag(afterArchive, node, vaa.digest), withdrawals \cup {successor}),
                [NoEvents EXCEPT
                   !.consumes = {ConsumeEvent(node, vaa.digest, coreState.gg, vaa.signer, "governance")},
                   !.governance = {[digest |-> vaa.digest, vaaSetIndex |-> vaa.setIndex,
                                    coreStateIndexBefore |-> coreState.gsIndex, signer |-> vaa.signer,
                                    anchorGg |-> coreState.gg, action |-> vaa.action]}])

AttachGuardianPublicKeys(authority, submitter, coreState, targetIndex) ==
    /\ "attach" \in EnabledGroups
    /\ submitter \in authority
    /\ HasStoredSet(coreState, targetIndex)
    /\ LET target == StoredSet(coreState, targetIndex)
           successor == [coreState EXCEPT !.guardianSets =
                            (coreState.guardianSets \ {target}) \cup {[target EXCEPT !.keyed = TRUE]}]
       IN /\ IsActiveAt(target, now)
          /\ ~target.keyed
          /\ CreateAuthorized(successor, {coreState.gg, coreState.feeRecipient, submitter})
          /\ Commit("AttachGuardianPublicKeys", WithAll(Without(acs, coreState), {successor}), NoEvents)

VerifyAndConsumeVaa(authority, consumer, namespace, coreState, vaa, node) ==
    /\ "consume" \in EnabledGroups
    /\ consumer \in authority
    /\ VerifyEncoded(coreState, vaa, now)
    /\ PinHolds("verifyConsumerIsNotGg", consumer # coreState.gg)
    /\ node.tmpl = "ReplayNode"
    /\ LET bodyAuthority == {coreState.gg, coreState.feeRecipient, consumer}
           accepts == IF consumer = Victim
                      THEN {[namespace |-> namespace, digest |-> vaa.digest, signer |-> vaa.signer,
                             anchorGg |-> coreState.gg]}
                      ELSE {}
       IN /\ FetchAuthorized(node, bodyAuthority)
          /\ PinHolds("verifyNsOutsideCore", ~IsCoreNamespace(namespace))
          /\ PinHolds("verifyNodeConsumer", node.consumer = consumer)
          /\ PinHolds("verifyNodeNs", node.namespace = namespace)
          /\ PinHolds("verifyNodeGg", node.gg = coreState.gg)
          /\ {node.consumer, node.gg} \subseteq bodyAuthority     \* ConsumeDigest
          /\ TrieConsumeAllowed(node, vaa.digest)
          /\ Commit("VerifyAndConsumeVAA", ConsumeIntoBag(acs, node, vaa.digest),
                [NoEvents EXCEPT !.consumes = {ConsumeEvent(node, vaa.digest, coreState.gg, vaa.signer, "verify")},
                                 !.accepts = accepts])

VerifyAndConsumeGgVaa(authority, namespace, coreState, vaa, node) ==
    /\ "ntt" \in EnabledGroups
    /\ coreState.gg \in authority
    /\ VerifyEncoded(coreState, vaa, now)
    /\ node.tmpl = "GuardianGovernanceReplayNode"
    /\ LET bodyAuthority == {coreState.gg, coreState.feeRecipient}
       IN /\ PinHolds("nttNsIsNttTrie", IsNttGgNamespace(namespace))
          /\ FetchAuthorized(node, bodyAuthority)
          /\ PinHolds("nttNodeGg", node.gg = coreState.gg)
          /\ PinHolds("nttNodeNs", node.namespace = namespace)
          /\ {node.gg} \subseteq bodyAuthority
          /\ TrieConsumeAllowed(node, vaa.digest)
          /\ Commit("VerifyAndConsumeGuardianGovernanceVAA", ConsumeIntoBag(acs, node, vaa.digest),
                [NoEvents EXCEPT !.consumes = {ConsumeEvent(node, vaa.digest, coreState.gg, vaa.signer, "ntt")}])

\* chargeFee inside ChargeFee / ChargeMessageFee: controller payer; a positive fee needs an allocation
ChargeAllowed(coreState, payer, fee, bodyAuthority) ==
    /\ payer \in bodyAuthority
    /\ fee > 0 => (payer # coreState.gg /\ coreState.feeRecipient # coreState.gg)

----------------------------------------------------------------------------
(* Registries and emitters (State.daml) *)

\* consumeClaimedRootDigestAndChargeClaimFee
ClaimBodyAllowed(registry, consumer, namespace, payer, coreState, expectedGg, claimedRootsNode, bodyAuthority) ==
    /\ PinHolds("claimExpectedGg", expectedGg = registry.gg)
    /\ PinHolds("claimNsOutsideCore", ~IsCoreNamespace(namespace))
    /\ registry.claimFee >= 1
    /\ HasClaimDigest(consumer, namespace)
    /\ claimedRootsNode.tmpl = "GuardianGovernanceReplayNode"
    /\ FetchAuthorized(claimedRootsNode, bodyAuthority)
    /\ PinHolds("claimNodeGg", claimedRootsNode.gg = registry.gg)
    /\ PinHolds("claimNodeNs", claimedRootsNode.namespace = NsClaimedRoots)
    /\ {claimedRootsNode.gg} \subseteq bodyAuthority
    /\ TrieConsumeAllowed(claimedRootsNode, ClaimedRootDigest(consumer, namespace))
    /\ payer \in bodyAuthority                                    \* GetGuardianGovernance reader
    /\ PinHolds("claimCoreGgBeforeCharge", coreState.gg = registry.gg)
    /\ ChargeAllowed(coreState, payer, registry.claimFee, bodyAuthority)
    \* ChargeFee returns the gg of the same, unchanged CoreState
    /\ PinHolds("claimCoreGgAfterCharge", coreState.gg = registry.gg)

ClaimEvents(registry, consumer, namespace, coreState, claimedRootsNode) ==
    [NoEvents EXCEPT
       !.consumes = {ConsumeEvent(claimedRootsNode, ClaimedRootDigest(consumer, namespace),
                                  registry.gg, "claim", "claim")},
       !.charges = {ChargeEvent("claim", registry.gg = RealGg, coreState, registry.claimFee)}]

ClaimReplayRoot(authority, registry, consumer, namespace, payer, coreState, expectedGg, claimedRootsNode) ==
    /\ "claim" \in EnabledGroups
    /\ {consumer, payer} \subseteq authority
    /\ PinHolds("claimConsumerIsNotGg", consumer # registry.gg)
    /\ LET bodyAuthority == {registry.gg, consumer, payer}
           root == ReplayRoot(consumer, registry.gg, namespace)
           claimDigest == ClaimedRootDigest(consumer, namespace)
       IN /\ ClaimBodyAllowed(registry, consumer, namespace, payer, coreState, expectedGg, claimedRootsNode, bodyAuthority)
          /\ CreateAuthorized(root, bodyAuthority)
          /\ Commit("ClaimReplayRoot",
                WithAll(ConsumeIntoBag(acs, claimedRootsNode, claimDigest), {root}),
                ClaimEvents(registry, consumer, namespace, coreState, claimedRootsNode))

ClaimGgReplayRoot(authority, registry, namespace, payer, coreState, expectedGg, claimedRootsNode) ==
    /\ "nttclaim" \in EnabledGroups
    /\ {registry.gg, payer} \subseteq authority
    /\ PinHolds("ggClaimNsIsNttTrie", IsNttGgNamespace(namespace))
    /\ LET bodyAuthority == {registry.gg, payer}
           root == GgNode(registry.gg, namespace, << >>, {})
           claimDigest == ClaimedRootDigest(registry.gg, namespace)
       IN /\ ClaimBodyAllowed(registry, registry.gg, namespace, payer, coreState, expectedGg, claimedRootsNode, bodyAuthority)
          /\ CreateAuthorized(root, bodyAuthority)
          /\ Commit("ClaimGuardianGovernanceReplayRoot",
                WithAll(ConsumeIntoBag(acs, claimedRootsNode, claimDigest), {root}),
                ClaimEvents(registry, registry.gg, namespace, coreState, claimedRootsNode))

SetRegistrationFee(authority, registry, newFee) ==
    /\ "operator" \in EnabledGroups
    /\ registry.admin \in authority
    /\ newFee >= 1 /\ newFee <= MaxOnboardingFee
    /\ Commit("SetRegistrationFee",
          WithAll(Without(acs, registry), {[registry EXCEPT !.registrationFee = newFee]}), NoEvents)

SetClaimFee(authority, registry, newFee) ==
    /\ "operator" \in EnabledGroups
    /\ registry.admin \in authority
    /\ newFee >= 1 /\ newFee <= MaxOnboardingFee
    /\ Commit("SetClaimFee",
          WithAll(Without(acs, registry), {[registry EXCEPT !.claimFee = newFee]}), NoEvents)

\* ReplaceEmitterRegistryFeeAdmin / ReplaceReplayRootRegistryFeeAdmin: controller gg
ReplaceFeeAdmin(authority, registry, newAdmin) ==
    /\ "operator" \in EnabledGroups
    /\ registry.gg \in authority
    /\ Commit(IF registry.tmpl = "EmitterRegistry" THEN "ReplaceEmitterRegistryFeeAdmin"
                                                   ELSE "ReplaceReplayRootRegistryFeeAdmin",
          WithAll(Without(acs, registry), {[registry EXCEPT !.admin = newAdmin]}), NoEvents)

RegisterEmitter(authority, registry, requester, payer, coreState, expectedGg) ==
    /\ "register" \in EnabledGroups
    /\ {requester, payer} \subseteq authority
    /\ expectedGg = registry.gg
    /\ registry.registrationFee >= 1
    /\ LET bodyAuthority == {registry.gg, requester, payer}
           successorRegistry == [registry EXCEPT !.nextId = registry.nextId + 1]
           emitter == [tmpl |-> "Emitter", gg |-> registry.gg, owner |-> requester,
                       emitterId |-> registry.nextId, sequence |-> 0]
       IN /\ requester \in bodyAuthority                           \* GetGuardianGovernance reader
          /\ PinHolds("registerCoreGgBeforeCharge", coreState.gg = registry.gg)
          /\ ChargeAllowed(coreState, payer, registry.registrationFee, bodyAuthority)
          /\ PinHolds("registerCoreGgAfterCharge", coreState.gg = registry.gg)
          /\ CreateAuthorized(successorRegistry, bodyAuthority)
          /\ CreateAuthorized(emitter, bodyAuthority)
          /\ Commit("RegisterEmitter",
                WithAll(Without(acs, registry), {successorRegistry, emitter}),
                [NoEvents EXCEPT !.charges =
                   {ChargeEvent("registration", registry.gg = RealGg, coreState, registry.registrationFee)}])

PublishMessage(authority, emitter, payer, coreState) ==
    /\ "publish" \in EnabledGroups
    /\ {emitter.owner, payer} \subseteq authority
    /\ LET bodyAuthority == {emitter.owner, emitter.gg, payer}
           successor == [emitter EXCEPT !.sequence = emitter.sequence + 1]
       IN /\ payer \in bodyAuthority                               \* GetGuardianGovernance reader
          /\ PinHolds("publishCoreGgBeforeCharge", coreState.gg = emitter.gg)
          /\ ChargeAllowed(coreState, payer, coreState.messageFee, bodyAuthority)
          /\ PinHolds("publishCoreGgAfterCharge", coreState.gg = emitter.gg)
          /\ CreateAuthorized(successor, bodyAuthority)
          /\ Commit("PublishMessage", WithAll(Without(acs, emitter), {successor}),
                [NoEvents EXCEPT
                   !.charges = {ChargeEvent("message", emitter.gg = RealGg, coreState, coreState.messageFee)},
                   !.messages = {[registrar |-> emitter.gg, owner |-> emitter.owner,
                                  emitterId |-> emitter.emitterId, sequence |-> emitter.sequence]}])

RetireEmitter(authority, emitter) ==
    /\ "retire" \in EnabledGroups
    /\ emitter.owner \in authority
    /\ Commit("RetireEmitter", Without(acs, emitter), NoEvents)

----------------------------------------------------------------------------
(* Adversary: direct exercises of the node choices and direct creates *)

DirectConsumeDigest(authority, node, digest) ==
    /\ "direct" \in EnabledGroups
    /\ node.tmpl = "ReplayNode"
    /\ {node.consumer, node.gg} \subseteq authority
    /\ TrieConsumeAllowed(node, digest)
    /\ Commit("ConsumeDigest", ConsumeIntoBag(acs, node, digest),
          [NoEvents EXCEPT !.consumes = {ConsumeEvent(node, digest, "none", "none", "direct")}])

DirectConsumeGgDigest(authority, node, digest) ==
    /\ "direct" \in EnabledGroups
    /\ node.tmpl = "GuardianGovernanceReplayNode"
    /\ {node.gg} \subseteq authority
    /\ TrieConsumeAllowed(node, digest)
    /\ Commit("ConsumeGuardianGovernanceDigest", ConsumeIntoBag(acs, node, digest),
          [NoEvents EXCEPT !.consumes = {ConsumeEvent(node, digest, "none", "none", "direct")}])

\* Candidates include real-gg variants; the create authorization rejects them.
CreateCandidates ==
    {[tmpl |-> "CoreState", gg |-> gg, feeRecipient |-> recipient, gsIndex |-> 0,
      guardianSets |-> {[index |-> 0, members |-> members, expiry |-> NoExpiry, keyed |-> TRUE]},
      messageFee |-> 1, feeTs |-> NoTimestamp]
        : gg \in {RealGg, ShadowGg}, recipient \in {FeeCustody, Attacker}, members \in {"real", "fake"}}
    \cup {[tmpl |-> "EmitterRegistry", gg |-> gg, admin |-> Attacker, registrationFee |-> 1, nextId |-> 0]
            : gg \in {RealGg, ShadowGg}}
    \cup {[tmpl |-> "ReplayRootRegistry", gg |-> gg, admin |-> Attacker, claimFee |-> 1]
            : gg \in {RealGg, ShadowGg}}
    \cup {ReplayRoot(consumer, gg, NsApp) : consumer \in {Attacker, ConsumerA}, gg \in {RealGg, ShadowGg}}
    \cup {GgNode(gg, namespace, << >>, {})
            : gg \in {RealGg, ShadowGg}, namespace \in {NsCoreGovernance, NsClaimedRoots, NsNttManager}}
    \cup {[tmpl |-> "Emitter", gg |-> gg, owner |-> owner, emitterId |-> 0, sequence |-> 0]
            : gg \in {RealGg, ShadowGg}, owner \in {Attacker, ConsumerA}}
    \cup {[tmpl |-> "FeeWithdrawalAuthorization", gg |-> gg, vaaDigest |-> DigestOfNumber(3, DigestLength)]
            : gg \in {RealGg, ShadowGg}}

\* Slot of a directly created contract: template and identifying parties or namespace.
CreateSlotOf(contract) ==
    CASE contract.tmpl = "CoreState" -> <<contract.tmpl, contract.gg, contract.feeRecipient>>
      [] contract.tmpl = "ReplayNode" -> <<contract.tmpl, contract.gg, contract.consumer, contract.namespace>>
      [] contract.tmpl = "GuardianGovernanceReplayNode" -> <<contract.tmpl, contract.gg, contract.namespace>>
      [] contract.tmpl = "Emitter" -> <<contract.tmpl, contract.gg, contract.owner>>
      [] OTHER -> <<contract.tmpl, contract.gg>>

\* Reduction: a direct create needs a free slot (no active contract in it). Without it the shadow
\* multiplicities grow without bound; more copies add behavior only to adversary-owned contracts,
\* and real-gg candidates fail authorization in every case.
CreateContract(authority, contract) ==
    /\ contract.tmpl \in ShadowTemplates
    /\ CreateAuthorized(contract, authority)
    /\ ~\E active \in ActiveContracts : CreateSlotOf(active) = CreateSlotOf(contract)
    /\ Commit("Create", WithAll(acs, {contract}), NoEvents)

\* Implicit Archive choice of every template: consuming, controllers = all signatories, no body.
\* Real-gg contracts need gg, so only adversary-signed contracts are archivable here.
ArchiveContract(authority, contract) ==
    /\ "archive" \in EnabledGroups
    /\ Signatories(contract) \subseteq authority
    /\ Commit("Archive", Without(acs, contract), NoEvents)

Tick ==
    /\ "clock" \in EnabledGroups
    /\ now < MaxTime
    /\ now' = now + 1
    /\ UNCHANGED <<acs, violations, everConsumed, appliedGovernance, rootedTries,
                   issuedEmitters, retiredEmitters, publishedMessages, victimAccepted>>

----------------------------------------------------------------------------

Init ==
    /\ acs = SetToBag(GenesisContracts)
    /\ now = 0
    /\ violations = {}
    /\ everConsumed = {<<TrieKeyOf(GenesisClaimedRootsNode), digest>> :
                         digest \in {ClaimedRootDigest(RealGg, NsCoreGovernance),
                                     ClaimedRootDigest(RealGg, NsNttGovernance)}}
    /\ appliedGovernance = {}
    /\ rootedTries = {TrieKeyOf(GenesisClaimedRootsNode), TrieKeyOf(GenesisCoreGovernanceRoot),
                      TrieKeyOf(GenesisNttGovernanceRoot)}
    /\ issuedEmitters = {}
    /\ retiredEmitters = {}
    /\ publishedMessages = {}
    /\ victimAccepted = {}

Parties == {RealGg, FeeCustody, Operator, Attacker, ConsumerA, ShadowGg, Victim}
GgCandidates == {RealGg, ShadowGg}
VaaDigests == {vaa.digest : vaa \in Vaas}
\* Reduction: direct node exercises use one digest. Authorization rejects every digest alike on a real
\* node; on shadow nodes more digests only grow adversary-owned state.
DirectConsumeDigests == {DigestOfNumber(0, DigestLength)}

\* Namespace argument domains; each includes a value the pins must reject.
VerifyNamespaceArguments == {NsApp, NsNttManager, NsCoreGovernance}
NttNamespaceArguments == {NsNttManager, NsNttGovernance, NsCoreGovernance, NsClaimedRoots}
ClaimNamespaceArguments == {NsApp, NsNttManager, NsCoreGovernance, NsClaimedRoots}
GgClaimNamespaceArguments == {NsNttManager, NsNttGovernance, NsApp}
VictimNamespaces == {NsApp, NsNttManager}

AdversaryStep(authority) ==
    \/ \E submitter \in authority, coreState \in ActiveOf("CoreState"), vaa \in Vaas,
          node \in ActiveOf("GuardianGovernanceReplayNode") :
          SubmitGovernanceVaa(authority, submitter, coreState, vaa, node)
    \/ \E submitter \in authority, coreState \in ActiveOf("CoreState"), stored \in UNION {c.guardianSets : c \in ActiveOf("CoreState")} :
          AttachGuardianPublicKeys(authority, submitter, coreState, stored.index)
    \/ \E consumer \in authority, namespace \in VerifyNamespaceArguments, coreState \in ActiveOf("CoreState"),
          vaa \in Vaas, node \in ActiveOf("ReplayNode") :
          VerifyAndConsumeVaa(authority, consumer, namespace, coreState, vaa, node)
    \/ \E namespace \in NttNamespaceArguments, coreState \in ActiveOf("CoreState"), vaa \in Vaas,
          node \in ActiveOf("GuardianGovernanceReplayNode") :
          VerifyAndConsumeGgVaa(authority, namespace, coreState, vaa, node)
    \/ \E registry \in ActiveOf("ReplayRootRegistry"), consumer \in ClaimConsumers,
          namespace \in ClaimNamespaceArguments, payer \in authority,
          coreState \in ActiveOf("CoreState"), expectedGg \in GgCandidates,
          claimedRootsNode \in ActiveOf("GuardianGovernanceReplayNode") :
          ClaimReplayRoot(authority, registry, consumer, namespace, payer, coreState, expectedGg, claimedRootsNode)
    \/ \E registry \in ActiveOf("ReplayRootRegistry"), namespace \in GgClaimNamespaceArguments,
          payer \in authority \ {RealGg}, coreState \in ActiveOf("CoreState"), expectedGg \in GgCandidates,
          claimedRootsNode \in ActiveOf("GuardianGovernanceReplayNode") :
          ClaimGgReplayRoot(authority, registry, namespace, payer, coreState, expectedGg, claimedRootsNode)
    \/ \E registry \in ActiveOf("EmitterRegistry"), newFee \in OperatorFeeCandidates :
          SetRegistrationFee(authority, registry, newFee)
    \/ \E registry \in ActiveOf("ReplayRootRegistry"), newFee \in OperatorFeeCandidates :
          SetClaimFee(authority, registry, newFee)
    \/ \E registry \in ActiveOf("EmitterRegistry") \cup ActiveOf("ReplayRootRegistry"),
          newAdmin \in {Operator, Attacker} :
          ReplaceFeeAdmin(authority, registry, newAdmin)
    \/ \E registry \in ActiveOf("EmitterRegistry"), requester \in authority, payer \in authority,
          coreState \in ActiveOf("CoreState"), expectedGg \in GgCandidates :
          RegisterEmitter(authority, registry, requester, payer, coreState, expectedGg)
    \/ \E emitter \in ActiveOf("Emitter"), payer \in authority, coreState \in ActiveOf("CoreState") :
          PublishMessage(authority, emitter, payer, coreState)
    \/ \E emitter \in ActiveOf("Emitter") : RetireEmitter(authority, emitter)
    \/ \E node \in ActiveOf("ReplayNode"), digest \in DirectConsumeDigests : DirectConsumeDigest(authority, node, digest)
    \/ \E node \in ActiveOf("GuardianGovernanceReplayNode"), digest \in DirectConsumeDigests :
          DirectConsumeGgDigest(authority, node, digest)
    \/ \E contract \in CreateCandidates : CreateContract(authority, contract)
    \/ \E contract \in ActiveContracts : ArchiveContract(authority, contract)

\* Honest NTT bodies: gg authority, restricted to the two gg-controlled core choices.
NttCallerStep ==
    /\ NttCallerEnabled
    /\ \/ \E namespace \in NttNamespaceArguments, coreState \in ActiveOf("CoreState"), vaa \in Vaas,
             node \in ActiveOf("GuardianGovernanceReplayNode") :
             VerifyAndConsumeGgVaa(NttCallerAuthority, namespace, coreState, vaa, node)
       \/ \E registry \in ActiveOf("ReplayRootRegistry"), namespace \in GgClaimNamespaceArguments,
             payer \in AdversaryAuthority, coreState \in ActiveOf("CoreState"), expectedGg \in GgCandidates,
             claimedRootsNode \in ActiveOf("GuardianGovernanceReplayNode") :
             ClaimGgReplayRoot(NttCallerAuthority, registry, namespace, payer, coreState, expectedGg, claimedRootsNode)

\* Honest integrator: authority {victim} only. It claims with expectedGuardianGovernance = real gg and pays
\* its own fee; it takes every registry, CoreState, claimed-roots node and replay node cid it is handed.
VictimStep ==
    /\ VictimEnabled
    /\ \/ \E registry \in ActiveOf("ReplayRootRegistry"), namespace \in VictimNamespaces,
             coreState \in ActiveOf("CoreState"), claimedRootsNode \in ActiveOf("GuardianGovernanceReplayNode") :
             ClaimReplayRoot({Victim}, registry, Victim, namespace, Victim, coreState, RealGg, claimedRootsNode)
       \/ \E namespace \in VictimNamespaces, coreState \in ActiveOf("CoreState"), vaa \in Vaas,
             node \in ActiveOf("ReplayNode") :
             VerifyAndConsumeVaa({Victim}, Victim, namespace, coreState, vaa, node)

Next ==
    \/ Tick
    \/ AdversaryStep(AdversaryAuthority)
    \/ NttCallerStep
    \/ VictimStep

Spec == Init /\ [][Next]_vars

\* State constraint (cfg CONSTRAINT): TLC explores no successor of a state with two identical
\* adversary-signed contracts. A second copy adds no adversary behavior; without the bound,
\* replays on re-created shadow tries grow shadow multiplicities (e.g. FeeWithdrawalAuthorization)
\* without limit. Real-gg multiplicities stay unbounded; the invariants check them.
ShadowCopiesAtMostOne ==
    \A contract \in ActiveContracts : IsRealGg(contract) \/ CopiesIn(contract, acs) <= 1

----------------------------------------------------------------------------
(* Invariants *)

TypeOK ==
    /\ IsABag(acs)
    /\ now \in 0..MaxTime
    /\ violations \subseteq {"NoReplayPerTrie", "ShadowContractsAreHarmless", "RealTrieConsumesOnlyViaItsPath",
                             "GovernanceAppliedOnce", "GovernanceOnlyCurrentSet", "ExactlyOneRealCoreState",
                             "GuardianSetIndexRisesByOne", "RealCoreStateChangesOnlyByGovernanceOrKeys",
                             "FeesGoToFeeCustody", "OneRootPerConsumerNamespace", "EmitterIdentityUnique",
                             "EmitterIdsStrictlyIncrease", "RetireEmitterIsFinal", "PublishedSequenceUnique",
                             "OperatorOnlyReprices", "FeeTimestampOnlyRises", "VictimAcceptsOnlyRealVaas",
                             "VictimAcceptsOnce"}

\* P9.1
NoReplayPerTrie == "NoReplayPerTrie" \notin violations
RealTrieConsumesOnlyViaItsPath == "RealTrieConsumesOnlyViaItsPath" \notin violations

RealNodesOfTrie(trieKey) ==
    {node \in ActiveContracts : IsTrieNode(node) /\ IsRealGg(node) /\ TrieKeyOf(node) = trieKey}

\* Each rooted real trie: every digest has exactly one active covering node, of multiplicity 1.
RealTriesPartitionDigestSpace ==
    \A trieKey \in rootedTries :
        \A digest \in [1..DigestLength -> DigestLetters] :
            LET covering == {node \in RealNodesOfTrie(trieKey) : IsPrefixOf(node.prefix, digest)}
            IN Cardinality(covering) = 1 /\ \A node \in covering : CopiesIn(node, acs) = 1

\* The digests recorded in the active real nodes are exactly the consume history.
RealTriesRecordExactlyTheHistory ==
    /\ \A entry \in everConsumed :
          \E node \in RealNodesOfTrie(entry[1]) : NodeRecordsDigest(node, entry[2])
    /\ \A node \in ActiveContracts :
          (IsTrieNode(node) /\ IsRealGg(node)) =>
             \A suffix \in node.consumed : <<TrieKeyOf(node), node.prefix \o suffix>> \in everConsumed

\* P9.2
GovernanceAppliedOnce == "GovernanceAppliedOnce" \notin violations
GovernanceOnlyCurrentSet == "GovernanceOnlyCurrentSet" \notin violations

\* P9.3
ExactlyOneRealCoreState ==
    /\ "ExactlyOneRealCoreState" \notin violations
    /\ Cardinality(RealActiveOf("CoreState")) = 1
    /\ \A coreState \in RealActiveOf("CoreState") : CopiesIn(coreState, acs) = 1
GuardianSetIndexRisesByOne == "GuardianSetIndexRisesByOne" \notin violations
RealCoreStateChangesOnlyByGovernanceOrKeys == "RealCoreStateChangesOnlyByGovernanceOrKeys" \notin violations

\* P9.2: the SetMessageFee timestamp of the real CoreState never falls
FeeTimestampOnlyRises == "FeeTimestampOnlyRises" \notin violations

\* P9.4
OneRootPerConsumerNamespace == "OneRootPerConsumerNamespace" \notin violations
\* Core namespaces hold only the core's own tries (checkReplayNamespaceIsOutsideTheCore).
CoreNamespacesHoldOnlyCoreTries ==
    \A node \in RealActiveOf("ReplayNode") : ~IsCoreNamespace(node.namespace)

\* P9.5
EmitterIdentityUnique ==
    /\ "EmitterIdentityUnique" \notin violations
    /\ \A first, second \in RealActiveOf("Emitter") :
          IdentityOf(first) = IdentityOf(second) => first = second
    /\ \A emitter \in RealActiveOf("Emitter") : CopiesIn(emitter, acs) = 1
EmitterIdsStrictlyIncrease == "EmitterIdsStrictlyIncrease" \notin violations
RetireEmitterIsFinal ==
    /\ "RetireEmitterIsFinal" \notin violations
    /\ \A emitter \in RealActiveOf("Emitter") : IdentityOf(emitter) \notin retiredEmitters
PublishedSequenceUnique == "PublishedSequenceUnique" \notin violations

\* P9.6
ShadowContractsAreHarmless == "ShadowContractsAreHarmless" \notin violations
\* P9.6, integrator scope (VictimStep)
VictimAcceptsOnlyRealVaas == "VictimAcceptsOnlyRealVaas" \notin violations
VictimAcceptsOnce == "VictimAcceptsOnce" \notin violations

\* P9.7
FeesGoToFeeCustody ==
    /\ "FeesGoToFeeCustody" \notin violations
    /\ \A coreState \in RealActiveOf("CoreState") : coreState.feeRecipient = FeeCustody

\* P10: operator holds no signatory or controller role on a core-owned contract except the fee admin choices
CoreOwnedTemplates == {"CoreState", "EmitterRegistry", "ReplayRootRegistry", "GuardianGovernanceReplayNode",
                       "FeeWithdrawalAuthorization"}

ContractFixedControllers(contract) ==
    CASE contract.tmpl = "CoreState" -> {<<"VerifyAndConsumeGuardianGovernanceVAA", {contract.gg}>>}
      [] contract.tmpl = "EmitterRegistry" ->
            {<<"SetRegistrationFee", {contract.admin}>>, <<"ReplaceEmitterRegistryFeeAdmin", {contract.gg}>>}
      [] contract.tmpl = "ReplayRootRegistry" ->
            {<<"SetClaimFee", {contract.admin}>>, <<"ReplaceReplayRootRegistryFeeAdmin", {contract.gg}>>,
             <<"ClaimGuardianGovernanceReplayRoot", {contract.gg}>>}
      [] contract.tmpl = "GuardianGovernanceReplayNode" -> {<<"ConsumeGuardianGovernanceDigest", {contract.gg}>>}
      [] contract.tmpl = "ReplayNode" -> {<<"ConsumeDigest", {contract.consumer, contract.gg}>>}
      [] contract.tmpl = "Emitter" -> {<<"PublishMessage", {contract.owner}>>, <<"RetireEmitter", {contract.owner}>>}
      [] OTHER -> {}

\* Adversarial operator: it may own an Emitter or a ReplayNode as any user may, never a core-owned contract.
OperatorIsNeverACoreSignatory ==
    \A contract \in ActiveContracts :
        (IsRealGg(contract) /\ contract.tmpl \in CoreOwnedTemplates) => Operator \notin Signatories(contract)

\* Offline operator: it signs no real-gg contract at all.
OperatorSignsNothing ==
    \A contract \in ActiveContracts : IsRealGg(contract) => Operator \notin Signatories(contract)

\* Table check: evaluates the hand-written ContractFixedControllers transcription, not the Daml.
OperatorControlsOnlyFeeAdminChoices ==
    \A contract \in ActiveContracts :
        (IsRealGg(contract) /\ contract.tmpl \in CoreOwnedTemplates) =>
            \A entry \in ContractFixedControllers(contract) :
                Operator \in entry[2] => entry[1] \in {"SetRegistrationFee", "SetClaimFee"}

\* P9.9
OperatorOnlyReprices ==
    /\ "OperatorOnlyReprices" \notin violations
    /\ \A registry \in RealActiveOf("EmitterRegistry") :
          registry.registrationFee \in 1..MaxOnboardingFee /\ registry.admin = Operator
    /\ \A registry \in RealActiveOf("ReplayRootRegistry") :
          registry.claimFee \in 1..MaxOnboardingFee /\ registry.admin = Operator
    /\ Cardinality(RealActiveOf("EmitterRegistry")) = 1
    /\ Cardinality(RealActiveOf("ReplayRootRegistry")) = 1

RegistriesHaveMultiplicityOne ==
    \A registry \in RealActiveOf("EmitterRegistry") \cup RealActiveOf("ReplayRootRegistry") :
        CopiesIn(registry, acs) = 1

----------------------------------------------------------------------------
(* P10 liveness: with the operator offline, each honest path stays enabled *)
(* for a plain user party (consumerA), without operator or gg authority.    *)

RealCoreState == CHOOSE coreState \in RealActiveOf("CoreState") : TRUE
RealEmitterRegistry == CHOOSE registry \in RealActiveOf("EmitterRegistry") : TRUE
RealReplayRootRegistry == CHOOSE registry \in RealActiveOf("ReplayRootRegistry") : TRUE

HonestGovernanceStaysEnabled ==
    \A vaa \in Vaas :
        (GovernanceApplies(RealCoreState, vaa, now) /\ vaa.digest \notin appliedGovernance
           /\ CoreStateEnsure(GovernanceSuccessor(RealCoreState, vaa, now)))
        => ENABLED (\E node \in ActiveOf("GuardianGovernanceReplayNode") :
                       SubmitGovernanceVaa(HonestUserAuthority, ConsumerA, RealCoreState, vaa, node))

HonestKeyAttachStaysEnabled ==
    \A stored \in RealCoreState.guardianSets :
        (IsActiveAt(stored, now) /\ ~stored.keyed)
        => ENABLED AttachGuardianPublicKeys(HonestUserAuthority, ConsumerA, RealCoreState, stored.index)

HonestConsumeStaysEnabled ==
    LET trieKey == TrieKeyOf(ReplayRoot(ConsumerA, RealGg, NsApp))
    IN \A vaa \in Vaas :
          (trieKey \in rootedTries /\ VerifyEncoded(RealCoreState, vaa, now)
             /\ <<trieKey, vaa.digest>> \notin everConsumed)
          => ENABLED (\E node \in ActiveOf("ReplayNode") :
                         VerifyAndConsumeVaa(HonestUserAuthority, ConsumerA, NsApp, RealCoreState, vaa, node))

HonestRegistrationStaysEnabled ==
    RealEmitterRegistry.nextId <= MaxEmitterId
    => ENABLED RegisterEmitter(HonestUserAuthority, RealEmitterRegistry, ConsumerA, ConsumerA, RealCoreState, RealGg)

HonestClaimStaysEnabled ==
    TrieKeyOf(ReplayRoot(ConsumerA, RealGg, NsApp)) \notin rootedTries
    => ENABLED (\E claimedRootsNode \in ActiveOf("GuardianGovernanceReplayNode") :
                   ClaimReplayRoot(HonestUserAuthority, RealReplayRootRegistry, ConsumerA, NsApp, ConsumerA,
                                   RealCoreState, RealGg, claimedRootsNode))

HonestPublishStaysEnabled ==
    \A emitter \in RealActiveOf("Emitter") :
        (emitter.owner = ConsumerA /\ emitter.sequence < MaxEmitterSequence)
        => ENABLED PublishMessage(HonestUserAuthority, emitter, ConsumerA, RealCoreState)

----------------------------------------------------------------------------
(* Coverage witnesses. Each Unreached_X must be VIOLATED in its coverage    *)
(* run (tlc -continue): the violation proves the model reaches X.          *)

RealTrieNodes == {node \in ActiveContracts : IsTrieNode(node) /\ IsRealGg(node)}

Unreached_GuardianSetIndexTwo == ~\E cs \in RealActiveOf("CoreState") : cs.gsIndex = 2
Unreached_MessageFeeSet == ~\E cs \in RealActiveOf("CoreState") : cs.messageFee = 1
Unreached_FeeWithdrawal == RealActiveOf("FeeWithdrawalAuthorization") = {}
Unreached_OldSetPruned == ~\E cs \in RealActiveOf("CoreState") : cs.gsIndex >= 1 /\ ~HasStoredSet(cs, 0)
Unreached_OldSetExpiredButStored ==
    ~\E cs \in RealActiveOf("CoreState") : \E stored \in cs.guardianSets : ~IsActiveAt(stored, now)
Unreached_DepthTwoRealTrieNode == ~\E node \in RealTrieNodes : Len(node.prefix) >= 2
Unreached_IntegratorConsume == ~\E entry \in everConsumed : entry[1][1] = "ReplayNode"
Unreached_ReSignedMessageConsumed ==
    ~\E entry \in everConsumed : entry[1][1] = "ReplayNode" /\ entry[2] = DigestOfNumber(5, DigestLength)
        /\ \E cs \in RealActiveOf("CoreState") : ~HasStoredSet(cs, 0) \/ ~IsActiveAt(StoredSet(cs, 0), now)
Unreached_NttTrieConsume ==
    ~\E entry \in everConsumed : entry[1][1] = "GuardianGovernanceReplayNode" /\ IsNttGgNamespace(entry[1][4])
Unreached_NttManagerRoot == TrieKeyOf(GgNode(RealGg, NsNttManager, << >>, {})) \notin rootedTries
Unreached_IntegratorRoot == ~\E key \in rootedTries : key[1] = "ReplayNode"
Unreached_TwoEmitters == Cardinality(issuedEmitters) < 2
Unreached_EmitterRetired == retiredEmitters = {}
Unreached_SecondSequencePublished == ~\E message \in publishedMessages : message[3] = 1
Unreached_RegistrationRepriced == ~\E registry \in RealActiveOf("EmitterRegistry") : registry.registrationFee = 2
Unreached_ClaimRepriced == ~\E registry \in RealActiveOf("ReplayRootRegistry") : registry.claimFee = 2
Unreached_ShadowCoreState == ~\E cs \in ActiveOf("CoreState") : cs.gg = ShadowGg
Unreached_ShadowTrieConsume == ~\E node \in ActiveContracts : IsTrieNode(node) /\ ~IsRealGg(node) /\ node.consumed # {}
Unreached_VictimAccepted == victimAccepted = {}
Unreached_VictimAcceptedInTwoNamespaces == Cardinality({entry[1] : entry \in victimAccepted}) < 2
Unreached_IntegratorNttNamespaceRoot == TrieKeyOf(ReplayRoot(ConsumerA, RealGg, NsNttManager)) \notin rootedTries
Unreached_FeeChangedTwice ==
    Cardinality({vaa \in Vaas : vaa.action = "SetMessageFee" /\ vaa.digest \in appliedGovernance}) < 2
Unreached_ShadowEmitterPublished == ~\E emitter \in ActiveOf("Emitter") : emitter.gg = ShadowGg /\ emitter.sequence >= 1

=============================================================================

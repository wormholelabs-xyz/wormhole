----------------------------- MODULE NttLedger -----------------------------
(***************************************************************************)
(* NTT deployment isolation on Canton (wl-native-token-transfers          *)
(* canton/migrate-ntt-layer 9095d12a; old rule at bceac13d).               *)
(* Phase 2, Part A of the formal-verification plan.                        *)
(*                                                                         *)
(* Scope: the attacker controls its own managers (admin role, factory,     *)
(* registry and interface code) and the peers of those managers. Vetted    *)
(* packages are honest. Crypto, Daml authorization and the phase 1 core    *)
(* results (replay isolation per (gg, namespace), emitter uniqueness)      *)
(* hold.                                                                   *)
(*                                                                         *)
(* Each action is one successful top-level transaction; its guard is the  *)
(* conjunction of the Daml asserts on its path. Attacker interface code    *)
(* runs with S = implementing signatories + interface controllers, and     *)
(* may do one primitive effect authorized by S (AttackerEffects).          *)
(* Running one effect per call is complete: calls repeat without bound.    *)
(*                                                                         *)
(* Instruments: luH (honest registry, admin honestRegistryAdmin, holdings  *)
(* signed by admin and owner), luA (attacker instrument, not tracked),     *)
(* bmH and bmA (gg-administered, canonical CoinFactory).                   *)
(* Managers: mQ quorum-held lock/unlock (admin gg), mP lock/unlock with an *)
(* honest admin, mB honest burn/mint (admin gg), mA attacker lock/unlock,  *)
(* mBA burn/mint registered by quorum VAA for the attacker admin.          *)
(*                                                                         *)
(* Step properties are tags in st.violations; each invariant checks one.   *)
(***************************************************************************)
EXTENDS Integers, FiniteSets, TLC

CONSTANTS
    DisabledPins,                        \* per-pin mutation: names from PinNames
    QuorumAcceptsUnvettedRegistry,       \* quorum signs AcceptAdminToGovernance for mA (outside the vetting rule)
    AttackerInstrument,                  \* "luA" or "luH": instrument of mA
    AttackerBurnMintManagerRegistrable,  \* quorum signs RegisterBurnMintManager with admin = attacker
    HonestRotationVaaRelayable,          \* a RotateToCanonicalFactory VAA for mB exists; any executor relays it
    MaxBalance

VARIABLE st

GG == "gg"
NC == "nttCustody"
A  == "attacker"
H  == "honestAdmin"
U  == "user"
Owners == {GG, NC, A, H, U}

Instruments   == {"luH", "luA", "bmH", "bmA"}
GgInstruments == {"bmH", "bmA"}
ManagerOfGgInstrument(instrument) == IF instrument = "bmH" THEN "mB" ELSE "mBA"

HonestLockUnlockManagers == {"mQ", "mP"}
HonestManagers           == HonestLockUnlockManagers \cup {"mB"}
AttackerManagers         == {"mA", "mBA"}
Managers                 == HonestManagers \cup AttackerManagers
LockUnlockManagers       == HonestLockUnlockManagers \cup {"mA"}
BurnMintManagers         == {"mB", "mBA"}

HonestTransferFactory   == "honestTransferFactory"
AttackerTransferFactory == "attackerTransferFactory"
CanonicalCoinFactory    == "canonicalCoinFactory"
AttackerBurnMintFactory == "attackerBurnMintFactory"
AttackerCodeFactories   == {AttackerTransferFactory, AttackerBurnMintFactory}

(* Pins: each is a Daml check; DisabledPins drops it. *)
PinNames == {
    "custodyPartyHoldsQuorumReserves",       \* Manager.daml:394 reserveCustodianFor
    "ensureCustodianIsNotGg",                \* Manager.daml:582, :741; Governance.daml:329
    "transferSenderIsNotGg",                 \* Cip56.daml:109
    "transceiverEmitterIsThisDeployments",   \* Manager.daml:627 (SetPeer), :1005 (Transfer)
    "lockedLedgerBelongsToThisDeployment",   \* Manager.daml:419 resolveLedger
    "inboundEmitterIsConfiguredPeer",        \* Manager.daml:540 verifyInboundTransfer
    "depositPreapprovalMatchesInstrument",   \* Manager.daml:1274 (Mint)
    "rotateRequiresCanonical",               \* Manager.daml:935 (SetFactoryByVaa)
    "registerByVaaRequiresCanonical",        \* Governance.daml:193 (RegisterManagerByVaa)
    "registerBodyRequiresCanonical",         \* Governance.daml:285 (registerManagerBody)
    "burnMintSetFactoryNeedsGg",             \* Manager.daml:693 (SetFactory controller)
    "setFactoryRequiresCanonical"            \* Manager.daml:698 (SetFactory)
}
PinOn(pin) == pin \notin DisabledPins

(* Step-property tags. *)
HonestReserves   == "HonestReservesUnchanged"
NoForeignMintTag == "NoForeignMint"
NoForeignMsgTag  == "NoForeignMessage"
NttCustodyTag    == "NttCustodyHoldingsMoveOnlyByTheirManager"
GgAuthorityTag   == "GgAuthorityReachesOnlyAllowedActions"
AttackerLosses   == "AttackerLossesStayInside"
HonestConfigTag  == "HonestManagerConfigChangesOnlyByItsAdmin"

(* Manager.daml:392-394 *)
CustodianFor(admin) ==
    IF admin = GG
    THEN IF PinOn("custodyPartyHoldsQuorumReserves") THEN NC ELSE GG
    ELSE admin

(* NttManager ensure, Manager.daml:582; TransferAdmin :741; registration Governance.daml:329 *)
EnsureAcceptsCustodian(custodian) ==
    ~PinOn("ensureCustodianIsNotGg") \/ custodian # GG

(* Cip56.daml:109, settleSyncTransfer: every factory transfer. *)
SenderPinAllows(sender) == ~PinOn("transferSenderIsNotGg") \/ sender # GG

QuorumCustodian    == CustodianFor(GG)
QuorumManagerExists == EnsureAcceptsCustodian(QuorumCustodian)

ManagerRecord(registered, kind, admin, custodian, factory, instrument, peer) ==
    [registered |-> registered, kind |-> kind, admin |-> admin, custodian |-> custodian,
     factory |-> factory, instrument |-> instrument, peer |-> peer, pendingAdmin |-> "none"]

InitManagers == [m \in Managers |->
    CASE m = "mQ"  -> ManagerRecord(QuorumManagerExists, "LU", GG, QuorumCustodian, HonestTransferFactory, "luH", "honest")
      [] m = "mP"  -> ManagerRecord(TRUE, "LU", H, H, HonestTransferFactory, "luH", "honest")
      [] m = "mB"  -> ManagerRecord(TRUE, "BM", GG, "none", CanonicalCoinFactory, "bmH", "honest")
      [] m = "mA"  -> ManagerRecord(TRUE, "LU", A, A, AttackerTransferFactory, AttackerInstrument, "attacker")
      [] m = "mBA" -> ManagerRecord(FALSE, "BM", A, "none", CanonicalCoinFactory, "bmA", "attacker")]

InitBalance(owner, instrument) ==
    CASE instrument = "luH" /\ owner = QuorumCustodian /\ QuorumManagerExists -> 1
      [] instrument = "luH" /\ owner \in {H, A, U} -> 1
      [] instrument = "bmH" /\ owner \in {A, U}    -> 1
      [] OTHER -> 0

Init ==
    st = [bal        |-> [owner \in Owners |-> [instrument \in Instruments |-> InitBalance(owner, instrument)]],
          ledger     |-> [m \in LockUnlockManagers |->
                            IF (m = "mQ" /\ QuorumManagerExists) \/ m = "mP" THEN 1 ELSE 0],
          mgr        |-> InitManagers,
          violations |-> {}]

----------------------------------------------------------------------------
(* State helpers *)

AddViolations(s, tags) == [s EXCEPT !.violations = @ \cup tags]

CanMove(s, from, to, instrument) ==
    /\ s.bal[from][instrument] >= 1
    /\ (from = to \/ s.bal[to][instrument] < MaxBalance)

MoveBalance(s, from, to, instrument) ==
    [s EXCEPT !.bal[from][instrument] = @ - 1, !.bal[to][instrument] = @ + 1]

MintTo(s, owner, instrument) == [s EXCEPT !.bal[owner][instrument] = @ + 1]

HonestCustodians(s) ==
    {s.mgr[m].custodian : m \in {hm \in HonestLockUnlockManagers : s.mgr[hm].registered}}

----------------------------------------------------------------------------
(* Attacker interface code: one primitive effect authorized by S. *)

AttackerEffects(s, S) ==
    {[kind |-> "none", target |-> "none"]}
    \cup {[kind |-> "mintGgInstrument", target |-> i] : i \in IF GG \in S THEN GgInstruments ELSE {}}
    \cup {[kind |-> "takeViaHonestRegistry", target |-> o] : o \in S \ {A}}
    \cup {[kind |-> "publishOnEmitter", target |-> m] : m \in IF GG \in S THEN Managers ELSE {}}
    \cup {[kind |-> "creditLedger", target |-> m] : m \in IF GG \in S THEN LockUnlockManagers ELSE {}}
    \cup {[kind |-> "hijackPeer", target |-> m] : m \in {hm \in HonestManagers : s.mgr[hm].admin \in S}}

EffectEnabled(s, effect) ==
    CASE effect.kind = "none"                  -> TRUE
      [] effect.kind = "mintGgInstrument"      -> s.bal[A][effect.target] < MaxBalance
      [] effect.kind = "takeViaHonestRegistry" -> CanMove(s, effect.target, A, "luH")
      [] effect.kind = "publishOnEmitter"      -> s.mgr[effect.target].registered
      [] effect.kind = "creditLedger"          -> s.mgr[effect.target].registered /\ s.ledger[effect.target] < MaxBalance
      [] effect.kind = "hijackPeer"            -> s.mgr[effect.target].registered /\ s.mgr[effect.target].peer = "honest"

EffectViolations(s, effect) ==
    CASE effect.kind = "none" -> {}
      [] effect.kind = "mintGgInstrument" -> {NoForeignMintTag, GgAuthorityTag}
      [] effect.kind = "takeViaHonestRegistry" ->
            {AttackerLosses}
            \cup (IF effect.target = NC THEN {NttCustodyTag} ELSE {})
            \cup (IF effect.target \in HonestCustodians(s) THEN {HonestReserves} ELSE {})
            \cup (IF effect.target = GG THEN {GgAuthorityTag} ELSE {})
      [] effect.kind = "publishOnEmitter" ->
            {GgAuthorityTag} \cup (IF effect.target \in HonestManagers THEN {NoForeignMsgTag} ELSE {})
      [] effect.kind = "creditLedger" ->
            {GgAuthorityTag} \cup (IF effect.target \in HonestLockUnlockManagers THEN {HonestReserves} ELSE {})
      [] effect.kind = "hijackPeer" ->
            {HonestConfigTag} \cup (IF s.mgr[effect.target].admin = GG THEN {GgAuthorityTag} ELSE {})

EffectState(s, effect) ==
    CASE effect.kind = "mintGgInstrument"      -> MintTo(s, A, effect.target)
      [] effect.kind = "takeViaHonestRegistry" -> MoveBalance(s, effect.target, A, "luH")
      [] effect.kind = "creditLedger"          -> [s EXCEPT !.ledger[effect.target] = @ + 1]
      [] effect.kind = "hijackPeer"            -> [s EXCEPT !.mgr[effect.target].peer = "attacker"]
      [] OTHER -> s

ApplyEffect(s, effect) == AddViolations(EffectState(s, effect), EffectViolations(s, effect))

(* States after NTT calls the factory with authority S. *)
RegistryOutcomes(s, factory, S) ==
    IF factory \in AttackerCodeFactories
    THEN {ApplyEffect(s, effect) : effect \in {e \in AttackerEffects(s, S) : EffectEnabled(s, e)}}
    ELSE {s}

----------------------------------------------------------------------------
(* NTT effects with the manager's own gg authority. *)

PublishOn(s, actingManager, emitterManager) ==
    IF emitterManager = actingManager THEN s
    ELSE AddViolations(s, {GgAuthorityTag} \cup (IF emitterManager \in HonestManagers THEN {NoForeignMsgTag} ELSE {}))

ForeignLedgerTags(actingManager, ledgerManager) ==
    IF ledgerManager = actingManager THEN {}
    ELSE {GgAuthorityTag} \cup (IF ledgerManager \in HonestLockUnlockManagers THEN {HonestReserves} ELSE {})

CreditLedger(s, actingManager, ledgerManager) ==
    AddViolations([s EXCEPT !.ledger[ledgerManager] = @ + 1], ForeignLedgerTags(actingManager, ledgerManager))

DebitLedger(s, actingManager, ledgerManager) ==
    AddViolations([s EXCEPT !.ledger[ledgerManager] = @ - 1], ForeignLedgerTags(actingManager, ledgerManager))

(* Lock/unlock value moves only for luH: NTT's settled-holding checks (Cip56.daml:57-95,
   :155-165) accept only holdings signed by the instrument admin, so the movement is real
   for every factory. luA is the attacker's own instrument and is not tracked. *)
TracksInstrument(instrument) == instrument = "luH"

----------------------------------------------------------------------------
(* Attacker transactions (attacker as user, donor, caller, executor or admin). *)

(* Transfer, Manager.daml:963-1091. Lock merge: trackReceivedCustodyHoldings :449. *)
AttackerTransfer ==
    \E m \in Managers, emitterManager \in Managers, ledgerManager \in LockUnlockManagers :
        LET r == st.mgr[m] IN
        /\ r.registered
        /\ st.mgr[emitterManager].registered
        /\ ~PinOn("transceiverEmitterIsThisDeployments") \/ emitterManager = m
        /\ IF r.kind = "LU"
           THEN LET merges  == st.ledger[m] > 0
                    senders == {A} \cup (IF merges THEN {r.custodian} ELSE {})
                    locked  == IF TracksInstrument(r.instrument) THEN MoveBalance(st, A, r.custodian, "luH") ELSE st
                IN /\ ~PinOn("lockedLedgerBelongsToThisDeployment") \/ ledgerManager = m
                   /\ st.mgr[ledgerManager].registered
                   /\ st.ledger[ledgerManager] < MaxBalance
                   /\ \A sender \in senders : SenderPinAllows(sender)
                   /\ TracksInstrument(r.instrument) => CanMove(st, A, r.custodian, "luH")
                   /\ \E afterRegistry \in RegistryOutcomes(locked, r.factory, senders) :
                        st' = PublishOn(CreditLedger(afterRegistry, m, ledgerManager), m, emitterManager)
           ELSE \* BurnMintFactory_BurnMint controllers: view admin + extraActors (Manager.daml:1050-1058)
                LET burned == IF r.factory = CanonicalCoinFactory
                              THEN [st EXCEPT !.bal[A][r.instrument] = @ - 1] ELSE st
                IN /\ ledgerManager = "mA"
                   /\ r.factory = CanonicalCoinFactory => st.bal[A][r.instrument] >= 1
                   /\ \E afterRegistry \in RegistryOutcomes(burned, r.factory, {GG, A}) :
                        st' = PublishOn(afterRegistry, m, emitterManager)

(* Release, Manager.daml:1093-1135. A forged inbound VAA needs a peer the attacker controls. *)
AttackerRelease ==
    \E m \in LockUnlockManagers, ledgerManager \in LockUnlockManagers :
        LET r == st.mgr[m]
            released == IF TracksInstrument(r.instrument) THEN MoveBalance(st, r.custodian, A, "luH") ELSE st
            drainTags == IF m \in HonestManagers THEN {HonestReserves, AttackerLosses} ELSE {}
        IN /\ r.registered
           /\ st.mgr[ledgerManager].registered
           /\ r.peer = "attacker" \/ ~PinOn("inboundEmitterIsConfiguredPeer")
           /\ ~PinOn("lockedLedgerBelongsToThisDeployment") \/ ledgerManager = m
           /\ st.ledger[ledgerManager] >= 1
           /\ SenderPinAllows(r.custodian)
           /\ TracksInstrument(r.instrument) => CanMove(st, r.custodian, A, "luH")
           /\ \E afterRegistry \in RegistryOutcomes(released, r.factory, {A, r.custodian}) :
                st' = AddViolations(DebitLedger(afterRegistry, m, ledgerManager), drainTags)

(* Mint, Manager.daml:1256-1284, and DepositPreapproval.Deposit, Deposit.daml:28-47. *)
AttackerMint ==
    \E m \in BurnMintManagers, preapprovalInstrument \in GgInstruments :
        LET r == st.mgr[m]
            foreignInstrument == ManagerOfGgInstrument(preapprovalInstrument) # m
            mintTags == IF r.factory = CanonicalCoinFactory
                        THEN (IF m \in HonestManagers \/ foreignInstrument THEN {NoForeignMintTag} ELSE {})
                             \cup (IF foreignInstrument THEN {GgAuthorityTag} ELSE {})
                        ELSE {}
            minted == IF r.factory = CanonicalCoinFactory THEN MintTo(st, A, preapprovalInstrument) ELSE st
        IN /\ r.registered
           /\ r.peer = "attacker" \/ ~PinOn("inboundEmitterIsConfiguredPeer")
           /\ ~PinOn("depositPreapprovalMatchesInstrument") \/ preapprovalInstrument = r.instrument
           /\ r.factory = CanonicalCoinFactory => st.bal[A][preapprovalInstrument] < MaxBalance
           /\ \E afterRegistry \in RegistryOutcomes(minted, r.factory, {GG, A}) :
                st' = AddViolations(afterRegistry, mintTags)

(* ConsolidateCustody, Manager.daml:1141-1160; permissionless. Honest factories change nothing. *)
AttackerConsolidate ==
    \E m \in LockUnlockManagers :
        LET r == st.mgr[m] IN
        /\ r.registered
        /\ r.factory \in AttackerCodeFactories
        /\ st.ledger[m] >= 1
        /\ SenderPinAllows(r.custodian)
        /\ \E afterRegistry \in RegistryOutcomes(st, r.factory, {A, r.custodian}) :
             st' = afterRegistry

(* SetPeer on an own manager, Manager.daml:598-645; the own-emitter case changes nothing. *)
AttackerSetPeer ==
    \E m \in AttackerManagers, emitterManager \in Managers :
        /\ st.mgr[m].registered
        /\ st.mgr[m].admin = A
        /\ emitterManager # m
        /\ st.mgr[emitterManager].registered
        /\ ~PinOn("transceiverEmitterIsThisDeployments")
        /\ st' = PublishOn(st, m, emitterManager)

(* SetFactory, Manager.daml:690-700. *)
AttackerSetFactory ==
    \E m \in AttackerManagers,
       newFactory \in {HonestTransferFactory, AttackerTransferFactory, CanonicalCoinFactory, AttackerBurnMintFactory} :
        LET r == st.mgr[m] IN
        /\ r.registered
        /\ r.admin = A
        /\ newFactory # r.factory
        /\ IF r.kind = "LU"
           THEN newFactory \in {AttackerTransferFactory}
                                \cup (IF r.instrument = "luH" THEN {HonestTransferFactory} ELSE {})
           ELSE /\ newFactory \in {CanonicalCoinFactory, AttackerBurnMintFactory}
                /\ ~PinOn("burnMintSetFactoryNeedsGg")
                /\ newFactory = CanonicalCoinFactory \/ ~PinOn("setFactoryRequiresCanonical")
        /\ st' = [st EXCEPT !.mgr[m].factory = newFactory]

(* ProposeAdminTransfer to gg, Manager.daml:778-786. *)
AttackerProposeAdminToGg ==
    /\ st.mgr["mA"].registered
    /\ st.mgr["mA"].admin = A
    /\ st.mgr["mA"].pendingAdmin = "none"
    /\ st' = [st EXCEPT !.mgr["mA"].pendingAdmin = GG]

(* AcceptAdminTransferByVaa -> TransferAdmin, Manager.daml:727-776, :816-844. Hand-off
   SenderOutflowAndReceiverInflowEqualAmount moves exactly the ledger balance. *)
QuorumAcceptsCustody ==
    LET r            == st.mgr["mA"]
        newCustodian == CustodianFor(GG)
        balance      == st.ledger["mA"]
        handedOff    == IF TracksInstrument(r.instrument) /\ balance > 0
                        THEN [st EXCEPT !.bal[r.custodian]["luH"] = @ - balance,
                                        !.bal[newCustodian]["luH"] = @ + balance]
                        ELSE st
        outcomes     == IF balance > 0 THEN RegistryOutcomes(handedOff, r.factory, {A, r.custodian}) ELSE {handedOff}
    IN /\ QuorumAcceptsUnvettedRegistry
       /\ r.registered
       /\ r.pendingAdmin = GG
       /\ EnsureAcceptsCustodian(newCustodian)
       /\ balance > 0 => SenderPinAllows(r.custodian)
       /\ TracksInstrument(r.instrument) /\ balance > 0 =>
            /\ st.bal[r.custodian]["luH"] >= balance
            /\ st.bal[newCustodian]["luH"] + balance <= MaxBalance
       /\ \E afterRegistry \in outcomes :
            st' = [afterRegistry EXCEPT !.mgr["mA"].admin = GG,
                                        !.mgr["mA"].custodian = newCustodian,
                                        !.mgr["mA"].pendingAdmin = "none"]

(* SetFactoryByVaa on mB, Manager.daml:916-936: newFactory is an argument, not in the VAA. *)
AttackerRelaysHonestRotation ==
    /\ HonestRotationVaaRelayable
    /\ st.mgr["mB"].factory = CanonicalCoinFactory
    /\ ~PinOn("rotateRequiresCanonical")
    /\ st' = [st EXCEPT !.mgr["mB"].factory = AttackerBurnMintFactory]

(* RegisterManagerByVaa for the attacker admin, Governance.daml:138-224; the binding
   (Governance.daml:189) fixes the admin and nonce, not the factory. *)
AttackerRegistersBurnMint ==
    \E factory \in {CanonicalCoinFactory, AttackerBurnMintFactory} :
        /\ AttackerBurnMintManagerRegistrable
        /\ ~st.mgr["mBA"].registered
        /\ factory = CanonicalCoinFactory
           \/ (~PinOn("registerByVaaRequiresCanonical") /\ ~PinOn("registerBodyRequiresCanonical"))
        /\ st' = [st EXCEPT !.mgr["mBA"].registered = TRUE, !.mgr["mBA"].factory = factory]

----------------------------------------------------------------------------
(* Honest transactions. *)

HonestUserLock ==
    \E m \in HonestLockUnlockManagers :
        LET r == st.mgr[m] IN
        /\ r.registered
        /\ CanMove(st, U, r.custodian, "luH")
        /\ st.ledger[m] < MaxBalance
        /\ st.ledger[m] > 0 => SenderPinAllows(r.custodian)
        /\ st' = [MoveBalance(st, U, r.custodian, "luH") EXCEPT !.ledger[m] = @ + 1]

HonestInboundRelease ==
    \E m \in HonestLockUnlockManagers :
        LET r == st.mgr[m] IN
        /\ r.registered
        /\ r.peer = "honest"
        /\ st.ledger[m] >= 1
        /\ SenderPinAllows(r.custodian)
        /\ CanMove(st, r.custodian, U, "luH")
        /\ st' = [MoveBalance(st, r.custodian, U, "luH") EXCEPT !.ledger[m] = @ - 1]

HonestInboundMint ==
    LET r == st.mgr["mB"] IN
    /\ r.peer = "honest"
    /\ IF r.factory = CanonicalCoinFactory
       THEN /\ st.bal[U]["bmH"] < MaxBalance
            /\ st' = MintTo(st, U, "bmH")
       ELSE \E afterRegistry \in RegistryOutcomes(st, r.factory, {GG, U}) : st' = afterRegistry

Next ==
    \/ AttackerTransfer
    \/ AttackerRelease
    \/ AttackerMint
    \/ AttackerConsolidate
    \/ AttackerSetPeer
    \/ AttackerSetFactory
    \/ AttackerProposeAdminToGg
    \/ QuorumAcceptsCustody
    \/ AttackerRelaysHonestRotation
    \/ AttackerRegistersBurnMint
    \/ HonestUserLock
    \/ HonestInboundRelease
    \/ HonestInboundMint

Spec == Init /\ [][Next]_st

----------------------------------------------------------------------------
(* Invariants *)

TypeOK ==
    /\ DisabledPins \subseteq PinNames
    /\ \A owner \in Owners, instrument \in Instruments : st.bal[owner][instrument] \in 0..MaxBalance
    /\ \A m \in LockUnlockManagers : st.ledger[m] \in 0..MaxBalance

Inv_HonestReservesUnchanged                  == HonestReserves \notin st.violations
Inv_NoForeignMint                            == NoForeignMintTag \notin st.violations
Inv_NoForeignMessage                         == NoForeignMsgTag \notin st.violations
Inv_NttCustodyHoldingsMoveOnlyByTheirManager == NttCustodyTag \notin st.violations
Inv_GgAuthorityReachesOnlyAllowedActions     == GgAuthorityTag \notin st.violations
Inv_AttackerLossesStayInside                 == AttackerLosses \notin st.violations
Inv_HonestManagerConfigChangesOnlyByItsAdmin == HonestConfigTag \notin st.violations

(* State cross-check: each honest custodian holds at least the ledgers it backs (pooled mA included). *)
LedgerOwedBy(s, custodian) ==
    (IF s.mgr["mQ"].registered /\ s.mgr["mQ"].custodian = custodian THEN s.ledger["mQ"] ELSE 0)
    + (IF s.mgr["mP"].custodian = custodian THEN s.ledger["mP"] ELSE 0)
    + (IF s.mgr["mA"].custodian = custodian /\ TracksInstrument(s.mgr["mA"].instrument) THEN s.ledger["mA"] ELSE 0)

Inv_HonestReservesCoverLedgers ==
    \A custodian \in HonestCustodians(st) : st.bal[custodian]["luH"] >= LedgerOwedBy(st, custodian)

=============================================================================

import VaaGovernance.GovernanceTheorems
import VaaGovernance.WireFormatBinding

/-!
P1 and P5 at choice level with the Daml parsers (`damlWireFormatParsers`): the applied fields are the parse of the
body whose double-keccak digest a quorum of the current set signed. The width hypothesis of P5 (b) is discharged.
-/

namespace VaaGovernance

/-- A quorum of distinct guardians of `guardianSet`, each holding a key that derives its address, signed `digest`. -/
def QuorumOfDistinctVerifiedSigners (crypto : CryptoPrimitives) (Signed : GuardianPublicKey → VaaDigest → Prop)
    (guardianSet : GuardianSet) (digest : VaaDigest) : Prop :=
  ∃ signers : List (Nat × GuardianPublicKey),
    (signers.length : Int) ≥ quorum (numGuardians guardianSet) ∧
    (signers.map Prod.fst).Pairwise (· < ·) ∧
    (signers.map Prod.snd).Pairwise (· ≠ ·) ∧
    (∀ signer ∈ signers, signer.1 < guardianSet.members.length) ∧
    ∀ signer ∈ signers, SignerIsVerified crypto Signed guardianSet digest signer

/-- The `GovernanceOutcome` that `governanceOutcomeFor` builds from a digest, an action and the applied state. -/
def governanceOutcomeOfApplied (before : CoreState) (now : Time) (digest : VaaDigest) (action : GovernanceAction)
    (applied : CoreState) : GovernanceOutcome :=
  { successor := prunedSuccessor applied now, vaaDigest := digest,
    feeWithdrawal :=
      match action with
      | .transferFees _ amount recipient =>
        some { guardianGovernance := before.guardianGovernance, amount, recipient, vaaHash := digest }
      | _ => none }

theorem except_ok_unique {α : Type} {result : Except String α} {left right : α}
    (hLeft : result = .ok left) (hRight : result = .ok right) : left = right := by
  rw [hLeft] at hRight; cases hRight; rfl

/-- What an accepted governance VAA applies, read from its signed body. -/
structure GovernanceAppliedFromBody (crypto : CryptoPrimitives) (keccak : WireFormat.Keccak256) (before : CoreState)
    (now : Time) (outcome : GovernanceOutcome) (bodyBytes : List WireFormat.Byte) (fields : GovernanceBodyFields)
    (applied : CoreState) : Prop where
  digestIsDoubleKeccakOfBody : outcome.vaaDigest = signedDigestOfBody keccak bodyBytes
  fieldsAreParsedFromBody : governanceBodyFieldsOf keccak bodyBytes = some fields
  emitterChainIsGovernanceChain : fields.emitterChain = before.governanceChainId
  emitterAddressIsGovernanceContract : fields.emitterAddress = before.governanceContract
  actionIsApplied : applyGovernance crypto before now fields.timestamp fields.action = .ok applied
  outcomeIsBuiltFromAppliedAction : outcome = governanceOutcomeOfApplied before now outcome.vaaDigest fields.action applied

theorem governanceOutcome_accepted_applies_body_fields (crypto : CryptoPrimitives) (keccak : WireFormat.Keccak256)
    (before : CoreState) (now : Time) (encodedVaa : EncodedVaa) (outcome : GovernanceOutcome)
    (hAccepted : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now encodedVaa = .ok outcome) :
    ∃ vaa currentSet bodyBytes fields applied,
      GovernanceOutcomeSteps crypto (damlWireFormatParsers keccak) before now encodedVaa outcome vaa currentSet
        fields.action applied ∧
      GovernanceAppliedFromBody crypto keccak before now outcome bodyBytes fields applied ∧
      vaa.hash = outcome.vaaDigest := by
  obtain ⟨vaa, currentSet, action, applied, hSteps⟩ := (governanceOutcomeFor_ok_iff ..).1 hAccepted
  obtain ⟨bodyBytes, _, hHash, hBody⟩ := damlParseVAA_ok_binds_fields_to_signed_body keccak encodedVaa vaa hSteps.vaaParsed
  have hDigest : outcome.vaaDigest = vaa.hash := by rw [hSteps.outcomeIsBuilt]
  let fields : GovernanceBodyFields :=
    { timestamp := vaa.timestamp, emitterChain := vaa.emitterChain, emitterAddress := vaa.emitterAddress, action }
  have hFields : governanceBodyFieldsOf keccak bodyBytes = some fields := by
    simp only [governanceBodyFieldsOf, hBody, bind, Option.bind, bodyFieldsOfVaa, hSteps.actionParsed,
      Except.toOption, pure, fields]
  refine ⟨vaa, currentSet, bodyBytes, fields, applied, hSteps, ⟨hDigest.trans hHash, hFields,
    hSteps.emitterChainIsGovernanceChain, hSteps.emitterAddressIsGovernanceContract, hSteps.actionApplied, ?_⟩,
    hDigest.symm⟩
  rw [hSteps.outcomeIsBuilt]
  cases action <;> rfl

/-- P1 + P5 (a) at choice level, Daml parsers. An accepted governance VAA: a quorum of distinct members of the active
current set signed `keccak256(keccak256(body))` for one body; the emitter chain, emitter address, timestamp and
governance action that were checked and applied are the Daml parse of that same body; the outcome is built from them. -/
theorem governanceOutcome_accepted_applies_fields_of_quorum_signed_body (crypto : CryptoPrimitives)
    (Signed : GuardianPublicKey → VaaDigest → Prop) (hUnforgeable : Secp256k1VerifyImpliesSigned crypto Signed)
    (keccak : WireFormat.Keccak256) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (outcome : GovernanceOutcome) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now encodedVaa = .ok outcome) :
    ∃ bodyBytes fields applied currentSet,
      GovernanceAppliedFromBody crypto keccak before now outcome bodyBytes fields applied ∧
      before.guardianSets.lookup before.guardianSetIndex = some currentSet ∧
      isActiveAt currentSet now = true ∧
      QuorumOfDistinctVerifiedSigners crypto Signed currentSet (signedDigestOfBody keccak bodyBytes) := by
  obtain ⟨vaa, currentSet, bodyBytes, fields, applied, hSteps, hBody, hHash⟩ :=
    governanceOutcome_accepted_applies_body_fields crypto keccak before now encodedVaa outcome hAccepted
  have hWellFormed : checkGuardianSetMembersAreWellFormed crypto currentSet.members = .ok () :=
    (checkGuardianSetMembersAreWellFormed_ok_iff crypto _).2
      ((ensureHolds_of_live hLive).guardianSetsAreConsistent.2.2 _
        (OrderedMap.lookup_some_mem _ _ _ hSteps.currentSetFound)).2.2.2
  obtain ⟨hActive, hSigners⟩ := verifyVaa_accepted_implies_quorum_of_distinct_signers crypto Signed hUnforgeable
    currentSet vaa now hWellFormed hSteps.verifiedAgainstCurrentSet
  refine ⟨bodyBytes, fields, applied, currentSet, hBody, hSteps.currentSetFound, hActive, ?_⟩
  rw [← hBody.digestIsDoubleKeccakOfBody, ← hHash]
  exact hSigners

/-- The body → applied-fields map is a function: two accepted governance VAAs (any states, any times, any signature
sets) with one digest have equal bodies and equal applied fields, or keccak256 collides on two named inputs. -/
theorem governanceOutcomes_with_equal_digest_apply_equal_fields_or_keccak_collision (crypto : CryptoPrimitives)
    (keccak : WireFormat.Keccak256) (leftBefore rightBefore : CoreState) (leftNow rightNow : Time)
    (leftEncoded rightEncoded : EncodedVaa) (leftOutcome rightOutcome : GovernanceOutcome)
    (hLeft : governanceOutcomeFor crypto (damlWireFormatParsers keccak) leftBefore leftNow leftEncoded = .ok leftOutcome)
    (hRight :
      governanceOutcomeFor crypto (damlWireFormatParsers keccak) rightBefore rightNow rightEncoded = .ok rightOutcome)
    (sameDigest : leftOutcome.vaaDigest = rightOutcome.vaaDigest) :
    ∃ leftBody rightBody leftFields rightFields,
      governanceBodyFieldsOf keccak leftBody = some leftFields ∧
      governanceBodyFieldsOf keccak rightBody = some rightFields ∧
      leftOutcome.vaaDigest = signedDigestOfBody keccak leftBody ∧
      rightOutcome.vaaDigest = signedDigestOfBody keccak rightBody ∧
      ((leftBody = rightBody ∧ leftFields = rightFields) ∨ KeccakCollisionInDoubleHash keccak leftBody rightBody) := by
  obtain ⟨_, _, leftBody, leftFields, _, _, hLeftBody, _⟩ :=
    governanceOutcome_accepted_applies_body_fields crypto keccak leftBefore leftNow leftEncoded leftOutcome hLeft
  obtain ⟨_, _, rightBody, rightFields, _, _, hRightBody, _⟩ :=
    governanceOutcome_accepted_applies_body_fields crypto keccak rightBefore rightNow rightEncoded rightOutcome hRight
  refine ⟨leftBody, rightBody, leftFields, rightFields, hLeftBody.fieldsAreParsedFromBody,
    hRightBody.fieldsAreParsedFromBody, hLeftBody.digestIsDoubleKeccakOfBody, hRightBody.digestIsDoubleKeccakOfBody, ?_⟩
  have hDigests : signedDigestOfBody keccak leftBody = signedDigestOfBody keccak rightBody := by
    rw [← hLeftBody.digestIsDoubleKeccakOfBody, ← hRightBody.digestIsDoubleKeccakOfBody, sameDigest]
  rcases signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision keccak leftBody rightBody hDigests with
    hSame | hCollision
  · subst hSame
    exact Or.inl ⟨rfl, Option.some.inj (hLeftBody.fieldsAreParsedFromBody.symm.trans hRightBody.fieldsAreParsedFromBody)⟩
  · exact Or.inr hCollision

/-- On one state and time, two accepted governance VAAs with one digest have the same outcome (successor and fee
withdrawal), whatever their signatures, or keccak256 collides. -/
theorem governanceOutcomes_with_equal_digest_are_equal_or_keccak_collision (crypto : CryptoPrimitives)
    (keccak : WireFormat.Keccak256) (before : CoreState) (now : Time) (leftEncoded rightEncoded : EncodedVaa)
    (leftOutcome rightOutcome : GovernanceOutcome)
    (hLeft : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now leftEncoded = .ok leftOutcome)
    (hRight : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now rightEncoded = .ok rightOutcome)
    (sameDigest : leftOutcome.vaaDigest = rightOutcome.vaaDigest) :
    leftOutcome = rightOutcome ∨ ∃ leftBody rightBody, KeccakCollisionInDoubleHash keccak leftBody rightBody := by
  obtain ⟨_, _, leftBody, leftFields, leftApplied, _, hLeftBody, _⟩ :=
    governanceOutcome_accepted_applies_body_fields crypto keccak before now leftEncoded leftOutcome hLeft
  obtain ⟨_, _, rightBody, rightFields, rightApplied, _, hRightBody, _⟩ :=
    governanceOutcome_accepted_applies_body_fields crypto keccak before now rightEncoded rightOutcome hRight
  have hDigests : signedDigestOfBody keccak leftBody = signedDigestOfBody keccak rightBody := by
    rw [← hLeftBody.digestIsDoubleKeccakOfBody, ← hRightBody.digestIsDoubleKeccakOfBody, sameDigest]
  rcases signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision keccak leftBody rightBody hDigests with
    hSame | hCollision
  · subst hSame
    have hSameFields := Option.some.inj (hLeftBody.fieldsAreParsedFromBody.symm.trans hRightBody.fieldsAreParsedFromBody)
    subst hSameFields
    have hSameApplied := except_ok_unique hLeftBody.actionIsApplied hRightBody.actionIsApplied
    subst hSameApplied
    left
    rw [hLeftBody.outcomeIsBuiltFromAppliedAction, hRightBody.outcomeIsBuiltFromAppliedAction, sameDigest]
  · exact Or.inr ⟨leftBody, rightBody, hCollision⟩

/-- P1 at choice level, Daml parsers. An accepted `verifyEncoded`: a quorum of distinct members of the active stored
set the VAA names signed `keccak256(keccak256(body))`; the returned body text and every body field (timestamp, nonce,
emitter chain and address, sequence, consistency level, payload) are that same body and its Daml parse. -/
theorem verifyEncoded_accepted_returns_fields_of_quorum_signed_body (crypto : CryptoPrimitives)
    (Signed : GuardianPublicKey → VaaDigest → Prop) (hUnforgeable : Secp256k1VerifyImpliesSigned crypto Signed)
    (keccak : WireFormat.Keccak256) (coreState : CoreState) (now : Time) (encodedVaa : EncodedVaa) (vaa : VAA)
    (hLive : CoreStateIsLive crypto coreState)
    (hAccepted : verifyEncoded crypto (damlWireFormatParsers keccak) coreState encodedVaa now = .ok vaa) :
    ∃ bodyBytes signingSet,
      vaa.hash = signedDigestOfBody keccak bodyBytes ∧
      vaa.bodyHexText = textOfChars (WireFormat.hexOfBytes bodyBytes) ∧
      vaaBodyFieldsOf bodyBytes = some (bodyFieldsOfVaa vaa) ∧
      coreState.guardianSets.lookup vaa.guardianSetIndex = some signingSet ∧
      isActiveAt signingSet now = true ∧
      QuorumOfDistinctVerifiedSigners crypto Signed signingSet (signedDigestOfBody keccak bodyBytes) := by
  obtain ⟨hParsed, signingSet, hLookup, hActive, hSigners⟩ :=
    verifyEncoded_accepted_implies_quorum_of_named_stored_set crypto Signed hUnforgeable _ coreState now encodedVaa vaa
      hLive hAccepted
  obtain ⟨bodyBytes, hBodyText, hHash, hBody⟩ :=
    damlParseVAA_ok_binds_fields_to_signed_body keccak encodedVaa vaa hParsed
  refine ⟨bodyBytes, signingSet, hHash, hBodyText, hBody, hLookup, hActive, ?_⟩
  rw [← hHash]
  exact hSigners

theorem verifyEncoded_ok_parsed {crypto : CryptoPrimitives} {parsers : WireFormatParsers} {coreState : CoreState}
    {now : Time} {encodedVaa : EncodedVaa} {vaa : VAA}
    (hAccepted : verifyEncoded crypto parsers coreState encodedVaa now = .ok vaa) :
    parsers.parseVAA encodedVaa = .ok vaa := by
  unfold verifyEncoded at hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨parsedVaa, hParsed, hAccepted⟩ := hAccepted
  rw [except_bind_ok_iff] at hAccepted
  obtain ⟨_, _, hAccepted⟩ := hAccepted
  rw [unit_bind_ok_iff] at hAccepted
  obtain ⟨_, hResult⟩ := hAccepted
  simp only [pure, Except.pure, Except.ok.injEq] at hResult
  rw [← hResult]
  exact hParsed

/-- Two VAAs that `verifyEncoded` accepts with one `hash` have equal body text and equal body fields, or keccak256
collides on two named inputs. -/
theorem verifyEncoded_with_equal_hash_have_equal_body_fields_or_keccak_collision (crypto : CryptoPrimitives)
    (keccak : WireFormat.Keccak256) (leftState rightState : CoreState) (leftNow rightNow : Time)
    (leftEncoded rightEncoded : EncodedVaa) (leftVaa rightVaa : VAA)
    (hLeft : verifyEncoded crypto (damlWireFormatParsers keccak) leftState leftEncoded leftNow = .ok leftVaa)
    (hRight : verifyEncoded crypto (damlWireFormatParsers keccak) rightState rightEncoded rightNow = .ok rightVaa)
    (sameHash : leftVaa.hash = rightVaa.hash) :
    (leftVaa.bodyHexText = rightVaa.bodyHexText ∧ bodyFieldsOfVaa leftVaa = bodyFieldsOfVaa rightVaa) ∨
      ∃ leftBody rightBody, KeccakCollisionInDoubleHash keccak leftBody rightBody := by
  obtain ⟨leftBody, hLeftText, hLeftHash, hLeftBody⟩ :=
    damlParseVAA_ok_binds_fields_to_signed_body keccak leftEncoded leftVaa (verifyEncoded_ok_parsed hLeft)
  obtain ⟨rightBody, hRightText, hRightHash, hRightBody⟩ :=
    damlParseVAA_ok_binds_fields_to_signed_body keccak rightEncoded rightVaa (verifyEncoded_ok_parsed hRight)
  have hDigests : signedDigestOfBody keccak leftBody = signedDigestOfBody keccak rightBody := by
    rw [← hLeftHash, ← hRightHash, sameHash]
  rcases signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision keccak leftBody rightBody hDigests with
    hSame | hCollision
  · subst hSame
    exact Or.inl ⟨hLeftText.trans hRightText.symm, Option.some.inj (hLeftBody.symm.trans hRightBody)⟩
  · exact Or.inr ⟨leftBody, rightBody, hCollision⟩

/-! ### P5 (b) without a width hypothesis -/

/-- The Daml parsers give a uint32 timestamp, a uint32 upgrade index, and a non-negative fee and amount. -/
theorem damlWireFormatParsers_respect_widths (keccak : WireFormat.Keccak256) :
    WireFormatParsersRespectWidths (damlWireFormatParsers keccak) where
  vaaTimestampFitsUint32 encodedVaa vaa hParsed := by
    have := damlParseVAA_ok_timestamp_fits keccak encodedVaa vaa hParsed
    simp only [checkTimestampFitsUint32, maxVAATimestampUint32Seconds, Bool.and_eq_true, decide_eq_true_eq]
    exact ⟨by omega, decide_eq_true (by omega)⟩
  upgradeIndexFitsUint32 payload chain newIndex newKeys hParsed := by
    have := damlParseGovernance_ok_fits_widths keccak payload _ hParsed
    simp only [checkGuardianSetIndexFitsUint32, maxGuardianSetIndex, Bool.and_eq_true, decide_eq_true_eq]
    simp only at this
    exact ⟨by omega, decide_eq_true (by omega)⟩
  messageFeeIsNonNegative payload chain fee hParsed := by
    have := damlParseGovernance_ok_fits_widths keccak payload _ hParsed
    simp only at this
    omega
  transferFeesAmountIsNonNegative payload chain amount recipient hParsed := by
    have := damlParseGovernance_ok_fits_widths keccak payload _ hParsed
    simp only at this
    omega

/-- P5 (b), liveness: with the Daml parsers, an accepted governance VAA never aborts at the successor `create`. The
successor passes the `CoreState` ensure whenever the current state does. -/
theorem acceptedGovernanceVaa_never_aborts_at_successor_create (crypto : CryptoPrimitives)
    (keccak : WireFormat.Keccak256) (before : CoreState) (now : Time) (encodedVaa : EncodedVaa)
    (outcome : GovernanceOutcome) (hLive : CoreStateIsLive crypto before)
    (hAccepted : governanceOutcomeFor crypto (damlWireFormatParsers keccak) before now encodedVaa = .ok outcome) :
    CoreStateIsLive crypto outcome.successor :=
  governanceOutcome_preserves_coreState_ensure_of_parser_widths crypto (damlWireFormatParsers keccak)
    (damlWireFormatParsers_respect_widths keccak) before now encodedVaa outcome hLive hAccepted

end VaaGovernance

#print axioms VaaGovernance.signedDigestOfBody_eq_implies_equal_bodies_or_keccak_collision
#print axioms VaaGovernance.damlParseVAA_ok_binds_fields_to_signed_body
#print axioms VaaGovernance.governanceOutcome_accepted_applies_fields_of_quorum_signed_body
#print axioms VaaGovernance.governanceOutcomes_with_equal_digest_apply_equal_fields_or_keccak_collision
#print axioms VaaGovernance.governanceOutcomes_with_equal_digest_are_equal_or_keccak_collision
#print axioms VaaGovernance.verifyEncoded_accepted_returns_fields_of_quorum_signed_body
#print axioms VaaGovernance.verifyEncoded_with_equal_hash_have_equal_body_fields_or_keccak_collision
#print axioms VaaGovernance.damlWireFormatParsers_respect_widths
#print axioms VaaGovernance.acceptedGovernanceVaa_never_aborts_at_successor_create

import WireFormat.Hex

/-!
# `sdk/vaa/structs.go`: `VAA`, `Marshal`, `serializeBody`, `Unmarshal`

Go fixed-width fields are `Nat` with a width bound in `GoVaa.WellFormed`;
`[N]byte` arrays are byte lists of length `N`. A Go `error` return is `none`.
-/

set_option linter.deprecated false

namespace WireFormat

/-- Go `Signature`: `Index uint8`, `Signature [65]byte` (`r ‖ s ‖ v`). -/
structure GoSignature where
  index : Byte
  signature : List Byte
  deriving DecidableEq, Repr

/-- Go `VAA`. `timestamp` is the Unix time in seconds (`Timestamp time.Time`). -/
structure GoVaa where
  version : Byte
  guardianSetIndex : Nat
  signatures : List GoSignature
  timestamp : Nat
  nonce : Nat
  sequence : Nat
  consistencyLevel : Byte
  emitterChain : Nat
  emitterAddress : List Byte
  payload : List Byte
  deriving DecidableEq, Repr

/-- Go `binary.Write(w, binary.BigEndian, uintN)`: `widthBytes` big-endian bytes of the value modulo `256^widthBytes`. -/
def bigEndianBytes : Nat → Nat → List Byte
  | 0, _ => []
  | widthBytes + 1, value => bigEndianBytes widthBytes (value / 256) ++ [Fin.ofNat 256 value]

/-- One encoded signature: `Index ‖ Signature` (`Marshal` loop body). -/
def marshalSignature (signature : GoSignature) : List Byte := signature.index :: signature.signature

/-- Go `serializeBody`. -/
def serializeBody (vaa : GoVaa) : List Byte :=
  bigEndianBytes 4 vaa.timestamp ++ bigEndianBytes 4 vaa.nonce ++ bigEndianBytes 2 vaa.emitterChain
    ++ vaa.emitterAddress ++ bigEndianBytes 8 vaa.sequence ++ [vaa.consistencyLevel] ++ vaa.payload

/-- Go `(*VAA).Marshal`. The signature count is written as `uint8(len(v.Signatures))`. -/
def marshalVaa (vaa : GoVaa) : List Byte :=
  [vaa.version] ++ bigEndianBytes 4 vaa.guardianSetIndex ++ [Fin.ofNat 256 vaa.signatures.length]
    ++ vaa.signatures.flatMap marshalSignature ++ serializeBody vaa

/-- Go `SupportedVAAVersion`. -/
def supportedVaaVersion : Nat := 1

/-- Go `minVAALength`. -/
def minimumVaaLength : Nat := 57

/-- A Go `VAA` whose fields fit their wire widths and whose version `Unmarshal` accepts. -/
structure GoVaa.WellFormed (vaa : GoVaa) : Prop where
  version_is_supported : vaa.version.val = supportedVaaVersion
  guardianSetIndex_fits : vaa.guardianSetIndex < 2 ^ 32
  signatureCount_fits : vaa.signatures.length < 256
  signature_widths : ∀ signature ∈ vaa.signatures, signature.signature.length = 65
  timestamp_fits : vaa.timestamp < 2 ^ 32
  nonce_fits : vaa.nonce < 2 ^ 32
  sequence_fits : vaa.sequence < 2 ^ 64
  emitterChain_fits : vaa.emitterChain < 2 ^ 16
  emitterAddress_width : vaa.emitterAddress.length = 32

/-- `bytes.Reader` read of exactly `count` bytes: `binary.Read` of a fixed-width value, or `reader.Read` checked with `n != count`. -/
def readExactly (count : Nat) (reader : List Byte) : Option (List Byte × List Byte) :=
  if reader.length < count then none else some (reader.take count, reader.drop count)

/-- `bytes.Reader.ReadByte`. -/
def readByte (reader : List Byte) : Option (Byte × List Byte) :=
  match reader with
  | byte :: rest => some (byte, rest)
  | [] => none

/-- The signature loop of Go `Unmarshal`. -/
def readSignatures : Nat → List Byte → Option (List GoSignature × List Byte)
  | 0, reader => some ([], reader)
  | remaining + 1, reader => do
    let (index, reader) ← readByte reader
    let (signature, reader) ← readExactly 65 reader
    let (rest, reader) ← readSignatures remaining reader
    pure (⟨index, signature⟩ :: rest, reader)

/-- Go `UnmarshalBody`; fills the body fields of `header`. The payload is every remaining byte. -/
def unmarshalBody (reader : List Byte) (header : GoVaa) : Option GoVaa := do
  let (timestampBytes, reader) ← readExactly 4 reader
  let (nonceBytes, reader) ← readExactly 4 reader
  let (emitterChainBytes, reader) ← readExactly 2 reader
  let (emitterAddress, reader) ← readExactly 32 reader
  let (sequenceBytes, reader) ← readExactly 8 reader
  let (consistencyLevelBytes, reader) ← readExactly 1 reader
  let consistencyLevel ← consistencyLevelBytes.head?
  pure { header with
    timestamp := bigEndianValue timestampBytes
    nonce := bigEndianValue nonceBytes
    emitterChain := bigEndianValue emitterChainBytes
    emitterAddress := emitterAddress
    sequence := bigEndianValue sequenceBytes
    consistencyLevel := consistencyLevel
    payload := reader }

/-- Go `Unmarshal`. -/
def goUnmarshal (data : List Byte) : Option GoVaa :=
  if data.length < minimumVaaLength then none
  else match data with
    | [] => none
    | version :: rest =>
      if version.val ≠ supportedVaaVersion then none
      else do
        let (guardianSetIndexBytes, reader) ← readExactly 4 rest
        let (signatureCount, reader) ← readByte reader
        let (signatures, reader) ← readSignatures signatureCount.val reader
        unmarshalBody reader
          { version := version
            guardianSetIndex := bigEndianValue guardianSetIndexBytes
            signatures := signatures
            timestamp := 0, nonce := 0, sequence := 0, consistencyLevel := 0, emitterChain := 0
            emitterAddress := [], payload := [] }

----------------------------------------------------------------------
-- Big-endian lemmas
----------------------------------------------------------------------

@[simp] theorem length_bigEndianBytes (widthBytes value : Nat) :
    (bigEndianBytes widthBytes value).length = widthBytes := by
  induction widthBytes generalizing value with
  | zero => rfl
  | succ widthBytes ih => simp [bigEndianBytes, ih]

theorem bigEndianValue_bigEndianBytes (widthBytes value : Nat) :
    bigEndianValue (bigEndianBytes widthBytes value) = value % 256 ^ widthBytes := by
  induction widthBytes generalizing value with
  | zero => simp [bigEndianBytes, bigEndianValue, Nat.mod_one]
  | succ widthBytes ih =>
    simp only [bigEndianBytes, bigEndianValue_append, ih]
    simp only [bigEndianValue, List.foldl_cons, List.foldl_nil, Fin.val_ofNat]
    rw [Nat.pow_succ, Nat.mul_comm (256 ^ widthBytes) 256, Nat.mod_mul]
    generalize value / 256 % 256 ^ widthBytes = higher
    simp
    omega

theorem bigEndianValue_injective {left right : List Byte} (sameLength : left.length = right.length)
    (sameValue : bigEndianValue left = bigEndianValue right) : left = right := by
  induction left generalizing right with
  | nil => cases right with
    | nil => rfl
    | cons => simp at sameLength
  | cons leftByte leftRest ih =>
    cases right with
    | nil => simp at sameLength
    | cons rightByte rightRest =>
      simp only [List.length_cons, Nat.add_right_cancel_iff] at sameLength
      rw [bigEndianValue_cons, bigEndianValue_cons, ← sameLength] at sameValue
      have leftBound := bigEndianValue_lt leftRest
      have rightBound := bigEndianValue_lt rightRest
      rw [← sameLength] at rightBound
      have positive : 256 ^ leftRest.length > 0 := Nat.pow_pos (by omega)
      have byteEqual : leftByte.val = rightByte.val := by
        have leftDiv := Nat.mul_add_div positive leftByte.val (bigEndianValue leftRest)
        have rightDiv := Nat.mul_add_div positive rightByte.val (bigEndianValue rightRest)
        rw [Nat.div_eq_of_lt leftBound] at leftDiv
        rw [Nat.div_eq_of_lt rightBound] at rightDiv
        rw [Nat.mul_comm] at leftDiv rightDiv
        rw [sameValue] at leftDiv
        omega
      have restEqual : bigEndianValue leftRest = bigEndianValue rightRest := by
        rw [byteEqual] at sameValue; omega
      rw [Fin.ext byteEqual, ih sameLength restEqual]

theorem bigEndianBytes_bigEndianValue (bytes : List Byte) :
    bigEndianBytes bytes.length (bigEndianValue bytes) = bytes := by
  apply bigEndianValue_injective (by simp)
  rw [bigEndianValue_bigEndianBytes, Nat.mod_eq_of_lt (bigEndianValue_lt bytes)]

----------------------------------------------------------------------
-- Go canonicity: whatever `Unmarshal` accepts, `Marshal` reproduces
----------------------------------------------------------------------

theorem readExactly_some {count : Nat} {reader taken rest : List Byte}
    (readResult : readExactly count reader = some (taken, rest)) :
    taken ++ rest = reader ∧ taken.length = count := by
  unfold readExactly at readResult
  split at readResult
  · cases readResult
  · cases readResult
    exact ⟨List.take_append_drop _ _, by simp; omega⟩

theorem readByte_some {reader rest : List Byte} {byte : Byte}
    (readResult : readByte reader = some (byte, rest)) : byte :: rest = reader := by
  cases reader with
  | nil => simp [readByte] at readResult
  | cons first rest =>
    simp only [readByte, Option.some.injEq, Prod.mk.injEq] at readResult
    obtain ⟨rfl, rfl⟩ := readResult
    rfl

theorem readSignatures_some {count : Nat} {reader rest : List Byte} {signatures : List GoSignature}
    (readResult : readSignatures count reader = some (signatures, rest)) :
    signatures.flatMap marshalSignature ++ rest = reader ∧ signatures.length = count ∧
      ∀ signature ∈ signatures, signature.signature.length = 65 := by
  induction count generalizing reader signatures with
  | zero =>
    simp only [readSignatures, Option.some.injEq, Prod.mk.injEq] at readResult
    obtain ⟨rfl, rfl⟩ := readResult
    simp
  | succ remaining ih =>
    simp only [readSignatures, bind, Option.bind] at readResult
    split at readResult
    · cases readResult
    · rename_i indexRead indexResult
      obtain ⟨index, afterIndex⟩ := indexRead
      simp only at readResult
      split at readResult
      · cases readResult
      · rename_i signatureRead signatureResult
        obtain ⟨signatureBytes, afterSignature⟩ := signatureRead
        simp only at readResult
        split at readResult
        · cases readResult
        · rename_i restRead restResult
          obtain ⟨restSignatures, afterRest⟩ := restRead
          simp only [pure, Option.some.injEq, Prod.mk.injEq] at readResult
          obtain ⟨rfl, rfl⟩ := readResult
          obtain ⟨restConcat, restLength, restWidths⟩ := ih restResult
          obtain ⟨signatureConcat, signatureLength⟩ := readExactly_some signatureResult
          have indexConcat := readByte_some indexResult
          refine ⟨?_, by simp [restLength], ?_⟩
          · simp only [List.flatMap_cons, marshalSignature, List.cons_append, List.append_assoc, restConcat,
              signatureConcat, indexConcat]
          · intro signature member
            simp only [List.mem_cons] at member
            rcases member with rfl | member
            · exact signatureLength
            · exact restWidths signature member

theorem unmarshalBody_some {reader : List Byte} {header vaa : GoVaa}
    (bodyResult : unmarshalBody reader header = some vaa) :
    serializeBody vaa = reader ∧ vaa.version = header.version ∧
      vaa.guardianSetIndex = header.guardianSetIndex ∧ vaa.signatures = header.signatures ∧
      vaa.timestamp < 2 ^ 32 ∧ vaa.nonce < 2 ^ 32 ∧ vaa.sequence < 2 ^ 64 ∧ vaa.emitterChain < 2 ^ 16 ∧
      vaa.emitterAddress.length = 32 := by
  unfold unmarshalBody at bodyResult
  simp only [bind, Option.bind] at bodyResult
  split at bodyResult; · cases bodyResult
  rename_i timestampRead timestampResult; obtain ⟨timestampBytes, afterTimestamp⟩ := timestampRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i nonceRead nonceResult; obtain ⟨nonceBytes, afterNonce⟩ := nonceRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i chainRead chainResult; obtain ⟨chainBytes, afterChain⟩ := chainRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i addressRead addressResult; obtain ⟨addressBytes, afterAddress⟩ := addressRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i sequenceRead sequenceResult; obtain ⟨sequenceBytes, afterSequence⟩ := sequenceRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i levelRead levelResult; obtain ⟨levelBytes, afterLevel⟩ := levelRead
  simp only at bodyResult; split at bodyResult; · cases bodyResult
  rename_i level levelHead
  simp only [pure, Option.some.injEq] at bodyResult
  subst bodyResult
  obtain ⟨timestampConcat, timestampLength⟩ := readExactly_some timestampResult
  obtain ⟨nonceConcat, nonceLength⟩ := readExactly_some nonceResult
  obtain ⟨chainConcat, chainLength⟩ := readExactly_some chainResult
  obtain ⟨addressConcat, addressLength⟩ := readExactly_some addressResult
  obtain ⟨sequenceConcat, sequenceLength⟩ := readExactly_some sequenceResult
  obtain ⟨levelConcat, levelLength⟩ := readExactly_some levelResult
  have levelSingleton : levelBytes = [level] := by
    cases levelBytes with
    | nil => simp at levelLength
    | cons first rest =>
      simp at levelLength levelHead
      simp [levelHead, levelLength]
  have timestampBound := bigEndianValue_lt timestampBytes
  have nonceBound := bigEndianValue_lt nonceBytes
  have chainBound := bigEndianValue_lt chainBytes
  have sequenceBound := bigEndianValue_lt sequenceBytes
  rw [timestampLength] at timestampBound
  rw [nonceLength] at nonceBound
  rw [chainLength] at chainBound
  rw [sequenceLength] at sequenceBound
  refine ⟨?_, rfl, rfl, rfl, by simpa using timestampBound, by simpa using nonceBound,
    by simpa using sequenceBound, by simpa using chainBound, addressLength⟩
  have timestampRound := bigEndianBytes_bigEndianValue timestampBytes
  have nonceRound := bigEndianBytes_bigEndianValue nonceBytes
  have chainRound := bigEndianBytes_bigEndianValue chainBytes
  have sequenceRound := bigEndianBytes_bigEndianValue sequenceBytes
  rw [timestampLength] at timestampRound
  rw [nonceLength] at nonceRound
  rw [chainLength] at chainRound
  rw [sequenceLength] at sequenceRound
  simp only [serializeBody]
  rw [timestampRound, nonceRound, chainRound, sequenceRound, ← levelSingleton]
  simp only [List.append_assoc, levelConcat, sequenceConcat, addressConcat, chainConcat, nonceConcat,
    timestampConcat]

/-- Go canonicity: an accepted byte string is the `Marshal` of the parsed VAA, and the parsed VAA is well formed. -/
theorem goUnmarshal_some_marshal {data : List Byte} {vaa : GoVaa}
    (unmarshalResult : goUnmarshal data = some vaa) : marshalVaa vaa = data ∧ vaa.WellFormed := by
  unfold goUnmarshal at unmarshalResult
  by_cases short : data.length < minimumVaaLength
  · simp [short] at unmarshalResult
  rw [if_neg short] at unmarshalResult
  cases data with
  | nil => simp at unmarshalResult
  | cons version rest =>
    simp only at unmarshalResult
    by_cases unsupported : version.val ≠ supportedVaaVersion
    · simp [unsupported] at unmarshalResult
    rw [if_neg unsupported] at unmarshalResult
    simp only [bind, Option.bind] at unmarshalResult
    split at unmarshalResult; · cases unmarshalResult
    rename_i indexRead indexResult; obtain ⟨indexBytes, afterIndex⟩ := indexRead
    simp only at unmarshalResult; split at unmarshalResult; · cases unmarshalResult
    rename_i countRead countResult; obtain ⟨count, afterCount⟩ := countRead
    simp only at unmarshalResult; split at unmarshalResult; · cases unmarshalResult
    rename_i signaturesRead signaturesResult; obtain ⟨signatures, afterSignatures⟩ := signaturesRead
    simp only at unmarshalResult
    obtain ⟨bodyConcat, sameVersion, sameIndex, sameSignatures, timestampBound, nonceBound, sequenceBound,
      chainBound, addressLength⟩ := unmarshalBody_some unmarshalResult
    obtain ⟨indexConcat, indexLength⟩ := readExactly_some indexResult
    have countConcat := readByte_some countResult
    obtain ⟨signaturesConcat, signaturesLength, signatureWidths⟩ := readSignatures_some signaturesResult
    have indexBound := bigEndianValue_lt indexBytes
    rw [indexLength] at indexBound
    have indexRound := bigEndianBytes_bigEndianValue indexBytes
    rw [indexLength] at indexRound
    have countFin : Fin.ofNat 256 vaa.signatures.length = count := by
      apply Fin.ext; simp [sameSignatures, signaturesLength]
    refine ⟨?_, ?_⟩
    · simp only [marshalVaa, sameVersion, sameIndex]
      rw [indexRound, countFin, sameSignatures, bodyConcat]
      simp only [List.append_assoc, signaturesConcat, List.cons_append, List.nil_append,
        countConcat, indexConcat]
    · refine ⟨?_, ?_, ?_, ?_, timestampBound, nonceBound, sequenceBound, chainBound, addressLength⟩
      · rw [sameVersion]; simpa using unsupported
      · rw [sameIndex]; simpa using indexBound
      · rw [sameSignatures, signaturesLength]; omega
      · rw [sameSignatures]; exact signatureWidths

end WireFormat

import VaaGovernance.GuardianSet

/-! Transliteration of the verification part of `Wormhole.Core.VAA`. -/

namespace VaaGovernance

/-- Daml: Wormhole.Core.VAA.Signature -/
structure Signature where
  guardianIndex : Int
  r : EcdsaSignatureR
  s : EcdsaSignatureS
  v : Int
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.VAA.VAA -/
structure VAA where
  version : Int
  guardianSetIndex : Int
  signatures : List Signature
  timestamp : Int
  nonce : Int
  emitterChain : Int
  emitterAddress : EmitterAddress
  sequenceHexText : String
  consistencyLevel : Int
  payload : MessagePayload
  bodyHexText : String
  hash : VaaDigest
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.VAA.checkIsStrictlyAscending -/
def checkIsStrictlyAscending : List Int → Bool
  | first :: second :: rest => decide (first < second) && checkIsStrictlyAscending (second :: rest)
  | _ => true

/-- Daml: Wormhole.Core.VAA.verifyGuardianSignature -/
def verifyGuardianSignature (crypto : CryptoPrimitives) (guardianSet : GuardianSet) (digest : VaaDigest)
    (signature : Signature) : Except String Unit :=
  match guardianSetMemberAt guardianSet signature.guardianIndex with
  | none => .error "guardian index out of range"
  | some member =>
    match member.publicKey with
    | none => .error "no public key attached for guardian index"
    | some publicKey => do
      assertMsg "attached public key does not derive the guardian address"
        (crypto.guardianAddressFromPublicKey publicKey == member.address)
      assertMsg "invalid signature for guardian index"
        (crypto.verifySecp256k1Signature signature.r signature.s digest publicKey)

/-- Daml: Wormhole.Core.VAA.verifyVAA -/
def verifyVAA (crypto : CryptoPrimitives) (guardianSet : GuardianSet) (vaa : VAA) (now : Time) :
    Except String Unit := do
  let guardianCount := numGuardians guardianSet
  let requiredSignatureCount := quorum guardianCount
  let signatures := vaa.signatures
  assertMsg "guardian set is empty" (decide (guardianCount > 0))
  assertMsg "guardian set has expired" (isActiveAt guardianSet now)
  assertMsg "no quorum" (decide ((signatures.length : Int) ≥ requiredSignatureCount))
  assertMsg "signature indices not strictly ascending"
    (checkIsStrictlyAscending (signatures.map (·.guardianIndex)))
  forEachOrFail (verifyGuardianSignature crypto guardianSet vaa.hash) signatures

end VaaGovernance

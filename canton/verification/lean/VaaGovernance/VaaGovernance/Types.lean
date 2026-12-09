import VaaGovernance.PreludeLemmas

/-!
Value types of `Wormhole.Core.Bytes`, parties, time and the abstract crypto builtins.
-/

namespace VaaGovernance

/-- Daml: Wormhole.Core.Bytes.checkIsLowercaseHex (one code point) -/
def isLowercaseHexDigit (character : Char) : Bool :=
  ('0' ≤ character && character ≤ '9') || ('a' ≤ character && character ≤ 'f')

/-- Daml: Wormhole.Core.Bytes.parseExactByteWidthHex, as a check -/
def checkIsExactByteWidthLowercaseHex (byteWidth : Nat) (hexText : String) : Bool :=
  hexText.length == 2 * byteWidth && hexText.all isLowercaseHexDigit

/-- Daml: Wormhole.Core.Bytes.GuardianAddress (20 bytes) -/
structure GuardianAddress where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.GuardianPublicKey (65 bytes, leading 04) -/
structure GuardianPublicKey where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.EmitterAddress (32 bytes) -/
structure EmitterAddress where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.UniversalAddress (32 bytes) -/
structure UniversalAddress where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.VaaDigest (32 bytes) -/
structure VaaDigest where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.EcdsaSignatureR (32 bytes) -/
structure EcdsaSignatureR where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.EcdsaSignatureS (32 bytes) -/
structure EcdsaSignatureS where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.MessagePayload -/
structure MessagePayload where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: Wormhole.Core.Bytes.EncodedVaa -/
structure EncodedVaa where
  hexText : String
  deriving DecidableEq, Repr

/-- Daml: checkHexValueIsWellFormed at GuardianAddress -/
def GuardianAddress.checkHexValueIsWellFormed (address : GuardianAddress) : Bool :=
  checkIsExactByteWidthLowercaseHex 20 address.hexText

/-- Daml: checkHexValueIsWellFormed at GuardianPublicKey -/
def GuardianPublicKey.checkHexValueIsWellFormed (publicKey : GuardianPublicKey) : Bool :=
  checkIsExactByteWidthLowercaseHex 65 publicKey.hexText && publicKey.hexText.startsWith "04"

/-- Daml: checkHexValueIsWellFormed at EmitterAddress -/
def EmitterAddress.checkHexValueIsWellFormed (address : EmitterAddress) : Bool :=
  checkIsExactByteWidthLowercaseHex 32 address.hexText

/-- Daml: Party. Ord compares the party text. -/
abbrev Party := String

/-- Daml: compare on Party -/
def partyIsLessThan (left right : Party) : Bool := decide (left < right)

/-- Daml: Time, as microseconds since the Unix epoch. -/
abbrev Time := Int

/-- Daml: Splice.Api.Token.HoldingV1.InstrumentId -/
structure InstrumentId where
  admin : Party
  instrumentName : String
  deriving DecidableEq, Repr

/-- The keccak256 and secp256k1 builtins, abstract. -/
structure CryptoPrimitives where
  /-- Daml: Wormhole.Core.GuardianSet.guardianAddressFromPublicKey -/
  guardianAddressFromPublicKey : GuardianPublicKey → GuardianAddress
  /-- Daml: Wormhole.Core.VAA.verifySecp256k1Signature applied to derSignature and derPublicKey -/
  verifySecp256k1Signature : EcdsaSignatureR → EcdsaSignatureS → VaaDigest → GuardianPublicKey → Bool

end VaaGovernance

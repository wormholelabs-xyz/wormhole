import DamlLF

set_option autoImplicit false
set_option linter.unusedVariables false
set_option maxHeartbeats 4000000
set_option maxRecDepth 100000

noncomputable section

namespace DamlLF.LFStruct
end DamlLF.LFStruct

/-- Daml-LF struct <m_mconcat, m_mempty, s_1> -/
structure DamlLF.LFStruct.S1.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  m_mconcat : α0
  m_mempty : α1
  s_1 : α2

/-- Daml-LF struct <m_$u003c$u003e> -/
structure DamlLF.LFStruct.S2.{u0} (α0 : Type u0) where
  «m_$u003c$u003e» : α0

/-- Daml-LF struct <m_$u003c, m_$u003c$u003d, m_$u003e, m_$u003e$u003d, m_compare, m_max, m_min, s_1> -/
structure DamlLF.LFStruct.S3.{u0, u1, u2, u3, u4, u5, u6, u7} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) where
  «m_$u003c» : α0
  «m_$u003c$u003d» : α1
  «m_$u003e» : α2
  «m_$u003e$u003d» : α3
  m_compare : α4
  m_max : α5
  m_min : α6
  s_1 : α7

/-- Daml-LF struct <m_$u002f$u003d, m_$u003d$u003d> -/
structure DamlLF.LFStruct.S4.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u002f$u003d» : α0
  «m_$u003d$u003d» : α1

/-- Daml-LF struct <m_$u002a, m_$u005e, m_munit> -/
structure DamlLF.LFStruct.S5.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  «m_$u002a» : α0
  «m_$u005e» : α1
  m_munit : α2

/-- Daml-LF struct <m_$u002b, m_$u002d, m_aunit, m_negate> -/
structure DamlLF.LFStruct.S6.{u0, u1, u2, u3} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) where
  «m_$u002b» : α0
  «m_$u002d» : α1
  m_aunit : α2
  m_negate : α3

/-- Daml-LF struct <s_1, s_2, s_3, s_4> -/
structure DamlLF.LFStruct.S7.{u0, u1, u2, u3} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) where
  s_1 : α0
  s_2 : α1
  s_3 : α2
  s_4 : α3

/-- Daml-LF struct <m_throwPure> -/
structure DamlLF.LFStruct.S8.{u0} (α0 : Type u0) where
  m_throwPure : α0

/-- Daml-LF struct <m_message> -/
structure DamlLF.LFStruct.S9.{u0} (α0 : Type u0) where
  m_message : α0

/-- Daml-LF struct <m_toAnyException> -/
structure DamlLF.LFStruct.S10.{u0} (α0 : Type u0) where
  m_toAnyException : α0

/-- Daml-LF struct <m_fromAnyException> -/
structure DamlLF.LFStruct.S11.{u0} (α0 : Type u0) where
  m_fromAnyException : α0

/-- Daml-LF struct <_callStack> -/
structure DamlLF.LFStruct.S12.{u0} (α0 : Type u0) where
  _callStack : α0

/-- Daml-LF struct <m_show, m_showList, m_showsPrec> -/
structure DamlLF.LFStruct.S13.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  m_show : α0
  m_showList : α1
  m_showsPrec : α2

/-- Daml-LF struct <ExportInfoTC> -/
structure DamlLF.LFStruct.S14.{u0} (α0 : Type u0) where
  ExportInfoTC : α0

/-- Daml-LF struct <_1, _2, _3> -/
structure DamlLF.LFStruct.S15.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  _1 : α0
  _2 : α1
  _3 : α2

/-- Daml-LF struct <Wormhole> -/
structure DamlLF.LFStruct.S16.{u0} (α0 : Type u0) where
  Wormhole : α0

/-- Daml-LF struct <Core> -/
structure DamlLF.LFStruct.S17.{u0} (α0 : Type u0) where
  Core : α0

/-- Daml-LF struct <Bytes> -/
structure DamlLF.LFStruct.S18.{u0} (α0 : Type u0) where
  Bytes : α0

/-- Daml-LF struct <_1, _2> -/
structure DamlLF.LFStruct.S19.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  _1 : α0
  _2 : α1

/-- Daml-LF struct <TcClsName> -/
structure DamlLF.LFStruct.S20.{u0} (α0 : Type u0) where
  TcClsName : α0

/-- Daml-LF struct <RegistryId> -/
structure DamlLF.LFStruct.S21.{u0} (α0 : Type u0) where
  RegistryId : α0

/-- Daml-LF struct <_1> -/
structure DamlLF.LFStruct.S22.{u0} (α0 : Type u0) where
  _1 : α0

/-- Daml-LF struct <DataName> -/
structure DamlLF.LFStruct.S23.{u0} (α0 : Type u0) where
  DataName : α0

/-- Daml-LF struct <OwnerText> -/
structure DamlLF.LFStruct.S24.{u0} (α0 : Type u0) where
  OwnerText : α0

/-- Daml-LF struct <GuardianAddress> -/
structure DamlLF.LFStruct.S25.{u0} (α0 : Type u0) where
  GuardianAddress : α0

/-- Daml-LF struct <UniversalAddress> -/
structure DamlLF.LFStruct.S26.{u0} (α0 : Type u0) where
  UniversalAddress : α0

/-- Daml-LF struct <EmitterAddress> -/
structure DamlLF.LFStruct.S27.{u0} (α0 : Type u0) where
  EmitterAddress : α0

/-- Daml-LF struct <VaaSequence> -/
structure DamlLF.LFStruct.S28.{u0} (α0 : Type u0) where
  VaaSequence : α0

/-- Daml-LF struct <VaaDigest> -/
structure DamlLF.LFStruct.S29.{u0} (α0 : Type u0) where
  VaaDigest : α0

/-- Daml-LF struct <MessagePayload> -/
structure DamlLF.LFStruct.S30.{u0} (α0 : Type u0) where
  MessagePayload : α0

/-- Daml-LF struct <EncodedVaa> -/
structure DamlLF.LFStruct.S31.{u0} (α0 : Type u0) where
  EncodedVaa : α0

/-- Daml-LF struct <HexBytes> -/
structure DamlLF.LFStruct.S32.{u0} (α0 : Type u0) where
  HexBytes : α0

/-- Daml-LF struct <HexEncodedBytes> -/
structure DamlLF.LFStruct.S33.{u0} (α0 : Type u0) where
  HexEncodedBytes : α0

/-- Daml-LF struct <HexEncodedValue> -/
structure DamlLF.LFStruct.S34.{u0} (α0 : Type u0) where
  HexEncodedValue : α0

/-- Daml-LF struct <VarName> -/
structure DamlLF.LFStruct.S35.{u0} (α0 : Type u0) where
  VarName : α0

/-- Daml-LF struct <hexTextOf> -/
structure DamlLF.LFStruct.S36.{u0} (α0 : Type u0) where
  hexTextOf : α0

/-- Daml-LF struct <parseHexText> -/
structure DamlLF.LFStruct.S37.{u0} (α0 : Type u0) where
  parseHexText : α0

/-- Daml-LF struct <RegistrarText> -/
structure DamlLF.LFStruct.S38.{u0} (α0 : Type u0) where
  RegistrarText : α0

/-- Daml-LF struct <ExportInfoVal> -/
structure DamlLF.LFStruct.S39.{u0} (α0 : Type u0) where
  ExportInfoVal : α0

/-- Daml-LF struct <parseHexTextOrAbort> -/
structure DamlLF.LFStruct.S40.{u0} (α0 : Type u0) where
  parseHexTextOrAbort : α0

/-- Daml-LF struct <checkHexValueIsWellFormed> -/
structure DamlLF.LFStruct.S41.{u0} (α0 : Type u0) where
  checkHexValueIsWellFormed : α0

/-- Daml-LF struct <hexBytesOf> -/
structure DamlLF.LFStruct.S42.{u0} (α0 : Type u0) where
  hexBytesOf : α0

/-- Daml-LF struct <parseHexBytesAs> -/
structure DamlLF.LFStruct.S43.{u0} (α0 : Type u0) where
  parseHexBytesAs : α0

/-- Daml-LF struct <parseHexBytesAsOrAbort> -/
structure DamlLF.LFStruct.S44.{u0} (α0 : Type u0) where
  parseHexBytesAsOrAbort : α0

/-- Daml-LF struct <checkIsLowercaseHex> -/
structure DamlLF.LFStruct.S45.{u0} (α0 : Type u0) where
  checkIsLowercaseHex : α0

/-- Daml-LF struct <minimumEncodedVaaBytes> -/
structure DamlLF.LFStruct.S46.{u0} (α0 : Type u0) where
  minimumEncodedVaaBytes : α0

/-- Daml-LF struct <nibbleCountOfPrefix> -/
structure DamlLF.LFStruct.S47.{u0} (α0 : Type u0) where
  nibbleCountOfPrefix : α0

/-- Daml-LF struct <nibbleCountOfSuffix> -/
structure DamlLF.LFStruct.S48.{u0} (α0 : Type u0) where
  nibbleCountOfSuffix : α0

/-- Daml-LF struct <byteLength> -/
structure DamlLF.LFStruct.S49.{u0} (α0 : Type u0) where
  byteLength : α0

/-- Daml-LF struct <DomainTag> -/
structure DamlLF.LFStruct.S50.{u0} (α0 : Type u0) where
  DomainTag : α0

/-- Daml-LF struct <sliceBytes> -/
structure DamlLF.LFStruct.S51.{u0} (α0 : Type u0) where
  sliceBytes : α0

/-- Daml-LF struct <sliceFrom> -/
structure DamlLF.LFStruct.S52.{u0} (α0 : Type u0) where
  sliceFrom : α0

/-- Daml-LF struct <tryBytesToInt> -/
structure DamlLF.LFStruct.S53.{u0} (α0 : Type u0) where
  tryBytesToInt : α0

/-- Daml-LF struct <bytesToInt> -/
structure DamlLF.LFStruct.S54.{u0} (α0 : Type u0) where
  bytesToInt : α0

/-- Daml-LF struct <intToHexByte> -/
structure DamlLF.LFStruct.S55.{u0} (α0 : Type u0) where
  intToHexByte : α0

/-- Daml-LF struct <intToBytesN> -/
structure DamlLF.LFStruct.S56.{u0} (α0 : Type u0) where
  intToBytesN : α0

/-- Daml-LF struct <leftPadTo> -/
structure DamlLF.LFStruct.S57.{u0} (α0 : Type u0) where
  leftPadTo : α0

/-- Daml-LF struct <stripLeadingZeroBytes> -/
structure DamlLF.LFStruct.S58.{u0} (α0 : Type u0) where
  stripLeadingZeroBytes : α0

/-- Daml-LF struct <highBitSet> -/
structure DamlLF.LFStruct.S59.{u0} (α0 : Type u0) where
  highBitSet : α0

/-- Daml-LF struct <keccak256Bytes> -/
structure DamlLF.LFStruct.S60.{u0} (α0 : Type u0) where
  keccak256Bytes : α0

/-- Daml-LF struct <LenPrefixed> -/
structure DamlLF.LFStruct.S61.{u0} (α0 : Type u0) where
  LenPrefixed : α0

/-- Daml-LF struct <utf8Bytes> -/
structure DamlLF.LFStruct.S62.{u0} (α0 : Type u0) where
  utf8Bytes : α0

/-- Daml-LF struct <unLenPrefixed> -/
structure DamlLF.LFStruct.S63.{u0} (α0 : Type u0) where
  unLenPrefixed : α0

/-- Daml-LF struct <lenPrefixed> -/
structure DamlLF.LFStruct.S64.{u0} (α0 : Type u0) where
  lenPrefixed : α0

/-- Daml-LF struct <derivedAddressFromText> -/
structure DamlLF.LFStruct.S65.{u0} (α0 : Type u0) where
  derivedAddressFromText : α0

/-- Daml-LF struct <derivedAddress> -/
structure DamlLF.LFStruct.S66.{u0} (α0 : Type u0) where
  derivedAddress : α0

/-- Daml-LF struct <DigestNibbleSuffix> -/
structure DamlLF.LFStruct.S67.{u0} (α0 : Type u0) where
  DigestNibbleSuffix : α0

/-- Daml-LF struct <DigestNibblePrefix> -/
structure DamlLF.LFStruct.S68.{u0} (α0 : Type u0) where
  DigestNibblePrefix : α0

/-- Daml-LF struct <EcdsaSignatureS> -/
structure DamlLF.LFStruct.S69.{u0} (α0 : Type u0) where
  EcdsaSignatureS : α0

/-- Daml-LF struct <EcdsaSignatureR> -/
structure DamlLF.LFStruct.S70.{u0} (α0 : Type u0) where
  EcdsaSignatureR : α0

/-- Daml-LF struct <GuardianPublicKey> -/
structure DamlLF.LFStruct.S71.{u0} (α0 : Type u0) where
  GuardianPublicKey : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6> -/
structure DamlLF.LFStruct.S72.{u0, u1, u2, u3, u4, u5} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5

/-- Daml-LF struct <dcdd7130f0b2c3ecd482e2a1118d3ad3e0d2be315ba23c8061e0c821cb2a8033> -/
structure DamlLF.LFStruct.S73.{u0} (α0 : Type u0) where
  dcdd7130f0b2c3ecd482e2a1118d3ad3e0d2be315ba23c8061e0c821cb2a8033 : α0

/-- Daml-LF struct <DA> -/
structure DamlLF.LFStruct.S74.{u0} (α0 : Type u0) where
  DA : α0

/-- Daml-LF struct <Internal> -/
structure DamlLF.LFStruct.S75.{u0} (α0 : Type u0) where
  Internal : α0

/-- Daml-LF struct <Exception> -/
structure DamlLF.LFStruct.S76.{u0} (α0 : Type u0) where
  Exception : α0

/-- Daml-LF struct <Fail> -/
structure DamlLF.LFStruct.S77.{u0} (α0 : Type u0) where
  Fail : α0

/-- Daml-LF struct <_1, _2, _3, _4> -/
structure DamlLF.LFStruct.S78.{u0, u1, u2, u3} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3

/-- Daml-LF struct <Interface> -/
structure DamlLF.LFStruct.S79.{u0} (α0 : Type u0) where
  Interface : α0

/-- Daml-LF struct <AnyView> -/
structure DamlLF.LFStruct.S80.{u0} (α0 : Type u0) where
  AnyView : α0

/-- Daml-LF struct <Prelude> -/
structure DamlLF.LFStruct.S81.{u0} (α0 : Type u0) where
  Prelude : α0

/-- Daml-LF struct <Serializable> -/
structure DamlLF.LFStruct.S82.{u0} (α0 : Type u0) where
  Serializable : α0

/-- Daml-LF struct <Instances> -/
structure DamlLF.LFStruct.S83.{u0} (α0 : Type u0) where
  Instances : α0

/-- Daml-LF struct <Template> -/
structure DamlLF.LFStruct.S84.{u0} (α0 : Type u0) where
  Template : α0

/-- Daml-LF struct <Functions> -/
structure DamlLF.LFStruct.S85.{u0} (α0 : Type u0) where
  Functions : α0

/-- Daml-LF struct <Fees> -/
structure DamlLF.LFStruct.S86.{u0} (α0 : Type u0) where
  Fees : α0

/-- Daml-LF struct <ExecuteFeeAllocation> -/
structure DamlLF.LFStruct.S87.{u0} (α0 : Type u0) where
  ExecuteFeeAllocation : α0

/-- Daml-LF struct <FeeChargeAuthorityScope> -/
structure DamlLF.LFStruct.S88.{u0} (α0 : Type u0) where
  FeeChargeAuthorityScope : α0

/-- Daml-LF struct <allocationCid> -/
structure DamlLF.LFStruct.S89.{u0} (α0 : Type u0) where
  allocationCid : α0

/-- Daml-LF struct <True> -/
structure DamlLF.LFStruct.S90.{u0} (α0 : Type u0) where
  True : α0

/-- Daml-LF struct <$$sel$u003aallocationCid$u003aFeeChargeAuthorityScope> -/
structure DamlLF.LFStruct.S91.{u0} (α0 : Type u0) where
  «$$sel$u003aallocationCid$u003aFeeChargeAuthorityScope» : α0

/-- Daml-LF struct <extraArgs> -/
structure DamlLF.LFStruct.S92.{u0} (α0 : Type u0) where
  extraArgs : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aFeeChargeAuthorityScope> -/
structure DamlLF.LFStruct.S93.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aFeeChargeAuthorityScope» : α0

/-- Daml-LF struct <feeChargeParties> -/
structure DamlLF.LFStruct.S94.{u0} (α0 : Type u0) where
  feeChargeParties : α0

/-- Daml-LF struct <$$sel$u003afeeChargeParties$u003aFeeChargeAuthorityScope> -/
structure DamlLF.LFStruct.S95.{u0} (α0 : Type u0) where
  «$$sel$u003afeeChargeParties$u003aFeeChargeAuthorityScope» : α0

/-- Daml-LF struct <FeeChargeParties> -/
structure DamlLF.LFStruct.S96.{u0} (α0 : Type u0) where
  FeeChargeParties : α0

/-- Daml-LF struct <feeRecipient> -/
structure DamlLF.LFStruct.S97.{u0} (α0 : Type u0) where
  feeRecipient : α0

/-- Daml-LF struct <$$sel$u003afeeRecipient$u003aFeeChargeParties> -/
structure DamlLF.LFStruct.S98.{u0} (α0 : Type u0) where
  «$$sel$u003afeeRecipient$u003aFeeChargeParties» : α0

/-- Daml-LF struct <guardianGovernance> -/
structure DamlLF.LFStruct.S99.{u0} (α0 : Type u0) where
  guardianGovernance : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aFeeChargeParties> -/
structure DamlLF.LFStruct.S100.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aFeeChargeParties» : α0

/-- Daml-LF struct <payer> -/
structure DamlLF.LFStruct.S101.{u0} (α0 : Type u0) where
  payer : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aFeeChargeParties> -/
structure DamlLF.LFStruct.S102.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aFeeChargeParties» : α0

/-- Daml-LF struct <feeToDecimal> -/
structure DamlLF.LFStruct.S103.{u0} (α0 : Type u0) where
  feeToDecimal : α0

/-- Daml-LF struct <emptyExtraArgs> -/
structure DamlLF.LFStruct.S104.{u0} (α0 : Type u0) where
  emptyExtraArgs : α0

/-- Daml-LF struct <checkFeeRegistryGetsNoPrivilegedAuthority> -/
structure DamlLF.LFStruct.S105.{u0} (α0 : Type u0) where
  checkFeeRegistryGetsNoPrivilegedAuthority : α0

/-- Daml-LF struct <chargeFee> -/
structure DamlLF.LFStruct.S106.{u0} (α0 : Type u0) where
  chargeFee : α0

/-- Daml-LF struct <checkFeeAllocationControllersAreExactly> -/
structure DamlLF.LFStruct.S107.{u0} (α0 : Type u0) where
  checkFeeAllocationControllersAreExactly : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S108.{u0, u1, u2, u3, u4, u5, u6, u7, u8} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5
  _7 : α6
  _8 : α7
  _9 : α8

/-- Daml-LF struct <Monoid> -/
structure DamlLF.LFStruct.S109.{u0} (α0 : Type u0) where
  Monoid : α0

/-- Daml-LF struct <TextMap> -/
structure DamlLF.LFStruct.S110.{u0} (α0 : Type u0) where
  TextMap : α0

/-- Daml-LF struct <Time> -/
structure DamlLF.LFStruct.S111.{u0} (α0 : Type u0) where
  Time : α0

/-- Daml-LF struct <_allocationCid> -/
structure DamlLF.LFStruct.S112.{u0} (α0 : Type u0) where
  _allocationCid : α0

/-- Daml-LF struct <_extraArgs> -/
structure DamlLF.LFStruct.S113.{u0} (α0 : Type u0) where
  _extraArgs : α0

/-- Daml-LF struct <_feeChargeParties> -/
structure DamlLF.LFStruct.S114.{u0} (α0 : Type u0) where
  _feeChargeParties : α0

/-- Daml-LF struct <_feeRecipient> -/
structure DamlLF.LFStruct.S115.{u0} (α0 : Type u0) where
  _feeRecipient : α0

/-- Daml-LF struct <_guardianGovernance> -/
structure DamlLF.LFStruct.S116.{u0} (α0 : Type u0) where
  _guardianGovernance : α0

/-- Daml-LF struct <_payer> -/
structure DamlLF.LFStruct.S117.{u0} (α0 : Type u0) where
  _payer : α0

/-- Daml-LF struct <Governance> -/
structure DamlLF.LFStruct.S118.{u0} (α0 : Type u0) where
  Governance : α0

/-- Daml-LF struct <GovernanceAction> -/
structure DamlLF.LFStruct.S119.{u0} (α0 : Type u0) where
  GovernanceAction : α0

/-- Daml-LF struct <ContractUpgrade> -/
structure DamlLF.LFStruct.S120.{u0} (α0 : Type u0) where
  ContractUpgrade : α0

/-- Daml-LF struct <GuardianSetUpgrade> -/
structure DamlLF.LFStruct.S121.{u0} (α0 : Type u0) where
  GuardianSetUpgrade : α0

/-- Daml-LF struct <SetMessageFee> -/
structure DamlLF.LFStruct.S122.{u0} (α0 : Type u0) where
  SetMessageFee : α0

/-- Daml-LF struct <TransferFees> -/
structure DamlLF.LFStruct.S123.{u0} (α0 : Type u0) where
  TransferFees : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6, _7> -/
structure DamlLF.LFStruct.S124.{u0, u1, u2, u3, u4, u5, u6} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5
  _7 : α6

/-- Daml-LF struct <amount> -/
structure DamlLF.LFStruct.S125.{u0} (α0 : Type u0) where
  amount : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S126.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aContractUpgrade» : α0

/-- Daml-LF struct <chain> -/
structure DamlLF.LFStruct.S127.{u0} (α0 : Type u0) where
  chain : α0

/-- Daml-LF struct <$$sel$u003achain$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S128.{u0} (α0 : Type u0) where
  «$$sel$u003achain$u003aContractUpgrade» : α0

/-- Daml-LF struct <fee> -/
structure DamlLF.LFStruct.S129.{u0} (α0 : Type u0) where
  fee : α0

/-- Daml-LF struct <$$sel$u003afee$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S130.{u0} (α0 : Type u0) where
  «$$sel$u003afee$u003aContractUpgrade» : α0

/-- Daml-LF struct <newContract> -/
structure DamlLF.LFStruct.S131.{u0} (α0 : Type u0) where
  newContract : α0

/-- Daml-LF struct <$$sel$u003anewContract$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S132.{u0} (α0 : Type u0) where
  «$$sel$u003anewContract$u003aContractUpgrade» : α0

/-- Daml-LF struct <newIndex> -/
structure DamlLF.LFStruct.S133.{u0} (α0 : Type u0) where
  newIndex : α0

/-- Daml-LF struct <$$sel$u003anewIndex$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S134.{u0} (α0 : Type u0) where
  «$$sel$u003anewIndex$u003aContractUpgrade» : α0

/-- Daml-LF struct <newKeys> -/
structure DamlLF.LFStruct.S135.{u0} (α0 : Type u0) where
  newKeys : α0

/-- Daml-LF struct <$$sel$u003anewKeys$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S136.{u0} (α0 : Type u0) where
  «$$sel$u003anewKeys$u003aContractUpgrade» : α0

/-- Daml-LF struct <recipient> -/
structure DamlLF.LFStruct.S137.{u0} (α0 : Type u0) where
  recipient : α0

/-- Daml-LF struct <$$sel$u003arecipient$u003aContractUpgrade> -/
structure DamlLF.LFStruct.S138.{u0} (α0 : Type u0) where
  «$$sel$u003arecipient$u003aContractUpgrade» : α0

/-- Daml-LF struct <coreModule> -/
structure DamlLF.LFStruct.S139.{u0} (α0 : Type u0) where
  coreModule : α0

/-- Daml-LF struct <maxGovernanceAmount> -/
structure DamlLF.LFStruct.S140.{u0} (α0 : Type u0) where
  maxGovernanceAmount : α0

/-- Daml-LF struct <parseGovernanceAmountWord> -/
structure DamlLF.LFStruct.S141.{u0} (α0 : Type u0) where
  parseGovernanceAmountWord : α0

/-- Daml-LF struct <requirePacketByteLength> -/
structure DamlLF.LFStruct.S142.{u0} (α0 : Type u0) where
  requirePacketByteLength : α0

/-- Daml-LF struct <requireMinimumPacketByteLength> -/
structure DamlLF.LFStruct.S143.{u0} (α0 : Type u0) where
  requireMinimumPacketByteLength : α0

/-- Daml-LF struct <parseGovernance> -/
structure DamlLF.LFStruct.S144.{u0} (α0 : Type u0) where
  parseGovernance : α0

/-- Daml-LF struct <parseGuardianAddresses> -/
structure DamlLF.LFStruct.S145.{u0} (α0 : Type u0) where
  parseGuardianAddresses : α0

/-- Daml-LF struct <contractUpgradePacketBytes> -/
structure DamlLF.LFStruct.S146.{u0} (α0 : Type u0) where
  contractUpgradePacketBytes : α0

/-- Daml-LF struct <guardianSetUpgradePacketBytes> -/
structure DamlLF.LFStruct.S147.{u0} (α0 : Type u0) where
  guardianSetUpgradePacketBytes : α0

/-- Daml-LF struct <setMessageFeePacketBytes> -/
structure DamlLF.LFStruct.S148.{u0} (α0 : Type u0) where
  setMessageFeePacketBytes : α0

/-- Daml-LF struct <transferFeesPacketBytes> -/
structure DamlLF.LFStruct.S149.{u0} (α0 : Type u0) where
  transferFeesPacketBytes : α0

/-- Daml-LF struct <governanceHeaderBytes> -/
structure DamlLF.LFStruct.S150.{u0} (α0 : Type u0) where
  governanceHeaderBytes : α0

/-- Daml-LF struct <guardianSetUpgradeFixedBytes> -/
structure DamlLF.LFStruct.S151.{u0} (α0 : Type u0) where
  guardianSetUpgradeFixedBytes : α0

/-- Daml-LF struct <uint256WordBytes> -/
structure DamlLF.LFStruct.S152.{u0} (α0 : Type u0) where
  uint256WordBytes : α0

/-- Daml-LF struct <intWordBytes> -/
structure DamlLF.LFStruct.S153.{u0} (α0 : Type u0) where
  intWordBytes : α0

/-- Daml-LF struct <_amount> -/
structure DamlLF.LFStruct.S154.{u0} (α0 : Type u0) where
  _amount : α0

/-- Daml-LF struct <_chain> -/
structure DamlLF.LFStruct.S155.{u0} (α0 : Type u0) where
  _chain : α0

/-- Daml-LF struct <_fee> -/
structure DamlLF.LFStruct.S156.{u0} (α0 : Type u0) where
  _fee : α0

/-- Daml-LF struct <_newContract> -/
structure DamlLF.LFStruct.S157.{u0} (α0 : Type u0) where
  _newContract : α0

/-- Daml-LF struct <_newIndex> -/
structure DamlLF.LFStruct.S158.{u0} (α0 : Type u0) where
  _newIndex : α0

/-- Daml-LF struct <_newKeys> -/
structure DamlLF.LFStruct.S159.{u0} (α0 : Type u0) where
  _newKeys : α0

/-- Daml-LF struct <_recipient> -/
structure DamlLF.LFStruct.S160.{u0} (α0 : Type u0) where
  _recipient : α0

/-- Daml-LF struct <GuardianSet> -/
structure DamlLF.LFStruct.S161.{u0} (α0 : Type u0) where
  GuardianSet : α0

/-- Daml-LF struct <expirationTime> -/
structure DamlLF.LFStruct.S162.{u0} (α0 : Type u0) where
  expirationTime : α0

/-- Daml-LF struct <$$sel$u003aexpirationTime$u003aGuardianSet> -/
structure DamlLF.LFStruct.S163.{u0} (α0 : Type u0) where
  «$$sel$u003aexpirationTime$u003aGuardianSet» : α0

/-- Daml-LF struct <members> -/
structure DamlLF.LFStruct.S164.{u0} (α0 : Type u0) where
  members : α0

/-- Daml-LF struct <$$sel$u003amembers$u003aGuardianSet> -/
structure DamlLF.LFStruct.S165.{u0} (α0 : Type u0) where
  «$$sel$u003amembers$u003aGuardianSet» : α0

/-- Daml-LF struct <GuardianSetMember> -/
structure DamlLF.LFStruct.S166.{u0} (α0 : Type u0) where
  GuardianSetMember : α0

/-- Daml-LF struct <address> -/
structure DamlLF.LFStruct.S167.{u0} (α0 : Type u0) where
  address : α0

/-- Daml-LF struct <$$sel$u003aaddress$u003aGuardianSetMember> -/
structure DamlLF.LFStruct.S168.{u0} (α0 : Type u0) where
  «$$sel$u003aaddress$u003aGuardianSetMember» : α0

/-- Daml-LF struct <publicKey> -/
structure DamlLF.LFStruct.S169.{u0} (α0 : Type u0) where
  publicKey : α0

/-- Daml-LF struct <$$sel$u003apublicKey$u003aGuardianSetMember> -/
structure DamlLF.LFStruct.S170.{u0} (α0 : Type u0) where
  «$$sel$u003apublicKey$u003aGuardianSetMember» : α0

/-- Daml-LF struct <numGuardians> -/
structure DamlLF.LFStruct.S171.{u0} (α0 : Type u0) where
  numGuardians : α0

/-- Daml-LF struct <attachedPublicKeyCount> -/
structure DamlLF.LFStruct.S172.{u0} (α0 : Type u0) where
  attachedPublicKeyCount : α0

/-- Daml-LF struct <guardianAddressFromPublicKey> -/
structure DamlLF.LFStruct.S173.{u0} (α0 : Type u0) where
  guardianAddressFromPublicKey : α0

/-- Daml-LF struct <checkGuardianSetMembersAreWellFormed> -/
structure DamlLF.LFStruct.S174.{u0} (α0 : Type u0) where
  checkGuardianSetMembersAreWellFormed : α0

/-- Daml-LF struct <guardianSetMembersWithKnownKeys> -/
structure DamlLF.LFStruct.S175.{u0} (α0 : Type u0) where
  guardianSetMembersWithKnownKeys : α0

/-- Daml-LF struct <attachGuardianPublicKeysToSet> -/
structure DamlLF.LFStruct.S176.{u0} (α0 : Type u0) where
  attachGuardianPublicKeysToSet : α0

/-- Daml-LF struct <quorum> -/
structure DamlLF.LFStruct.S177.{u0} (α0 : Type u0) where
  quorum : α0

/-- Daml-LF struct <guardianSetMemberAt> -/
structure DamlLF.LFStruct.S178.{u0} (α0 : Type u0) where
  guardianSetMemberAt : α0

/-- Daml-LF struct <isActiveAt> -/
structure DamlLF.LFStruct.S179.{u0} (α0 : Type u0) where
  isActiveAt : α0

/-- Daml-LF struct <microsecondsPerSecond> -/
structure DamlLF.LFStruct.S180.{u0} (α0 : Type u0) where
  microsecondsPerSecond : α0

/-- Daml-LF struct <guardianSetExpirySeconds> -/
structure DamlLF.LFStruct.S181.{u0} (α0 : Type u0) where
  guardianSetExpirySeconds : α0

/-- Daml-LF struct <truncateToWholeSecond> -/
structure DamlLF.LFStruct.S182.{u0} (α0 : Type u0) where
  truncateToWholeSecond : α0

/-- Daml-LF struct <maxStoredGuardianSets> -/
structure DamlLF.LFStruct.S183.{u0} (α0 : Type u0) where
  maxStoredGuardianSets : α0

/-- Daml-LF struct <maxGuardianSetIndex> -/
structure DamlLF.LFStruct.S184.{u0} (α0 : Type u0) where
  maxGuardianSetIndex : α0

/-- Daml-LF struct <maxGuardiansPerSet> -/
structure DamlLF.LFStruct.S185.{u0} (α0 : Type u0) where
  maxGuardiansPerSet : α0

/-- Daml-LF struct <zeroGuardianAddress> -/
structure DamlLF.LFStruct.S186.{u0} (α0 : Type u0) where
  zeroGuardianAddress : α0

/-- Daml-LF struct <checkGuardianSetIndexFitsUint32> -/
structure DamlLF.LFStruct.S187.{u0} (α0 : Type u0) where
  checkGuardianSetIndexFitsUint32 : α0

/-- Daml-LF struct <checkGuardianAddressesAreWellFormed> -/
structure DamlLF.LFStruct.S188.{u0} (α0 : Type u0) where
  checkGuardianAddressesAreWellFormed : α0

/-- Daml-LF struct <guardianAddressesOf> -/
structure DamlLF.LFStruct.S189.{u0} (α0 : Type u0) where
  guardianAddressesOf : α0

/-- Daml-LF struct <_1, _10, _11, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S190.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) where
  _1 : α0
  _10 : α1
  _11 : α2
  _2 : α3
  _3 : α4
  _4 : α5
  _5 : α6
  _6 : α7
  _7 : α8
  _8 : α9
  _9 : α10

/-- Daml-LF struct <Date> -/
structure DamlLF.LFStruct.S191.{u0} (α0 : Type u0) where
  Date : α0

/-- Daml-LF struct <Set> -/
structure DamlLF.LFStruct.S192.{u0} (α0 : Type u0) where
  Set : α0

/-- Daml-LF struct <Map> -/
structure DamlLF.LFStruct.S193.{u0} (α0 : Type u0) where
  Map : α0

/-- Daml-LF struct <_address> -/
structure DamlLF.LFStruct.S194.{u0} (α0 : Type u0) where
  _address : α0

/-- Daml-LF struct <_expirationTime> -/
structure DamlLF.LFStruct.S195.{u0} (α0 : Type u0) where
  _expirationTime : α0

/-- Daml-LF struct <_members> -/
structure DamlLF.LFStruct.S196.{u0} (α0 : Type u0) where
  _members : α0

/-- Daml-LF struct <_publicKey> -/
structure DamlLF.LFStruct.S197.{u0} (α0 : Type u0) where
  _publicKey : α0

/-- Daml-LF struct <Replay> -/
structure DamlLF.LFStruct.S198.{u0} (α0 : Type u0) where
  Replay : α0

/-- Daml-LF struct <ConsumeGuardianGovernanceDigest> -/
structure DamlLF.LFStruct.S199.{u0} (α0 : Type u0) where
  ConsumeGuardianGovernanceDigest : α0

/-- Daml-LF struct <digest> -/
structure DamlLF.LFStruct.S200.{u0} (α0 : Type u0) where
  digest : α0

/-- Daml-LF struct <$$sel$u003adigest$u003aConsumeGuardianGovernanceDigest> -/
structure DamlLF.LFStruct.S201.{u0} (α0 : Type u0) where
  «$$sel$u003adigest$u003aConsumeGuardianGovernanceDigest» : α0

/-- Daml-LF struct <GuardianGovernanceReplayNode> -/
structure DamlLF.LFStruct.S202.{u0} (α0 : Type u0) where
  GuardianGovernanceReplayNode : α0

/-- Daml-LF struct <consumed> -/
structure DamlLF.LFStruct.S203.{u0} (α0 : Type u0) where
  consumed : α0

/-- Daml-LF struct <$$sel$u003aconsumed$u003aGuardianGovernanceReplayNode> -/
structure DamlLF.LFStruct.S204.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumed$u003aGuardianGovernanceReplayNode» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aGuardianGovernanceReplayNode> -/
structure DamlLF.LFStruct.S205.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aGuardianGovernanceReplayNode» : α0

/-- Daml-LF struct <namespace> -/
structure DamlLF.LFStruct.S206.{u0} (α0 : Type u0) where
  «namespace» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aGuardianGovernanceReplayNode> -/
structure DamlLF.LFStruct.S207.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aGuardianGovernanceReplayNode» : α0

/-- Daml-LF struct <prefix> -/
structure DamlLF.LFStruct.S208.{u0} (α0 : Type u0) where
  «prefix» : α0

/-- Daml-LF struct <$$sel$u003aprefix$u003aGuardianGovernanceReplayNode> -/
structure DamlLF.LFStruct.S209.{u0} (α0 : Type u0) where
  «$$sel$u003aprefix$u003aGuardianGovernanceReplayNode» : α0

/-- Daml-LF struct <checkReplayNamespaceLengthIsInBounds> -/
structure DamlLF.LFStruct.S210.{u0} (α0 : Type u0) where
  checkReplayNamespaceLengthIsInBounds : α0

/-- Daml-LF struct <consumeDigestIntoTrieNode> -/
structure DamlLF.LFStruct.S211.{u0} (α0 : Type u0) where
  consumeDigestIntoTrieNode : α0

/-- Daml-LF struct <createTrieConsumeResult> -/
structure DamlLF.LFStruct.S212.{u0} (α0 : Type u0) where
  createTrieConsumeResult : α0

/-- Daml-LF struct <checkTrieNodeRecordsDigest> -/
structure DamlLF.LFStruct.S213.{u0} (α0 : Type u0) where
  checkTrieNodeRecordsDigest : α0

/-- Daml-LF struct <coreReplayNamespacePrefix> -/
structure DamlLF.LFStruct.S214.{u0} (α0 : Type u0) where
  coreReplayNamespacePrefix : α0

/-- Daml-LF struct <claimedRootsNamespace> -/
structure DamlLF.LFStruct.S215.{u0} (α0 : Type u0) where
  claimedRootsNamespace : α0

/-- Daml-LF struct <coreGovernanceReplayNamespace> -/
structure DamlLF.LFStruct.S216.{u0} (α0 : Type u0) where
  coreGovernanceReplayNamespace : α0

/-- Daml-LF struct <nttManagerReplayNamespacePrefix> -/
structure DamlLF.LFStruct.S217.{u0} (α0 : Type u0) where
  nttManagerReplayNamespacePrefix : α0

/-- Daml-LF struct <nttGovernanceReplayNamespacePrefix> -/
structure DamlLF.LFStruct.S218.{u0} (α0 : Type u0) where
  nttGovernanceReplayNamespacePrefix : α0

/-- Daml-LF struct <nttReplayNamespaceHashNibbles> -/
structure DamlLF.LFStruct.S219.{u0} (α0 : Type u0) where
  nttReplayNamespaceHashNibbles : α0

/-- Daml-LF struct <ConsumeDigest> -/
structure DamlLF.LFStruct.S220.{u0} (α0 : Type u0) where
  ConsumeDigest : α0

/-- Daml-LF struct <$$sel$u003adigest$u003aConsumeDigest> -/
structure DamlLF.LFStruct.S221.{u0} (α0 : Type u0) where
  «$$sel$u003adigest$u003aConsumeDigest» : α0

/-- Daml-LF struct <checkReplayNamespaceIsPrefixedHash> -/
structure DamlLF.LFStruct.S222.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsPrefixedHash : α0

/-- Daml-LF struct <checkReplayNamespaceIsNttManager> -/
structure DamlLF.LFStruct.S223.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsNttManager : α0

/-- Daml-LF struct <checkReplayNamespaceIsNttGovernance> -/
structure DamlLF.LFStruct.S224.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsNttGovernance : α0

/-- Daml-LF struct <checkReplayNamespaceIsNttGuardianGovernanceTrie> -/
structure DamlLF.LFStruct.S225.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsNttGuardianGovernanceTrie : α0

/-- Daml-LF struct <checkReplayNamespaceIsGuardianGovernanceOwned> -/
structure DamlLF.LFStruct.S226.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsGuardianGovernanceOwned : α0

/-- Daml-LF struct <checkReplayNamespaceIsOutsideTheCore> -/
structure DamlLF.LFStruct.S227.{u0} (α0 : Type u0) where
  checkReplayNamespaceIsOutsideTheCore : α0

/-- Daml-LF struct <claimedRootDomainTag> -/
structure DamlLF.LFStruct.S228.{u0} (α0 : Type u0) where
  claimedRootDomainTag : α0

/-- Daml-LF struct <claimedRootDigest> -/
structure DamlLF.LFStruct.S229.{u0} (α0 : Type u0) where
  claimedRootDigest : α0

/-- Daml-LF struct <checkReplayNodeRecordsDigest> -/
structure DamlLF.LFStruct.S230.{u0} (α0 : Type u0) where
  checkReplayNodeRecordsDigest : α0

/-- Daml-LF struct <checkGuardianGovernanceReplayNodeRecordsDigest> -/
structure DamlLF.LFStruct.S231.{u0} (α0 : Type u0) where
  checkGuardianGovernanceReplayNodeRecordsDigest : α0

/-- Daml-LF struct <ReplayNode> -/
structure DamlLF.LFStruct.S232.{u0} (α0 : Type u0) where
  ReplayNode : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5> -/
structure DamlLF.LFStruct.S233.{u0, u1, u2, u3, u4} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4

/-- Daml-LF struct <$$sel$u003aconsumed$u003aReplayNode> -/
structure DamlLF.LFStruct.S234.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumed$u003aReplayNode» : α0

/-- Daml-LF struct <consumer> -/
structure DamlLF.LFStruct.S235.{u0} (α0 : Type u0) where
  consumer : α0

/-- Daml-LF struct <$$sel$u003aconsumer$u003aReplayNode> -/
structure DamlLF.LFStruct.S236.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumer$u003aReplayNode» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aReplayNode> -/
structure DamlLF.LFStruct.S237.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aReplayNode» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aReplayNode> -/
structure DamlLF.LFStruct.S238.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aReplayNode» : α0

/-- Daml-LF struct <$$sel$u003aprefix$u003aReplayNode> -/
structure DamlLF.LFStruct.S239.{u0} (α0 : Type u0) where
  «$$sel$u003aprefix$u003aReplayNode» : α0

/-- Daml-LF struct <digestNibbleCount> -/
structure DamlLF.LFStruct.S240.{u0} (α0 : Type u0) where
  digestNibbleCount : α0

/-- Daml-LF struct <maximumPrefixNibbles> -/
structure DamlLF.LFStruct.S241.{u0} (α0 : Type u0) where
  maximumPrefixNibbles : α0

/-- Daml-LF struct <TrieConsumeResult> -/
structure DamlLF.LFStruct.S242.{u0} (α0 : Type u0) where
  TrieConsumeResult : α0

/-- Daml-LF struct <TrieNodeGrows> -/
structure DamlLF.LFStruct.S243.{u0} (α0 : Type u0) where
  TrieNodeGrows : α0

/-- Daml-LF struct <TrieNodeSplits> -/
structure DamlLF.LFStruct.S244.{u0} (α0 : Type u0) where
  TrieNodeSplits : α0

/-- Daml-LF struct <childNodes> -/
structure DamlLF.LFStruct.S245.{u0} (α0 : Type u0) where
  childNodes : α0

/-- Daml-LF struct <$$sel$u003achildNodes$u003aTrieNodeGrows> -/
structure DamlLF.LFStruct.S246.{u0} (α0 : Type u0) where
  «$$sel$u003achildNodes$u003aTrieNodeGrows» : α0

/-- Daml-LF struct <coveringChildPrefix> -/
structure DamlLF.LFStruct.S247.{u0} (α0 : Type u0) where
  coveringChildPrefix : α0

/-- Daml-LF struct <$$sel$u003acoveringChildPrefix$u003aTrieNodeGrows> -/
structure DamlLF.LFStruct.S248.{u0} (α0 : Type u0) where
  «$$sel$u003acoveringChildPrefix$u003aTrieNodeGrows» : α0

/-- Daml-LF struct <grownNode> -/
structure DamlLF.LFStruct.S249.{u0} (α0 : Type u0) where
  grownNode : α0

/-- Daml-LF struct <$$sel$u003agrownNode$u003aTrieNodeGrows> -/
structure DamlLF.LFStruct.S250.{u0} (α0 : Type u0) where
  «$$sel$u003agrownNode$u003aTrieNodeGrows» : α0

/-- Daml-LF struct <TrieNodeContent> -/
structure DamlLF.LFStruct.S251.{u0} (α0 : Type u0) where
  TrieNodeContent : α0

/-- Daml-LF struct <$$sel$u003aconsumed$u003aTrieNodeContent> -/
structure DamlLF.LFStruct.S252.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumed$u003aTrieNodeContent» : α0

/-- Daml-LF struct <$$sel$u003aprefix$u003aTrieNodeContent> -/
structure DamlLF.LFStruct.S253.{u0} (α0 : Type u0) where
  «$$sel$u003aprefix$u003aTrieNodeContent» : α0

/-- Daml-LF struct <replayNodeSplitThreshold> -/
structure DamlLF.LFStruct.S254.{u0} (α0 : Type u0) where
  replayNodeSplitThreshold : α0

/-- Daml-LF struct <replayNamespaceMinLength> -/
structure DamlLF.LFStruct.S255.{u0} (α0 : Type u0) where
  replayNamespaceMinLength : α0

/-- Daml-LF struct <replayNamespaceMaxLength> -/
structure DamlLF.LFStruct.S256.{u0} (α0 : Type u0) where
  replayNamespaceMaxLength : α0

/-- Daml-LF struct <checkTrieNodeShapeIsWellFormed> -/
structure DamlLF.LFStruct.S257.{u0} (α0 : Type u0) where
  checkTrieNodeShapeIsWellFormed : α0

/-- Daml-LF struct <m_hexTextOf, m_parseHexText> -/
structure DamlLF.LFStruct.S258.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_hexTextOf : α0
  m_parseHexText : α1

/-- Daml-LF struct <_childNodes> -/
structure DamlLF.LFStruct.S259.{u0} (α0 : Type u0) where
  _childNodes : α0

/-- Daml-LF struct <_consumed> -/
structure DamlLF.LFStruct.S260.{u0} (α0 : Type u0) where
  _consumed : α0

/-- Daml-LF struct <_consumer> -/
structure DamlLF.LFStruct.S261.{u0} (α0 : Type u0) where
  _consumer : α0

/-- Daml-LF struct <_coveringChildPrefix> -/
structure DamlLF.LFStruct.S262.{u0} (α0 : Type u0) where
  _coveringChildPrefix : α0

/-- Daml-LF struct <_digest> -/
structure DamlLF.LFStruct.S263.{u0} (α0 : Type u0) where
  _digest : α0

/-- Daml-LF struct <_grownNode> -/
structure DamlLF.LFStruct.S264.{u0} (α0 : Type u0) where
  _grownNode : α0

/-- Daml-LF struct <_namespace> -/
structure DamlLF.LFStruct.S265.{u0} (α0 : Type u0) where
  _namespace : α0

/-- Daml-LF struct <_prefix> -/
structure DamlLF.LFStruct.S266.{u0} (α0 : Type u0) where
  _prefix : α0

/-- Daml-LF struct <Setup> -/
structure DamlLF.LFStruct.S267.{u0} (α0 : Type u0) where
  Setup : α0

/-- Daml-LF struct <RegistryParties> -/
structure DamlLF.LFStruct.S268.{u0} (α0 : Type u0) where
  RegistryParties : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aRegistryParties> -/
structure DamlLF.LFStruct.S269.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aRegistryParties» : α0

/-- Daml-LF struct <onboardingFeeAdmin> -/
structure DamlLF.LFStruct.S270.{u0} (α0 : Type u0) where
  onboardingFeeAdmin : α0

/-- Daml-LF struct <$$sel$u003aonboardingFeeAdmin$u003aRegistryParties> -/
structure DamlLF.LFStruct.S271.{u0} (α0 : Type u0) where
  «$$sel$u003aonboardingFeeAdmin$u003aRegistryParties» : α0

/-- Daml-LF struct <GenesisGuardian> -/
structure DamlLF.LFStruct.S272.{u0} (α0 : Type u0) where
  GenesisGuardian : α0

/-- Daml-LF struct <$$sel$u003aaddress$u003aGenesisGuardian> -/
structure DamlLF.LFStruct.S273.{u0} (α0 : Type u0) where
  «$$sel$u003aaddress$u003aGenesisGuardian» : α0

/-- Daml-LF struct <$$sel$u003apublicKey$u003aGenesisGuardian> -/
structure DamlLF.LFStruct.S274.{u0} (α0 : Type u0) where
  «$$sel$u003apublicKey$u003aGenesisGuardian» : α0

/-- Daml-LF struct <mkInitialClaimedRootsNode> -/
structure DamlLF.LFStruct.S275.{u0} (α0 : Type u0) where
  mkInitialClaimedRootsNode : α0

/-- Daml-LF struct <mkInitialGovernanceReplayNode> -/
structure DamlLF.LFStruct.S276.{u0} (α0 : Type u0) where
  mkInitialGovernanceReplayNode : α0

/-- Daml-LF struct <mkInitialCoreGovernanceReplayNode> -/
structure DamlLF.LFStruct.S277.{u0} (α0 : Type u0) where
  mkInitialCoreGovernanceReplayNode : α0

/-- Daml-LF struct <GenesisGuardianSet> -/
structure DamlLF.LFStruct.S278.{u0} (α0 : Type u0) where
  GenesisGuardianSet : α0

/-- Daml-LF struct <guardianSetIndex> -/
structure DamlLF.LFStruct.S279.{u0} (α0 : Type u0) where
  guardianSetIndex : α0

/-- Daml-LF struct <$$sel$u003aguardianSetIndex$u003aGenesisGuardianSet> -/
structure DamlLF.LFStruct.S280.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSetIndex$u003aGenesisGuardianSet» : α0

/-- Daml-LF struct <guardians> -/
structure DamlLF.LFStruct.S281.{u0} (α0 : Type u0) where
  guardians : α0

/-- Daml-LF struct <$$sel$u003aguardians$u003aGenesisGuardianSet> -/
structure DamlLF.LFStruct.S282.{u0} (α0 : Type u0) where
  «$$sel$u003aguardians$u003aGenesisGuardianSet» : α0

/-- Daml-LF struct <cantonChainId> -/
structure DamlLF.LFStruct.S283.{u0} (α0 : Type u0) where
  cantonChainId : α0

/-- Daml-LF struct <solanaGovernanceChainId> -/
structure DamlLF.LFStruct.S284.{u0} (α0 : Type u0) where
  solanaGovernanceChainId : α0

/-- Daml-LF struct <defaultGovernanceContract> -/
structure DamlLF.LFStruct.S285.{u0} (α0 : Type u0) where
  defaultGovernanceContract : α0

/-- Daml-LF struct <guardianSetMemberOfGenesisGuardian> -/
structure DamlLF.LFStruct.S286.{u0} (α0 : Type u0) where
  guardianSetMemberOfGenesisGuardian : α0

/-- Daml-LF struct <mkInitialCoreState> -/
structure DamlLF.LFStruct.S287.{u0} (α0 : Type u0) where
  mkInitialCoreState : α0

/-- Daml-LF struct <mkInitialEmitterRegistry> -/
structure DamlLF.LFStruct.S288.{u0} (α0 : Type u0) where
  mkInitialEmitterRegistry : α0

/-- Daml-LF struct <mkInitialReplayRootRegistry> -/
structure DamlLF.LFStruct.S289.{u0} (α0 : Type u0) where
  mkInitialReplayRootRegistry : α0

/-- Daml-LF struct <_1, _10, _11, _12, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S290.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _2 : α4
  _3 : α5
  _4 : α6
  _5 : α7
  _6 : α8
  _7 : α9
  _8 : α10
  _9 : α11

/-- Daml-LF struct <_guardianSetIndex> -/
structure DamlLF.LFStruct.S291.{u0} (α0 : Type u0) where
  _guardianSetIndex : α0

/-- Daml-LF struct <_guardians> -/
structure DamlLF.LFStruct.S292.{u0} (α0 : Type u0) where
  _guardians : α0

/-- Daml-LF struct <_onboardingFeeAdmin> -/
structure DamlLF.LFStruct.S293.{u0} (α0 : Type u0) where
  _onboardingFeeAdmin : α0

/-- Daml-LF struct <State> -/
structure DamlLF.LFStruct.S294.{u0} (α0 : Type u0) where
  State : α0

/-- Daml-LF struct <RetireEmitter> -/
structure DamlLF.LFStruct.S295.{u0} (α0 : Type u0) where
  RetireEmitter : α0

/-- Daml-LF struct <emitterAddressToRetire> -/
structure DamlLF.LFStruct.S296.{u0} (α0 : Type u0) where
  emitterAddressToRetire : α0

/-- Daml-LF struct <$$sel$u003aemitterAddressToRetire$u003aRetireEmitter> -/
structure DamlLF.LFStruct.S297.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterAddressToRetire$u003aRetireEmitter» : α0

/-- Daml-LF struct <PublishMessage> -/
structure DamlLF.LFStruct.S298.{u0} (α0 : Type u0) where
  PublishMessage : α0

/-- Daml-LF struct <consistencyLevel> -/
structure DamlLF.LFStruct.S299.{u0} (α0 : Type u0) where
  consistencyLevel : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aPublishMessage> -/
structure DamlLF.LFStruct.S300.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aPublishMessage» : α0

/-- Daml-LF struct <coreStateCid> -/
structure DamlLF.LFStruct.S301.{u0} (α0 : Type u0) where
  coreStateCid : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aPublishMessage> -/
structure DamlLF.LFStruct.S302.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aPublishMessage» : α0

/-- Daml-LF struct <feeAllocation> -/
structure DamlLF.LFStruct.S303.{u0} (α0 : Type u0) where
  feeAllocation : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aPublishMessage> -/
structure DamlLF.LFStruct.S304.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aPublishMessage» : α0

/-- Daml-LF struct <nonce> -/
structure DamlLF.LFStruct.S305.{u0} (α0 : Type u0) where
  nonce : α0

/-- Daml-LF struct <$$sel$u003anonce$u003aPublishMessage> -/
structure DamlLF.LFStruct.S306.{u0} (α0 : Type u0) where
  «$$sel$u003anonce$u003aPublishMessage» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aPublishMessage> -/
structure DamlLF.LFStruct.S307.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aPublishMessage» : α0

/-- Daml-LF struct <payload> -/
structure DamlLF.LFStruct.S308.{u0} (α0 : Type u0) where
  payload : α0

/-- Daml-LF struct <$$sel$u003apayload$u003aPublishMessage> -/
structure DamlLF.LFStruct.S309.{u0} (α0 : Type u0) where
  «$$sel$u003apayload$u003aPublishMessage» : α0

/-- Daml-LF struct <ReplaceEmitterRegistryFeeAdmin> -/
structure DamlLF.LFStruct.S310.{u0} (α0 : Type u0) where
  ReplaceEmitterRegistryFeeAdmin : α0

/-- Daml-LF struct <newOnboardingFeeAdmin> -/
structure DamlLF.LFStruct.S311.{u0} (α0 : Type u0) where
  newOnboardingFeeAdmin : α0

/-- Daml-LF struct <$$sel$u003anewOnboardingFeeAdmin$u003aReplaceEmitterRegistryFeeAdmin> -/
structure DamlLF.LFStruct.S312.{u0} (α0 : Type u0) where
  «$$sel$u003anewOnboardingFeeAdmin$u003aReplaceEmitterRegistryFeeAdmin» : α0

/-- Daml-LF struct <SetRegistrationFee> -/
structure DamlLF.LFStruct.S313.{u0} (α0 : Type u0) where
  SetRegistrationFee : α0

/-- Daml-LF struct <newRegistrationFee> -/
structure DamlLF.LFStruct.S314.{u0} (α0 : Type u0) where
  newRegistrationFee : α0

/-- Daml-LF struct <$$sel$u003anewRegistrationFee$u003aSetRegistrationFee> -/
structure DamlLF.LFStruct.S315.{u0} (α0 : Type u0) where
  «$$sel$u003anewRegistrationFee$u003aSetRegistrationFee» : α0

/-- Daml-LF struct <EmitterRegistry> -/
structure DamlLF.LFStruct.S316.{u0} (α0 : Type u0) where
  EmitterRegistry : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aEmitterRegistry> -/
structure DamlLF.LFStruct.S317.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aEmitterRegistry» : α0

/-- Daml-LF struct <nextId> -/
structure DamlLF.LFStruct.S318.{u0} (α0 : Type u0) where
  nextId : α0

/-- Daml-LF struct <$$sel$u003anextId$u003aEmitterRegistry> -/
structure DamlLF.LFStruct.S319.{u0} (α0 : Type u0) where
  «$$sel$u003anextId$u003aEmitterRegistry» : α0

/-- Daml-LF struct <$$sel$u003aonboardingFeeAdmin$u003aEmitterRegistry> -/
structure DamlLF.LFStruct.S320.{u0} (α0 : Type u0) where
  «$$sel$u003aonboardingFeeAdmin$u003aEmitterRegistry» : α0

/-- Daml-LF struct <registrationFee> -/
structure DamlLF.LFStruct.S321.{u0} (α0 : Type u0) where
  registrationFee : α0

/-- Daml-LF struct <$$sel$u003aregistrationFee$u003aEmitterRegistry> -/
structure DamlLF.LFStruct.S322.{u0} (α0 : Type u0) where
  «$$sel$u003aregistrationFee$u003aEmitterRegistry» : α0

/-- Daml-LF struct <FeeWithdrawalAuthorization> -/
structure DamlLF.LFStruct.S323.{u0} (α0 : Type u0) where
  FeeWithdrawalAuthorization : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aFeeWithdrawalAuthorization> -/
structure DamlLF.LFStruct.S324.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aFeeWithdrawalAuthorization» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aFeeWithdrawalAuthorization> -/
structure DamlLF.LFStruct.S325.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aFeeWithdrawalAuthorization» : α0

/-- Daml-LF struct <$$sel$u003arecipient$u003aFeeWithdrawalAuthorization> -/
structure DamlLF.LFStruct.S326.{u0} (α0 : Type u0) where
  «$$sel$u003arecipient$u003aFeeWithdrawalAuthorization» : α0

/-- Daml-LF struct <vaaHash> -/
structure DamlLF.LFStruct.S327.{u0} (α0 : Type u0) where
  vaaHash : α0

/-- Daml-LF struct <$$sel$u003avaaHash$u003aFeeWithdrawalAuthorization> -/
structure DamlLF.LFStruct.S328.{u0} (α0 : Type u0) where
  «$$sel$u003avaaHash$u003aFeeWithdrawalAuthorization» : α0

/-- Daml-LF struct <RegenesisGuardianSets> -/
structure DamlLF.LFStruct.S329.{u0} (α0 : Type u0) where
  RegenesisGuardianSets : α0

/-- Daml-LF struct <$$sel$u003aguardianSetIndex$u003aRegenesisGuardianSets> -/
structure DamlLF.LFStruct.S330.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSetIndex$u003aRegenesisGuardianSets» : α0

/-- Daml-LF struct <guardianSets> -/
structure DamlLF.LFStruct.S331.{u0} (α0 : Type u0) where
  guardianSets : α0

/-- Daml-LF struct <$$sel$u003aguardianSets$u003aRegenesisGuardianSets> -/
structure DamlLF.LFStruct.S332.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSets$u003aRegenesisGuardianSets» : α0

/-- Daml-LF struct <GovernanceSubmission> -/
structure DamlLF.LFStruct.S333.{u0} (α0 : Type u0) where
  GovernanceSubmission : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aGovernanceSubmission> -/
structure DamlLF.LFStruct.S334.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aGovernanceSubmission» : α0

/-- Daml-LF struct <recordingNodeCid> -/
structure DamlLF.LFStruct.S335.{u0} (α0 : Type u0) where
  recordingNodeCid : α0

/-- Daml-LF struct <$$sel$u003arecordingNodeCid$u003aGovernanceSubmission> -/
structure DamlLF.LFStruct.S336.{u0} (α0 : Type u0) where
  «$$sel$u003arecordingNodeCid$u003aGovernanceSubmission» : α0

/-- Daml-LF struct <GovernanceOutcome> -/
structure DamlLF.LFStruct.S337.{u0} (α0 : Type u0) where
  GovernanceOutcome : α0

/-- Daml-LF struct <feeWithdrawal> -/
structure DamlLF.LFStruct.S338.{u0} (α0 : Type u0) where
  feeWithdrawal : α0

/-- Daml-LF struct <$$sel$u003afeeWithdrawal$u003aGovernanceOutcome> -/
structure DamlLF.LFStruct.S339.{u0} (α0 : Type u0) where
  «$$sel$u003afeeWithdrawal$u003aGovernanceOutcome» : α0

/-- Daml-LF struct <successor> -/
structure DamlLF.LFStruct.S340.{u0} (α0 : Type u0) where
  successor : α0

/-- Daml-LF struct <$$sel$u003asuccessor$u003aGovernanceOutcome> -/
structure DamlLF.LFStruct.S341.{u0} (α0 : Type u0) where
  «$$sel$u003asuccessor$u003aGovernanceOutcome» : α0

/-- Daml-LF struct <vaaDigest> -/
structure DamlLF.LFStruct.S342.{u0} (α0 : Type u0) where
  vaaDigest : α0

/-- Daml-LF struct <$$sel$u003avaaDigest$u003aGovernanceOutcome> -/
structure DamlLF.LFStruct.S343.{u0} (α0 : Type u0) where
  «$$sel$u003avaaDigest$u003aGovernanceOutcome» : α0

/-- Daml-LF struct <AttachGuardianPublicKeys> -/
structure DamlLF.LFStruct.S344.{u0} (α0 : Type u0) where
  AttachGuardianPublicKeys : α0

/-- Daml-LF struct <guardianPublicKeys> -/
structure DamlLF.LFStruct.S345.{u0} (α0 : Type u0) where
  guardianPublicKeys : α0

/-- Daml-LF struct <$$sel$u003aguardianPublicKeys$u003aAttachGuardianPublicKeys> -/
structure DamlLF.LFStruct.S346.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianPublicKeys$u003aAttachGuardianPublicKeys» : α0

/-- Daml-LF struct <submitter> -/
structure DamlLF.LFStruct.S347.{u0} (α0 : Type u0) where
  submitter : α0

/-- Daml-LF struct <$$sel$u003asubmitter$u003aAttachGuardianPublicKeys> -/
structure DamlLF.LFStruct.S348.{u0} (α0 : Type u0) where
  «$$sel$u003asubmitter$u003aAttachGuardianPublicKeys» : α0

/-- Daml-LF struct <targetGuardianSetIndex> -/
structure DamlLF.LFStruct.S349.{u0} (α0 : Type u0) where
  targetGuardianSetIndex : α0

/-- Daml-LF struct <$$sel$u003atargetGuardianSetIndex$u003aAttachGuardianPublicKeys> -/
structure DamlLF.LFStruct.S350.{u0} (α0 : Type u0) where
  «$$sel$u003atargetGuardianSetIndex$u003aAttachGuardianPublicKeys» : α0

/-- Daml-LF struct <SubmitGovernanceVAA> -/
structure DamlLF.LFStruct.S351.{u0} (α0 : Type u0) where
  SubmitGovernanceVAA : α0

/-- Daml-LF struct <encodedVAA> -/
structure DamlLF.LFStruct.S352.{u0} (α0 : Type u0) where
  encodedVAA : α0

/-- Daml-LF struct <$$sel$u003aencodedVAA$u003aSubmitGovernanceVAA> -/
structure DamlLF.LFStruct.S353.{u0} (α0 : Type u0) where
  «$$sel$u003aencodedVAA$u003aSubmitGovernanceVAA» : α0

/-- Daml-LF struct <governanceReplayNodeCid> -/
structure DamlLF.LFStruct.S354.{u0} (α0 : Type u0) where
  governanceReplayNodeCid : α0

/-- Daml-LF struct <$$sel$u003agovernanceReplayNodeCid$u003aSubmitGovernanceVAA> -/
structure DamlLF.LFStruct.S355.{u0} (α0 : Type u0) where
  «$$sel$u003agovernanceReplayNodeCid$u003aSubmitGovernanceVAA» : α0

/-- Daml-LF struct <$$sel$u003asubmitter$u003aSubmitGovernanceVAA> -/
structure DamlLF.LFStruct.S356.{u0} (α0 : Type u0) where
  «$$sel$u003asubmitter$u003aSubmitGovernanceVAA» : α0

/-- Daml-LF struct <VerifyAndConsumeGuardianGovernanceVAA> -/
structure DamlLF.LFStruct.S357.{u0} (α0 : Type u0) where
  VerifyAndConsumeGuardianGovernanceVAA : α0

/-- Daml-LF struct <$$sel$u003aencodedVAA$u003aVerifyAndConsumeGuardianGovernanceVAA> -/
structure DamlLF.LFStruct.S358.{u0} (α0 : Type u0) where
  «$$sel$u003aencodedVAA$u003aVerifyAndConsumeGuardianGovernanceVAA» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aVerifyAndConsumeGuardianGovernanceVAA> -/
structure DamlLF.LFStruct.S359.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aVerifyAndConsumeGuardianGovernanceVAA» : α0

/-- Daml-LF struct <replayNodeCid> -/
structure DamlLF.LFStruct.S360.{u0} (α0 : Type u0) where
  replayNodeCid : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aVerifyAndConsumeGuardianGovernanceVAA> -/
structure DamlLF.LFStruct.S361.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aVerifyAndConsumeGuardianGovernanceVAA» : α0

/-- Daml-LF struct <Emitter> -/
structure DamlLF.LFStruct.S362.{u0} (α0 : Type u0) where
  Emitter : α0

/-- Daml-LF struct <emitterAddress> -/
structure DamlLF.LFStruct.S363.{u0} (α0 : Type u0) where
  emitterAddress : α0

/-- Daml-LF struct <$$sel$u003aemitterAddress$u003aEmitter> -/
structure DamlLF.LFStruct.S364.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterAddress$u003aEmitter» : α0

/-- Daml-LF struct <emitterId> -/
structure DamlLF.LFStruct.S365.{u0} (α0 : Type u0) where
  emitterId : α0

/-- Daml-LF struct <$$sel$u003aemitterId$u003aEmitter> -/
structure DamlLF.LFStruct.S366.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterId$u003aEmitter» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aEmitter> -/
structure DamlLF.LFStruct.S367.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aEmitter» : α0

/-- Daml-LF struct <owner> -/
structure DamlLF.LFStruct.S368.{u0} (α0 : Type u0) where
  owner : α0

/-- Daml-LF struct <$$sel$u003aowner$u003aEmitter> -/
structure DamlLF.LFStruct.S369.{u0} (α0 : Type u0) where
  «$$sel$u003aowner$u003aEmitter» : α0

/-- Daml-LF struct <sequence> -/
structure DamlLF.LFStruct.S370.{u0} (α0 : Type u0) where
  sequence : α0

/-- Daml-LF struct <$$sel$u003asequence$u003aEmitter> -/
structure DamlLF.LFStruct.S371.{u0} (α0 : Type u0) where
  «$$sel$u003asequence$u003aEmitter» : α0

/-- Daml-LF struct <VerifyAndConsumeVAA> -/
structure DamlLF.LFStruct.S372.{u0} (α0 : Type u0) where
  VerifyAndConsumeVAA : α0

/-- Daml-LF struct <$$sel$u003aconsumer$u003aVerifyAndConsumeVAA> -/
structure DamlLF.LFStruct.S373.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumer$u003aVerifyAndConsumeVAA» : α0

/-- Daml-LF struct <$$sel$u003aencodedVAA$u003aVerifyAndConsumeVAA> -/
structure DamlLF.LFStruct.S374.{u0} (α0 : Type u0) where
  «$$sel$u003aencodedVAA$u003aVerifyAndConsumeVAA» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aVerifyAndConsumeVAA> -/
structure DamlLF.LFStruct.S375.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aVerifyAndConsumeVAA» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aVerifyAndConsumeVAA> -/
structure DamlLF.LFStruct.S376.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aVerifyAndConsumeVAA» : α0

/-- Daml-LF struct <ChargeFee> -/
structure DamlLF.LFStruct.S377.{u0} (α0 : Type u0) where
  ChargeFee : α0

/-- Daml-LF struct <$$sel$u003afee$u003aChargeFee> -/
structure DamlLF.LFStruct.S378.{u0} (α0 : Type u0) where
  «$$sel$u003afee$u003aChargeFee» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aChargeFee> -/
structure DamlLF.LFStruct.S379.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aChargeFee» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aChargeFee> -/
structure DamlLF.LFStruct.S380.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aChargeFee» : α0

/-- Daml-LF struct <ChargeMessageFee> -/
structure DamlLF.LFStruct.S381.{u0} (α0 : Type u0) where
  ChargeMessageFee : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aChargeMessageFee> -/
structure DamlLF.LFStruct.S382.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aChargeMessageFee» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aChargeMessageFee> -/
structure DamlLF.LFStruct.S383.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aChargeMessageFee» : α0

/-- Daml-LF struct <GetGuardianGovernance> -/
structure DamlLF.LFStruct.S384.{u0} (α0 : Type u0) where
  GetGuardianGovernance : α0

/-- Daml-LF struct <reader> -/
structure DamlLF.LFStruct.S385.{u0} (α0 : Type u0) where
  reader : α0

/-- Daml-LF struct <$$sel$u003areader$u003aGetGuardianGovernance> -/
structure DamlLF.LFStruct.S386.{u0} (α0 : Type u0) where
  «$$sel$u003areader$u003aGetGuardianGovernance» : α0

/-- Daml-LF struct <ParseAndVerifyVAA> -/
structure DamlLF.LFStruct.S387.{u0} (α0 : Type u0) where
  ParseAndVerifyVAA : α0

/-- Daml-LF struct <$$sel$u003aencodedVAA$u003aParseAndVerifyVAA> -/
structure DamlLF.LFStruct.S388.{u0} (α0 : Type u0) where
  «$$sel$u003aencodedVAA$u003aParseAndVerifyVAA» : α0

/-- Daml-LF struct <verifier> -/
structure DamlLF.LFStruct.S389.{u0} (α0 : Type u0) where
  verifier : α0

/-- Daml-LF struct <$$sel$u003averifier$u003aParseAndVerifyVAA> -/
structure DamlLF.LFStruct.S390.{u0} (α0 : Type u0) where
  «$$sel$u003averifier$u003aParseAndVerifyVAA» : α0

/-- Daml-LF struct <CoreState> -/
structure DamlLF.LFStruct.S391.{u0} (α0 : Type u0) where
  CoreState : α0

/-- Daml-LF struct <chainId> -/
structure DamlLF.LFStruct.S392.{u0} (α0 : Type u0) where
  chainId : α0

/-- Daml-LF struct <$$sel$u003achainId$u003aCoreState> -/
structure DamlLF.LFStruct.S393.{u0} (α0 : Type u0) where
  «$$sel$u003achainId$u003aCoreState» : α0

/-- Daml-LF struct <messageFee> -/
structure DamlLF.LFStruct.S394.{u0} (α0 : Type u0) where
  messageFee : α0

/-- Daml-LF struct <$$sel$u003amessageFee$u003aCoreState> -/
structure DamlLF.LFStruct.S395.{u0} (α0 : Type u0) where
  «$$sel$u003amessageFee$u003aCoreState» : α0

/-- Daml-LF struct <messageFeeGovernanceTimestampSeconds> -/
structure DamlLF.LFStruct.S396.{u0} (α0 : Type u0) where
  messageFeeGovernanceTimestampSeconds : α0

/-- Daml-LF struct <$$sel$u003amessageFeeGovernanceTimestampSeconds$u003aCoreState> -/
structure DamlLF.LFStruct.S397.{u0} (α0 : Type u0) where
  «$$sel$u003amessageFeeGovernanceTimestampSeconds$u003aCoreState» : α0

/-- Daml-LF struct <feeInstrument> -/
structure DamlLF.LFStruct.S398.{u0} (α0 : Type u0) where
  feeInstrument : α0

/-- Daml-LF struct <$$sel$u003afeeInstrument$u003aCoreState> -/
structure DamlLF.LFStruct.S399.{u0} (α0 : Type u0) where
  «$$sel$u003afeeInstrument$u003aCoreState» : α0

/-- Daml-LF struct <$$sel$u003afeeRecipient$u003aCoreState> -/
structure DamlLF.LFStruct.S400.{u0} (α0 : Type u0) where
  «$$sel$u003afeeRecipient$u003aCoreState» : α0

/-- Daml-LF struct <genesisGuardianSetIndex> -/
structure DamlLF.LFStruct.S401.{u0} (α0 : Type u0) where
  genesisGuardianSetIndex : α0

/-- Daml-LF struct <$$sel$u003agenesisGuardianSetIndex$u003aCoreState> -/
structure DamlLF.LFStruct.S402.{u0} (α0 : Type u0) where
  «$$sel$u003agenesisGuardianSetIndex$u003aCoreState» : α0

/-- Daml-LF struct <governanceChainId> -/
structure DamlLF.LFStruct.S403.{u0} (α0 : Type u0) where
  governanceChainId : α0

/-- Daml-LF struct <$$sel$u003agovernanceChainId$u003aCoreState> -/
structure DamlLF.LFStruct.S404.{u0} (α0 : Type u0) where
  «$$sel$u003agovernanceChainId$u003aCoreState» : α0

/-- Daml-LF struct <governanceContract> -/
structure DamlLF.LFStruct.S405.{u0} (α0 : Type u0) where
  governanceContract : α0

/-- Daml-LF struct <$$sel$u003agovernanceContract$u003aCoreState> -/
structure DamlLF.LFStruct.S406.{u0} (α0 : Type u0) where
  «$$sel$u003agovernanceContract$u003aCoreState» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aCoreState> -/
structure DamlLF.LFStruct.S407.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aCoreState» : α0

/-- Daml-LF struct <$$sel$u003aguardianSetIndex$u003aCoreState> -/
structure DamlLF.LFStruct.S408.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSetIndex$u003aCoreState» : α0

/-- Daml-LF struct <$$sel$u003aguardianSets$u003aCoreState> -/
structure DamlLF.LFStruct.S409.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSets$u003aCoreState» : α0

/-- Daml-LF struct <WormholeMessage> -/
structure DamlLF.LFStruct.S410.{u0} (α0 : Type u0) where
  WormholeMessage : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S411.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aWormholeMessage» : α0

/-- Daml-LF struct <$$sel$u003aemitterId$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S412.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterId$u003aWormholeMessage» : α0

/-- Daml-LF struct <$$sel$u003anonce$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S413.{u0} (α0 : Type u0) where
  «$$sel$u003anonce$u003aWormholeMessage» : α0

/-- Daml-LF struct <$$sel$u003aowner$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S414.{u0} (α0 : Type u0) where
  «$$sel$u003aowner$u003aWormholeMessage» : α0

/-- Daml-LF struct <$$sel$u003apayload$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S415.{u0} (α0 : Type u0) where
  «$$sel$u003apayload$u003aWormholeMessage» : α0

/-- Daml-LF struct <registrar> -/
structure DamlLF.LFStruct.S416.{u0} (α0 : Type u0) where
  registrar : α0

/-- Daml-LF struct <$$sel$u003aregistrar$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S417.{u0} (α0 : Type u0) where
  «$$sel$u003aregistrar$u003aWormholeMessage» : α0

/-- Daml-LF struct <$$sel$u003asequence$u003aWormholeMessage> -/
structure DamlLF.LFStruct.S418.{u0} (α0 : Type u0) where
  «$$sel$u003asequence$u003aWormholeMessage» : α0

/-- Daml-LF struct <maxNonceUint32> -/
structure DamlLF.LFStruct.S419.{u0} (α0 : Type u0) where
  maxNonceUint32 : α0

/-- Daml-LF struct <maxConsistencyLevelUint8> -/
structure DamlLF.LFStruct.S420.{u0} (α0 : Type u0) where
  maxConsistencyLevelUint8 : α0

/-- Daml-LF struct <maxEmitterId> -/
structure DamlLF.LFStruct.S421.{u0} (α0 : Type u0) where
  maxEmitterId : α0

/-- Daml-LF struct <ReplayRootClaim> -/
structure DamlLF.LFStruct.S422.{u0} (α0 : Type u0) where
  ReplayRootClaim : α0

/-- Daml-LF struct <claimedRootsNodeCid> -/
structure DamlLF.LFStruct.S423.{u0} (α0 : Type u0) where
  claimedRootsNodeCid : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S424.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aReplayRootClaim» : α0

/-- Daml-LF struct <$$sel$u003aconsumer$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S425.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumer$u003aReplayRootClaim» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S426.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aReplayRootClaim» : α0

/-- Daml-LF struct <expectedGuardianGovernance> -/
structure DamlLF.LFStruct.S427.{u0} (α0 : Type u0) where
  expectedGuardianGovernance : α0

/-- Daml-LF struct <$$sel$u003aexpectedGuardianGovernance$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S428.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedGuardianGovernance$u003aReplayRootClaim» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S429.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aReplayRootClaim» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S430.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aReplayRootClaim» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aReplayRootClaim> -/
structure DamlLF.LFStruct.S431.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aReplayRootClaim» : α0

/-- Daml-LF struct <maxEmitterSequence> -/
structure DamlLF.LFStruct.S432.{u0} (α0 : Type u0) where
  maxEmitterSequence : α0

/-- Daml-LF struct <maxOnboardingFee> -/
structure DamlLF.LFStruct.S433.{u0} (α0 : Type u0) where
  maxOnboardingFee : α0

/-- Daml-LF struct <minimumRegistrationFee> -/
structure DamlLF.LFStruct.S434.{u0} (α0 : Type u0) where
  minimumRegistrationFee : α0

/-- Daml-LF struct <minimumClaimFee> -/
structure DamlLF.LFStruct.S435.{u0} (α0 : Type u0) where
  minimumClaimFee : α0

/-- Daml-LF struct <verifyEncoded> -/
structure DamlLF.LFStruct.S436.{u0} (α0 : Type u0) where
  verifyEncoded : α0

/-- Daml-LF struct <checkVaaSubmissionIsWellFormed> -/
structure DamlLF.LFStruct.S437.{u0} (α0 : Type u0) where
  checkVaaSubmissionIsWellFormed : α0

/-- Daml-LF struct <coreStateWithAttachedGuardianPublicKeys> -/
structure DamlLF.LFStruct.S438.{u0} (α0 : Type u0) where
  coreStateWithAttachedGuardianPublicKeys : α0

/-- Daml-LF struct <checkAttachChangesOnlyTargetSetKeys> -/
structure DamlLF.LFStruct.S439.{u0} (α0 : Type u0) where
  checkAttachChangesOnlyTargetSetKeys : α0

/-- Daml-LF struct <applyGovernance> -/
structure DamlLF.LFStruct.S440.{u0} (α0 : Type u0) where
  applyGovernance : α0

/-- Daml-LF struct <checkGuardianSetsAreConsistent> -/
structure DamlLF.LFStruct.S441.{u0} (α0 : Type u0) where
  checkGuardianSetsAreConsistent : α0

/-- Daml-LF struct <ClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S442.{u0} (α0 : Type u0) where
  ClaimGuardianGovernanceReplayRoot : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S443.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S444.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003aexpectedGuardianGovernance$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S445.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedGuardianGovernance$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S446.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S447.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aClaimGuardianGovernanceReplayRoot> -/
structure DamlLF.LFStruct.S448.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aClaimGuardianGovernanceReplayRoot» : α0

/-- Daml-LF struct <governanceOutcomeFor> -/
structure DamlLF.LFStruct.S449.{u0} (α0 : Type u0) where
  governanceOutcomeFor : α0

/-- Daml-LF struct <createGovernanceOutcome> -/
structure DamlLF.LFStruct.S450.{u0} (α0 : Type u0) where
  createGovernanceOutcome : α0

/-- Daml-LF struct <consumeGovernanceDigest> -/
structure DamlLF.LFStruct.S451.{u0} (α0 : Type u0) where
  consumeGovernanceDigest : α0

/-- Daml-LF struct <consumeNttGuardianGovernanceTrieDigest> -/
structure DamlLF.LFStruct.S452.{u0} (α0 : Type u0) where
  consumeNttGuardianGovernanceTrieDigest : α0

/-- Daml-LF struct <checkGovernanceKeepsGenesisFields> -/
structure DamlLF.LFStruct.S453.{u0} (α0 : Type u0) where
  checkGovernanceKeepsGenesisFields : α0

/-- Daml-LF struct <checkOnlySetMessageFeeChangesTheMessageFee> -/
structure DamlLF.LFStruct.S454.{u0} (α0 : Type u0) where
  checkOnlySetMessageFeeChangesTheMessageFee : α0

/-- Daml-LF struct <checkGovernanceBoundsGuardianSets> -/
structure DamlLF.LFStruct.S455.{u0} (α0 : Type u0) where
  checkGovernanceBoundsGuardianSets : α0

/-- Daml-LF struct <maxVAATimestampUint32Seconds> -/
structure DamlLF.LFStruct.S456.{u0} (α0 : Type u0) where
  maxVAATimestampUint32Seconds : α0

/-- Daml-LF struct <checkTimestampFitsUint32> -/
structure DamlLF.LFStruct.S457.{u0} (α0 : Type u0) where
  checkTimestampFitsUint32 : α0

/-- Daml-LF struct <checkTimestampIsAfterLastMessageFeeChange> -/
structure DamlLF.LFStruct.S458.{u0} (α0 : Type u0) where
  checkTimestampIsAfterLastMessageFeeChange : α0

/-- Daml-LF struct <ClaimReplayRoot> -/
structure DamlLF.LFStruct.S459.{u0} (α0 : Type u0) where
  ClaimReplayRoot : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S460.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003aconsumer$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S461.{u0} (α0 : Type u0) where
  «$$sel$u003aconsumer$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S462.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003aexpectedGuardianGovernance$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S463.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedGuardianGovernance$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S464.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S465.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aClaimReplayRoot> -/
structure DamlLF.LFStruct.S466.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aClaimReplayRoot» : α0

/-- Daml-LF struct <checkGenesisStateHasEveryGuardianKey> -/
structure DamlLF.LFStruct.S467.{u0} (α0 : Type u0) where
  checkGenesisStateHasEveryGuardianKey : α0

/-- Daml-LF struct <tryGenesisGuardianSetIndexForRegenesis> -/
structure DamlLF.LFStruct.S468.{u0} (α0 : Type u0) where
  tryGenesisGuardianSetIndexForRegenesis : α0

/-- Daml-LF struct <genesisGuardianSetIndexForRegenesis> -/
structure DamlLF.LFStruct.S469.{u0} (α0 : Type u0) where
  genesisGuardianSetIndexForRegenesis : α0

/-- Daml-LF struct <tryMessageFeeGovernanceTimestampForRegenesis> -/
structure DamlLF.LFStruct.S470.{u0} (α0 : Type u0) where
  tryMessageFeeGovernanceTimestampForRegenesis : α0

/-- Daml-LF struct <messageFeeGovernanceTimestampForRegenesis> -/
structure DamlLF.LFStruct.S471.{u0} (α0 : Type u0) where
  messageFeeGovernanceTimestampForRegenesis : α0

/-- Daml-LF struct <tryGuardianSetsForRegenesis> -/
structure DamlLF.LFStruct.S472.{u0} (α0 : Type u0) where
  tryGuardianSetsForRegenesis : α0

/-- Daml-LF struct <guardianSetsForRegenesis> -/
structure DamlLF.LFStruct.S473.{u0} (α0 : Type u0) where
  guardianSetsForRegenesis : α0

/-- Daml-LF struct <pruneStoredGuardianSets> -/
structure DamlLF.LFStruct.S474.{u0} (α0 : Type u0) where
  pruneStoredGuardianSets : α0

/-- Daml-LF struct <currentGuardianSetOf> -/
structure DamlLF.LFStruct.S475.{u0} (α0 : Type u0) where
  currentGuardianSetOf : α0

/-- Daml-LF struct <emitterAddressTag> -/
structure DamlLF.LFStruct.S476.{u0} (α0 : Type u0) where
  emitterAddressTag : α0

/-- Daml-LF struct <ReplaceReplayRootRegistryFeeAdmin> -/
structure DamlLF.LFStruct.S477.{u0} (α0 : Type u0) where
  ReplaceReplayRootRegistryFeeAdmin : α0

/-- Daml-LF struct <$$sel$u003anewOnboardingFeeAdmin$u003aReplaceReplayRootRegistryFeeAdmin> -/
structure DamlLF.LFStruct.S478.{u0} (α0 : Type u0) where
  «$$sel$u003anewOnboardingFeeAdmin$u003aReplaceReplayRootRegistryFeeAdmin» : α0

/-- Daml-LF struct <emitterAddressFor> -/
structure DamlLF.LFStruct.S479.{u0} (α0 : Type u0) where
  emitterAddressFor : α0

/-- Daml-LF struct <consumeClaimedRootDigestAndChargeClaimFee> -/
structure DamlLF.LFStruct.S480.{u0} (α0 : Type u0) where
  consumeClaimedRootDigestAndChargeClaimFee : α0

/-- Daml-LF struct <consumeClaimedRootDigest> -/
structure DamlLF.LFStruct.S481.{u0} (α0 : Type u0) where
  consumeClaimedRootDigest : α0

/-- Daml-LF struct <SetClaimFee> -/
structure DamlLF.LFStruct.S482.{u0} (α0 : Type u0) where
  SetClaimFee : α0

/-- Daml-LF struct <newClaimFee> -/
structure DamlLF.LFStruct.S483.{u0} (α0 : Type u0) where
  newClaimFee : α0

/-- Daml-LF struct <$$sel$u003anewClaimFee$u003aSetClaimFee> -/
structure DamlLF.LFStruct.S484.{u0} (α0 : Type u0) where
  «$$sel$u003anewClaimFee$u003aSetClaimFee» : α0

/-- Daml-LF struct <ReplayRootRegistry> -/
structure DamlLF.LFStruct.S485.{u0} (α0 : Type u0) where
  ReplayRootRegistry : α0

/-- Daml-LF struct <claimFee> -/
structure DamlLF.LFStruct.S486.{u0} (α0 : Type u0) where
  claimFee : α0

/-- Daml-LF struct <$$sel$u003aclaimFee$u003aReplayRootRegistry> -/
structure DamlLF.LFStruct.S487.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimFee$u003aReplayRootRegistry» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aReplayRootRegistry> -/
structure DamlLF.LFStruct.S488.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aReplayRootRegistry» : α0

/-- Daml-LF struct <$$sel$u003aonboardingFeeAdmin$u003aReplayRootRegistry> -/
structure DamlLF.LFStruct.S489.{u0} (α0 : Type u0) where
  «$$sel$u003aonboardingFeeAdmin$u003aReplayRootRegistry» : α0

/-- Daml-LF struct <RegisterEmitter> -/
structure DamlLF.LFStruct.S490.{u0} (α0 : Type u0) where
  RegisterEmitter : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aRegisterEmitter> -/
structure DamlLF.LFStruct.S491.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aRegisterEmitter» : α0

/-- Daml-LF struct <$$sel$u003aexpectedGuardianGovernance$u003aRegisterEmitter> -/
structure DamlLF.LFStruct.S492.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedGuardianGovernance$u003aRegisterEmitter» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aRegisterEmitter> -/
structure DamlLF.LFStruct.S493.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aRegisterEmitter» : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aRegisterEmitter> -/
structure DamlLF.LFStruct.S494.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aRegisterEmitter» : α0

/-- Daml-LF struct <requester> -/
structure DamlLF.LFStruct.S495.{u0} (α0 : Type u0) where
  requester : α0

/-- Daml-LF struct <$$sel$u003arequester$u003aRegisterEmitter> -/
structure DamlLF.LFStruct.S496.{u0} (α0 : Type u0) where
  «$$sel$u003arequester$u003aRegisterEmitter» : α0

/-- Daml-LF struct <_chainId> -/
structure DamlLF.LFStruct.S497.{u0} (α0 : Type u0) where
  _chainId : α0

/-- Daml-LF struct <_claimFee> -/
structure DamlLF.LFStruct.S498.{u0} (α0 : Type u0) where
  _claimFee : α0

/-- Daml-LF struct <_claimedRootsNodeCid> -/
structure DamlLF.LFStruct.S499.{u0} (α0 : Type u0) where
  _claimedRootsNodeCid : α0

/-- Daml-LF struct <_consistencyLevel> -/
structure DamlLF.LFStruct.S500.{u0} (α0 : Type u0) where
  _consistencyLevel : α0

/-- Daml-LF struct <_coreStateCid> -/
structure DamlLF.LFStruct.S501.{u0} (α0 : Type u0) where
  _coreStateCid : α0

/-- Daml-LF struct <_emitterAddress> -/
structure DamlLF.LFStruct.S502.{u0} (α0 : Type u0) where
  _emitterAddress : α0

/-- Daml-LF struct <_emitterAddressToRetire> -/
structure DamlLF.LFStruct.S503.{u0} (α0 : Type u0) where
  _emitterAddressToRetire : α0

/-- Daml-LF struct <_emitterId> -/
structure DamlLF.LFStruct.S504.{u0} (α0 : Type u0) where
  _emitterId : α0

/-- Daml-LF struct <_encodedVAA> -/
structure DamlLF.LFStruct.S505.{u0} (α0 : Type u0) where
  _encodedVAA : α0

/-- Daml-LF struct <_expectedGuardianGovernance> -/
structure DamlLF.LFStruct.S506.{u0} (α0 : Type u0) where
  _expectedGuardianGovernance : α0

/-- Daml-LF struct <_feeAllocation> -/
structure DamlLF.LFStruct.S507.{u0} (α0 : Type u0) where
  _feeAllocation : α0

/-- Daml-LF struct <_feeInstrument> -/
structure DamlLF.LFStruct.S508.{u0} (α0 : Type u0) where
  _feeInstrument : α0

/-- Daml-LF struct <_feeWithdrawal> -/
structure DamlLF.LFStruct.S509.{u0} (α0 : Type u0) where
  _feeWithdrawal : α0

/-- Daml-LF struct <_genesisGuardianSetIndex> -/
structure DamlLF.LFStruct.S510.{u0} (α0 : Type u0) where
  _genesisGuardianSetIndex : α0

/-- Daml-LF struct <_governanceChainId> -/
structure DamlLF.LFStruct.S511.{u0} (α0 : Type u0) where
  _governanceChainId : α0

/-- Daml-LF struct <_governanceContract> -/
structure DamlLF.LFStruct.S512.{u0} (α0 : Type u0) where
  _governanceContract : α0

/-- Daml-LF struct <_governanceReplayNodeCid> -/
structure DamlLF.LFStruct.S513.{u0} (α0 : Type u0) where
  _governanceReplayNodeCid : α0

/-- Daml-LF struct <_guardianPublicKeys> -/
structure DamlLF.LFStruct.S514.{u0} (α0 : Type u0) where
  _guardianPublicKeys : α0

/-- Daml-LF struct <_guardianSets> -/
structure DamlLF.LFStruct.S515.{u0} (α0 : Type u0) where
  _guardianSets : α0

/-- Daml-LF struct <_messageFee> -/
structure DamlLF.LFStruct.S516.{u0} (α0 : Type u0) where
  _messageFee : α0

/-- Daml-LF struct <_messageFeeGovernanceTimestampSeconds> -/
structure DamlLF.LFStruct.S517.{u0} (α0 : Type u0) where
  _messageFeeGovernanceTimestampSeconds : α0

/-- Daml-LF struct <_newClaimFee> -/
structure DamlLF.LFStruct.S518.{u0} (α0 : Type u0) where
  _newClaimFee : α0

/-- Daml-LF struct <_newOnboardingFeeAdmin> -/
structure DamlLF.LFStruct.S519.{u0} (α0 : Type u0) where
  _newOnboardingFeeAdmin : α0

/-- Daml-LF struct <_newRegistrationFee> -/
structure DamlLF.LFStruct.S520.{u0} (α0 : Type u0) where
  _newRegistrationFee : α0

/-- Daml-LF struct <_nextId> -/
structure DamlLF.LFStruct.S521.{u0} (α0 : Type u0) where
  _nextId : α0

/-- Daml-LF struct <_nonce> -/
structure DamlLF.LFStruct.S522.{u0} (α0 : Type u0) where
  _nonce : α0

/-- Daml-LF struct <_owner> -/
structure DamlLF.LFStruct.S523.{u0} (α0 : Type u0) where
  _owner : α0

/-- Daml-LF struct <_payload> -/
structure DamlLF.LFStruct.S524.{u0} (α0 : Type u0) where
  _payload : α0

/-- Daml-LF struct <_reader> -/
structure DamlLF.LFStruct.S525.{u0} (α0 : Type u0) where
  _reader : α0

/-- Daml-LF struct <_recordingNodeCid> -/
structure DamlLF.LFStruct.S526.{u0} (α0 : Type u0) where
  _recordingNodeCid : α0

/-- Daml-LF struct <_registrar> -/
structure DamlLF.LFStruct.S527.{u0} (α0 : Type u0) where
  _registrar : α0

/-- Daml-LF struct <_registrationFee> -/
structure DamlLF.LFStruct.S528.{u0} (α0 : Type u0) where
  _registrationFee : α0

/-- Daml-LF struct <_replayNodeCid> -/
structure DamlLF.LFStruct.S529.{u0} (α0 : Type u0) where
  _replayNodeCid : α0

/-- Daml-LF struct <_requester> -/
structure DamlLF.LFStruct.S530.{u0} (α0 : Type u0) where
  _requester : α0

/-- Daml-LF struct <_sequence> -/
structure DamlLF.LFStruct.S531.{u0} (α0 : Type u0) where
  _sequence : α0

/-- Daml-LF struct <_submitter> -/
structure DamlLF.LFStruct.S532.{u0} (α0 : Type u0) where
  _submitter : α0

/-- Daml-LF struct <_successor> -/
structure DamlLF.LFStruct.S533.{u0} (α0 : Type u0) where
  _successor : α0

/-- Daml-LF struct <_targetGuardianSetIndex> -/
structure DamlLF.LFStruct.S534.{u0} (α0 : Type u0) where
  _targetGuardianSetIndex : α0

/-- Daml-LF struct <_vaaDigest> -/
structure DamlLF.LFStruct.S535.{u0} (α0 : Type u0) where
  _vaaDigest : α0

/-- Daml-LF struct <_vaaHash> -/
structure DamlLF.LFStruct.S536.{u0} (α0 : Type u0) where
  _vaaHash : α0

/-- Daml-LF struct <_verifier> -/
structure DamlLF.LFStruct.S537.{u0} (α0 : Type u0) where
  _verifier : α0

/-- Daml-LF struct <VAA> -/
structure DamlLF.LFStruct.S538.{u0} (α0 : Type u0) where
  VAA : α0

/-- Daml-LF struct <body> -/
structure DamlLF.LFStruct.S539.{u0} (α0 : Type u0) where
  body : α0

/-- Daml-LF struct <$$sel$u003abody$u003aVAA> -/
structure DamlLF.LFStruct.S540.{u0} (α0 : Type u0) where
  «$$sel$u003abody$u003aVAA» : α0

/-- Daml-LF struct <signatures> -/
structure DamlLF.LFStruct.S541.{u0} (α0 : Type u0) where
  signatures : α0

/-- Daml-LF struct <$$sel$u003asignatures$u003aVAA> -/
structure DamlLF.LFStruct.S542.{u0} (α0 : Type u0) where
  «$$sel$u003asignatures$u003aVAA» : α0

/-- Daml-LF struct <timestamp> -/
structure DamlLF.LFStruct.S543.{u0} (α0 : Type u0) where
  timestamp : α0

/-- Daml-LF struct <$$sel$u003atimestamp$u003aVAA> -/
structure DamlLF.LFStruct.S544.{u0} (α0 : Type u0) where
  «$$sel$u003atimestamp$u003aVAA» : α0

/-- Daml-LF struct <version> -/
structure DamlLF.LFStruct.S545.{u0} (α0 : Type u0) where
  version : α0

/-- Daml-LF struct <$$sel$u003aversion$u003aVAA> -/
structure DamlLF.LFStruct.S546.{u0} (α0 : Type u0) where
  «$$sel$u003aversion$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aVAA> -/
structure DamlLF.LFStruct.S547.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003aemitterAddress$u003aVAA> -/
structure DamlLF.LFStruct.S548.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterAddress$u003aVAA» : α0

/-- Daml-LF struct <emitterChain> -/
structure DamlLF.LFStruct.S549.{u0} (α0 : Type u0) where
  emitterChain : α0

/-- Daml-LF struct <$$sel$u003aemitterChain$u003aVAA> -/
structure DamlLF.LFStruct.S550.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterChain$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003aguardianSetIndex$u003aVAA> -/
structure DamlLF.LFStruct.S551.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianSetIndex$u003aVAA» : α0

/-- Daml-LF struct <hash> -/
structure DamlLF.LFStruct.S552.{u0} (α0 : Type u0) where
  hash : α0

/-- Daml-LF struct <$$sel$u003ahash$u003aVAA> -/
structure DamlLF.LFStruct.S553.{u0} (α0 : Type u0) where
  «$$sel$u003ahash$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003anonce$u003aVAA> -/
structure DamlLF.LFStruct.S554.{u0} (α0 : Type u0) where
  «$$sel$u003anonce$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003apayload$u003aVAA> -/
structure DamlLF.LFStruct.S555.{u0} (α0 : Type u0) where
  «$$sel$u003apayload$u003aVAA» : α0

/-- Daml-LF struct <$$sel$u003asequence$u003aVAA> -/
structure DamlLF.LFStruct.S556.{u0} (α0 : Type u0) where
  «$$sel$u003asequence$u003aVAA» : α0

/-- Daml-LF struct <Signature> -/
structure DamlLF.LFStruct.S557.{u0} (α0 : Type u0) where
  Signature : α0

/-- Daml-LF struct <guardianIndex> -/
structure DamlLF.LFStruct.S558.{u0} (α0 : Type u0) where
  guardianIndex : α0

/-- Daml-LF struct <$$sel$u003aguardianIndex$u003aSignature> -/
structure DamlLF.LFStruct.S559.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianIndex$u003aSignature» : α0

/-- Daml-LF struct <r> -/
structure DamlLF.LFStruct.S560.{u0} (α0 : Type u0) where
  r : α0

/-- Daml-LF struct <$$sel$u003ar$u003aSignature> -/
structure DamlLF.LFStruct.S561.{u0} (α0 : Type u0) where
  «$$sel$u003ar$u003aSignature» : α0

/-- Daml-LF struct <s> -/
structure DamlLF.LFStruct.S562.{u0} (α0 : Type u0) where
  s : α0

/-- Daml-LF struct <$$sel$u003as$u003aSignature> -/
structure DamlLF.LFStruct.S563.{u0} (α0 : Type u0) where
  «$$sel$u003as$u003aSignature» : α0

/-- Daml-LF struct <v> -/
structure DamlLF.LFStruct.S564.{u0} (α0 : Type u0) where
  v : α0

/-- Daml-LF struct <$$sel$u003av$u003aSignature> -/
structure DamlLF.LFStruct.S565.{u0} (α0 : Type u0) where
  «$$sel$u003av$u003aSignature» : α0

/-- Daml-LF struct <derInteger> -/
structure DamlLF.LFStruct.S566.{u0} (α0 : Type u0) where
  derInteger : α0

/-- Daml-LF struct <derSignature> -/
structure DamlLF.LFStruct.S567.{u0} (α0 : Type u0) where
  derSignature : α0

/-- Daml-LF struct <derIntegerTag> -/
structure DamlLF.LFStruct.S568.{u0} (α0 : Type u0) where
  derIntegerTag : α0

/-- Daml-LF struct <derSequenceTag> -/
structure DamlLF.LFStruct.S569.{u0} (α0 : Type u0) where
  derSequenceTag : α0

/-- Daml-LF struct <spkiPrefixSecp256k1> -/
structure DamlLF.LFStruct.S570.{u0} (α0 : Type u0) where
  spkiPrefixSecp256k1 : α0

/-- Daml-LF struct <derPublicKey> -/
structure DamlLF.LFStruct.S571.{u0} (α0 : Type u0) where
  derPublicKey : α0

/-- Daml-LF struct <signatureBytes> -/
structure DamlLF.LFStruct.S572.{u0} (α0 : Type u0) where
  signatureBytes : α0

/-- Daml-LF struct <parseVAA> -/
structure DamlLF.LFStruct.S573.{u0} (α0 : Type u0) where
  parseVAA : α0

/-- Daml-LF struct <parseSignatures> -/
structure DamlLF.LFStruct.S574.{u0} (α0 : Type u0) where
  parseSignatures : α0

/-- Daml-LF struct <vaaDigestOfBody> -/
structure DamlLF.LFStruct.S575.{u0} (α0 : Type u0) where
  vaaDigestOfBody : α0

/-- Daml-LF struct <verifyVAA> -/
structure DamlLF.LFStruct.S576.{u0} (α0 : Type u0) where
  verifyVAA : α0

/-- Daml-LF struct <verifyGuardianSignature> -/
structure DamlLF.LFStruct.S577.{u0} (α0 : Type u0) where
  verifyGuardianSignature : α0

/-- Daml-LF struct <verifySecp256k1Signature> -/
structure DamlLF.LFStruct.S578.{u0} (α0 : Type u0) where
  verifySecp256k1Signature : α0

/-- Daml-LF struct <checkIsStrictlyAscending> -/
structure DamlLF.LFStruct.S579.{u0} (α0 : Type u0) where
  checkIsStrictlyAscending : α0

/-- Daml-LF struct <_body> -/
structure DamlLF.LFStruct.S580.{u0} (α0 : Type u0) where
  _body : α0

/-- Daml-LF struct <_emitterChain> -/
structure DamlLF.LFStruct.S581.{u0} (α0 : Type u0) where
  _emitterChain : α0

/-- Daml-LF struct <_guardianIndex> -/
structure DamlLF.LFStruct.S582.{u0} (α0 : Type u0) where
  _guardianIndex : α0

/-- Daml-LF struct <_hash> -/
structure DamlLF.LFStruct.S583.{u0} (α0 : Type u0) where
  _hash : α0

/-- Daml-LF struct <_r> -/
structure DamlLF.LFStruct.S584.{u0} (α0 : Type u0) where
  _r : α0

/-- Daml-LF struct <_s> -/
structure DamlLF.LFStruct.S585.{u0} (α0 : Type u0) where
  _s : α0

/-- Daml-LF struct <_signatures> -/
structure DamlLF.LFStruct.S586.{u0} (α0 : Type u0) where
  _signatures : α0

/-- Daml-LF struct <_timestamp> -/
structure DamlLF.LFStruct.S587.{u0} (α0 : Type u0) where
  _timestamp : α0

/-- Daml-LF struct <_v> -/
structure DamlLF.LFStruct.S588.{u0} (α0 : Type u0) where
  _v : α0

/-- Daml-LF struct <_version> -/
structure DamlLF.LFStruct.S589.{u0} (α0 : Type u0) where
  _version : α0

/-- Daml-LF struct <m_$u003e$u003e$u003d, s_1> -/
structure DamlLF.LFStruct.S590.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u003e$u003e$u003d» : α0
  s_1 : α1

/-- Daml-LF struct <m_$u002a$u003e, m_$u003c$u002a, m_$u003c$u002a$u003e, m_liftA2, m_pure, s_1> -/
structure DamlLF.LFStruct.S591.{u0, u1, u2, u3, u4, u5} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) where
  «m_$u002a$u003e» : α0
  «m_$u003c$u002a» : α1
  «m_$u003c$u002a$u003e» : α2
  m_liftA2 : α3
  m_pure : α4
  s_1 : α5

/-- Daml-LF struct <m_elem, m_fold, m_foldMap, m_foldl, m_foldl1, m_foldr, m_foldr1, m_length, m_maximum, m_minimum, m_null, m_product, m_sum, m_toList> -/
structure DamlLF.LFStruct.S592.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) where
  m_elem : α0
  m_fold : α1
  m_foldMap : α2
  m_foldl : α3
  m_foldl1 : α4
  m_foldr : α5
  m_foldr1 : α6
  m_length : α7
  m_maximum : α8
  m_minimum : α9
  m_null : α10
  m_product : α11
  m_sum : α12
  m_toList : α13

/-- Daml-LF struct <m_assertFail, s_1> -/
structure DamlLF.LFStruct.S593.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_assertFail : α0
  s_1 : α1

/-- Daml-LF struct <m__view> -/
structure DamlLF.LFStruct.S594.{u0} (α0 : Type u0) where
  m__view : α0

/-- Daml-LF struct <m_$u003c$$, m_fmap> -/
structure DamlLF.LFStruct.S595.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u003c$$» : α0
  m_fmap : α1

/-- Daml-LF struct <m_numericOne, m_numericScale, m_privateUnit> -/
structure DamlLF.LFStruct.S596.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  m_numericOne : α0
  m_numericScale : α1
  m_privateUnit : α2

/-- Daml-LF struct <m_toParties> -/
structure DamlLF.LFStruct.S597.{u0} (α0 : Type u0) where
  m_toParties : α0

/-- Daml-LF struct <m_create> -/
structure DamlLF.LFStruct.S598.{u0} (α0 : Type u0) where
  m_create : α0

/-- Daml-LF struct <m_exercise> -/
structure DamlLF.LFStruct.S599.{u0} (α0 : Type u0) where
  m_exercise : α0

/-- Daml-LF struct <m_signatory> -/
structure DamlLF.LFStruct.S600.{u0} (α0 : Type u0) where
  m_signatory : α0

/-- Daml-LF struct <m_$u002f, s_1> -/
structure DamlLF.LFStruct.S601.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u002f» : α0
  s_1 : α1

/-- Daml-LF struct <m__toInterface> -/
structure DamlLF.LFStruct.S602.{u0} (α0 : Type u0) where
  m__toInterface : α0

/-- Daml-LF struct <s_1> -/
structure DamlLF.LFStruct.S603.{u0} (α0 : Type u0) where
  s_1 : α0

/-- Daml-LF struct <m_getField> -/
structure DamlLF.LFStruct.S604.{u0} (α0 : Type u0) where
  m_getField : α0

/-- Daml-LF struct <m_archive> -/
structure DamlLF.LFStruct.S605.{u0} (α0 : Type u0) where
  m_archive : α0

/-- Daml-LF struct <m_ensure> -/
structure DamlLF.LFStruct.S606.{u0} (α0 : Type u0) where
  m_ensure : α0

/-- Daml-LF struct <m_fetch> -/
structure DamlLF.LFStruct.S607.{u0} (α0 : Type u0) where
  m_fetch : α0

/-- Daml-LF struct <m__fromAnyChoice> -/
structure DamlLF.LFStruct.S608.{u0} (α0 : Type u0) where
  m__fromAnyChoice : α0

/-- Daml-LF struct <m__fromAnyTemplate> -/
structure DamlLF.LFStruct.S609.{u0} (α0 : Type u0) where
  m__fromAnyTemplate : α0

/-- Daml-LF struct <m__isInterfaceType> -/
structure DamlLF.LFStruct.S610.{u0} (α0 : Type u0) where
  m__isInterfaceType : α0

/-- Daml-LF struct <m_observer> -/
structure DamlLF.LFStruct.S611.{u0} (α0 : Type u0) where
  m_observer : α0

/-- Daml-LF struct <m__templateTypeRep> -/
structure DamlLF.LFStruct.S612.{u0} (α0 : Type u0) where
  m__templateTypeRep : α0

/-- Daml-LF struct <m__toAnyChoice> -/
structure DamlLF.LFStruct.S613.{u0} (α0 : Type u0) where
  m__toAnyChoice : α0

/-- Daml-LF struct <m__toAnyTemplate> -/
structure DamlLF.LFStruct.S614.{u0} (α0 : Type u0) where
  m__toAnyTemplate : α0

/-- Daml-LF struct <m_setField> -/
structure DamlLF.LFStruct.S615.{u0} (α0 : Type u0) where
  m_setField : α0

/-- Daml-LF struct <m_ip> -/
structure DamlLF.LFStruct.S616.{u0} (α0 : Type u0) where
  m_ip : α0

/-- Daml-LF enum DA.Date.Types:Month -/
inductive LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month : Type where
  | Jan
  | Feb
  | Mar
  | Apr
  | May
  | Jun
  | Jul
  | Aug
  | Sep
  | Oct
  | Nov
  | Dec


/-- Daml-LF record DA.Exception.AssertionFailed:AssertionFailed -/
structure LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed where
  mk ::
  message : String


/-- Daml-LF record DA.Exception.GeneralError:GeneralError -/
structure LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError where
  mk ::
  message : String


/-- Daml-LF record DA.Exception.PreconditionFailed:PreconditionFailed -/
structure LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed where
  mk ::
  message : String


/-- Daml-LF synonym GHC.Classes:Eq -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (a : Type) :=
  (DamlLF.LFStruct.S4 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))))

/-- Daml-LF enum GHC.Types:Ordering -/
inductive LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering : Type where
  | LT
  | EQ
  | GT


/-- Daml-LF synonym GHC.Classes:Ord -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord (a : Type) :=
  (DamlLF.LFStruct.S3 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)))

/-- Daml-LF synonym GHC.Num:Additive -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Num.Additive (a : Type) :=
  (DamlLF.LFStruct.S6 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M a) (Unit → DamlLF.M (a → DamlLF.M a)))

/-- Daml-LF synonym GHC.Num:Multiplicative -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Num.Multiplicative (a : Type) :=
  (DamlLF.LFStruct.S5 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (Int → DamlLF.M a))) (Unit → DamlLF.M a))

/-- Daml-LF synonym DA.Internal.Prelude:Semigroup -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Semigroup (a : Type) :=
  (DamlLF.LFStruct.S2 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))))

/-- Daml-LF synonym DA.Internal.Prelude:Monoid -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Monoid (a : Type) :=
  (DamlLF.LFStruct.S1 (Unit → DamlLF.M ((List a) → DamlLF.M a)) (Unit → DamlLF.M a) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Semigroup a)))

/-- Daml-LF synonym DA.Foldable:Foldable -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Foldable.Foldable (t : (Type → Type)) :=
  (DamlLF.LFStruct.S592 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((t a) → DamlLF.M Bool))))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Monoid m) → DamlLF.M ((t m) → DamlLF.M m)))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Monoid m) → DamlLF.M ((a → DamlLF.M m) → DamlLF.M ((t a) → DamlLF.M m)))))) (Unit → DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((b → DamlLF.M (a → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Int))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Bool))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Num.Multiplicative a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Num.Additive a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M (List a)))))

/-- Daml-LF synonym GHC.Base:Functor -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (f : (Type → Type)) :=
  (DamlLF.LFStruct.S595 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b)))))))

/-- Daml-LF synonym DA.Internal.Prelude:Applicative -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative (f : (Type → Type)) :=
  (DamlLF.LFStruct.S591 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f (a → DamlLF.M b)) → DamlLF.M ((f a) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c)))))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (f a)))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f)))

/-- Daml-LF synonym DA.Internal.Prelude:Action -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action (m : (Type → Type)) :=
  (DamlLF.LFStruct.S590 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((m a) → DamlLF.M ((a → DamlLF.M (m b)) → DamlLF.M (m b)))))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative m)))

/-- Daml-LF synonym DA.Internal.Assert:CanAssert -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert (m : (Type → Type)) :=
  (DamlLF.LFStruct.S593 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (m t)))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action m)))

/-- Daml-LF synonym DA.Internal.Desugar:HasIsInterfaceType -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType (t : Type) :=
  (DamlLF.LFStruct.S610 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M Bool))))

/-- Daml-LF variant DA.Internal.Erased:Erased -/
inductive LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased : Type where


/-- Daml-LF synonym DA.Internal.Exception:HasFromAnyException -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException (e : Type) :=
  (DamlLF.LFStruct.S11 (Unit → DamlLF.M (DamlLF.AnyException → DamlLF.M (Option e))))

/-- Daml-LF synonym DA.Internal.Exception:HasMessage -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage (e : Type) :=
  (DamlLF.LFStruct.S9 (Unit → DamlLF.M (e → DamlLF.M String)))

/-- Daml-LF synonym DA.Internal.Exception:HasThrow -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow (e : Type) :=
  (DamlLF.LFStruct.S8 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (e → DamlLF.M t))))

/-- Daml-LF synonym DA.Internal.Exception:HasToAnyException -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException (e : Type) :=
  (DamlLF.LFStruct.S10 (Unit → DamlLF.M (e → DamlLF.M DamlLF.AnyException)))

/-- Daml-LF synonym DA.Internal.Interface:HasInterfaceView -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView (i : Type) (v : Type) :=
  (DamlLF.LFStruct.S594 (Unit → DamlLF.M (i → DamlLF.M v)))

/-- Daml-LF synonym DA.Internal.Interface:HasInterfaceView -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView (i : Type) (v : Type) :=
  (DamlLF.LFStruct.S594 (Unit → DamlLF.M (i → DamlLF.M v)))

/-- Daml-LF synonym DA.Internal.Interface:HasToInterface -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface (t : Type) (i : Type) :=
  (DamlLF.LFStruct.S602 (Unit → DamlLF.M (t → DamlLF.M i)))

/-- Daml-LF variant DA.Internal.PromotedText:PromotedText -/
inductive LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (t : Type) : Type where


/-- Daml-LF synonym DA.Internal.Record:GetField -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (x : Type) (r : Type) (a : Type) :=
  (DamlLF.LFStruct.S604 (Unit → DamlLF.M (r → DamlLF.M a)))

/-- Daml-LF synonym DA.Internal.Record:SetField -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (x : Type) (r : Type) (a : Type) :=
  (DamlLF.LFStruct.S615 (Unit → DamlLF.M (a → DamlLF.M (r → DamlLF.M r))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasArchive -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive (t : Type) :=
  (DamlLF.LFStruct.S605 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update Unit))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasCreate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate (t : Type) :=
  (DamlLF.LFStruct.S598 (Unit → DamlLF.M (t → DamlLF.M (DamlLF.Update (DamlLF.ContractId t)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasEnsure -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure (t : Type) :=
  (DamlLF.LFStruct.S606 (Unit → DamlLF.M (t → DamlLF.M Bool)))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasExercise -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S599 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (c → DamlLF.M (DamlLF.Update r)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFetch -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch (t : Type) :=
  (DamlLF.LFStruct.S607 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFromAnyChoice -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S608 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option c))))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFromAnyTemplate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate (t : Type) :=
  (DamlLF.LFStruct.S609 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasObserver -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver (t : Type) :=
  (DamlLF.LFStruct.S611 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasSignatory -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory (t : Type) :=
  (DamlLF.LFStruct.S600 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasSignatory -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory (t : Type) :=
  (DamlLF.LFStruct.S600 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasTemplateTypeRep -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep (t : Type) :=
  (DamlLF.LFStruct.S612 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M DamlLF.TypeRep))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasToAnyChoice -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S613 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M (c → DamlLF.M DamlLF.AnyValue)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasToAnyTemplate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate (t : Type) :=
  (DamlLF.LFStruct.S614 (Unit → DamlLF.M (t → DamlLF.M DamlLF.AnyValue)))

/-- Daml-LF synonym DA.Internal.Template.Functions:IsParties -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties (a : Type) :=
  (DamlLF.LFStruct.S597 (Unit → DamlLF.M (a → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF record DA.Internal.Template:Archive -/
structure LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive where
  mk ::


/-- Daml-LF record DA.Monoid.Types:Any -/
structure LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any where
  mk ::
  getAny : Bool


/-- Daml-LF record DA.Monoid.Types:Endo -/
structure LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo (a : Type) where
  mk ::
  appEndo : (a → DamlLF.M a)


/-- Daml-LF record DA.Set.Types:Set -/
structure LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set (k : Type) where
  mk ::
  map : (DamlLF.GenMap k Unit)


/-- Daml-LF record DA.Time.Types:RelTime -/
structure LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime where
  mk ::
  microseconds : Int


/-- Daml-LF variant DA.Types:Either -/
inductive LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either (a : Type) (b : Type) : Type where
  | Left (argument : a)
  | Right (argument : b)


/-- Daml-LF record DA.Types:Tuple2 -/
structure LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (t1 : Type) (t2 : Type) where
  mk ::
  _1 : t1
  _2 : t2


/-- Daml-LF record DA.Types:Tuple3 -/
structure LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3 (t1 : Type) (t2 : Type) (t3 : Type) where
  mk ::
  _1 : t1
  _2 : t2
  _3 : t3


/-- Daml-LF record DA.Types:Tuple4 -/
structure LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 (t1 : Type) (t2 : Type) (t3 : Type) (t4 : Type) where
  mk ::
  _1 : t1
  _2 : t2
  _3 : t3
  _4 : t4


/-- Daml-LF synonym GHC.Classes:Eq -/
abbrev LF_daml_prim_0_0_0_54f85ebf.GHC.Classes.Eq (a : Type) :=
  (DamlLF.LFStruct.S4 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))))

/-- Daml-LF synonym GHC.Classes:IP -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.IP (x : Type) (a : Type) :=
  (DamlLF.LFStruct.S616 (Unit → DamlLF.M a))

/-- Daml-LF synonym GHC.Classes:NumericScale -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.NumericScale (n : Nat) :=
  (DamlLF.LFStruct.S596 (Unit → DamlLF.M (DamlLF.Numeric n)) (Unit → DamlLF.M Int) (Unit → DamlLF.M Unit))

/-- Daml-LF synonym GHC.Num:Divisible -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Num.Divisible (a : Type) :=
  (DamlLF.LFStruct.S601 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Num.Multiplicative a)))

/-- Daml-LF enum GHC.Prim:Void$u0023 -/
inductive LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» : Type where
  | «Void$u0023»


/-- Daml-LF synonym GHC.Show:Show -/
abbrev LF_daml_prim_0_0_0_54f85ebf.GHC.Show.Show (a : Type) :=
  (DamlLF.LFStruct.S13 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF synonym GHC.Show:Show -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (a : Type) :=
  (DamlLF.LFStruct.S13 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF record GHC.Stack.Types:SrcLoc -/
structure LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc where
  mk ::
  srcLocPackage : String
  srcLocModule : String
  srcLocFile : String
  srcLocStartLine : Int
  srcLocStartCol : Int
  srcLocEndLine : Int
  srcLocEndCol : Int


mutual
/-- Daml-LF variant GHC.Stack.Types:CallStack -/
inductive LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.CallStack : Type where
  | EmptyCallStack (argument : Unit)
  | PushCallStack (argument : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3 String LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.CallStack))
  | FreezeCallStack (argument : LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.CallStack)

end

/-- Daml-LF interface Splice.Api.Token.AllocationV1:Allocation -/
abbrev LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.MetadataV1:Metadata -/
structure LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata where
  mk ::
  values : (DamlLF.TextMap String)


/-- Daml-LF interface Splice.Api.Token.MetadataV1:AnyContract -/
abbrev LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.AllocationV1:Reference -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference where
  mk ::
  id : String
  cid : (Option (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract))


/-- Daml-LF record Splice.Api.Token.AllocationV1:SettlementInfo -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo where
  mk ::
  executor : DamlLF.Party
  settlementRef : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference
  requestedAt : DamlLF.Timestamp
  allocateBefore : DamlLF.Timestamp
  settleBefore : DamlLF.Timestamp
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.HoldingV1:InstrumentId -/
structure LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId where
  mk ::
  admin : DamlLF.Party
  id : String


/-- Daml-LF record Splice.Api.Token.AllocationV1:TransferLeg -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg where
  mk ::
  sender : DamlLF.Party
  receiver : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationV1:AllocationSpecification -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification where
  mk ::
  settlement : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo
  transferLegId : String
  transferLeg : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg


/-- Daml-LF interface Splice.Api.Token.HoldingV1:Holding -/
abbrev LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.AllocationV1:AllocationView -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView where
  mk ::
  allocation : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification
  holdingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


mutual
/-- Daml-LF variant Splice.Api.Token.MetadataV1:AnyValue -/
inductive LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue : Type where
  | AV_Text (argument : String)
  | AV_Int (argument : Int)
  | AV_Decimal (argument : (DamlLF.Numeric 10))
  | AV_Bool (argument : Bool)
  | AV_Date (argument : DamlLF.Date)
  | AV_Time (argument : DamlLF.Timestamp)
  | AV_RelTime (argument : LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime)
  | AV_Party (argument : DamlLF.Party)
  | AV_ContractId (argument : (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract))
  | AV_List (argument : (List LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue))
  | AV_Map (argument : (DamlLF.TextMap LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue))

end

/-- Daml-LF record Splice.Api.Token.MetadataV1:ChoiceContext -/
structure LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext where
  mk ::
  values : (DamlLF.TextMap LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue)


/-- Daml-LF record Splice.Api.Token.MetadataV1:ExtraArgs -/
structure LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs where
  mk ::
  context : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_Cancel -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_CancelResult -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult where
  mk ::
  senderHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_ExecuteTransfer -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_ExecuteTransferResult -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult where
  mk ::
  senderHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  receiverHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_Withdraw -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationV1:Allocation_WithdrawResult -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult where
  mk ::
  senderHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.HoldingV1:Lock -/
structure LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock where
  mk ::
  holders : (List DamlLF.Party)
  expiresAt : (Option DamlLF.Timestamp)
  expiresAfter : (Option LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime)
  context : (Option String)


/-- Daml-LF record Splice.Api.Token.HoldingV1:HoldingView -/
structure LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView where
  mk ::
  owner : DamlLF.Party
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  amount : (DamlLF.Numeric 10)
  lock : (Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock)
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.MetadataV1:AnyContractView -/
structure LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView where
  mk ::


/-- Daml-LF variant Wormhole.Core.Bytes:DigestNibblePrefix -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix : Type where
  | DigestNibblePrefix (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:DigestNibbleSuffix -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix : Type where
  | DigestNibbleSuffix (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:DomainTag -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag : Type where
  | DomainTag (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:EcdsaSignatureR -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR : Type where
  | EcdsaSignatureR (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:EcdsaSignatureS -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS : Type where
  | EcdsaSignatureS (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:EmitterAddress -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress : Type where
  | EmitterAddress (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:EncodedVaa -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa : Type where
  | EncodedVaa (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:GuardianAddress -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress : Type where
  | GuardianAddress (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:GuardianPublicKey -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey : Type where
  | GuardianPublicKey (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:HexBytes -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes : Type where
  | HexBytes (argument : String)


/-- Daml-LF synonym Wormhole.Core.Bytes:HexEncodedValue -/
abbrev LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue (a : Type) :=
  (DamlLF.LFStruct.S258 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a))))

/-- Daml-LF synonym Wormhole.Core.Bytes:HexEncodedBytes -/
abbrev LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedBytes (a : Type) :=
  (DamlLF.LFStruct.S603 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue a)))

/-- Daml-LF variant Wormhole.Core.Bytes:LenPrefixed -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed : Type where
  | LenPrefixed (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes)


/-- Daml-LF variant Wormhole.Core.Bytes:MessagePayload -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload : Type where
  | MessagePayload (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:OwnerText -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText : Type where
  | OwnerText (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:RegistrarText -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText : Type where
  | RegistrarText (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:RegistryId -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId : Type where
  | RegistryId (argument : Int)


/-- Daml-LF variant Wormhole.Core.Bytes:UniversalAddress -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress : Type where
  | UniversalAddress (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:VaaDigest -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest : Type where
  | VaaDigest (argument : String)


/-- Daml-LF variant Wormhole.Core.Bytes:VaaSequence -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence : Type where
  | VaaSequence (argument : String)


/-- Daml-LF record Wormhole.Core.Fees:ExecuteFeeAllocation -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation where
  mk ::


/-- Daml-LF record Wormhole.Core.Fees:FeeChargeParties -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties where
  mk ::
  guardianGovernance : DamlLF.Party
  feeRecipient : DamlLF.Party
  payer : DamlLF.Party


/-- Daml-LF record Wormhole.Core.Fees:FeeChargeAuthorityScope -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope where
  mk ::
  feeChargeParties : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties
  allocationCid : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Core.Governance:GovernanceAction.ContractUpgrade -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade where
  mk ::
  chain : Int
  newContract : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress


/-- Daml-LF record Wormhole.Core.Governance:GovernanceAction.GuardianSetUpgrade -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade where
  mk ::
  chain : Int
  newIndex : Int
  newKeys : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)


/-- Daml-LF record Wormhole.Core.Governance:GovernanceAction.SetMessageFee -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee where
  mk ::
  chain : Int
  fee : Int


/-- Daml-LF record Wormhole.Core.Governance:GovernanceAction.TransferFees -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees where
  mk ::
  chain : Int
  amount : Int
  recipient : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress


/-- Daml-LF variant Wormhole.Core.Governance:GovernanceAction -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction : Type where
  | «ContractUpgrade'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade)
  | «GuardianSetUpgrade'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade)
  | «SetMessageFee'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee)
  | «TransferFees'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees)


/-- Daml-LF record Wormhole.Core.GuardianSet:GuardianSetMember -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember where
  mk ::
  address : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress
  publicKey : (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)


/-- Daml-LF record Wormhole.Core.GuardianSet:GuardianSet -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet where
  mk ::
  members : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember)
  expirationTime : (Option DamlLF.Timestamp)


/-- Daml-LF record Wormhole.Core.Replay:ConsumeDigest -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest where
  mk ::
  digest : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest


/-- Daml-LF record Wormhole.Core.Replay:ConsumeGuardianGovernanceDigest -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest where
  mk ::
  digest : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest


/-- Daml-LF record Wormhole.Core.Replay:GuardianGovernanceReplayNode -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode where
  mk ::
  guardianGovernance : DamlLF.Party
  «namespace» : String
  «prefix» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix
  consumed : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)


/-- Daml-LF record Wormhole.Core.Replay:ReplayNode -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode where
  mk ::
  consumer : DamlLF.Party
  guardianGovernance : DamlLF.Party
  «namespace» : String
  «prefix» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix
  consumed : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)


/-- Daml-LF record Wormhole.Core.Replay:TrieNodeContent -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent where
  mk ::
  «prefix» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix
  consumed : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)


/-- Daml-LF record Wormhole.Core.Replay:TrieConsumeResult.TrieNodeGrows -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows where
  mk ::
  grownNode : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent


/-- Daml-LF record Wormhole.Core.Replay:TrieConsumeResult.TrieNodeSplits -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits where
  mk ::
  childNodes : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent)
  coveringChildPrefix : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix


/-- Daml-LF variant Wormhole.Core.Replay:TrieConsumeResult -/
inductive LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult : Type where
  | «TrieNodeGrows'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows)
  | «TrieNodeSplits'» (argument : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits)


/-- Daml-LF record Wormhole.Core.Setup:GenesisGuardian -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian where
  mk ::
  address : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress
  publicKey : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey


/-- Daml-LF record Wormhole.Core.Setup:GenesisGuardianSet -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet where
  mk ::
  guardianSetIndex : Int
  guardians : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian)


/-- Daml-LF record Wormhole.Core.Setup:RegistryParties -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties where
  mk ::
  guardianGovernance : DamlLF.Party
  onboardingFeeAdmin : DamlLF.Party


/-- Daml-LF record Wormhole.Core.State:AttachGuardianPublicKeys -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys where
  mk ::
  submitter : DamlLF.Party
  targetGuardianSetIndex : Int
  guardianPublicKeys : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)


/-- Daml-LF record Wormhole.Core.State:ChargeFee -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee where
  mk ::
  payer : DamlLF.Party
  fee : Int
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Core.State:ChargeMessageFee -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee where
  mk ::
  payer : DamlLF.Party
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Core.State:CoreState -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState where
  mk ::
  guardianGovernance : DamlLF.Party
  chainId : Int
  governanceChainId : Int
  governanceContract : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress
  guardianSetIndex : Int
  guardianSets : (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)
  messageFee : Int
  messageFeeGovernanceTimestampSeconds : (Option Int)
  feeInstrument : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  feeRecipient : DamlLF.Party
  genesisGuardianSetIndex : Int


/-- Daml-LF record Wormhole.Core.State:ClaimGuardianGovernanceReplayRoot -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot where
  mk ::
  «namespace» : String
  payer : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  feeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  expectedGuardianGovernance : DamlLF.Party
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:ClaimReplayRoot -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot where
  mk ::
  consumer : DamlLF.Party
  «namespace» : String
  payer : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  feeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  expectedGuardianGovernance : DamlLF.Party
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:Emitter -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter where
  mk ::
  guardianGovernance : DamlLF.Party
  owner : DamlLF.Party
  emitterId : Int
  emitterAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress
  sequence : Int


/-- Daml-LF record Wormhole.Core.State:EmitterRegistry -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry where
  mk ::
  guardianGovernance : DamlLF.Party
  onboardingFeeAdmin : DamlLF.Party
  registrationFee : Int
  nextId : Int


/-- Daml-LF record Wormhole.Core.State:FeeWithdrawalAuthorization -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization where
  mk ::
  guardianGovernance : DamlLF.Party
  amount : Int
  recipient : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  vaaHash : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest


/-- Daml-LF record Wormhole.Core.State:GetGuardianGovernance -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance where
  mk ::
  reader : DamlLF.Party


/-- Daml-LF record Wormhole.Core.State:GovernanceOutcome -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome where
  mk ::
  successor : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState
  feeWithdrawal : (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)
  vaaDigest : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest


/-- Daml-LF record Wormhole.Core.State:GovernanceSubmission -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission where
  mk ::
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  recordingNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:ParseAndVerifyVAA -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA where
  mk ::
  verifier : DamlLF.Party
  encodedVAA : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa


/-- Daml-LF record Wormhole.Core.State:PublishMessage -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage where
  mk ::
  nonce : Int
  payload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload
  consistencyLevel : Int
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  payer : DamlLF.Party
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Core.State:RegenesisGuardianSets -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets where
  mk ::
  guardianSetIndex : Int
  guardianSets : (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)


/-- Daml-LF record Wormhole.Core.State:RegisterEmitter -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter where
  mk ::
  requester : DamlLF.Party
  payer : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  feeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  expectedGuardianGovernance : DamlLF.Party


/-- Daml-LF record Wormhole.Core.State:ReplaceEmitterRegistryFeeAdmin -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin where
  mk ::
  newOnboardingFeeAdmin : DamlLF.Party


/-- Daml-LF record Wormhole.Core.State:ReplaceReplayRootRegistryFeeAdmin -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin where
  mk ::
  newOnboardingFeeAdmin : DamlLF.Party


/-- Daml-LF record Wormhole.Core.State:ReplayRootClaim -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim where
  mk ::
  consumer : DamlLF.Party
  «namespace» : String
  payer : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  feeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  expectedGuardianGovernance : DamlLF.Party
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:ReplayRootRegistry -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry where
  mk ::
  guardianGovernance : DamlLF.Party
  onboardingFeeAdmin : DamlLF.Party
  claimFee : Int


/-- Daml-LF record Wormhole.Core.State:RetireEmitter -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter where
  mk ::
  emitterAddressToRetire : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress


/-- Daml-LF record Wormhole.Core.State:SetClaimFee -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee where
  mk ::
  newClaimFee : Int


/-- Daml-LF record Wormhole.Core.State:SetRegistrationFee -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee where
  mk ::
  newRegistrationFee : Int


/-- Daml-LF record Wormhole.Core.State:SubmitGovernanceVAA -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA where
  mk ::
  submitter : DamlLF.Party
  encodedVAA : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  governanceReplayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:VerifyAndConsumeGuardianGovernanceVAA -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA where
  mk ::
  encodedVAA : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  «namespace» : String
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)


/-- Daml-LF record Wormhole.Core.State:VerifyAndConsumeVAA -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA where
  mk ::
  encodedVAA : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  consumer : DamlLF.Party
  «namespace» : String
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)


/-- Daml-LF record Wormhole.Core.State:WormholeMessage -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage where
  mk ::
  registrar : DamlLF.Party
  owner : DamlLF.Party
  emitterId : Int
  sequence : Int
  nonce : Int
  consistencyLevel : Int
  payload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload


/-- Daml-LF record Wormhole.Core.VAA:Signature -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature where
  mk ::
  guardianIndex : Int
  r : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR
  s : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS
  v : Int


/-- Daml-LF record Wormhole.Core.VAA:VAA -/
structure LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA where
  mk ::
  version : Int
  guardianSetIndex : Int
  signatures : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)
  timestamp : Int
  nonce : Int
  emitterChain : Int
  emitterAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress
  sequence : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence
  consistencyLevel : Int
  payload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload
  body : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes
  hash : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest


instance : DamlLF.DamlType LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month where
  typeRep := DamlLF.TypeRep.con "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month) => match value with | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jan => (0 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Feb => (1 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Mar => (2 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Apr => (3 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.May => (4 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jun => (5 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jul => (6 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Aug => (7 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Sep => (8 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Oct => (9 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Nov => (10 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Dec => (11 : Nat)) left) ((fun (value : LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month) => match value with | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jan => (0 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Feb => (1 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Mar => (2 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Apr => (3 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.May => (4 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jun => (5 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jul => (6 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Aug => (7 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Sep => (8 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Oct => (9 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Nov => (10 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Dec => (11 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" ((fun (value : LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month) => match value with | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jan => (0 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Feb => (1 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Mar => (2 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Apr => (3 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.May => (4 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jun => (5 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jul => (6 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Aug => (7 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Sep => (8 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Oct => (9 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Nov => (10 : Nat) | LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Dec => (11 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 0 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jan
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 1 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Feb
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 2 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Mar
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 3 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Apr
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 4 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.May
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 5 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jun
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 6 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Jul
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 7 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Aug
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 8 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Sep
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 9 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Oct
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 10 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Nov
    | DamlLF.Value.enum "daml-stdlib-DA-Date-Types:DA.Date.Types:Month" 11 => some LF_daml_stdlib_DA_Date_Types_1_0_0_fa79192f.DA.Date.Types.Month.Dec
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message left) (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => some (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Exception-GeneralError:DA.Exception.GeneralError:GeneralError" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.message left) (LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.message right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.message value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Exception-GeneralError:DA.Exception.GeneralError:GeneralError" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Exception-GeneralError:DA.Exception.GeneralError:GeneralError" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => some (LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Exception-PreconditionFailed:DA.Exception.PreconditionFailed:PreconditionFailed" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.message left) (LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.message right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.message value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Exception-PreconditionFailed:DA.Exception.PreconditionFailed:PreconditionFailed" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Exception-PreconditionFailed:DA.Exception.PreconditionFailed:PreconditionFailed" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => some (LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering where
  typeRep := DamlLF.TypeRep.con "daml-prim-GHC-Types:GHC.Types:Ordering" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) => match value with | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT => (0 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ => (1 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT => (2 : Nat)) left) ((fun (value : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) => match value with | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT => (0 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ => (1 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT => (2 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "daml-prim-GHC-Types:GHC.Types:Ordering" ((fun (value : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) => match value with | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT => (0 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ => (1 : Nat) | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT => (2 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "daml-prim-GHC-Types:GHC.Types:Ordering" 0 => some LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT
    | DamlLF.Value.enum "daml-prim-GHC-Types:GHC.Types:Ordering" 1 => some LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ
    | DamlLF.Value.enum "daml-prim-GHC-Types:GHC.Types:Ordering" 2 => some LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Internal-Erased:DA.Internal.Erased:Erased" []
  compareValues left _ := nomatch left
  toValue value := nomatch value
  fromValue _ := none

instance {t : Type} [DamlLF.DamlType t] : DamlLF.DamlType (LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText t) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Internal-PromotedText:DA.Internal.PromotedText:PromotedText" [DamlLF.typeRepOf t]
  compareValues left _ := nomatch left
  toValue value := nomatch value
  fromValue _ := none

instance : DamlLF.DamlType LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive where
  typeRep := DamlLF.TypeRep.con "ghc-stdlib-DA-Internal-Template:DA.Internal.Template:Archive" []
  compareValues left right := DamlLF.pureM Ordering.eq
  toValue value := DamlLF.pureM (DamlLF.Value.record "ghc-stdlib-DA-Internal-Template:DA.Internal.Template:Archive" [])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ghc-stdlib-DA-Internal-Template:DA.Internal.Template:Archive" [] => some (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive.mk)
    | _ => none

instance : DamlLF.DamlType LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any where
  typeRep := DamlLF.TypeRep.con "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Any" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any.getAny left) (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any.getAny right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any.getAny value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Any" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Any" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option Bool).bind fun decoded0 => some (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Any.mk decoded0)
    | _ => none

instance {a : Type} [DamlLF.DamlType a] : DamlLF.DamlType (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo a) where
  typeRep := DamlLF.TypeRep.con "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Endo" [DamlLF.typeRepOf a]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo.appEndo left) (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo.appEndo right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo.appEndo value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Endo" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-stdlib-DA-Monoid-Types:DA.Monoid.Types:Endo" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (a → DamlLF.M a)).bind fun decoded0 => some (LF_daml_stdlib_DA_Monoid_Types_1_0_0_52854220.DA.Monoid.Types.Endo.mk decoded0)
    | _ => none

instance {k : Type} [DamlLF.DamlType k] : DamlLF.DamlType (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) where
  typeRep := DamlLF.TypeRep.con "daml-stdlib-DA-Set-Types:DA.Set.Types:Set" [DamlLF.typeRepOf k]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set.map left) (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set.map right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set.map value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-stdlib-DA-Set-Types:DA.Set.Types:Set" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-stdlib-DA-Set-Types:DA.Set.Types:Set" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.GenMap k Unit)).bind fun decoded0 => some (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime where
  typeRep := DamlLF.TypeRep.con "daml-stdlib-DA-Time-Types:DA.Time.Types:RelTime" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime.microseconds left) (LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime.microseconds right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime.microseconds value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "daml-stdlib-DA-Time-Types:DA.Time.Types:RelTime" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-stdlib-DA-Time-Types:DA.Time.Types:RelTime" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => some (LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime.mk decoded0)
    | _ => none

instance {a : Type} [DamlLF.DamlType a] {b : Type} [DamlLF.DamlType b] : DamlLF.DamlType (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Types:DA.Types:Either" [DamlLF.typeRepOf a, DamlLF.typeRepOf b]
  compareValues left right := match left, right with
    | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left leftArgument, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right leftArgument, LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) => match value with | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left _ => (0 : Nat) | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right _ => (1 : Nat)) left) ((fun (value : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) => match value with | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left _ => (0 : Nat) | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right _ => (1 : Nat)) right))
  toValue value := match value with
    | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "daml-prim-DA-Types:DA.Types:Either" 0 encoded)
    | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "daml-prim-DA-Types:DA.Types:Either" 1 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "daml-prim-DA-Types:DA.Types:Either" 0 argument => (DamlLF.DamlType.fromValue argument : Option a).map LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left
    | DamlLF.Value.variant "daml-prim-DA-Types:DA.Types:Either" 1 argument => (DamlLF.DamlType.fromValue argument : Option b).map LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right
    | _ => none

instance {t1 : Type} [DamlLF.DamlType t1] {t2 : Type} [DamlLF.DamlType t2] : DamlLF.DamlType (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 t1 t2) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Types:DA.Types:Tuple2" [DamlLF.typeRepOf t1, DamlLF.typeRepOf t2]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple2" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple2" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option t1).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option t2).bind fun decoded1 => some (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk decoded0 decoded1)
    | _ => none

instance {t1 : Type} [DamlLF.DamlType t1] {t2 : Type} [DamlLF.DamlType t2] {t3 : Type} [DamlLF.DamlType t3] : DamlLF.DamlType (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3 t1 t2 t3) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Types:DA.Types:Tuple3" [DamlLF.typeRepOf t1, DamlLF.typeRepOf t2, DamlLF.typeRepOf t3]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._1 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._1 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._2 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._2 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._3 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._3 right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._1 value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._2 value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3._3 value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple3" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple3" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option t1).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option t2).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option t3).bind fun decoded2 => some (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3.mk decoded0 decoded1 decoded2)
    | _ => none

instance {t1 : Type} [DamlLF.DamlType t1] {t2 : Type} [DamlLF.DamlType t2] {t3 : Type} [DamlLF.DamlType t3] {t4 : Type} [DamlLF.DamlType t4] : DamlLF.DamlType (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 t1 t2 t3 t4) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Types:DA.Types:Tuple4" [DamlLF.typeRepOf t1, DamlLF.typeRepOf t2, DamlLF.typeRepOf t3, DamlLF.typeRepOf t4]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._1 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._1 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._2 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._2 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._3 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._3 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._4 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._4 right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._1 value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._2 value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._3 value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._4 value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple4" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple4" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option t1).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option t2).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option t3).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option t4).bind fun decoded3 => some (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» where
  typeRep := DamlLF.TypeRep.con "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) left) ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" 0 => some LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023»
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc where
  typeRep := DamlLF.TypeRep.con "daml-prim-GHC-Stack-Types:GHC.Stack.Types:SrcLoc" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocPackage left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocPackage right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocModule left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocModule right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocFile left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocFile right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartLine left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartLine right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartCol left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartCol right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndLine left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndLine right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndCol left) (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndCol right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocPackage value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocModule value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocFile value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartLine value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocStartCol value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndLine value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.srcLocEndCol value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "daml-prim-GHC-Stack-Types:GHC.Stack.Types:SrcLoc" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-GHC-Stack-Types:GHC.Stack.Types:SrcLoc" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option String).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => some (LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.SrcLoc.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance  : DamlLF.DamlType LF_daml_prim_GHC_Stack_Types_1_0_0_13de6dd6.GHC.Stack.Types.CallStack where
  typeRep := DamlLF.TypeRep.con "daml-prim-GHC-Stack-Types:GHC.Stack.Types:CallStack" []
  compareValues _ _ := DamlLF.notComparable "daml-prim-GHC-Stack-Types:GHC.Stack.Types:CallStack"
  toValue _ := DamlLF.notSerializable "daml-prim-GHC-Stack-Types:GHC.Stack.Types:CallStack"
  fromValue _ := none

instance : DamlLF.DamlType LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata where
  typeRep := DamlLF.TypeRep.con "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:Metadata" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata.values left) (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata.values right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata.values value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:Metadata" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:Metadata" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.TextMap String)).bind fun decoded0 => some (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Reference" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.id left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.id right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.cid left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.cid right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.id value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.cid value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Reference" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Reference" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract))).bind fun decoded1 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:SettlementInfo" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.executor left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settlementRef left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settlementRef right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.requestedAt left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.requestedAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.allocateBefore left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.allocateBefore right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settleBefore left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settleBefore right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settlementRef value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.requestedAt value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.allocateBefore value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.settleBefore value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.«meta» value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:SettlementInfo" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:SettlementInfo" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Reference).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Timestamp).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option DamlLF.Timestamp).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Timestamp).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded5 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId where
  typeRep := DamlLF.TypeRep.con "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:InstrumentId" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.admin left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.id left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.id right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.id value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:InstrumentId" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:InstrumentId" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => some (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:TransferLeg" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.receiver left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.receiver right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.amount left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.instrumentId left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.receiver value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.instrumentId value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.«meta» value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:TransferLeg" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:TransferLeg" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded4 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationSpecification" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.settlement left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.settlement right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLegId left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLegId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.settlement value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLegId value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationSpecification" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationSpecification" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg).bind fun decoded2 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded2 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.mk decoded0 decoded1 decoded2)
    | _ => none

instance  : DamlLF.DamlType LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue where
  typeRep := DamlLF.TypeRep.con "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyValue" []
  compareValues _ _ := DamlLF.notComparable "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyValue"
  toValue _ := DamlLF.notSerializable "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyValue"
  fromValue _ := none

instance : DamlLF.DamlType LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext where
  typeRep := DamlLF.TypeRep.con "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ChoiceContext" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext.values left) (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext.values right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext.values value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ChoiceContext" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ChoiceContext" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.TextMap LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyValue)).bind fun decoded0 => some (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs where
  typeRep := DamlLF.TypeRep.con "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ExtraArgs" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.context left) (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.context right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.«meta» left) (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.context value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ExtraArgs" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:ExtraArgs" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Cancel" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel.extraArgs left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Cancel" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Cancel" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_CancelResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.senderHoldingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.senderHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.senderHoldingCids value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_CancelResult" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_CancelResult" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer.extraArgs left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransfer" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransfer" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransferResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.senderHoldingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.senderHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.receiverHoldingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.receiverHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.senderHoldingCids value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.receiverHoldingCids value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.«meta» value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransferResult" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_ExecuteTransferResult" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded2 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Withdraw" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw.extraArgs left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Withdraw" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_Withdraw" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_WithdrawResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.senderHoldingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.senderHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.senderHoldingCids value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_WithdrawResult" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation_WithdrawResult" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock where
  typeRep := DamlLF.TypeRep.con "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:Lock" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.holders left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.holders right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAt left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAfter left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAfter right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.context left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.context right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.holders value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAt value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.expiresAfter value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.context value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:Lock" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:Lock" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option (List DamlLF.Party)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option DamlLF.Timestamp)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (Option LF_daml_stdlib_DA_Time_Types_1_0_0_b70db836.DA.Time.Types.RelTime)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (Option String)).bind fun decoded3 => some (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:HoldingView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.owner left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.instrumentId left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.amount left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.lock left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.lock right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.«meta» left) (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.owner value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.instrumentId value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.lock value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.«meta» value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:HoldingView" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:HoldingView" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Lock)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded4 => some (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyContractView" []
  compareValues left right := DamlLF.pureM Ordering.eq
  toValue value := DamlLF.pureM (DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyContractView" [])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyContractView" [] => some (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView.mk)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:DigestNibblePrefix" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DigestNibblePrefix" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DigestNibblePrefix" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:DigestNibbleSuffix" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DigestNibbleSuffix" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DigestNibbleSuffix" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:DomainTag" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag.DomainTag leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag.DomainTag rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag.DomainTag argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DomainTag" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:DomainTag" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DomainTag.DomainTag
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureR" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR.EcdsaSignatureR leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR.EcdsaSignatureR rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR.EcdsaSignatureR argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureR" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureR" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR.EcdsaSignatureR
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureS" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS.EcdsaSignatureS leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS.EcdsaSignatureS rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS.EcdsaSignatureS argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureS" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EcdsaSignatureS" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS.EcdsaSignatureS
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:EmitterAddress" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress.EmitterAddress leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress.EmitterAddress rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress.EmitterAddress argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EmitterAddress" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EmitterAddress" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress.EmitterAddress
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:EncodedVaa" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa.EncodedVaa leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa.EncodedVaa rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa.EncodedVaa argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EncodedVaa" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:EncodedVaa" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa.EncodedVaa
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:GuardianAddress" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress.GuardianAddress leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress.GuardianAddress rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress.GuardianAddress argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:GuardianAddress" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:GuardianAddress" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress.GuardianAddress
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:GuardianPublicKey" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey.GuardianPublicKey leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey.GuardianPublicKey rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey.GuardianPublicKey argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:GuardianPublicKey" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:GuardianPublicKey" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey.GuardianPublicKey
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:HexBytes" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes.HexBytes leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes.HexBytes rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes.HexBytes argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:HexBytes" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:HexBytes" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes.HexBytes
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:LenPrefixed" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed.LenPrefixed leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed.LenPrefixed rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed.LenPrefixed argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:LenPrefixed" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:LenPrefixed" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.LenPrefixed.LenPrefixed
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:MessagePayload" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload.MessagePayload leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload.MessagePayload rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload.MessagePayload argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:MessagePayload" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:MessagePayload" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload.MessagePayload
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:OwnerText" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText.OwnerText leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText.OwnerText rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText.OwnerText argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:OwnerText" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:OwnerText" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.OwnerText.OwnerText
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:RegistrarText" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText.RegistrarText leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText.RegistrarText rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText.RegistrarText argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:RegistrarText" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:RegistrarText" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistrarText.RegistrarText
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:RegistryId" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId.RegistryId leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId.RegistryId rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId.RegistryId argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:RegistryId" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:RegistryId" 0 argument => (DamlLF.DamlType.fromValue argument : Option Int).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.RegistryId.RegistryId
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:UniversalAddress" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress.UniversalAddress leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress.UniversalAddress rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress.UniversalAddress argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:UniversalAddress" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:UniversalAddress" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress.UniversalAddress
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:VaaDigest" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:VaaDigest" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:VaaDigest" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Bytes:VaaSequence" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence.VaaSequence leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence.VaaSequence rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence.VaaSequence argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:VaaSequence" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Bytes:VaaSequence" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence.VaaSequence
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Fees:ExecuteFeeAllocation" []
  compareValues left right := DamlLF.pureM Ordering.eq
  toValue value := DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:ExecuteFeeAllocation" [])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:ExecuteFeeAllocation" [] => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation.mk)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Fees:FeeChargeParties" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.feeRecipient left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.feeRecipient right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.payer right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.feeRecipient value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.payer value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:FeeChargeParties" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:FeeChargeParties" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Fees:FeeChargeAuthorityScope" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.feeChargeParties left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.feeChargeParties right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.allocationCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.allocationCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.extraArgs left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.feeChargeParties value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.allocationCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.extraArgs value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:FeeChargeAuthorityScope" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Fees:FeeChargeAuthorityScope" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Governance:GovernanceAction.ContractUpgrade" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.chain left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.newContract left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.newContract right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.newContract value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.ContractUpgrade" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.ContractUpgrade" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Governance:GovernanceAction.GuardianSetUpgrade" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.chain left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newKeys left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newKeys right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newIndex value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.newKeys value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.GuardianSetUpgrade" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.GuardianSetUpgrade" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress)).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Governance:GovernanceAction.SetMessageFee" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.chain left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.fee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.fee right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.fee value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.SetMessageFee" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.SetMessageFee" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Governance:GovernanceAction.TransferFees" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.chain left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.amount left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.recipient left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.recipient right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.amount value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.recipient value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.TransferFees" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Governance:GovernanceAction.TransferFees" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Governance:GovernanceAction" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction) => match value with | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'» _ => (0 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'» _ => (1 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'» _ => (2 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'» _ => (3 : Nat)) left) ((fun (value : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction) => match value with | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'» _ => (0 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'» _ => (1 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'» _ => (2 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'» _ => (3 : Nat)) right))
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 0 encoded)
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 1 encoded)
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 2 encoded)
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 3 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.ContractUpgrade).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«ContractUpgrade'»
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.GuardianSetUpgrade).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«GuardianSetUpgrade'»
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 2 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.SetMessageFee).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«SetMessageFee'»
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Governance:GovernanceAction" 3 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.TransferFees).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Governance.GovernanceAction.«TransferFees'»
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.GuardianSet:GuardianSetMember" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.address left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.address right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.publicKey left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.publicKey right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.address value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.publicKey value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.GuardianSet:GuardianSetMember" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.GuardianSet:GuardianSetMember" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.GuardianSet:GuardianSet" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.members left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.members right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.expirationTime left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.expirationTime right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.members value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.expirationTime value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.GuardianSet:GuardianSet" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.GuardianSet:GuardianSet" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSetMember)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option DamlLF.Timestamp)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:ConsumeDigest" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest.digest left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest.digest right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest.digest value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ConsumeDigest" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ConsumeDigest" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeDigest.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:ConsumeGuardianGovernanceDigest" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest.digest left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest.digest right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest.digest value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ConsumeGuardianGovernanceDigest" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ConsumeGuardianGovernanceDigest" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ConsumeGuardianGovernanceDigest.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«prefix» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«prefix» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.consumed left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.consumed right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«namespace» value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«prefix» value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.consumed value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)).bind fun decoded3 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:ReplayNode" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«prefix» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«prefix» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumed left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumed right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumer value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.guardianGovernance value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«namespace» value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.«prefix» value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.consumed value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ReplayNode" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:ReplayNode" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option String).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)).bind fun decoded4 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:TrieNodeContent" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.«prefix» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.«prefix» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.consumed left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.consumed right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.«prefix» value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.consumed value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieNodeContent" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieNodeContent" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeGrows" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows.grownNode left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows.grownNode right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows.grownNode value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeGrows" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeGrows" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeSplits" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.childNodes left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.childNodes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.coveringChildPrefix left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.coveringChildPrefix right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.childNodes value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.coveringChildPrefix value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeSplits" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult.TrieNodeSplits" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieNodeContent)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult" []
  compareValues left right := match left, right with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'» leftArgument, LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult) => match value with | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'» _ => (0 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'» _ => (1 : Nat)) left) ((fun (value : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult) => match value with | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'» _ => (0 : Nat) | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'» _ => (1 : Nat)) right))
  toValue value := match value with
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult" 0 encoded)
    | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult" 1 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeGrows).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeGrows'»
    | DamlLF.Value.variant "wormhole-core:Wormhole.Core.Replay:TrieConsumeResult" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.TrieNodeSplits).map LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult.«TrieNodeSplits'»
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Setup:GenesisGuardian" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.address left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.address right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.publicKey left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.publicKey right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.address value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.publicKey value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:GenesisGuardian" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:GenesisGuardian" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianAddress).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Setup:GenesisGuardianSet" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardianSetIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardians left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardians right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardianSetIndex value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.guardians value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:GenesisGuardianSet" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:GenesisGuardianSet" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardian)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.GenesisGuardianSet.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.Setup:RegistryParties" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.onboardingFeeAdmin left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.onboardingFeeAdmin right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.onboardingFeeAdmin value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:RegistryParties" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.Setup:RegistryParties" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Setup.RegistryParties.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:AttachGuardianPublicKeys" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.submitter value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.targetGuardianSetIndex value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.guardianPublicKeys value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:AttachGuardianPublicKeys" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:AttachGuardianPublicKeys" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.GuardianPublicKey)).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.AttachGuardianPublicKeys.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ChargeFee" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.payer value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.fee value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.feeAllocation value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ChargeFee" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ChargeFee" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeFee.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ChargeMessageFee" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.payer value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.feeAllocation value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ChargeMessageFee" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ChargeMessageFee" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ChargeMessageFee.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:CoreState" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex right)) (fun _ => DamlLF.pureM Ordering.eq)))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.chainId value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceChainId value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.governanceContract value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSetIndex value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.guardianSets value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFee value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.messageFeeGovernanceTimestampSeconds value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeInstrument value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.feeRecipient value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.genesisGuardianSetIndex value)) fun encoded10 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:CoreState" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:CoreState" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option (Option Int)).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option DamlLF.Party).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option Int).bind fun decoded10 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ClaimGuardianGovernanceReplayRoot" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.«namespace» value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.payer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.coreStateCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.feeAllocation value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.expectedGuardianGovernance value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.claimedRootsNodeCid value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ClaimGuardianGovernanceReplayRoot" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ClaimGuardianGovernanceReplayRoot" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded5 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimGuardianGovernanceReplayRoot.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ClaimReplayRoot" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.consumer value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.«namespace» value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.payer value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.coreStateCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.feeAllocation value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.expectedGuardianGovernance value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.claimedRootsNodeCid value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ClaimReplayRoot" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ClaimReplayRoot" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option DamlLF.Party).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded6 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ClaimReplayRoot.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:Emitter" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.owner value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterId value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.emitterAddress value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.sequence value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:Emitter" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:Emitter" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:EmitterRegistry" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.onboardingFeeAdmin value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.registrationFee value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.nextId value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:EmitterRegistry" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:EmitterRegistry" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:FeeWithdrawalAuthorization" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.amount value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.recipient value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.vaaHash value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:FeeWithdrawalAuthorization" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:FeeWithdrawalAuthorization" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest).bind fun decoded3 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:GetGuardianGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.reader left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.reader right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.reader value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GetGuardianGovernance" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GetGuardianGovernance" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GetGuardianGovernance.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:GovernanceOutcome" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.successor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.feeWithdrawal value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.vaaDigest value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GovernanceOutcome" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GovernanceOutcome" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.FeeWithdrawalAuthorization)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceOutcome.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:GovernanceSubmission" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.coreStateCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.recordingNodeCid value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GovernanceSubmission" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:GovernanceSubmission" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.GovernanceSubmission.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ParseAndVerifyVAA" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.verifier value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.encodedVAA value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ParseAndVerifyVAA" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ParseAndVerifyVAA" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ParseAndVerifyVAA.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:PublishMessage" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.nonce value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payload value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.consistencyLevel value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.coreStateCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.payer value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.feeAllocation value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:PublishMessage" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:PublishMessage" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded5 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.PublishMessage.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:RegenesisGuardianSets" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSetIndex value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.guardianSets value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RegenesisGuardianSets" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RegenesisGuardianSets" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.GenMap Int LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.GuardianSet.GuardianSet)).bind fun decoded1 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegenesisGuardianSets.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:RegisterEmitter" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.requester value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.payer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.coreStateCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.feeAllocation value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.expectedGuardianGovernance value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RegisterEmitter" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RegisterEmitter" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RegisterEmitter.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ReplaceEmitterRegistryFeeAdmin" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.newOnboardingFeeAdmin left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.newOnboardingFeeAdmin right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.newOnboardingFeeAdmin value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplaceEmitterRegistryFeeAdmin" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplaceEmitterRegistryFeeAdmin" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceEmitterRegistryFeeAdmin.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ReplaceReplayRootRegistryFeeAdmin" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.newOnboardingFeeAdmin left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.newOnboardingFeeAdmin right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.newOnboardingFeeAdmin value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplaceReplayRootRegistryFeeAdmin" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplaceReplayRootRegistryFeeAdmin" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplaceReplayRootRegistryFeeAdmin.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ReplayRootClaim" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.consumer value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.«namespace» value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.payer value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.coreStateCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.feeAllocation value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.expectedGuardianGovernance value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.claimedRootsNodeCid value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplayRootClaim" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplayRootClaim" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option DamlLF.Party).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded6 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootClaim.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:ReplayRootRegistry" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.onboardingFeeAdmin value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.claimFee value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplayRootRegistry" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:ReplayRootRegistry" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:RetireEmitter" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.emitterAddressToRetire left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.emitterAddressToRetire right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.emitterAddressToRetire value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RetireEmitter" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:RetireEmitter" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.RetireEmitter.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:SetClaimFee" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.newClaimFee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.newClaimFee right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.newClaimFee value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SetClaimFee" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SetClaimFee" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetClaimFee.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:SetRegistrationFee" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.newRegistrationFee left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.newRegistrationFee right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.newRegistrationFee value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SetRegistrationFee" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SetRegistrationFee" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SetRegistrationFee.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:SubmitGovernanceVAA" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.submitter value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.encodedVAA value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.governanceReplayNodeCid value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SubmitGovernanceVAA" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:SubmitGovernanceVAA" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.SubmitGovernanceVAA.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:VerifyAndConsumeGuardianGovernanceVAA" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.encodedVAA value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.«namespace» value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.replayNodeCid value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:VerifyAndConsumeGuardianGovernanceVAA" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:VerifyAndConsumeGuardianGovernanceVAA" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeGuardianGovernanceVAA.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:VerifyAndConsumeVAA" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.encodedVAA value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.consumer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.«namespace» value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.replayNodeCid value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:VerifyAndConsumeVAA" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:VerifyAndConsumeVAA" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option String).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.ReplayNode)).bind fun decoded3 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.VerifyAndConsumeVAA.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.State:WormholeMessage" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.registrar value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.owner value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.emitterId value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.sequence value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.nonce value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.consistencyLevel value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.payload value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.State:WormholeMessage" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.State:WormholeMessage" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload).bind fun decoded6 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.WormholeMessage.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.VAA:Signature" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.guardianIndex value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.r value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.s value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.v value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.VAA:Signature" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.VAA:Signature" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureR).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EcdsaSignatureS).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA where
  typeRep := DamlLF.TypeRep.con "wormhole-core:Wormhole.Core.VAA:VAA" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash left) (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash right)) (fun _ => DamlLF.pureM Ordering.eq))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.version value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.guardianSetIndex value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.signatures value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.timestamp value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.nonce value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterChain value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.emitterAddress value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.sequence value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.consistencyLevel value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.payload value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.body value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.hash value)) fun encoded11 => DamlLF.pureM (DamlLF.Value.record "wormhole-core:Wormhole.Core.VAA:VAA" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "wormhole-core:Wormhole.Core.VAA:VAA" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.Signature)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaSequence).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option Int).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.MessagePayload).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest).bind fun decoded11 => some (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.VAA.VAA.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11)
    | _ => none

/-- Daml-LF body of Splice.Api.Token.MetadataV1:AnyContract.Archive -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$choice_Archive».body : (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («dsᵥ» : (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract)) =>
              (DamlLF.pureM (fun («ds1ᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) =>
                (DamlLF.pureM (fun («ds2ᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
                  (DamlLF.pureM (pure () : DamlLF.Update Unit))))))) «selfᵥ»)
            fun (f'12225 : (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12225 «thisᵥ»))
          fun (f'12226 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12226 «argᵥ»)))))))

/-- Daml-LF body of Splice.Api.Token.HoldingV1:Holding.Archive -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$choice_Archive».body : (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («dsᵥ» : (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding)) =>
              (DamlLF.pureM (fun («ds1ᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) =>
                (DamlLF.pureM (fun («ds2ᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
                  (DamlLF.pureM (pure () : DamlLF.Update Unit))))))) «selfᵥ»)
            fun (f'12227 : (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12227 «thisᵥ»))
          fun (f'12228 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12228 «argᵥ»)))))))

/-- Daml-LF method allocation_cancelImpl of Splice.Api.Token.AllocationV1:Allocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_cancelImpl : (DamlLF.InterfaceValue → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.pureM (fun (argument0 : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) => (DamlLF.pureM (fun (argument1 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel) => (DamlLF.pureM (DamlLF.Ledger.foreignUpdateMethod (ρ := LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult) foreignInstance "allocation_cancelImpl" interfaceValue [DamlLF.DamlType.toValue argument0, DamlLF.DamlType.toValue argument1]))))))
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation")) : DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:allocation_cancelImpl -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_cancelImpl : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))) :=
  (fun («iᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_cancelImpl «iᵥ»))

/-- Daml-LF body of Splice.Api.Token.AllocationV1:Allocation.Allocation_Cancel -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Cancel».body : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
              (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
                (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel) =>
                  (let «ds1ᵥ» : Unit :=
                    ();
                    (let «ds2ᵥ» : Unit :=
                      ();
                      (let «ds3ᵥ» : Unit :=
                        ();
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_cancelImpl «thisᵥ»)
                            fun (f'12229 : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))) =>
                            (f'12229 «selfᵥ»))
                          fun (f'12230 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult))) =>
                          (f'12230 «argᵥ»)))))))))) «selfᵥ»)
            fun (f'12231 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult)))) =>
            (f'12231 «thisᵥ»))
          fun (f'12232 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult))) =>
          (f'12232 «argᵥ»)))))))

/-- Daml-LF method allocation_executeTransferImpl of Splice.Api.Token.AllocationV1:Allocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_executeTransferImpl : (DamlLF.InterfaceValue → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.pureM (fun (argument0 : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) => (DamlLF.pureM (fun (argument1 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) => (DamlLF.pureM (DamlLF.Ledger.foreignUpdateMethod (ρ := LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult) foreignInstance "allocation_executeTransferImpl" interfaceValue [DamlLF.DamlType.toValue argument0, DamlLF.DamlType.toValue argument1]))))))
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation")) : DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:allocation_executeTransferImpl -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_executeTransferImpl : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))) :=
  (fun («iᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_executeTransferImpl «iᵥ»))

/-- Daml-LF body of Splice.Api.Token.AllocationV1:Allocation.Allocation_ExecuteTransfer -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».body : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
              (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
                (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
                  (let «ds1ᵥ» : Unit :=
                    ();
                    (let «ds2ᵥ» : Unit :=
                      ();
                      (let «ds3ᵥ» : Unit :=
                        ();
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_executeTransferImpl «thisᵥ»)
                            fun (f'12233 : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))) =>
                            (f'12233 «selfᵥ»))
                          fun (f'12234 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) =>
                          (f'12234 «argᵥ»)))))))))) «selfᵥ»)
            fun (f'12235 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult)))) =>
            (f'12235 «thisᵥ»))
          fun (f'12236 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) =>
          (f'12236 «argᵥ»)))))))

/-- Daml-LF method allocation_withdrawImpl of Splice.Api.Token.AllocationV1:Allocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_withdrawImpl : (DamlLF.InterfaceValue → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.pureM (fun (argument0 : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) => (DamlLF.pureM (fun (argument1 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw) => (DamlLF.pureM (DamlLF.Ledger.foreignUpdateMethod (ρ := LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult) foreignInstance "allocation_withdrawImpl" interfaceValue [DamlLF.DamlType.toValue argument0, DamlLF.DamlType.toValue argument1]))))))
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation")) : DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:allocation_withdrawImpl -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_withdrawImpl : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))) :=
  (fun («iᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$method».allocation_withdrawImpl «iᵥ»))

/-- Daml-LF body of Splice.Api.Token.AllocationV1:Allocation.Allocation_Withdraw -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Withdraw».body : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
              (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
                (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw) =>
                  (let «ds1ᵥ» : Unit :=
                    ();
                    (let «ds2ᵥ» : Unit :=
                      ();
                      (let «ds3ᵥ» : Unit :=
                        ();
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocation_withdrawImpl «thisᵥ»)
                            fun (f'12237 : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))) =>
                            (f'12237 «selfᵥ»))
                          fun (f'12238 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult))) =>
                          (f'12238 «argᵥ»)))))))))) «selfᵥ»)
            fun (f'12239 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult)))) =>
            (f'12239 «thisᵥ»))
          fun (f'12240 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult))) =>
          (f'12240 «argᵥ»)))))))

/-- Daml-LF body of Splice.Api.Token.AllocationV1:Allocation.Archive -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Archive».body : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((fun («dsᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
              (DamlLF.pureM (fun («ds1ᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
                (DamlLF.pureM (fun («ds2ᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
                  (DamlLF.pureM (pure () : DamlLF.Update Unit))))))) «selfᵥ»)
            fun (f'12241 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12241 «thisᵥ»))
          fun (f'12242 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12242 «argᵥ»)))))))

/-- Daml-LF value Splice.Api.Token.MetadataV1:$$fHasSignatoryAnyContract -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.«$$fHasSignatoryAnyContract» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) =>
      (DamlLF.pureM «thisᵥ».signatories)))) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value DA.Internal.Template.Functions:signatory -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.signatory : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory t) → DamlLF.M (t → DamlLF.M (List DamlLF.Party)))) :=
  (fun (t : Type) [DamlLF.DamlType t] =>
    (DamlLF.pureM (fun («v_B1ᵥ» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory t)) =>
      ((DamlLF.LFStruct.S600.m_signatory «v_B1ᵥ») ()))))

/-- Daml-LF controllers of Splice.Api.Token.MetadataV1:AnyContract.Archive -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$choice_Archive».controllers : (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) =>
    (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) =>
          (DamlLF.pureM (fun («dsᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.signatory LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract)
              fun (a'12243 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract) → DamlLF.M (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (List DamlLF.Party)))) =>
              (DamlLF.bindM
                (a'12243 LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.«$$fHasSignatoryAnyContract»)
                fun (f'12244 : (LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → DamlLF.M (List DamlLF.Party))) =>
                (f'12244 «thisᵥ»)))))) «thisᵥ»)
        fun (f'12245 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) =>
        (f'12245 «argᵥ»)))))

/-- Daml-LF value Splice.Api.Token.HoldingV1:$$fHasSignatoryHolding -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$fHasSignatoryHolding» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) =>
      (DamlLF.pureM «thisᵥ».signatories)))) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF controllers of Splice.Api.Token.HoldingV1:Holding.Archive -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$choice_Archive».controllers : (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) =>
    (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) =>
          (DamlLF.pureM (fun («dsᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.signatory LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding)
              fun (a'12246 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding) → DamlLF.M (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (List DamlLF.Party)))) =>
              (DamlLF.bindM
                (a'12246 LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.«$$fHasSignatoryHolding»)
                fun (f'12247 : (LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → DamlLF.M (List DamlLF.Party))) =>
                (f'12247 «thisᵥ»)))))) «thisᵥ»)
        fun (f'12248 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) =>
        (f'12248 «argᵥ»)))))

/-- Daml-LF view of Splice.Api.Token.AllocationV1:Allocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$view» : (DamlLF.InterfaceValue → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.Ledger.foreignView (ρ := LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) foreignInstance interfaceValue)
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation")) : DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$fHasInterfaceViewAllocationAllocationView -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasInterfaceViewAllocationAllocationView» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) :=
  (DamlLF.LFStruct.S594.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («iᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$view» «iᵥ»)))) : (DamlLF.LFStruct.S594 (Unit → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:allocationControllers -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocationControllers : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView → DamlLF.M (List DamlLF.Party)) :=
  (fun («dsᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) =>
    (let «ds1ᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification :=
      (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation «dsᵥ»);
      (DamlLF.pureM ((@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.executor (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.settlement «ds1ᵥ»)) :: (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg «ds1ᵥ»)) :: (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.receiver (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg «ds1ᵥ»)) :: ([] : List DamlLF.Party)))))

/-- Daml-LF value DA.Internal.Interface:_view -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface._view : (∀ (i : Type) [DamlLF.DamlType i], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView i v) → DamlLF.M (i → DamlLF.M v)))) :=
  (fun (i : Type) [DamlLF.DamlType i] =>
    (DamlLF.pureM (fun (v : Type) [DamlLF.DamlType v] =>
      (DamlLF.pureM (fun («v_B1ᵥ» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView i v)) =>
        ((DamlLF.LFStruct.S594.m__view «v_B1ᵥ») ()))))))

/-- Daml-LF value DA.Internal.Interface:view -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.view : (∀ (i : Type) [DamlLF.DamlType i], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView i v) → DamlLF.M (i → DamlLF.M v)))) :=
  LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface._view

/-- Daml-LF value DA.Internal.Template.Functions:$$ctoParties1 -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$ctoParties1» : ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)) :=
  (fun («psᵥ» : (List DamlLF.Party)) =>
    (DamlLF.pureM «psᵥ»))

/-- Daml-LF value DA.Internal.Template.Functions:$$fIsParties$u005b$u005d -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsParties$u005b$u005d» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties (List DamlLF.Party)) :=
  (DamlLF.LFStruct.S597.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$ctoParties1»)) : (DamlLF.LFStruct.S597 (Unit → DamlLF.M ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF value DA.Internal.Template.Functions:toParties -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.toParties : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties a) → DamlLF.M (a → DamlLF.M (List DamlLF.Party)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («v_B1ᵥ» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties a)) =>
      ((DamlLF.LFStruct.S597.m_toParties «v_B1ᵥ») ()))))

/-- Daml-LF controllers of Splice.Api.Token.AllocationV1:Allocation.Allocation_Cancel -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Cancel».controllers : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
          (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel) =>
            (let «ds1ᵥ» : Unit :=
              ();
              (let «ds2ᵥ» : Unit :=
                ();
                (DamlLF.bindM
                  (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.toParties (List DamlLF.Party))
                  fun (a'12253 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties (List DamlLF.Party)) → DamlLF.M ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.view LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
                          fun (g'12249 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation v) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M v)))) =>
                          (g'12249 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))
                        fun (a'12250 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))) =>
                        (DamlLF.bindM
                          (a'12250 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasInterfaceViewAllocationAllocationView»)
                          fun (f'12251 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView)) =>
                          (f'12251 «thisᵥ»)))
                      fun (a'12252 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) =>
                      (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocationControllers a'12252))
                    fun (a'12254 : (List DamlLF.Party)) =>
                    (DamlLF.bindM
                      (a'12253 LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsParties$u005b$u005d»)
                      fun (f'12255 : ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party))) =>
                      (f'12255 a'12254))))))))) «thisᵥ»)
        fun (f'12256 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.M (List DamlLF.Party))) =>
        (f'12256 «argᵥ»)))))

/-- Daml-LF controllers of Splice.Api.Token.AllocationV1:Allocation.Allocation_ExecuteTransfer -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».controllers : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
          (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
            (let «ds1ᵥ» : Unit :=
              ();
              (let «ds2ᵥ» : Unit :=
                ();
                (DamlLF.bindM
                  (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.toParties (List DamlLF.Party))
                  fun (a'12261 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties (List DamlLF.Party)) → DamlLF.M ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.view LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
                          fun (g'12257 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation v) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M v)))) =>
                          (g'12257 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))
                        fun (a'12258 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))) =>
                        (DamlLF.bindM
                          (a'12258 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasInterfaceViewAllocationAllocationView»)
                          fun (f'12259 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView)) =>
                          (f'12259 «thisᵥ»)))
                      fun (a'12260 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) =>
                      (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.allocationControllers a'12260))
                    fun (a'12262 : (List DamlLF.Party)) =>
                    (DamlLF.bindM
                      (a'12261 LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsParties$u005b$u005d»)
                      fun (f'12263 : ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party))) =>
                      (f'12263 a'12262))))))))) «thisᵥ»)
        fun (f'12264 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (List DamlLF.Party))) =>
        (f'12264 «argᵥ»)))))

/-- Daml-LF value DA.Internal.Template.Functions:$$ctoParties -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$ctoParties» : (DamlLF.Party → DamlLF.M (List DamlLF.Party)) :=
  (fun («pᵥ» : DamlLF.Party) =>
    (DamlLF.pureM («pᵥ» :: ([] : List DamlLF.Party))))

/-- Daml-LF value DA.Internal.Template.Functions:$$fIsPartiesParty -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsPartiesParty» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties DamlLF.Party) :=
  (DamlLF.LFStruct.S597.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$ctoParties»)) : (DamlLF.LFStruct.S597 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF controllers of Splice.Api.Token.AllocationV1:Allocation.Allocation_Withdraw -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Withdraw».controllers : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
          (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw) =>
            (let «ds1ᵥ» : Unit :=
              ();
              (let «ds2ᵥ» : Unit :=
                ();
                (DamlLF.bindM
                  (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.toParties DamlLF.Party)
                  fun (a'12271 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M (List DamlLF.Party)))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.view LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
                              fun (g'12265 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation v) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M v)))) =>
                              (g'12265 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))
                            fun (a'12266 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))) =>
                            (DamlLF.bindM
                              (a'12266 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasInterfaceViewAllocationAllocationView»)
                              fun (f'12267 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView)) =>
                              (f'12267 «thisᵥ»)))
                          fun (r'12268 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) =>
                          (DamlLF.pureM (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation r'12268)))
                        fun (r'12269 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification) =>
                        (DamlLF.pureM (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg r'12269)))
                      fun (r'12270 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg) =>
                      (DamlLF.pureM (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender r'12270)))
                    fun (a'12272 : DamlLF.Party) =>
                    (DamlLF.bindM
                      (a'12271 LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.«$$fIsPartiesParty»)
                      fun (f'12273 : (DamlLF.Party → DamlLF.M (List DamlLF.Party))) =>
                      (f'12273 a'12272))))))))) «thisᵥ»)
        fun (f'12274 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.M (List DamlLF.Party))) =>
        (f'12274 «argᵥ»)))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$fHasSignatoryAllocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasSignatoryAllocation» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) :=
  (DamlLF.LFStruct.S600.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
      (DamlLF.pureM «thisᵥ».signatories)))) : (DamlLF.LFStruct.S600 (Unit → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (List DamlLF.Party)))))

/-- Daml-LF controllers of Splice.Api.Token.AllocationV1:Allocation.Archive -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Archive».controllers : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) :=
  (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
      (DamlLF.bindM
        ((fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
          (DamlLF.pureM (fun («dsᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.signatory LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
              fun (a'12275 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (List DamlLF.Party)))) =>
              (DamlLF.bindM
                (a'12275 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasSignatoryAllocation»)
                fun (f'12276 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M (List DamlLF.Party))) =>
                (f'12276 «thisᵥ»)))))) «thisᵥ»)
        fun (f'12277 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (List DamlLF.Party))) =>
        (f'12277 «argᵥ»)))))

/-- Daml-LF known instances of Splice.Api.Token.MetadataV1:AnyContract -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$known» : (DamlLF.StoredContract → Option (DamlLF.M DamlLF.InterfaceValue)) :=
  (fun (stored : DamlLF.StoredContract) => none)

/-- Daml-LF exercise of Splice.Api.Token.MetadataV1:AnyContract.Archive -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$choice_Archive».exercise : (DamlLF.ContractId LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract → LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.Update Unit) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyContract" "Archive" true LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$known» LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$choice_Archive».controllers LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$choice_Archive».body)

/-- Daml-LF known instances of Splice.Api.Token.HoldingV1:Holding -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$known» : (DamlLF.StoredContract → Option (DamlLF.M DamlLF.InterfaceValue)) :=
  (fun (stored : DamlLF.StoredContract) => none)

/-- Daml-LF exercise of Splice.Api.Token.HoldingV1:Holding.Archive -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$choice_Archive».exercise : (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding → LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.Update Unit) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:Holding" "Archive" true LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$known» LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$choice_Archive».controllers LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$choice_Archive».body)

/-- Daml-LF known instances of Splice.Api.Token.AllocationV1:Allocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» : (DamlLF.StoredContract → Option (DamlLF.M DamlLF.InterfaceValue)) :=
  (fun (stored : DamlLF.StoredContract) => none)

/-- Daml-LF exercise of Splice.Api.Token.AllocationV1:Allocation.Allocation_Cancel -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Cancel».exercise : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Cancel → DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_CancelResult) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation" "Allocation_Cancel" true LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Cancel».controllers LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Cancel».body)

/-- Daml-LF exercise of Splice.Api.Token.AllocationV1:Allocation.Allocation_ExecuteTransfer -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».exercise : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation" "Allocation_ExecuteTransfer" true LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».controllers LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».body)

/-- Daml-LF exercise of Splice.Api.Token.AllocationV1:Allocation.Allocation_Withdraw -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Withdraw».exercise : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_Withdraw → DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_WithdrawResult) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation" "Allocation_Withdraw" true LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Withdraw».controllers LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_Withdraw».body)

/-- Daml-LF exercise of Splice.Api.Token.AllocationV1:Allocation.Archive -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Archive».exercise : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.Update Unit) :=
  (DamlLF.Ledger.exerciseInterfaceChoice "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation" "Archive" true LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Archive».controllers LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Archive».body)

/-- Daml-LF view of Splice.Api.Token.MetadataV1:AnyContract -/
def LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract.«$view» : (DamlLF.InterfaceValue → DamlLF.M LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.Ledger.foreignView (ρ := LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView) foreignInstance interfaceValue)
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-metadata-v1:Splice.Api.Token.MetadataV1:AnyContract")) : DamlLF.M LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContractView))

/-- Daml-LF view of Splice.Api.Token.HoldingV1:Holding -/
def LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding.«$view» : (DamlLF.InterfaceValue → DamlLF.M LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView) :=
  (fun (interfaceValue : DamlLF.InterfaceValue) =>
    ((match interfaceValue.foreignInstance with
      | some foreignInstance => (DamlLF.Ledger.foreignView (ρ := LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView) foreignInstance interfaceValue)
      | none => DamlLF.failM (DamlLF.DamlError.missingInterfaceInstance interfaceValue.templateId "splice-api-token-holding-v1:Splice.Api.Token.HoldingV1:Holding")) : DamlLF.M LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.HoldingView))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_FeeChargeAuthorityScope_6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_FeeChargeAuthorityScope_6» : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («dsᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope)) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) =>
      (DamlLF.pureM (fun («ds2ᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (pure () : DamlLF.Update Unit)))))))

/-- Daml-LF body of Wormhole.Core.Fees:FeeChargeAuthorityScope.Archive -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.«$choice_Archive».body : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_FeeChargeAuthorityScope_6» «selfᵥ»)
            fun (f'12278 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12278 «thisᵥ»))
          fun (f'12279 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12279 «argᵥ»)))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_chargeFee_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_chargeFee_1» : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) :=
  (fun («thisᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (DamlLF.Ledger.fetchInterface "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:Allocation" LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$known» «thisᵥ».raw)))

/-- Daml-LF value DA.Internal.Interface:_view -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface._view : (∀ (i : Type) [DamlLF.DamlType i], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView i v) → DamlLF.M (i → DamlLF.M v)))) :=
  (fun (i : Type) [DamlLF.DamlType i] =>
    (DamlLF.pureM (fun (v : Type) [DamlLF.DamlType v] =>
      (DamlLF.pureM (fun («v_B1ᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView i v)) =>
        ((DamlLF.LFStruct.S594.m__view «v_B1ᵥ») ()))))))

/-- Daml-LF value DA.Internal.Interface:view -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.view : (∀ (i : Type) [DamlLF.DamlType i], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView i v) → DamlLF.M (i → DamlLF.M v)))) :=
  LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface._view

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_chargeFee_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_chargeFee_2» : DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.view LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
      fun (g'12280 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation v) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M v)))) =>
      (g'12280 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))
    fun (a'12281 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView))) =>
    (a'12281 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasInterfaceViewAllocationAllocationView»))

/-- Daml-LF value GHC.Classes:$$dmcompare -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmcompare» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a)) =>
      (DamlLF.bindM
        ((DamlLF.LFStruct.S3.s_1 «$$dOrdᵥ») ())
        fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
        (DamlLF.pureM (fun («xᵥ» : a) =>
          (DamlLF.pureM (fun («yᵥ» : a) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                  fun (f'12282 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                  (f'12282 «xᵥ»))
                fun (f'12283 : (a → DamlLF.M Bool)) =>
                (f'12283 «yᵥ»))
              fun (m'12284 : Bool) =>
              (match m'12284 with
                | true =>
                  (DamlLF.pureM LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ)
                | false =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        ((DamlLF.LFStruct.S3.«m_$u003c$u003d» «$$dOrdᵥ») ())
                        fun (f'12285 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                        (f'12285 «xᵥ»))
                      fun (f'12286 : (a → DamlLF.M Bool)) =>
                      (f'12286 «yᵥ»))
                    fun (m'12287 : Bool) =>
                    (match m'12287 with
                      | true =>
                        (DamlLF.pureM LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT)
                      | false =>
                        (DamlLF.pureM LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT) : DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) : DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))))))))))

/-- Daml-LF value GHC.Classes:$$dmmax -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmax» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M (a → DamlLF.M (a → DamlLF.M a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.pureM (fun («yᵥ» : a) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S3.«m_$u003c$u003d» «$$dOrdᵥ») ())
                fun (f'12288 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                (f'12288 «xᵥ»))
              fun (f'12289 : (a → DamlLF.M Bool)) =>
              (f'12289 «yᵥ»))
            fun (m'12290 : Bool) =>
            (match m'12290 with
              | true =>
                (DamlLF.pureM «yᵥ»)
              | false =>
                (DamlLF.pureM «xᵥ») : DamlLF.M a)))))))))

/-- Daml-LF value GHC.Classes:$$dmmin -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmin» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M (a → DamlLF.M (a → DamlLF.M a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.pureM (fun («yᵥ» : a) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S3.«m_$u003c$u003d» «$$dOrdᵥ») ())
                fun (f'12291 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                (f'12291 «xᵥ»))
              fun (f'12292 : (a → DamlLF.M Bool)) =>
              (f'12292 «yᵥ»))
            fun (m'12293 : Bool) =>
            (match m'12293 with
              | true =>
                (DamlLF.pureM «xᵥ»)
              | false =>
                (DamlLF.pureM «yᵥ») : DamlLF.M a)))))))))

/-- Daml-LF value GHC.Classes:not -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not : (Bool → DamlLF.M Bool) :=
  (fun («dsᵥ» : Bool) =>
    (match «dsᵥ» with
      | false =>
        (DamlLF.pureM true)
      | true =>
        (DamlLF.pureM false) : DamlLF.M Bool))

/-- Daml-LF value GHC.Classes:$$dm$u002f$u003d -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.pureM (fun («yᵥ» : a) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                fun (f'12294 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                (f'12294 «xᵥ»))
              fun (f'12295 : (a → DamlLF.M Bool)) =>
              (f'12295 «yᵥ»))
            fun (a'12296 : Bool) =>
            (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'12296)))))))))

mutual
/-- Daml-LF value DA.Internal.LF:$$c$u002f$u003d -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u002f$u003d» (fuel : Nat) : DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» DamlLF.Party)
      fun (a'12297 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqParty» fuel)
        fun (a'12298 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party)) =>
        (a'12297 a'12298)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$fEqParty -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqParty» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u002f$u003d» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12299 : DamlLF.Party) =>
        (DamlLF.pureM (fun (x'12300 : DamlLF.Party) =>
          (DamlLF.Builtin.equal (α := DamlLF.Party) x'12299 x'12300)))))) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))))))
termination_by structural fuel
end

mutual
/-- Daml-LF value DA.Internal.LF:$$cmin -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cmin» (fuel : Nat) : DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmin» DamlLF.Party)
      fun (a'12301 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party)))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fOrdParty» fuel)
        fun (a'12302 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party)) =>
        (a'12301 a'12302)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$cmax -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cmax» (fuel : Nat) : DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmax» DamlLF.Party)
      fun (a'12303 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party)))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fOrdParty» fuel)
        fun (a'12304 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party)) =>
        (a'12303 a'12304)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$ccompare -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$ccompare» (fuel : Nat) : DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmcompare» DamlLF.Party)
      fun (a'12305 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fOrdParty» fuel)
        fun (a'12306 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party)) =>
        (a'12305 a'12306)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$fOrdParty -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fOrdParty» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S3.mk (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12307 : DamlLF.Party) =>
        (DamlLF.pureM (fun (x'12308 : DamlLF.Party) =>
          (DamlLF.Builtin.less (α := DamlLF.Party) x'12307 x'12308)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12309 : DamlLF.Party) =>
        (DamlLF.pureM (fun (x'12310 : DamlLF.Party) =>
          (DamlLF.Builtin.lessEq (α := DamlLF.Party) x'12309 x'12310)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12311 : DamlLF.Party) =>
        (DamlLF.pureM (fun (x'12312 : DamlLF.Party) =>
          (DamlLF.Builtin.greater (α := DamlLF.Party) x'12311 x'12312)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12313 : DamlLF.Party) =>
        (DamlLF.pureM (fun (x'12314 : DamlLF.Party) =>
          (DamlLF.Builtin.greaterEq (α := DamlLF.Party) x'12313 x'12314)))))) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$ccompare» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cmax» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cmin» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqParty» DamlLF.defaultFuel)) : (DamlLF.LFStruct.S3 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M Bool))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party))) (Unit → DamlLF.M (DamlLF.Party → DamlLF.M (DamlLF.Party → DamlLF.M DamlLF.Party))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party)))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Base:$u002e -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((b → DamlLF.M c) → DamlLF.M ((a → DamlLF.M b) → DamlLF.M (a → DamlLF.M c)))))) :=
  (fun (b : Type) [DamlLF.DamlType b] =>
    (DamlLF.pureM (fun (c : Type) [DamlLF.DamlType c] =>
      (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
        (DamlLF.pureM (fun («fᵥ» : (b → DamlLF.M c)) =>
          (DamlLF.pureM (fun («gᵥ» : (a → DamlLF.M b)) =>
            (DamlLF.pureM (fun («xᵥ» : a) =>
              (DamlLF.bindM
                («gᵥ» «xᵥ»)
                fun (a'12315 : b) =>
                («fᵥ» a'12315)))))))))))))

/-- Daml-LF value GHC.Base:foldr -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((List a) → DamlLF.M b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun (x'12316 : (a → DamlLF.M (b → DamlLF.M b))) =>
        (DamlLF.pureM (fun (x'12317 : b) =>
          (DamlLF.pureM (fun (x'12318 : (List a)) =>
            (DamlLF.Builtin.foldr (α := a) (β := b) x'12316 x'12317 x'12318))))))))))

/-- Daml-LF value GHC.Base:map -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.map : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((List a) → DamlLF.M (List b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M b)) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr a)
            fun (g'12319 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((List a) → DamlLF.M b))))) =>
            (g'12319 (List b)))
          fun (a'12321 : ((a → DamlLF.M ((List b) → DamlLF.M (List b))) → DamlLF.M ((List b) → DamlLF.M ((List a) → DamlLF.M (List b))))) =>
          (DamlLF.bindM
            (a'12321 (fun («xᵥ» : a) =>
              (DamlLF.pureM (fun («xsᵥ» : (List b)) =>
                (DamlLF.bindM
                  («fᵥ» «xᵥ»)
                  fun (l'12320 : b) =>
                  (DamlLF.pureM (l'12320 :: «xsᵥ»)))))))
            fun (f'12322 : ((List b) → DamlLF.M ((List a) → DamlLF.M (List b)))) =>
            (f'12322 ([] : List b)))))))))

/-- Daml-LF value GHC.Classes:$$$$sc_$$c$u003d$u003d2_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Bool) :=
  (fun («ds2ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
    (DamlLF.pureM false))

/-- Daml-LF value GHC.Prim:void$u0023 -/
def LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» :=
  LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023»

/-- Daml-LF value GHC.Classes:$$c$u003d$u003d2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d2» : (LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering → DamlLF.M (LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering → DamlLF.M Bool)) :=
  (fun («dsᵥ» : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) =>
      (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Bool) :=
        LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1»;
        (match «dsᵥ» with
          | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT =>
            (match «ds1ᵥ» with
              | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.LT =>
                (DamlLF.pureM true)
              | _ =>
                («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool)
          | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ =>
            (match «ds1ᵥ» with
              | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ =>
                (DamlLF.pureM true)
              | _ =>
                («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool)
          | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT =>
            (match «ds1ᵥ» with
              | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT =>
                (DamlLF.pureM true)
              | _ =>
                («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool) : DamlLF.M Bool)))))

/-- Daml-LF value DA.List:$$$$sc_dedupSortBy_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_dedupSortBy_1» : DamlLF.M (LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering → DamlLF.M Bool) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d2» LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.EQ)

mutual
/-- Daml-LF value DA.Internal.Prelude:span -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.span (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M Bool)) =>
        (DamlLF.pureM (fun («xsᵥ» : (List a)) =>
          (let «wildᵥ» : (List a) :=
            «xsᵥ»;
            (match «wildᵥ» with
              | [] =>
                (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) «wildᵥ» «wildᵥ»))
              | «xᵥ» :: «xs$u0027ᵥ» =>
                (DamlLF.bindM
                  («dsᵥ» «xᵥ»)
                  fun (m'12323 : Bool) =>
                  (match m'12323 with
                    | false =>
                      (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) ([] : List a) «xsᵥ»))
                    | true =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.span fuel)
                            fun (p'12324 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))))) =>
                            (p'12324 a))
                          fun (a'12325 : ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))) =>
                          (DamlLF.bindM
                            (a'12325 «dsᵥ»)
                            fun (f'12326 : ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))) =>
                            (f'12326 «xs$u0027ᵥ»)))
                        fun («ds2ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))) =>
                        (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) («xᵥ» :: (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 (List a) (List a) «ds2ᵥ»)) (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 (List a) (List a) «ds2ᵥ»)))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))))))))
termination_by structural fuel
end

mutual
/-- Daml-LF value DA.List:groupBy -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.groupBy (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M (List (List a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (a → DamlLF.M Bool))) =>
        (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
          (match «ds1ᵥ» with
            | [] =>
              (DamlLF.pureM ([] : List (List a)))
            | «xᵥ» :: «xsᵥ» =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.span DamlLF.defaultFuel)
                    fun (p'12327 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))))) =>
                    (p'12327 a))
                  fun (a'12328 : ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))) =>
                  (DamlLF.bindM
                    («dsᵥ» «xᵥ»)
                    fun (a'12329 : (a → DamlLF.M Bool)) =>
                    (DamlLF.bindM
                      (a'12328 a'12329)
                      fun (f'12330 : ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))) =>
                      (f'12330 «xsᵥ»))))
                fun («ds3ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.groupBy fuel)
                      fun (p'12331 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M (List (List a)))))) =>
                      (p'12331 a))
                    fun (a'12332 : ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M (List (List a))))) =>
                    (DamlLF.bindM
                      (a'12332 «dsᵥ»)
                      fun (f'12333 : ((List a) → DamlLF.M (List (List a)))) =>
                      (f'12333 (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 (List a) (List a) «ds3ᵥ»))))
                  fun (l'12334 : (List (List a))) =>
                  (DamlLF.pureM ((«xᵥ» :: (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 (List a) (List a) «ds3ᵥ»)) :: l'12334)))) : DamlLF.M (List (List a)))))))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Err:error -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Err.error : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (String → DamlLF.M a)) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («msgᵥ» : String) =>
      (let «xᵥ» : LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError :=
        (@LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.mk «msgᵥ»);
        (DamlLF.failM (DamlLF.DamlError.thrown "daml-prim-DA-Exception-GeneralError:DA.Exception.GeneralError:GeneralError" (@LF_daml_prim_DA_Exception_GeneralError_1_0_0_f181cd66.DA.Exception.GeneralError.GeneralError.message «xᵥ»)) : DamlLF.M a)))))

/-- Daml-LF value DA.List:head -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.head : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((List a) → DamlLF.M a)) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («dsᵥ» : (List a)) =>
      (match «dsᵥ» with
        | [] =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Err.error a)
            fun (a'12335 : (String → DamlLF.M a)) =>
            (a'12335 "head: empty list"))
        | «xᵥ» :: «ds1ᵥ» =>
          (DamlLF.pureM «xᵥ») : DamlLF.M a))))

mutual
/-- Daml-LF value DA.List:combinePairs -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.combinePairs (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (a → DamlLF.M a))) =>
        (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
          (match «ds1ᵥ» with
            | [] =>
              (DamlLF.pureM ([] : List a))
            | «xᵥ» :: «ds3ᵥ» =>
              (match «ds3ᵥ» with
                | [] =>
                  (DamlLF.pureM («xᵥ» :: ([] : List a)))
                | «x2ᵥ» :: «xsᵥ» =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      («dsᵥ» «xᵥ»)
                      fun (f'12336 : (a → DamlLF.M a)) =>
                      (f'12336 «x2ᵥ»))
                    fun (l'12340 : a) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.combinePairs fuel)
                          fun (p'12337 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                          (p'12337 a))
                        fun (a'12338 : ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                        (DamlLF.bindM
                          (a'12338 «dsᵥ»)
                          fun (f'12339 : ((List a) → DamlLF.M (List a))) =>
                          (f'12339 «xsᵥ»)))
                      fun (l'12341 : (List a)) =>
                      (DamlLF.pureM (l'12340 :: l'12341)))) : DamlLF.M (List a)) : DamlLF.M (List a))))))))
termination_by structural fuel
end

mutual
/-- Daml-LF value DA.List:foldBalanced1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.foldBalanced1 (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M a))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (a → DamlLF.M a))) =>
        (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
          (match «ds1ᵥ» with
            | [] =>
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Err.error a)
                fun (a'12342 : (String → DamlLF.M a)) =>
                (a'12342 "foldBalanced1: empty list"))
            | «xᵥ» :: «ds3ᵥ» =>
              (match «ds3ᵥ» with
                | [] =>
                  (DamlLF.pureM «xᵥ»)
                | _ =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.foldBalanced1 fuel)
                      fun (p'12343 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M a)))) =>
                      (p'12343 a))
                    fun (a'12347 : ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M a))) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.combinePairs DamlLF.defaultFuel)
                          fun (p'12344 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                          (p'12344 a))
                        fun (a'12345 : ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                        (DamlLF.bindM
                          (a'12345 «dsᵥ»)
                          fun (f'12346 : ((List a) → DamlLF.M (List a))) =>
                          (f'12346 «ds1ᵥ»)))
                      fun (a'12348 : (List a)) =>
                      (DamlLF.bindM
                        (a'12347 «dsᵥ»)
                        fun (f'12349 : ((List a) → DamlLF.M a)) =>
                        (f'12349 a'12348)))) : DamlLF.M a) : DamlLF.M a)))))))
termination_by structural fuel
end

/-- Daml-LF value Control.Exception.Base:$$$$sc_untangle_1 -/
def LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.«$$$$sc_untangle_1» : (List String) :=
  ("\n" :: ([] : List String))

mutual
/-- Daml-LF value Control.Exception.Base:break -/
def LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.«break» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («pᵥ» : (a → DamlLF.M Bool)) =>
        (DamlLF.pureM (fun («dsᵥ» : (List a)) =>
          (match «dsᵥ» with
            | [] =>
              (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) ([] : List a) ([] : List a)))
            | «xᵥ» :: «xsᵥ» =>
              (DamlLF.bindM
                («pᵥ» «xᵥ»)
                fun (m'12350 : Bool) =>
                (match m'12350 with
                  | false =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.«break» fuel)
                          fun (p'12351 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))))) =>
                          (p'12351 a))
                        fun (a'12352 : ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))))) =>
                        (DamlLF.bindM
                          (a'12352 «pᵥ»)
                          fun (f'12353 : ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))) =>
                          (f'12353 «xsᵥ»)))
                      fun («ds1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a))) =>
                      (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) («xᵥ» :: (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 (List a) (List a) «ds1ᵥ»)) (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 (List a) (List a) «ds1ᵥ»))))
                  | true =>
                    (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List a) (List a) ([] : List a) («xᵥ» :: «xsᵥ»))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))))))))
termination_by structural fuel
end

/-- Daml-LF value Control.Exception.Base:untangle -/
def LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.untangle : (String → DamlLF.M (String → DamlLF.M String)) :=
  (fun («codedᵥ» : String) =>
    (DamlLF.pureM (fun («messageᵥ» : String) =>
      (let «$u003d$u003dᵥ» : (String → DamlLF.M (String → DamlLF.M Bool)) :=
        (fun (x'12354 : String) =>
          (DamlLF.pureM (fun (x'12355 : String) =>
            (DamlLF.Builtin.equal (α := String) x'12354 x'12355))));
        (let «explodeᵥ» : (String → DamlLF.M (List String)) :=
          (fun (x'12356 : String) =>
            (DamlLF.Builtin.explodeText x'12356));
          (DamlLF.bindM
            («explodeᵥ» «codedᵥ»)
            fun («coded_strᵥ» : (List String)) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.«break» DamlLF.defaultFuel)
                    fun (p'12357 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List a) (List a)))))) =>
                    (p'12357 String))
                  fun (a'12359 : ((String → DamlLF.M Bool) → DamlLF.M ((List String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String))))) =>
                  (DamlLF.bindM
                    (a'12359 (fun («cᵥ» : String) =>
                      (DamlLF.bindM
                        («$u003d$u003dᵥ» «cᵥ»)
                        fun (f'12358 : (String → DamlLF.M Bool)) =>
                        (f'12358 "|"))))
                    fun (f'12360 : ((List String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String)))) =>
                    (f'12360 «coded_strᵥ»)))
                fun («wildᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String))) =>
                (let «locᵥ» : (List String) :=
                  (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 (List String) (List String) «wildᵥ»);
                  (let «restᵥ» : (List String) :=
                    (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 (List String) (List String) «wildᵥ»);
                    (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String))) :=
                      (fun («ds1ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
                        (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List String) (List String) «locᵥ» ([] : List String))));
                      (match «restᵥ» with
                        | «ds1ᵥ» :: «detᵥ» =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              («$u003d$u003dᵥ» «ds1ᵥ»)
                              fun (f'12361 : (String → DamlLF.M Bool)) =>
                              (f'12361 "|"))
                            fun (m'12362 : Bool) =>
                            (match m'12362 with
                              | false =>
                                («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023»)
                              | true =>
                                (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk (List String) (List String) «locᵥ» (" " :: «detᵥ»))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String))))
                        | _ =>
                          («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String)))))))
              fun («dsᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (List String) (List String))) =>
              (let «implodeᵥ» : ((List String) → DamlLF.M String) :=
                (fun (x'12363 : (List String)) =>
                  (DamlLF.Builtin.implodeText x'12363));
                (DamlLF.bindM
                  (DamlLF.bindM
                    («implodeᵥ» (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 (List String) (List String) «dsᵥ»))
                    fun (l'12364 : String) =>
                    (DamlLF.bindM
                      («implodeᵥ» (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._2 (List String) (List String) «dsᵥ»))
                      fun (l'12365 : String) =>
                      (DamlLF.pureM (l'12364 :: ": " :: «messageᵥ» :: l'12365 :: LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.«$$$$sc_untangle_1»))))
                  fun (a'12366 : (List String)) =>
                  («implodeᵥ» a'12366))))))))))

/-- Daml-LF value Control.Exception.Base:patError -/
def LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.patError : (∀ (liftedRep : Type) [DamlLF.DamlType liftedRep], DamlLF.M (∀ (r : Type) [DamlLF.DamlType r], DamlLF.M (String → DamlLF.M r))) :=
  (fun (liftedRep : Type) [DamlLF.DamlType liftedRep] =>
    (DamlLF.pureM (fun (r : Type) [DamlLF.DamlType r] =>
      (DamlLF.pureM (fun («sᵥ» : String) =>
        (DamlLF.bindM
          (LF_daml_prim_0_0_0_c83d3218.GHC.Err.error r)
          fun (a'12368 : (String → DamlLF.M r)) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.untangle «sᵥ»)
              fun (f'12367 : (String → DamlLF.M String)) =>
              (f'12367 "Non-exhaustive patterns in"))
            fun (a'12369 : String) =>
            (a'12368 a'12369))))))))

mutual
/-- Daml-LF value DA.List:mergeBy -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.mergeBy (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) =>
        (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
          (DamlLF.pureM (fun («ysᵥ» : (List a)) =>
            (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M (List a)) :=
              (fun («ds2ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.patError LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased)
                    fun (g'12370 : (∀ (r : Type) [DamlLF.DamlType r], DamlLF.M (String → DamlLF.M r))) =>
                    (g'12370 (List a)))
                  fun (a'12371 : (String → DamlLF.M (List a))) =>
                  (a'12371 "compiler/damlc/daml-stdlib-src/DA/List.daml:(179,1)-(184,38)|function mergeBy")));
              (match «ds1ᵥ» with
                | [] =>
                  (DamlLF.pureM «ysᵥ»)
                | _ =>
                  (match «ysᵥ» with
                    | [] =>
                      (DamlLF.pureM «ds1ᵥ»)
                    | _ =>
                      (match «ds1ᵥ» with
                        | «xᵥ» :: «xsᵥ» =>
                          (match «ysᵥ» with
                            | «yᵥ» :: «ys1ᵥ» =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  («dsᵥ» «xᵥ»)
                                  fun (f'12372 : (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) =>
                                  (f'12372 «yᵥ»))
                                fun («ds4ᵥ» : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) =>
                                (match «ds4ᵥ» with
                                  | LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering.GT =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.mergeBy fuel)
                                          fun (p'12373 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))))) =>
                                          (p'12373 a))
                                        fun (a'12374 : ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (a'12374 «dsᵥ»)
                                            fun (f'12375 : ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                                            (f'12375 («xᵥ» :: «xsᵥ»)))
                                          fun (f'12376 : ((List a) → DamlLF.M (List a))) =>
                                          (f'12376 «ys1ᵥ»)))
                                      fun (l'12377 : (List a)) =>
                                      (DamlLF.pureM («yᵥ» :: l'12377)))
                                  | _ =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.mergeBy fuel)
                                          fun (p'12378 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))))) =>
                                          (p'12378 a))
                                        fun (a'12379 : ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (a'12379 «dsᵥ»)
                                            fun (f'12380 : ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                                            (f'12380 «xsᵥ»))
                                          fun (f'12381 : ((List a) → DamlLF.M (List a))) =>
                                          (f'12381 («yᵥ» :: «ys1ᵥ»))))
                                      fun (l'12382 : (List a)) =>
                                      (DamlLF.pureM («xᵥ» :: l'12382))) : DamlLF.M (List a)))
                            | _ =>
                              («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (List a))
                        | _ =>
                          («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (List a)) : DamlLF.M (List a)) : DamlLF.M (List a)))))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.List:sortBy -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.sortBy : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) =>
      (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
        (match «ds1ᵥ» with
          | [] =>
            (DamlLF.pureM ([] : List a))
          | _ =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.foldBalanced1 DamlLF.defaultFuel)
                fun (p'12383 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((List a) → DamlLF.M a)))) =>
                (p'12383 (List a)))
              fun (a'12389 : (((List a) → DamlLF.M ((List a) → DamlLF.M (List a))) → DamlLF.M ((List (List a)) → DamlLF.M (List a)))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.mergeBy DamlLF.defaultFuel)
                    fun (p'12384 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))))) =>
                    (p'12384 a))
                  fun (a'12385 : ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                  (a'12385 «dsᵥ»))
                fun (a'12390 : ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Base.map a)
                      fun (g'12386 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((List a) → DamlLF.M (List b))))) =>
                      (g'12386 (List a)))
                    fun (a'12387 : ((a → DamlLF.M (List a)) → DamlLF.M ((List a) → DamlLF.M (List (List a))))) =>
                    (DamlLF.bindM
                      (a'12387 (fun («ds4ᵥ» : a) =>
                        (DamlLF.pureM («ds4ᵥ» :: ([] : List a)))))
                      fun (f'12388 : ((List a) → DamlLF.M (List (List a)))) =>
                      (f'12388 «ds1ᵥ»)))
                  fun (a'12391 : (List (List a))) =>
                  (DamlLF.bindM
                    (a'12389 a'12390)
                    fun (f'12392 : ((List (List a)) → DamlLF.M (List a))) =>
                    (f'12392 a'12391))))) : DamlLF.M (List a)))))))

/-- Daml-LF value DA.List:dedupSortBy -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.dedupSortBy : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («cmpᵥ» : (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List (List a)))
            fun (g'12393 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a_r15 : Type) [DamlLF.DamlType a_r15], DamlLF.M (((List (List a)) → DamlLF.M c) → DamlLF.M ((a_r15 → DamlLF.M (List (List a))) → DamlLF.M (a_r15 → DamlLF.M c)))))) =>
            (g'12393 (List a)))
          fun (g'12394 : (∀ (a_r15 : Type) [DamlLF.DamlType a_r15], DamlLF.M (((List (List a)) → DamlLF.M (List a)) → DamlLF.M ((a_r15 → DamlLF.M (List (List a))) → DamlLF.M (a_r15 → DamlLF.M (List a)))))) =>
          (g'12394 (List a)))
        fun (a'12410 : (((List (List a)) → DamlLF.M (List a)) → DamlLF.M (((List a) → DamlLF.M (List (List a))) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.map (List a))
              fun (g'12395 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (((List a) → DamlLF.M b) → DamlLF.M ((List (List a)) → DamlLF.M (List b))))) =>
              (g'12395 a))
            fun (a'12396 : (((List a) → DamlLF.M a) → DamlLF.M ((List (List a)) → DamlLF.M (List a)))) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.head a)
              fun (a'12397 : ((List a) → DamlLF.M a)) =>
              (a'12396 a'12397)))
          fun (a'12411 : ((List (List a)) → DamlLF.M (List a))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List a))
                  fun (g'12398 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a_r16 : Type) [DamlLF.DamlType a_r16], DamlLF.M (((List a) → DamlLF.M c) → DamlLF.M ((a_r16 → DamlLF.M (List a)) → DamlLF.M (a_r16 → DamlLF.M c)))))) =>
                  (g'12398 (List (List a))))
                fun (g'12399 : (∀ (a_r16 : Type) [DamlLF.DamlType a_r16], DamlLF.M (((List a) → DamlLF.M (List (List a))) → DamlLF.M ((a_r16 → DamlLF.M (List a)) → DamlLF.M (a_r16 → DamlLF.M (List (List a))))))) =>
                (g'12399 (List a)))
              fun (a'12406 : (((List a) → DamlLF.M (List (List a))) → DamlLF.M (((List a) → DamlLF.M (List a)) → DamlLF.M ((List a) → DamlLF.M (List (List a)))))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.groupBy DamlLF.defaultFuel)
                    fun (p'12400 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M (List (List a)))))) =>
                    (p'12400 a))
                  fun (a'12404 : ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M (List (List a))))) =>
                  (a'12404 (fun («xᵥ» : a) =>
                    (DamlLF.pureM (fun («yᵥ» : a) =>
                      (DamlLF.bindM
                        LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_dedupSortBy_1»
                        fun (a'12402 : (LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering → DamlLF.M Bool)) =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            («cmpᵥ» «xᵥ»)
                            fun (f'12401 : (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) =>
                            (f'12401 «yᵥ»))
                          fun (a'12403 : LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) =>
                          (a'12402 a'12403))))))))
                fun (a'12407 : ((List a) → DamlLF.M (List (List a)))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.sortBy a)
                    fun (a'12405 : ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                    (a'12405 «cmpᵥ»))
                  fun (a'12408 : ((List a) → DamlLF.M (List a))) =>
                  (DamlLF.bindM
                    (a'12406 a'12407)
                    fun (f'12409 : (((List a) → DamlLF.M (List a)) → DamlLF.M ((List a) → DamlLF.M (List (List a))))) =>
                    (f'12409 a'12408)))))
            fun (a'12412 : ((List a) → DamlLF.M (List (List a)))) =>
            (DamlLF.bindM
              (a'12410 a'12411)
              fun (f'12413 : (((List a) → DamlLF.M (List (List a))) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
              (f'12413 a'12412))))))))

/-- Daml-LF value DA.List:dedupSort -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.dedupSort : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a)) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.dedupSortBy a)
        fun (a'12414 : ((a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
        (DamlLF.bindM
          ((DamlLF.LFStruct.S3.m_compare «$$dOrdᵥ») ())
          fun (a'12415 : (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) =>
          (a'12414 a'12415))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_checkFeeAllocationControllersAreExactly_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_1» : DamlLF.M ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)) :=
  (DamlLF.bindM
    (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.dedupSort DamlLF.Party)
    fun (a'12416 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fOrdParty» DamlLF.defaultFuel)
      fun (a'12417 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord DamlLF.Party)) =>
      (a'12416 a'12417)))

/-- Daml-LF value DA.Internal.Prelude:foldl -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.foldl : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((b → DamlLF.M (a → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((List a) → DamlLF.M b))))) :=
  (fun (b : Type) [DamlLF.DamlType b] =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (x'12418 : (b → DamlLF.M (a → DamlLF.M b))) =>
        (DamlLF.pureM (fun (x'12419 : b) =>
          (DamlLF.pureM (fun (x'12420 : (List a)) =>
            (DamlLF.Builtin.foldl (α := a) (β := b) x'12418 x'12419 x'12420))))))))))

/-- Daml-LF value DA.Internal.Prelude:any -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.any : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M Bool))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M Bool)) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.foldl Bool)
          fun (g'12421 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((Bool → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M (Bool → DamlLF.M ((List a) → DamlLF.M Bool))))) =>
          (g'12421 a))
        fun (a'12422 : ((Bool → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M (Bool → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
        (DamlLF.bindM
          (a'12422 (fun («bᵥ» : Bool) =>
            (DamlLF.pureM (fun («xᵥ» : a) =>
              (match «bᵥ» with
                | true =>
                  (DamlLF.pureM true)
                | false =>
                  («fᵥ» «xᵥ») : DamlLF.M Bool)))))
          fun (f'12423 : (Bool → DamlLF.M ((List a) → DamlLF.M Bool))) =>
          (f'12423 false))))))

/-- Daml-LF value DA.Internal.Prelude:elem -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.elem : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((List a) → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.any a)
          fun (a'12426 : ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M Bool))) =>
          (a'12426 (fun («dsᵥ» : a) =>
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                fun (f'12424 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                (f'12424 «dsᵥ»))
              fun (f'12425 : (a → DamlLF.M Bool)) =>
              (f'12425 «xᵥ»))))))))))

/-- Daml-LF value DA.Internal.Prelude:notElem -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.notElem : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((List a) → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» Bool)
              fun (g'12427 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((Bool → DamlLF.M c) → DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M (a → DamlLF.M c)))))) =>
              (g'12427 Bool))
            fun (g'12428 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((Bool → DamlLF.M Bool) → DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M (a → DamlLF.M Bool))))) =>
            (g'12428 (List a)))
          fun (a'12431 : ((Bool → DamlLF.M Bool) → DamlLF.M (((List a) → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.elem a)
              fun (a'12429 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
              (DamlLF.bindM
                (a'12429 «$$dEqᵥ»)
                fun (f'12430 : (a → DamlLF.M ((List a) → DamlLF.M Bool))) =>
                (f'12430 «xᵥ»)))
            fun (a'12432 : ((List a) → DamlLF.M Bool)) =>
            (DamlLF.bindM
              (a'12431 LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not)
              fun (f'12433 : (((List a) → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M Bool))) =>
              (f'12433 a'12432)))))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_checkFeeAllocationControllersAreExactly_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_2» : DamlLF.M (DamlLF.Party → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool)) :=
  (DamlLF.bindM
    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.notElem DamlLF.Party)
    fun (a'12434 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party) → DamlLF.M (DamlLF.Party → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqParty» DamlLF.defaultFuel)
      fun (a'12435 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party)) =>
      (a'12434 a'12435)))

/-- Daml-LF value DA.Internal.Exception:$$fHasFromAnyExceptionAssertionFailed -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasFromAnyExceptionAssertionFailed» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) :=
  (DamlLF.LFStruct.S11.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («xᵥ» : DamlLF.AnyException) =>
      (DamlLF.pureM (if «xᵥ».exceptionType == "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed" then some (@LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.mk «xᵥ».message) else none))))) : (DamlLF.LFStruct.S11 (Unit → DamlLF.M (DamlLF.AnyException → DamlLF.M (Option LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)))))

/-- Daml-LF value DA.Internal.Exception:$$cmessage3 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$cmessage3» : (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M String) :=
  (fun («dsᵥ» : LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) =>
    (DamlLF.pureM (@LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message «dsᵥ»)))

/-- Daml-LF value DA.Internal.Exception:$$fHasMessageAssertionFailed -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasMessageAssertionFailed» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) :=
  (DamlLF.LFStruct.S9.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$cmessage3»)) : (DamlLF.LFStruct.S9 (Unit → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M String))))

/-- Daml-LF value DA.Internal.Exception:$$$$sc_$$fHasThrowAssertionFailed_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$$$sc_$$fHasThrowAssertionFailed_1» : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M t)) :=
  (fun (t : Type) [DamlLF.DamlType t] =>
    (DamlLF.pureM (fun («xᵥ» : LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) =>
      (DamlLF.failM (DamlLF.DamlError.thrown "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed" (@LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message «xᵥ»)) : DamlLF.M t))))

/-- Daml-LF value DA.Internal.Exception:$$fHasThrowAssertionFailed -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasThrowAssertionFailed» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) :=
  (DamlLF.LFStruct.S8.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$$$sc_$$fHasThrowAssertionFailed_1»)) : (DamlLF.LFStruct.S8 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M t)))))

/-- Daml-LF value DA.Internal.Exception:$$fHasToAnyExceptionAssertionFailed -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasToAnyExceptionAssertionFailed» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) :=
  (DamlLF.LFStruct.S10.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM (fun («xᵥ» : LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) =>
      (DamlLF.pureM ({ exceptionType := "daml-prim-DA-Exception-AssertionFailed:DA.Exception.AssertionFailed:AssertionFailed", message := (@LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.message «xᵥ») } : DamlLF.AnyException))))) : (DamlLF.LFStruct.S10 (Unit → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M DamlLF.AnyException))))

/-- Daml-LF value DA.Internal.Assert:$$$$sc_$$cassertFail_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$$$sc_$$cassertFail_1» : (DamlLF.LFStruct.S7 (DamlLF.LFStruct.S8 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M t)))) (DamlLF.LFStruct.S9 (Unit → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M String))) (DamlLF.LFStruct.S10 (Unit → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M DamlLF.AnyException))) (DamlLF.LFStruct.S11 (Unit → DamlLF.M (DamlLF.AnyException → DamlLF.M (Option LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed))))) :=
  (DamlLF.LFStruct.S7.mk LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasThrowAssertionFailed» LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasMessageAssertionFailed» LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasToAnyExceptionAssertionFailed» LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$fHasFromAnyExceptionAssertionFailed» : (DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)))

/-- Daml-LF value DA.Internal.Exception:$$cthrow -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$cthrow» : (∀ (e : Type) [DamlLF.DamlType e], DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M ((DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException e)) → DamlLF.M (e → DamlLF.M (DamlLF.Update t))))) :=
  (fun (e : Type) [DamlLF.DamlType e] =>
    (DamlLF.pureM (fun (t : Type) [DamlLF.DamlType t] =>
      (DamlLF.pureM (fun («$$d$u0028$u0025$u002c$u002c$u002c$u0025$u0029ᵥ» : (DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException e) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException e))) =>
        (let «$$dHasThrowᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow e) :=
          (DamlLF.LFStruct.S7.s_1 «$$d$u0028$u0025$u002c$u002c$u002c$u0025$u0029ᵥ»);
          (DamlLF.pureM (fun («e1ᵥ» : e) =>
            (DamlLF.pureM ((pure () : DamlLF.Update Unit) >>= fun («dsᵥ» : Unit) =>
              (DamlLF.Ledger.ofM
                (DamlLF.bindM
                  (DamlLF.bindM
                    ((DamlLF.LFStruct.S8.m_throwPure «$$dHasThrowᵥ») ())
                    fun (p'12436 : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (e → DamlLF.M t))) =>
                    (p'12436 (DamlLF.Update t)))
                  fun (a'12437 : (e → DamlLF.M (DamlLF.Update t))) =>
                  (a'12437 «e1ᵥ»)) >>= fun update => update)))))))))))

/-- Daml-LF value DA.Internal.Assert:$$cassertFail -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$cassertFail» : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (DamlLF.Update t))) :=
  (fun (t : Type) [DamlLF.DamlType t] =>
    (let «$$d$u0028$u0025$u002c$u002c$u002c$u0025$u0029ᵥ» : (DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)) :=
      LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$$$sc_$$cassertFail_1»;
      (DamlLF.pureM (fun («msgᵥ» : String) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.«$$cthrow» LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)
            fun (g'12438 : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M ((DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)) → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M (DamlLF.Update t))))) =>
            (g'12438 t))
          fun (a'12439 : ((DamlLF.LFStruct.S7 (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed) (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed)) → DamlLF.M (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M (DamlLF.Update t)))) =>
          (DamlLF.bindM
            (a'12439 «$$d$u0028$u0025$u002c$u002c$u002c$u0025$u0029ᵥ»)
            fun (f'12440 : (LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed → DamlLF.M (DamlLF.Update t))) =>
            (f'12440 (@LF_daml_prim_DA_Exception_AssertionFailed_1_0_0_6da1f43a.DA.Exception.AssertionFailed.AssertionFailed.mk «msgᵥ»))))))))

/-- Daml-LF value DA.Internal.LF:$$$$sc_$$fActionUpdate_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fActionUpdate_1» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((a → DamlLF.M (DamlLF.Update b)) → DamlLF.M (DamlLF.Update b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («v1ᵥ» : (DamlLF.Update a)) =>
        (DamlLF.pureM (fun («v2ᵥ» : (a → DamlLF.M (DamlLF.Update b))) =>
          (DamlLF.pureM («v1ᵥ» >>= fun («v3ᵥ» : a) =>
            (DamlLF.Ledger.ofM
              («v2ᵥ» «v3ᵥ») >>= fun update => update))))))))))

/-- Daml-LF value DA.Internal.LF:$$$$sc_$$fApplicativeUpdate_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fApplicativeUpdate_1» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (DamlLF.Update a))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («v1ᵥ» : a) =>
      (DamlLF.pureM (pure «v1ᵥ» : DamlLF.Update a)))))

/-- Daml-LF value DA.Internal.Prelude:identity -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.identity : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M a)) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («xᵥ» : a) =>
      (DamlLF.pureM «xᵥ»))))

/-- Daml-LF value DA.Internal.Prelude:$$dm$u002a$u003e -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dm$u002a$u003e» : (∀ (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)), DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f b))))))) :=
  (fun (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)) =>
    (DamlLF.pureM (fun («$$dApplicativeᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f)) =>
      (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
        (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
          (DamlLF.bindM
            ((DamlLF.LFStruct.S591.s_1 «$$dApplicativeᵥ») ())
            fun («$$dFunctorᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f)) =>
            (DamlLF.pureM (fun («a1ᵥ» : (f a)) =>
              (DamlLF.pureM (fun («a2ᵥ» : (f b)) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    ((DamlLF.LFStruct.S591.«m_$u003c$u002a$u003e» «$$dApplicativeᵥ») ())
                    fun (p'12441 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f (a → DamlLF.M b)) → DamlLF.M ((f a) → DamlLF.M (f b)))))) =>
                    (DamlLF.bindM
                      (p'12441 b)
                      fun (g'12442 : (∀ (b_r17 : Type) [DamlLF.DamlType b_r17], DamlLF.M ((f (b → DamlLF.M b_r17)) → DamlLF.M ((f b) → DamlLF.M (f b_r17))))) =>
                      (g'12442 b)))
                  fun (a'12448 : ((f (b → DamlLF.M b)) → DamlLF.M ((f b) → DamlLF.M (f b)))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        ((DamlLF.LFStruct.S595.«m_$u003c$$» «$$dFunctorᵥ») ())
                        fun (p'12443 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a)))))) =>
                        (DamlLF.bindM
                          (p'12443 (b → DamlLF.M b))
                          fun (g'12444 : (∀ (b_r18 : Type) [DamlLF.DamlType b_r18], DamlLF.M ((b → DamlLF.M b) → DamlLF.M ((f b_r18) → DamlLF.M (f (b → DamlLF.M b)))))) =>
                          (g'12444 a)))
                      fun (a'12445 : ((b → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f (b → DamlLF.M b))))) =>
                      (DamlLF.bindM
                        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.identity b)
                        fun (a'12446 : (b → DamlLF.M b)) =>
                        (DamlLF.bindM
                          (a'12445 a'12446)
                          fun (f'12447 : ((f a) → DamlLF.M (f (b → DamlLF.M b)))) =>
                          (f'12447 «a1ᵥ»))))
                    fun (a'12449 : (f (b → DamlLF.M b))) =>
                    (DamlLF.bindM
                      (a'12448 a'12449)
                      fun (f'12450 : ((f b) → DamlLF.M (f b))) =>
                      (f'12450 «a2ᵥ»))))))))))))))))

/-- Daml-LF value DA.Internal.LF:$$c$u003c$u002a$u003e -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$u002a$u003e» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update (a → DamlLF.M b)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M (DamlLF.Update b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («fᵥ» : (DamlLF.Update (a → DamlLF.M b))) =>
        (DamlLF.pureM (fun («xᵥ» : (DamlLF.Update a)) =>
          (DamlLF.pureM («fᵥ» >>= fun («f2ᵥ» : (a → DamlLF.M b)) =>
            («xᵥ» >>= fun («x2ᵥ» : a) =>
              (DamlLF.Ledger.ofM
                («f2ᵥ» «x2ᵥ»))))))))))))

/-- Daml-LF value GHC.Base:const -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.const : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M (b → DamlLF.M a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.pureM (fun («dsᵥ» : b) =>
          (DamlLF.pureM «xᵥ»))))))))

/-- Daml-LF value DA.Internal.Prelude:$$dm$u003c$u002a -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dm$u003c$u002a» : (∀ (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)), DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f a))))))) :=
  (fun (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)) =>
    (DamlLF.pureM (fun («$$dApplicativeᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f)) =>
      (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
        (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
          (DamlLF.bindM
            (DamlLF.bindM
              ((DamlLF.LFStruct.S591.m_liftA2 «$$dApplicativeᵥ») ())
              fun (p'12451 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c)))))))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (p'12451 a)
                  fun (g'12452 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c))))))) =>
                  (g'12452 b))
                fun (g'12453 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c)))))) =>
                (g'12453 a)))
            fun (a'12455 : ((a → DamlLF.M (b → DamlLF.M a)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f a))))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.const a)
                fun (g'12454 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M (b → DamlLF.M a)))) =>
                (g'12454 b))
              fun (a'12456 : (a → DamlLF.M (b → DamlLF.M a))) =>
              (a'12455 a'12456))))))))))

/-- Daml-LF value DA.Internal.Prelude:$$dmliftA2 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dmliftA2» : (∀ (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)), DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c))))))))) :=
  (fun (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)) =>
    (DamlLF.pureM (fun («$$dApplicativeᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative f)) =>
      (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
        (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
          (DamlLF.pureM (fun (c : Type) [DamlLF.DamlType c] =>
            (DamlLF.bindM
              ((DamlLF.LFStruct.S591.s_1 «$$dApplicativeᵥ») ())
              fun («$$dFunctorᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f)) =>
              (DamlLF.pureM (fun («f1ᵥ» : (a → DamlLF.M (b → DamlLF.M c))) =>
                (DamlLF.pureM (fun («xᵥ» : (f a)) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      ((DamlLF.LFStruct.S591.«m_$u003c$u002a$u003e» «$$dApplicativeᵥ») ())
                      fun (p'12457 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f (a → DamlLF.M b)) → DamlLF.M ((f a) → DamlLF.M (f b)))))) =>
                      (DamlLF.bindM
                        (p'12457 b)
                        fun (g'12458 : (∀ (b_r19 : Type) [DamlLF.DamlType b_r19], DamlLF.M ((f (b → DamlLF.M b_r19)) → DamlLF.M ((f b) → DamlLF.M (f b_r19))))) =>
                        (g'12458 c)))
                    fun (a'12463 : ((f (b → DamlLF.M c)) → DamlLF.M ((f b) → DamlLF.M (f c)))) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          ((DamlLF.LFStruct.S595.m_fmap «$$dFunctorᵥ») ())
                          fun (p'12459 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b)))))) =>
                          (DamlLF.bindM
                            (p'12459 a)
                            fun (g'12460 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b))))) =>
                            (g'12460 (b → DamlLF.M c))))
                        fun (a'12461 : ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M (f (b → DamlLF.M c))))) =>
                        (DamlLF.bindM
                          (a'12461 «f1ᵥ»)
                          fun (f'12462 : ((f a) → DamlLF.M (f (b → DamlLF.M c)))) =>
                          (f'12462 «xᵥ»)))
                      fun (a'12464 : (f (b → DamlLF.M c))) =>
                      (a'12463 a'12464)))))))))))))))))

/-- Daml-LF value GHC.Base:$$dm$u003c$$ -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$$dm$u003c$$» : (∀ (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)), DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a))))))) :=
  (fun (f : (Type → Type)) («f$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (f x0)) =>
    (DamlLF.pureM (fun («$$dFunctorᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f)) =>
      (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
        (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (b → DamlLF.M a))
                fun (g'12465 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a_r20 : Type) [DamlLF.DamlType a_r20], DamlLF.M (((b → DamlLF.M a) → DamlLF.M c) → DamlLF.M ((a_r20 → DamlLF.M (b → DamlLF.M a)) → DamlLF.M (a_r20 → DamlLF.M c)))))) =>
                (g'12465 ((f b) → DamlLF.M (f a))))
              fun (g'12466 : (∀ (a_r20 : Type) [DamlLF.DamlType a_r20], DamlLF.M (((b → DamlLF.M a) → DamlLF.M ((f b) → DamlLF.M (f a))) → DamlLF.M ((a_r20 → DamlLF.M (b → DamlLF.M a)) → DamlLF.M (a_r20 → DamlLF.M ((f b) → DamlLF.M (f a))))))) =>
              (g'12466 a))
            fun (a'12470 : (((b → DamlLF.M a) → DamlLF.M ((f b) → DamlLF.M (f a))) → DamlLF.M ((a → DamlLF.M (b → DamlLF.M a)) → DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a)))))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S595.m_fmap «$$dFunctorᵥ») ())
                fun (p'12467 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b)))))) =>
                (DamlLF.bindM
                  (p'12467 b)
                  fun (g'12468 : (∀ (b_r21 : Type) [DamlLF.DamlType b_r21], DamlLF.M ((b → DamlLF.M b_r21) → DamlLF.M ((f b) → DamlLF.M (f b_r21))))) =>
                  (g'12468 a)))
              fun (a'12471 : ((b → DamlLF.M a) → DamlLF.M ((f b) → DamlLF.M (f a)))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.const a)
                  fun (g'12469 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M (b → DamlLF.M a)))) =>
                  (g'12469 b))
                fun (a'12472 : (a → DamlLF.M (b → DamlLF.M a))) =>
                (DamlLF.bindM
                  (a'12470 a'12471)
                  fun (f'12473 : ((a → DamlLF.M (b → DamlLF.M a)) → DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a))))) =>
                  (f'12473 a'12472))))))))))))

/-- Daml-LF value DA.Internal.LF:$$cfmap -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cfmap» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((DamlLF.Update a) → DamlLF.M (DamlLF.Update b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M b)) =>
        (DamlLF.pureM (fun («xᵥ» : (DamlLF.Update a)) =>
          (DamlLF.pureM («xᵥ» >>= fun («vᵥ» : a) =>
            (DamlLF.Ledger.ofM
              («fᵥ» «vᵥ»)))))))))))

mutual
/-- Daml-LF value DA.Internal.LF:$$c$u003c$$ -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$$» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$$dm$u003c$$» DamlLF.Update (fun _ _ => inferInstance))
            fun (a'12474 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor DamlLF.Update) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))))) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fFunctorUpdate» fuel)
              fun (a'12475 : (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor DamlLF.Update)) =>
              (a'12474 a'12475)))
          fun (p'12476 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a)))))) =>
          (DamlLF.bindM
            (p'12476 a)
            fun (g'12477 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))) =>
            (g'12477 b)))))))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$fFunctorUpdate -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fFunctorUpdate» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor DamlLF.Update) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S595.mk (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$$» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cfmap»)) : (DamlLF.LFStruct.S595 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((DamlLF.Update a) → DamlLF.M (DamlLF.Update b)))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.Internal.LF:$$cp1Applicative -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cp1Applicative» : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor DamlLF.Update) :=
  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fFunctorUpdate» DamlLF.defaultFuel)

mutual
/-- Daml-LF value DA.Internal.LF:$$$$sc_$$cliftA2_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$cliftA2_1» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c))))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dmliftA2» DamlLF.Update (fun _ _ => inferInstance))
      fun (a'12478 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c))))))))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate» fuel)
        fun (a'12479 : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update)) =>
        (a'12478 a'12479)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$cliftA2 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cliftA2» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c))))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun (c : Type) [DamlLF.DamlType c] =>
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$cliftA2_1» fuel)
            fun (p'12480 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c)))))))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (p'12480 a)
                fun (g'12481 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c))))))) =>
                (g'12481 b))
              fun (g'12482 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c)))))) =>
              (g'12482 c)))))))))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$$$sc_$$c$u003c$u002a_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$c$u003c$u002a_1» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dm$u003c$u002a» DamlLF.Update (fun _ _ => inferInstance))
      fun (a'12483 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate» fuel)
        fun (a'12484 : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update)) =>
        (a'12483 a'12484)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$c$u003c$u002a -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$u002a» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$c$u003c$u002a_1» fuel)
          fun (p'12485 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a)))))) =>
          (DamlLF.bindM
            (p'12485 a)
            fun (g'12486 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a))))) =>
            (g'12486 b)))))))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$c$u002a$u003e -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u002a$u003e» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update b))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$dm$u002a$u003e» DamlLF.Update (fun _ _ => inferInstance))
            fun (a'12487 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update) → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update b))))))) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate» fuel)
              fun (a'12488 : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update)) =>
              (a'12487 a'12488)))
          fun (p'12489 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update b)))))) =>
          (DamlLF.bindM
            (p'12489 a)
            fun (g'12490 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update b))))) =>
            (g'12490 b)))))))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$fApplicativeUpdate -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate» (fuel : Nat) : DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S591.mk (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u002a$u003e» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$u002a» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$c$u003c$u002a$u003e»)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cliftA2» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fApplicativeUpdate_1»)) (fun («_ᵥ» : Unit) =>
      LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cp1Applicative») : (DamlLF.LFStruct.S591 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update (a → DamlLF.M b)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M (DamlLF.Update b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((DamlLF.Update a) → DamlLF.M ((DamlLF.Update b) → DamlLF.M (DamlLF.Update c)))))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (DamlLF.Update a)))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor DamlLF.Update)))))
termination_by structural fuel
end

/-- Daml-LF value DA.Internal.LF:$$cp1Action -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cp1Action» : DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update) :=
  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fApplicativeUpdate» DamlLF.defaultFuel)

/-- Daml-LF value DA.Internal.LF:$$fActionUpdate -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fActionUpdate» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action DamlLF.Update) :=
  (DamlLF.LFStruct.S590.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fActionUpdate_1»)) (fun («_ᵥ» : Unit) =>
    LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cp1Action») : (DamlLF.LFStruct.S590 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.Update a) → DamlLF.M ((a → DamlLF.M (DamlLF.Update b)) → DamlLF.M (DamlLF.Update b)))))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative DamlLF.Update))))

/-- Daml-LF value DA.Internal.Assert:$$fCanAssertUpdate -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert DamlLF.Update) :=
  (DamlLF.LFStruct.S593.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$cassertFail»)) (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fActionUpdate»)) : (DamlLF.LFStruct.S593 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (DamlLF.Update t)))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action DamlLF.Update))))

/-- Daml-LF value DA.Internal.Assert:assertMsg -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg : (∀ (m : (Type → Type)) («m$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (m x0)), DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert m) → DamlLF.M (String → DamlLF.M (Bool → DamlLF.M (m Unit))))) :=
  (fun (m : (Type → Type)) («m$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (m x0)) =>
    (DamlLF.pureM (fun («$$dCanAssertᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert m)) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            ((DamlLF.LFStruct.S593.s_1 «$$dCanAssertᵥ») ())
            fun (s'12491 : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action m)) =>
            (DamlLF.pureM (DamlLF.LFStruct.S590.s_1 s'12491)))
          fun (a'12492 : (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative m))) =>
          (a'12492 ()))
        fun («$$dApplicativeᵥ» : (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative m)) =>
        (DamlLF.pureM (fun («msgᵥ» : String) =>
          (DamlLF.pureM (fun («bᵥ» : Bool) =>
            (match «bᵥ» with
              | true =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    ((DamlLF.LFStruct.S591.m_pure «$$dApplicativeᵥ») ())
                    fun (p'12493 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (m a)))) =>
                    (p'12493 Unit))
                  fun (a'12494 : (Unit → DamlLF.M (m Unit))) =>
                  (a'12494 ()))
              | false =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    ((DamlLF.LFStruct.S593.m_assertFail «$$dCanAssertᵥ») ())
                    fun (p'12495 : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (m t)))) =>
                    (p'12495 Unit))
                  fun (a'12496 : (String → DamlLF.M (m Unit))) =>
                  (a'12496 «msgᵥ»)) : DamlLF.M (m Unit))))))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_checkFeeAllocationControllersAreExactly_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_3» : DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit)) :=
  (DamlLF.bindM
    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg DamlLF.Update (fun _ _ => inferInstance))
    fun (a'12497 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert DamlLF.Update) → DamlLF.M (String → DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit))))) =>
    (DamlLF.bindM
      (a'12497 LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate»)
      fun (f'12498 : (String → DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit)))) =>
      (f'12498 "fee allocation controllers include guardianGovernance")))

/-- Daml-LF value GHC.Classes:eqList -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.eqList : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (x'12499 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
      (DamlLF.pureM (fun (x'12500 : (List a)) =>
        (DamlLF.pureM (fun (x'12501 : (List a)) =>
          (DamlLF.Builtin.equalList (α := a) x'12499 x'12500 x'12501))))))))

/-- Daml-LF value GHC.Classes:$$c$u003d$u003d3 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d3» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.eqList a)
        fun (a'12502 : ((a → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
        (DamlLF.bindM
          ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
          fun (a'12503 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
          (a'12502 a'12503))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_checkFeeAllocationControllersAreExactly_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_4» : DamlLF.M ((List DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool)) :=
  (DamlLF.bindM
    (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d3» DamlLF.Party)
    fun (a'12504 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fEqParty» DamlLF.defaultFuel)
      fun (a'12505 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq DamlLF.Party)) =>
      (a'12504 a'12505)))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_checkFeeAllocationControllersAreExactly_5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_5» : DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit)) :=
  (DamlLF.bindM
    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.assertMsg DamlLF.Update (fun _ _ => inferInstance))
    fun (a'12506 : ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert DamlLF.Update) → DamlLF.M (String → DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit))))) =>
    (DamlLF.bindM
      (a'12506 LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$fCanAssertUpdate»)
      fun (f'12507 : (String → DamlLF.M (Bool → DamlLF.M (DamlLF.Update Unit)))) =>
      (f'12507 "fee allocation controllers are not exactly the payer and the fee recipient")))

/-- Daml-LF value Wormhole.Core.Fees:checkFeeAllocationControllersAreExactly -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.checkFeeAllocationControllersAreExactly : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification → DamlLF.M (DamlLF.Update Unit))) :=
  (fun («partiesᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties) =>
    (DamlLF.pureM (fun («allocationSpecᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification) =>
      (DamlLF.bindM
        (DamlLF.bindM
          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_1»
          fun (a'12508 : ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party))) =>
          (a'12508 ((@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.SettlementInfo.executor (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.settlement «allocationSpecᵥ»)) :: (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.sender (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg «allocationSpecᵥ»)) :: (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.TransferLeg.receiver (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification.transferLeg «allocationSpecᵥ»)) :: ([] : List DamlLF.Party))))
        fun («allocationControllersᵥ» : (List DamlLF.Party)) =>
        (DamlLF.pureM ((DamlLF.Ledger.ofM
          (DamlLF.bindM
            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_3»
            fun (a'12511 : (Bool → DamlLF.M (DamlLF.Update Unit))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_2»
                fun (a'12509 : (DamlLF.Party → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool))) =>
                (DamlLF.bindM
                  (a'12509 (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.guardianGovernance «partiesᵥ»))
                  fun (f'12510 : ((List DamlLF.Party) → DamlLF.M Bool)) =>
                  (f'12510 «allocationControllersᵥ»)))
              fun (a'12512 : Bool) =>
              (a'12511 a'12512))) >>= fun update => update) >>= fun («_ᵥ» : Unit) =>
          (DamlLF.Ledger.ofM
            (DamlLF.bindM
              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_5»
              fun (a'12517 : (Bool → DamlLF.M (DamlLF.Update Unit))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_4»
                  fun (a'12514 : ((List DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M Bool))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_checkFeeAllocationControllersAreExactly_1»
                      fun (a'12513 : ((List DamlLF.Party) → DamlLF.M (List DamlLF.Party))) =>
                      (a'12513 ((@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.payer «partiesᵥ») :: (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties.feeRecipient «partiesᵥ») :: ([] : List DamlLF.Party))))
                    fun (a'12515 : (List DamlLF.Party)) =>
                    (DamlLF.bindM
                      (a'12514 «allocationControllersᵥ»)
                      fun (f'12516 : ((List DamlLF.Party) → DamlLF.M Bool)) =>
                      (f'12516 a'12515))))
                fun (a'12518 : Bool) =>
                (a'12517 a'12518))) >>= fun update => update)))))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$$$sc_$$cexercise1_1 -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$$$sc_$$cexercise1_1» : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) :=
  (fun («thisᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
      (DamlLF.pureM (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation.«$choice_Allocation_ExecuteTransfer».exercise «thisᵥ» «argᵥ»)))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$c_toInterface -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$c_toInterface» : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) :=
  (fun («thisᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
    (DamlLF.pureM «thisᵥ»))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$fHasToInterfaceAllocationAllocation -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasToInterfaceAllocationAllocation» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) :=
  (DamlLF.LFStruct.S602.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$c_toInterface»)) : (DamlLF.LFStruct.S602 (Unit → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))))

/-- Daml-LF value DA.Internal.LF:coerceContractId -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.LF.coerceContractId : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.ContractId a) → DamlLF.M (DamlLF.ContractId b)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun (x'12519 : (DamlLF.ContractId a)) =>
        (DamlLF.Builtin.coerceContractId (α := a) (β := b) x'12519))))))

/-- Daml-LF value DA.Internal.Interface:toInterfaceContractId -/
def LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.toInterfaceContractId : (∀ (i : Type) [DamlLF.DamlType i], DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface t i) → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.ContractId i))))) :=
  (fun (i : Type) [DamlLF.DamlType i] =>
    (DamlLF.pureM (fun (t : Type) [DamlLF.DamlType t] =>
      (DamlLF.pureM (fun («$$dHasToInterfaceᵥ» : (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface t i)) =>
        (DamlLF.bindM
          (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.LF.coerceContractId t)
          fun (g'12520 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.ContractId b)))) =>
          (g'12520 i)))))))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$$$sc_$$cexercise_1 -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$$$sc_$$cexercise_1» : DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.toInterfaceContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)
      fun (g'12521 : (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface t LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))))) =>
      (g'12521 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))
    fun (a'12522 : ((LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)))) =>
    (a'12522 LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$fHasToInterfaceAllocationAllocation»))

/-- Daml-LF value Splice.Api.Token.AllocationV1:$$cexercise1 -/
def LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$cexercise1» : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) :=
  (fun («cidᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
    (DamlLF.pureM (fun («argᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer) =>
      (DamlLF.bindM
        (DamlLF.bindM
          LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$$$sc_$$cexercise_1»
          fun (a'12523 : ((DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) → DamlLF.M (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation))) =>
          (a'12523 «cidᵥ»))
        fun (a'12524 : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)) =>
        (DamlLF.bindM
          (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$$$sc_$$cexercise1_1» a'12524)
          fun (f'12525 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) =>
          (f'12525 «argᵥ»))))))

/-- Daml-LF value Wormhole.Core.Fees:$$$$sc_FeeChargeAuthorityScope_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_FeeChargeAuthorityScope_4» : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation) =>
        (let «dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeParties :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.feeChargeParties «thisᵥ»);
          (let «ds1ᵥ» : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.allocationCid «thisᵥ»);
            (let «ds2ᵥ» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.extraArgs «thisᵥ»);
              (DamlLF.pureM ((DamlLF.Ledger.ofM
                (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_chargeFee_1» «ds1ᵥ») >>= fun update => update) >>= fun («allocationᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) =>
                ((DamlLF.Ledger.ofM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_chargeFee_2»
                        fun (a'12526 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation → DamlLF.M LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView)) =>
                        (a'12526 «allocationᵥ»))
                      fun (r'12527 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView) =>
                      (DamlLF.pureM (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation r'12527)))
                    fun (a'12528 : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification) =>
                    (DamlLF.bindM
                      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.checkFeeAllocationControllersAreExactly «dsᵥ»)
                      fun (f'12529 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification → DamlLF.M (DamlLF.Update Unit))) =>
                      (f'12529 a'12528))) >>= fun update => update) >>= fun («_ᵥ» : Unit) =>
                  ((DamlLF.Ledger.ofM
                    (DamlLF.bindM
                      (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.«$$cexercise1» «ds1ᵥ»)
                      fun (f'12530 : (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer → DamlLF.M (DamlLF.Update LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult))) =>
                      (f'12530 (@LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransfer.mk «ds2ᵥ»))) >>= fun update => update) >>= fun («ds6ᵥ» : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation_ExecuteTransferResult) =>
                    (pure () : DamlLF.Update Unit)))))))))))))

/-- Daml-LF body of Wormhole.Core.Fees:FeeChargeAuthorityScope.ExecuteFeeAllocation -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope.«$choice_ExecuteFeeAllocation».body : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope) =>
      (DamlLF.pureM (fun («argᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.«$$$$sc_FeeChargeAuthorityScope_4» «selfᵥ»)
            fun (f'12531 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.FeeChargeAuthorityScope → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12531 «thisᵥ»))
          fun (f'12532 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Fees.ExecuteFeeAllocation → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12532 «argᵥ»)))))))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_GuardianGovernanceReplayNode_8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_8» : ((DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («dsᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
      (DamlLF.pureM (fun («ds2ᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.pureM (pure () : DamlLF.Update Unit)))))))

/-- Daml-LF body of Wormhole.Core.Replay:GuardianGovernanceReplayNode.Archive -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$choice_Archive».body : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) :=
  (fun («selfᵥ» : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
    (DamlLF.pureM (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
      (DamlLF.pureM (fun («argᵥ» : LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_8» «selfᵥ»)
            fun (f'12533 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit)))) =>
            (f'12533 «thisᵥ»))
          fun (f'12534 : (LF_ghc_stdlib_DA_Internal_Template_1_0_0_9e70a8b3.DA.Internal.Template.Archive → DamlLF.M (DamlLF.Update Unit))) =>
          (f'12534 «argᵥ»)))))))

/-- Daml-LF value DA.Internal.Prelude:either -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.either : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M c) → DamlLF.M ((b → DamlLF.M c) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M c)))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (c : Type) [DamlLF.DamlType c] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M c)) =>
          (DamlLF.pureM (fun («dsᵥ» : (b → DamlLF.M c)) =>
            (DamlLF.pureM (fun («ds1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) =>
              (match «ds1ᵥ» with
                | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left «xᵥ» =>
                  («fᵥ» «xᵥ»)
                | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right «xᵥ» =>
                  («dsᵥ» «xᵥ») : DamlLF.M c))))))))))))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_GuardianGovernanceReplayNode_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_4» : DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.either String)
        fun (g'12535 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((b → DamlLF.M c) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b) → DamlLF.M c)))))) =>
        (g'12535 (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)))
      fun (g'12536 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((String → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) → DamlLF.M ((b → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)))))) =>
      (g'12536 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult))
    fun (a'12537 : ((String → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) → DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult))))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.«$$cassertFail» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)
      fun (a'12538 : (String → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$fApplicativeUpdate_1» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)
        fun (a'12539 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult))) =>
        (DamlLF.bindM
          (a'12537 a'12538)
          fun (f'12540 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult) → DamlLF.M (DamlLF.Update LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.TrieConsumeResult)))) =>
          (f'12540 a'12539)))))

/-- Daml-LF value Wormhole.Core.Replay:$$cobserver1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cobserver1» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (List DamlLF.Party)) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (DamlLF.pureM ([] : List DamlLF.Party)))

/-- Daml-LF observers of Wormhole.Core.Replay:GuardianGovernanceReplayNode -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$observers» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (List DamlLF.Party)) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cobserver1» «thisᵥ»))

/-- Daml-LF value GHC.Show:shows -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.shows : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.bindM
          (DamlLF.bindM
            ((DamlLF.LFStruct.S13.m_showsPrec «$$dShowᵥ») ())
            fun (f'12541 : (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))) =>
            (f'12541 (0 : Int)))
          fun (f'12542 : (a → DamlLF.M (String → DamlLF.M String))) =>
          (f'12542 «xᵥ»)))))))

/-- Daml-LF value GHC.Show:$$dmshow -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (a → DamlLF.M String))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
      (DamlLF.pureM (fun («xᵥ» : a) =>
        (DamlLF.bindM
          (LF_daml_prim_0_0_0_c83d3218.GHC.Show.shows a)
          fun (a'12543 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (a'12543 «$$dShowᵥ»)
              fun (f'12544 : (a → DamlLF.M (String → DamlLF.M String))) =>
              (f'12544 «xᵥ»))
            fun (f'12545 : (String → DamlLF.M String)) =>
            (f'12545 ""))))))))

/-- Daml-LF value GHC.Base:$u002b$u002b -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» : (String → DamlLF.M (String → DamlLF.M String)) :=
  (fun (x'12546 : String) =>
    (DamlLF.pureM (fun (x'12547 : String) =>
      (DamlLF.Builtin.appendText x'12546 x'12547))))

/-- Daml-LF value GHC.Show:$$$$sc_showList___1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showList___1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» "[]")

/-- Daml-LF value GHC.Show:$$$$sc_showList___2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showList___2» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» "[")

/-- Daml-LF value GHC.Show:$$$$sc_showl_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showl_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» "]")

/-- Daml-LF value GHC.Show:$$$$sc_showl_2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showl_2» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» ",")

mutual
/-- Daml-LF value GHC.Show:showl -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.showl (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (String → DamlLF.M String))) =>
        (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
          (DamlLF.pureM (fun («sᵥ» : String) =>
            (match «ds1ᵥ» with
              | [] =>
                (DamlLF.bindM
                  LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showl_1»
                  fun (a'12548 : (String → DamlLF.M String)) =>
                  (a'12548 «sᵥ»))
              | «yᵥ» :: «ysᵥ» =>
                (DamlLF.bindM
                  LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showl_2»
                  fun (a'12555 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showl fuel)
                          fun (p'12549 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))))) =>
                          (p'12549 a))
                        fun (a'12550 : ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (a'12550 «dsᵥ»)
                            fun (f'12551 : ((List a) → DamlLF.M (String → DamlLF.M String))) =>
                            (f'12551 «ysᵥ»))
                          fun (f'12552 : (String → DamlLF.M String)) =>
                          (f'12552 «sᵥ»)))
                      fun (a'12553 : String) =>
                      (DamlLF.bindM
                        («dsᵥ» «yᵥ»)
                        fun (f'12554 : (String → DamlLF.M String)) =>
                        (f'12554 a'12553)))
                    fun (a'12556 : String) =>
                    (a'12555 a'12556))) : DamlLF.M String)))))))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Show:showList__ -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.showList__ : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M (String → DamlLF.M String))) =>
      (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
        (DamlLF.pureM (fun («sᵥ» : String) =>
          (match «ds1ᵥ» with
            | [] =>
              (DamlLF.bindM
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showList___1»
                fun (a'12557 : (String → DamlLF.M String)) =>
                (a'12557 «sᵥ»))
            | «xᵥ» :: «xsᵥ» =>
              (DamlLF.bindM
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showList___2»
                fun (a'12564 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showl DamlLF.defaultFuel)
                        fun (p'12558 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))))) =>
                        (p'12558 a))
                      fun (a'12559 : ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (a'12559 «dsᵥ»)
                          fun (f'12560 : ((List a) → DamlLF.M (String → DamlLF.M String))) =>
                          (f'12560 «xsᵥ»))
                        fun (f'12561 : (String → DamlLF.M String)) =>
                        (f'12561 «sᵥ»)))
                    fun (a'12562 : String) =>
                    (DamlLF.bindM
                      («dsᵥ» «xᵥ»)
                      fun (f'12563 : (String → DamlLF.M String)) =>
                      (f'12563 a'12562)))
                  fun (a'12565 : String) =>
                  (a'12564 a'12565))) : DamlLF.M String))))))))

/-- Daml-LF value GHC.Show:$$dmshowList -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
      (DamlLF.pureM (fun («lsᵥ» : (List a)) =>
        (DamlLF.pureM (fun («sᵥ» : String) =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showList__ a)
            fun (a'12567 : ((a → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Show.shows a)
                fun (a'12566 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))) =>
                (a'12566 «$$dShowᵥ»))
              fun (a'12568 : (a → DamlLF.M (String → DamlLF.M String))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (a'12567 a'12568)
                  fun (f'12569 : ((List a) → DamlLF.M (String → DamlLF.M String))) =>
                  (f'12569 «lsᵥ»))
                fun (f'12570 : (String → DamlLF.M String)) =>
                (f'12570 «sᵥ»)))))))))))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003c -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  (fun («aᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («bᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (match «aᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «a2ᵥ» =>
          (match «bᵥ» with
            | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «b2ᵥ» =>
              (DamlLF.Builtin.less (α := String) «a2ᵥ» «b2ᵥ») : DamlLF.M Bool) : DamlLF.M Bool))))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003c$u003d12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c$u003d12» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  (fun («aᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («bᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c» «bᵥ»)
          fun (f'12571 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) =>
          (f'12571 «aᵥ»))
        fun (a'12572 : Bool) =>
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'12572)))))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003e$u003d12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003e$u003d12» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  (fun («aᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («bᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c» «aᵥ»)
          fun (f'12573 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) =>
          (f'12573 «bᵥ»))
        fun (a'12574 : Bool) =>
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'12574)))))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003e12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003e12» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  (fun («aᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («bᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c» «bᵥ»)
        fun (f'12575 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) =>
        (f'12575 «aᵥ»)))))

mutual
/-- Daml-LF value GHC.Classes:$$c$u002f$u003d17 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u002f$u003d17» (fuel : Nat) : DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» String)
      fun (a'12576 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String) → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqText» fuel)
        fun (a'12577 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String)) =>
        (a'12576 a'12577)))
termination_by structural fuel
/-- Daml-LF value GHC.Classes:$$fEqText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqText» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u002f$u003d17» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12578 : String) =>
        (DamlLF.pureM (fun (x'12579 : String) =>
          (DamlLF.Builtin.equal (α := String) x'12578 x'12579)))))) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))))))
termination_by structural fuel
end

mutual
/-- Daml-LF value GHC.Classes:$$cmin -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$cmin» (fuel : Nat) : DamlLF.M (String → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmin» String)
      fun (a'12580 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String) → DamlLF.M (String → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdText» fuel)
        fun (a'12581 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String)) =>
        (a'12580 a'12581)))
termination_by structural fuel
/-- Daml-LF value GHC.Classes:$$cmax -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$cmax» (fuel : Nat) : DamlLF.M (String → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmax» String)
      fun (a'12582 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String) → DamlLF.M (String → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdText» fuel)
        fun (a'12583 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String)) =>
        (a'12582 a'12583)))
termination_by structural fuel
/-- Daml-LF value GHC.Classes:$$fOrdText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdText» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S3.mk (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12584 : String) =>
        (DamlLF.pureM (fun (x'12585 : String) =>
          (DamlLF.Builtin.less (α := String) x'12584 x'12585)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12586 : String) =>
        (DamlLF.pureM (fun (x'12587 : String) =>
          (DamlLF.Builtin.lessEq (α := String) x'12586 x'12587)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12588 : String) =>
        (DamlLF.pureM (fun (x'12589 : String) =>
          (DamlLF.Builtin.greater (α := String) x'12588 x'12589)))))) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM (fun (x'12590 : String) =>
        (DamlLF.pureM (fun (x'12591 : String) =>
          (DamlLF.Builtin.greaterEq (α := String) x'12590 x'12591)))))) (fun («_ᵥ» : Unit) =>
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$ccompare17» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$cmax» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$cmin» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqText» DamlLF.defaultFuel)) : (DamlLF.LFStruct.S3 (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M Bool))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (String → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String)))))
termination_by structural fuel
/-- Daml-LF value GHC.Classes:$$ccompare17 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$ccompare17» (fuel : Nat) : DamlLF.M (String → DamlLF.M (String → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmcompare» String)
      fun (a'12592 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String) → DamlLF.M (String → DamlLF.M (String → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)))) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fOrdText» fuel)
        fun (a'12593 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord String)) =>
        (a'12592 a'12593)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Bytes:$$ccompare -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$ccompare» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) :=
  (fun («aᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («bᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (match «aᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «a2ᵥ» =>
          (match «bᵥ» with
            | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «b2ᵥ» =>
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$ccompare17» DamlLF.defaultFuel)
                fun (a'12594 : (String → DamlLF.M (String → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) =>
                (DamlLF.bindM
                  (a'12594 «a2ᵥ»)
                  fun (f'12595 : (String → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering)) =>
                  (f'12595 «b2ᵥ»))) : DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering) : DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003d$u003d13 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d13» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (match «dsᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «a1ᵥ» =>
          (match «ds1ᵥ» with
            | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «b1ᵥ» =>
              (DamlLF.Builtin.equal (α := String) «a1ᵥ» «b1ᵥ») : DamlLF.M Bool) : DamlLF.M Bool))))

mutual
/-- Daml-LF value Wormhole.Core.Bytes:$$c$u002f$u003d13 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d13» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
      fun (a'12596 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibbleSuffix» fuel)
        fun (a'12597 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (a'12596 a'12597)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$fEqDigestNibbleSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibbleSuffix» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d13» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d13»)) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))))))
termination_by structural fuel
end

mutual
/-- Daml-LF value Wormhole.Core.Bytes:$$cmin12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cmin12» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmin» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
      fun (a'12598 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fOrdDigestNibbleSuffix» fuel)
        fun (a'12599 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (a'12598 a'12599)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$cmax12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cmax12» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dmmax» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
      fun (a'12600 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fOrdDigestNibbleSuffix» fuel)
        fun (a'12601 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (a'12600 a'12601)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$fOrdDigestNibbleSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fOrdDigestNibbleSuffix» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S3.mk (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c»)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003c$u003d12»)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003e12»)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003e$u003d12»)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$ccompare»)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cmax12» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cmin12» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibbleSuffix» DamlLF.defaultFuel)) : (DamlLF.LFStruct.S3 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Show:showString -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString : (String → DamlLF.M (String → DamlLF.M String)) :=
  LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b»

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_$$cshowsPrec12_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec12_1» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12602 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12602 String))
      fun (g'12603 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12603 String))
    fun (a'12604 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "DigestNibbleSuffix ")
      fun (a'12605 : (String → DamlLF.M String)) =>
      (a'12604 a'12605)))

/-- Daml-LF value GHC.Show.Text:showString -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString : (String → DamlLF.M (String → DamlLF.M String)) :=
  LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b»

/-- Daml-LF value GHC.Show.Text:$$$$sc_showsPrecText_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showsPrecText_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\"")

/-- Daml-LF value GHC.Show.Text:$$$$sc_showsPrecText_2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showsPrecText_2» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12606 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12606 String))
      fun (g'12607 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12607 String))
    fun (a'12608 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\"")
      fun (a'12609 : (String → DamlLF.M String)) =>
      (a'12608 a'12609)))

/-- Daml-LF value GHC.Show.Text:primExplode -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primExplode : (String → DamlLF.M (List String)) :=
  (fun (x'12610 : String) =>
    (DamlLF.Builtin.explodeText x'12610))

/-- Daml-LF value GHC.Show.Text:explode -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.explode : (String → DamlLF.M (List String)) :=
  LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primExplode

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChrs_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChrs_1» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12611 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12611 String))
      fun (g'12612 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12612 String))
    fun (a'12613 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\\"")
      fun (a'12614 : (String → DamlLF.M String)) =>
      (a'12613 a'12614)))

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChrs_2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChrs_2» : (String → DamlLF.M String) :=
  (fun («sᵥ» : String) =>
    (DamlLF.pureM «sᵥ»))

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_1» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12615 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12615 String))
      fun (g'12616 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12616 String))
    fun (a'12617 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\")
      fun (a'12618 : (String → DamlLF.M String)) =>
      (a'12617 a'12618)))

/-- Daml-LF value GHC.Show.Text:$$$$sc_protectEsc_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_protectEsc_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\&")

/-- Daml-LF value GHC.Show.Text:protectEsc -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.protectEsc : ((String → DamlLF.M Bool) → DamlLF.M (String → DamlLF.M String)) :=
  (fun («pᵥ» : (String → DamlLF.M Bool)) =>
    (DamlLF.pureM (fun («sᵥ» : String) =>
      (DamlLF.bindM
        («pᵥ» «sᵥ»)
        fun (m'12619 : Bool) =>
        (match m'12619 with
          | false =>
            (DamlLF.pureM «sᵥ»)
          | true =>
            (DamlLF.bindM
              LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_protectEsc_1»
              fun (a'12620 : (String → DamlLF.M String)) =>
              (a'12620 «sᵥ»)) : DamlLF.M String)))))

/-- Daml-LF value GHC.Show.Text:$$$$sc_startsWithUppercaseH_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_startsWithUppercaseH_1» : DamlLF.M (String → DamlLF.M Bool) :=
  ((fun (x'12621 : String) =>
    (DamlLF.pureM (fun (x'12622 : String) =>
      (DamlLF.Builtin.lessEq (α := String) x'12621 x'12622)))) "H")

/-- Daml-LF value GHC.Show.Text:startsWithUppercaseH -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.startsWithUppercaseH : (String → DamlLF.M Bool) :=
  (fun («tᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.bindM
        LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_startsWithUppercaseH_1»
        fun (a'12623 : (String → DamlLF.M Bool)) =>
        (a'12623 «tᵥ»))
      fun (m'12624 : Bool) =>
      (match m'12624 with
        | true =>
          (DamlLF.Builtin.less (α := String) «tᵥ» "I")
        | false =>
          (DamlLF.pureM false) : DamlLF.M Bool)))

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_2» : DamlLF.M (String → DamlLF.M String) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12625 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12625 String))
      fun (g'12626 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12626 String))
    fun (a'12627 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\SO")
      fun (a'12628 : (String → DamlLF.M String)) =>
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.protectEsc LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.startsWithUppercaseH)
        fun (a'12629 : (String → DamlLF.M String)) =>
        (DamlLF.bindM
          (a'12627 a'12628)
          fun (f'12630 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
          (f'12630 a'12629)))))

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_3 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_3» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\\\")

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_4 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_4» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\DEL")

/-- Daml-LF value GHC.Show.Text:$$$$sc_startsWithDigit_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_startsWithDigit_1» : DamlLF.M (String → DamlLF.M Bool) :=
  ((fun (x'12631 : String) =>
    (DamlLF.pureM (fun (x'12632 : String) =>
      (DamlLF.Builtin.lessEq (α := String) x'12631 x'12632)))) "0")

/-- Daml-LF value GHC.Show.Text:startsWithDigit -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.startsWithDigit : (String → DamlLF.M Bool) :=
  (fun («tᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.bindM
        LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_startsWithDigit_1»
        fun (a'12633 : (String → DamlLF.M Bool)) =>
        (a'12633 «tᵥ»))
      fun (m'12634 : Bool) =>
      (match m'12634 with
        | true =>
          (DamlLF.Builtin.less (α := String) «tᵥ» ":")
        | false =>
          (DamlLF.pureM false) : DamlLF.M Bool)))

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_5 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_5» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.protectEsc LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.startsWithDigit)

/-- Daml-LF value GHC.Show.Text:$$$$sc_showLitChr_6 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_6» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12635 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12635 String))
      fun (g'12636 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12636 String))
    fun (a'12637 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString "\\")
      fun (a'12638 : (String → DamlLF.M String)) =>
      (a'12637 a'12638)))

/-- Daml-LF value GHC.Show.Text:$$$$sc_ctrlChrText_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_ctrlChrText_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» "impossible: GHC.Show.Text.ctrlChrText applied to non-control-character argument, \"")

/-- Daml-LF value GHC.Show.Text:ctrlChrText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.ctrlChrText : (String → DamlLF.M String) :=
  (fun («cᵥ» : String) =>
    (let «dsᵥ» : String :=
      «cᵥ»;
      (DamlLF.bindM
        (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x00")
        fun (m'12639 : Bool) =>
        (match m'12639 with
          | false =>
            (DamlLF.bindM
              (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x01")
              fun (m'12640 : Bool) =>
              (match m'12640 with
                | false =>
                  (DamlLF.bindM
                    (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x02")
                    fun (m'12641 : Bool) =>
                    (match m'12641 with
                      | false =>
                        (DamlLF.bindM
                          (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x03")
                          fun (m'12642 : Bool) =>
                          (match m'12642 with
                            | false =>
                              (DamlLF.bindM
                                (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x04")
                                fun (m'12643 : Bool) =>
                                (match m'12643 with
                                  | false =>
                                    (DamlLF.bindM
                                      (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x05")
                                      fun (m'12644 : Bool) =>
                                      (match m'12644 with
                                        | false =>
                                          (DamlLF.bindM
                                            (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x06")
                                            fun (m'12645 : Bool) =>
                                            (match m'12645 with
                                              | false =>
                                                (DamlLF.bindM
                                                  (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x07")
                                                  fun (m'12646 : Bool) =>
                                                  (match m'12646 with
                                                    | false =>
                                                      (DamlLF.bindM
                                                        (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x08")
                                                        fun (m'12647 : Bool) =>
                                                        (match m'12647 with
                                                          | false =>
                                                            (DamlLF.bindM
                                                              (DamlLF.Builtin.equal (α := String) «dsᵥ» "\t")
                                                              fun (m'12648 : Bool) =>
                                                              (match m'12648 with
                                                                | false =>
                                                                  (DamlLF.bindM
                                                                    (DamlLF.Builtin.equal (α := String) «dsᵥ» "\n")
                                                                    fun (m'12649 : Bool) =>
                                                                    (match m'12649 with
                                                                      | false =>
                                                                        (DamlLF.bindM
                                                                          (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x0b")
                                                                          fun (m'12650 : Bool) =>
                                                                          (match m'12650 with
                                                                            | false =>
                                                                              (DamlLF.bindM
                                                                                (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x0c")
                                                                                fun (m'12651 : Bool) =>
                                                                                (match m'12651 with
                                                                                  | false =>
                                                                                    (DamlLF.bindM
                                                                                      (DamlLF.Builtin.equal (α := String) «dsᵥ» "\r")
                                                                                      fun (m'12652 : Bool) =>
                                                                                      (match m'12652 with
                                                                                        | false =>
                                                                                          (DamlLF.bindM
                                                                                            (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x0f")
                                                                                            fun (m'12653 : Bool) =>
                                                                                            (match m'12653 with
                                                                                              | false =>
                                                                                                (DamlLF.bindM
                                                                                                  (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x10")
                                                                                                  fun (m'12654 : Bool) =>
                                                                                                  (match m'12654 with
                                                                                                    | false =>
                                                                                                      (DamlLF.bindM
                                                                                                        (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x11")
                                                                                                        fun (m'12655 : Bool) =>
                                                                                                        (match m'12655 with
                                                                                                          | false =>
                                                                                                            (DamlLF.bindM
                                                                                                              (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x12")
                                                                                                              fun (m'12656 : Bool) =>
                                                                                                              (match m'12656 with
                                                                                                                | false =>
                                                                                                                  (DamlLF.bindM
                                                                                                                    (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x13")
                                                                                                                    fun (m'12657 : Bool) =>
                                                                                                                    (match m'12657 with
                                                                                                                      | false =>
                                                                                                                        (DamlLF.bindM
                                                                                                                          (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x14")
                                                                                                                          fun (m'12658 : Bool) =>
                                                                                                                          (match m'12658 with
                                                                                                                            | false =>
                                                                                                                              (DamlLF.bindM
                                                                                                                                (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x15")
                                                                                                                                fun (m'12659 : Bool) =>
                                                                                                                                (match m'12659 with
                                                                                                                                  | false =>
                                                                                                                                    (DamlLF.bindM
                                                                                                                                      (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x16")
                                                                                                                                      fun (m'12660 : Bool) =>
                                                                                                                                      (match m'12660 with
                                                                                                                                        | false =>
                                                                                                                                          (DamlLF.bindM
                                                                                                                                            (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x17")
                                                                                                                                            fun (m'12661 : Bool) =>
                                                                                                                                            (match m'12661 with
                                                                                                                                              | false =>
                                                                                                                                                (DamlLF.bindM
                                                                                                                                                  (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x18")
                                                                                                                                                  fun (m'12662 : Bool) =>
                                                                                                                                                  (match m'12662 with
                                                                                                                                                    | false =>
                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                        (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x19")
                                                                                                                                                        fun (m'12663 : Bool) =>
                                                                                                                                                        (match m'12663 with
                                                                                                                                                          | false =>
                                                                                                                                                            (DamlLF.bindM
                                                                                                                                                              (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1a")
                                                                                                                                                              fun (m'12664 : Bool) =>
                                                                                                                                                              (match m'12664 with
                                                                                                                                                                | false =>
                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                    (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1b")
                                                                                                                                                                    fun (m'12665 : Bool) =>
                                                                                                                                                                    (match m'12665 with
                                                                                                                                                                      | false =>
                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                          (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1c")
                                                                                                                                                                          fun (m'12666 : Bool) =>
                                                                                                                                                                          (match m'12666 with
                                                                                                                                                                            | false =>
                                                                                                                                                                              (DamlLF.bindM
                                                                                                                                                                                (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1d")
                                                                                                                                                                                fun (m'12667 : Bool) =>
                                                                                                                                                                                (match m'12667 with
                                                                                                                                                                                  | false =>
                                                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                                                      (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1e")
                                                                                                                                                                                      fun (m'12668 : Bool) =>
                                                                                                                                                                                      (match m'12668 with
                                                                                                                                                                                        | false =>
                                                                                                                                                                                          (DamlLF.bindM
                                                                                                                                                                                            (DamlLF.Builtin.equal (α := String) «dsᵥ» "\x1f")
                                                                                                                                                                                            fun (m'12669 : Bool) =>
                                                                                                                                                                                            (match m'12669 with
                                                                                                                                                                                              | false =>
                                                                                                                                                                                                (DamlLF.bindM
                                                                                                                                                                                                  (LF_daml_prim_0_0_0_c83d3218.GHC.Err.error String)
                                                                                                                                                                                                  fun (a'12673 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                  (DamlLF.bindM
                                                                                                                                                                                                    (DamlLF.bindM
                                                                                                                                                                                                      LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_ctrlChrText_1»
                                                                                                                                                                                                      fun (a'12671 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                      (DamlLF.bindM
                                                                                                                                                                                                        (DamlLF.bindM
                                                                                                                                                                                                          (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» «dsᵥ»)
                                                                                                                                                                                                          fun (f'12670 : (String → DamlLF.M String)) =>
                                                                                                                                                                                                          (f'12670 "\""))
                                                                                                                                                                                                        fun (a'12672 : String) =>
                                                                                                                                                                                                        (a'12671 a'12672)))
                                                                                                                                                                                                    fun (a'12674 : String) =>
                                                                                                                                                                                                    (a'12673 a'12674)))
                                                                                                                                                                                              | true =>
                                                                                                                                                                                                (DamlLF.pureM "US") : DamlLF.M String))
                                                                                                                                                                                        | true =>
                                                                                                                                                                                          (DamlLF.pureM "RS") : DamlLF.M String))
                                                                                                                                                                                  | true =>
                                                                                                                                                                                    (DamlLF.pureM "GS") : DamlLF.M String))
                                                                                                                                                                            | true =>
                                                                                                                                                                              (DamlLF.pureM "FS") : DamlLF.M String))
                                                                                                                                                                      | true =>
                                                                                                                                                                        (DamlLF.pureM "ESC") : DamlLF.M String))
                                                                                                                                                                | true =>
                                                                                                                                                                  (DamlLF.pureM "SUB") : DamlLF.M String))
                                                                                                                                                          | true =>
                                                                                                                                                            (DamlLF.pureM "EM") : DamlLF.M String))
                                                                                                                                                    | true =>
                                                                                                                                                      (DamlLF.pureM "CAN") : DamlLF.M String))
                                                                                                                                              | true =>
                                                                                                                                                (DamlLF.pureM "ETB") : DamlLF.M String))
                                                                                                                                        | true =>
                                                                                                                                          (DamlLF.pureM "SYN") : DamlLF.M String))
                                                                                                                                  | true =>
                                                                                                                                    (DamlLF.pureM "NAK") : DamlLF.M String))
                                                                                                                            | true =>
                                                                                                                              (DamlLF.pureM "DC4") : DamlLF.M String))
                                                                                                                      | true =>
                                                                                                                        (DamlLF.pureM "DC3") : DamlLF.M String))
                                                                                                                | true =>
                                                                                                                  (DamlLF.pureM "DC2") : DamlLF.M String))
                                                                                                          | true =>
                                                                                                            (DamlLF.pureM "DC1") : DamlLF.M String))
                                                                                                    | true =>
                                                                                                      (DamlLF.pureM "DLE") : DamlLF.M String))
                                                                                              | true =>
                                                                                                (DamlLF.pureM "SI") : DamlLF.M String))
                                                                                        | true =>
                                                                                          (DamlLF.pureM "r") : DamlLF.M String))
                                                                                  | true =>
                                                                                    (DamlLF.pureM "f") : DamlLF.M String))
                                                                            | true =>
                                                                              (DamlLF.pureM "v") : DamlLF.M String))
                                                                      | true =>
                                                                        (DamlLF.pureM "n") : DamlLF.M String))
                                                                | true =>
                                                                  (DamlLF.pureM "t") : DamlLF.M String))
                                                          | true =>
                                                            (DamlLF.pureM "b") : DamlLF.M String))
                                                    | true =>
                                                      (DamlLF.pureM "a") : DamlLF.M String))
                                              | true =>
                                                (DamlLF.pureM "ACK") : DamlLF.M String))
                                        | true =>
                                          (DamlLF.pureM "ENQ") : DamlLF.M String))
                                  | true =>
                                    (DamlLF.pureM "EOT") : DamlLF.M String))
                            | true =>
                              (DamlLF.pureM "ETX") : DamlLF.M String))
                      | true =>
                        (DamlLF.pureM "STX") : DamlLF.M String))
                | true =>
                  (DamlLF.pureM "SOH") : DamlLF.M String))
          | true =>
            (DamlLF.pureM "NUL") : DamlLF.M String))))

/-- Daml-LF value GHC.Show.Text:$$$$sc_ord_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_ord_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» "impossible: GHC.Show.Text.ord applied to argument with length /= 1, \"")

/-- Daml-LF value GHC.Show.Text:primTextToCodePoints -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primTextToCodePoints : (String → DamlLF.M (List Int)) :=
  (fun (x'12675 : String) =>
    (DamlLF.Builtin.textToCodePoints x'12675))

/-- Daml-LF value GHC.Show.Text:ord -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.ord : (String → DamlLF.M Int) :=
  (fun («tᵥ» : String) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primTextToCodePoints «tᵥ»)
      fun («dsᵥ» : (List Int)) =>
      (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Int) :=
        (fun («ds1ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Err.error Int)
            fun (a'12679 : (String → DamlLF.M Int)) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_ord_1»
                fun (a'12677 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» «tᵥ»)
                    fun (f'12676 : (String → DamlLF.M String)) =>
                    (f'12676 "\""))
                  fun (a'12678 : String) =>
                  (a'12677 a'12678)))
              fun (a'12680 : String) =>
              (a'12679 a'12680))));
        (match «dsᵥ» with
          | «pᵥ» :: «ds1ᵥ» =>
            (match «ds1ᵥ» with
              | [] =>
                (DamlLF.pureM «pᵥ»)
              | _ =>
                («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Int)
          | _ =>
            («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Int))))

/-- Daml-LF value GHC.Show.Text:primIntToText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primIntToText : (Int → DamlLF.M String) :=
  (fun (x'12681 : Int) =>
    (DamlLF.Builtin.int64ToText x'12681))

/-- Daml-LF value GHC.Show.Text:showInt -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showInt : DamlLF.M (Int → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12682 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12682 (String → DamlLF.M String)))
      fun (g'12683 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))) =>
      (g'12683 Int))
    fun (a'12684 : ((String → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((Int → DamlLF.M String) → DamlLF.M (Int → DamlLF.M (String → DamlLF.M String))))) =>
    (DamlLF.bindM
      (a'12684 LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString)
      fun (f'12685 : ((Int → DamlLF.M String) → DamlLF.M (Int → DamlLF.M (String → DamlLF.M String)))) =>
      (f'12685 LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.primIntToText)))

/-- Daml-LF value GHC.Show.Text:showLitChr -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChr : (String → DamlLF.M (String → DamlLF.M String)) :=
  (fun («cᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.Builtin.greater (α := String) «cᵥ» "\x7f")
      fun (m'12686 : Bool) =>
      (match m'12686 with
        | false =>
          (DamlLF.bindM
            (DamlLF.Builtin.equal (α := String) «cᵥ» "\x7f")
            fun (m'12687 : Bool) =>
            (match m'12687 with
              | false =>
                (DamlLF.bindM
                  (DamlLF.Builtin.equal (α := String) «cᵥ» "\\")
                  fun (m'12688 : Bool) =>
                  (match m'12688 with
                    | false =>
                      (DamlLF.bindM
                        (DamlLF.Builtin.greaterEq (α := String) «cᵥ» " ")
                        fun (m'12689 : Bool) =>
                        (match m'12689 with
                          | false =>
                            (DamlLF.bindM
                              (DamlLF.Builtin.equal (α := String) «cᵥ» "\x0e")
                              fun (m'12690 : Bool) =>
                              (match m'12690 with
                                | false =>
                                  (DamlLF.bindM
                                    LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_1»
                                    fun (a'12692 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.ctrlChrText «cᵥ»)
                                        fun (a'12691 : String) =>
                                        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString a'12691))
                                      fun (a'12693 : (String → DamlLF.M String)) =>
                                      (a'12692 a'12693)))
                                | true =>
                                  LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_2» : DamlLF.M (String → DamlLF.M String)))
                          | true =>
                            (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showString «cᵥ») : DamlLF.M (String → DamlLF.M String)))
                    | true =>
                      LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_3» : DamlLF.M (String → DamlLF.M String)))
              | true =>
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_4» : DamlLF.M (String → DamlLF.M String)))
        | true =>
          (DamlLF.bindM
            LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_6»
            fun (a'12702 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                    fun (g'12694 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                    (g'12694 String))
                  fun (g'12695 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                  (g'12695 String))
                fun (a'12698 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showInt
                    fun (a'12696 : (Int → DamlLF.M (String → DamlLF.M String))) =>
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.ord «cᵥ»)
                      fun (a'12697 : Int) =>
                      (a'12696 a'12697)))
                  fun (a'12699 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChr_5»
                    fun (a'12700 : (String → DamlLF.M String)) =>
                    (DamlLF.bindM
                      (a'12698 a'12699)
                      fun (f'12701 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (f'12701 a'12700)))))
              fun (a'12703 : (String → DamlLF.M String)) =>
              (a'12702 a'12703))) : DamlLF.M (String → DamlLF.M String))))

mutual
/-- Daml-LF value GHC.Show.Text:showLitChrs -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChrs (fuel : Nat) : DamlLF.M ((List String) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun («dsᵥ» : (List String)) =>
      (match «dsᵥ» with
        | [] =>
          (DamlLF.pureM LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChrs_2»)
        | «ds1ᵥ» :: «csᵥ» =>
          (DamlLF.bindM
            (DamlLF.Builtin.equal (α := String) «ds1ᵥ» "\"")
            fun (m'12704 : Bool) =>
            (match m'12704 with
              | false =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                      fun (g'12705 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                      (g'12705 String))
                    fun (g'12706 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                    (g'12706 String))
                  fun (a'12708 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChr «ds1ᵥ»)
                    fun (a'12709 : (String → DamlLF.M String)) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChrs fuel)
                        fun (a'12707 : ((List String) → DamlLF.M (String → DamlLF.M String))) =>
                        (a'12707 «csᵥ»))
                      fun (a'12710 : (String → DamlLF.M String)) =>
                      (DamlLF.bindM
                        (a'12708 a'12709)
                        fun (f'12711 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                        (f'12711 a'12710)))))
              | true =>
                (DamlLF.bindM
                  LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showLitChrs_1»
                  fun (a'12713 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChrs fuel)
                      fun (a'12712 : ((List String) → DamlLF.M (String → DamlLF.M String))) =>
                      (a'12712 «csᵥ»))
                    fun (a'12714 : (String → DamlLF.M String)) =>
                    (a'12713 a'12714))) : DamlLF.M (String → DamlLF.M String))) : DamlLF.M (String → DamlLF.M String))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Show.Text:showLitText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitText : DamlLF.M (String → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List String))
        fun (g'12715 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12715 (String → DamlLF.M String)))
      fun (g'12716 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))) =>
      (g'12716 String))
    fun (a'12717 : (((List String) → DamlLF.M (String → DamlLF.M String)) → DamlLF.M ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M (String → DamlLF.M String))))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitChrs DamlLF.defaultFuel)
      fun (a'12718 : ((List String) → DamlLF.M (String → DamlLF.M String))) =>
      (DamlLF.bindM
        (a'12717 a'12718)
        fun (f'12719 : ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M (String → DamlLF.M String)))) =>
        (f'12719 LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.explode))))

/-- Daml-LF value GHC.Show.Text:showsPrecText -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showsPrecText : (Int → DamlLF.M (String → DamlLF.M (String → DamlLF.M String))) :=
  (fun («dsᵥ» : Int) =>
    (DamlLF.pureM (fun («xᵥ» : String) =>
      (DamlLF.bindM
        LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showsPrecText_2»
        fun (a'12727 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                fun (g'12720 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                (g'12720 String))
              fun (g'12721 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
              (g'12721 String))
            fun (a'12723 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showLitText
                fun (a'12722 : (String → DamlLF.M (String → DamlLF.M String))) =>
                (a'12722 «xᵥ»))
              fun (a'12724 : (String → DamlLF.M String)) =>
              (DamlLF.bindM
                LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.«$$$$sc_showsPrecText_1»
                fun (a'12725 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (a'12723 a'12724)
                  fun (f'12726 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                  (f'12726 a'12725)))))
          fun (a'12728 : (String → DamlLF.M String)) =>
          (a'12727 a'12728))))))

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_$$cshowsPrec9_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec9_1» : DamlLF.M (String → DamlLF.M (String → DamlLF.M String)) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showsPrecText (11 : Int))

/-- Daml-LF value GHC.Show:$$$$sc_showParen_1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showParen_1» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString ")")

/-- Daml-LF value GHC.Show:$$$$sc_showParen_2 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showParen_2» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12729 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12729 String))
      fun (g'12730 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12730 String))
    fun (a'12731 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "(")
      fun (a'12732 : (String → DamlLF.M String)) =>
      (a'12731 a'12732)))

/-- Daml-LF value GHC.Show:showParen -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen : (Bool → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) :=
  (fun («bᵥ» : Bool) =>
    (DamlLF.pureM (fun («pᵥ» : (String → DamlLF.M String)) =>
      (match «bᵥ» with
        | true =>
          (DamlLF.bindM
            LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showParen_2»
            fun (a'12738 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                    fun (g'12733 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                    (g'12733 String))
                  fun (g'12734 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                  (g'12734 String))
                fun (a'12735 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                (DamlLF.bindM
                  LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$$$sc_showParen_1»
                  fun (a'12736 : (String → DamlLF.M String)) =>
                  (DamlLF.bindM
                    (a'12735 «pᵥ»)
                    fun (f'12737 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                    (f'12737 a'12736))))
              fun (a'12739 : (String → DamlLF.M String)) =>
              (a'12738 a'12739)))
        | false =>
          (DamlLF.pureM «pᵥ») : DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF value Wormhole.Core.Bytes:$$cshowsPrec12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec12» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
      (match «dsᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «b1ᵥ» =>
          (DamlLF.bindM
            (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
            fun (a'12743 : Bool) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec12_1»
                fun (a'12741 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec9_1»
                    fun (a'12740 : (String → DamlLF.M (String → DamlLF.M String))) =>
                    (a'12740 «b1ᵥ»))
                  fun (a'12742 : (String → DamlLF.M String)) =>
                  (a'12741 a'12742)))
              fun (a'12744 : (String → DamlLF.M String)) =>
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'12743)
                fun (f'12745 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                (f'12745 a'12744)))) : DamlLF.M (String → DamlLF.M String)))))

mutual
/-- Daml-LF value Wormhole.Core.Bytes:$$cshowList12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowList12» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
      fun (a'12746 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fShowDigestNibbleSuffix» fuel)
        fun (a'12747 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (a'12746 a'12747)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$cshow12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshow12» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
      fun (a'12748 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fShowDigestNibbleSuffix» fuel)
        fun (a'12749 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (a'12748 a'12749)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$fShowDigestNibbleSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fShowDigestNibbleSuffix» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshow12» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowList12» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec12»)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
end

/-- Daml-LF value GHC.Show:$$dmshowsPrec -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowsPrec» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
      (DamlLF.pureM (fun («dsᵥ» : Int) =>
        (DamlLF.pureM (fun («xᵥ» : a) =>
          (DamlLF.pureM (fun («sᵥ» : String) =>
            (DamlLF.bindM
              (DamlLF.bindM
                ((DamlLF.LFStruct.S13.m_show «$$dShowᵥ») ())
                fun (f'12750 : (a → DamlLF.M String)) =>
                (f'12750 «xᵥ»))
              fun (a'12751 : String) =>
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002b$u002b» a'12751)
                fun (f'12752 : (String → DamlLF.M String)) =>
                (f'12752 «sᵥ»))))))))))))

/-- Daml-LF value DA.Internal.LF:$$$$sc_$$cshow1_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$cshow1_1» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'12753 : String) =>
    (DamlLF.pureM (fun (x'12754 : String) =>
      (DamlLF.Builtin.appendText x'12753 x'12754)))) "'")

/-- Daml-LF value DA.Internal.LF:partyToText -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.partyToText : (DamlLF.Party → DamlLF.M String) :=
  (fun (x'12755 : DamlLF.Party) =>
    (DamlLF.Builtin.partyToText x'12755))

/-- Daml-LF value DA.Internal.LF:$$cshow1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshow1» : (DamlLF.Party → DamlLF.M String) :=
  (fun («partyᵥ» : DamlLF.Party) =>
    (DamlLF.bindM
      LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$$$sc_$$cshow1_1»
      fun (a'12757 : (String → DamlLF.M String)) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.partyToText «partyᵥ»)
          fun (a'12756 : String) =>
          (DamlLF.Builtin.appendText a'12756 "'"))
        fun (a'12758 : String) =>
        (a'12757 a'12758))))

mutual
/-- Daml-LF value DA.Internal.LF:$$cshowList3 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshowList3» (fuel : Nat) : DamlLF.M ((List DamlLF.Party) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» DamlLF.Party)
      fun (a'12759 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show DamlLF.Party) → DamlLF.M ((List DamlLF.Party) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fShowParty» fuel)
        fun (a'12760 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show DamlLF.Party)) =>
        (a'12759 a'12760)))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$fShowParty -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fShowParty» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show DamlLF.Party) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshow1»)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshowList3» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshowsPrec3» fuel)) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (DamlLF.Party → DamlLF.M String)) (Unit → DamlLF.M ((List DamlLF.Party) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (DamlLF.Party → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
/-- Daml-LF value DA.Internal.LF:$$cshowsPrec3 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshowsPrec3» (fuel : Nat) : DamlLF.M (Int → DamlLF.M (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowsPrec» DamlLF.Party)
      fun (a'12761 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show DamlLF.Party) → DamlLF.M (Int → DamlLF.M (DamlLF.Party → DamlLF.M (String → DamlLF.M String))))) =>
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$fShowParty» fuel)
        fun (a'12762 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show DamlLF.Party)) =>
        (a'12761 a'12762)))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_1» : DamlLF.M (DamlLF.Party → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.«$$cshowsPrec3» DamlLF.defaultFuel)
    fun (a'12763 : (Int → DamlLF.M (DamlLF.Party → DamlLF.M (String → DamlLF.M String)))) =>
    (a'12763 (0 : Int)))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_10 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_10» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12764 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12764 String))
      fun (g'12765 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12765 String))
    fun (a'12766 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "GuardianGovernanceReplayNode {")
      fun (a'12767 : (String → DamlLF.M String)) =>
      (a'12766 a'12767)))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_2» : DamlLF.M (String → DamlLF.M (String → DamlLF.M String)) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Text.showsPrecText (0 : Int))

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_$$cshowsPrec11_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec11_1» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12768 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12768 String))
      fun (g'12769 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12769 String))
    fun (a'12770 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "DigestNibblePrefix ")
      fun (a'12771 : (String → DamlLF.M String)) =>
      (a'12770 a'12771)))

/-- Daml-LF value Wormhole.Core.Bytes:$$cshowsPrec11 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec11» : (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (String → DamlLF.M String))) :=
  (fun («aᵥ» : Int) =>
    (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
      (match «dsᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «b1ᵥ» =>
          (DamlLF.bindM
            (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
            fun (a'12775 : Bool) =>
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec11_1»
                fun (a'12773 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_$$cshowsPrec9_1»
                    fun (a'12772 : (String → DamlLF.M (String → DamlLF.M String))) =>
                    (a'12772 «b1ᵥ»))
                  fun (a'12774 : (String → DamlLF.M String)) =>
                  (a'12773 a'12774)))
              fun (a'12776 : (String → DamlLF.M String)) =>
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'12775)
                fun (f'12777 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                (f'12777 a'12776)))) : DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_3» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (String → DamlLF.M String)) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cshowsPrec11» (0 : Int))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_4» : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "}")

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_5» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12778 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12778 String))
      fun (g'12779 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12779 String))
    fun (a'12780 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "consumed = ")
      fun (a'12781 : (String → DamlLF.M String)) =>
      (a'12780 a'12781)))

/-- Daml-LF value GHC.Show:showCommaSpace -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.showCommaSpace : DamlLF.M (String → DamlLF.M String) :=
  (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString ", ")

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_6 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_6» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12782 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12782 String))
      fun (g'12783 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12783 String))
    fun (a'12784 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      LF_daml_prim_0_0_0_c83d3218.GHC.Show.showCommaSpace
      fun (a'12785 : (String → DamlLF.M String)) =>
      (a'12784 a'12785)))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_7 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_7» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12786 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12786 String))
      fun (g'12787 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12787 String))
    fun (a'12788 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "prefix = ")
      fun (a'12789 : (String → DamlLF.M String)) =>
      (a'12788 a'12789)))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_8 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_8» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12790 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12790 String))
      fun (g'12791 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12791 String))
    fun (a'12792 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "namespace = ")
      fun (a'12793 : (String → DamlLF.M String)) =>
      (a'12792 a'12793)))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_$$cshowsPrec5_9 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_9» : DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
        fun (g'12794 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12794 String))
      fun (g'12795 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12795 String))
    fun (a'12796 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showString "guardianGovernance = ")
      fun (a'12797 : (String → DamlLF.M String)) =>
      (a'12796 a'12797)))

/-- Daml-LF value GHC.Show:$$cshowsPrec -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshowsPrec» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
      (DamlLF.pureM (fun («dsᵥ» : Int) =>
        ((DamlLF.LFStruct.S13.m_showList «$$dShowᵥ») ()))))))

mutual
/-- Daml-LF value GHC.Show:$$cshowList -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshowList» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List (List a)) → DamlLF.M (String → DamlLF.M String)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
        (DamlLF.bindM
          (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» (List a))
          fun (a'12800 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a)) → DamlLF.M ((List (List a)) → DamlLF.M (String → DamlLF.M String)))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» fuel)
                fun (p'12798 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))))) =>
                (p'12798 a))
              fun (a'12799 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a)))) =>
              (a'12799 «$$dShowᵥ»))
            fun (a'12801 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))) =>
            (a'12800 a'12801)))))))
termination_by structural fuel
/-- Daml-LF value GHC.Show:$$cshow -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshow» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List a) → DamlLF.M String))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
        (DamlLF.bindM
          (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» (List a))
          fun (a'12804 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a)) → DamlLF.M ((List a) → DamlLF.M String))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» fuel)
                fun (p'12802 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))))) =>
                (p'12802 a))
              fun (a'12803 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a)))) =>
              (a'12803 «$$dShowᵥ»))
            fun (a'12805 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))) =>
            (a'12804 a'12805)))))))
termination_by structural fuel
/-- Daml-LF value GHC.Show:$$fShow$u005b$u005d -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a)) =>
        (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshow» fuel)
              fun (p'12807 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List a) → DamlLF.M String)))) =>
              (p'12807 a))
            fun (a'12808 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List a) → DamlLF.M String))) =>
            (a'12808 «$$dShowᵥ»))) (fun («_ᵥ» : Unit) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshowList» fuel)
              fun (p'12809 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List (List a)) → DamlLF.M (String → DamlLF.M String))))) =>
              (p'12809 a))
            fun (a'12810 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M ((List (List a)) → DamlLF.M (String → DamlLF.M String)))) =>
            (a'12810 «$$dShowᵥ»))) (fun («_ᵥ» : Unit) =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$cshowsPrec» a)
            fun (a'12806 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))))) =>
            (a'12806 «$$dShowᵥ»))) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M ((List a) → DamlLF.M String)) (Unit → DamlLF.M ((List (List a)) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String)))))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.Set:$$$$sc_$$cshow_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$$$sc_$$cshow_1» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'12811 : String) =>
    (DamlLF.pureM (fun (x'12812 : String) =>
      (DamlLF.Builtin.appendText x'12811 x'12812)))) "Set ")

/-- Daml-LF value DA.Internal.Prelude:$u002b$u002b -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$u002b$u002b» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («xsᵥ» : (List a)) =>
      (DamlLF.pureM (fun («ysᵥ» : (List a)) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr a)
            fun (g'12813 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((List a) → DamlLF.M b))))) =>
            (g'12813 (List a)))
          fun (a'12814 : ((a → DamlLF.M ((List a) → DamlLF.M (List a))) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (a'12814 (fun («$$$$v1ᵥ» : a) =>
                (DamlLF.pureM (fun («$$$$v2ᵥ» : (List a)) =>
                  (DamlLF.pureM («$$$$v1ᵥ» :: «$$$$v2ᵥ»))))))
              fun (f'12815 : ((List a) → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
              (f'12815 «ysᵥ»))
            fun (f'12816 : ((List a) → DamlLF.M (List a))) =>
            (f'12816 «xsᵥ»))))))))

/-- Daml-LF value DA.Internal.Prelude:concatMap -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.concatMap : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (List b)) → DamlLF.M ((List a) → DamlLF.M (List b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M (List b))) =>
        (DamlLF.pureM (fun («xsᵥ» : (List a)) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.foldr a)
              fun (g'12817 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((List a) → DamlLF.M b))))) =>
              (g'12817 (List b)))
            fun (a'12821 : ((a → DamlLF.M ((List b) → DamlLF.M (List b))) → DamlLF.M ((List b) → DamlLF.M ((List a) → DamlLF.M (List b))))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (a'12821 (fun («xᵥ» : a) =>
                  (DamlLF.pureM (fun («accᵥ» : (List b)) =>
                    (DamlLF.bindM
                      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$u002b$u002b» b)
                      fun (a'12818 : ((List b) → DamlLF.M ((List b) → DamlLF.M (List b)))) =>
                      (DamlLF.bindM
                        («fᵥ» «xᵥ»)
                        fun (a'12819 : (List b)) =>
                        (DamlLF.bindM
                          (a'12818 a'12819)
                          fun (f'12820 : ((List b) → DamlLF.M (List b))) =>
                          (f'12820 «accᵥ»))))))))
                fun (f'12822 : ((List b) → DamlLF.M ((List a) → DamlLF.M (List b)))) =>
                (f'12822 ([] : List b)))
              fun (f'12823 : ((List a) → DamlLF.M (List b))) =>
              (f'12823 «xsᵥ»))))))))))

/-- Daml-LF value DA.Internal.Prelude:$$c$u003e$u003e$u003d4 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d4» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List a) → DamlLF.M ((a → DamlLF.M (List b)) → DamlLF.M (List b))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («xsᵥ» : (List a)) =>
        (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M (List b))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.concatMap a)
              fun (g'12824 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (List b)) → DamlLF.M ((List a) → DamlLF.M (List b))))) =>
              (g'12824 b))
            fun (a'12825 : ((a → DamlLF.M (List b)) → DamlLF.M ((List a) → DamlLF.M (List b)))) =>
            (DamlLF.bindM
              (a'12825 «fᵥ»)
              fun (f'12826 : ((List a) → DamlLF.M (List b))) =>
              (f'12826 «xsᵥ»))))))))))

/-- Daml-LF value DA.Internal.Prelude:$$cpure -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$cpure» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (List a))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («xᵥ» : a) =>
      (DamlLF.pureM («xᵥ» :: ([] : List a))))))

mutual
/-- Daml-LF value DA.Internal.Prelude:zip -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.zip (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List a) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b)))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («dsᵥ» : (List a)) =>
          (DamlLF.pureM (fun («ds1ᵥ» : (List b)) =>
            (let «fail1ᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))) :=
              (fun («ds2ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
                (DamlLF.pureM ([] : List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))));
              (match «dsᵥ» with
                | «a1ᵥ» :: «asᵥ» =>
                  (match «ds1ᵥ» with
                    | «b1ᵥ» :: «bsᵥ» =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.zip fuel)
                            fun (p'12827 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List a) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))))))) =>
                            (DamlLF.bindM
                              (p'12827 a)
                              fun (g'12828 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List a) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b)))))) =>
                              (g'12828 b)))
                          fun (a'12829 : ((List a) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))))) =>
                          (DamlLF.bindM
                            (a'12829 «asᵥ»)
                            fun (f'12830 : ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b)))) =>
                            (f'12830 «bsᵥ»)))
                        fun (l'12831 : (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))) =>
                        (DamlLF.pureM ((@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2.mk a b «a1ᵥ» «b1ᵥ») :: l'12831)))
                    | _ =>
                      («fail1ᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b)))
                | _ =>
                  («fail1ᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))))))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.Map:keys -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.keys : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List k)))) :=
  (fun (k : Type) [DamlLF.DamlType k] =>
    (DamlLF.pureM (fun (v : Type) [DamlLF.DamlType v] =>
      (DamlLF.pureM (fun (x'12832 : (DamlLF.GenMap k v)) =>
        (DamlLF.Builtin.genMapKeys (κ := k) (α := v) x'12832))))))

/-- Daml-LF value DA.Map:values -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.values : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List v)))) :=
  (fun (k : Type) [DamlLF.DamlType k] =>
    (DamlLF.pureM (fun (v : Type) [DamlLF.DamlType v] =>
      (DamlLF.pureM (fun (x'12833 : (DamlLF.GenMap k v)) =>
        (DamlLF.Builtin.genMapValues (κ := k) (α := v) x'12833))))))

/-- Daml-LF value DA.Map:toList -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.toList : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k v))))) :=
  (fun (k : Type) [DamlLF.DamlType k] =>
    (DamlLF.pureM (fun (v : Type) [DamlLF.DamlType v] =>
      (DamlLF.pureM (fun («xᵥ» : (DamlLF.GenMap k v)) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.zip DamlLF.defaultFuel)
            fun (p'12834 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List a) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a b))))))) =>
            (DamlLF.bindM
              (p'12834 k)
              fun (g'12835 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List k) → DamlLF.M ((List b) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k b)))))) =>
              (g'12835 v)))
          fun (a'12840 : ((List k) → DamlLF.M ((List v) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k v))))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.keys k)
                fun (g'12836 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List k)))) =>
                (g'12836 v))
              fun (a'12837 : ((DamlLF.GenMap k v) → DamlLF.M (List k))) =>
              (a'12837 «xᵥ»))
            fun (a'12841 : (List k)) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.values k)
                  fun (g'12838 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List v)))) =>
                  (g'12838 v))
                fun (a'12839 : ((DamlLF.GenMap k v) → DamlLF.M (List v))) =>
                (a'12839 «xᵥ»))
              fun (a'12842 : (List v)) =>
              (DamlLF.bindM
                (a'12840 a'12841)
                fun (f'12843 : ((List v) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k v)))) =>
                (f'12843 a'12842))))))))))

/-- Daml-LF value DA.Set:toList -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.toList : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (List k))) :=
  (fun (k : Type) [DamlLF.DamlType k] =>
    (DamlLF.pureM (fun («dsᵥ» : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) =>
      (let «mᵥ» : (DamlLF.GenMap k Unit) :=
        (@LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set.map k «dsᵥ»);
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d4» (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit))
            fun (g'12844 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit)) → DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit) → DamlLF.M (List b)) → DamlLF.M (List b))))) =>
            (g'12844 k))
          fun (a'12848 : ((List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit)) → DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit) → DamlLF.M (List k)) → DamlLF.M (List k)))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Map.toList k)
                fun (g'12845 : (∀ (v : Type) [DamlLF.DamlType v], DamlLF.M ((DamlLF.GenMap k v) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k v))))) =>
                (g'12845 Unit))
              fun (a'12846 : ((DamlLF.GenMap k Unit) → DamlLF.M (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit)))) =>
              (a'12846 «mᵥ»))
            fun (a'12849 : (List (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit))) =>
            (DamlLF.bindM
              (a'12848 a'12849)
              fun (f'12850 : (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit) → DamlLF.M (List k)) → DamlLF.M (List k))) =>
              (f'12850 (fun («ds1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 k Unit)) =>
                (let «k1ᵥ» : k :=
                  (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2._1 k Unit «ds1ᵥ»);
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$cpure» k)
                    fun (a'12847 : (k → DamlLF.M (List k))) =>
                    (a'12847 «k1ᵥ»))))))))))))

/-- Daml-LF value DA.Set:$$cshow -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshow» : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M String)))) :=
  (fun (k : Type) [DamlLF.DamlType k] =>
    (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
      (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k)) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$fShow$u005b$u005d» DamlLF.defaultFuel)
              fun (p'12851 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List a))))) =>
              (p'12851 k))
            fun (a'12852 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List k)))) =>
            (a'12852 «$$dShowᵥ»))
          fun («$$dShow1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (List k))) =>
          (DamlLF.pureM (fun («sᵥ» : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) =>
            (DamlLF.bindM
              LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$$$sc_$$cshow_1»
              fun (a'12856 : (String → DamlLF.M String)) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.toList k)
                    fun (a'12853 : ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (List k))) =>
                    (a'12853 «sᵥ»))
                  fun (a'12854 : (List k)) =>
                  (DamlLF.bindM
                    ((DamlLF.LFStruct.S13.m_show «$$dShow1ᵥ») ())
                    fun (f'12855 : ((List k) → DamlLF.M String)) =>
                    (f'12855 a'12854)))
                fun (a'12857 : String) =>
                (a'12856 a'12857)))))))))))

mutual
/-- Daml-LF value DA.Set:$$cshowsPrec -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshowsPrec» (fuel : Nat) : DamlLF.M (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String)))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (k : Type) [DamlLF.DamlType k] =>
      (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
        (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k)) =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowsPrec» (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))
            fun (a'12861 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String))))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$fShowSet» fuel)
                  fun (p'12858 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)))))) =>
                  (p'12858 k))
                fun (a'12859 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))))) =>
                (DamlLF.bindM
                  (a'12859 «$$dOrdᵥ»)
                  fun (f'12860 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)))) =>
                  (f'12860 «$$dShowᵥ»)))
              fun (a'12862 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))) =>
              (a'12861 a'12862)))))))))
termination_by structural fuel
/-- Daml-LF value DA.Set:$$cshowList -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshowList» (fuel : Nat) : DamlLF.M (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (k : Type) [DamlLF.DamlType k] =>
      (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
        (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k)) =>
          (DamlLF.bindM
            (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))
            fun (a'12866 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String)))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$fShowSet» fuel)
                  fun (p'12863 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)))))) =>
                  (p'12863 k))
                fun (a'12864 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))))) =>
                (DamlLF.bindM
                  (a'12864 «$$dOrdᵥ»)
                  fun (f'12865 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)))) =>
                  (f'12865 «$$dShowᵥ»)))
              fun (a'12867 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))) =>
              (a'12866 a'12867)))))))))
termination_by structural fuel
/-- Daml-LF value DA.Set:$$fShowSet -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$fShowSet» (fuel : Nat) : DamlLF.M (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (k : Type) [DamlLF.DamlType k] =>
      (DamlLF.pureM (fun («$$dOrdᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k)) =>
        (DamlLF.pureM (fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k)) =>
          (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshow» k)
              fun (a'12871 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M String)))) =>
              (DamlLF.bindM
                (a'12871 «$$dOrdᵥ»)
                fun (f'12872 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M String))) =>
                (f'12872 «$$dShowᵥ»)))) (fun («_ᵥ» : Unit) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshowList» fuel)
                fun (p'12873 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String)))))) =>
                (p'12873 k))
              fun (a'12874 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String))))) =>
              (DamlLF.bindM
                (a'12874 «$$dOrdᵥ»)
                fun (f'12875 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String)))) =>
                (f'12875 «$$dShowᵥ»)))) (fun («_ᵥ» : Unit) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$cshowsPrec» fuel)
                fun (p'12868 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String))))))) =>
                (p'12868 k))
              fun (a'12869 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String)))))) =>
              (DamlLF.bindM
                (a'12869 «$$dOrdᵥ»)
                fun (f'12870 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String))))) =>
                (f'12870 «$$dShowᵥ»)))) : (DamlLF.LFStruct.S13 (Unit → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M String)) (Unit → DamlLF.M ((List (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k) → DamlLF.M (String → DamlLF.M String)))))))))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Replay:$$cshowsPrec5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshowsPrec5» : DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (String → DamlLF.M String))) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.«$$fShowSet» DamlLF.defaultFuel)
        fun (p'12876 : (∀ (k : Type) [DamlLF.DamlType k], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord k) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show k) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set k)))))) =>
        (p'12876 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))
      fun (a'12877 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fOrdDigestNibbleSuffix» DamlLF.defaultFuel)
        fun (a'12878 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
        (DamlLF.bindM
          (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fShowDigestNibbleSuffix» DamlLF.defaultFuel)
          fun (a'12879 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
          (DamlLF.bindM
            (a'12877 a'12878)
            fun (f'12880 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))) =>
            (f'12880 a'12879)))))
    fun («$$dShowᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))) =>
    (DamlLF.pureM (fun («aᵥ» : Int) =>
      (DamlLF.pureM (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
        (let «b1ᵥ» : DamlLF.Party :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.guardianGovernance «dsᵥ»);
          (let «b2ᵥ» : String :=
            (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«namespace» «dsᵥ»);
            (let «b3ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix :=
              (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«prefix» «dsᵥ»);
              (let «b4ᵥ» : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
                (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.consumed «dsᵥ»);
                (DamlLF.bindM
                  (DamlLF.Builtin.greaterEq (α := Int) «aᵥ» (11 : Int))
                  fun (a'12926 : Bool) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_10»
                      fun (a'12924 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_9»
                          fun (a'12922 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                  fun (g'12881 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                  (g'12881 String))
                                fun (g'12882 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                (g'12882 String))
                              fun (a'12918 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_1»
                                  fun (a'12883 : (DamlLF.Party → DamlLF.M (String → DamlLF.M String))) =>
                                  (a'12883 «b1ᵥ»))
                                fun (a'12919 : (String → DamlLF.M String)) =>
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_6»
                                    fun (a'12916 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_8»
                                        fun (a'12914 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                        (DamlLF.bindM
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                fun (g'12884 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                (g'12884 String))
                                              fun (g'12885 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                              (g'12885 String))
                                            fun (a'12910 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                            (DamlLF.bindM
                                              (DamlLF.bindM
                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_2»
                                                fun (a'12886 : (String → DamlLF.M (String → DamlLF.M String))) =>
                                                (a'12886 «b2ᵥ»))
                                              fun (a'12911 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_6»
                                                  fun (a'12908 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (DamlLF.bindM
                                                    (DamlLF.bindM
                                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_7»
                                                      fun (a'12906 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                      (DamlLF.bindM
                                                        (DamlLF.bindM
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                              fun (g'12887 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                              (g'12887 String))
                                                            fun (g'12888 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                            (g'12888 String))
                                                          fun (a'12902 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                          (DamlLF.bindM
                                                            (DamlLF.bindM
                                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_3»
                                                              fun (a'12889 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (String → DamlLF.M String))) =>
                                                              (a'12889 «b3ᵥ»))
                                                            fun (a'12903 : (String → DamlLF.M String)) =>
                                                            (DamlLF.bindM
                                                              (DamlLF.bindM
                                                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_6»
                                                                fun (a'12900 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                (DamlLF.bindM
                                                                  (DamlLF.bindM
                                                                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_5»
                                                                    fun (a'12898 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                    (DamlLF.bindM
                                                                      (DamlLF.bindM
                                                                        (DamlLF.bindM
                                                                          (DamlLF.bindM
                                                                            (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» String)
                                                                            fun (g'12890 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M c) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M c)))))) =>
                                                                            (g'12890 String))
                                                                          fun (g'12891 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((String → DamlLF.M String) → DamlLF.M ((a → DamlLF.M String) → DamlLF.M (a → DamlLF.M String))))) =>
                                                                          (g'12891 String))
                                                                        fun (a'12894 : ((String → DamlLF.M String) → DamlLF.M ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                        (DamlLF.bindM
                                                                          (DamlLF.bindM
                                                                            (DamlLF.bindM
                                                                              ((DamlLF.LFStruct.S13.m_showsPrec «$$dShowᵥ») ())
                                                                              fun (f'12892 : (Int → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (String → DamlLF.M String)))) =>
                                                                              (f'12892 (0 : Int)))
                                                                            fun (f'12893 : ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (String → DamlLF.M String))) =>
                                                                            (f'12893 «b4ᵥ»))
                                                                          fun (a'12895 : (String → DamlLF.M String)) =>
                                                                          (DamlLF.bindM
                                                                            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_$$cshowsPrec5_4»
                                                                            fun (a'12896 : (String → DamlLF.M String)) =>
                                                                            (DamlLF.bindM
                                                                              (a'12894 a'12895)
                                                                              fun (f'12897 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                              (f'12897 a'12896)))))
                                                                      fun (a'12899 : (String → DamlLF.M String)) =>
                                                                      (a'12898 a'12899)))
                                                                  fun (a'12901 : (String → DamlLF.M String)) =>
                                                                  (a'12900 a'12901)))
                                                              fun (a'12904 : (String → DamlLF.M String)) =>
                                                              (DamlLF.bindM
                                                                (a'12902 a'12903)
                                                                fun (f'12905 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                                (f'12905 a'12904)))))
                                                        fun (a'12907 : (String → DamlLF.M String)) =>
                                                        (a'12906 a'12907)))
                                                    fun (a'12909 : (String → DamlLF.M String)) =>
                                                    (a'12908 a'12909)))
                                                fun (a'12912 : (String → DamlLF.M String)) =>
                                                (DamlLF.bindM
                                                  (a'12910 a'12911)
                                                  fun (f'12913 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                                  (f'12913 a'12912)))))
                                          fun (a'12915 : (String → DamlLF.M String)) =>
                                          (a'12914 a'12915)))
                                      fun (a'12917 : (String → DamlLF.M String)) =>
                                      (a'12916 a'12917)))
                                  fun (a'12920 : (String → DamlLF.M String)) =>
                                  (DamlLF.bindM
                                    (a'12918 a'12919)
                                    fun (f'12921 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                                    (f'12921 a'12920)))))
                            fun (a'12923 : (String → DamlLF.M String)) =>
                            (a'12922 a'12923)))
                        fun (a'12925 : (String → DamlLF.M String)) =>
                        (a'12924 a'12925)))
                    fun (a'12927 : (String → DamlLF.M String)) =>
                    (DamlLF.bindM
                      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.showParen a'12926)
                      fun (f'12928 : ((String → DamlLF.M String) → DamlLF.M (String → DamlLF.M String))) =>
                      (f'12928 a'12927)))))))))))))

mutual
/-- Daml-LF value Wormhole.Core.Replay:$$cshowList5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshowList5» (fuel : Nat) : DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (String → DamlLF.M String)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshowList» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
      fun (a'12929 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (String → DamlLF.M String)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$fShowGuardianGovernanceReplayNode» fuel)
        fun (a'12930 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
        (a'12929 a'12930)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Replay:$$cshow5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshow5» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Show.«$$dmshow» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
      fun (a'12931 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$fShowGuardianGovernanceReplayNode» fuel)
        fun (a'12932 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
        (a'12931 a'12932)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Replay:$$fShowGuardianGovernanceReplayNode -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$fShowGuardianGovernanceReplayNode» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S13.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshow5» fuel)) (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshowList5» fuel)) (fun («_ᵥ» : Unit) =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$cshowsPrec5») : (DamlLF.LFStruct.S13 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String)) (Unit → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (String → DamlLF.M String)))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_GuardianGovernanceReplayNode_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_1» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$fShowGuardianGovernanceReplayNode» DamlLF.defaultFuel)
      fun (s'12933 : (LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) =>
      (DamlLF.pureM (DamlLF.LFStruct.S13.m_show s'12933)))
    fun (a'12934 : (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String))) =>
    (a'12934 ()))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_GuardianGovernanceReplayNode_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_2» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'12935 : String) =>
    (DamlLF.pureM (fun (x'12936 : String) =>
      (DamlLF.Builtin.appendText x'12935 x'12936)))) "Template precondition violated: ")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_checkIsLowercaseHex_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_1» : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.patError LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased)
      fun (g'12937 : (∀ (r : Type) [DamlLF.DamlType r], DamlLF.M (String → DamlLF.M r))) =>
      (g'12937 (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int)))
    fun (a'12938 : (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))) =>
    (a'12938 "daml/Wormhole/Core/Bytes.daml:97:5-76|[codePoint0,\n                                       codePoint9,\n                                       codePointA,\n                                       codePointF]"))

/-- Daml-LF value DA.Text:toCodePoints -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.toCodePoints : (String → DamlLF.M (List Int)) :=
  (fun (x'12939 : String) =>
    (DamlLF.Builtin.textToCodePoints x'12939))

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_checkIsLowercaseHex_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_2» : DamlLF.M (List Int) :=
  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.toCodePoints "09af")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_checkIsLowercaseHex_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_3» : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int) :=
  (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int)) :=
    (fun («ds1ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_1»);
    (DamlLF.bindM
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_2»
      fun (m'12940 : (List Int)) =>
      (match m'12940 with
        | «codePoint0ᵥ» :: «ds1ᵥ» =>
          (match «ds1ᵥ» with
            | «codePoint9ᵥ» :: «ds2ᵥ» =>
              (match «ds2ᵥ» with
                | «codePointAᵥ» :: «ds3ᵥ» =>
                  (match «ds3ᵥ» with
                    | «codePointFᵥ» :: «ds4ᵥ» =>
                      (match «ds4ᵥ» with
                        | [] =>
                          (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4.mk Int Int Int Int «codePoint0ᵥ» «codePoint9ᵥ» «codePointAᵥ» «codePointFᵥ»))
                        | _ =>
                          («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))
                    | _ =>
                      («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))
                | _ =>
                  («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))
            | _ =>
              («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))
        | _ =>
          («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int))))

/-- Daml-LF value DA.Internal.Prelude:all -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.all : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M Bool) → DamlLF.M ((List a) → DamlLF.M Bool))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («fᵥ» : (a → DamlLF.M Bool)) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.foldl Bool)
          fun (g'12941 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((Bool → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M (Bool → DamlLF.M ((List a) → DamlLF.M Bool))))) =>
          (g'12941 a))
        fun (a'12942 : ((Bool → DamlLF.M (a → DamlLF.M Bool)) → DamlLF.M (Bool → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
        (DamlLF.bindM
          (a'12942 (fun («bᵥ» : Bool) =>
            (DamlLF.pureM (fun («xᵥ» : a) =>
              (match «bᵥ» with
                | true =>
                  («fᵥ» «xᵥ»)
                | false =>
                  (DamlLF.pureM false) : DamlLF.M Bool)))))
          fun (f'12943 : (Bool → DamlLF.M ((List a) → DamlLF.M Bool))) =>
          (f'12943 true))))))

/-- Daml-LF value Wormhole.Core.Bytes:checkIsLowercaseHex -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkIsLowercaseHex : (String → DamlLF.M Bool) :=
  (fun («hexTextᵥ» : String) =>
    (DamlLF.bindM
      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_checkIsLowercaseHex_3»
      fun («dsᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4 Int Int Int Int)) =>
      (let «codePoint0ᵥ» : Int :=
        (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._1 Int Int Int Int «dsᵥ»);
        (let «codePoint9ᵥ» : Int :=
          (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._2 Int Int Int Int «dsᵥ»);
          (let «codePointAᵥ» : Int :=
            (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._3 Int Int Int Int «dsᵥ»);
            (let «codePointFᵥ» : Int :=
              (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple4._4 Int Int Int Int «dsᵥ»);
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.all Int)
                fun (a'12947 : ((Int → DamlLF.M Bool) → DamlLF.M ((List Int) → DamlLF.M Bool))) =>
                (DamlLF.bindM
                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.toCodePoints «hexTextᵥ»)
                  fun (a'12948 : (List Int)) =>
                  (DamlLF.bindM
                    (a'12947 (fun («codePointᵥ» : Int) =>
                      (DamlLF.bindM
                        (DamlLF.bindM
                          (DamlLF.Builtin.greaterEq (α := Int) «codePointᵥ» «codePoint0ᵥ»)
                          fun (m'12944 : Bool) =>
                          (match m'12944 with
                            | true =>
                              (DamlLF.Builtin.lessEq (α := Int) «codePointᵥ» «codePoint9ᵥ»)
                            | false =>
                              (DamlLF.pureM false) : DamlLF.M Bool))
                        fun (m'12945 : Bool) =>
                        (match m'12945 with
                          | true =>
                            (DamlLF.pureM true)
                          | false =>
                            (DamlLF.bindM
                              (DamlLF.Builtin.greaterEq (α := Int) «codePointᵥ» «codePointAᵥ»)
                              fun (m'12946 : Bool) =>
                              (match m'12946 with
                                | true =>
                                  (DamlLF.Builtin.lessEq (α := Int) «codePointᵥ» «codePointFᵥ»)
                                | false =>
                                  (DamlLF.pureM false) : DamlLF.M Bool)) : DamlLF.M Bool))))
                    fun (f'12949 : ((List Int) → DamlLF.M Bool)) =>
                    (f'12949 a'12948))))))))))

/-- Daml-LF value Wormhole.Core.Replay:nttReplayNamespaceHashNibbles -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttReplayNamespaceHashNibbles : Int :=
  (64 : Int)

mutual
/-- Daml-LF value DA.Internal.Prelude:drop -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.drop (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (List a)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («nᵥ» : Int) =>
        (DamlLF.pureM (fun («xsᵥ» : (List a)) =>
          (DamlLF.bindM
            (DamlLF.Builtin.lessEq (α := Int) «nᵥ» (0 : Int))
            fun (m'12950 : Bool) =>
            (match m'12950 with
              | false =>
                (match «xsᵥ» with
                  | [] =>
                    (DamlLF.pureM ([] : List a))
                  | «dsᵥ» :: «xs2ᵥ» =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.drop fuel)
                        fun (p'12951 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                        (p'12951 a))
                      fun (a'12952 : (Int → DamlLF.M ((List a) → DamlLF.M (List a)))) =>
                      (DamlLF.bindM
                        (DamlLF.Builtin.subInt64 «nᵥ» (1 : Int))
                        fun (a'12953 : Int) =>
                        (DamlLF.bindM
                          (a'12952 a'12953)
                          fun (f'12954 : ((List a) → DamlLF.M (List a))) =>
                          (f'12954 «xs2ᵥ»)))) : DamlLF.M (List a))
              | true =>
                (DamlLF.pureM «xsᵥ») : DamlLF.M (List a)))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.Text:implode -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.implode : ((List String) → DamlLF.M String) :=
  (fun (x'12955 : (List String)) =>
    (DamlLF.Builtin.implodeText x'12955))

/-- Daml-LF value DA.Text:$$$$sc_drop_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.«$$$$sc_drop_1» : DamlLF.M ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M String)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List String))
        fun (g'12956 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12956 String))
      fun (g'12957 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M String) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M String))))) =>
      (g'12957 String))
    fun (a'12958 : (((List String) → DamlLF.M String) → DamlLF.M ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M String)))) =>
    (a'12958 LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.implode))

/-- Daml-LF value DA.Text:explode -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.explode : (String → DamlLF.M (List String)) :=
  (fun (x'12959 : String) =>
    (DamlLF.Builtin.explodeText x'12959))

/-- Daml-LF value DA.Text:drop -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.drop : (Int → DamlLF.M (String → DamlLF.M String)) :=
  (fun («nᵥ» : Int) =>
    (DamlLF.bindM
      LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.«$$$$sc_drop_1»
      fun (a'12967 : ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M String))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List String))
              fun (g'12960 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M c)))))) =>
              (g'12960 (List String)))
            fun (g'12961 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M (List String)) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M (List String)))))) =>
            (g'12961 String))
          fun (a'12964 : (((List String) → DamlLF.M (List String)) → DamlLF.M ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M (List String))))) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.drop DamlLF.defaultFuel)
                fun (p'12962 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M (List a))))) =>
                (p'12962 String))
              fun (a'12963 : (Int → DamlLF.M ((List String) → DamlLF.M (List String)))) =>
              (a'12963 «nᵥ»))
            fun (a'12965 : ((List String) → DamlLF.M (List String))) =>
            (DamlLF.bindM
              (a'12964 a'12965)
              fun (f'12966 : ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M (List String)))) =>
              (f'12966 LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.explode))))
        fun (a'12968 : (String → DamlLF.M (List String))) =>
        (a'12967 a'12968))))

/-- Daml-LF value DA.List:$$$$sc_isPrefixOf_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_isPrefixOf_1» : DamlLF.M Bool :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.Control.Exception.Base.patError LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased)
      fun (g'12969 : (∀ (r : Type) [DamlLF.DamlType r], DamlLF.M (String → DamlLF.M r))) =>
      (g'12969 Bool))
    fun (a'12970 : (String → DamlLF.M Bool)) =>
    (a'12970 "compiler/damlc/daml-stdlib-src/DA/List.daml:(326,1)-(328,55)|function isPrefixOf"))

/-- Daml-LF value DA.List:$$$$sc_isPrefixOf_2 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_isPrefixOf_2» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Bool) :=
  (fun («ds2ᵥ» : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») =>
    LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_isPrefixOf_1»)

mutual
/-- Daml-LF value DA.List:isPrefixOf -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.List.isPrefixOf (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool)))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
        (DamlLF.pureM (fun («dsᵥ» : (List a)) =>
          (DamlLF.pureM (fun («ds1ᵥ» : (List a)) =>
            (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Bool) :=
              LF_daml_stdlib_3_7_3_dcdd7130.DA.List.«$$$$sc_isPrefixOf_2»;
              (match «dsᵥ» with
                | [] =>
                  (DamlLF.pureM true)
                | _ =>
                  (match «ds1ᵥ» with
                    | [] =>
                      (DamlLF.pureM false)
                    | _ =>
                      (match «dsᵥ» with
                        | «xᵥ» :: «xsᵥ» =>
                          (match «ds1ᵥ» with
                            | «yᵥ» :: «ysᵥ» =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  (DamlLF.bindM
                                    ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                                    fun (f'12971 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                                    (f'12971 «xᵥ»))
                                  fun (f'12972 : (a → DamlLF.M Bool)) =>
                                  (f'12972 «yᵥ»))
                                fun (m'12973 : Bool) =>
                                (match m'12973 with
                                  | true =>
                                    (DamlLF.bindM
                                      (DamlLF.bindM
                                        (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.isPrefixOf fuel)
                                        fun (p'12974 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool))))) =>
                                        (p'12974 a))
                                      fun (a'12975 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool)))) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (a'12975 «$$dEqᵥ»)
                                          fun (f'12976 : ((List a) → DamlLF.M ((List a) → DamlLF.M Bool))) =>
                                          (f'12976 «xsᵥ»))
                                        fun (f'12977 : ((List a) → DamlLF.M Bool)) =>
                                        (f'12977 «ysᵥ»)))
                                  | false =>
                                    (DamlLF.pureM false) : DamlLF.M Bool))
                            | _ =>
                              («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool)
                        | _ =>
                          («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool) : DamlLF.M Bool) : DamlLF.M Bool))))))))))
termination_by structural fuel
end

/-- Daml-LF value DA.Text:$$$$sc_isPrefixOf_1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.«$$$$sc_isPrefixOf_1» : DamlLF.M ((List String) → DamlLF.M ((List String) → DamlLF.M Bool)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.List.isPrefixOf DamlLF.defaultFuel)
      fun (p'12978 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((List a) → DamlLF.M ((List a) → DamlLF.M Bool))))) =>
      (p'12978 String))
    fun (a'12979 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String) → DamlLF.M ((List String) → DamlLF.M ((List String) → DamlLF.M Bool)))) =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqText» DamlLF.defaultFuel)
      fun (a'12980 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String)) =>
      (a'12979 a'12980)))

/-- Daml-LF value DA.Text:isPrefixOf -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.isPrefixOf : (String → DamlLF.M (String → DamlLF.M Bool)) :=
  (fun («aᵥ» : String) =>
    (DamlLF.pureM (fun («bᵥ» : String) =>
      (DamlLF.bindM
        LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.«$$$$sc_isPrefixOf_1»
        fun (a'12981 : ((List String) → DamlLF.M ((List String) → DamlLF.M Bool))) =>
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.explode «aᵥ»)
          fun (a'12982 : (List String)) =>
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.explode «bᵥ»)
            fun (a'12983 : (List String)) =>
            (DamlLF.bindM
              (a'12981 a'12982)
              fun (f'12984 : ((List String) → DamlLF.M Bool)) =>
              (f'12984 a'12983))))))))

/-- Daml-LF value DA.Internal.Prelude:length -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.length : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((List a) → DamlLF.M Int)) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.foldl Int)
        fun (g'12985 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((Int → DamlLF.M (a → DamlLF.M Int)) → DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M Int))))) =>
        (g'12985 a))
      fun (a'12986 : ((Int → DamlLF.M (a → DamlLF.M Int)) → DamlLF.M (Int → DamlLF.M ((List a) → DamlLF.M Int)))) =>
      (DamlLF.bindM
        (a'12986 (fun («lᵥ» : Int) =>
          (DamlLF.pureM (fun («dsᵥ» : a) =>
            (DamlLF.Builtin.addInt64 «lᵥ» (1 : Int))))))
        fun (f'12987 : (Int → DamlLF.M ((List a) → DamlLF.M Int))) =>
        (f'12987 (0 : Int)))))

/-- Daml-LF value DA.Text:length -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length : DamlLF.M (String → DamlLF.M Int) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (List String))
        fun (g'12988 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'12988 Int))
      fun (g'12989 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((List String) → DamlLF.M Int) → DamlLF.M ((a → DamlLF.M (List String)) → DamlLF.M (a → DamlLF.M Int))))) =>
      (g'12989 String))
    fun (a'12990 : (((List String) → DamlLF.M Int) → DamlLF.M ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M Int)))) =>
    (DamlLF.bindM
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.length String)
      fun (a'12991 : ((List String) → DamlLF.M Int)) =>
      (DamlLF.bindM
        (a'12990 a'12991)
        fun (f'12992 : ((String → DamlLF.M (List String)) → DamlLF.M (String → DamlLF.M Int))) =>
        (f'12992 LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.explode))))

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceIsPrefixedHash -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsPrefixedHash : (String → DamlLF.M (String → DamlLF.M Bool)) :=
  (fun («namespacePrefixᵥ» : String) =>
    (DamlLF.pureM (fun («namespaceᵥ» : String) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.isPrefixOf «namespacePrefixᵥ»)
          fun (f'12993 : (String → DamlLF.M Bool)) =>
          (f'12993 «namespaceᵥ»))
        fun (m'12994 : Bool) =>
        (match m'12994 with
          | true =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                  fun (a'12995 : (String → DamlLF.M Int)) =>
                  (a'12995 «namespaceᵥ»))
                fun (a'12998 : Int) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    (DamlLF.bindM
                      LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                      fun (a'12996 : (String → DamlLF.M Int)) =>
                      (a'12996 «namespacePrefixᵥ»))
                    fun (a'12997 : Int) =>
                    (DamlLF.Builtin.addInt64 a'12997 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttReplayNamespaceHashNibbles))
                  fun (a'12999 : Int) =>
                  (DamlLF.Builtin.equal (α := Int) a'12998 a'12999)))
              fun (m'13000 : Bool) =>
              (match m'13000 with
                | true =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                        fun (a'13001 : (String → DamlLF.M Int)) =>
                        (a'13001 «namespacePrefixᵥ»))
                      fun (a'13002 : Int) =>
                      (DamlLF.bindM
                        (LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.drop a'13002)
                        fun (f'13003 : (String → DamlLF.M String)) =>
                        (f'13003 «namespaceᵥ»)))
                    fun (a'13004 : String) =>
                    (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkIsLowercaseHex a'13004))
                | false =>
                  (DamlLF.pureM false) : DamlLF.M Bool))
          | false =>
            (DamlLF.pureM false) : DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.Replay:nttGovernanceReplayNamespacePrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttGovernanceReplayNamespacePrefix : String :=
  "ntt-governance:"

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceIsNttGovernance -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttGovernance : DamlLF.M (String → DamlLF.M Bool) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsPrefixedHash LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttGovernanceReplayNamespacePrefix)

/-- Daml-LF value Wormhole.Core.Replay:nttManagerReplayNamespacePrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttManagerReplayNamespacePrefix : String :=
  "ntt:"

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceIsNttManager -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttManager : DamlLF.M (String → DamlLF.M Bool) :=
  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsPrefixedHash LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.nttManagerReplayNamespacePrefix)

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceIsNttGuardianGovernanceTrie -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttGuardianGovernanceTrie : (String → DamlLF.M Bool) :=
  (fun («namespaceᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.bindM
        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttManager
        fun (a'13005 : (String → DamlLF.M Bool)) =>
        (a'13005 «namespaceᵥ»))
      fun (m'13006 : Bool) =>
      (match m'13006 with
        | true =>
          (DamlLF.pureM true)
        | false =>
          (DamlLF.bindM
            LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttGovernance
            fun (a'13007 : (String → DamlLF.M Bool)) =>
            (a'13007 «namespaceᵥ»)) : DamlLF.M Bool)))

/-- Daml-LF value Wormhole.Core.Replay:claimedRootsNamespace -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.claimedRootsNamespace : String :=
  "wormhole-core:replay-roots"

/-- Daml-LF value Wormhole.Core.Replay:coreGovernanceReplayNamespace -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.coreGovernanceReplayNamespace : String :=
  "wormhole-core:governance"

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceIsGuardianGovernanceOwned -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsGuardianGovernanceOwned : (String → DamlLF.M Bool) :=
  (fun («namespaceᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.Builtin.equal (α := String) «namespaceᵥ» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.claimedRootsNamespace)
      fun (m'13008 : Bool) =>
      (match m'13008 with
        | true =>
          (DamlLF.pureM true)
        | false =>
          (DamlLF.bindM
            (DamlLF.Builtin.equal (α := String) «namespaceᵥ» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.coreGovernanceReplayNamespace)
            fun (m'13009 : Bool) =>
            (match m'13009 with
              | true =>
                (DamlLF.pureM true)
              | false =>
                (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsNttGuardianGovernanceTrie «namespaceᵥ») : DamlLF.M Bool)) : DamlLF.M Bool)))

/-- Daml-LF value Wormhole.Core.Replay:replayNamespaceMaxLength -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.replayNamespaceMaxLength : Int :=
  (128 : Int)

/-- Daml-LF value Wormhole.Core.Replay:replayNamespaceMinLength -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.replayNamespaceMinLength : Int :=
  (1 : Int)

/-- Daml-LF value Wormhole.Core.Replay:checkReplayNamespaceLengthIsInBounds -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceLengthIsInBounds : (String → DamlLF.M Bool) :=
  (fun («namespaceᵥ» : String) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
          fun (a'13010 : (String → DamlLF.M Int)) =>
          (a'13010 «namespaceᵥ»))
        fun (a'13011 : Int) =>
        (DamlLF.Builtin.greaterEq (α := Int) a'13011 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.replayNamespaceMinLength))
      fun (m'13012 : Bool) =>
      (match m'13012 with
        | true =>
          (DamlLF.bindM
            (DamlLF.bindM
              LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
              fun (a'13013 : (String → DamlLF.M Int)) =>
              (a'13013 «namespaceᵥ»))
            fun (a'13014 : Int) =>
            (DamlLF.Builtin.lessEq (α := Int) a'13014 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.replayNamespaceMaxLength))
        | false =>
          (DamlLF.pureM false) : DamlLF.M Bool)))

/-- Daml-LF value Wormhole.Core.Bytes:nibbleCountOfPrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.nibbleCountOfPrefix : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
    (match «dsᵥ» with
      | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «hexTextᵥ» =>
        (DamlLF.bindM
          LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
          fun (a'13015 : (String → DamlLF.M Int)) =>
          (a'13015 «hexTextᵥ»)) : DamlLF.M Int))

/-- Daml-LF value Wormhole.Core.Bytes:nibbleCountOfSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.nibbleCountOfSuffix : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Int) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (match «dsᵥ» with
      | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «hexTextᵥ» =>
        (DamlLF.bindM
          LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
          fun (a'13016 : (String → DamlLF.M Int)) =>
          (a'13016 «hexTextᵥ»)) : DamlLF.M Int))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003d$u003d12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d12» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
      (match «dsᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «a1ᵥ» =>
          (match «ds1ᵥ» with
            | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «b1ᵥ» =>
              (DamlLF.Builtin.equal (α := String) «a1ᵥ» «b1ᵥ») : DamlLF.M Bool) : DamlLF.M Bool))))

mutual
/-- Daml-LF value Wormhole.Core.Bytes:$$c$u002f$u003d12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d12» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)
      fun (a'13017 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibblePrefix» fuel)
        fun (a'13018 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)) =>
        (a'13017 a'13018)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$fEqDigestNibblePrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibblePrefix» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d12» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d12»)) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Bytes:$$chexTextOf11 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$chexTextOf11» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
    (match «dsᵥ» with
      | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «hexTextᵥ» =>
        (DamlLF.pureM «hexTextᵥ») : DamlLF.M String))

/-- Daml-LF value Wormhole.Core.Bytes:$$WDigestNibblePrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$WDigestNibblePrefix» : (String → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) :=
  (fun («dt_a1B3ᵥ» : String) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix.DigestNibblePrefix «dt_a1B3ᵥ»)))

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseNibbleCountInRange_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_1» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13019 : String) =>
    (DamlLF.pureM (fun (x'13020 : String) =>
      (DamlLF.Builtin.appendText x'13019 x'13020)))) " nibbles, got ")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseNibbleCountInRange_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_2» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13021 : String) =>
    (DamlLF.pureM (fun (x'13022 : String) =>
      (DamlLF.Builtin.appendText x'13021 x'13022)))) " to ")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseNibbleCountInRange_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_3» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13023 : String) =>
    (DamlLF.pureM (fun (x'13024 : String) =>
      (DamlLF.Builtin.appendText x'13023 x'13024)))) ": expected ")

/-- Daml-LF value Wormhole.Core.Bytes:parseLowercaseHexNibbles -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.parseLowercaseHexNibbles : (String → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))) :=
  (fun («typeNameᵥ» : String) =>
    (DamlLF.pureM (fun («hexTextᵥ» : String) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkIsLowercaseHex «hexTextᵥ»)
          fun (a'13025 : Bool) =>
          (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.not a'13025))
        fun (m'13026 : Bool) =>
        (match m'13026 with
          | false =>
            (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right String String «hexTextᵥ»))
          | true =>
            (DamlLF.bindM
              (DamlLF.Builtin.appendText «typeNameᵥ» ": not lowercase hex")
              fun (c'13027 : String) =>
              (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left String String c'13027))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))))))

/-- Daml-LF value DA.Internal.Prelude:$$c$u003e$u003e$u003d1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» : (∀ (e : Type) [DamlLF.DamlType e], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b)))))) :=
  (fun (e : Type) [DamlLF.DamlType e] =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («dsᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e a)) =>
          (DamlLF.pureM (fun («ds1ᵥ» : (a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b))) =>
            (match «dsᵥ» with
              | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left «e1ᵥ» =>
                (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left e b «e1ᵥ»))
              | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right «a1ᵥ» =>
                («ds1ᵥ» «a1ᵥ») : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b)))))))))))

/-- Daml-LF value Wormhole.Core.Bytes:parseNibbleCountInRange -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.parseNibbleCountInRange : (String → DamlLF.M (Int → DamlLF.M (Int → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))))) :=
  (fun («typeNameᵥ» : String) =>
    (DamlLF.pureM (fun («minimumNibblesᵥ» : Int) =>
      (DamlLF.pureM (fun («maximumNibblesᵥ» : Int) =>
        (DamlLF.pureM (fun («hexTextᵥ» : String) =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$c$u003e$u003e$u003d1» String)
                fun (g'13028 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                (g'13028 String))
              fun (g'13029 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
              (g'13029 String))
            fun (a'13051 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)))) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.parseLowercaseHexNibbles «typeNameᵥ»)
                fun (f'13030 : (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))) =>
                (f'13030 «hexTextᵥ»))
              fun (a'13052 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) =>
              (DamlLF.bindM
                (a'13051 a'13052)
                fun (f'13053 : ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))) =>
                (f'13053 (fun («nibblesᵥ» : String) =>
                  (DamlLF.bindM
                    (DamlLF.bindM
                      (DamlLF.bindM
                        (DamlLF.bindM
                          LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                          fun (a'13031 : (String → DamlLF.M Int)) =>
                          (a'13031 «nibblesᵥ»))
                        fun (a'13032 : Int) =>
                        (DamlLF.Builtin.greaterEq (α := Int) a'13032 «minimumNibblesᵥ»))
                      fun (m'13033 : Bool) =>
                      (match m'13033 with
                        | true =>
                          (DamlLF.bindM
                            (DamlLF.bindM
                              LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                              fun (a'13034 : (String → DamlLF.M Int)) =>
                              (a'13034 «nibblesᵥ»))
                            fun (a'13035 : Int) =>
                            (DamlLF.Builtin.lessEq (α := Int) a'13035 «maximumNibblesᵥ»))
                        | false =>
                          (DamlLF.pureM false) : DamlLF.M Bool))
                    fun (m'13036 : Bool) =>
                    (match m'13036 with
                      | true =>
                        (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right String String «nibblesᵥ»))
                      | false =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            (DamlLF.bindM
                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_3»
                              fun (a'13047 : (String → DamlLF.M String)) =>
                              (DamlLF.bindM
                                (DamlLF.bindM
                                  (DamlLF.Builtin.int64ToText «minimumNibblesᵥ»)
                                  fun (a'13045 : String) =>
                                  (DamlLF.bindM
                                    (DamlLF.bindM
                                      LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_2»
                                      fun (a'13043 : (String → DamlLF.M String)) =>
                                      (DamlLF.bindM
                                        (DamlLF.bindM
                                          (DamlLF.Builtin.int64ToText «maximumNibblesᵥ»)
                                          fun (a'13041 : String) =>
                                          (DamlLF.bindM
                                            (DamlLF.bindM
                                              LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseNibbleCountInRange_1»
                                              fun (a'13039 : (String → DamlLF.M String)) =>
                                              (DamlLF.bindM
                                                (DamlLF.bindM
                                                  (DamlLF.bindM
                                                    LF_daml_stdlib_3_7_3_dcdd7130.DA.Text.length
                                                    fun (a'13037 : (String → DamlLF.M Int)) =>
                                                    (a'13037 «nibblesᵥ»))
                                                  fun (a'13038 : Int) =>
                                                  (DamlLF.Builtin.int64ToText a'13038))
                                                fun (a'13040 : String) =>
                                                (a'13039 a'13040)))
                                            fun (a'13042 : String) =>
                                            (DamlLF.Builtin.appendText a'13041 a'13042)))
                                        fun (a'13044 : String) =>
                                        (a'13043 a'13044)))
                                    fun (a'13046 : String) =>
                                    (DamlLF.Builtin.appendText a'13045 a'13046)))
                                fun (a'13048 : String) =>
                                (a'13047 a'13048)))
                            fun (a'13049 : String) =>
                            (DamlLF.Builtin.appendText «typeNameᵥ» a'13049))
                          fun (c'13050 : String) =>
                          (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left String String c'13050))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)))))))))))))))

/-- Daml-LF value DA.Internal.Prelude:$$cfmap1 -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$cfmap1» : (∀ (e : Type) [DamlLF.DamlType e], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b)))))) :=
  (fun (e : Type) [DamlLF.DamlType e] =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («dsᵥ» : (a → DamlLF.M b)) =>
          (DamlLF.pureM (fun («ds1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e a)) =>
            (match «ds1ᵥ» with
              | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left «e1ᵥ» =>
                (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left e b «e1ᵥ»))
              | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right «a1ᵥ» =>
                (DamlLF.bindM
                  («dsᵥ» «a1ᵥ»)
                  fun (c'13054 : b) =>
                  (DamlLF.pureM (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right e b c'13054))) : DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either e b)))))))))))

/-- Daml-LF value Wormhole.Core.Bytes:$$cparseHexText12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cparseHexText12» : DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))
        fun (g'13055 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'13055 (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)))
      fun (g'13056 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)))))) =>
      (g'13056 String))
    fun (a'13062 : (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)) → DamlLF.M ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix))))) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$cfmap1» String)
            fun (g'13057 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
            (g'13057 String))
          fun (g'13058 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((String → DamlLF.M b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
          (g'13058 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix))
        fun (a'13059 : ((String → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)))) =>
        (a'13059 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$WDigestNibblePrefix»))
      fun (a'13063 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.parseNibbleCountInRange "DigestNibblePrefix")
            fun (f'13060 : (Int → DamlLF.M (Int → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))))) =>
            (f'13060 (0 : Int)))
          fun (f'13061 : (Int → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)))) =>
          (f'13061 (63 : Int)))
        fun (a'13064 : (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))) =>
        (DamlLF.bindM
          (a'13062 a'13063)
          fun (f'13065 : ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)))) =>
          (f'13065 a'13064)))))

/-- Daml-LF value Wormhole.Core.Bytes:$$fHexEncodedValueDigestNibblePrefix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fHexEncodedValueDigestNibblePrefix» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) :=
  (DamlLF.LFStruct.S258.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$chexTextOf11»)) (fun («_ᵥ» : Unit) =>
    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cparseHexText12») : (DamlLF.LFStruct.S258 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M String)) (Unit → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)))))

/-- Daml-LF value GHC.Classes:$$c$u003d$u003d1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d1» : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
      (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
        (DamlLF.pureM (fun («$$dEq1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b)) =>
          (DamlLF.pureM (fun («dsᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) =>
            (DamlLF.pureM (fun («ds1ᵥ» : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) =>
              (let «failᵥ» : (LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» → DamlLF.M Bool) :=
                LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$$$sc_$$c$u003d$u003d2_1»;
                (match «dsᵥ» with
                  | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left «a1ᵥ» =>
                    (match «ds1ᵥ» with
                      | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Left «b1ᵥ» =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEqᵥ») ())
                            fun (f'13066 : (a → DamlLF.M (a → DamlLF.M Bool))) =>
                            (f'13066 «a1ᵥ»))
                          fun (f'13067 : (a → DamlLF.M Bool)) =>
                          (f'13067 «b1ᵥ»))
                      | _ =>
                        («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool)
                  | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right «a1ᵥ» =>
                    (match «ds1ᵥ» with
                      | LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right «b1ᵥ» =>
                        (DamlLF.bindM
                          (DamlLF.bindM
                            ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEq1ᵥ») ())
                            fun (f'13068 : (b → DamlLF.M (b → DamlLF.M Bool))) =>
                            (f'13068 «a1ᵥ»))
                          fun (f'13069 : (b → DamlLF.M Bool)) =>
                          (f'13069 «b1ᵥ»))
                      | _ =>
                        («failᵥ» LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«void$u0023») : DamlLF.M Bool) : DamlLF.M Bool)))))))))))))

mutual
/-- Daml-LF value GHC.Classes:$$c$u002f$u003d1 -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u002f$u003d1» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
          (DamlLF.pureM (fun («$$dEq1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b)) =>
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b))
              fun (a'13074 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (DamlLF.bindM
                    (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqEither» fuel)
                    fun (p'13070 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b))))))) =>
                    (DamlLF.bindM
                      (p'13070 a)
                      fun (g'13071 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)))))) =>
                      (g'13071 b)))
                  fun (a'13072 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b))))) =>
                  (DamlLF.bindM
                    (a'13072 «$$dEqᵥ»)
                    fun (f'13073 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)))) =>
                    (f'13073 «$$dEq1ᵥ»)))
                fun (a'13075 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b))) =>
                (a'13074 a'13075)))))))))))
termination_by structural fuel
/-- Daml-LF value GHC.Classes:$$fEqEither -/
def LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqEither» (fuel : Nat) : DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b)))))) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (fun (a : Type) [DamlLF.DamlType a] =>
      (DamlLF.pureM (fun (b : Type) [DamlLF.DamlType b] =>
        (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
          (DamlLF.pureM (fun («$$dEq1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b)) =>
            (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u002f$u003d1» fuel)
                  fun (p'13079 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool))))))) =>
                  (DamlLF.bindM
                    (p'13079 a)
                    fun (g'13080 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))))) =>
                    (g'13080 b)))
                fun (a'13081 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool))))) =>
                (DamlLF.bindM
                  (a'13081 «$$dEqᵥ»)
                  fun (f'13082 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))) =>
                  (f'13082 «$$dEq1ᵥ»)))) (fun («_ᵥ» : Unit) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$c$u003d$u003d1» a)
                  fun (g'13076 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))))) =>
                  (g'13076 b))
                fun (a'13077 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool))))) =>
                (DamlLF.bindM
                  (a'13077 «$$dEqᵥ»)
                  fun (f'13078 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool)))) =>
                  (f'13078 «$$dEq1ᵥ»)))) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool))) (Unit → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b) → DamlLF.M Bool))))))))))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Bytes:checkHexValueIsWellFormed -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkHexValueIsWellFormed : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M Bool)))) :=
  (fun (a : Type) [DamlLF.DamlType a] =>
    (DamlLF.pureM (fun («$$dHexEncodedValueᵥ» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue a)) =>
      (DamlLF.pureM (fun («$$dEqᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a)) =>
        (DamlLF.bindM
          (DamlLF.bindM
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqEither» DamlLF.defaultFuel)
              fun (p'13083 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either a b))))))) =>
              (DamlLF.bindM
                (p'13083 String)
                fun (g'13084 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq b) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
                (g'13084 a)))
            fun (a'13085 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a))))) =>
            (DamlLF.bindM
              (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$fEqText» DamlLF.defaultFuel)
              fun (a'13086 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq String)) =>
              (DamlLF.bindM
                (a'13085 a'13086)
                fun (f'13087 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a)))) =>
                (f'13087 «$$dEqᵥ»))))
          fun («$$dEq1ᵥ» : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a))) =>
          (DamlLF.pureM (fun («hexValueᵥ» : a) =>
            (DamlLF.bindM
              (DamlLF.bindM
                (DamlLF.bindM
                  ((DamlLF.LFStruct.S258.m_hexTextOf «$$dHexEncodedValueᵥ») ())
                  fun (f'13088 : (a → DamlLF.M String)) =>
                  (f'13088 «hexValueᵥ»))
                fun (a'13089 : String) =>
                (DamlLF.bindM
                  ((DamlLF.LFStruct.S258.m_parseHexText «$$dHexEncodedValueᵥ») ())
                  fun (f'13090 : (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a))) =>
                  (f'13090 a'13089)))
              fun (a'13091 : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a)) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  ((DamlLF.LFStruct.S4.«m_$u003d$u003d» «$$dEq1ᵥ») ())
                  fun (f'13092 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M Bool))) =>
                  (f'13092 a'13091))
                fun (f'13093 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M Bool)) =>
                (f'13093 (@LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either.Right String a «hexValueᵥ»))))))))))))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_checkTrieNodeShapeIsWellFormed_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_1» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool) :=
  (DamlLF.bindM
    (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkHexValueIsWellFormed LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)
    fun (a'13094 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool)))) =>
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibblePrefix» DamlLF.defaultFuel)
      fun (a'13095 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix)) =>
      (DamlLF.bindM
        (a'13094 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fHexEncodedValueDigestNibblePrefix»)
        fun (f'13096 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool))) =>
        (f'13096 a'13095))))

/-- Daml-LF value Wormhole.Core.Bytes:$$chexTextOf12 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$chexTextOf12» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
    (match «dsᵥ» with
      | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «hexTextᵥ» =>
        (DamlLF.pureM «hexTextᵥ») : DamlLF.M String))

/-- Daml-LF value Wormhole.Core.Bytes:$$WDigestNibbleSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$WDigestNibbleSuffix» : (String → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
  (fun («dt_a1Boᵥ» : String) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix.DigestNibbleSuffix «dt_a1Boᵥ»)))

/-- Daml-LF value Wormhole.Core.Bytes:$$cparseHexText11 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cparseHexText11» : DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) :=
  (DamlLF.bindM
    (DamlLF.bindM
      (DamlLF.bindM
        (LF_daml_prim_0_0_0_c83d3218.GHC.Base.«$u002e» (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))
        fun (g'13097 : (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M c) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (a → DamlLF.M c)))))) =>
        (g'13097 (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))
      fun (g'13098 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) → DamlLF.M ((a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (a → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))))) =>
      (g'13098 String))
    fun (a'13104 : (((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) → DamlLF.M ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))))) =>
    (DamlLF.bindM
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.«$$cfmap1» String)
            fun (g'13099 : (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b)))))) =>
            (g'13099 String))
          fun (g'13100 : (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((String → DamlLF.M b) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String b))))) =>
          (g'13100 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))
        fun (a'13101 : ((String → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))) =>
        (a'13101 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$WDigestNibbleSuffix»))
      fun (a'13105 : ((LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String) → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))) =>
      (DamlLF.bindM
        (DamlLF.bindM
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.parseNibbleCountInRange "DigestNibbleSuffix")
            fun (f'13102 : (Int → DamlLF.M (Int → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))))) =>
            (f'13102 (1 : Int)))
          fun (f'13103 : (Int → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)))) =>
          (f'13103 (64 : Int)))
        fun (a'13106 : (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String))) =>
        (DamlLF.bindM
          (a'13104 a'13105)
          fun (f'13107 : ((String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String String)) → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))) =>
          (f'13107 a'13106)))))

/-- Daml-LF value Wormhole.Core.Bytes:$$fHexEncodedValueDigestNibbleSuffix -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fHexEncodedValueDigestNibbleSuffix» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
  (DamlLF.LFStruct.S258.mk (fun («_ᵥ» : Unit) =>
    (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$chexTextOf12»)) (fun («_ᵥ» : Unit) =>
    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$cparseHexText11») : (DamlLF.LFStruct.S258 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M String)) (Unit → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)))))

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_checkTrieNodeShapeIsWellFormed_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_2» : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool) :=
  (DamlLF.bindM
    (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.checkHexValueIsWellFormed LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
    fun (a'13108 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)))) =>
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqDigestNibbleSuffix» DamlLF.defaultFuel)
      fun (a'13109 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
      (DamlLF.bindM
        (a'13108 LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fHexEncodedValueDigestNibbleSuffix»)
        fun (f'13110 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool))) =>
        (f'13110 a'13109))))

/-- Daml-LF value Wormhole.Core.Replay:digestNibbleCount -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.digestNibbleCount : Int :=
  (64 : Int)

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_checkTrieNodeShapeIsWellFormed_3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_3» : DamlLF.M (Int → DamlLF.M Int) :=
  ((fun (x'13111 : Int) =>
    (DamlLF.pureM (fun (x'13112 : Int) =>
      (DamlLF.Builtin.subInt64 x'13111 x'13112)))) LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.digestNibbleCount)

/-- Daml-LF value Wormhole.Core.Replay:checkTrieNodeShapeIsWellFormed -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkTrieNodeShapeIsWellFormed : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M Bool)) :=
  (fun («prefixᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix) =>
    (DamlLF.pureM (fun («consumedᵥ» : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
      (DamlLF.bindM
        (DamlLF.bindM
          LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_1»
          fun (a'13113 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix → DamlLF.M Bool)) =>
          (a'13113 «prefixᵥ»))
        fun (m'13114 : Bool) =>
        (match m'13114 with
          | true =>
            (DamlLF.bindM
              (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.all LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
              fun (a'13122 : ((LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool) → DamlLF.M ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M Bool))) =>
              (DamlLF.bindM
                (DamlLF.bindM
                  (LF_daml_stdlib_3_7_3_dcdd7130.DA.Set.toList LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)
                  fun (a'13121 : ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix))) =>
                  (a'13121 «consumedᵥ»))
                fun (a'13123 : (List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix)) =>
                (DamlLF.bindM
                  (a'13122 (fun («suffixᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) =>
                    (DamlLF.bindM
                      (DamlLF.bindM
                        LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_2»
                        fun (a'13115 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix → DamlLF.M Bool)) =>
                        (a'13115 «suffixᵥ»))
                      fun (m'13116 : Bool) =>
                      (match m'13116 with
                        | true =>
                          (DamlLF.bindM
                            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.nibbleCountOfSuffix «suffixᵥ»)
                            fun (a'13119 : Int) =>
                            (DamlLF.bindM
                              (DamlLF.bindM
                                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_checkTrieNodeShapeIsWellFormed_3»
                                fun (a'13117 : (Int → DamlLF.M Int)) =>
                                (DamlLF.bindM
                                  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.nibbleCountOfPrefix «prefixᵥ»)
                                  fun (a'13118 : Int) =>
                                  (a'13117 a'13118)))
                              fun (a'13120 : Int) =>
                              (DamlLF.Builtin.equal (α := Int) a'13119 a'13120)))
                        | false =>
                          (DamlLF.pureM false) : DamlLF.M Bool))))
                  fun (f'13124 : ((List LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M Bool)) =>
                  (f'13124 a'13123))))
          | false =>
            (DamlLF.pureM false) : DamlLF.M Bool)))))

/-- Daml-LF value Wormhole.Core.Replay:$$censure -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$censure» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M Bool) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (let «ds1ᵥ» : String :=
      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«namespace» «thisᵥ»);
      (let «ds2ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibblePrefix :=
        (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«prefix» «thisᵥ»);
        (let «ds3ᵥ» : (LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) :=
          (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.consumed «thisᵥ»);
          (DamlLF.bindM
            (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceIsGuardianGovernanceOwned «ds1ᵥ»)
            fun (m'13125 : Bool) =>
            (match m'13125 with
              | true =>
                (DamlLF.bindM
                  (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkReplayNamespaceLengthIsInBounds «ds1ᵥ»)
                  fun (m'13126 : Bool) =>
                  (match m'13126 with
                    | true =>
                      (DamlLF.bindM
                        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.checkTrieNodeShapeIsWellFormed «ds2ᵥ»)
                        fun (f'13127 : ((LF_daml_stdlib_DA_Set_Types_1_0_0_c3bb0c5d.DA.Set.Types.Set LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.DigestNibbleSuffix) → DamlLF.M Bool)) =>
                        (f'13127 «ds3ᵥ»))
                    | false =>
                      (DamlLF.pureM false) : DamlLF.M Bool))
              | false =>
                (DamlLF.pureM false) : DamlLF.M Bool))))))

/-- Daml-LF precondition of Wormhole.Core.Replay:GuardianGovernanceReplayNode -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$precondition» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M Bool) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (DamlLF.bindM
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$censure» «thisᵥ»)
      fun (m'13128 : Bool) =>
      (match m'13128 with
        | true =>
          (DamlLF.pureM true)
        | false =>
          (DamlLF.bindM
            (DamlLF.bindM
              (DamlLF.bindM
                LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_2»
                fun (a'13130 : (String → DamlLF.M String)) =>
                (DamlLF.bindM
                  (DamlLF.bindM
                    LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_1»
                    fun (a'13129 : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M String)) =>
                    (a'13129 «thisᵥ»))
                  fun (a'13131 : String) =>
                  (a'13130 a'13131)))
              fun (r'13132 : String) =>
              (DamlLF.pureM (@LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.mk r'13132)))
            fun (e'13133 : LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed) =>
            (DamlLF.failM (DamlLF.DamlError.thrown "daml-prim-DA-Exception-PreconditionFailed:DA.Exception.PreconditionFailed:PreconditionFailed" (@LF_daml_prim_DA_Exception_PreconditionFailed_1_0_0_91e167fa.DA.Exception.PreconditionFailed.PreconditionFailed.message e'13133)) : DamlLF.M Bool)) : DamlLF.M Bool)))

/-- Daml-LF value DA.Internal.Template.Functions:$$ctoParties -/
def LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.«$$ctoParties» : (DamlLF.Party → DamlLF.M (List DamlLF.Party)) :=
  (fun («pᵥ» : DamlLF.Party) =>
    (DamlLF.pureM («pᵥ» :: ([] : List DamlLF.Party))))

/-- Daml-LF value Wormhole.Core.Replay:$$csignatory -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$csignatory» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (List DamlLF.Party)) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (let «dsᵥ» : DamlLF.Party :=
      (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.guardianGovernance «thisᵥ»);
      (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.«$$ctoParties» «dsᵥ»)))

/-- Daml-LF signatories of Wormhole.Core.Replay:GuardianGovernanceReplayNode -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$signatories» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (List DamlLF.Party)) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$csignatory» «thisᵥ»))

/-- Daml-LF create of Wormhole.Core.Replay:GuardianGovernanceReplayNode -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$create» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)) :=
  (DamlLF.Ledger.createTemplate "wormhole-core:Wormhole.Core.Replay:GuardianGovernanceReplayNode" LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$precondition» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$signatories» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$observers»)

/-- Daml-LF value Wormhole.Core.Replay:$$$$sc_GuardianGovernanceReplayNode_5 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.«$$$$sc_GuardianGovernanceReplayNode_5» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode → DamlLF.M (DamlLF.Update (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode))) :=
  (fun («thisᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode) =>
    (DamlLF.pureM (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode.«$create» «thisᵥ»)))

/-- Daml-LF value Wormhole.Core.Bytes:$$chexTextOf3 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$chexTextOf3» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M String) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
    (match «dsᵥ» with
      | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest «hexTextᵥ» =>
        (DamlLF.pureM «hexTextᵥ») : DamlLF.M String))

/-- Daml-LF value Wormhole.Core.Bytes:$$c$u003d$u003d4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d4» : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool)) :=
  (fun («dsᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
    (DamlLF.pureM (fun («ds1ᵥ» : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) =>
      (match «dsᵥ» with
        | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest «a1ᵥ» =>
          (match «ds1ᵥ» with
            | LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest «b1ᵥ» =>
              (DamlLF.Builtin.equal (α := String) «a1ᵥ» «b1ᵥ») : DamlLF.M Bool) : DamlLF.M Bool))))

mutual
/-- Daml-LF value Wormhole.Core.Bytes:$$c$u002f$u003d4 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d4» (fuel : Nat) : DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool)) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.bindM
      (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.«$$dm$u002f$u003d» LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest)
      fun (a'13134 : ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool)))) =>
      (DamlLF.bindM
        (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqVaaDigest» fuel)
        fun (a'13135 : (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest)) =>
        (a'13134 a'13135)))
termination_by structural fuel
/-- Daml-LF value Wormhole.Core.Bytes:$$fEqVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$fEqVaaDigest» (fuel : Nat) : DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  match fuel with
  | 0 => DamlLF.failM DamlLF.DamlError.outOfFuel
  | fuel + 1 =>
    (DamlLF.pureM (DamlLF.LFStruct.S4.mk (fun («_ᵥ» : Unit) =>
      (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u002f$u003d4» fuel)) (fun («_ᵥ» : Unit) =>
      (DamlLF.pureM LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$c$u003d$u003d4»)) : (DamlLF.LFStruct.S4 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool))) (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest → DamlLF.M Bool))))))
termination_by structural fuel
end

/-- Daml-LF value Wormhole.Core.Bytes:$$WVaaDigest -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$WVaaDigest» : (String → DamlLF.M LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest) :=
  (fun («dt_a1xXᵥ» : String) =>
    (DamlLF.pureM (@LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.VaaDigest.VaaDigest «dt_a1xXᵥ»)))

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseExactByteWidthHex_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseExactByteWidthHex_1» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13136 : String) =>
    (DamlLF.pureM (fun (x'13137 : String) =>
      (DamlLF.Builtin.appendText x'13136 x'13137)))) " bytes, got ")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseExactByteWidthHex_2 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseExactByteWidthHex_2» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13138 : String) =>
    (DamlLF.pureM (fun (x'13139 : String) =>
      (DamlLF.Builtin.appendText x'13138 x'13139)))) ": expected ")

/-- Daml-LF value Wormhole.Core.Bytes:$$$$sc_parseLowercaseHexBytes_1 -/
def LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.«$$$$sc_parseLowercaseHexBytes_1» : DamlLF.M (String → DamlLF.M String) :=
  ((fun (x'13140 : String) =>
    (DamlLF.pureM (fun (x'13141 : String) =>
      (DamlLF.Builtin.appendText x'13140 x'13141)))) ": odd hex length ")

end

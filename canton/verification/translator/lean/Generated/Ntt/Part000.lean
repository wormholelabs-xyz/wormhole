import DamlLF

set_option autoImplicit false
set_option linter.unusedVariables false
set_option maxHeartbeats 4000000
set_option maxRecDepth 100000

section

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

/-- Daml-LF struct <m_hexTextOf, m_parseHexText> -/
structure DamlLF.LFStruct.S14.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_hexTextOf : α0
  m_parseHexText : α1

/-- Daml-LF struct <ExportInfoTC> -/
structure DamlLF.LFStruct.S15.{u0} (α0 : Type u0) where
  ExportInfoTC : α0

/-- Daml-LF struct <_1, _2, _3> -/
structure DamlLF.LFStruct.S16.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  _1 : α0
  _2 : α1
  _3 : α2

/-- Daml-LF struct <Wormhole> -/
structure DamlLF.LFStruct.S17.{u0} (α0 : Type u0) where
  Wormhole : α0

/-- Daml-LF struct <Ntt> -/
structure DamlLF.LFStruct.S18.{u0} (α0 : Type u0) where
  Ntt : α0

/-- Daml-LF struct <Amount> -/
structure DamlLF.LFStruct.S19.{u0} (α0 : Type u0) where
  Amount : α0

/-- Daml-LF struct <_1, _2> -/
structure DamlLF.LFStruct.S20.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  _1 : α0
  _2 : α1

/-- Daml-LF struct <TcClsName> -/
structure DamlLF.LFStruct.S21.{u0} (α0 : Type u0) where
  TcClsName : α0

/-- Daml-LF struct <TrimmedAmount> -/
structure DamlLF.LFStruct.S22.{u0} (α0 : Type u0) where
  TrimmedAmount : α0

/-- Daml-LF struct <_1> -/
structure DamlLF.LFStruct.S23.{u0} (α0 : Type u0) where
  _1 : α0

/-- Daml-LF struct <DataName> -/
structure DamlLF.LFStruct.S24.{u0} (α0 : Type u0) where
  DataName : α0

/-- Daml-LF struct <amount> -/
structure DamlLF.LFStruct.S25.{u0} (α0 : Type u0) where
  amount : α0

/-- Daml-LF struct <True> -/
structure DamlLF.LFStruct.S26.{u0} (α0 : Type u0) where
  True : α0

/-- Daml-LF struct <VarName> -/
structure DamlLF.LFStruct.S27.{u0} (α0 : Type u0) where
  VarName : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aTrimmedAmount> -/
structure DamlLF.LFStruct.S28.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aTrimmedAmount» : α0

/-- Daml-LF struct <decimals> -/
structure DamlLF.LFStruct.S29.{u0} (α0 : Type u0) where
  decimals : α0

/-- Daml-LF struct <$$sel$u003adecimals$u003aTrimmedAmount> -/
structure DamlLF.LFStruct.S30.{u0} (α0 : Type u0) where
  «$$sel$u003adecimals$u003aTrimmedAmount» : α0

/-- Daml-LF struct <ExportInfoVal> -/
structure DamlLF.LFStruct.S31.{u0} (α0 : Type u0) where
  ExportInfoVal : α0

/-- Daml-LF struct <maxTrimmedDecimals> -/
structure DamlLF.LFStruct.S32.{u0} (α0 : Type u0) where
  maxTrimmedDecimals : α0

/-- Daml-LF struct <trimAmountTo> -/
structure DamlLF.LFStruct.S33.{u0} (α0 : Type u0) where
  trimAmountTo : α0

/-- Daml-LF struct <untrimToDecimals> -/
structure DamlLF.LFStruct.S34.{u0} (α0 : Type u0) where
  untrimToDecimals : α0

/-- Daml-LF struct <trimmedToDecimal> -/
structure DamlLF.LFStruct.S35.{u0} (α0 : Type u0) where
  trimmedToDecimal : α0

/-- Daml-LF struct <tenToThe> -/
structure DamlLF.LFStruct.S36.{u0} (α0 : Type u0) where
  tenToThe : α0

/-- Daml-LF struct <floorToScale> -/
structure DamlLF.LFStruct.S37.{u0} (α0 : Type u0) where
  floorToScale : α0

/-- Daml-LF struct <untrimToDecimal> -/
structure DamlLF.LFStruct.S38.{u0} (α0 : Type u0) where
  untrimToDecimal : α0

/-- Daml-LF struct <maxTokenDecimals> -/
structure DamlLF.LFStruct.S39.{u0} (α0 : Type u0) where
  maxTokenDecimals : α0

/-- Daml-LF struct <maxPowerOfTenPlaces> -/
structure DamlLF.LFStruct.S40.{u0} (α0 : Type u0) where
  maxPowerOfTenPlaces : α0

/-- Daml-LF struct <powerOfTen> -/
structure DamlLF.LFStruct.S41.{u0} (α0 : Type u0) where
  powerOfTen : α0

/-- Daml-LF struct <decimalPowerOfTen> -/
structure DamlLF.LFStruct.S42.{u0} (α0 : Type u0) where
  decimalPowerOfTen : α0

/-- Daml-LF struct <floorToWholeNumber> -/
structure DamlLF.LFStruct.S43.{u0} (α0 : Type u0) where
  floorToWholeNumber : α0

/-- Daml-LF struct <floorDivideByPowerOfTen> -/
structure DamlLF.LFStruct.S44.{u0} (α0 : Type u0) where
  floorDivideByPowerOfTen : α0

/-- Daml-LF struct <trimToDecimals> -/
structure DamlLF.LFStruct.S45.{u0} (α0 : Type u0) where
  trimToDecimals : α0

/-- Daml-LF struct <trimToWireDecimals> -/
structure DamlLF.LFStruct.S46.{u0} (α0 : Type u0) where
  trimToWireDecimals : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S47.{u0, u1, u2, u3, u4, u5, u6, u7, u8} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5
  _7 : α6
  _8 : α7
  _9 : α8

/-- Daml-LF struct <dcdd7130f0b2c3ecd482e2a1118d3ad3e0d2be315ba23c8061e0c821cb2a8033> -/
structure DamlLF.LFStruct.S48.{u0} (α0 : Type u0) where
  dcdd7130f0b2c3ecd482e2a1118d3ad3e0d2be315ba23c8061e0c821cb2a8033 : α0

/-- Daml-LF struct <DA> -/
structure DamlLF.LFStruct.S49.{u0} (α0 : Type u0) where
  DA : α0

/-- Daml-LF struct <Internal> -/
structure DamlLF.LFStruct.S50.{u0} (α0 : Type u0) where
  Internal : α0

/-- Daml-LF struct <Exception> -/
structure DamlLF.LFStruct.S51.{u0} (α0 : Type u0) where
  Exception : α0

/-- Daml-LF struct <Fail> -/
structure DamlLF.LFStruct.S52.{u0} (α0 : Type u0) where
  Fail : α0

/-- Daml-LF struct <_1, _2, _3, _4> -/
structure DamlLF.LFStruct.S53.{u0, u1, u2, u3} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3

/-- Daml-LF struct <Interface> -/
structure DamlLF.LFStruct.S54.{u0} (α0 : Type u0) where
  Interface : α0

/-- Daml-LF struct <AnyView> -/
structure DamlLF.LFStruct.S55.{u0} (α0 : Type u0) where
  AnyView : α0

/-- Daml-LF struct <Prelude> -/
structure DamlLF.LFStruct.S56.{u0} (α0 : Type u0) where
  Prelude : α0

/-- Daml-LF struct <Serializable> -/
structure DamlLF.LFStruct.S57.{u0} (α0 : Type u0) where
  Serializable : α0

/-- Daml-LF struct <Instances> -/
structure DamlLF.LFStruct.S58.{u0} (α0 : Type u0) where
  Instances : α0

/-- Daml-LF struct <Template> -/
structure DamlLF.LFStruct.S59.{u0} (α0 : Type u0) where
  Template : α0

/-- Daml-LF struct <Functions> -/
structure DamlLF.LFStruct.S60.{u0} (α0 : Type u0) where
  Functions : α0

/-- Daml-LF struct <Map> -/
structure DamlLF.LFStruct.S61.{u0} (α0 : Type u0) where
  Map : α0

/-- Daml-LF struct <Monoid> -/
structure DamlLF.LFStruct.S62.{u0} (α0 : Type u0) where
  Monoid : α0

/-- Daml-LF struct <Numeric> -/
structure DamlLF.LFStruct.S63.{u0} (α0 : Type u0) where
  Numeric : α0

/-- Daml-LF struct <_amount> -/
structure DamlLF.LFStruct.S64.{u0} (α0 : Type u0) where
  _amount : α0

/-- Daml-LF struct <_decimals> -/
structure DamlLF.LFStruct.S65.{u0} (α0 : Type u0) where
  _decimals : α0

/-- Daml-LF struct <Bytes> -/
structure DamlLF.LFStruct.S66.{u0} (α0 : Type u0) where
  Bytes : α0

/-- Daml-LF struct <NttGovernanceRootIdentity> -/
structure DamlLF.LFStruct.S67.{u0} (α0 : Type u0) where
  NttGovernanceRootIdentity : α0

/-- Daml-LF struct <NttRegistrationBinding> -/
structure DamlLF.LFStruct.S68.{u0} (α0 : Type u0) where
  NttRegistrationBinding : α0

/-- Daml-LF struct <NttMessageId> -/
structure DamlLF.LFStruct.S69.{u0} (α0 : Type u0) where
  NttMessageId : α0

/-- Daml-LF struct <NttManagerAddress> -/
structure DamlLF.LFStruct.S70.{u0} (α0 : Type u0) where
  NttManagerAddress : α0

/-- Daml-LF struct <isZeroAddress> -/
structure DamlLF.LFStruct.S71.{u0} (α0 : Type u0) where
  isZeroAddress : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6> -/
structure DamlLF.LFStruct.S72.{u0, u1, u2, u3, u4, u5} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5

/-- Daml-LF struct <Cip56> -/
structure DamlLF.LFStruct.S73.{u0} (α0 : Type u0) where
  Cip56 : α0

/-- Daml-LF struct <SettledHoldingRole> -/
structure DamlLF.LFStruct.S74.{u0} (α0 : Type u0) where
  SettledHoldingRole : α0

/-- Daml-LF struct <CustodyHolding> -/
structure DamlLF.LFStruct.S75.{u0} (α0 : Type u0) where
  CustodyHolding : α0

/-- Daml-LF struct <SenderHolding> -/
structure DamlLF.LFStruct.S76.{u0} (α0 : Type u0) where
  SenderHolding : α0

/-- Daml-LF struct <ReceiverHolding> -/
structure DamlLF.LFStruct.S77.{u0} (α0 : Type u0) where
  ReceiverHolding : α0

/-- Daml-LF struct <SettledAmountCheck> -/
structure DamlLF.LFStruct.S78.{u0} (α0 : Type u0) where
  SettledAmountCheck : α0

/-- Daml-LF struct <ReceiverHoldingsSumToAmount> -/
structure DamlLF.LFStruct.S79.{u0} (α0 : Type u0) where
  ReceiverHoldingsSumToAmount : α0

/-- Daml-LF struct <SenderOutflowEqualsAmount> -/
structure DamlLF.LFStruct.S80.{u0} (α0 : Type u0) where
  SenderOutflowEqualsAmount : α0

/-- Daml-LF struct <SenderOutflowAndReceiverInflowEqualAmount> -/
structure DamlLF.LFStruct.S81.{u0} (α0 : Type u0) where
  SenderOutflowAndReceiverInflowEqualAmount : α0

/-- Daml-LF struct <validateSettledHolding> -/
structure DamlLF.LFStruct.S82.{u0} (α0 : Type u0) where
  validateSettledHolding : α0

/-- Daml-LF struct <sumSettledHoldings> -/
structure DamlLF.LFStruct.S83.{u0} (α0 : Type u0) where
  sumSettledHoldings : α0

/-- Daml-LF struct <SyncTransfer> -/
structure DamlLF.LFStruct.S84.{u0} (α0 : Type u0) where
  SyncTransfer : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5> -/
structure DamlLF.LFStruct.S85.{u0, u1, u2, u3, u4} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4

/-- Daml-LF struct <$$sel$u003aamount$u003aSyncTransfer> -/
structure DamlLF.LFStruct.S86.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aSyncTransfer» : α0

/-- Daml-LF struct <guardianGovernance> -/
structure DamlLF.LFStruct.S87.{u0} (α0 : Type u0) where
  guardianGovernance : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aSyncTransfer> -/
structure DamlLF.LFStruct.S88.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aSyncTransfer» : α0

/-- Daml-LF struct <instrumentId> -/
structure DamlLF.LFStruct.S89.{u0} (α0 : Type u0) where
  instrumentId : α0

/-- Daml-LF struct <$$sel$u003ainstrumentId$u003aSyncTransfer> -/
structure DamlLF.LFStruct.S90.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentId$u003aSyncTransfer» : α0

/-- Daml-LF struct <receiver> -/
structure DamlLF.LFStruct.S91.{u0} (α0 : Type u0) where
  receiver : α0

/-- Daml-LF struct <$$sel$u003areceiver$u003aSyncTransfer> -/
structure DamlLF.LFStruct.S92.{u0} (α0 : Type u0) where
  «$$sel$u003areceiver$u003aSyncTransfer» : α0

/-- Daml-LF struct <sender> -/
structure DamlLF.LFStruct.S93.{u0} (α0 : Type u0) where
  sender : α0

/-- Daml-LF struct <$$sel$u003asender$u003aSyncTransfer> -/
structure DamlLF.LFStruct.S94.{u0} (α0 : Type u0) where
  «$$sel$u003asender$u003aSyncTransfer» : α0

/-- Daml-LF struct <transferValidity> -/
structure DamlLF.LFStruct.S95.{u0} (α0 : Type u0) where
  transferValidity : α0

/-- Daml-LF struct <executeSyncTransfer> -/
structure DamlLF.LFStruct.S96.{u0} (α0 : Type u0) where
  executeSyncTransfer : α0

/-- Daml-LF struct <checkReceiverInflowEqualsAmount> -/
structure DamlLF.LFStruct.S97.{u0} (α0 : Type u0) where
  checkReceiverInflowEqualsAmount : α0

/-- Daml-LF struct <checkSenderOutflowEqualsAmount> -/
structure DamlLF.LFStruct.S98.{u0} (α0 : Type u0) where
  checkSenderOutflowEqualsAmount : α0

/-- Daml-LF struct <settleSyncTransfer> -/
structure DamlLF.LFStruct.S99.{u0} (α0 : Type u0) where
  settleSyncTransfer : α0

/-- Daml-LF struct <holdingRoleName> -/
structure DamlLF.LFStruct.S100.{u0} (α0 : Type u0) where
  holdingRoleName : α0

/-- Daml-LF struct <holdingOwnerName> -/
structure DamlLF.LFStruct.S101.{u0} (α0 : Type u0) where
  holdingOwnerName : α0

/-- Daml-LF struct <_1, _10, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S102.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) where
  _1 : α0
  _10 : α1
  _2 : α2
  _3 : α3
  _4 : α4
  _5 : α5
  _6 : α6
  _7 : α7
  _8 : α8
  _9 : α9

/-- Daml-LF struct <Time> -/
structure DamlLF.LFStruct.S103.{u0} (α0 : Type u0) where
  Time : α0

/-- Daml-LF struct <TextMap> -/
structure DamlLF.LFStruct.S104.{u0} (α0 : Type u0) where
  TextMap : α0

/-- Daml-LF struct <_guardianGovernance> -/
structure DamlLF.LFStruct.S105.{u0} (α0 : Type u0) where
  _guardianGovernance : α0

/-- Daml-LF struct <_instrumentId> -/
structure DamlLF.LFStruct.S106.{u0} (α0 : Type u0) where
  _instrumentId : α0

/-- Daml-LF struct <_receiver> -/
structure DamlLF.LFStruct.S107.{u0} (α0 : Type u0) where
  _receiver : α0

/-- Daml-LF struct <_sender> -/
structure DamlLF.LFStruct.S108.{u0} (α0 : Type u0) where
  _sender : α0

/-- Daml-LF struct <Deposit> -/
structure DamlLF.LFStruct.S109.{u0} (α0 : Type u0) where
  Deposit : α0

/-- Daml-LF struct <Revoke> -/
structure DamlLF.LFStruct.S110.{u0} (α0 : Type u0) where
  Revoke : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aDeposit> -/
structure DamlLF.LFStruct.S111.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aDeposit» : α0

/-- Daml-LF struct <extraArgs> -/
structure DamlLF.LFStruct.S112.{u0} (α0 : Type u0) where
  extraArgs : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aDeposit> -/
structure DamlLF.LFStruct.S113.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aDeposit» : α0

/-- Daml-LF struct <factoryCid> -/
structure DamlLF.LFStruct.S114.{u0} (α0 : Type u0) where
  factoryCid : α0

/-- Daml-LF struct <$$sel$u003afactoryCid$u003aDeposit> -/
structure DamlLF.LFStruct.S115.{u0} (α0 : Type u0) where
  «$$sel$u003afactoryCid$u003aDeposit» : α0

/-- Daml-LF struct <DepositPreapproval> -/
structure DamlLF.LFStruct.S116.{u0} (α0 : Type u0) where
  DepositPreapproval : α0

/-- Daml-LF struct <$$sel$u003ainstrumentId$u003aDepositPreapproval> -/
structure DamlLF.LFStruct.S117.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentId$u003aDepositPreapproval» : α0

/-- Daml-LF struct <owner> -/
structure DamlLF.LFStruct.S118.{u0} (α0 : Type u0) where
  owner : α0

/-- Daml-LF struct <$$sel$u003aowner$u003aDepositPreapproval> -/
structure DamlLF.LFStruct.S119.{u0} (α0 : Type u0) where
  «$$sel$u003aowner$u003aDepositPreapproval» : α0

/-- Daml-LF struct <_extraArgs> -/
structure DamlLF.LFStruct.S120.{u0} (α0 : Type u0) where
  _extraArgs : α0

/-- Daml-LF struct <_factoryCid> -/
structure DamlLF.LFStruct.S121.{u0} (α0 : Type u0) where
  _factoryCid : α0

/-- Daml-LF struct <_owner> -/
structure DamlLF.LFStruct.S122.{u0} (α0 : Type u0) where
  _owner : α0

/-- Daml-LF struct <Get> -/
structure DamlLF.LFStruct.S123.{u0} (α0 : Type u0) where
  Get : α0

/-- Daml-LF struct <WireAmountUint64> -/
structure DamlLF.LFStruct.S124.{u0} (α0 : Type u0) where
  WireAmountUint64 : α0

/-- Daml-LF struct <maxUint64> -/
structure DamlLF.LFStruct.S125.{u0} (α0 : Type u0) where
  maxUint64 : α0

/-- Daml-LF struct <checkDecimalIsWholeNumber> -/
structure DamlLF.LFStruct.S126.{u0} (α0 : Type u0) where
  checkDecimalIsWholeNumber : α0

/-- Daml-LF struct <parseWireAmountUint64> -/
structure DamlLF.LFStruct.S127.{u0} (α0 : Type u0) where
  parseWireAmountUint64 : α0

/-- Daml-LF struct <wireAmountUint64FromDecimal> -/
structure DamlLF.LFStruct.S128.{u0} (α0 : Type u0) where
  wireAmountUint64FromDecimal : α0

/-- Daml-LF struct <wireAmountUint64Decimal> -/
structure DamlLF.LFStruct.S129.{u0} (α0 : Type u0) where
  wireAmountUint64Decimal : α0

/-- Daml-LF struct <getWireAmountUint64> -/
structure DamlLF.LFStruct.S130.{u0} (α0 : Type u0) where
  getWireAmountUint64 : α0

/-- Daml-LF struct <getLengthPrefixed> -/
structure DamlLF.LFStruct.S131.{u0} (α0 : Type u0) where
  getLengthPrefixed : α0

/-- Daml-LF struct <assertPrefix> -/
structure DamlLF.LFStruct.S132.{u0} (α0 : Type u0) where
  assertPrefix : α0

/-- Daml-LF struct <runGet> -/
structure DamlLF.LFStruct.S133.{u0} (α0 : Type u0) where
  runGet : α0

/-- Daml-LF struct <remainingBytes> -/
structure DamlLF.LFStruct.S134.{u0} (α0 : Type u0) where
  remainingBytes : α0

/-- Daml-LF struct <getBytes> -/
structure DamlLF.LFStruct.S135.{u0} (α0 : Type u0) where
  getBytes : α0

/-- Daml-LF struct <getBytes32As> -/
structure DamlLF.LFStruct.S136.{u0} (α0 : Type u0) where
  getBytes32As : α0

/-- Daml-LF struct <getUint8> -/
structure DamlLF.LFStruct.S137.{u0} (α0 : Type u0) where
  getUint8 : α0

/-- Daml-LF struct <getUint16> -/
structure DamlLF.LFStruct.S138.{u0} (α0 : Type u0) where
  getUint16 : α0

/-- Daml-LF struct <getUint64> -/
structure DamlLF.LFStruct.S139.{u0} (α0 : Type u0) where
  getUint64 : α0

/-- Daml-LF struct <twoToThe32> -/
structure DamlLF.LFStruct.S140.{u0} (α0 : Type u0) where
  twoToThe32 : α0

/-- Daml-LF struct <Governance> -/
structure DamlLF.LFStruct.S141.{u0} (α0 : Type u0) where
  Governance : α0

/-- Daml-LF struct <ManagerRegistration> -/
structure DamlLF.LFStruct.S142.{u0} (α0 : Type u0) where
  ManagerRegistration : α0

/-- Daml-LF struct <_1, _10, _11, _12, _13, _14, _15, _16, _17, _18, _19, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S143.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15, u16, u17, u18} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) (α14 : Type u14) (α15 : Type u15) (α16 : Type u16) (α17 : Type u17) (α18 : Type u18) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _13 : α4
  _14 : α5
  _15 : α6
  _16 : α7
  _17 : α8
  _18 : α9
  _19 : α10
  _2 : α11
  _3 : α12
  _4 : α13
  _5 : α14
  _6 : α15
  _7 : α16
  _8 : α17
  _9 : α18

/-- Daml-LF struct <admin> -/
structure DamlLF.LFStruct.S144.{u0} (α0 : Type u0) where
  admin : α0

/-- Daml-LF struct <$$sel$u003aadmin$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S145.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aManagerRegistration» : α0

/-- Daml-LF struct <feeAllocation> -/
structure DamlLF.LFStruct.S146.{u0} (α0 : Type u0) where
  feeAllocation : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S147.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aManagerRegistration» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S148.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aManagerRegistration» : α0

/-- Daml-LF struct <initialAdmin> -/
structure DamlLF.LFStruct.S149.{u0} (α0 : Type u0) where
  initialAdmin : α0

/-- Daml-LF struct <$$sel$u003ainitialAdmin$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S150.{u0} (α0 : Type u0) where
  «$$sel$u003ainitialAdmin$u003aManagerRegistration» : α0

/-- Daml-LF struct <$$sel$u003ainstrumentId$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S151.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentId$u003aManagerRegistration» : α0

/-- Daml-LF struct <instrumentNonce> -/
structure DamlLF.LFStruct.S152.{u0} (α0 : Type u0) where
  instrumentNonce : α0

/-- Daml-LF struct <$$sel$u003ainstrumentNonce$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S153.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentNonce$u003aManagerRegistration» : α0

/-- Daml-LF struct <managerId> -/
structure DamlLF.LFStruct.S154.{u0} (α0 : Type u0) where
  managerId : α0

/-- Daml-LF struct <$$sel$u003amanagerId$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S155.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerId$u003aManagerRegistration» : α0

/-- Daml-LF struct <nttCustody> -/
structure DamlLF.LFStruct.S156.{u0} (α0 : Type u0) where
  nttCustody : α0

/-- Daml-LF struct <$$sel$u003anttCustody$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S157.{u0} (α0 : Type u0) where
  «$$sel$u003anttCustody$u003aManagerRegistration» : α0

/-- Daml-LF struct <replayRootRegistryCid> -/
structure DamlLF.LFStruct.S158.{u0} (α0 : Type u0) where
  replayRootRegistryCid : α0

/-- Daml-LF struct <$$sel$u003areplayRootRegistryCid$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S159.{u0} (α0 : Type u0) where
  «$$sel$u003areplayRootRegistryCid$u003aManagerRegistration» : α0

/-- Daml-LF struct <tokenConfig> -/
structure DamlLF.LFStruct.S160.{u0} (α0 : Type u0) where
  tokenConfig : α0

/-- Daml-LF struct <$$sel$u003atokenConfig$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S161.{u0} (α0 : Type u0) where
  «$$sel$u003atokenConfig$u003aManagerRegistration» : α0

/-- Daml-LF struct <tokenDecimals> -/
structure DamlLF.LFStruct.S162.{u0} (α0 : Type u0) where
  tokenDecimals : α0

/-- Daml-LF struct <$$sel$u003atokenDecimals$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S163.{u0} (α0 : Type u0) where
  «$$sel$u003atokenDecimals$u003aManagerRegistration» : α0

/-- Daml-LF struct <chainId> -/
structure DamlLF.LFStruct.S164.{u0} (α0 : Type u0) where
  chainId : α0

/-- Daml-LF struct <$$sel$u003achainId$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S165.{u0} (α0 : Type u0) where
  «$$sel$u003achainId$u003aManagerRegistration» : α0

/-- Daml-LF struct <claimFeeAllocation> -/
structure DamlLF.LFStruct.S166.{u0} (α0 : Type u0) where
  claimFeeAllocation : α0

/-- Daml-LF struct <$$sel$u003aclaimFeeAllocation$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S167.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimFeeAllocation$u003aManagerRegistration» : α0

/-- Daml-LF struct <claimedRootsNodeCid> -/
structure DamlLF.LFStruct.S168.{u0} (α0 : Type u0) where
  claimedRootsNodeCid : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S169.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aManagerRegistration» : α0

/-- Daml-LF struct <consistencyLevel> -/
structure DamlLF.LFStruct.S170.{u0} (α0 : Type u0) where
  consistencyLevel : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S171.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aManagerRegistration» : α0

/-- Daml-LF struct <coreStateCid> -/
structure DamlLF.LFStruct.S172.{u0} (α0 : Type u0) where
  coreStateCid : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S173.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aManagerRegistration» : α0

/-- Daml-LF struct <emitterFeeAllocation> -/
structure DamlLF.LFStruct.S174.{u0} (α0 : Type u0) where
  emitterFeeAllocation : α0

/-- Daml-LF struct <$$sel$u003aemitterFeeAllocation$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S175.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterFeeAllocation$u003aManagerRegistration» : α0

/-- Daml-LF struct <emitterRegistryCid> -/
structure DamlLF.LFStruct.S176.{u0} (α0 : Type u0) where
  emitterRegistryCid : α0

/-- Daml-LF struct <$$sel$u003aemitterRegistryCid$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S177.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterRegistryCid$u003aManagerRegistration» : α0

/-- Daml-LF struct <factory> -/
structure DamlLF.LFStruct.S178.{u0} (α0 : Type u0) where
  factory : α0

/-- Daml-LF struct <$$sel$u003afactory$u003aManagerRegistration> -/
structure DamlLF.LFStruct.S179.{u0} (α0 : Type u0) where
  «$$sel$u003afactory$u003aManagerRegistration» : α0

/-- Daml-LF struct <RegisterManagerByVaa> -/
structure DamlLF.LFStruct.S180.{u0} (α0 : Type u0) where
  RegisterManagerByVaa : α0

/-- Daml-LF struct <_1, _10, _11, _12, _13, _14, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S181.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _13 : α4
  _14 : α5
  _2 : α6
  _3 : α7
  _4 : α8
  _5 : α9
  _6 : α10
  _7 : α11
  _8 : α12
  _9 : α13

/-- Daml-LF struct <$$sel$u003aadmin$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S182.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S183.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <governanceReplayNodeCid> -/
structure DamlLF.LFStruct.S184.{u0} (α0 : Type u0) where
  governanceReplayNodeCid : α0

/-- Daml-LF struct <$$sel$u003agovernanceReplayNodeCid$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S185.{u0} (α0 : Type u0) where
  «$$sel$u003agovernanceReplayNodeCid$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003ainstrumentNonce$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S186.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentNonce$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayRootRegistryCid$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S187.{u0} (α0 : Type u0) where
  «$$sel$u003areplayRootRegistryCid$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <vaaBytes> -/
structure DamlLF.LFStruct.S188.{u0} (α0 : Type u0) where
  vaaBytes : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S189.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aclaimFeeAllocation$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S190.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimFeeAllocation$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S191.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S192.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S193.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aemitterFeeAllocation$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S194.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterFeeAllocation$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aemitterRegistryCid$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S195.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterRegistryCid$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S196.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <$$sel$u003afactory$u003aRegisterManagerByVaa> -/
structure DamlLF.LFStruct.S197.{u0} (α0 : Type u0) where
  «$$sel$u003afactory$u003aRegisterManagerByVaa» : α0

/-- Daml-LF struct <RegisterManager> -/
structure DamlLF.LFStruct.S198.{u0} (α0 : Type u0) where
  RegisterManager : α0

/-- Daml-LF struct <_1, _10, _11, _12, _13, _14, _15, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S199.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) (α14 : Type u14) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _13 : α4
  _14 : α5
  _15 : α6
  _2 : α7
  _3 : α8
  _4 : α9
  _5 : α10
  _6 : α11
  _7 : α12
  _8 : α13
  _9 : α14

/-- Daml-LF struct <$$sel$u003aadmin$u003aRegisterManager> -/
structure DamlLF.LFStruct.S200.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aRegisterManager> -/
structure DamlLF.LFStruct.S201.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003ainstrumentId$u003aRegisterManager> -/
structure DamlLF.LFStruct.S202.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentId$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003ainstrumentNonce$u003aRegisterManager> -/
structure DamlLF.LFStruct.S203.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentNonce$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003areplayRootRegistryCid$u003aRegisterManager> -/
structure DamlLF.LFStruct.S204.{u0} (α0 : Type u0) where
  «$$sel$u003areplayRootRegistryCid$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003atokenConfig$u003aRegisterManager> -/
structure DamlLF.LFStruct.S205.{u0} (α0 : Type u0) where
  «$$sel$u003atokenConfig$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003atokenDecimals$u003aRegisterManager> -/
structure DamlLF.LFStruct.S206.{u0} (α0 : Type u0) where
  «$$sel$u003atokenDecimals$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003achainId$u003aRegisterManager> -/
structure DamlLF.LFStruct.S207.{u0} (α0 : Type u0) where
  «$$sel$u003achainId$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003aclaimFeeAllocation$u003aRegisterManager> -/
structure DamlLF.LFStruct.S208.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimFeeAllocation$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003aclaimedRootsNodeCid$u003aRegisterManager> -/
structure DamlLF.LFStruct.S209.{u0} (α0 : Type u0) where
  «$$sel$u003aclaimedRootsNodeCid$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aRegisterManager> -/
structure DamlLF.LFStruct.S210.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aRegisterManager> -/
structure DamlLF.LFStruct.S211.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003aemitterFeeAllocation$u003aRegisterManager> -/
structure DamlLF.LFStruct.S212.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterFeeAllocation$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003aemitterRegistryCid$u003aRegisterManager> -/
structure DamlLF.LFStruct.S213.{u0} (α0 : Type u0) where
  «$$sel$u003aemitterRegistryCid$u003aRegisterManager» : α0

/-- Daml-LF struct <$$sel$u003afactory$u003aRegisterManager> -/
structure DamlLF.LFStruct.S214.{u0} (α0 : Type u0) where
  «$$sel$u003afactory$u003aRegisterManager» : α0

/-- Daml-LF struct <NttGovernance> -/
structure DamlLF.LFStruct.S215.{u0} (α0 : Type u0) where
  NttGovernance : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aNttGovernance> -/
structure DamlLF.LFStruct.S216.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aNttGovernance» : α0

/-- Daml-LF struct <nextId> -/
structure DamlLF.LFStruct.S217.{u0} (α0 : Type u0) where
  nextId : α0

/-- Daml-LF struct <$$sel$u003anextId$u003aNttGovernance> -/
structure DamlLF.LFStruct.S218.{u0} (α0 : Type u0) where
  «$$sel$u003anextId$u003aNttGovernance» : α0

/-- Daml-LF struct <$$sel$u003anttCustody$u003aNttGovernance> -/
structure DamlLF.LFStruct.S219.{u0} (α0 : Type u0) where
  «$$sel$u003anttCustody$u003aNttGovernance» : α0

/-- Daml-LF struct <rootIdentity> -/
structure DamlLF.LFStruct.S220.{u0} (α0 : Type u0) where
  rootIdentity : α0

/-- Daml-LF struct <$$sel$u003arootIdentity$u003aNttGovernance> -/
structure DamlLF.LFStruct.S221.{u0} (α0 : Type u0) where
  «$$sel$u003arootIdentity$u003aNttGovernance» : α0

/-- Daml-LF struct <nttGovernanceReplayNamespaceFor> -/
structure DamlLF.LFStruct.S222.{u0} (α0 : Type u0) where
  nttGovernanceReplayNamespaceFor : α0

/-- Daml-LF struct <registerManagerBody> -/
structure DamlLF.LFStruct.S223.{u0} (α0 : Type u0) where
  registerManagerBody : α0

/-- Daml-LF struct <_1, _10, _11, _12, _13, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S224.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _13 : α4
  _2 : α5
  _3 : α6
  _4 : α7
  _5 : α8
  _6 : α9
  _7 : α10
  _8 : α11
  _9 : α12

/-- Daml-LF struct <Date> -/
structure DamlLF.LFStruct.S225.{u0} (α0 : Type u0) where
  Date : α0

/-- Daml-LF struct <Set> -/
structure DamlLF.LFStruct.S226.{u0} (α0 : Type u0) where
  Set : α0

/-- Daml-LF struct <_admin> -/
structure DamlLF.LFStruct.S227.{u0} (α0 : Type u0) where
  _admin : α0

/-- Daml-LF struct <_chainId> -/
structure DamlLF.LFStruct.S228.{u0} (α0 : Type u0) where
  _chainId : α0

/-- Daml-LF struct <_claimFeeAllocation> -/
structure DamlLF.LFStruct.S229.{u0} (α0 : Type u0) where
  _claimFeeAllocation : α0

/-- Daml-LF struct <_claimedRootsNodeCid> -/
structure DamlLF.LFStruct.S230.{u0} (α0 : Type u0) where
  _claimedRootsNodeCid : α0

/-- Daml-LF struct <_consistencyLevel> -/
structure DamlLF.LFStruct.S231.{u0} (α0 : Type u0) where
  _consistencyLevel : α0

/-- Daml-LF struct <_coreStateCid> -/
structure DamlLF.LFStruct.S232.{u0} (α0 : Type u0) where
  _coreStateCid : α0

/-- Daml-LF struct <_emitterFeeAllocation> -/
structure DamlLF.LFStruct.S233.{u0} (α0 : Type u0) where
  _emitterFeeAllocation : α0

/-- Daml-LF struct <_emitterRegistryCid> -/
structure DamlLF.LFStruct.S234.{u0} (α0 : Type u0) where
  _emitterRegistryCid : α0

/-- Daml-LF struct <_factory> -/
structure DamlLF.LFStruct.S235.{u0} (α0 : Type u0) where
  _factory : α0

/-- Daml-LF struct <_feeAllocation> -/
structure DamlLF.LFStruct.S236.{u0} (α0 : Type u0) where
  _feeAllocation : α0

/-- Daml-LF struct <_governanceReplayNodeCid> -/
structure DamlLF.LFStruct.S237.{u0} (α0 : Type u0) where
  _governanceReplayNodeCid : α0

/-- Daml-LF struct <_initialAdmin> -/
structure DamlLF.LFStruct.S238.{u0} (α0 : Type u0) where
  _initialAdmin : α0

/-- Daml-LF struct <_instrumentNonce> -/
structure DamlLF.LFStruct.S239.{u0} (α0 : Type u0) where
  _instrumentNonce : α0

/-- Daml-LF struct <_managerId> -/
structure DamlLF.LFStruct.S240.{u0} (α0 : Type u0) where
  _managerId : α0

/-- Daml-LF struct <_nextId> -/
structure DamlLF.LFStruct.S241.{u0} (α0 : Type u0) where
  _nextId : α0

/-- Daml-LF struct <_nttCustody> -/
structure DamlLF.LFStruct.S242.{u0} (α0 : Type u0) where
  _nttCustody : α0

/-- Daml-LF struct <_replayRootRegistryCid> -/
structure DamlLF.LFStruct.S243.{u0} (α0 : Type u0) where
  _replayRootRegistryCid : α0

/-- Daml-LF struct <_rootIdentity> -/
structure DamlLF.LFStruct.S244.{u0} (α0 : Type u0) where
  _rootIdentity : α0

/-- Daml-LF struct <_tokenConfig> -/
structure DamlLF.LFStruct.S245.{u0} (α0 : Type u0) where
  _tokenConfig : α0

/-- Daml-LF struct <_tokenDecimals> -/
structure DamlLF.LFStruct.S246.{u0} (α0 : Type u0) where
  _tokenDecimals : α0

/-- Daml-LF struct <_vaaBytes> -/
structure DamlLF.LFStruct.S247.{u0} (α0 : Type u0) where
  _vaaBytes : α0

/-- Daml-LF struct <Ledger> -/
structure DamlLF.LFStruct.S248.{u0} (α0 : Type u0) where
  Ledger : α0

/-- Daml-LF struct <SetAdmin> -/
structure DamlLF.LFStruct.S249.{u0} (α0 : Type u0) where
  SetAdmin : α0

/-- Daml-LF struct <newAdmin> -/
structure DamlLF.LFStruct.S250.{u0} (α0 : Type u0) where
  newAdmin : α0

/-- Daml-LF struct <$$sel$u003anewAdmin$u003aSetAdmin> -/
structure DamlLF.LFStruct.S251.{u0} (α0 : Type u0) where
  «$$sel$u003anewAdmin$u003aSetAdmin» : α0

/-- Daml-LF struct <RecordConsolidation> -/
structure DamlLF.LFStruct.S252.{u0} (α0 : Type u0) where
  RecordConsolidation : α0

/-- Daml-LF struct <consolidatedAt> -/
structure DamlLF.LFStruct.S253.{u0} (α0 : Type u0) where
  consolidatedAt : α0

/-- Daml-LF struct <$$sel$u003aconsolidatedAt$u003aRecordConsolidation> -/
structure DamlLF.LFStruct.S254.{u0} (α0 : Type u0) where
  «$$sel$u003aconsolidatedAt$u003aRecordConsolidation» : α0

/-- Daml-LF struct <newCustodyHoldingCids> -/
structure DamlLF.LFStruct.S255.{u0} (α0 : Type u0) where
  newCustodyHoldingCids : α0

/-- Daml-LF struct <$$sel$u003anewCustodyHoldingCids$u003aRecordConsolidation> -/
structure DamlLF.LFStruct.S256.{u0} (α0 : Type u0) where
  «$$sel$u003anewCustodyHoldingCids$u003aRecordConsolidation» : α0

/-- Daml-LF struct <SetCustodyHoldings> -/
structure DamlLF.LFStruct.S257.{u0} (α0 : Type u0) where
  SetCustodyHoldings : α0

/-- Daml-LF struct <$$sel$u003anewCustodyHoldingCids$u003aSetCustodyHoldings> -/
structure DamlLF.LFStruct.S258.{u0} (α0 : Type u0) where
  «$$sel$u003anewCustodyHoldingCids$u003aSetCustodyHoldings» : α0

/-- Daml-LF struct <Debit> -/
structure DamlLF.LFStruct.S259.{u0} (α0 : Type u0) where
  Debit : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aDebit> -/
structure DamlLF.LFStruct.S260.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aDebit» : α0

/-- Daml-LF struct <$$sel$u003anewCustodyHoldingCids$u003aDebit> -/
structure DamlLF.LFStruct.S261.{u0} (α0 : Type u0) where
  «$$sel$u003anewCustodyHoldingCids$u003aDebit» : α0

/-- Daml-LF struct <Credit> -/
structure DamlLF.LFStruct.S262.{u0} (α0 : Type u0) where
  Credit : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aCredit> -/
structure DamlLF.LFStruct.S263.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aCredit» : α0

/-- Daml-LF struct <$$sel$u003anewCustodyHoldingCids$u003aCredit> -/
structure DamlLF.LFStruct.S264.{u0} (α0 : Type u0) where
  «$$sel$u003anewCustodyHoldingCids$u003aCredit» : α0

/-- Daml-LF struct <LockedLedger> -/
structure DamlLF.LFStruct.S265.{u0} (α0 : Type u0) where
  LockedLedger : α0

/-- Daml-LF struct <$$sel$u003aadmin$u003aLockedLedger> -/
structure DamlLF.LFStruct.S266.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aLockedLedger» : α0

/-- Daml-LF struct <balance> -/
structure DamlLF.LFStruct.S267.{u0} (α0 : Type u0) where
  balance : α0

/-- Daml-LF struct <$$sel$u003abalance$u003aLockedLedger> -/
structure DamlLF.LFStruct.S268.{u0} (α0 : Type u0) where
  «$$sel$u003abalance$u003aLockedLedger» : α0

/-- Daml-LF struct <custodyHoldingCids> -/
structure DamlLF.LFStruct.S269.{u0} (α0 : Type u0) where
  custodyHoldingCids : α0

/-- Daml-LF struct <$$sel$u003acustodyHoldingCids$u003aLockedLedger> -/
structure DamlLF.LFStruct.S270.{u0} (α0 : Type u0) where
  «$$sel$u003acustodyHoldingCids$u003aLockedLedger» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aLockedLedger> -/
structure DamlLF.LFStruct.S271.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aLockedLedger» : α0

/-- Daml-LF struct <lastConsolidatedAt> -/
structure DamlLF.LFStruct.S272.{u0} (α0 : Type u0) where
  lastConsolidatedAt : α0

/-- Daml-LF struct <$$sel$u003alastConsolidatedAt$u003aLockedLedger> -/
structure DamlLF.LFStruct.S273.{u0} (α0 : Type u0) where
  «$$sel$u003alastConsolidatedAt$u003aLockedLedger» : α0

/-- Daml-LF struct <managerAddress> -/
structure DamlLF.LFStruct.S274.{u0} (α0 : Type u0) where
  managerAddress : α0

/-- Daml-LF struct <$$sel$u003amanagerAddress$u003aLockedLedger> -/
structure DamlLF.LFStruct.S275.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerAddress$u003aLockedLedger» : α0

/-- Daml-LF struct <maxTrackedCustodyHoldings> -/
structure DamlLF.LFStruct.S276.{u0} (α0 : Type u0) where
  maxTrackedCustodyHoldings : α0

/-- Daml-LF struct <custodyConsolidationInterval> -/
structure DamlLF.LFStruct.S277.{u0} (α0 : Type u0) where
  custodyConsolidationInterval : α0

/-- Daml-LF struct <checkTrackedCustodyHoldings> -/
structure DamlLF.LFStruct.S278.{u0} (α0 : Type u0) where
  checkTrackedCustodyHoldings : α0

/-- Daml-LF struct <_balance> -/
structure DamlLF.LFStruct.S279.{u0} (α0 : Type u0) where
  _balance : α0

/-- Daml-LF struct <_consolidatedAt> -/
structure DamlLF.LFStruct.S280.{u0} (α0 : Type u0) where
  _consolidatedAt : α0

/-- Daml-LF struct <_custodyHoldingCids> -/
structure DamlLF.LFStruct.S281.{u0} (α0 : Type u0) where
  _custodyHoldingCids : α0

/-- Daml-LF struct <_lastConsolidatedAt> -/
structure DamlLF.LFStruct.S282.{u0} (α0 : Type u0) where
  _lastConsolidatedAt : α0

/-- Daml-LF struct <_managerAddress> -/
structure DamlLF.LFStruct.S283.{u0} (α0 : Type u0) where
  _managerAddress : α0

/-- Daml-LF struct <_newAdmin> -/
structure DamlLF.LFStruct.S284.{u0} (α0 : Type u0) where
  _newAdmin : α0

/-- Daml-LF struct <_newCustodyHoldingCids> -/
structure DamlLF.LFStruct.S285.{u0} (α0 : Type u0) where
  _newCustodyHoldingCids : α0

/-- Daml-LF struct <Manager> -/
structure DamlLF.LFStruct.S286.{u0} (α0 : Type u0) where
  Manager : α0

/-- Daml-LF struct <Mint> -/
structure DamlLF.LFStruct.S287.{u0} (α0 : Type u0) where
  Mint : α0

/-- Daml-LF struct <_1, _2, _3, _4, _5, _6, _7> -/
structure DamlLF.LFStruct.S288.{u0, u1, u2, u3, u4, u5, u6} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) where
  _1 : α0
  _2 : α1
  _3 : α2
  _4 : α3
  _5 : α4
  _6 : α5
  _7 : α6

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aMint> -/
structure DamlLF.LFStruct.S289.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aMint» : α0

/-- Daml-LF struct <depositPreapprovalCid> -/
structure DamlLF.LFStruct.S290.{u0} (α0 : Type u0) where
  depositPreapprovalCid : α0

/-- Daml-LF struct <$$sel$u003adepositPreapprovalCid$u003aMint> -/
structure DamlLF.LFStruct.S291.{u0} (α0 : Type u0) where
  «$$sel$u003adepositPreapprovalCid$u003aMint» : α0

/-- Daml-LF struct <executor> -/
structure DamlLF.LFStruct.S292.{u0} (α0 : Type u0) where
  executor : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aMint> -/
structure DamlLF.LFStruct.S293.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aMint» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aMint> -/
structure DamlLF.LFStruct.S294.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aMint» : α0

/-- Daml-LF struct <recipient> -/
structure DamlLF.LFStruct.S295.{u0} (α0 : Type u0) where
  recipient : α0

/-- Daml-LF struct <$$sel$u003arecipient$u003aMint> -/
structure DamlLF.LFStruct.S296.{u0} (α0 : Type u0) where
  «$$sel$u003arecipient$u003aMint» : α0

/-- Daml-LF struct <replayNodeCid> -/
structure DamlLF.LFStruct.S297.{u0} (α0 : Type u0) where
  replayNodeCid : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aMint> -/
structure DamlLF.LFStruct.S298.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aMint» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aMint> -/
structure DamlLF.LFStruct.S299.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aMint» : α0

/-- Daml-LF struct <AdoptCustodyHoldings> -/
structure DamlLF.LFStruct.S300.{u0} (α0 : Type u0) where
  AdoptCustodyHoldings : α0

/-- Daml-LF struct <adoptedHoldingCids> -/
structure DamlLF.LFStruct.S301.{u0} (α0 : Type u0) where
  adoptedHoldingCids : α0

/-- Daml-LF struct <$$sel$u003aadoptedHoldingCids$u003aAdoptCustodyHoldings> -/
structure DamlLF.LFStruct.S302.{u0} (α0 : Type u0) where
  «$$sel$u003aadoptedHoldingCids$u003aAdoptCustodyHoldings» : α0

/-- Daml-LF struct <ledgerCid> -/
structure DamlLF.LFStruct.S303.{u0} (α0 : Type u0) where
  ledgerCid : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aAdoptCustodyHoldings> -/
structure DamlLF.LFStruct.S304.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aAdoptCustodyHoldings» : α0

/-- Daml-LF struct <ProposeAdminTransferByVaa> -/
structure DamlLF.LFStruct.S305.{u0} (α0 : Type u0) where
  ProposeAdminTransferByVaa : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aProposeAdminTransferByVaa> -/
structure DamlLF.LFStruct.S306.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aProposeAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aProposeAdminTransferByVaa> -/
structure DamlLF.LFStruct.S307.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aProposeAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aProposeAdminTransferByVaa> -/
structure DamlLF.LFStruct.S308.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aProposeAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aProposeAdminTransferByVaa> -/
structure DamlLF.LFStruct.S309.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aProposeAdminTransferByVaa» : α0

/-- Daml-LF struct <AcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S310.{u0} (α0 : Type u0) where
  AcceptAdminTransferByVaa : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S311.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S312.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S313.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S314.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S315.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aAcceptAdminTransferByVaa> -/
structure DamlLF.LFStruct.S316.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aAcceptAdminTransferByVaa» : α0

/-- Daml-LF struct <AcceptAdminTransfer> -/
structure DamlLF.LFStruct.S317.{u0} (α0 : Type u0) where
  AcceptAdminTransfer : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aAcceptAdminTransfer> -/
structure DamlLF.LFStruct.S318.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aAcceptAdminTransfer» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aAcceptAdminTransfer> -/
structure DamlLF.LFStruct.S319.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aAcceptAdminTransfer» : α0

/-- Daml-LF struct <$$sel$u003anewAdmin$u003aAcceptAdminTransfer> -/
structure DamlLF.LFStruct.S320.{u0} (α0 : Type u0) where
  «$$sel$u003anewAdmin$u003aAcceptAdminTransfer» : α0

/-- Daml-LF struct <vettedFactory> -/
structure DamlLF.LFStruct.S321.{u0} (α0 : Type u0) where
  vettedFactory : α0

/-- Daml-LF struct <$$sel$u003avettedFactory$u003aAcceptAdminTransfer> -/
structure DamlLF.LFStruct.S322.{u0} (α0 : Type u0) where
  «$$sel$u003avettedFactory$u003aAcceptAdminTransfer» : α0

/-- Daml-LF struct <RetractAdminTransfer> -/
structure DamlLF.LFStruct.S323.{u0} (α0 : Type u0) where
  RetractAdminTransfer : α0

/-- Daml-LF struct <ProposeAdminTransfer> -/
structure DamlLF.LFStruct.S324.{u0} (α0 : Type u0) where
  ProposeAdminTransfer : α0

/-- Daml-LF struct <$$sel$u003anewAdmin$u003aProposeAdminTransfer> -/
structure DamlLF.LFStruct.S325.{u0} (α0 : Type u0) where
  «$$sel$u003anewAdmin$u003aProposeAdminTransfer» : α0

/-- Daml-LF struct <TransferAdmin> -/
structure DamlLF.LFStruct.S326.{u0} (α0 : Type u0) where
  TransferAdmin : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aTransferAdmin> -/
structure DamlLF.LFStruct.S327.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aTransferAdmin» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aTransferAdmin> -/
structure DamlLF.LFStruct.S328.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aTransferAdmin» : α0

/-- Daml-LF struct <$$sel$u003anewAdmin$u003aTransferAdmin> -/
structure DamlLF.LFStruct.S329.{u0} (α0 : Type u0) where
  «$$sel$u003anewAdmin$u003aTransferAdmin» : α0

/-- Daml-LF struct <$$sel$u003avettedFactory$u003aTransferAdmin> -/
structure DamlLF.LFStruct.S330.{u0} (α0 : Type u0) where
  «$$sel$u003avettedFactory$u003aTransferAdmin» : α0

/-- Daml-LF struct <SetFactory> -/
structure DamlLF.LFStruct.S331.{u0} (α0 : Type u0) where
  SetFactory : α0

/-- Daml-LF struct <newFactory> -/
structure DamlLF.LFStruct.S332.{u0} (α0 : Type u0) where
  newFactory : α0

/-- Daml-LF struct <$$sel$u003anewFactory$u003aSetFactory> -/
structure DamlLF.LFStruct.S333.{u0} (α0 : Type u0) where
  «$$sel$u003anewFactory$u003aSetFactory» : α0

/-- Daml-LF struct <SetPausedByVaa> -/
structure DamlLF.LFStruct.S334.{u0} (α0 : Type u0) where
  SetPausedByVaa : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aSetPausedByVaa> -/
structure DamlLF.LFStruct.S335.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aSetPausedByVaa» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aSetPausedByVaa> -/
structure DamlLF.LFStruct.S336.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aSetPausedByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aSetPausedByVaa> -/
structure DamlLF.LFStruct.S337.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aSetPausedByVaa» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aSetPausedByVaa> -/
structure DamlLF.LFStruct.S338.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aSetPausedByVaa» : α0

/-- Daml-LF struct <SetPaused> -/
structure DamlLF.LFStruct.S339.{u0} (α0 : Type u0) where
  SetPaused : α0

/-- Daml-LF struct <newPaused> -/
structure DamlLF.LFStruct.S340.{u0} (α0 : Type u0) where
  newPaused : α0

/-- Daml-LF struct <$$sel$u003anewPaused$u003aSetPaused> -/
structure DamlLF.LFStruct.S341.{u0} (α0 : Type u0) where
  «$$sel$u003anewPaused$u003aSetPaused» : α0

/-- Daml-LF struct <SetPeer> -/
structure DamlLF.LFStruct.S342.{u0} (α0 : Type u0) where
  SetPeer : α0

/-- Daml-LF struct <$$sel$u003achainId$u003aSetPeer> -/
structure DamlLF.LFStruct.S343.{u0} (α0 : Type u0) where
  «$$sel$u003achainId$u003aSetPeer» : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aSetPeer> -/
structure DamlLF.LFStruct.S344.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aSetPeer» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aSetPeer> -/
structure DamlLF.LFStruct.S345.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aSetPeer» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aSetPeer> -/
structure DamlLF.LFStruct.S346.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aSetPeer» : α0

/-- Daml-LF struct <payer> -/
structure DamlLF.LFStruct.S347.{u0} (α0 : Type u0) where
  payer : α0

/-- Daml-LF struct <$$sel$u003apayer$u003aSetPeer> -/
structure DamlLF.LFStruct.S348.{u0} (α0 : Type u0) where
  «$$sel$u003apayer$u003aSetPeer» : α0

/-- Daml-LF struct <peer> -/
structure DamlLF.LFStruct.S349.{u0} (α0 : Type u0) where
  peer : α0

/-- Daml-LF struct <$$sel$u003apeer$u003aSetPeer> -/
structure DamlLF.LFStruct.S350.{u0} (α0 : Type u0) where
  «$$sel$u003apeer$u003aSetPeer» : α0

/-- Daml-LF struct <transceiverEmitterCid> -/
structure DamlLF.LFStruct.S351.{u0} (α0 : Type u0) where
  transceiverEmitterCid : α0

/-- Daml-LF struct <$$sel$u003atransceiverEmitterCid$u003aSetPeer> -/
structure DamlLF.LFStruct.S352.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverEmitterCid$u003aSetPeer» : α0

/-- Daml-LF struct <ReplaceCustodyHoldings> -/
structure DamlLF.LFStruct.S353.{u0} (α0 : Type u0) where
  ReplaceCustodyHoldings : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aReplaceCustodyHoldings> -/
structure DamlLF.LFStruct.S354.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aReplaceCustodyHoldings» : α0

/-- Daml-LF struct <replacementHoldingCids> -/
structure DamlLF.LFStruct.S355.{u0} (α0 : Type u0) where
  replacementHoldingCids : α0

/-- Daml-LF struct <$$sel$u003areplacementHoldingCids$u003aReplaceCustodyHoldings> -/
structure DamlLF.LFStruct.S356.{u0} (α0 : Type u0) where
  «$$sel$u003areplacementHoldingCids$u003aReplaceCustodyHoldings» : α0

/-- Daml-LF struct <NttManager> -/
structure DamlLF.LFStruct.S357.{u0} (α0 : Type u0) where
  NttManager : α0

/-- Daml-LF struct <_1, _10, _11, _12, _13, _14, _15, _16, _17, _18, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S358.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15, u16, u17} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) (α14 : Type u14) (α15 : Type u15) (α16 : Type u16) (α17 : Type u17) where
  _1 : α0
  _10 : α1
  _11 : α2
  _12 : α3
  _13 : α4
  _14 : α5
  _15 : α6
  _16 : α7
  _17 : α8
  _18 : α9
  _2 : α10
  _3 : α11
  _4 : α12
  _5 : α13
  _6 : α14
  _7 : α15
  _8 : α16
  _9 : α17

/-- Daml-LF struct <$$sel$u003aadmin$u003aNttManager> -/
structure DamlLF.LFStruct.S359.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003anttCustody$u003aNttManager> -/
structure DamlLF.LFStruct.S360.{u0} (α0 : Type u0) where
  «$$sel$u003anttCustody$u003aNttManager» : α0

/-- Daml-LF struct <paused> -/
structure DamlLF.LFStruct.S361.{u0} (α0 : Type u0) where
  paused : α0

/-- Daml-LF struct <$$sel$u003apaused$u003aNttManager> -/
structure DamlLF.LFStruct.S362.{u0} (α0 : Type u0) where
  «$$sel$u003apaused$u003aNttManager» : α0

/-- Daml-LF struct <peers> -/
structure DamlLF.LFStruct.S363.{u0} (α0 : Type u0) where
  peers : α0

/-- Daml-LF struct <$$sel$u003apeers$u003aNttManager> -/
structure DamlLF.LFStruct.S364.{u0} (α0 : Type u0) where
  «$$sel$u003apeers$u003aNttManager» : α0

/-- Daml-LF struct <pendingAdmin> -/
structure DamlLF.LFStruct.S365.{u0} (α0 : Type u0) where
  pendingAdmin : α0

/-- Daml-LF struct <$$sel$u003apendingAdmin$u003aNttManager> -/
structure DamlLF.LFStruct.S366.{u0} (α0 : Type u0) where
  «$$sel$u003apendingAdmin$u003aNttManager» : α0

/-- Daml-LF struct <reserveCustodian> -/
structure DamlLF.LFStruct.S367.{u0} (α0 : Type u0) where
  reserveCustodian : α0

/-- Daml-LF struct <$$sel$u003areserveCustodian$u003aNttManager> -/
structure DamlLF.LFStruct.S368.{u0} (α0 : Type u0) where
  «$$sel$u003areserveCustodian$u003aNttManager» : α0

/-- Daml-LF struct <tokenAddress> -/
structure DamlLF.LFStruct.S369.{u0} (α0 : Type u0) where
  tokenAddress : α0

/-- Daml-LF struct <$$sel$u003atokenAddress$u003aNttManager> -/
structure DamlLF.LFStruct.S370.{u0} (α0 : Type u0) where
  «$$sel$u003atokenAddress$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003atokenConfig$u003aNttManager> -/
structure DamlLF.LFStruct.S371.{u0} (α0 : Type u0) where
  «$$sel$u003atokenConfig$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003atokenDecimals$u003aNttManager> -/
structure DamlLF.LFStruct.S372.{u0} (α0 : Type u0) where
  «$$sel$u003atokenDecimals$u003aNttManager» : α0

/-- Daml-LF struct <transceiverEmitterId> -/
structure DamlLF.LFStruct.S373.{u0} (α0 : Type u0) where
  transceiverEmitterId : α0

/-- Daml-LF struct <$$sel$u003atransceiverEmitterId$u003aNttManager> -/
structure DamlLF.LFStruct.S374.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverEmitterId$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003achainId$u003aNttManager> -/
structure DamlLF.LFStruct.S375.{u0} (α0 : Type u0) where
  «$$sel$u003achainId$u003aNttManager» : α0

/-- Daml-LF struct <configEpoch> -/
structure DamlLF.LFStruct.S376.{u0} (α0 : Type u0) where
  configEpoch : α0

/-- Daml-LF struct <$$sel$u003aconfigEpoch$u003aNttManager> -/
structure DamlLF.LFStruct.S377.{u0} (α0 : Type u0) where
  «$$sel$u003aconfigEpoch$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003afactory$u003aNttManager> -/
structure DamlLF.LFStruct.S378.{u0} (α0 : Type u0) where
  «$$sel$u003afactory$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aNttManager> -/
structure DamlLF.LFStruct.S379.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003ainstrumentId$u003aNttManager> -/
structure DamlLF.LFStruct.S380.{u0} (α0 : Type u0) where
  «$$sel$u003ainstrumentId$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003amanagerAddress$u003aNttManager> -/
structure DamlLF.LFStruct.S381.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerAddress$u003aNttManager» : α0

/-- Daml-LF struct <$$sel$u003amanagerId$u003aNttManager> -/
structure DamlLF.LFStruct.S382.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerId$u003aNttManager» : α0

/-- Daml-LF struct <namespace> -/
structure DamlLF.LFStruct.S383.{u0} (α0 : Type u0) where
  «namespace» : α0

/-- Daml-LF struct <$$sel$u003anamespace$u003aNttManager> -/
structure DamlLF.LFStruct.S384.{u0} (α0 : Type u0) where
  «$$sel$u003anamespace$u003aNttManager» : α0

/-- Daml-LF struct <ReserveCustodyParties> -/
structure DamlLF.LFStruct.S385.{u0} (α0 : Type u0) where
  ReserveCustodyParties : α0

/-- Daml-LF struct <$$sel$u003aadmin$u003aReserveCustodyParties> -/
structure DamlLF.LFStruct.S386.{u0} (α0 : Type u0) where
  «$$sel$u003aadmin$u003aReserveCustodyParties» : α0

/-- Daml-LF struct <$$sel$u003aguardianGovernance$u003aReserveCustodyParties> -/
structure DamlLF.LFStruct.S387.{u0} (α0 : Type u0) where
  «$$sel$u003aguardianGovernance$u003aReserveCustodyParties» : α0

/-- Daml-LF struct <$$sel$u003anttCustody$u003aReserveCustodyParties> -/
structure DamlLF.LFStruct.S388.{u0} (α0 : Type u0) where
  «$$sel$u003anttCustody$u003aReserveCustodyParties» : α0

/-- Daml-LF struct <Peer> -/
structure DamlLF.LFStruct.S389.{u0} (α0 : Type u0) where
  Peer : α0

/-- Daml-LF struct <$$sel$u003adecimals$u003aPeer> -/
structure DamlLF.LFStruct.S390.{u0} (α0 : Type u0) where
  «$$sel$u003adecimals$u003aPeer» : α0

/-- Daml-LF struct <$$sel$u003amanagerAddress$u003aPeer> -/
structure DamlLF.LFStruct.S391.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerAddress$u003aPeer» : α0

/-- Daml-LF struct <transceiverAddress> -/
structure DamlLF.LFStruct.S392.{u0} (α0 : Type u0) where
  transceiverAddress : α0

/-- Daml-LF struct <$$sel$u003atransceiverAddress$u003aPeer> -/
structure DamlLF.LFStruct.S393.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverAddress$u003aPeer» : α0

/-- Daml-LF struct <NttFactory> -/
structure DamlLF.LFStruct.S394.{u0} (α0 : Type u0) where
  NttFactory : α0

/-- Daml-LF struct <TransferFactoryCid> -/
structure DamlLF.LFStruct.S395.{u0} (α0 : Type u0) where
  TransferFactoryCid : α0

/-- Daml-LF struct <BurnMintFactoryCid> -/
structure DamlLF.LFStruct.S396.{u0} (α0 : Type u0) where
  BurnMintFactoryCid : α0

/-- Daml-LF struct <NttTokenConfig> -/
structure DamlLF.LFStruct.S397.{u0} (α0 : Type u0) where
  NttTokenConfig : α0

/-- Daml-LF struct <LockUnlock> -/
structure DamlLF.LFStruct.S398.{u0} (α0 : Type u0) where
  LockUnlock : α0

/-- Daml-LF struct <BurnMint> -/
structure DamlLF.LFStruct.S399.{u0} (α0 : Type u0) where
  BurnMint : α0

/-- Daml-LF struct <factoryMatchesConfig> -/
structure DamlLF.LFStruct.S400.{u0} (α0 : Type u0) where
  factoryMatchesConfig : α0

/-- Daml-LF struct <requireTransferFactory> -/
structure DamlLF.LFStruct.S401.{u0} (α0 : Type u0) where
  requireTransferFactory : α0

/-- Daml-LF struct <requireBurnMintFactory> -/
structure DamlLF.LFStruct.S402.{u0} (α0 : Type u0) where
  requireBurnMintFactory : α0

/-- Daml-LF struct <requireCanonicalFactory> -/
structure DamlLF.LFStruct.S403.{u0} (α0 : Type u0) where
  requireCanonicalFactory : α0

/-- Daml-LF struct <pinCommittedCoreState> -/
structure DamlLF.LFStruct.S404.{u0} (α0 : Type u0) where
  pinCommittedCoreState : α0

/-- Daml-LF struct <ReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S405.{u0} (α0 : Type u0) where
  ReplaceCustodyByDonation : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S406.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aReplaceCustodyByDonation» : α0

/-- Daml-LF struct <donor> -/
structure DamlLF.LFStruct.S407.{u0} (α0 : Type u0) where
  donor : α0

/-- Daml-LF struct <$$sel$u003adonor$u003aReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S408.{u0} (α0 : Type u0) where
  «$$sel$u003adonor$u003aReplaceCustodyByDonation» : α0

/-- Daml-LF struct <donorHoldingCids> -/
structure DamlLF.LFStruct.S409.{u0} (α0 : Type u0) where
  donorHoldingCids : α0

/-- Daml-LF struct <$$sel$u003adonorHoldingCids$u003aReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S410.{u0} (α0 : Type u0) where
  «$$sel$u003adonorHoldingCids$u003aReplaceCustodyByDonation» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S411.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aReplaceCustodyByDonation» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aReplaceCustodyByDonation> -/
structure DamlLF.LFStruct.S412.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aReplaceCustodyByDonation» : α0

/-- Daml-LF struct <requireCommittedCoreState> -/
structure DamlLF.LFStruct.S413.{u0} (α0 : Type u0) where
  requireCommittedCoreState : α0

/-- Daml-LF struct <checkPeerAddressesAreWellFormed> -/
structure DamlLF.LFStruct.S414.{u0} (α0 : Type u0) where
  checkPeerAddressesAreWellFormed : α0

/-- Daml-LF struct <checkVaaArgumentIsWellFormed> -/
structure DamlLF.LFStruct.S415.{u0} (α0 : Type u0) where
  checkVaaArgumentIsWellFormed : α0

/-- Daml-LF struct <checkVaaIsCurrentSetGovernance> -/
structure DamlLF.LFStruct.S416.{u0} (α0 : Type u0) where
  checkVaaIsCurrentSetGovernance : α0

/-- Daml-LF struct <verifyAndConsumeManagerGovernanceVaa> -/
structure DamlLF.LFStruct.S417.{u0} (α0 : Type u0) where
  verifyAndConsumeManagerGovernanceVaa : α0

/-- Daml-LF struct <checkGovernanceActionTargetsThisConfiguration> -/
structure DamlLF.LFStruct.S418.{u0} (α0 : Type u0) where
  checkGovernanceActionTargetsThisConfiguration : α0

/-- Daml-LF struct <nextConfigurationOf> -/
structure DamlLF.LFStruct.S419.{u0} (α0 : Type u0) where
  nextConfigurationOf : α0

/-- Daml-LF struct <checkFitsUint8> -/
structure DamlLF.LFStruct.S420.{u0} (α0 : Type u0) where
  checkFitsUint8 : α0

/-- Daml-LF struct <checkFitsUint32> -/
structure DamlLF.LFStruct.S421.{u0} (α0 : Type u0) where
  checkFitsUint32 : α0

/-- Daml-LF struct <nttManagerAddressTag> -/
structure DamlLF.LFStruct.S422.{u0} (α0 : Type u0) where
  nttManagerAddressTag : α0

/-- Daml-LF struct <TopUpCustody> -/
structure DamlLF.LFStruct.S423.{u0} (α0 : Type u0) where
  TopUpCustody : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aTopUpCustody> -/
structure DamlLF.LFStruct.S424.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aTopUpCustody» : α0

/-- Daml-LF struct <$$sel$u003adonor$u003aTopUpCustody> -/
structure DamlLF.LFStruct.S425.{u0} (α0 : Type u0) where
  «$$sel$u003adonor$u003aTopUpCustody» : α0

/-- Daml-LF struct <$$sel$u003adonorHoldingCids$u003aTopUpCustody> -/
structure DamlLF.LFStruct.S426.{u0} (α0 : Type u0) where
  «$$sel$u003adonorHoldingCids$u003aTopUpCustody» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aTopUpCustody> -/
structure DamlLF.LFStruct.S427.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aTopUpCustody» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aTopUpCustody> -/
structure DamlLF.LFStruct.S428.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aTopUpCustody» : α0

/-- Daml-LF struct <nttManagerAddressFor> -/
structure DamlLF.LFStruct.S429.{u0} (α0 : Type u0) where
  nttManagerAddressFor : α0

/-- Daml-LF struct <partyAddressTag> -/
structure DamlLF.LFStruct.S430.{u0} (α0 : Type u0) where
  partyAddressTag : α0

/-- Daml-LF struct <partyAddressFromText> -/
structure DamlLF.LFStruct.S431.{u0} (α0 : Type u0) where
  partyAddressFromText : α0

/-- Daml-LF struct <partyAddressFor> -/
structure DamlLF.LFStruct.S432.{u0} (α0 : Type u0) where
  partyAddressFor : α0

/-- Daml-LF struct <nttInstrumentIdTag> -/
structure DamlLF.LFStruct.S433.{u0} (α0 : Type u0) where
  nttInstrumentIdTag : α0

/-- Daml-LF struct <nttInstrumentIdFromText> -/
structure DamlLF.LFStruct.S434.{u0} (α0 : Type u0) where
  nttInstrumentIdFromText : α0

/-- Daml-LF struct <nttInstrumentIdFor> -/
structure DamlLF.LFStruct.S435.{u0} (α0 : Type u0) where
  nttInstrumentIdFor : α0

/-- Daml-LF struct <nttGovernanceRootIdentityTag> -/
structure DamlLF.LFStruct.S436.{u0} (α0 : Type u0) where
  nttGovernanceRootIdentityTag : α0

/-- Daml-LF struct <microsecondsSinceUnixEpoch> -/
structure DamlLF.LFStruct.S437.{u0} (α0 : Type u0) where
  microsecondsSinceUnixEpoch : α0

/-- Daml-LF struct <nttGovernanceRootIdentityFor> -/
structure DamlLF.LFStruct.S438.{u0} (α0 : Type u0) where
  nttGovernanceRootIdentityFor : α0

/-- Daml-LF struct <ConsolidateCustody> -/
structure DamlLF.LFStruct.S439.{u0} (α0 : Type u0) where
  ConsolidateCustody : α0

/-- Daml-LF struct <caller> -/
structure DamlLF.LFStruct.S440.{u0} (α0 : Type u0) where
  caller : α0

/-- Daml-LF struct <$$sel$u003acaller$u003aConsolidateCustody> -/
structure DamlLF.LFStruct.S441.{u0} (α0 : Type u0) where
  «$$sel$u003acaller$u003aConsolidateCustody» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aConsolidateCustody> -/
structure DamlLF.LFStruct.S442.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aConsolidateCustody» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aConsolidateCustody> -/
structure DamlLF.LFStruct.S443.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aConsolidateCustody» : α0

/-- Daml-LF struct <nttRegistrationBindingTag> -/
structure DamlLF.LFStruct.S444.{u0} (α0 : Type u0) where
  nttRegistrationBindingTag : α0

/-- Daml-LF struct <nttRegistrationBindingFromText> -/
structure DamlLF.LFStruct.S445.{u0} (α0 : Type u0) where
  nttRegistrationBindingFromText : α0

/-- Daml-LF struct <nttRegistrationBindingFor> -/
structure DamlLF.LFStruct.S446.{u0} (α0 : Type u0) where
  nttRegistrationBindingFor : α0

/-- Daml-LF struct <nttLockUnlockNamespaceTag> -/
structure DamlLF.LFStruct.S447.{u0} (α0 : Type u0) where
  nttLockUnlockNamespaceTag : α0

/-- Daml-LF struct <nttBurnMintNamespaceTag> -/
structure DamlLF.LFStruct.S448.{u0} (α0 : Type u0) where
  nttBurnMintNamespaceTag : α0

/-- Daml-LF struct <nttLockUnlockNamespaceFromText> -/
structure DamlLF.LFStruct.S449.{u0} (α0 : Type u0) where
  nttLockUnlockNamespaceFromText : α0

/-- Daml-LF struct <nttBurnMintNamespaceFromText> -/
structure DamlLF.LFStruct.S450.{u0} (α0 : Type u0) where
  nttBurnMintNamespaceFromText : α0

/-- Daml-LF struct <nttLockUnlockNamespaceFor> -/
structure DamlLF.LFStruct.S451.{u0} (α0 : Type u0) where
  nttLockUnlockNamespaceFor : α0

/-- Daml-LF struct <nttBurnMintNamespaceFor> -/
structure DamlLF.LFStruct.S452.{u0} (α0 : Type u0) where
  nttBurnMintNamespaceFor : α0

/-- Daml-LF struct <nttDeploymentNamespaceFor> -/
structure DamlLF.LFStruct.S453.{u0} (α0 : Type u0) where
  nttDeploymentNamespaceFor : α0

/-- Daml-LF struct <Release> -/
structure DamlLF.LFStruct.S454.{u0} (α0 : Type u0) where
  Release : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aRelease> -/
structure DamlLF.LFStruct.S455.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aRelease> -/
structure DamlLF.LFStruct.S456.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aRelease> -/
structure DamlLF.LFStruct.S457.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aRelease> -/
structure DamlLF.LFStruct.S458.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003arecipient$u003aRelease> -/
structure DamlLF.LFStruct.S459.{u0} (α0 : Type u0) where
  «$$sel$u003arecipient$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aRelease> -/
structure DamlLF.LFStruct.S460.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aRelease» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aRelease> -/
structure DamlLF.LFStruct.S461.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aRelease» : α0

/-- Daml-LF struct <reserveCustodianFor> -/
structure DamlLF.LFStruct.S462.{u0} (α0 : Type u0) where
  reserveCustodianFor : α0

/-- Daml-LF struct <partyNamespaceFromText> -/
structure DamlLF.LFStruct.S463.{u0} (α0 : Type u0) where
  partyNamespaceFromText : α0

/-- Daml-LF struct <partiesShareNamespace> -/
structure DamlLF.LFStruct.S464.{u0} (α0 : Type u0) where
  partiesShareNamespace : α0

/-- Daml-LF struct <resolveLedger> -/
structure DamlLF.LFStruct.S465.{u0} (α0 : Type u0) where
  resolveLedger : α0

/-- Daml-LF struct <sumCustodyHoldings> -/
structure DamlLF.LFStruct.S466.{u0} (α0 : Type u0) where
  sumCustodyHoldings : α0

/-- Daml-LF struct <requireTrackableCustodyHoldings> -/
structure DamlLF.LFStruct.S467.{u0} (α0 : Type u0) where
  requireTrackableCustodyHoldings : α0

/-- Daml-LF struct <trackReceivedCustodyHoldings> -/
structure DamlLF.LFStruct.S468.{u0} (α0 : Type u0) where
  trackReceivedCustodyHoldings : α0

/-- Daml-LF struct <mergeCustodyHoldings> -/
structure DamlLF.LFStruct.S469.{u0} (α0 : Type u0) where
  mergeCustodyHoldings : α0

/-- Daml-LF struct <requireOwnSenderHoldings> -/
structure DamlLF.LFStruct.S470.{u0} (α0 : Type u0) where
  requireOwnSenderHoldings : α0

/-- Daml-LF struct <receiveDonation> -/
structure DamlLF.LFStruct.S471.{u0} (α0 : Type u0) where
  receiveDonation : α0

/-- Daml-LF struct <Transfer> -/
structure DamlLF.LFStruct.S472.{u0} (α0 : Type u0) where
  Transfer : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aTransfer> -/
structure DamlLF.LFStruct.S473.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aTransfer» : α0

/-- Daml-LF struct <rawAmount> -/
structure DamlLF.LFStruct.S474.{u0} (α0 : Type u0) where
  rawAmount : α0

/-- Daml-LF struct <$$sel$u003arawAmount$u003aTransfer> -/
structure DamlLF.LFStruct.S475.{u0} (α0 : Type u0) where
  «$$sel$u003arawAmount$u003aTransfer» : α0

/-- Daml-LF struct <recipientAddress> -/
structure DamlLF.LFStruct.S476.{u0} (α0 : Type u0) where
  recipientAddress : α0

/-- Daml-LF struct <$$sel$u003arecipientAddress$u003aTransfer> -/
structure DamlLF.LFStruct.S477.{u0} (α0 : Type u0) where
  «$$sel$u003arecipientAddress$u003aTransfer» : α0

/-- Daml-LF struct <recipientChain> -/
structure DamlLF.LFStruct.S478.{u0} (α0 : Type u0) where
  recipientChain : α0

/-- Daml-LF struct <$$sel$u003arecipientChain$u003aTransfer> -/
structure DamlLF.LFStruct.S479.{u0} (α0 : Type u0) where
  «$$sel$u003arecipientChain$u003aTransfer» : α0

/-- Daml-LF struct <$$sel$u003atransceiverEmitterCid$u003aTransfer> -/
structure DamlLF.LFStruct.S480.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverEmitterCid$u003aTransfer» : α0

/-- Daml-LF struct <user> -/
structure DamlLF.LFStruct.S481.{u0} (α0 : Type u0) where
  user : α0

/-- Daml-LF struct <$$sel$u003auser$u003aTransfer> -/
structure DamlLF.LFStruct.S482.{u0} (α0 : Type u0) where
  «$$sel$u003auser$u003aTransfer» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aTransfer> -/
structure DamlLF.LFStruct.S483.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aTransfer» : α0

/-- Daml-LF struct <expectedManagerAddress> -/
structure DamlLF.LFStruct.S484.{u0} (α0 : Type u0) where
  expectedManagerAddress : α0

/-- Daml-LF struct <$$sel$u003aexpectedManagerAddress$u003aTransfer> -/
structure DamlLF.LFStruct.S485.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedManagerAddress$u003aTransfer» : α0

/-- Daml-LF struct <expectedRecipientManagerAddress> -/
structure DamlLF.LFStruct.S486.{u0} (α0 : Type u0) where
  expectedRecipientManagerAddress : α0

/-- Daml-LF struct <$$sel$u003aexpectedRecipientManagerAddress$u003aTransfer> -/
structure DamlLF.LFStruct.S487.{u0} (α0 : Type u0) where
  «$$sel$u003aexpectedRecipientManagerAddress$u003aTransfer» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aTransfer> -/
structure DamlLF.LFStruct.S488.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aTransfer» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aTransfer> -/
structure DamlLF.LFStruct.S489.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aTransfer» : α0

/-- Daml-LF struct <inputHoldingCids> -/
structure DamlLF.LFStruct.S490.{u0} (α0 : Type u0) where
  inputHoldingCids : α0

/-- Daml-LF struct <$$sel$u003ainputHoldingCids$u003aTransfer> -/
structure DamlLF.LFStruct.S491.{u0} (α0 : Type u0) where
  «$$sel$u003ainputHoldingCids$u003aTransfer» : α0

/-- Daml-LF struct <$$sel$u003aledgerCid$u003aTransfer> -/
structure DamlLF.LFStruct.S492.{u0} (α0 : Type u0) where
  «$$sel$u003aledgerCid$u003aTransfer» : α0

/-- Daml-LF struct <nonce> -/
structure DamlLF.LFStruct.S493.{u0} (α0 : Type u0) where
  nonce : α0

/-- Daml-LF struct <$$sel$u003anonce$u003aTransfer> -/
structure DamlLF.LFStruct.S494.{u0} (α0 : Type u0) where
  «$$sel$u003anonce$u003aTransfer» : α0

/-- Daml-LF struct <verifyInboundTransfer> -/
structure DamlLF.LFStruct.S495.{u0} (α0 : Type u0) where
  verifyInboundTransfer : α0

/-- Daml-LF struct <SetFactoryByVaa> -/
structure DamlLF.LFStruct.S496.{u0} (α0 : Type u0) where
  SetFactoryByVaa : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S497.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S498.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <$$sel$u003aextraArgs$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S499.{u0} (α0 : Type u0) where
  «$$sel$u003aextraArgs$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <$$sel$u003anewFactory$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S500.{u0} (α0 : Type u0) where
  «$$sel$u003anewFactory$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S501.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aSetFactoryByVaa> -/
structure DamlLF.LFStruct.S502.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aSetFactoryByVaa» : α0

/-- Daml-LF struct <SetPeerByVaa> -/
structure DamlLF.LFStruct.S503.{u0} (α0 : Type u0) where
  SetPeerByVaa : α0

/-- Daml-LF struct <$$sel$u003aconsistencyLevel$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S504.{u0} (α0 : Type u0) where
  «$$sel$u003aconsistencyLevel$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003acoreStateCid$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S505.{u0} (α0 : Type u0) where
  «$$sel$u003acoreStateCid$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003aexecutor$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S506.{u0} (α0 : Type u0) where
  «$$sel$u003aexecutor$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003afeeAllocation$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S507.{u0} (α0 : Type u0) where
  «$$sel$u003afeeAllocation$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003areplayNodeCid$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S508.{u0} (α0 : Type u0) where
  «$$sel$u003areplayNodeCid$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003atransceiverEmitterCid$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S509.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverEmitterCid$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <$$sel$u003avaaBytes$u003aSetPeerByVaa> -/
structure DamlLF.LFStruct.S510.{u0} (α0 : Type u0) where
  «$$sel$u003avaaBytes$u003aSetPeerByVaa» : α0

/-- Daml-LF struct <_adoptedHoldingCids> -/
structure DamlLF.LFStruct.S511.{u0} (α0 : Type u0) where
  _adoptedHoldingCids : α0

/-- Daml-LF struct <_caller> -/
structure DamlLF.LFStruct.S512.{u0} (α0 : Type u0) where
  _caller : α0

/-- Daml-LF struct <_configEpoch> -/
structure DamlLF.LFStruct.S513.{u0} (α0 : Type u0) where
  _configEpoch : α0

/-- Daml-LF struct <_depositPreapprovalCid> -/
structure DamlLF.LFStruct.S514.{u0} (α0 : Type u0) where
  _depositPreapprovalCid : α0

/-- Daml-LF struct <_donor> -/
structure DamlLF.LFStruct.S515.{u0} (α0 : Type u0) where
  _donor : α0

/-- Daml-LF struct <_donorHoldingCids> -/
structure DamlLF.LFStruct.S516.{u0} (α0 : Type u0) where
  _donorHoldingCids : α0

/-- Daml-LF struct <_executor> -/
structure DamlLF.LFStruct.S517.{u0} (α0 : Type u0) where
  _executor : α0

/-- Daml-LF struct <_expectedManagerAddress> -/
structure DamlLF.LFStruct.S518.{u0} (α0 : Type u0) where
  _expectedManagerAddress : α0

/-- Daml-LF struct <_expectedRecipientManagerAddress> -/
structure DamlLF.LFStruct.S519.{u0} (α0 : Type u0) where
  _expectedRecipientManagerAddress : α0

/-- Daml-LF struct <_inputHoldingCids> -/
structure DamlLF.LFStruct.S520.{u0} (α0 : Type u0) where
  _inputHoldingCids : α0

/-- Daml-LF struct <_ledgerCid> -/
structure DamlLF.LFStruct.S521.{u0} (α0 : Type u0) where
  _ledgerCid : α0

/-- Daml-LF struct <_namespace> -/
structure DamlLF.LFStruct.S522.{u0} (α0 : Type u0) where
  _namespace : α0

/-- Daml-LF struct <_newFactory> -/
structure DamlLF.LFStruct.S523.{u0} (α0 : Type u0) where
  _newFactory : α0

/-- Daml-LF struct <_newPaused> -/
structure DamlLF.LFStruct.S524.{u0} (α0 : Type u0) where
  _newPaused : α0

/-- Daml-LF struct <_nonce> -/
structure DamlLF.LFStruct.S525.{u0} (α0 : Type u0) where
  _nonce : α0

/-- Daml-LF struct <_paused> -/
structure DamlLF.LFStruct.S526.{u0} (α0 : Type u0) where
  _paused : α0

/-- Daml-LF struct <_payer> -/
structure DamlLF.LFStruct.S527.{u0} (α0 : Type u0) where
  _payer : α0

/-- Daml-LF struct <_peer> -/
structure DamlLF.LFStruct.S528.{u0} (α0 : Type u0) where
  _peer : α0

/-- Daml-LF struct <_peers> -/
structure DamlLF.LFStruct.S529.{u0} (α0 : Type u0) where
  _peers : α0

/-- Daml-LF struct <_pendingAdmin> -/
structure DamlLF.LFStruct.S530.{u0} (α0 : Type u0) where
  _pendingAdmin : α0

/-- Daml-LF struct <_rawAmount> -/
structure DamlLF.LFStruct.S531.{u0} (α0 : Type u0) where
  _rawAmount : α0

/-- Daml-LF struct <_recipient> -/
structure DamlLF.LFStruct.S532.{u0} (α0 : Type u0) where
  _recipient : α0

/-- Daml-LF struct <_recipientAddress> -/
structure DamlLF.LFStruct.S533.{u0} (α0 : Type u0) where
  _recipientAddress : α0

/-- Daml-LF struct <_recipientChain> -/
structure DamlLF.LFStruct.S534.{u0} (α0 : Type u0) where
  _recipientChain : α0

/-- Daml-LF struct <_replacementHoldingCids> -/
structure DamlLF.LFStruct.S535.{u0} (α0 : Type u0) where
  _replacementHoldingCids : α0

/-- Daml-LF struct <_replayNodeCid> -/
structure DamlLF.LFStruct.S536.{u0} (α0 : Type u0) where
  _replayNodeCid : α0

/-- Daml-LF struct <_reserveCustodian> -/
structure DamlLF.LFStruct.S537.{u0} (α0 : Type u0) where
  _reserveCustodian : α0

/-- Daml-LF struct <_tokenAddress> -/
structure DamlLF.LFStruct.S538.{u0} (α0 : Type u0) where
  _tokenAddress : α0

/-- Daml-LF struct <_transceiverAddress> -/
structure DamlLF.LFStruct.S539.{u0} (α0 : Type u0) where
  _transceiverAddress : α0

/-- Daml-LF struct <_transceiverEmitterCid> -/
structure DamlLF.LFStruct.S540.{u0} (α0 : Type u0) where
  _transceiverEmitterCid : α0

/-- Daml-LF struct <_transceiverEmitterId> -/
structure DamlLF.LFStruct.S541.{u0} (α0 : Type u0) where
  _transceiverEmitterId : α0

/-- Daml-LF struct <_user> -/
structure DamlLF.LFStruct.S542.{u0} (α0 : Type u0) where
  _user : α0

/-- Daml-LF struct <_vettedFactory> -/
structure DamlLF.LFStruct.S543.{u0} (α0 : Type u0) where
  _vettedFactory : α0

/-- Daml-LF struct <Payload> -/
structure DamlLF.LFStruct.S544.{u0} (α0 : Type u0) where
  Payload : α0

/-- Daml-LF struct <TransceiverInit> -/
structure DamlLF.LFStruct.S545.{u0} (α0 : Type u0) where
  TransceiverInit : α0

/-- Daml-LF struct <nttManagerAddress> -/
structure DamlLF.LFStruct.S546.{u0} (α0 : Type u0) where
  nttManagerAddress : α0

/-- Daml-LF struct <$$sel$u003anttManagerAddress$u003aTransceiverInit> -/
structure DamlLF.LFStruct.S547.{u0} (α0 : Type u0) where
  «$$sel$u003anttManagerAddress$u003aTransceiverInit» : α0

/-- Daml-LF struct <nttManagerMode> -/
structure DamlLF.LFStruct.S548.{u0} (α0 : Type u0) where
  nttManagerMode : α0

/-- Daml-LF struct <$$sel$u003anttManagerMode$u003aTransceiverInit> -/
structure DamlLF.LFStruct.S549.{u0} (α0 : Type u0) where
  «$$sel$u003anttManagerMode$u003aTransceiverInit» : α0

/-- Daml-LF struct <$$sel$u003atokenAddress$u003aTransceiverInit> -/
structure DamlLF.LFStruct.S550.{u0} (α0 : Type u0) where
  «$$sel$u003atokenAddress$u003aTransceiverInit» : α0

/-- Daml-LF struct <$$sel$u003atokenDecimals$u003aTransceiverInit> -/
structure DamlLF.LFStruct.S551.{u0} (α0 : Type u0) where
  «$$sel$u003atokenDecimals$u003aTransceiverInit» : α0

/-- Daml-LF struct <TransceiverRegistration> -/
structure DamlLF.LFStruct.S552.{u0} (α0 : Type u0) where
  TransceiverRegistration : α0

/-- Daml-LF struct <peerAddress> -/
structure DamlLF.LFStruct.S553.{u0} (α0 : Type u0) where
  peerAddress : α0

/-- Daml-LF struct <$$sel$u003apeerAddress$u003aTransceiverRegistration> -/
structure DamlLF.LFStruct.S554.{u0} (α0 : Type u0) where
  «$$sel$u003apeerAddress$u003aTransceiverRegistration» : α0

/-- Daml-LF struct <peerChain> -/
structure DamlLF.LFStruct.S555.{u0} (α0 : Type u0) where
  peerChain : α0

/-- Daml-LF struct <$$sel$u003apeerChain$u003aTransceiverRegistration> -/
structure DamlLF.LFStruct.S556.{u0} (α0 : Type u0) where
  «$$sel$u003apeerChain$u003aTransceiverRegistration» : α0

/-- Daml-LF struct <encodeNativeTokenTransfer> -/
structure DamlLF.LFStruct.S557.{u0} (α0 : Type u0) where
  encodeNativeTokenTransfer : α0

/-- Daml-LF struct <wireAmountUint64ToBytes> -/
structure DamlLF.LFStruct.S558.{u0} (α0 : Type u0) where
  wireAmountUint64ToBytes : α0

/-- Daml-LF struct <getNativeTokenTransfer> -/
structure DamlLF.LFStruct.S559.{u0} (α0 : Type u0) where
  getNativeTokenTransfer : α0

/-- Daml-LF struct <decodeNativeTokenTransfer> -/
structure DamlLF.LFStruct.S560.{u0} (α0 : Type u0) where
  decodeNativeTokenTransfer : α0

/-- Daml-LF struct <encodeNttManagerMessage> -/
structure DamlLF.LFStruct.S561.{u0} (α0 : Type u0) where
  encodeNttManagerMessage : α0

/-- Daml-LF struct <getNttManagerMessage> -/
structure DamlLF.LFStruct.S562.{u0} (α0 : Type u0) where
  getNttManagerMessage : α0

/-- Daml-LF struct <decodeNttManagerMessage> -/
structure DamlLF.LFStruct.S563.{u0} (α0 : Type u0) where
  decodeNttManagerMessage : α0

/-- Daml-LF struct <encodeWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S564.{u0} (α0 : Type u0) where
  encodeWormholeTransceiverMessage : α0

/-- Daml-LF struct <getWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S565.{u0} (α0 : Type u0) where
  getWormholeTransceiverMessage : α0

/-- Daml-LF struct <decodeWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S566.{u0} (α0 : Type u0) where
  decodeWormholeTransceiverMessage : α0

/-- Daml-LF struct <NttGovernanceAction> -/
structure DamlLF.LFStruct.S567.{u0} (α0 : Type u0) where
  NttGovernanceAction : α0

/-- Daml-LF struct <AcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S568.{u0} (α0 : Type u0) where
  AcceptAdminToGovernance : α0

/-- Daml-LF struct <RegisterBurnMintManager> -/
structure DamlLF.LFStruct.S569.{u0} (α0 : Type u0) where
  RegisterBurnMintManager : α0

/-- Daml-LF struct <RotateToCanonicalFactory> -/
structure DamlLF.LFStruct.S570.{u0} (α0 : Type u0) where
  RotateToCanonicalFactory : α0

/-- Daml-LF struct <SetPeerByGovernance> -/
structure DamlLF.LFStruct.S571.{u0} (α0 : Type u0) where
  SetPeerByGovernance : α0

/-- Daml-LF struct <SetPausedByGovernance> -/
structure DamlLF.LFStruct.S572.{u0} (α0 : Type u0) where
  SetPausedByGovernance : α0

/-- Daml-LF struct <ProposeAdminTransferByGovernance> -/
structure DamlLF.LFStruct.S573.{u0} (α0 : Type u0) where
  ProposeAdminTransferByGovernance : α0

/-- Daml-LF struct <_1, _10, _11, _12, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S574.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) where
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

/-- Daml-LF struct <chain> -/
structure DamlLF.LFStruct.S575.{u0} (α0 : Type u0) where
  chain : α0

/-- Daml-LF struct <$$sel$u003achain$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S576.{u0} (α0 : Type u0) where
  «$$sel$u003achain$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <peerTransceiverAddress> -/
structure DamlLF.LFStruct.S577.{u0} (α0 : Type u0) where
  peerTransceiverAddress : α0

/-- Daml-LF struct <$$sel$u003apeerTransceiverAddress$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S578.{u0} (α0 : Type u0) where
  «$$sel$u003apeerTransceiverAddress$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <registrationBinding> -/
structure DamlLF.LFStruct.S579.{u0} (α0 : Type u0) where
  registrationBinding : α0

/-- Daml-LF struct <$$sel$u003aregistrationBinding$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S580.{u0} (α0 : Type u0) where
  «$$sel$u003aregistrationBinding$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003atokenDecimals$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S581.{u0} (α0 : Type u0) where
  «$$sel$u003atokenDecimals$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003aconfigEpoch$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S582.{u0} (α0 : Type u0) where
  «$$sel$u003aconfigEpoch$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003ainitialAdmin$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S583.{u0} (α0 : Type u0) where
  «$$sel$u003ainitialAdmin$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003amanagerAddress$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S584.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerAddress$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003anewAdmin$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S585.{u0} (α0 : Type u0) where
  «$$sel$u003anewAdmin$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003anewPaused$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S586.{u0} (α0 : Type u0) where
  «$$sel$u003anewPaused$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <$$sel$u003apeerChain$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S587.{u0} (α0 : Type u0) where
  «$$sel$u003apeerChain$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <peerDecimals> -/
structure DamlLF.LFStruct.S588.{u0} (α0 : Type u0) where
  peerDecimals : α0

/-- Daml-LF struct <$$sel$u003apeerDecimals$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S589.{u0} (α0 : Type u0) where
  «$$sel$u003apeerDecimals$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <peerManagerAddress> -/
structure DamlLF.LFStruct.S590.{u0} (α0 : Type u0) where
  peerManagerAddress : α0

/-- Daml-LF struct <$$sel$u003apeerManagerAddress$u003aAcceptAdminToGovernance> -/
structure DamlLF.LFStruct.S591.{u0} (α0 : Type u0) where
  «$$sel$u003apeerManagerAddress$u003aAcceptAdminToGovernance» : α0

/-- Daml-LF struct <nttGovernanceModule> -/
structure DamlLF.LFStruct.S592.{u0} (α0 : Type u0) where
  nttGovernanceModule : α0

/-- Daml-LF struct <nttGovernanceAcceptAdminAction> -/
structure DamlLF.LFStruct.S593.{u0} (α0 : Type u0) where
  nttGovernanceAcceptAdminAction : α0

/-- Daml-LF struct <nttGovernanceRegisterBurnMintManagerAction> -/
structure DamlLF.LFStruct.S594.{u0} (α0 : Type u0) where
  nttGovernanceRegisterBurnMintManagerAction : α0

/-- Daml-LF struct <nttGovernanceRotateToCanonicalFactoryAction> -/
structure DamlLF.LFStruct.S595.{u0} (α0 : Type u0) where
  nttGovernanceRotateToCanonicalFactoryAction : α0

/-- Daml-LF struct <nttGovernanceSetPeerAction> -/
structure DamlLF.LFStruct.S596.{u0} (α0 : Type u0) where
  nttGovernanceSetPeerAction : α0

/-- Daml-LF struct <nttGovernanceSetPausedAction> -/
structure DamlLF.LFStruct.S597.{u0} (α0 : Type u0) where
  nttGovernanceSetPausedAction : α0

/-- Daml-LF struct <nttGovernanceProposeAdminTransferAction> -/
structure DamlLF.LFStruct.S598.{u0} (α0 : Type u0) where
  nttGovernanceProposeAdminTransferAction : α0

/-- Daml-LF struct <minGovernancePartyIdBytes> -/
structure DamlLF.LFStruct.S599.{u0} (α0 : Type u0) where
  minGovernancePartyIdBytes : α0

/-- Daml-LF struct <maxGovernancePartyIdBytes> -/
structure DamlLF.LFStruct.S600.{u0} (α0 : Type u0) where
  maxGovernancePartyIdBytes : α0

/-- Daml-LF struct <registrationInitialAdminToWire> -/
structure DamlLF.LFStruct.S601.{u0} (α0 : Type u0) where
  registrationInitialAdminToWire : α0

/-- Daml-LF struct <RegistrationInitialAdmin> -/
structure DamlLF.LFStruct.S602.{u0} (α0 : Type u0) where
  RegistrationInitialAdmin : α0

/-- Daml-LF struct <RegisteringAdminIsInitialAdmin> -/
structure DamlLF.LFStruct.S603.{u0} (α0 : Type u0) where
  RegisteringAdminIsInitialAdmin : α0

/-- Daml-LF struct <GuardianGovernanceIsInitialAdmin> -/
structure DamlLF.LFStruct.S604.{u0} (α0 : Type u0) where
  GuardianGovernanceIsInitialAdmin : α0

/-- Daml-LF struct <encodeNttGovernance> -/
structure DamlLF.LFStruct.S605.{u0} (α0 : Type u0) where
  encodeNttGovernance : α0

/-- Daml-LF struct <nttGovernancePacketBytes> -/
structure DamlLF.LFStruct.S606.{u0} (α0 : Type u0) where
  nttGovernancePacketBytes : α0

/-- Daml-LF struct <getNttGovernance> -/
structure DamlLF.LFStruct.S607.{u0} (α0 : Type u0) where
  getNttGovernance : α0

/-- Daml-LF struct <parseAsciiPartyId> -/
structure DamlLF.LFStruct.S608.{u0} (α0 : Type u0) where
  parseAsciiPartyId : α0

/-- Daml-LF struct <parseNttGovernance> -/
structure DamlLF.LFStruct.S609.{u0} (α0 : Type u0) where
  parseNttGovernance : α0

/-- Daml-LF struct <wormholePeerRegistrationPrefix> -/
structure DamlLF.LFStruct.S610.{u0} (α0 : Type u0) where
  wormholePeerRegistrationPrefix : α0

/-- Daml-LF struct <wormholeTransceiverInitPrefix> -/
structure DamlLF.LFStruct.S611.{u0} (α0 : Type u0) where
  wormholeTransceiverInitPrefix : α0

/-- Daml-LF struct <encodeTransceiverRegistration> -/
structure DamlLF.LFStruct.S612.{u0} (α0 : Type u0) where
  encodeTransceiverRegistration : α0

/-- Daml-LF struct <getTransceiverRegistration> -/
structure DamlLF.LFStruct.S613.{u0} (α0 : Type u0) where
  getTransceiverRegistration : α0

/-- Daml-LF struct <decodeTransceiverRegistration> -/
structure DamlLF.LFStruct.S614.{u0} (α0 : Type u0) where
  decodeTransceiverRegistration : α0

/-- Daml-LF struct <WormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S615.{u0} (α0 : Type u0) where
  WormholeTransceiverMessage : α0

/-- Daml-LF struct <managerPayload> -/
structure DamlLF.LFStruct.S616.{u0} (α0 : Type u0) where
  managerPayload : α0

/-- Daml-LF struct <$$sel$u003amanagerPayload$u003aWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S617.{u0} (α0 : Type u0) where
  «$$sel$u003amanagerPayload$u003aWormholeTransceiverMessage» : α0

/-- Daml-LF struct <recipientManager> -/
structure DamlLF.LFStruct.S618.{u0} (α0 : Type u0) where
  recipientManager : α0

/-- Daml-LF struct <$$sel$u003arecipientManager$u003aWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S619.{u0} (α0 : Type u0) where
  «$$sel$u003arecipientManager$u003aWormholeTransceiverMessage» : α0

/-- Daml-LF struct <sourceManager> -/
structure DamlLF.LFStruct.S620.{u0} (α0 : Type u0) where
  sourceManager : α0

/-- Daml-LF struct <$$sel$u003asourceManager$u003aWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S621.{u0} (α0 : Type u0) where
  «$$sel$u003asourceManager$u003aWormholeTransceiverMessage» : α0

/-- Daml-LF struct <transceiverPayload> -/
structure DamlLF.LFStruct.S622.{u0} (α0 : Type u0) where
  transceiverPayload : α0

/-- Daml-LF struct <$$sel$u003atransceiverPayload$u003aWormholeTransceiverMessage> -/
structure DamlLF.LFStruct.S623.{u0} (α0 : Type u0) where
  «$$sel$u003atransceiverPayload$u003aWormholeTransceiverMessage» : α0

/-- Daml-LF struct <encodeTransceiverInit> -/
structure DamlLF.LFStruct.S624.{u0} (α0 : Type u0) where
  encodeTransceiverInit : α0

/-- Daml-LF struct <getTransceiverInit> -/
structure DamlLF.LFStruct.S625.{u0} (α0 : Type u0) where
  getTransceiverInit : α0

/-- Daml-LF struct <decodeTransceiverInit> -/
structure DamlLF.LFStruct.S626.{u0} (α0 : Type u0) where
  decodeTransceiverInit : α0

/-- Daml-LF struct <nttTokenAddressTag> -/
structure DamlLF.LFStruct.S627.{u0} (α0 : Type u0) where
  nttTokenAddressTag : α0

/-- Daml-LF struct <nttTokenAddressFromText> -/
structure DamlLF.LFStruct.S628.{u0} (α0 : Type u0) where
  nttTokenAddressFromText : α0

/-- Daml-LF struct <nttTokenAddressFor> -/
structure DamlLF.LFStruct.S629.{u0} (α0 : Type u0) where
  nttTokenAddressFor : α0

/-- Daml-LF struct <NttManagerMessage> -/
structure DamlLF.LFStruct.S630.{u0} (α0 : Type u0) where
  NttManagerMessage : α0

/-- Daml-LF struct <id> -/
structure DamlLF.LFStruct.S631.{u0} (α0 : Type u0) where
  id : α0

/-- Daml-LF struct <$$sel$u003aid$u003aNttManagerMessage> -/
structure DamlLF.LFStruct.S632.{u0} (α0 : Type u0) where
  «$$sel$u003aid$u003aNttManagerMessage» : α0

/-- Daml-LF struct <payload> -/
structure DamlLF.LFStruct.S633.{u0} (α0 : Type u0) where
  payload : α0

/-- Daml-LF struct <$$sel$u003apayload$u003aNttManagerMessage> -/
structure DamlLF.LFStruct.S634.{u0} (α0 : Type u0) where
  «$$sel$u003apayload$u003aNttManagerMessage» : α0

/-- Daml-LF struct <$$sel$u003asender$u003aNttManagerMessage> -/
structure DamlLF.LFStruct.S635.{u0} (α0 : Type u0) where
  «$$sel$u003asender$u003aNttManagerMessage» : α0

/-- Daml-LF struct <NativeTokenTransfer> -/
structure DamlLF.LFStruct.S636.{u0} (α0 : Type u0) where
  NativeTokenTransfer : α0

/-- Daml-LF struct <additionalPayload> -/
structure DamlLF.LFStruct.S637.{u0} (α0 : Type u0) where
  additionalPayload : α0

/-- Daml-LF struct <$$sel$u003aadditionalPayload$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S638.{u0} (α0 : Type u0) where
  «$$sel$u003aadditionalPayload$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <$$sel$u003aamount$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S639.{u0} (α0 : Type u0) where
  «$$sel$u003aamount$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <$$sel$u003adecimals$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S640.{u0} (α0 : Type u0) where
  «$$sel$u003adecimals$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <$$sel$u003arecipientAddress$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S641.{u0} (α0 : Type u0) where
  «$$sel$u003arecipientAddress$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <$$sel$u003arecipientChain$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S642.{u0} (α0 : Type u0) where
  «$$sel$u003arecipientChain$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <sourceToken> -/
structure DamlLF.LFStruct.S643.{u0} (α0 : Type u0) where
  sourceToken : α0

/-- Daml-LF struct <$$sel$u003asourceToken$u003aNativeTokenTransfer> -/
structure DamlLF.LFStruct.S644.{u0} (α0 : Type u0) where
  «$$sel$u003asourceToken$u003aNativeTokenTransfer» : α0

/-- Daml-LF struct <encodeLengthPrefixed> -/
structure DamlLF.LFStruct.S645.{u0} (α0 : Type u0) where
  encodeLengthPrefixed : α0

/-- Daml-LF struct <nativeTokenTransferPrefix> -/
structure DamlLF.LFStruct.S646.{u0} (α0 : Type u0) where
  nativeTokenTransferPrefix : α0

/-- Daml-LF struct <wormholeTransceiverPrefix> -/
structure DamlLF.LFStruct.S647.{u0} (α0 : Type u0) where
  wormholeTransceiverPrefix : α0

/-- Daml-LF struct <_1, _10, _11, _2, _3, _4, _5, _6, _7, _8, _9> -/
structure DamlLF.LFStruct.S648.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) where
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

/-- Daml-LF struct <_additionalPayload> -/
structure DamlLF.LFStruct.S649.{u0} (α0 : Type u0) where
  _additionalPayload : α0

/-- Daml-LF struct <_chain> -/
structure DamlLF.LFStruct.S650.{u0} (α0 : Type u0) where
  _chain : α0

/-- Daml-LF struct <_id> -/
structure DamlLF.LFStruct.S651.{u0} (α0 : Type u0) where
  _id : α0

/-- Daml-LF struct <_managerPayload> -/
structure DamlLF.LFStruct.S652.{u0} (α0 : Type u0) where
  _managerPayload : α0

/-- Daml-LF struct <_nttManagerAddress> -/
structure DamlLF.LFStruct.S653.{u0} (α0 : Type u0) where
  _nttManagerAddress : α0

/-- Daml-LF struct <_nttManagerMode> -/
structure DamlLF.LFStruct.S654.{u0} (α0 : Type u0) where
  _nttManagerMode : α0

/-- Daml-LF struct <_payload> -/
structure DamlLF.LFStruct.S655.{u0} (α0 : Type u0) where
  _payload : α0

/-- Daml-LF struct <_peerAddress> -/
structure DamlLF.LFStruct.S656.{u0} (α0 : Type u0) where
  _peerAddress : α0

/-- Daml-LF struct <_peerChain> -/
structure DamlLF.LFStruct.S657.{u0} (α0 : Type u0) where
  _peerChain : α0

/-- Daml-LF struct <_peerDecimals> -/
structure DamlLF.LFStruct.S658.{u0} (α0 : Type u0) where
  _peerDecimals : α0

/-- Daml-LF struct <_peerManagerAddress> -/
structure DamlLF.LFStruct.S659.{u0} (α0 : Type u0) where
  _peerManagerAddress : α0

/-- Daml-LF struct <_peerTransceiverAddress> -/
structure DamlLF.LFStruct.S660.{u0} (α0 : Type u0) where
  _peerTransceiverAddress : α0

/-- Daml-LF struct <_recipientManager> -/
structure DamlLF.LFStruct.S661.{u0} (α0 : Type u0) where
  _recipientManager : α0

/-- Daml-LF struct <_registrationBinding> -/
structure DamlLF.LFStruct.S662.{u0} (α0 : Type u0) where
  _registrationBinding : α0

/-- Daml-LF struct <_sourceManager> -/
structure DamlLF.LFStruct.S663.{u0} (α0 : Type u0) where
  _sourceManager : α0

/-- Daml-LF struct <_sourceToken> -/
structure DamlLF.LFStruct.S664.{u0} (α0 : Type u0) where
  _sourceToken : α0

/-- Daml-LF struct <_transceiverPayload> -/
structure DamlLF.LFStruct.S665.{u0} (α0 : Type u0) where
  _transceiverPayload : α0

/-- Daml-LF struct <m_elem, m_fold, m_foldMap, m_foldl, m_foldl1, m_foldr, m_foldr1, m_length, m_maximum, m_minimum, m_null, m_product, m_sum, m_toList> -/
structure DamlLF.LFStruct.S666.{u0, u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) (α6 : Type u6) (α7 : Type u7) (α8 : Type u8) (α9 : Type u9) (α10 : Type u10) (α11 : Type u11) (α12 : Type u12) (α13 : Type u13) where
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

/-- Daml-LF struct <m_$u002a$u003e, m_$u003c$u002a, m_$u003c$u002a$u003e, m_liftA2, m_pure, s_1> -/
structure DamlLF.LFStruct.S667.{u0, u1, u2, u3, u4, u5} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) (α3 : Type u3) (α4 : Type u4) (α5 : Type u5) where
  «m_$u002a$u003e» : α0
  «m_$u003c$u002a» : α1
  «m_$u003c$u002a$u003e» : α2
  m_liftA2 : α3
  m_pure : α4
  s_1 : α5

/-- Daml-LF struct <m_assertFail, s_1> -/
structure DamlLF.LFStruct.S668.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_assertFail : α0
  s_1 : α1

/-- Daml-LF struct <m_$u003e$u003e$u003d, s_1> -/
structure DamlLF.LFStruct.S669.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u003e$u003e$u003d» : α0
  s_1 : α1

/-- Daml-LF struct <m__view> -/
structure DamlLF.LFStruct.S670.{u0} (α0 : Type u0) where
  m__view : α0

/-- Daml-LF struct <m_fetch> -/
structure DamlLF.LFStruct.S671.{u0} (α0 : Type u0) where
  m_fetch : α0

/-- Daml-LF struct <m_fromInterface, m_unsafeFromInterface> -/
structure DamlLF.LFStruct.S672.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_fromInterface : α0
  m_unsafeFromInterface : α1

/-- Daml-LF struct <m_$u003c$$, m_fmap> -/
structure DamlLF.LFStruct.S673.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u003c$$» : α0
  m_fmap : α1

/-- Daml-LF struct <m_numericOne, m_numericScale, m_privateUnit> -/
structure DamlLF.LFStruct.S674.{u0, u1, u2} (α0 : Type u0) (α1 : Type u1) (α2 : Type u2) where
  m_numericOne : α0
  m_numericScale : α1
  m_privateUnit : α2

/-- Daml-LF struct <m_toParties> -/
structure DamlLF.LFStruct.S675.{u0} (α0 : Type u0) where
  m_toParties : α0

/-- Daml-LF struct <m_create> -/
structure DamlLF.LFStruct.S676.{u0} (α0 : Type u0) where
  m_create : α0

/-- Daml-LF struct <m_exercise> -/
structure DamlLF.LFStruct.S677.{u0} (α0 : Type u0) where
  m_exercise : α0

/-- Daml-LF struct <m_signatory> -/
structure DamlLF.LFStruct.S678.{u0} (α0 : Type u0) where
  m_signatory : α0

/-- Daml-LF struct <m_$u002f, s_1> -/
structure DamlLF.LFStruct.S679.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  «m_$u002f» : α0
  s_1 : α1

/-- Daml-LF struct <m__toInterface> -/
structure DamlLF.LFStruct.S680.{u0} (α0 : Type u0) where
  m__toInterface : α0

/-- Daml-LF struct <m_ip> -/
structure DamlLF.LFStruct.S681.{u0} (α0 : Type u0) where
  m_ip : α0

/-- Daml-LF struct <s_1> -/
structure DamlLF.LFStruct.S682.{u0} (α0 : Type u0) where
  s_1 : α0

/-- Daml-LF struct <m_getField> -/
structure DamlLF.LFStruct.S683.{u0} (α0 : Type u0) where
  m_getField : α0

/-- Daml-LF struct <m_setField> -/
structure DamlLF.LFStruct.S684.{u0} (α0 : Type u0) where
  m_setField : α0

/-- Daml-LF struct <m_archive> -/
structure DamlLF.LFStruct.S685.{u0} (α0 : Type u0) where
  m_archive : α0

/-- Daml-LF struct <m_ensure> -/
structure DamlLF.LFStruct.S686.{u0} (α0 : Type u0) where
  m_ensure : α0

/-- Daml-LF struct <m__fromAnyChoice> -/
structure DamlLF.LFStruct.S687.{u0} (α0 : Type u0) where
  m__fromAnyChoice : α0

/-- Daml-LF struct <m__fromAnyTemplate> -/
structure DamlLF.LFStruct.S688.{u0} (α0 : Type u0) where
  m__fromAnyTemplate : α0

/-- Daml-LF struct <m__isInterfaceType> -/
structure DamlLF.LFStruct.S689.{u0} (α0 : Type u0) where
  m__isInterfaceType : α0

/-- Daml-LF struct <m_observer> -/
structure DamlLF.LFStruct.S690.{u0} (α0 : Type u0) where
  m_observer : α0

/-- Daml-LF struct <m__templateTypeRep> -/
structure DamlLF.LFStruct.S691.{u0} (α0 : Type u0) where
  m__templateTypeRep : α0

/-- Daml-LF struct <m__toAnyChoice> -/
structure DamlLF.LFStruct.S692.{u0} (α0 : Type u0) where
  m__toAnyChoice : α0

/-- Daml-LF struct <m__toAnyTemplate> -/
structure DamlLF.LFStruct.S693.{u0} (α0 : Type u0) where
  m__toAnyTemplate : α0

/-- Daml-LF struct <m_fail, s_1> -/
structure DamlLF.LFStruct.S694.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_fail : α0
  s_1 : α1

/-- Daml-LF struct <m_abort, s_1> -/
structure DamlLF.LFStruct.S695.{u0, u1} (α0 : Type u0) (α1 : Type u1) where
  m_abort : α0
  s_1 : α1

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
  (DamlLF.LFStruct.S666 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((t a) → DamlLF.M Bool))))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Monoid m) → DamlLF.M ((t m) → DamlLF.M m)))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Monoid m) → DamlLF.M ((a → DamlLF.M m) → DamlLF.M ((t a) → DamlLF.M m)))))) (Unit → DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((b → DamlLF.M (a → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Int))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Bool))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Num.Multiplicative a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_c83d3218.GHC.Num.Additive a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M (List a)))))

/-- Daml-LF synonym GHC.Classes:Eq -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Eq (a : Type) :=
  (DamlLF.LFStruct.S4 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))))

/-- Daml-LF synonym GHC.Classes:Ord -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Ord (a : Type) :=
  (DamlLF.LFStruct.S3 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M LF_daml_prim_GHC_Types_1_0_0_e7e0adfa.GHC.Types.Ordering))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Eq a)))

/-- Daml-LF synonym GHC.Num:Additive -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Num.Additive (a : Type) :=
  (DamlLF.LFStruct.S6 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M a) (Unit → DamlLF.M (a → DamlLF.M a)))

/-- Daml-LF synonym GHC.Num:Multiplicative -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Num.Multiplicative (a : Type) :=
  (DamlLF.LFStruct.S5 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (a → DamlLF.M (Int → DamlLF.M a))) (Unit → DamlLF.M a))

/-- Daml-LF synonym DA.Internal.Prelude:Semigroup -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Semigroup (a : Type) :=
  (DamlLF.LFStruct.S2 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))))

/-- Daml-LF synonym DA.Internal.Prelude:Monoid -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Monoid (a : Type) :=
  (DamlLF.LFStruct.S1 (Unit → DamlLF.M ((List a) → DamlLF.M a)) (Unit → DamlLF.M a) (Unit → DamlLF.M (LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Semigroup a)))

/-- Daml-LF synonym DA.Foldable:Foldable -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Foldable.Foldable (t : (Type → Type)) :=
  (DamlLF.LFStruct.S666 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Eq a) → DamlLF.M (a → DamlLF.M ((t a) → DamlLF.M Bool))))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M ((LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Monoid m) → DamlLF.M ((t m) → DamlLF.M m)))) (Unit → DamlLF.M (∀ (m : Type) [DamlLF.DamlType m], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Monoid m) → DamlLF.M ((a → DamlLF.M m) → DamlLF.M ((t a) → DamlLF.M m)))))) (Unit → DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((b → DamlLF.M (a → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M (b → DamlLF.M b)) → DamlLF.M (b → DamlLF.M ((t a) → DamlLF.M b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((a → DamlLF.M (a → DamlLF.M a)) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Int))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_7adf5568.GHC.Classes.Ord a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M Bool))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_7adf5568.GHC.Num.Multiplicative a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((LF_daml_prim_0_0_0_7adf5568.GHC.Num.Additive a) → DamlLF.M ((t a) → DamlLF.M a)))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M ((t a) → DamlLF.M (List a)))))

/-- Daml-LF synonym GHC.Base:Functor -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor (f : (Type → Type)) :=
  (DamlLF.LFStruct.S673 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b)))))))

/-- Daml-LF synonym DA.Internal.Prelude:Applicative -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative (f : (Type → Type)) :=
  (DamlLF.LFStruct.S667 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f (a → DamlLF.M b)) → DamlLF.M ((f a) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c)))))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (f a)))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Base.Functor f)))

/-- Daml-LF synonym DA.Internal.Prelude:Action -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action (m : (Type → Type)) :=
  (DamlLF.LFStruct.S669 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((m a) → DamlLF.M ((a → DamlLF.M (m b)) → DamlLF.M (m b)))))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Applicative m)))

/-- Daml-LF synonym DA.Internal.Assert:CanAssert -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Assert.CanAssert (m : (Type → Type)) :=
  (DamlLF.LFStruct.S668 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (m t)))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action m)))

/-- Daml-LF synonym GHC.Base:Functor -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Base.Functor (f : (Type → Type)) :=
  (DamlLF.LFStruct.S673 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (a → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((a → DamlLF.M b) → DamlLF.M ((f a) → DamlLF.M (f b)))))))

/-- Daml-LF synonym DA.Internal.Prelude:Applicative -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Applicative (f : (Type → Type)) :=
  (DamlLF.LFStruct.S667 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f a)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((f (a → DamlLF.M b)) → DamlLF.M ((f a) → DamlLF.M (f b)))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M (∀ (c : Type) [DamlLF.DamlType c], DamlLF.M ((a → DamlLF.M (b → DamlLF.M c)) → DamlLF.M ((f a) → DamlLF.M ((f b) → DamlLF.M (f c)))))))) (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (a → DamlLF.M (f a)))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_7adf5568.GHC.Base.Functor f)))

/-- Daml-LF synonym DA.Internal.Prelude:Action -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Action (m : (Type → Type)) :=
  (DamlLF.LFStruct.S669 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (∀ (b : Type) [DamlLF.DamlType b], DamlLF.M ((m a) → DamlLF.M ((a → DamlLF.M (m b)) → DamlLF.M (m b)))))) (Unit → DamlLF.M (LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Applicative m)))

/-- Daml-LF synonym DA.Internal.Assert:CanAssert -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Assert.CanAssert (m : (Type → Type)) :=
  (DamlLF.LFStruct.S668 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (String → DamlLF.M (m t)))) (Unit → DamlLF.M (LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Prelude.Action m)))

/-- Daml-LF synonym DA.Internal.Desugar:HasIsInterfaceType -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Desugar.HasIsInterfaceType (t : Type) :=
  (DamlLF.LFStruct.S689 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M Bool))))

/-- Daml-LF variant DA.Internal.Erased:Erased -/
inductive LF_daml_prim_DA_Internal_Erased_1_0_0_0e4a572a.DA.Internal.Erased.Erased : Type where


/-- Daml-LF synonym DA.Internal.Exception:HasFromAnyException -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasFromAnyException (e : Type) :=
  (DamlLF.LFStruct.S11 (Unit → DamlLF.M (DamlLF.AnyException → DamlLF.M (Option e))))

/-- Daml-LF synonym DA.Internal.Exception:HasFromAnyException -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Exception.HasFromAnyException (e : Type) :=
  (DamlLF.LFStruct.S11 (Unit → DamlLF.M (DamlLF.AnyException → DamlLF.M (Option e))))

/-- Daml-LF synonym DA.Internal.Exception:HasMessage -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasMessage (e : Type) :=
  (DamlLF.LFStruct.S9 (Unit → DamlLF.M (e → DamlLF.M String)))

/-- Daml-LF synonym DA.Internal.Exception:HasMessage -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Exception.HasMessage (e : Type) :=
  (DamlLF.LFStruct.S9 (Unit → DamlLF.M (e → DamlLF.M String)))

/-- Daml-LF synonym DA.Internal.Exception:HasThrow -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasThrow (e : Type) :=
  (DamlLF.LFStruct.S8 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (e → DamlLF.M t))))

/-- Daml-LF synonym DA.Internal.Exception:HasThrow -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Exception.HasThrow (e : Type) :=
  (DamlLF.LFStruct.S8 (Unit → DamlLF.M (∀ (t : Type) [DamlLF.DamlType t], DamlLF.M (e → DamlLF.M t))))

/-- Daml-LF synonym DA.Internal.Exception:HasToAnyException -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Exception.HasToAnyException (e : Type) :=
  (DamlLF.LFStruct.S10 (Unit → DamlLF.M (e → DamlLF.M DamlLF.AnyException)))

/-- Daml-LF synonym DA.Internal.Exception:HasToAnyException -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Exception.HasToAnyException (e : Type) :=
  (DamlLF.LFStruct.S10 (Unit → DamlLF.M (e → DamlLF.M DamlLF.AnyException)))

/-- Daml-LF synonym DA.Internal.Interface:HasFromInterface -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasFromInterface (t : Type) (i : Type) :=
  (DamlLF.LFStruct.S672 (Unit → DamlLF.M (i → DamlLF.M (Option t))) (Unit → DamlLF.M ((DamlLF.ContractId i) → DamlLF.M (i → DamlLF.M t))))

/-- Daml-LF synonym DA.Internal.Interface:HasFromInterface -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Interface.HasFromInterface (t : Type) (i : Type) :=
  (DamlLF.LFStruct.S672 (Unit → DamlLF.M (i → DamlLF.M (Option t))) (Unit → DamlLF.M ((DamlLF.ContractId i) → DamlLF.M (i → DamlLF.M t))))

/-- Daml-LF synonym DA.Internal.Interface:HasInterfaceView -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Interface.HasInterfaceView (i : Type) (v : Type) :=
  (DamlLF.LFStruct.S670 (Unit → DamlLF.M (i → DamlLF.M v)))

/-- Daml-LF synonym DA.Internal.Interface:HasInterfaceView -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasInterfaceView (i : Type) (v : Type) :=
  (DamlLF.LFStruct.S670 (Unit → DamlLF.M (i → DamlLF.M v)))

/-- Daml-LF synonym DA.Internal.Interface:HasToInterface -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Interface.HasToInterface (t : Type) (i : Type) :=
  (DamlLF.LFStruct.S680 (Unit → DamlLF.M (t → DamlLF.M i)))

/-- Daml-LF synonym DA.Internal.Interface:HasToInterface -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Interface.HasToInterface (t : Type) (i : Type) :=
  (DamlLF.LFStruct.S680 (Unit → DamlLF.M (t → DamlLF.M i)))

/-- Daml-LF synonym DA.Internal.LF:CanAbort -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.LF.CanAbort (m : (Type → Type)) :=
  (DamlLF.LFStruct.S695 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (String → DamlLF.M (m a)))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action m)))

/-- Daml-LF synonym DA.Internal.Prelude:ActionFail -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.ActionFail (m : (Type → Type)) :=
  (DamlLF.LFStruct.S694 (Unit → DamlLF.M (∀ (a : Type) [DamlLF.DamlType a], DamlLF.M (String → DamlLF.M (m a)))) (Unit → DamlLF.M (LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Prelude.Action m)))

/-- Daml-LF synonym DA.Internal.Prelude:Semigroup -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Prelude.Semigroup (a : Type) :=
  (DamlLF.LFStruct.S2 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))))

/-- Daml-LF synonym DA.Internal.Prelude:Monoid -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Prelude.Monoid (a : Type) :=
  (DamlLF.LFStruct.S1 (Unit → DamlLF.M ((List a) → DamlLF.M a)) (Unit → DamlLF.M a) (Unit → DamlLF.M (LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Prelude.Semigroup a)))

/-- Daml-LF variant DA.Internal.PromotedText:PromotedText -/
inductive LF_daml_prim_DA_Internal_PromotedText_1_0_0_ab068e2f.DA.Internal.PromotedText.PromotedText (t : Type) : Type where


/-- Daml-LF synonym DA.Internal.Record:GetField -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.GetField (x : Type) (r : Type) (a : Type) :=
  (DamlLF.LFStruct.S683 (Unit → DamlLF.M (r → DamlLF.M a)))

/-- Daml-LF synonym DA.Internal.Record:SetField -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Record.SetField (x : Type) (r : Type) (a : Type) :=
  (DamlLF.LFStruct.S684 (Unit → DamlLF.M (a → DamlLF.M (r → DamlLF.M r))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasArchive -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasArchive (t : Type) :=
  (DamlLF.LFStruct.S685 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update Unit))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasCreate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasCreate (t : Type) :=
  (DamlLF.LFStruct.S676 (Unit → DamlLF.M (t → DamlLF.M (DamlLF.Update (DamlLF.ContractId t)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasEnsure -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasEnsure (t : Type) :=
  (DamlLF.LFStruct.S686 (Unit → DamlLF.M (t → DamlLF.M Bool)))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasExercise -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasExercise (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S677 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (c → DamlLF.M (DamlLF.Update r)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFetch -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFetch (t : Type) :=
  (DamlLF.LFStruct.S671 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFetch -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasFetch (t : Type) :=
  (DamlLF.LFStruct.S671 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFetch -/
abbrev LF_daml_stdlib_3_5_1_8802222d.DA.Internal.Template.Functions.HasFetch (t : Type) :=
  (DamlLF.LFStruct.S671 (Unit → DamlLF.M ((DamlLF.ContractId t) → DamlLF.M (DamlLF.Update t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFromAnyChoice -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyChoice (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S687 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option c))))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasFromAnyTemplate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasFromAnyTemplate (t : Type) :=
  (DamlLF.LFStruct.S688 (Unit → DamlLF.M (DamlLF.AnyValue → DamlLF.M (Option t))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasObserver -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasObserver (t : Type) :=
  (DamlLF.LFStruct.S690 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasSignatory -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasSignatory (t : Type) :=
  (DamlLF.LFStruct.S678 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasSignatory -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.HasSignatory (t : Type) :=
  (DamlLF.LFStruct.S678 (Unit → DamlLF.M (t → DamlLF.M (List DamlLF.Party))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasTemplateTypeRep -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasTemplateTypeRep (t : Type) :=
  (DamlLF.LFStruct.S691 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M DamlLF.TypeRep))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasToAnyChoice -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyChoice (t : Type) (c : Type) (r : Type) :=
  (DamlLF.LFStruct.S692 (Unit → DamlLF.M (∀ (proxy : (Type → Type)) («proxy$instance» : ∀ (x0 : Type) [DamlLF.DamlType x0], DamlLF.DamlType (proxy x0)), DamlLF.M ((proxy t) → DamlLF.M (c → DamlLF.M DamlLF.AnyValue)))))

/-- Daml-LF synonym DA.Internal.Template.Functions:HasToAnyTemplate -/
abbrev LF_daml_stdlib_3_7_3_dcdd7130.DA.Internal.Template.Functions.HasToAnyTemplate (t : Type) :=
  (DamlLF.LFStruct.S693 (Unit → DamlLF.M (t → DamlLF.M DamlLF.AnyValue)))

/-- Daml-LF synonym DA.Internal.Template.Functions:IsParties -/
abbrev LF_daml_stdlib_3_3_0_20250502_13767_0_9d1a644e.DA.Internal.Template.Functions.IsParties (a : Type) :=
  (DamlLF.LFStruct.S675 (Unit → DamlLF.M (a → DamlLF.M (List DamlLF.Party))))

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


/-- Daml-LF record DA.Types:Tuple5 -/
structure LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5 (t1 : Type) (t2 : Type) (t3 : Type) (t4 : Type) (t5 : Type) where
  mk ::
  _1 : t1
  _2 : t2
  _3 : t3
  _4 : t4
  _5 : t5


/-- Daml-LF synonym GHC.Classes:Eq -/
abbrev LF_daml_prim_0_0_0_54f85ebf.GHC.Classes.Eq (a : Type) :=
  (DamlLF.LFStruct.S4 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))) (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M Bool))))

/-- Daml-LF synonym GHC.Classes:IP -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.IP (x : Type) (a : Type) :=
  (DamlLF.LFStruct.S681 (Unit → DamlLF.M a))

/-- Daml-LF synonym GHC.Classes:IP -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Classes.IP (x : Type) (a : Type) :=
  (DamlLF.LFStruct.S681 (Unit → DamlLF.M a))

/-- Daml-LF synonym GHC.Classes:NumericScale -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Classes.NumericScale (n : Nat) :=
  (DamlLF.LFStruct.S674 (Unit → DamlLF.M (DamlLF.Numeric n)) (Unit → DamlLF.M Int) (Unit → DamlLF.M Unit))

/-- Daml-LF synonym GHC.Classes:NumericScale -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Classes.NumericScale (n : Nat) :=
  (DamlLF.LFStruct.S674 (Unit → DamlLF.M (DamlLF.Numeric n)) (Unit → DamlLF.M Int) (Unit → DamlLF.M Unit))

/-- Daml-LF synonym GHC.Num:Divisible -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Num.Divisible (a : Type) :=
  (DamlLF.LFStruct.S679 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_c83d3218.GHC.Num.Multiplicative a)))

/-- Daml-LF synonym GHC.Num:Divisible -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Num.Divisible (a : Type) :=
  (DamlLF.LFStruct.S679 (Unit → DamlLF.M (a → DamlLF.M (a → DamlLF.M a))) (Unit → DamlLF.M (LF_daml_prim_0_0_0_7adf5568.GHC.Num.Multiplicative a)))

/-- Daml-LF enum GHC.Prim:Void$u0023 -/
inductive LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» : Type where
  | «Void$u0023»


/-- Daml-LF synonym GHC.Show:Show -/
abbrev LF_daml_prim_0_0_0_c83d3218.GHC.Show.Show (a : Type) :=
  (DamlLF.LFStruct.S13 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF synonym GHC.Show:Show -/
abbrev LF_daml_prim_0_0_0_7adf5568.GHC.Show.Show (a : Type) :=
  (DamlLF.LFStruct.S13 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF synonym GHC.Show:Show -/
abbrev LF_daml_prim_0_0_0_54f85ebf.GHC.Show.Show (a : Type) :=
  (DamlLF.LFStruct.S13 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M ((List a) → DamlLF.M (String → DamlLF.M String))) (Unit → DamlLF.M (Int → DamlLF.M (a → DamlLF.M (String → DamlLF.M String)))))

/-- Daml-LF record GHC.Stack.Types:SrcLoc -/
structure LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc where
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
inductive LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.CallStack : Type where
  | EmptyCallStack (argument : Unit)
  | PushCallStack (argument : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple3 String LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.CallStack))
  | FreezeCallStack (argument : LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.CallStack)

end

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

/-- Daml-LF interface Splice.Api.Token.AllocationInstructionV1:AllocationFactory -/
abbrev LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.MetadataV1:Metadata -/
structure LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata where
  mk ::
  values : (DamlLF.TextMap String)


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationFactoryView -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView where
  mk ::
  admin : DamlLF.Party
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF interface Splice.Api.Token.MetadataV1:AnyContract -/
abbrev LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.AnyContract := DamlLF.InterfaceValue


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


/-- Daml-LF interface Splice.Api.Token.HoldingV1:Holding -/
abbrev LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding := DamlLF.InterfaceValue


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


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationFactory_Allocate -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate where
  mk ::
  expectedAdmin : DamlLF.Party
  allocation : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification
  requestedAt : DamlLF.Timestamp
  inputHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationFactory_PublicFetch -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch where
  mk ::
  expectedAdmin : DamlLF.Party
  actor : DamlLF.Party


/-- Daml-LF interface Splice.Api.Token.AllocationInstructionV1:AllocationInstruction -/
abbrev LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction := DamlLF.InterfaceValue


/-- Daml-LF interface Splice.Api.Token.AllocationV1:Allocation -/
abbrev LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Completed -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed where
  mk ::
  allocationCid : (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Pending -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending where
  mk ::
  allocationInstructionCid : (DamlLF.ContractId LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction)


/-- Daml-LF variant Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output -/
inductive LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output : Type where
  | «AllocationInstructionResult_Pending'» (argument : LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending)
  | «AllocationInstructionResult_Completed'» (argument : LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed)
  | AllocationInstructionResult_Failed (argument : Unit)


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult where
  mk ::
  output : LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output
  senderChangeCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstructionView -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView where
  mk ::
  originalInstructionCid : (Option (DamlLF.ContractId LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction))
  allocation : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification
  pendingActions : (DamlLF.GenMap DamlLF.Party String)
  requestedAt : DamlLF.Timestamp
  inputHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Update -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update where
  mk ::
  extraActors : (List DamlLF.Party)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Withdraw -/
structure LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.AllocationV1:AllocationView -/
structure LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView where
  mk ::
  allocation : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification
  holdingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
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


/-- Daml-LF interface Splice.Api.Token.BurnMintV1:BurnMintFactory -/
abbrev LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.BurnMintV1:BurnMintFactoryView -/
structure LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView where
  mk ::
  admin : DamlLF.Party
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.BurnMintV1:BurnMintOutput -/
structure LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput where
  mk ::
  owner : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  context : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext


/-- Daml-LF record Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMint -/
structure LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint where
  mk ::
  expectedAdmin : DamlLF.Party
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  inputHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  outputs : (List LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput)
  extraActors : (List DamlLF.Party)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMintResult -/
structure LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult where
  mk ::
  outputCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Splice.Api.Token.BurnMintV1:BurnMintFactory_PublicFetch -/
structure LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch where
  mk ::
  expectedAdmin : DamlLF.Party
  actor : DamlLF.Party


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


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:Transfer -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer where
  mk ::
  sender : DamlLF.Party
  receiver : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  requestedAt : DamlLF.Timestamp
  executeBefore : DamlLF.Timestamp
  inputHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF interface Splice.Api.Token.TransferInstructionV1:TransferFactory -/
abbrev LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferFactoryView -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView where
  mk ::
  admin : DamlLF.Party
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferFactory_PublicFetch -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch where
  mk ::
  expectedAdmin : DamlLF.Party
  actor : DamlLF.Party


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferFactory_Transfer -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer where
  mk ::
  expectedAdmin : DamlLF.Party
  transfer : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF interface Splice.Api.Token.TransferInstructionV1:TransferInstruction -/
abbrev LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction := DamlLF.InterfaceValue


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Completed -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed where
  mk ::
  receiverHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Pending -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending where
  mk ::
  transferInstructionCid : (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction)


/-- Daml-LF variant Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output -/
inductive LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output : Type where
  | «TransferInstructionResult_Pending'» (argument : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending)
  | «TransferInstructionResult_Completed'» (argument : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed)
  | TransferInstructionResult_Failed (argument : Unit)


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstructionResult -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult where
  mk ::
  output : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output
  senderChangeCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus.TransferPendingInternalWorkflow -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow where
  mk ::
  pendingActions : (DamlLF.GenMap DamlLF.Party String)


/-- Daml-LF variant Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus -/
inductive LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus : Type where
  | TransferPendingReceiverAcceptance (argument : Unit)
  | «TransferPendingInternalWorkflow'» (argument : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow)


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstructionView -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView where
  mk ::
  originalInstructionCid : (Option (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction))
  transfer : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer
  status : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus
  «meta» : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstruction_Accept -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstruction_Reject -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstruction_Update -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update where
  mk ::
  extraActors : (List DamlLF.Party)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Splice.Api.Token.TransferInstructionV1:TransferInstruction_Withdraw -/
structure LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw where
  mk ::
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Token.CIP0056.Coin:Coin -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin where
  mk ::
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  owner : DamlLF.Party
  amount : (DamlLF.Numeric 10)


/-- Daml-LF record Token.CIP0056.CoinAllocation:CoinAllocation -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation where
  mk ::
  allocation : LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification


/-- Daml-LF record Token.CIP0056.CoinFactory:CoinFactory -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory where
  mk ::
  admin : DamlLF.Party


/-- Daml-LF record Token.CIP0056.CoinTransfer:CoinTransferInstruction -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction where
  mk ::
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  sender : DamlLF.Party
  receiver : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  requestedAt : DamlLF.Timestamp
  executeBefore : DamlLF.Timestamp


/-- Daml-LF record Token.CIP0056.CoinTransfer:CoreTransferOutcome.CoreCompleted -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted where
  mk ::
  receiverCid : (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding)
  senderChangeCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Token.CIP0056.CoinTransfer:CoreTransferOutcome.CorePendingNeeded -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded where
  mk ::
  senderChangeCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF variant Token.CIP0056.CoinTransfer:CoreTransferOutcome -/
inductive LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome : Type where
  | «CoreCompleted'» (argument : LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted)
  | «CorePendingNeeded'» (argument : LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded)


/-- Daml-LF record Token.CIP0056.CoinTransfer:TransferPreapproval -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval where
  mk ::
  owner : DamlLF.Party
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId


/-- Daml-LF record Token.CIP0056.CoinTransfer:TransferPreapproval_Receive -/
structure LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive where
  mk ::
  receiver : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  expectedInstrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId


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
  (DamlLF.LFStruct.S14 (Unit → DamlLF.M (a → DamlLF.M String)) (Unit → DamlLF.M (String → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String a))))

/-- Daml-LF synonym Wormhole.Core.Bytes:HexEncodedBytes -/
abbrev LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedBytes (a : Type) :=
  (DamlLF.LFStruct.S682 (Unit → DamlLF.M (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexEncodedValue a)))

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


/-- Daml-LF variant Wormhole.Ntt.Get:WireAmountUint64 -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64 : Type where
  | WireAmountUint64 (argument : (DamlLF.Numeric 10))


/-- Daml-LF record Wormhole.Ntt.Amount:TrimmedAmount -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount where
  mk ::
  decimals : Int
  amount : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64


/-- Daml-LF variant Wormhole.Ntt.Bytes:NttGovernanceRootIdentity -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity : Type where
  | NttGovernanceRootIdentity (argument : String)


/-- Daml-LF variant Wormhole.Ntt.Bytes:NttManagerAddress -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress : Type where
  | NttManagerAddress (argument : String)


/-- Daml-LF variant Wormhole.Ntt.Bytes:NttMessageId -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId : Type where
  | NttMessageId (argument : String)


/-- Daml-LF variant Wormhole.Ntt.Bytes:NttRegistrationBinding -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding : Type where
  | NttRegistrationBinding (argument : String)


/-- Daml-LF enum Wormhole.Ntt.Cip56:SettledAmountCheck -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck : Type where
  | ReceiverHoldingsSumToAmount
  | SenderOutflowEqualsAmount
  | SenderOutflowAndReceiverInflowEqualAmount


/-- Daml-LF enum Wormhole.Ntt.Cip56:SettledHoldingRole -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole : Type where
  | CustodyHolding
  | SenderHolding
  | ReceiverHolding


/-- Daml-LF record Wormhole.Ntt.Cip56:SyncTransfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer where
  mk ::
  sender : DamlLF.Party
  receiver : DamlLF.Party
  amount : (DamlLF.Numeric 10)
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  guardianGovernance : DamlLF.Party


/-- Daml-LF record Wormhole.Ntt.Deposit:Deposit -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit where
  mk ::
  amount : (DamlLF.Numeric 10)
  factoryCid : (DamlLF.ContractId LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Deposit:DepositPreapproval -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval where
  mk ::
  owner : DamlLF.Party
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId


/-- Daml-LF record Wormhole.Ntt.Deposit:Revoke -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Revoke where
  mk ::


/-- Daml-LF record Wormhole.Ntt.Get:Get -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get (a : Type) where
  mk ::
  unpack : (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (Int → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a Int))))


/-- Daml-LF variant Wormhole.Ntt.Manager:NttFactory -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory : Type where
  | TransferFactoryCid (argument : (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory))
  | BurnMintFactoryCid (argument : (DamlLF.ContractId LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory))


/-- Daml-LF enum Wormhole.Ntt.Manager:NttTokenConfig -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig : Type where
  | LockUnlock
  | BurnMint


/-- Daml-LF record Wormhole.Ntt.Governance:ManagerRegistration -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration where
  mk ::
  guardianGovernance : DamlLF.Party
  nttCustody : DamlLF.Party
  managerId : Int
  admin : DamlLF.Party
  initialAdmin : DamlLF.Party
  chainId : Int
  emitterRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)
  replayRootRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  instrumentNonce : Int
  tokenConfig : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig
  tokenDecimals : Int
  factory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  consistencyLevel : Int
  emitterFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  claimFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Ntt.Governance:NttGovernance -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance where
  mk ::
  guardianGovernance : DamlLF.Party
  nttCustody : DamlLF.Party
  nextId : Int
  rootIdentity : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity


/-- Daml-LF record Wormhole.Ntt.Governance:RegisterManager -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager where
  mk ::
  admin : DamlLF.Party
  chainId : Int
  emitterRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)
  replayRootRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  instrumentNonce : Int
  tokenConfig : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig
  tokenDecimals : Int
  factory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  consistencyLevel : Int
  emitterFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  claimFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Ntt.Governance:RegisterManagerByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa where
  mk ::
  admin : DamlLF.Party
  emitterRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)
  replayRootRegistryCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)
  claimedRootsNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  instrumentNonce : Int
  factory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  consistencyLevel : Int
  emitterFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  claimFeeAllocation : (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  governanceReplayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Ledger:Credit -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit where
  mk ::
  amount : (DamlLF.Numeric 10)
  newCustodyHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Wormhole.Ntt.Ledger:Debit -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit where
  mk ::
  amount : (DamlLF.Numeric 10)
  newCustodyHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Wormhole.Ntt.Ledger:LockedLedger -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger where
  mk ::
  guardianGovernance : DamlLF.Party
  admin : DamlLF.Party
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  balance : (DamlLF.Numeric 10)
  custodyHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  lastConsolidatedAt : (Option DamlLF.Timestamp)


/-- Daml-LF record Wormhole.Ntt.Ledger:RecordConsolidation -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation where
  mk ::
  newCustodyHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  consolidatedAt : DamlLF.Timestamp


/-- Daml-LF record Wormhole.Ntt.Ledger:SetAdmin -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin where
  mk ::
  newAdmin : DamlLF.Party


/-- Daml-LF record Wormhole.Ntt.Ledger:SetCustodyHoldings -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings where
  mk ::
  newCustodyHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Wormhole.Ntt.Manager:AcceptAdminTransfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer where
  mk ::
  newAdmin : DamlLF.Party
  ledgerCid : (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))
  vettedFactory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:AcceptAdminTransferByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  ledgerCid : (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:AdoptCustodyHoldings -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings where
  mk ::
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  adoptedHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Wormhole.Ntt.Manager:ConsolidateCustody -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody where
  mk ::
  caller : DamlLF.Party
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:Mint -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  recipient : DamlLF.Party
  depositPreapprovalCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:Peer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer where
  mk ::
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  transceiverAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress
  decimals : Int


/-- Daml-LF record Wormhole.Ntt.Manager:NttManager -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager where
  mk ::
  «namespace» : String
  admin : DamlLF.Party
  guardianGovernance : DamlLF.Party
  nttCustody : DamlLF.Party
  reserveCustodian : DamlLF.Party
  chainId : Int
  managerId : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  transceiverEmitterId : Int
  instrumentId : LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId
  tokenConfig : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig
  tokenDecimals : Int
  tokenAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  peers : (DamlLF.GenMap Int LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer)
  factory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  paused : Bool
  configEpoch : Int
  pendingAdmin : (Option DamlLF.Party)


/-- Daml-LF record Wormhole.Ntt.Manager:ProposeAdminTransfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer where
  mk ::
  newAdmin : DamlLF.Party


/-- Daml-LF record Wormhole.Ntt.Manager:ProposeAdminTransferByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa


/-- Daml-LF record Wormhole.Ntt.Manager:Release -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  recipient : DamlLF.Party
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:ReplaceCustodyByDonation -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation where
  mk ::
  donor : DamlLF.Party
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  amount : (DamlLF.Numeric 10)
  donorHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:ReplaceCustodyHoldings -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings where
  mk ::
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  replacementHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))


/-- Daml-LF record Wormhole.Ntt.Manager:ReserveCustodyParties -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties where
  mk ::
  guardianGovernance : DamlLF.Party
  nttCustody : DamlLF.Party
  admin : DamlLF.Party


/-- Daml-LF record Wormhole.Ntt.Manager:RetractAdminTransfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.RetractAdminTransfer where
  mk ::


/-- Daml-LF record Wormhole.Ntt.Manager:SetFactory -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory where
  mk ::
  newFactory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory


/-- Daml-LF record Wormhole.Ntt.Manager:SetFactoryByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa where
  mk ::
  executor : DamlLF.Party
  newFactory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:SetPaused -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused where
  mk ::
  newPaused : Bool


/-- Daml-LF record Wormhole.Ntt.Manager:SetPausedByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa


/-- Daml-LF record Wormhole.Ntt.Manager:SetPeer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer where
  mk ::
  chainId : Int
  peer : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer
  transceiverEmitterCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  consistencyLevel : Int
  payer : DamlLF.Party
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Ntt.Manager:SetPeerByVaa -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa where
  mk ::
  executor : DamlLF.Party
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  replayNodeCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)
  vaaBytes : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa
  transceiverEmitterCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)
  consistencyLevel : Int
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))


/-- Daml-LF record Wormhole.Ntt.Manager:TopUpCustody -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody where
  mk ::
  donor : DamlLF.Party
  ledgerCid : (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)
  amount : (DamlLF.Numeric 10)
  donorHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Manager:Transfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer where
  mk ::
  user : DamlLF.Party
  transceiverEmitterCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)
  coreStateCid : (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)
  ledgerCid : (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))
  recipientChain : Int
  recipientAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  rawAmount : (DamlLF.Numeric 10)
  nonce : Int
  consistencyLevel : Int
  inputHoldingCids : (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))
  feeAllocation : (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs
  expectedManagerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  expectedRecipientManagerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress


/-- Daml-LF record Wormhole.Ntt.Manager:TransferAdmin -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin where
  mk ::
  newAdmin : DamlLF.Party
  ledgerCid : (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))
  vettedFactory : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory
  extraArgs : LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs


/-- Daml-LF record Wormhole.Ntt.Payload:NativeTokenTransfer -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer where
  mk ::
  decimals : Int
  amount : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64
  sourceToken : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  recipientAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  recipientChain : Int
  additionalPayload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.AcceptAdminToGovernance -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance where
  mk ::
  chain : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  configEpoch : Int


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.ProposeAdminTransferByGovernance -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance where
  mk ::
  chain : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  configEpoch : Int
  newAdmin : DamlLF.Party


/-- Daml-LF enum Wormhole.Ntt.Payload:RegistrationInitialAdmin -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin : Type where
  | RegisteringAdminIsInitialAdmin
  | GuardianGovernanceIsInitialAdmin


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.RegisterBurnMintManager -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager where
  mk ::
  chain : Int
  registrationBinding : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding
  tokenDecimals : Int
  initialAdmin : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.RotateToCanonicalFactory -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory where
  mk ::
  chain : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  configEpoch : Int


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.SetPausedByGovernance -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance where
  mk ::
  chain : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  configEpoch : Int
  newPaused : Bool


/-- Daml-LF record Wormhole.Ntt.Payload:NttGovernanceAction.SetPeerByGovernance -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance where
  mk ::
  chain : Int
  managerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  configEpoch : Int
  peerChain : Int
  peerManagerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  peerTransceiverAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress
  peerDecimals : Int


/-- Daml-LF variant Wormhole.Ntt.Payload:NttGovernanceAction -/
inductive LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction : Type where
  | «AcceptAdminToGovernance'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance)
  | «RegisterBurnMintManager'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager)
  | «RotateToCanonicalFactory'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory)
  | «SetPeerByGovernance'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance)
  | «SetPausedByGovernance'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance)
  | «ProposeAdminTransferByGovernance'» (argument : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance)


/-- Daml-LF record Wormhole.Ntt.Payload:NttManagerMessage -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage where
  mk ::
  id : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId
  sender : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  payload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes


/-- Daml-LF record Wormhole.Ntt.Payload:TransceiverInit -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit where
  mk ::
  nttManagerAddress : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  nttManagerMode : Int
  tokenAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress
  tokenDecimals : Int


/-- Daml-LF record Wormhole.Ntt.Payload:TransceiverRegistration -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration where
  mk ::
  peerChain : Int
  peerAddress : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress


/-- Daml-LF record Wormhole.Ntt.Payload:WormholeTransceiverMessage -/
structure LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage where
  mk ::
  sourceManager : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  recipientManager : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress
  managerPayload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes
  transceiverPayload : LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes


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

instance {t1 : Type} [DamlLF.DamlType t1] {t2 : Type} [DamlLF.DamlType t2] {t3 : Type} [DamlLF.DamlType t3] {t4 : Type} [DamlLF.DamlType t4] {t5 : Type} [DamlLF.DamlType t5] : DamlLF.DamlType (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5 t1 t2 t3 t4 t5) where
  typeRep := DamlLF.TypeRep.con "daml-prim-DA-Types:DA.Types:Tuple5" [DamlLF.typeRepOf t1, DamlLF.typeRepOf t2, DamlLF.typeRepOf t3, DamlLF.typeRepOf t4, DamlLF.typeRepOf t5]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._1 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._1 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._2 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._2 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._3 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._3 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._4 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._4 right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._5 left) (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._5 right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._1 value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._2 value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._3 value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._4 value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5._5 value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple5" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim-DA-Types:DA.Types:Tuple5" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option t1).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option t2).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option t3).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option t4).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option t5).bind fun decoded4 => some (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple5.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023» where
  typeRep := DamlLF.TypeRep.con "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) left) ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" ((fun (value : LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023») => match value with | LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023» => (0 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "daml-prim-GHC-Prim:GHC.Prim:Void$u0023" 0 => some LF_daml_prim_GHC_Prim_1_0_0_fcee8dfc.GHC.Prim.«Void$u0023».«Void$u0023»
    | _ => none

instance : DamlLF.DamlType LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc where
  typeRep := DamlLF.TypeRep.con "daml-prim:GHC.Stack.Types:SrcLoc" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocPackage left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocPackage right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocModule left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocModule right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocFile left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocFile right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartLine left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartLine right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartCol left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartCol right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndLine left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndLine right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndCol left) (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndCol right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocPackage value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocModule value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocFile value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartLine value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocStartCol value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndLine value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.srcLocEndCol value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "daml-prim:GHC.Stack.Types:SrcLoc" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "daml-prim:GHC.Stack.Types:SrcLoc" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option String).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option String).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => some (LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.SrcLoc.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance  : DamlLF.DamlType LF_daml_prim_0_0_0_7adf5568.GHC.Stack.Types.CallStack where
  typeRep := DamlLF.TypeRep.con "daml-prim:GHC.Stack.Types:CallStack" []
  compareValues _ _ := DamlLF.notComparable "daml-prim:GHC.Stack.Types:CallStack"
  toValue _ := DamlLF.notSerializable "daml-prim:GHC.Stack.Types:CallStack"
  fromValue _ := none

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

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactoryView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.admin left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.«meta» left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactoryView" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactoryView" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactoryView.mk decoded0 decoded1)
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

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_Allocate" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.expectedAdmin left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.allocation left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.allocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.requestedAt left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.requestedAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.inputHoldingCids left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.inputHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.extraArgs left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.allocation value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.requestedAt value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.inputHoldingCids value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.extraArgs value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_Allocate" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_Allocate" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Timestamp).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded4 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_Allocate.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_PublicFetch" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.expectedAdmin left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.actor left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.actor right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.actor value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_PublicFetch" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationFactory_PublicFetch" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationFactory_PublicFetch.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Completed" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed.allocationCid left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed.allocationCid right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed.allocationCid value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Completed" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Completed" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation)).bind fun decoded0 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Pending" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending.allocationInstructionCid left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending.allocationInstructionCid right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending.allocationInstructionCid value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Pending" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output.AllocationInstructionResult_Pending" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction)).bind fun decoded0 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" []
  compareValues left right := match left, right with
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'» leftArgument, LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'» leftArgument, LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed leftArgument, LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output) => match value with | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'» _ => (0 : Nat) | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'» _ => (1 : Nat) | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed _ => (2 : Nat)) left) ((fun (value : LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output) => match value with | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'» _ => (0 : Nat) | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'» _ => (1 : Nat) | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed _ => (2 : Nat)) right))
  toValue value := match value with
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 0 encoded)
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 1 encoded)
    | LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 2 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Pending).map LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Pending'»
    | DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Completed).map LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.«AllocationInstructionResult_Completed'»
    | DamlLF.Value.variant "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult_Output" 2 argument => (DamlLF.DamlType.fromValue argument : Option Unit).map LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output.AllocationInstructionResult_Failed
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.output left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.output right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.senderChangeCids left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.senderChangeCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.«meta» left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.output value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.senderChangeCids value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.«meta» value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionResult" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult_Output).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded2 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionResult.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.originalInstructionCid left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.originalInstructionCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.allocation left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.allocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.pendingActions left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.pendingActions right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.requestedAt left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.requestedAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.inputHoldingCids left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.inputHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.«meta» left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.originalInstructionCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.allocation value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.pendingActions value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.requestedAt value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.inputHoldingCids value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.«meta» value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionView" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstructionView" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option (Option (DamlLF.ContractId LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.GenMap DamlLF.Party String)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option DamlLF.Timestamp).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded5 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstructionView.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Update" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraActors left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraActors right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraArgs left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraActors value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.extraArgs value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Update" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Update" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List DamlLF.Party)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded1 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Update.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Withdraw" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw.extraArgs left) (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Withdraw" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-instruction-v1:Splice.Api.Token.AllocationInstructionV1:AllocationInstruction_Withdraw" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_allocation_instruction_v1_1_0_0_275064aa.Splice.Api.Token.AllocationInstructionV1.AllocationInstruction_Withdraw.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» left) (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.allocation value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.holdingCids value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.«meta» value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-allocation-v1:Splice.Api.Token.AllocationV1:AllocationView" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded2 => some (LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationView.mk decoded0 decoded1 decoded2)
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

instance : DamlLF.DamlType LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactoryView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.admin left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.«meta» left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactoryView" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactoryView" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactoryView.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput where
  typeRep := DamlLF.TypeRep.con "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintOutput" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.owner left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.amount left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.context left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.context right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.owner value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.amount value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.context value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintOutput" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintOutput" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.Numeric 10)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ChoiceContext).bind fun decoded2 => some (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint where
  typeRep := DamlLF.TypeRep.con "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMint" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.expectedAdmin left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.instrumentId left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.inputHoldingCids left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.inputHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.outputs left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.outputs right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraActors left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraActors right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraArgs left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.instrumentId value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.inputHoldingCids value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.outputs value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraActors value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.extraArgs value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMint" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMint" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (List LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintOutput)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (List DamlLF.Party)).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded5 => some (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMint.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMintResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult.outputCids left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult.outputCids right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult.outputCids value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMintResult" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_BurnMintResult" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => some (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_BurnMintResult.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch where
  typeRep := DamlLF.TypeRep.con "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_PublicFetch" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.expectedAdmin left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.actor left) (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.actor right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.actor value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_PublicFetch" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-burn-mint-v1:Splice.Api.Token.BurnMintV1:BurnMintFactory_PublicFetch" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => some (LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory_PublicFetch.mk decoded0 decoded1)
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

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:Transfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.sender left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.sender right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.receiver left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.receiver right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.amount left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.instrumentId left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.requestedAt left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.requestedAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.executeBefore left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.executeBefore right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.inputHoldingCids left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.inputHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.«meta» left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.sender value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.receiver value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.instrumentId value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.requestedAt value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.executeBefore value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.inputHoldingCids value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.«meta» value)) fun encoded7 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:Transfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:Transfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Timestamp).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option DamlLF.Timestamp).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded7 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactoryView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.admin left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.«meta» left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.«meta» value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactoryView" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactoryView" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded1 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactoryView.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_PublicFetch" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.expectedAdmin left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.actor left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.actor right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.actor value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_PublicFetch" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_PublicFetch" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_PublicFetch.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_Transfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.expectedAdmin left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.expectedAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.transfer left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.transfer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.extraArgs left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.expectedAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.transfer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.extraArgs value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_Transfer" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferFactory_Transfer" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded2 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory_Transfer.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Completed" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed.receiverHoldingCids left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed.receiverHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed.receiverHoldingCids value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Completed" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Completed" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Pending" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending.transferInstructionCid left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending.transferInstructionCid right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending.transferInstructionCid value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Pending" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output.TransferInstructionResult_Pending" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction)).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" []
  compareValues left right := match left, right with
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'» leftArgument, LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'» leftArgument, LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed leftArgument, LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output) => match value with | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'» _ => (0 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'» _ => (1 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed _ => (2 : Nat)) left) ((fun (value : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output) => match value with | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'» _ => (0 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'» _ => (1 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed _ => (2 : Nat)) right))
  toValue value := match value with
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 0 encoded)
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 1 encoded)
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 2 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Pending).map LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Pending'»
    | DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Completed).map LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.«TransferInstructionResult_Completed'»
    | DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult_Output" 2 argument => (DamlLF.DamlType.fromValue argument : Option Unit).map LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output.TransferInstructionResult_Failed
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.output left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.output right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.senderChangeCids left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.senderChangeCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.«meta» left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.output value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.senderChangeCids value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.«meta» value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionResult" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult_Output).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded2 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionResult.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus.TransferPendingInternalWorkflow" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow.pendingActions left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow.pendingActions right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow.pendingActions value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus.TransferPendingInternalWorkflow" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus.TransferPendingInternalWorkflow" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.GenMap DamlLF.Party String)).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus" []
  compareValues left right := match left, right with
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance leftArgument, LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'» leftArgument, LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus) => match value with | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance _ => (0 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'» _ => (1 : Nat)) left) ((fun (value : LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus) => match value with | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance _ => (0 : Nat) | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'» _ => (1 : Nat)) right))
  toValue value := match value with
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus" 0 encoded)
    | LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus" 1 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus" 0 argument => (DamlLF.DamlType.fromValue argument : Option Unit).map LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingReceiverAcceptance
    | DamlLF.Value.variant "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionStatus" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.TransferPendingInternalWorkflow).map LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus.«TransferPendingInternalWorkflow'»
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionView" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.originalInstructionCid left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.originalInstructionCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.transfer left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.transfer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.status left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.status right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.«meta» left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.«meta» right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.originalInstructionCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.transfer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.status value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.«meta» value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionView" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstructionView" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option (Option (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.Transfer).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionStatus).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.Metadata).bind fun decoded3 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstructionView.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Accept" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept.extraArgs left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Accept" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Accept" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Accept.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Reject" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject.extraArgs left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Reject" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Reject" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Reject.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Update" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraActors left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraActors right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraArgs left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraActors value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.extraArgs value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Update" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Update" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List DamlLF.Party)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded1 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Update.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw where
  typeRep := DamlLF.TypeRep.con "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Withdraw" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw.extraArgs left) (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw.extraArgs value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Withdraw" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "splice-api-token-transfer-instruction-v1:Splice.Api.Token.TransferInstructionV1:TransferInstruction_Withdraw" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded0 => some (LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferInstruction_Withdraw.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.Coin:Coin" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.instrumentId left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.owner left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.amount left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.amount right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.instrumentId value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.owner value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.amount value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.Coin:Coin" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.Coin:Coin" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.Coin.Coin.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinAllocation:CoinAllocation" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation.allocation left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation.allocation right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation.allocation value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinAllocation:CoinAllocation" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinAllocation:CoinAllocation" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.AllocationSpecification).bind fun decoded0 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinAllocation.CoinAllocation.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinFactory:CoinFactory" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory.admin left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory.admin right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory.admin value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinFactory:CoinFactory" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinFactory:CoinFactory" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinFactory.CoinFactory.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:CoinTransferInstruction" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.instrumentId left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.sender left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.sender right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.receiver left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.receiver right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.amount left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.requestedAt left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.requestedAt right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.executeBefore left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.executeBefore right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.instrumentId value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.sender value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.receiver value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.amount value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.requestedAt value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.executeBefore value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoinTransferInstruction" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoinTransferInstruction" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.Numeric 10)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Timestamp).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option DamlLF.Timestamp).bind fun decoded5 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoinTransferInstruction.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CoreCompleted" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.receiverCid left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.receiverCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.senderChangeCids left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.senderChangeCids right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.receiverCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.senderChangeCids value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CoreCompleted" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CoreCompleted" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CorePendingNeeded" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded.senderChangeCids left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded.senderChangeCids right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded.senderChangeCids value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CorePendingNeeded" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome.CorePendingNeeded" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome" []
  compareValues left right := match left, right with
    | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'» leftArgument, LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'» leftArgument, LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome) => match value with | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'» _ => (0 : Nat) | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'» _ => (1 : Nat)) left) ((fun (value : LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome) => match value with | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'» _ => (0 : Nat) | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'» _ => (1 : Nat)) right))
  toValue value := match value with
    | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome" 0 encoded)
    | LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome" 1 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CoreCompleted).map LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CoreCompleted'»
    | DamlLF.Value.variant "token-cip0056:Token.CIP0056.CoinTransfer:CoreTransferOutcome" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.CorePendingNeeded).map LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.CoreTransferOutcome.«CorePendingNeeded'»
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.owner left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.instrumentId left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.instrumentId right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.owner value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.instrumentId value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded1 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive where
  typeRep := DamlLF.TypeRep.con "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval_Receive" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.receiver left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.receiver right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.amount left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.expectedInstrumentId left) (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.expectedInstrumentId right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.receiver value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.amount value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.expectedInstrumentId value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval_Receive" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "token-cip0056:Token.CIP0056.CoinTransfer:TransferPreapproval_Receive" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.Numeric 10)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded2 => some (LF_token_cip0056_0_2_0_0a624d6a.Token.CIP0056.CoinTransfer.TransferPreapproval_Receive.mk decoded0 decoded1 decoded2)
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

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64 where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Get:WireAmountUint64" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64.WireAmountUint64 leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64.WireAmountUint64 rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64.WireAmountUint64 argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Get:WireAmountUint64" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Get:WireAmountUint64" 0 argument => (DamlLF.DamlType.fromValue argument : Option (DamlLF.Numeric 10)).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64.WireAmountUint64
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Amount:TrimmedAmount" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.decimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.decimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.amount right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.decimals value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.amount value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Amount:TrimmedAmount" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Amount:TrimmedAmount" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Amount.TrimmedAmount.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Bytes:NttGovernanceRootIdentity" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity.NttGovernanceRootIdentity leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity.NttGovernanceRootIdentity rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity.NttGovernanceRootIdentity argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttGovernanceRootIdentity" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttGovernanceRootIdentity" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity.NttGovernanceRootIdentity
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Bytes:NttManagerAddress" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress.NttManagerAddress leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress.NttManagerAddress rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress.NttManagerAddress argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttManagerAddress" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttManagerAddress" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress.NttManagerAddress
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Bytes:NttMessageId" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId.NttMessageId leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId.NttMessageId rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId.NttMessageId argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttMessageId" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttMessageId" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId.NttMessageId
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Bytes:NttRegistrationBinding" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding.NttRegistrationBinding leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding.NttRegistrationBinding rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding.NttRegistrationBinding argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttRegistrationBinding" 0 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Bytes:NttRegistrationBinding" 0 argument => (DamlLF.DamlType.fromValue argument : Option String).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding.NttRegistrationBinding
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Cip56:SettledAmountCheck" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.ReceiverHoldingsSumToAmount => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowEqualsAmount => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowAndReceiverInflowEqualAmount => (2 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.ReceiverHoldingsSumToAmount => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowEqualsAmount => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowAndReceiverInflowEqualAmount => (2 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledAmountCheck" ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.ReceiverHoldingsSumToAmount => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowEqualsAmount => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowAndReceiverInflowEqualAmount => (2 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledAmountCheck" 0 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.ReceiverHoldingsSumToAmount
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledAmountCheck" 1 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowEqualsAmount
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledAmountCheck" 2 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledAmountCheck.SenderOutflowAndReceiverInflowEqualAmount
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Cip56:SettledHoldingRole" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.CustodyHolding => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.SenderHolding => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.ReceiverHolding => (2 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.CustodyHolding => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.SenderHolding => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.ReceiverHolding => (2 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledHoldingRole" ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.CustodyHolding => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.SenderHolding => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.ReceiverHolding => (2 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledHoldingRole" 0 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.CustodyHolding
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledHoldingRole" 1 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.SenderHolding
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Cip56:SettledHoldingRole" 2 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SettledHoldingRole.ReceiverHolding
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Cip56:SyncTransfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.sender left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.sender right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.receiver left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.receiver right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.instrumentId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.guardianGovernance right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.sender value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.receiver value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.instrumentId value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.guardianGovernance value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Cip56:SyncTransfer" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Cip56:SyncTransfer" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Cip56.SyncTransfer.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Deposit:Deposit" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.factoryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.factoryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.amount value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.factoryCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.extraArgs value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:Deposit" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:Deposit" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.Numeric 10)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Deposit.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Deposit:DepositPreapproval" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.owner left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.owner right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.instrumentId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.instrumentId right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.owner value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.instrumentId value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:DepositPreapproval" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:DepositPreapproval" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Revoke where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Deposit:Revoke" []
  compareValues left right := DamlLF.pureM Ordering.eq
  toValue value := DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:Revoke" [])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Deposit:Revoke" [] => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.Revoke.mk)
    | _ => none

instance {a : Type} [DamlLF.DamlType a] : DamlLF.DamlType (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get a) where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Get:Get" [DamlLF.typeRepOf a]
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get.unpack left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get.unpack right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get.unpack value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Get:Get" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Get:Get" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes → DamlLF.M (Int → DamlLF.M (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Either String (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 a Int))))).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.Get.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:NttFactory" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid _ => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid _ => (1 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid _ => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid _ => (1 : Nat)) right))
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Manager:NttFactory" 0 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Manager:NttFactory" 1 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Manager:NttFactory" 0 argument => (DamlLF.DamlType.fromValue argument : Option (DamlLF.ContractId LF_splice_api_token_transfer_instruction_v1_1_0_0_55ba4deb.Splice.Api.Token.TransferInstructionV1.TransferFactory)).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.TransferFactoryCid
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Manager:NttFactory" 1 argument => (DamlLF.DamlType.fromValue argument : Option (DamlLF.ContractId LF_splice_api_token_burn_mint_v1_1_0_0_9cc2cbc8.Splice.Api.Token.BurnMintV1.BurnMintFactory)).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory.BurnMintFactoryCid
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:NttTokenConfig" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.LockUnlock => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.BurnMint => (1 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.LockUnlock => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.BurnMint => (1 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "ntt:Wormhole.Ntt.Manager:NttTokenConfig" ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.LockUnlock => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.BurnMint => (1 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Manager:NttTokenConfig" 0 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.LockUnlock
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Manager:NttTokenConfig" 1 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig.BurnMint
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Governance:ManagerRegistration" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.nttCustody left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.nttCustody right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.managerId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.managerId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.initialAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.initialAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.chainId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.chainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.replayRootRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.replayRootRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimedRootsNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimedRootsNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentNonce left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentNonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenConfig left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenConfig right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenDecimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.factory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.factory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq)))))))))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.nttCustody value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.managerId value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.admin value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.initialAdmin value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.chainId value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterRegistryCid value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.replayRootRegistryCid value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimedRootsNodeCid value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentId value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.instrumentNonce value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenConfig value)) fun encoded11 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.tokenDecimals value)) fun encoded12 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.factory value)) fun encoded13 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.coreStateCid value)) fun encoded14 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.consistencyLevel value)) fun encoded15 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.emitterFeeAllocation value)) fun encoded16 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.claimFeeAllocation value)) fun encoded17 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.feeAllocation value)) fun encoded18 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:ManagerRegistration" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14, encoded15, encoded16, encoded17, encoded18])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:ManagerRegistration" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14, encoded15, encoded16, encoded17, encoded18] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option DamlLF.Party).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option Int).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig).bind fun decoded11 => (DamlLF.DamlType.fromValue encoded12 : Option Int).bind fun decoded12 => (DamlLF.DamlType.fromValue encoded13 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded13 => (DamlLF.DamlType.fromValue encoded14 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded14 => (DamlLF.DamlType.fromValue encoded15 : Option Int).bind fun decoded15 => (DamlLF.DamlType.fromValue encoded16 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded16 => (DamlLF.DamlType.fromValue encoded17 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded17 => (DamlLF.DamlType.fromValue encoded18 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded18 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.ManagerRegistration.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11 decoded12 decoded13 decoded14 decoded15 decoded16 decoded17 decoded18)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Governance:NttGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nttCustody left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nttCustody right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nextId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nextId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.rootIdentity left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.rootIdentity right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nttCustody value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.nextId value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.rootIdentity value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:NttGovernance" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:NttGovernance" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttGovernanceRootIdentity).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.NttGovernance.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Governance:RegisterManager" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.chainId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.chainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.replayRootRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.replayRootRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimedRootsNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimedRootsNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentNonce left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentNonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenConfig left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenConfig right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenDecimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.factory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.factory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq)))))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.chainId value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterRegistryCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.replayRootRegistryCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimedRootsNodeCid value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentId value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.instrumentNonce value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenConfig value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.tokenDecimals value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.factory value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.coreStateCid value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.consistencyLevel value)) fun encoded11 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.emitterFeeAllocation value)) fun encoded12 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.claimFeeAllocation value)) fun encoded13 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.feeAllocation value)) fun encoded14 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:RegisterManager" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:RegisterManager" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option Int).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option Int).bind fun decoded11 => (DamlLF.DamlType.fromValue encoded12 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded12 => (DamlLF.DamlType.fromValue encoded13 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded13 => (DamlLF.DamlType.fromValue encoded14 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded14 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManager.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11 decoded12 decoded13 decoded14)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Governance:RegisterManagerByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.replayRootRegistryCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.replayRootRegistryCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimedRootsNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimedRootsNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.instrumentNonce left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.instrumentNonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.factory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.factory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimFeeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimFeeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.governanceReplayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.governanceReplayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.admin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterRegistryCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.replayRootRegistryCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimedRootsNodeCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.instrumentNonce value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.factory value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.coreStateCid value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.consistencyLevel value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.emitterFeeAllocation value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.claimFeeAllocation value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.feeAllocation value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.vaaBytes value)) fun encoded11 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.governanceReplayNodeCid value)) fun encoded12 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.extraArgs value)) fun encoded13 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:RegisterManagerByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Governance:RegisterManagerByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.EmitterRegistry)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.ReplayRootRegistry)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option Int).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs)).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded11 => (DamlLF.DamlType.fromValue encoded12 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded12 => (DamlLF.DamlType.fromValue encoded13 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded13 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Governance.RegisterManagerByVaa.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11 decoded12 decoded13)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:Credit" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.newCustodyHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.newCustodyHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.amount value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.newCustodyHoldingCids value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:Credit" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:Credit" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.Numeric 10)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Credit.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:Debit" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.newCustodyHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.newCustodyHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.amount value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.newCustodyHoldingCids value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:Debit" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:Debit" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.Numeric 10)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.Debit.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:LockedLedger" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.balance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.balance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.custodyHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.custodyHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.lastConsolidatedAt left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.lastConsolidatedAt right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.admin value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.managerAddress value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.balance value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.custodyHoldingCids value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.lastConsolidatedAt value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:LockedLedger" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:LockedLedger" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.Numeric 10)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (Option DamlLF.Timestamp)).bind fun decoded5 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:RecordConsolidation" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.newCustodyHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.newCustodyHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.consolidatedAt left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.consolidatedAt right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.newCustodyHoldingCids value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.consolidatedAt value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:RecordConsolidation" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:RecordConsolidation" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Timestamp).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.RecordConsolidation.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:SetAdmin" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin.newAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin.newAdmin right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin.newAdmin value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:SetAdmin" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:SetAdmin" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetAdmin.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Ledger:SetCustodyHoldings" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings.newCustodyHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings.newCustodyHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings.newCustodyHoldingCids value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:SetCustodyHoldings" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Ledger:SetCustodyHoldings" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.SetCustodyHoldings.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:AcceptAdminTransfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.newAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.newAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.vettedFactory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.vettedFactory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.newAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.ledgerCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.vettedFactory value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.extraArgs value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AcceptAdminTransfer" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AcceptAdminTransfer" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransfer.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:AcceptAdminTransferByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.vaaBytes value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.ledgerCid value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.extraArgs value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AcceptAdminTransferByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AcceptAdminTransferByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded5 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AcceptAdminTransferByVaa.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:AdoptCustodyHoldings" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.adoptedHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.adoptedHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.ledgerCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.adoptedHoldingCids value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AdoptCustodyHoldings" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:AdoptCustodyHoldings" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.AdoptCustodyHoldings.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ConsolidateCustody" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.caller left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.caller right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.caller value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.ledgerCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.extraArgs value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ConsolidateCustody" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ConsolidateCustody" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ConsolidateCustody.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:Mint" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.recipient left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.recipient right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.depositPreapprovalCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.depositPreapprovalCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.vaaBytes value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.recipient value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.depositPreapprovalCid value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.extraArgs value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Mint" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Mint" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Deposit.DepositPreapproval)).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded6 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Mint.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:Peer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.transceiverAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.transceiverAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.decimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.decimals right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.managerAddress value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.transceiverAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.decimals value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Peer" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Peer" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:NttManager" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.«namespace» left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.«namespace» right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.admin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.nttCustody left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.nttCustody right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.reserveCustodian left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.reserveCustodian right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.chainId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.chainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.transceiverEmitterId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.transceiverEmitterId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.instrumentId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.instrumentId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenConfig left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenConfig right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenDecimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.peers left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.peers right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.factory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.factory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.paused left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.paused right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.configEpoch right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.pendingAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.pendingAdmin right)) (fun _ => DamlLF.pureM Ordering.eq))))))))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.«namespace» value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.admin value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.guardianGovernance value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.nttCustody value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.reserveCustodian value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.chainId value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerId value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.managerAddress value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.transceiverEmitterId value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.instrumentId value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenConfig value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenDecimals value)) fun encoded11 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.tokenAddress value)) fun encoded12 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.peers value)) fun encoded13 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.factory value)) fun encoded14 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.paused value)) fun encoded15 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.configEpoch value)) fun encoded16 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.pendingAdmin value)) fun encoded17 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:NttManager" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14, encoded15, encoded16, encoded17])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:NttManager" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13, encoded14, encoded15, encoded16, encoded17] => (DamlLF.DamlType.fromValue encoded0 : Option String).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option DamlLF.Party).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option Int).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.InstrumentId).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttTokenConfig).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option Int).bind fun decoded11 => (DamlLF.DamlType.fromValue encoded12 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded12 => (DamlLF.DamlType.fromValue encoded13 : Option (DamlLF.GenMap Int LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer)).bind fun decoded13 => (DamlLF.DamlType.fromValue encoded14 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded14 => (DamlLF.DamlType.fromValue encoded15 : Option Bool).bind fun decoded15 => (DamlLF.DamlType.fromValue encoded16 : Option Int).bind fun decoded16 => (DamlLF.DamlType.fromValue encoded17 : Option (Option DamlLF.Party)).bind fun decoded17 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttManager.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11 decoded12 decoded13 decoded14 decoded15 decoded16 decoded17)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ProposeAdminTransfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer.newAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer.newAdmin right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer.newAdmin value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ProposeAdminTransfer" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ProposeAdminTransfer" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransfer.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ProposeAdminTransferByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.vaaBytes right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.vaaBytes value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ProposeAdminTransferByVaa" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ProposeAdminTransferByVaa" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ProposeAdminTransferByVaa.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:Release" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.recipient left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.recipient right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.vaaBytes value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.recipient value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.ledgerCid value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.extraArgs value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Release" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Release" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option DamlLF.Party).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded6 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Release.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ReplaceCustodyByDonation" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donorHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donorHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.ledgerCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.donorHoldingCids value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.extraArgs value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReplaceCustodyByDonation" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReplaceCustodyByDonation" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded4 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyByDonation.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ReplaceCustodyHoldings" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.replacementHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.replacementHoldingCids right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.ledgerCid value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.replacementHoldingCids value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReplaceCustodyHoldings" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReplaceCustodyHoldings" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReplaceCustodyHoldings.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:ReserveCustodyParties" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.guardianGovernance left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.guardianGovernance right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.nttCustody left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.nttCustody right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.admin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.admin right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.guardianGovernance value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.nttCustody value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.admin value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReserveCustodyParties" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:ReserveCustodyParties" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option DamlLF.Party).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option DamlLF.Party).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.ReserveCustodyParties.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.RetractAdminTransfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:RetractAdminTransfer" []
  compareValues left right := DamlLF.pureM Ordering.eq
  toValue value := DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:RetractAdminTransfer" [])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:RetractAdminTransfer" [] => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.RetractAdminTransfer.mk)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetFactory" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory.newFactory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory.newFactory right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory.newFactory value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetFactory" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetFactory" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactory.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetFactoryByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.newFactory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.newFactory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.newFactory value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.coreStateCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.replayNodeCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.vaaBytes value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.extraArgs value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetFactoryByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetFactoryByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded5 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetFactoryByVaa.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetPaused" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused.newPaused left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused.newPaused right)) (fun _ => DamlLF.pureM Ordering.eq)
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused.newPaused value)) fun encoded0 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPaused" [encoded0])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPaused" [encoded0] => (DamlLF.DamlType.fromValue encoded0 : Option Bool).bind fun decoded0 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPaused.mk decoded0)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetPausedByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.vaaBytes right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.vaaBytes value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPausedByVaa" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPausedByVaa" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPausedByVaa.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetPeer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.chainId left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.chainId right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.peer left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.peer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.transceiverEmitterCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.transceiverEmitterCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.payer left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.payer right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.chainId value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.peer value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.transceiverEmitterCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.coreStateCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.consistencyLevel value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.payer value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.feeAllocation value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPeer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPeer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Peer).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option DamlLF.Party).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded6 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeer.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:SetPeerByVaa" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.executor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.executor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.replayNodeCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.replayNodeCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.vaaBytes left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.vaaBytes right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.transceiverEmitterCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.transceiverEmitterCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.feeAllocation right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.executor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.coreStateCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.replayNodeCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.vaaBytes value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.transceiverEmitterCid value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.consistencyLevel value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.feeAllocation value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPeerByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:SetPeerByVaa" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Replay.GuardianGovernanceReplayNode)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EncodedVaa).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option Int).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded6 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.SetPeerByVaa.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:TopUpCustody" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donor left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donor right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donorHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donorHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq)))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donor value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.ledgerCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.amount value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.donorHoldingCids value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.extraArgs value)) fun encoded4 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:TopUpCustody" [encoded0, encoded1, encoded2, encoded3, encoded4])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:TopUpCustody" [encoded0, encoded1, encoded2, encoded3, encoded4] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.Numeric 10)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded4 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TopUpCustody.mk decoded0 decoded1 decoded2 decoded3 decoded4)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:Transfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.user left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.user right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.transceiverEmitterCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.transceiverEmitterCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.coreStateCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.coreStateCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientChain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientChain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.rawAmount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.rawAmount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.nonce left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.nonce right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.consistencyLevel left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.consistencyLevel right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.inputHoldingCids left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.inputHoldingCids right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.feeAllocation left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.feeAllocation right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.extraArgs right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedManagerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedManagerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedRecipientManagerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedRecipientManagerAddress right)) (fun _ => DamlLF.pureM Ordering.eq))))))))))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.user value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.transceiverEmitterCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.coreStateCid value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.ledgerCid value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientChain value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.recipientAddress value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.rawAmount value)) fun encoded6 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.nonce value)) fun encoded7 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.consistencyLevel value)) fun encoded8 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.inputHoldingCids value)) fun encoded9 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.feeAllocation value)) fun encoded10 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.extraArgs value)) fun encoded11 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedManagerAddress value)) fun encoded12 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.expectedRecipientManagerAddress value)) fun encoded13 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Transfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:Transfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6, encoded7, encoded8, encoded9, encoded10, encoded11, encoded12, encoded13] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.Emitter)).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option (DamlLF.ContractId LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.State.CoreState)).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option (DamlLF.Numeric 10)).bind fun decoded6 => (DamlLF.DamlType.fromValue encoded7 : Option Int).bind fun decoded7 => (DamlLF.DamlType.fromValue encoded8 : Option Int).bind fun decoded8 => (DamlLF.DamlType.fromValue encoded9 : Option (List (DamlLF.ContractId LF_splice_api_token_holding_v1_1_0_0_718a0f77.Splice.Api.Token.HoldingV1.Holding))).bind fun decoded9 => (DamlLF.DamlType.fromValue encoded10 : Option (Option (LF_daml_prim_DA_Types_1_0_0_5aee9b21.DA.Types.Tuple2 (DamlLF.ContractId LF_splice_api_token_allocation_v1_1_0_0_93c942ae.Splice.Api.Token.AllocationV1.Allocation) LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs))).bind fun decoded10 => (DamlLF.DamlType.fromValue encoded11 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded11 => (DamlLF.DamlType.fromValue encoded12 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded12 => (DamlLF.DamlType.fromValue encoded13 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded13 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.Transfer.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6 decoded7 decoded8 decoded9 decoded10 decoded11 decoded12 decoded13)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Manager:TransferAdmin" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.newAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.newAdmin right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.ledgerCid left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.ledgerCid right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.vettedFactory left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.vettedFactory right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.extraArgs left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.extraArgs right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.newAdmin value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.ledgerCid value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.vettedFactory value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.extraArgs value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:TransferAdmin" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Manager:TransferAdmin" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option DamlLF.Party).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option (Option (DamlLF.ContractId LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Ledger.LockedLedger))).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.NttFactory).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_splice_api_token_metadata_v1_1_0_0_4ded6b66.Splice.Api.Token.MetadataV1.ExtraArgs).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Manager.TransferAdmin.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NativeTokenTransfer" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.decimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.decimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.amount left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.amount right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.sourceToken left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.sourceToken right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientChain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientChain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.additionalPayload left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.additionalPayload right)) (fun _ => DamlLF.pureM Ordering.eq))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.decimals value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.amount value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.sourceToken value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientAddress value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.recipientChain value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.additionalPayload value)) fun encoded5 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NativeTokenTransfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NativeTokenTransfer" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Get.WireAmountUint64).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option Int).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).bind fun decoded5 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NativeTokenTransfer.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.AcceptAdminToGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.configEpoch right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.managerAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.configEpoch value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.AcceptAdminToGovernance" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.AcceptAdminToGovernance" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.ProposeAdminTransferByGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.configEpoch right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.newAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.newAdmin right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.managerAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.configEpoch value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.newAdmin value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.ProposeAdminTransferByGovernance" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.ProposeAdminTransferByGovernance" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option DamlLF.Party).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:RegistrationInitialAdmin" []
  compareValues left right := DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.RegisteringAdminIsInitialAdmin => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.GuardianGovernanceIsInitialAdmin => (1 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.RegisteringAdminIsInitialAdmin => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.GuardianGovernanceIsInitialAdmin => (1 : Nat)) right))
  toValue value := DamlLF.pureM (DamlLF.Value.enum "ntt:Wormhole.Ntt.Payload:RegistrationInitialAdmin" ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.RegisteringAdminIsInitialAdmin => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.GuardianGovernanceIsInitialAdmin => (1 : Nat)) value))
  fromValue encoded := match encoded with
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Payload:RegistrationInitialAdmin" 0 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.RegisteringAdminIsInitialAdmin
    | DamlLF.Value.enum "ntt:Wormhole.Ntt.Payload:RegistrationInitialAdmin" 1 => some LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin.GuardianGovernanceIsInitialAdmin
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RegisterBurnMintManager" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.registrationBinding left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.registrationBinding right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.tokenDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.tokenDecimals right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.initialAdmin left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.initialAdmin right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.registrationBinding value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.tokenDecimals value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.initialAdmin value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RegisterBurnMintManager" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RegisterBurnMintManager" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttRegistrationBinding).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.RegistrationInitialAdmin).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RotateToCanonicalFactory" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.configEpoch right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.managerAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.configEpoch value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RotateToCanonicalFactory" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.RotateToCanonicalFactory" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPausedByGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.configEpoch right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.newPaused left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.newPaused right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.managerAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.configEpoch value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.newPaused value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPausedByGovernance" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPausedByGovernance" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Bool).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPeerByGovernance" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.chain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.chain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.managerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.managerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.configEpoch left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.configEpoch right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerChain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerChain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerManagerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerManagerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerTransceiverAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerTransceiverAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerDecimals right)) (fun _ => DamlLF.pureM Ordering.eq)))))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.chain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.managerAddress value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.configEpoch value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerChain value)) fun encoded3 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerManagerAddress value)) fun encoded4 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerTransceiverAddress value)) fun encoded5 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.peerDecimals value)) fun encoded6 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPeerByGovernance" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttGovernanceAction.SetPeerByGovernance" [encoded0, encoded1, encoded2, encoded3, encoded4, encoded5, encoded6] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option Int).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => (DamlLF.DamlType.fromValue encoded4 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded4 => (DamlLF.DamlType.fromValue encoded5 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded5 => (DamlLF.DamlType.fromValue encoded6 : Option Int).bind fun decoded6 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance.mk decoded0 decoded1 decoded2 decoded3 decoded4 decoded5 decoded6)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" []
  compareValues left right := match left, right with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'» leftArgument, LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'» rightArgument => DamlLF.DamlType.compareValues leftArgument rightArgument
    | _, _ => DamlLF.pureM (compare ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'» _ => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'» _ => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'» _ => (2 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'» _ => (3 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'» _ => (4 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'» _ => (5 : Nat)) left) ((fun (value : LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction) => match value with | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'» _ => (0 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'» _ => (1 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'» _ => (2 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'» _ => (3 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'» _ => (4 : Nat) | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'» _ => (5 : Nat)) right))
  toValue value := match value with
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 0 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 1 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 2 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 3 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 4 encoded)
    | LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'» argument => DamlLF.bindM (DamlLF.DamlType.toValue argument) fun encoded => DamlLF.pureM (DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 5 encoded)
  fromValue encoded := match encoded with
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 0 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.AcceptAdminToGovernance).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«AcceptAdminToGovernance'»
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 1 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RegisterBurnMintManager).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RegisterBurnMintManager'»
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 2 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.RotateToCanonicalFactory).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«RotateToCanonicalFactory'»
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 3 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPeerByGovernance).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPeerByGovernance'»
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 4 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.SetPausedByGovernance).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«SetPausedByGovernance'»
    | DamlLF.Value.variant "ntt:Wormhole.Ntt.Payload:NttGovernanceAction" 5 argument => (DamlLF.DamlType.fromValue argument : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.ProposeAdminTransferByGovernance).map LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttGovernanceAction.«ProposeAdminTransferByGovernance'»
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:NttManagerMessage" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.id left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.id right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.sender left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.sender right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.payload left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.payload right)) (fun _ => DamlLF.pureM Ordering.eq)))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.id value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.sender value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.payload value)) fun encoded2 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttManagerMessage" [encoded0, encoded1, encoded2])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:NttManagerMessage" [encoded0, encoded1, encoded2] => (DamlLF.DamlType.fromValue encoded0 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttMessageId).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).bind fun decoded2 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.NttManagerMessage.mk decoded0 decoded1 decoded2)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:TransceiverInit" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerMode left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerMode right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenAddress right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenDecimals left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenDecimals right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerAddress value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.nttManagerMode value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenAddress value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.tokenDecimals value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:TransceiverInit" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:TransceiverInit" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option Int).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.UniversalAddress).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option Int).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverInit.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:TransceiverRegistration" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerChain left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerChain right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerAddress left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerAddress right)) (fun _ => DamlLF.pureM Ordering.eq))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerChain value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.peerAddress value)) fun encoded1 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:TransceiverRegistration" [encoded0, encoded1])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:TransceiverRegistration" [encoded0, encoded1] => (DamlLF.DamlType.fromValue encoded0 : Option Int).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.EmitterAddress).bind fun decoded1 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.TransceiverRegistration.mk decoded0 decoded1)
    | _ => none

instance : DamlLF.DamlType LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage where
  typeRep := DamlLF.TypeRep.con "ntt:Wormhole.Ntt.Payload:WormholeTransceiverMessage" []
  compareValues left right := DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.sourceManager left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.sourceManager right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.recipientManager left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.recipientManager right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.managerPayload left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.managerPayload right)) (fun _ => DamlLF.thenCompare (DamlLF.DamlType.compareValues (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.transceiverPayload left) (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.transceiverPayload right)) (fun _ => DamlLF.pureM Ordering.eq))))
  toValue value := DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.sourceManager value)) fun encoded0 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.recipientManager value)) fun encoded1 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.managerPayload value)) fun encoded2 => DamlLF.bindM (DamlLF.DamlType.toValue (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.transceiverPayload value)) fun encoded3 => DamlLF.pureM (DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:WormholeTransceiverMessage" [encoded0, encoded1, encoded2, encoded3])
  fromValue encoded := match encoded with
    | DamlLF.Value.record "ntt:Wormhole.Ntt.Payload:WormholeTransceiverMessage" [encoded0, encoded1, encoded2, encoded3] => (DamlLF.DamlType.fromValue encoded0 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded0 => (DamlLF.DamlType.fromValue encoded1 : Option LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Bytes.NttManagerAddress).bind fun decoded1 => (DamlLF.DamlType.fromValue encoded2 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).bind fun decoded2 => (DamlLF.DamlType.fromValue encoded3 : Option LF_wormhole_core_0_15_0_1c9e2ffa.Wormhole.Core.Bytes.HexBytes).bind fun decoded3 => some (LF_ntt_0_13_0_7cdf5682.Wormhole.Ntt.Payload.WormholeTransceiverMessage.mk decoded0 decoded1 decoded2 decoded3)
    | _ => none

end

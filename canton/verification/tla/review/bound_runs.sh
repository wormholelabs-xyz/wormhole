#!/bin/sh
# Larger bounds, 20-minute cap each.
cd "$(dirname "$0")"
./mkcfg.sh ../Governance.cfg L_Governance_gs3.cfg UniformDigests=TRUE 'ExtraVaaNames={"gsu23", "feeOld"}' MaxTime=3 SplitThreshold=2 MaxStoredGuardianSets=2
./run.sh L_Governance_gs3.cfg 1200
./mkcfg.sh ../Governance.cfg L_Governance_gs3_cap4.cfg UniformDigests=TRUE 'ExtraVaaNames={"gsu23", "feeOld"}' MaxTime=3 SplitThreshold=1 MaxStoredGuardianSets=4
./run.sh L_Governance_gs3_cap4.cfg 1200
./mkcfg.sh L_Governance_gs3.cfg L_Governance_gs3_cov3.cfg ONLYINV=Unreached_GuardianSetIndexThree
./run.sh L_Governance_gs3_cov3.cfg 600
./mkcfg.sh L_Governance_gs3.cfg L_Governance_gs3_covfee.cfg ONLYINV=Unreached_SecondFeeChange
./run.sh L_Governance_gs3_covfee.cfg 600
./mkcfg.sh ../GovernanceShadow.cfg L_GovernanceShadow.cfg 'EnabledVaaNames={"gsu01", "gsu12", "fee0", "fee1", "xfer0", "fakeGsu"}' MaxTime=2 SplitThreshold=2
./run.sh L_GovernanceShadow.cfg 1200
./mkcfg.sh ../Replay.cfg L_Replay.cfg UniformDigests=TRUE 'EnabledVaaNames={"gsu01", "gsu12", "msg0", "msg1", "partial"}' 'ExtraVaaNames={"msg0s2"}' MaxTime=3 SplitThreshold=2
./run.sh L_Replay.cfg 1200
./mkcfg.sh ../OperatorOffline.cfg L_OperatorOffline.cfg 'EnabledVaaNames={"gsu01", "gsu12", "fee0", "msg0", "msg1"}' MaxTime=2 MaxEmitterId=1 MaxEmitterSequence=2
./run.sh L_OperatorOffline.cfg 1200
./mkcfg.sh ../Emitters.cfg L_Emitters.cfg UniformDigests=TRUE 'ExtraVaaNames={"feeOld"}' MaxEmitterId=2 MaxEmitterSequence=3 MaxOnboardingFee=3 'OperatorFeeCandidates={0, 1, 3, 4}'
./run.sh L_Emitters.cfg 1200

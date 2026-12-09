#!/bin/sh
cd "$(dirname "$0")"
ST='ShadowTemplates={"CoreState", "ReplayNode", "GuardianGovernanceReplayNode", "ReplayRootRegistry"}'
EG='EnabledGroups={"consume", "ntt", "claim", "archive", "direct"}'
EV='EnabledVaaNames={"msg0", "fakeGsu", "partial"}'
./mkcfg.sh ../ReplayShadow.cfg V_ReplayShadow.cfg VictimEnabled=TRUE +INV=VictimAcceptsOnlyRealVaas +INV=VictimAcceptsOnce "$ST" "$EG" "$EV"
./run.sh V_ReplayShadow.cfg 1200
./mkcfg.sh V_ReplayShadow.cfg V_ReplayShadow_nopins.cfg 'DisabledPins={"verifyNodeGg", "verifyNodeConsumer"}'
./run.sh V_ReplayShadow_nopins.cfg 1200
./mkcfg.sh V_ReplayShadow.cfg V_cov.cfg ONLYINV=Unreached_VictimAccepted
./run.sh V_cov.cfg 600

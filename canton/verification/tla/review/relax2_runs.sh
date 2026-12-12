#!/bin/sh
cd "$(dirname "$0")"
./mkcfg.sh ../ClaimsShadow.cfg U_ClaimsShadow.cfg UniformDigests=TRUE;            ./run.sh U_ClaimsShadow.cfg 600
./mkcfg.sh ../ReplayShadow.cfg U_ReplayShadow.cfg UniformDigests=TRUE;            ./run.sh U_ReplayShadow.cfg 600
./mkcfg.sh ../GovernanceShadow.cfg U_GovernanceShadow.cfg UniformDigests=TRUE;    ./run.sh U_GovernanceShadow.cfg 600
./mkcfg.sh ../ClaimsShadow.cfg R2_ClaimsShadow_noslot.cfg SlotRuleEnabled=FALSE;  ./run.sh R2_ClaimsShadow_noslot.cfg 600
./mkcfg.sh ../ReplayShadow.cfg R2_ReplayShadow_noslot_direct.cfg SlotRuleEnabled=FALSE 'EnabledGroups={"consume", "ntt", "claim", "archive", "direct"}'; ./run.sh R2_ReplayShadow_noslot_direct.cfg 600
./mkcfg.sh ../EmittersShadow.cfg R2_EmittersShadow_noslot.cfg SlotRuleEnabled=FALSE; ./run.sh R2_EmittersShadow_noslot.cfg 600
./mkcfg.sh ../EmittersShadow.cfg R2_EmittersShadow_copies2.cfg MaxShadowCopies=2; ./run.sh R2_EmittersShadow_copies2.cfg 600
./mkcfg.sh ../GovernanceShadow.cfg R2_GovernanceShadow_noslot.cfg SlotRuleEnabled=FALSE; ./run.sh R2_GovernanceShadow_noslot.cfg 600

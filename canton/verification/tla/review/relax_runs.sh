#!/bin/sh
# Restriction relaxations, 20-minute cap each.
cd "$(dirname "$0")"
./mkcfg.sh ../GovernanceShadow.cfg R_GovernanceShadow_noslot.cfg SlotRuleEnabled=FALSE AllDirectDigests=TRUE
./run.sh R_GovernanceShadow_noslot.cfg 900
./mkcfg.sh ../GovernanceShadow.cfg R_GovernanceShadow_copies2.cfg MaxShadowCopies=2 AllDirectDigests=TRUE
./run.sh R_GovernanceShadow_copies2.cfg 900
./mkcfg.sh ../ClaimsShadow.cfg R_ClaimsShadow_noslot.cfg SlotRuleEnabled=FALSE AllDirectDigests=TRUE UniformDigests=TRUE 'EnabledGroups={"claim", "nttclaim", "archive", "direct"}'
./run.sh R_ClaimsShadow_noslot.cfg 900
./mkcfg.sh ../ReplayShadow.cfg R_ReplayShadow_noslot_direct.cfg SlotRuleEnabled=FALSE AllDirectDigests=TRUE 'EnabledGroups={"consume", "ntt", "claim", "archive", "direct"}'
./run.sh R_ReplayShadow_noslot_direct.cfg 900
./mkcfg.sh ../EmittersShadow.cfg R_EmittersShadow_noslot.cfg SlotRuleEnabled=FALSE
./run.sh R_EmittersShadow_noslot.cfg 900

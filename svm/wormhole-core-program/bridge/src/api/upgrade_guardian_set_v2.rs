//! Tag 12, governance action 6: a guardian set with key commitments per scheme.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use solitaire::{
    processors::seeded::Seeded,
    CreationLamports::Exempt,
    *,
};

use crate::{
    accounts::{
        claim::{
            self,
            Claim,
        },
        guardian_set_schemes::{
            guardian_set_schemes_seeds,
            GuardianSetSchemesData,
        },
        posted_vaa_schemes::{
            posted_vaa_schemes_seeds,
            PostedVAASchemesData,
        },
        scheme_account_storage::{
            check_system_program,
            create_scheme_account,
            read_scheme_account,
            StoredSchemeAccount,
        },
        verification_policy::{
            verification_policy_seeds,
            VerificationPolicyData,
        },
        Bridge,
        GuardianSet,
        GuardianSetDerivationData,
    },
    api::governance::verify_governance,
    error::Error::{
        AcceptedSchemeHasNoKeys,
        InvalidGuardianSetUpgrade,
        InvalidSchemeAccountState,
        MathOverflow,
    },
    scheme_governance_payloads::GovernancePayloadGuardianSetUpgradeV2,
    scheme_policy::{
        check_governance_vaa_satisfies_policy,
        check_signed_by_current_guardian_set,
    },
    scheme_types::SchemeId,
    PayloadMessage,
};

#[derive(FromAccounts)]
pub struct UpgradeGuardianSetV2<'b> {
    pub payer: Mut<Signer<Info<'b>>>,
    pub bridge: Mut<Bridge<'b, { AccountState::Initialized }>>,
    pub vaa: PayloadMessage<'b, GovernancePayloadGuardianSetUpgradeV2>,
    pub posted_vaa_schemes: Info<'b>,
    pub verification_policy: Info<'b>,
    pub claim: Mut<Claim<'b>>,
    pub guardian_set_old: Mut<GuardianSet<'b, { AccountState::Initialized }>>,
    pub guardian_set_new: Mut<GuardianSet<'b, { AccountState::Uninitialized }>>,
    pub guardian_set_schemes_new: Mut<Info<'b>>,
    pub system_program: Info<'b>,
}

#[derive(BorshDeserialize, BorshSerialize, Default)]
pub struct UpgradeGuardianSetV2Data {}

pub fn upgrade_guardian_set_v2(
    ctx: &ExecutionContext,
    accs: &mut UpgradeGuardianSetV2,
    _data: UpgradeGuardianSetV2Data,
) -> Result<()> {
    verify_governance(&accs.vaa)?;
    check_system_program(&accs.system_program)?;
    let verification_policy = read_scheme_account::<VerificationPolicyData>(
        &accs.verification_policy,
        ctx.program_id,
        &verification_policy_seeds(),
    )?
    .into_stored()
    .unwrap_or_else(VerificationPolicyData::initial);
    let posted_vaa_schemes = read_scheme_account::<PostedVAASchemesData>(
        &accs.posted_vaa_schemes,
        ctx.program_id,
        &posted_vaa_schemes_seeds(accs.vaa.info().key),
    )?
    .into_stored();
    check_governance_vaa_satisfies_policy(posted_vaa_schemes.as_ref(), &verification_policy)?;
    check_signed_by_current_guardian_set(
        posted_vaa_schemes.as_ref(),
        accs.bridge.guardian_set_index,
    )?;
    claim::consume(ctx, accs.payer.key, &mut accs.claim, &accs.vaa)?;

    let new_guardian_set_index = accs.vaa.new_guardian_set_index;
    let old_guardian_set_index = accs
        .bridge
        .guardian_set_index
        .checked_add(1)
        .filter(|next_index| *next_index == new_guardian_set_index)
        .map(|_| accs.bridge.guardian_set_index)
        .ok_or(InvalidGuardianSetUpgrade)?;
    if accs.guardian_set_old.index != old_guardian_set_index {
        return Err(InvalidGuardianSetUpgrade.into());
    }
    accs.guardian_set_old.verify_derivation(
        ctx.program_id,
        &GuardianSetDerivationData {
            index: old_guardian_set_index,
        },
    )?;
    let new_guardian_set_derivation = GuardianSetDerivationData {
        index: new_guardian_set_index,
    };
    accs.guardian_set_new
        .verify_derivation(ctx.program_id, &new_guardian_set_derivation)?;
    let new_guardian_set_schemes_seeds = guardian_set_schemes_seeds(new_guardian_set_index);
    let new_guardian_set_schemes_bump = match read_scheme_account::<GuardianSetSchemesData>(
        &accs.guardian_set_schemes_new,
        ctx.program_id,
        &new_guardian_set_schemes_seeds,
    )? {
        StoredSchemeAccount::NoData { bump } => bump,
        StoredSchemeAccount::Stored(_) => return Err(InvalidSchemeAccountState.into()),
    };

    let new_schemes = accs.vaa.schemes();
    if !verification_policy.accepted.is_subset_of(new_schemes) {
        return Err(AcceptedSchemeHasNoKeys.into());
    }
    let secp256k1_addresses = accs
        .vaa
        .commitments_of(SchemeId::SECP256K1)
        .map(|commitments| {
            commitments
                .iter()
                .map(|commitment| commitment.secp256k1_address())
                .collect::<Vec<_>>()
        })
        .unwrap_or_default();
    if secp256k1_addresses.contains(&[0u8; 20]) {
        return Err(InvalidGuardianSetUpgrade.into());
    }

    accs.guardian_set_old.expiration_time = accs
        .vaa
        .meta()
        .vaa_time
        .checked_add(accs.bridge.config.guardian_set_expiration_time)
        .ok_or(MathOverflow)?;
    accs.guardian_set_new.index = new_guardian_set_index;
    accs.guardian_set_new.creation_time = accs.vaa.meta().vaa_time;
    accs.guardian_set_new.keys = secp256k1_addresses;
    accs.guardian_set_new
        .create(&new_guardian_set_derivation, ctx, accs.payer.key, Exempt)?;
    create_scheme_account(
        ctx,
        &accs.guardian_set_schemes_new,
        accs.payer.key,
        &new_guardian_set_schemes_seeds,
        &GuardianSetSchemesData {
            bump: new_guardian_set_schemes_bump,
            guardian_set_index: new_guardian_set_index,
            schemes: new_schemes,
            guardian_count: accs.vaa.guardian_count,
            scheme_key_commitments: accs.vaa.scheme_key_commitments.clone(),
        },
    )?;
    accs.bridge.guardian_set_index = new_guardian_set_index;
    Ok(())
}

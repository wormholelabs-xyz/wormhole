//! Tag 14, governance action 7: replaces the verification policy.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use solitaire::{
    processors::seeded::Seeded,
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
            overwrite_scheme_account,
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
        GuardianSetMismatch,
        InvalidSchemeVerifiers,
        SchemeAccountFieldMismatch,
        SchemeVerifierNotExecutable,
    },
    scheme_governance_payloads::GovernancePayloadSetVerificationPolicy,
    scheme_policy::{
        check_governance_vaa_satisfies_policy,
        check_new_policy_is_valid,
        check_signed_by_current_guardian_set,
        GuardianSetSchemeSummary,
    },
    PayloadMessage,
};

const CORE_ACCOUNT_COUNT: usize = 9;

#[derive(FromAccounts)]
pub struct SetVerificationPolicy<'b> {
    pub payer: Mut<Signer<Info<'b>>>,
    pub bridge: Bridge<'b, { AccountState::Initialized }>,
    pub vaa: PayloadMessage<'b, GovernancePayloadSetVerificationPolicy>,
    pub posted_vaa_schemes: Info<'b>,
    pub verification_policy: Mut<Info<'b>>,
    pub current_guardian_set: GuardianSet<'b, { AccountState::Initialized }>,
    pub current_guardian_set_schemes: Info<'b>,
    pub claim: Mut<Claim<'b>>,
    pub system_program: Info<'b>,
}

#[derive(BorshDeserialize, BorshSerialize, Default)]
pub struct SetVerificationPolicyData {}

pub fn set_verification_policy(
    ctx: &ExecutionContext,
    accs: &mut SetVerificationPolicy,
    _data: SetVerificationPolicyData,
) -> Result<()> {
    verify_governance(&accs.vaa)?;
    check_system_program(&accs.system_program)?;
    let verification_policy_seeds = verification_policy_seeds();
    let stored_verification_policy = read_scheme_account::<VerificationPolicyData>(
        &accs.verification_policy,
        ctx.program_id,
        &verification_policy_seeds,
    )?;
    let current_policy = stored_verification_policy
        .as_stored()
        .cloned()
        .unwrap_or_else(VerificationPolicyData::initial);
    let posted_vaa_schemes = read_scheme_account::<PostedVAASchemesData>(
        &accs.posted_vaa_schemes,
        ctx.program_id,
        &posted_vaa_schemes_seeds(accs.vaa.info().key),
    )?
    .into_stored();
    check_governance_vaa_satisfies_policy(posted_vaa_schemes.as_ref(), &current_policy)?;
    let current_guardian_set_index = accs.bridge.guardian_set_index;
    check_signed_by_current_guardian_set(posted_vaa_schemes.as_ref(), current_guardian_set_index)?;

    accs.current_guardian_set.verify_derivation(
        ctx.program_id,
        &GuardianSetDerivationData {
            index: current_guardian_set_index,
        },
    )?;
    if accs.current_guardian_set.index != current_guardian_set_index {
        return Err(GuardianSetMismatch.into());
    }
    let current_guardian_set_schemes = read_scheme_account::<GuardianSetSchemesData>(
        &accs.current_guardian_set_schemes,
        ctx.program_id,
        &guardian_set_schemes_seeds(current_guardian_set_index),
    )?
    .into_stored();
    if let Some(current_guardian_set_schemes) = &current_guardian_set_schemes {
        if current_guardian_set_schemes.guardian_set_index != current_guardian_set_index {
            return Err(SchemeAccountFieldMismatch.into());
        }
    }
    let current_guardian_set_summary = GuardianSetSchemeSummary::of_guardian_set(
        current_guardian_set_schemes.as_ref(),
        &accs.current_guardian_set,
    )?;
    claim::consume(ctx, accs.payer.key, &mut accs.claim, &accs.vaa)?;

    check_new_policy_is_valid(
        &accs.vaa,
        current_policy.policy_index,
        current_guardian_set_summary.schemes,
    )?;
    let verifier_accounts = &ctx.accounts[CORE_ACCOUNT_COUNT..];
    if verifier_accounts.len() != accs.vaa.verifiers.len() {
        return Err(InvalidSchemeVerifiers.into());
    }
    for (verifier, verifier_account) in accs.vaa.verifiers.iter().zip(verifier_accounts) {
        if *verifier_account.key != verifier.program
            || verifier.program == *ctx.program_id
            || verifier.program == solana_system_interface::program::ID
        {
            return Err(InvalidSchemeVerifiers.into());
        }
        if !verifier_account.executable {
            return Err(SchemeVerifierNotExecutable.into());
        }
    }

    let bump = match &stored_verification_policy {
        StoredSchemeAccount::NoData { bump } => *bump,
        StoredSchemeAccount::Stored(stored) => stored.bump,
    };
    let new_policy = VerificationPolicyData {
        bump,
        policy_index: accs.vaa.policy_index,
        accepted: accs.vaa.accepted,
        required: accs.vaa.required,
        governance_required: accs.vaa.governance_required,
        verifiers: accs.vaa.verifiers.clone(),
    };
    match stored_verification_policy {
        StoredSchemeAccount::NoData { .. } => create_scheme_account(
            ctx,
            &accs.verification_policy,
            accs.payer.key,
            &verification_policy_seeds,
            &new_policy,
        ),
        StoredSchemeAccount::Stored(_) => {
            overwrite_scheme_account(ctx, &accs.verification_policy, accs.payer.key, &new_policy)
        }
    }
}

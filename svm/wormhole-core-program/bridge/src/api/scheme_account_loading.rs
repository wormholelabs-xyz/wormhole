//! Scheme accounts that existing instructions find by address in the account list (plan 6.1).

use solana_program::pubkey::Pubkey;
use solitaire::{
    ExecutionContext,
    Result,
};

use crate::{
    accounts::{
        posted_vaa_schemes::{
            posted_vaa_schemes_seeds,
            PostedVAASchemesData,
        },
        scheme_account_storage::find_and_read_scheme_account,
        verification_policy::{
            verification_policy_seeds,
            VerificationPolicyData,
        },
    },
    error::Error::{
        PostedVAASchemesAccountMissing,
        VerificationPolicyAccountMissing,
    },
    scheme_policy::check_governance_vaa_satisfies_policy,
};

pub fn load_verification_policy_from_account_list(
    ctx: &ExecutionContext,
) -> Result<VerificationPolicyData> {
    Ok(find_and_read_scheme_account::<VerificationPolicyData>(
        ctx.accounts,
        ctx.program_id,
        &verification_policy_seeds(),
        VerificationPolicyAccountMissing,
    )?
    .into_stored()
    .unwrap_or_else(VerificationPolicyData::initial))
}

pub fn load_posted_vaa_schemes_from_account_list(
    ctx: &ExecutionContext,
    posted_vaa: &Pubkey,
) -> Result<Option<PostedVAASchemesData>> {
    Ok(find_and_read_scheme_account::<PostedVAASchemesData>(
        ctx.accounts,
        ctx.program_id,
        &posted_vaa_schemes_seeds(posted_vaa),
        PostedVAASchemesAccountMissing,
    )?
    .into_stored())
}

/// Governance actions 1 to 4 (plan 7.6). Returns the current policy.
pub fn check_governance_vaa_from_account_list(
    ctx: &ExecutionContext,
    posted_vaa: &Pubkey,
) -> Result<VerificationPolicyData> {
    let verification_policy = load_verification_policy_from_account_list(ctx)?;
    let posted_vaa_schemes = load_posted_vaa_schemes_from_account_list(ctx, posted_vaa)?;
    check_governance_vaa_satisfies_policy(posted_vaa_schemes.as_ref(), &verification_policy)?;
    Ok(verification_policy)
}

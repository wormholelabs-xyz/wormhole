//! `post_vaa` with the scheme accounts: posts a VAA from an optional secp256k1 `SignatureSet` and
//! `SchemeSignatureSet`s, and records the schemes.

use solana_program::{
    account_info::AccountInfo,
    program_error::ProgramError,
    pubkey::Pubkey,
};
use solitaire::{
    processors::seeded::Seeded,
    CreationLamports::Exempt,
    *,
};

use crate::{
    accounts::{
        guardian_set_schemes::{
            guardian_set_schemes_seeds,
            GuardianSetSchemesData,
        },
        posted_vaa_schemes::{
            posted_vaa_schemes_seeds,
            PostedVAASchemesData,
            SchemeVerificationEpoch,
        },
        scheme_account_storage::{
            check_account_address,
            create_scheme_account,
            overwrite_scheme_account,
            parse_scheme_account_bytes,
            read_scheme_account,
            read_scheme_account_at_canonical_address,
            StoredSchemeAccount,
        },
        scheme_signature_set::{
            scheme_signature_set_seeds,
            SchemeSignatureSetData,
        },
        PostedVAADerivationData,
    },
    api::{
        post_vaa::{
            check_active,
            check_valid_sigs,
            vaa_body_bytes,
            PostVAA,
            PostVAAData,
        },
        scheme_account_loading::load_verification_policy_from_account_list,
    },
    error::Error::{
        GuardianCountMismatch,
        GuardianSetMismatch,
        InvalidSchemeAccountState,
        InvalidSchemeSignatureSetOrder,
        NoSignatureSetGiven,
        NoSignatureSetReachedQuorum,
        PostedVAASchemesAccountMissing,
        SchemeAccountFieldMismatch,
        SchemeNotInGuardianSet,
    },
    scheme_policy::{
        check_vaa_satisfies_policy,
        schemes_to_record_after_post,
        GuardianSetSchemeSummary,
    },
    scheme_types::{
        SchemeId,
        SchemeSet,
        VaaBodyHash,
    },
};

/// Accounts after the `PostVAA` accounts, the rent sysvar, the system program and the `VerificationPolicy`.
const GUARDIAN_SET_SCHEMES_ACCOUNT_INDEX: usize = 9;
const POSTED_VAA_SCHEMES_ACCOUNT_INDEX: usize = 10;
const FIRST_SCHEME_SIGNATURE_SET_ACCOUNT_INDEX: usize = 11;

/// More than 9 accounts selects this path; a call with exactly 9 accounts is the v1 call.
pub fn has_scheme_accounts(ctx: &ExecutionContext) -> bool {
    ctx.accounts.len() > GUARDIAN_SET_SCHEMES_ACCOUNT_INDEX
}

/// The schemes that reached quorum in this call, and the signature account `PostedVAA` names.
struct CountedSignatureSets {
    verified_schemes: SchemeSet,
    first_counted_signature_account: Option<Pubkey>,
}

impl CountedSignatureSets {
    fn count(&mut self, scheme_id: SchemeId, signature_account: &Pubkey) {
        self.verified_schemes = self.verified_schemes.with(scheme_id);
        if self.first_counted_signature_account.is_none() {
            self.first_counted_signature_account = Some(*signature_account);
        }
    }
}

pub fn post_vaa_with_scheme_accounts(
    ctx: &ExecutionContext,
    accs: &mut PostVAA,
    vaa: PostVAAData,
) -> Result<()> {
    if ctx.accounts.len() < FIRST_SCHEME_SIGNATURE_SET_ACCOUNT_INDEX {
        return Err(PostedVAASchemesAccountMissing.into());
    }
    let guardian_set_schemes_account = &ctx.accounts[GUARDIAN_SET_SCHEMES_ACCOUNT_INDEX];
    let posted_vaa_schemes_account = &ctx.accounts[POSTED_VAA_SCHEMES_ACCOUNT_INDEX];
    if !posted_vaa_schemes_account.is_writable {
        return Err(SolitaireError::InvalidMutability(
            *posted_vaa_schemes_account.key,
            false,
        ));
    }
    let guardian_set_index = vaa.guardian_set_index;
    let body_hash = VaaBodyHash::of_body(&vaa_body_bytes(&vaa)?);
    let posted_vaa_derivation = PostedVAADerivationData {
        payload_hash: body_hash.0.to_vec(),
    };
    accs.message
        .verify_derivation(ctx.program_id, &posted_vaa_derivation)?;
    accs.guardian_set
        .verify_derivation(ctx.program_id, &(&vaa).into())?;
    if accs.guardian_set.index != guardian_set_index {
        return Err(GuardianSetMismatch.into());
    }
    let posted_vaa_schemes_seeds = posted_vaa_schemes_seeds(accs.message.info().key);
    let (posted_vaa_schemes_address, posted_vaa_schemes_bump) =
        posted_vaa_schemes_seeds.find_address(ctx.program_id);
    check_account_address(posted_vaa_schemes_account, &posted_vaa_schemes_address)?;
    let stored_posted_vaa_schemes = read_scheme_account_at_canonical_address::<PostedVAASchemesData>(
        posted_vaa_schemes_account,
        ctx.program_id,
        posted_vaa_schemes_bump,
    )?;
    let verification_policy = load_verification_policy_from_account_list(ctx)?;
    let guardian_set_schemes = read_scheme_account::<GuardianSetSchemesData>(
        guardian_set_schemes_account,
        ctx.program_id,
        &guardian_set_schemes_seeds(guardian_set_index),
    )?
    .into_stored();
    if let Some(guardian_set_schemes) = &guardian_set_schemes {
        if guardian_set_schemes.guardian_set_index != guardian_set_index {
            return Err(SchemeAccountFieldMismatch.into());
        }
    }

    check_active(&accs.guardian_set, &accs.clock)?;
    let guardian_set_summary = GuardianSetSchemeSummary::of_guardian_set(
        guardian_set_schemes.as_ref(),
        &accs.guardian_set,
    )?;
    guardian_set_summary.check_legacy_keys_match(&accs.guardian_set)?;
    let guardian_count = guardian_set_summary.guardian_count.as_usize();
    let quorum = guardian_set_summary.guardian_count.quorum();

    let scheme_signature_accounts = &ctx.accounts[FIRST_SCHEME_SIGNATURE_SET_ACCOUNT_INDEX..];
    if accs.signature_set.is_none() && scheme_signature_accounts.is_empty() {
        return Err(NoSignatureSetGiven.into());
    }
    let mut counted = CountedSignatureSets {
        verified_schemes: SchemeSet::EMPTY,
        first_counted_signature_account: None,
    };

    if let Some(signature_set) = &accs.signature_set {
        check_valid_sigs(&accs.guardian_set, signature_set)?;
        if signature_set.hash != body_hash.0 {
            return Err(ProgramError::InvalidAccountData.into());
        }
        if signature_set.signatures.len() != guardian_count {
            return Err(GuardianCountMismatch.into());
        }
        let signature_count = signature_set
            .signatures
            .iter()
            .filter(|signed| **signed)
            .count();
        if signature_count >= quorum
            && verification_policy.accepts(SchemeId::SECP256K1)
            && guardian_set_summary.schemes.contains(SchemeId::SECP256K1)
        {
            counted.count(SchemeId::SECP256K1, signature_set.info().key);
        }
    }

    let mut previous_scheme_id: Option<SchemeId> = None;
    for signature_account in scheme_signature_accounts {
        let signature_set = read_scheme_signature_set(
            signature_account,
            ctx.program_id,
            &body_hash,
            guardian_set_index,
        )?;
        if let Some(previous_scheme_id) = previous_scheme_id {
            if signature_set.scheme_id <= previous_scheme_id {
                return Err(InvalidSchemeSignatureSetOrder.into());
            }
        }
        previous_scheme_id = Some(signature_set.scheme_id);
        if !guardian_set_summary
            .schemes
            .contains(signature_set.scheme_id)
        {
            return Err(SchemeNotInGuardianSet.into());
        }
        if signature_set.verified_guardians.len() != guardian_count {
            return Err(GuardianCountMismatch.into());
        }
        let verifier_is_current = verification_policy.verifier_for(signature_set.scheme_id)
            == Some(signature_set.verifier_program);
        if verifier_is_current
            && signature_set.verified_guardian_count() >= quorum
            && verification_policy.accepts(signature_set.scheme_id)
        {
            counted.count(signature_set.scheme_id, signature_account.key);
        }
    }
    let first_counted_signature_account = counted
        .first_counted_signature_account
        .ok_or(NoSignatureSetReachedQuorum)?;

    let posted_vaa_exists = accs.message.is_initialized();
    let post_epoch = SchemeVerificationEpoch {
        guardian_set_index,
        policy_index: verification_policy.policy_index,
    };
    let recorded_schemes = schemes_to_record_after_post(
        posted_vaa_exists,
        stored_posted_vaa_schemes.as_stored(),
        post_epoch,
        counted.verified_schemes,
    )?;
    check_vaa_satisfies_policy(recorded_schemes, &verification_policy)?;

    if !posted_vaa_exists {
        accs.message.nonce = vaa.nonce;
        accs.message.emitter_chain = vaa.emitter_chain;
        accs.message.emitter_address = vaa.emitter_address;
        accs.message.sequence = vaa.sequence;
        accs.message.consistency_level = vaa.consistency_level;
        accs.message.vaa_version = vaa.version;
        accs.message.vaa_time = vaa.timestamp;
        accs.message.vaa_signature_account = first_counted_signature_account;
        accs.message.submission_time = accs.clock.unix_timestamp as u32;
        accs.message.payload = vaa.payload;
        accs.message
            .create(&posted_vaa_derivation, ctx, accs.payer.key, Exempt)?;
    }

    let posted_vaa_schemes = PostedVAASchemesData {
        bump: posted_vaa_schemes_bump,
        guardian_set_index,
        policy_index: verification_policy.policy_index,
        verified_schemes: recorded_schemes,
    };
    match stored_posted_vaa_schemes {
        StoredSchemeAccount::NoData { .. } => create_scheme_account(
            ctx,
            posted_vaa_schemes_account,
            accs.payer.key,
            &posted_vaa_schemes_seeds,
            &posted_vaa_schemes,
        ),
        StoredSchemeAccount::Stored(_) => overwrite_scheme_account(
            ctx,
            posted_vaa_schemes_account,
            accs.payer.key,
            &posted_vaa_schemes,
        ),
    }
}

/// The address must derive from this body hash, this guardian set and the stored scheme.
fn read_scheme_signature_set(
    signature_account: &AccountInfo,
    program_id: &Pubkey,
    body_hash: &VaaBodyHash,
    guardian_set_index: u32,
) -> Result<SchemeSignatureSetData> {
    if signature_account.owner != program_id {
        return Err(InvalidSchemeAccountState.into());
    }
    let signature_set =
        parse_scheme_account_bytes::<SchemeSignatureSetData>(&signature_account.try_borrow_data()?)
            .ok_or(InvalidSchemeAccountState)?;
    let expected_address =
        scheme_signature_set_seeds(body_hash, guardian_set_index, signature_set.scheme_id)
            .address_with_bump(program_id, signature_set.bump)?;
    check_account_address(signature_account, &expected_address)?;
    if signature_set.body_hash != *body_hash
        || signature_set.guardian_set_index != guardian_set_index
    {
        return Err(SchemeAccountFieldMismatch.into());
    }
    Ok(signature_set)
}

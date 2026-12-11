use solitaire::*;

use crate::{
    accounts::{
        vaa_digest,
        AttestationDerivationData,
        GuardianAccounts,
        GuardianAccountsDerivationData,
        GuardianSet,
        GuardianSetDerivationData,
        SignatureSet,
    },
    api::post_vaa::check_active,
    error::Error::{
        GuardianSetMismatch,
        InvalidHash,
        NotGuardianAccount,
    },
};
use solana_program::sysvar::clock::Clock;
use solitaire::{
    processors::seeded::Seeded,
    CreationLamports::Exempt,
};

#[derive(FromAccounts)]
pub struct Attest<'b> {
    /// Payer for creating the attestation account, if it does not exist yet.
    pub payer: Mut<Signer<Info<'b>>>,

    /// The guardian's attesting account: `guardian_accounts.accounts[guardian_index]`. A keypair, or
    /// a program-derived address signing through `invoke_signed`.
    pub attester: Signer<Info<'b>>,

    /// Guardian set the attestation is for. It must be active.
    pub guardian_set: GuardianSet<'b, { AccountState::Initialized }>,

    /// Attesting accounts of the guardian set. Only guardian sets created by a guardian account set
    /// upgrade have them.
    pub guardian_accounts: GuardianAccounts<'b, { AccountState::Initialized }>,

    /// Attestation account: a signature set at the PDA for the guardian set index and VAA digest.
    pub signature_set: Mut<SignatureSet<'b, { AccountState::MaybeInitialized }>>,

    /// Clock used to check the guardian set's expiry.
    pub clock: Sysvar<'b, Clock>,
}

#[derive(Default, BorshSerialize, BorshDeserialize)]
pub struct AttestData {
    /// Index of the attesting guardian in the guardian set.
    pub guardian_index: u8,

    /// keccak256 of the VAA body, as stored in a signature set and used to derive the PostedVAA.
    /// The guardian attests its VAA digest, keccak256(hash), just as `VerifySignatures` takes this
    /// hash as the secp256k1 message whose digest the guardians signed.
    pub hash: [u8; 32],
}

/// Records that the guardian at `guardian_index` attests the VAA digest keccak256(`hash`), where
/// `hash` is keccak256 of the VAA body.
///
/// The attestation account is a signature set, so once a quorum of guardians has attested, `PostVAA`
/// posts the VAA from it exactly as from a signature set filled by `VerifySignatures`.
pub fn attest(ctx: &ExecutionContext, accs: &mut Attest, data: AttestData) -> Result<()> {
    let guardian_set_index = accs.guardian_set.index;

    accs.guardian_set.verify_derivation(
        ctx.program_id,
        &GuardianSetDerivationData {
            index: guardian_set_index,
        },
    )?;
    accs.guardian_accounts.verify_derivation(
        ctx.program_id,
        &GuardianAccountsDerivationData {
            index: guardian_set_index,
        },
    )?;

    let derivation = AttestationDerivationData {
        guardian_set_index,
        digest: vaa_digest(&data.hash),
    };
    accs.signature_set
        .verify_derivation(ctx.program_id, &derivation)?;

    check_active(&accs.guardian_set, &accs.clock)?;

    // The caller must be the guardian's attesting account.
    match accs
        .guardian_accounts
        .accounts
        .get(data.guardian_index as usize)
    {
        Some(account) if account == &accs.attester.key.to_bytes() => {}
        _ => return Err(NotGuardianAccount.into()),
    }

    // Both accounts are created together from the same upgrade, so their lengths match; check anyway
    // so that the index is always in bounds of the signature set.
    let num_guardians = accs.guardian_set.keys.len();
    if accs.guardian_accounts.accounts.len() != num_guardians {
        return Err(GuardianSetMismatch.into());
    }

    if !accs.signature_set.is_initialized() {
        accs.signature_set.signatures = vec![false; num_guardians];
        accs.signature_set.hash = data.hash;
        accs.signature_set.guardian_set_index = guardian_set_index;
        accs.signature_set.signatures[data.guardian_index as usize] = true;
        accs.signature_set
            .create(&derivation, ctx, accs.payer.key, Exempt)?;
    } else {
        // Implied by the derivation; checked as defense in depth.
        if accs.signature_set.guardian_set_index != guardian_set_index
            || accs.signature_set.signatures.len() != num_guardians
        {
            return Err(GuardianSetMismatch.into());
        }
        if accs.signature_set.hash != data.hash {
            return Err(InvalidHash.into());
        }
        accs.signature_set.signatures[data.guardian_index as usize] = true;
    }

    Ok(())
}

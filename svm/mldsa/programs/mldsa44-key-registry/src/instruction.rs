use solana_ml_dsa::ml_dsa_44::{PUBLIC_KEY_LEN, SIGNATURE_LEN, Signature, VerifyingKey};

use crate::{
    error::KeyRegistryError,
    state::{KEY_COMMITMENT_LEN, KeyCommitment},
};

pub const ALLOCATE_PREPARED_KEY_ACCOUNT_TAG: u8 = 0;
pub const PREPARE_PUBLISHED_KEY_TAG: u8 = 1;
pub const VERIFY_DIGEST_SIGNATURE_TAG: u8 = 2;

pub const VAA_DIGEST_LEN: usize = 32;
pub const PREFIXED_VAA_DIGEST_LEN: usize = 32;
/// VAA prefix of the Guardian Signer whitepaper (0009), for post-quantum schemes only.
pub const VAA_DIGEST_PREFIX: &[u8; 35] = b"vaa_digest_00000000000000000000000|";

/// The VAA signing digest, `keccak256(keccak256(body))`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct VaaDigest([u8; VAA_DIGEST_LEN]);

impl VaaDigest {
    pub const fn from_bytes(bytes: [u8; VAA_DIGEST_LEN]) -> Self {
        Self(bytes)
    }

    pub const fn as_bytes(&self) -> &[u8; VAA_DIGEST_LEN] {
        &self.0
    }

    /// The message a `SchemeMLDSA44` signature covers.
    pub fn to_prefixed_digest(&self) -> PrefixedVaaDigest {
        PrefixedVaaDigest(solana_keccak_hasher::hashv(&[VAA_DIGEST_PREFIX, &self.0]).to_bytes())
    }
}

/// `keccak256(VAA_DIGEST_PREFIX ‖ digest)`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PrefixedVaaDigest([u8; PREFIXED_VAA_DIGEST_LEN]);

impl PrefixedVaaDigest {
    pub const fn as_bytes(&self) -> &[u8; PREFIXED_VAA_DIGEST_LEN] {
        &self.0
    }
}

pub enum KeyRegistryInstruction<'a> {
    /// Accounts: payer (signer, writable), prepared key (writable), System Program.
    AllocatePreparedKeyAccount { commitment: KeyCommitment },
    /// Accounts: prepared key (writable).
    PreparePublishedKey { public_key: &'a VerifyingKey<false> },
    /// Accounts: prepared key.
    VerifyDigestSignature {
        commitment: KeyCommitment,
        digest: VaaDigest,
        signature: &'a Signature,
    },
}

impl<'a> KeyRegistryInstruction<'a> {
    /// Every instruction has one exact length.
    pub fn from_instruction_data(instruction_data: &'a [u8]) -> Result<Self, KeyRegistryError> {
        let (&tag, body) = instruction_data
            .split_first()
            .ok_or(KeyRegistryError::InstructionDataLengthMismatch)?;
        match tag {
            ALLOCATE_PREPARED_KEY_ACCOUNT_TAG => {
                let commitment: [u8; KEY_COMMITMENT_LEN] = body
                    .try_into()
                    .map_err(|_| KeyRegistryError::InstructionDataLengthMismatch)?;
                Ok(Self::AllocatePreparedKeyAccount {
                    commitment: KeyCommitment::from_bytes(commitment),
                })
            }
            PREPARE_PUBLISHED_KEY_TAG => {
                let public_key = VerifyingKey::<false>::ref_from_bytes(body)
                    .map_err(|_| KeyRegistryError::InstructionDataLengthMismatch)?;
                Ok(Self::PreparePublishedKey { public_key })
            }
            VERIFY_DIGEST_SIGNATURE_TAG => {
                let (commitment, digest_and_signature) = body
                    .split_first_chunk::<KEY_COMMITMENT_LEN>()
                    .ok_or(KeyRegistryError::InstructionDataLengthMismatch)?;
                let (digest, signature) = digest_and_signature
                    .split_first_chunk::<VAA_DIGEST_LEN>()
                    .ok_or(KeyRegistryError::InstructionDataLengthMismatch)?;
                Ok(Self::VerifyDigestSignature {
                    commitment: KeyCommitment::from_bytes(*commitment),
                    digest: VaaDigest::from_bytes(*digest),
                    signature: Signature::ref_from_bytes(signature)
                        .map_err(|_| KeyRegistryError::InstructionDataLengthMismatch)?,
                })
            }
            _ => Err(KeyRegistryError::UnknownInstructionTag),
        }
    }
}

pub fn encode_allocate_prepared_key_account(commitment: &KeyCommitment) -> Vec<u8> {
    [
        &[ALLOCATE_PREPARED_KEY_ACCOUNT_TAG][..],
        commitment.as_bytes(),
    ]
    .concat()
}

pub fn encode_prepare_published_key(public_key: &[u8; PUBLIC_KEY_LEN]) -> Vec<u8> {
    [&[PREPARE_PUBLISHED_KEY_TAG][..], public_key].concat()
}

pub fn encode_verify_digest_signature(
    commitment: &KeyCommitment,
    digest: &VaaDigest,
    signature: &[u8; SIGNATURE_LEN],
) -> Vec<u8> {
    [
        &[VERIFY_DIGEST_SIGNATURE_TAG][..],
        commitment.as_bytes(),
        digest.as_bytes(),
        signature,
    ]
    .concat()
}

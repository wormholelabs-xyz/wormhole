//! Verified guardians of one scheme for one VAA body and guardian set; the counterpart of `SignatureSet`.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use solana_program::pubkey::Pubkey;

use crate::{
    accounts::scheme_account_storage::{
        SchemeAccountData,
        SchemeAccountSeeds,
    },
    scheme_types::{
        SchemeId,
        VaaBodyHash,
    },
};

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct SchemeSignatureSetData {
    pub bump: u8,
    pub body_hash: VaaBodyHash,
    pub guardian_set_index: u32,
    pub scheme_id: SchemeId,
    /// The verifier that set the bits.
    pub verifier_program: Pubkey,
    /// One entry per guardian of the set.
    pub verified_guardians: Vec<bool>,
}

impl SchemeAccountData for SchemeSignatureSetData {
    const DISCRIMINATOR: [u8; 8] = *b"SCHSIGST";

    fn bump(&self) -> u8 {
        self.bump
    }
}

pub fn scheme_signature_set_seeds(
    body_hash: &VaaBodyHash,
    guardian_set_index: u32,
    scheme_id: SchemeId,
) -> SchemeAccountSeeds {
    SchemeAccountSeeds::new(vec![
        b"SchemeSignatureSet".to_vec(),
        body_hash.0.to_vec(),
        guardian_set_index.to_be_bytes().to_vec(),
        vec![scheme_id.get()],
    ])
}

impl SchemeSignatureSetData {
    pub fn verified_guardian_count(&self) -> usize {
        self.verified_guardians
            .iter()
            .filter(|verified| **verified)
            .count()
    }
}

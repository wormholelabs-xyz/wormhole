//! Per-scheme key commitments of a guardian set (`SchemeState.sol` guardian set schemes).

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};

use crate::{
    accounts::scheme_account_storage::{
        SchemeAccountData,
        SchemeAccountSeeds,
    },
    scheme_types::{
        GuardianCount,
        KeyCommitment,
        SchemeId,
        SchemeSet,
    },
};

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct SchemeKeyCommitments {
    pub scheme_id: SchemeId,
    pub commitments: Vec<KeyCommitment>,
}

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct GuardianSetSchemesData {
    pub bump: u8,
    pub guardian_set_index: u32,
    pub schemes: SchemeSet,
    pub guardian_count: GuardianCount,
    /// Strictly ascending scheme IDs, one entry per scheme of `schemes`.
    pub scheme_key_commitments: Vec<SchemeKeyCommitments>,
}

impl SchemeAccountData for GuardianSetSchemesData {
    const DISCRIMINATOR: [u8; 8] = *b"GSSCHEME";

    fn bump(&self) -> u8 {
        self.bump
    }
}

pub fn guardian_set_schemes_seeds(guardian_set_index: u32) -> SchemeAccountSeeds {
    SchemeAccountSeeds::new(vec![
        b"GuardianSetSchemes".to_vec(),
        guardian_set_index.to_be_bytes().to_vec(),
    ])
}

impl GuardianSetSchemesData {
    pub fn commitment_of(&self, scheme_id: SchemeId, guardian_index: u8) -> Option<KeyCommitment> {
        self.scheme_key_commitments
            .iter()
            .find(|scheme_keys| scheme_keys.scheme_id == scheme_id)
            .and_then(|scheme_keys| scheme_keys.commitments.get(usize::from(guardian_index)))
            .copied()
    }
}

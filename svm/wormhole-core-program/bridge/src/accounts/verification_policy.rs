//! The verification policy (`SchemeState.sol` policy); one account per core.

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
        SchemeSet,
    },
};

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct SchemeVerifier {
    pub scheme_id: SchemeId,
    pub program: Pubkey,
}

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct VerificationPolicyData {
    pub bump: u8,
    pub policy_index: u64,
    pub accepted: SchemeSet,
    pub required: SchemeSet,
    pub governance_required: SchemeSet,
    /// Strictly ascending scheme IDs; one per accepted non-native scheme.
    pub verifiers: Vec<SchemeVerifier>,
}

impl SchemeAccountData for VerificationPolicyData {
    const DISCRIMINATOR: [u8; 8] = *b"VPOLICY_";

    fn bump(&self) -> u8 {
        self.bump
    }
}

pub fn verification_policy_seeds() -> SchemeAccountSeeds {
    SchemeAccountSeeds::new(vec![b"VerificationPolicy".to_vec()])
}

impl VerificationPolicyData {
    /// The policy before any `SetVerificationPolicy` (`Getters.sol`): index 0, secp256k1 only.
    pub fn initial() -> VerificationPolicyData {
        VerificationPolicyData {
            bump: 0,
            policy_index: 0,
            accepted: SchemeSet::SECP256K1,
            required: SchemeSet::EMPTY,
            governance_required: SchemeSet::SECP256K1,
            verifiers: Vec::new(),
        }
    }

    pub fn accepts(&self, scheme_id: SchemeId) -> bool {
        self.accepted.contains(scheme_id)
    }

    pub fn verifier_for(&self, scheme_id: SchemeId) -> Option<Pubkey> {
        self.verifiers
            .iter()
            .find(|verifier| verifier.scheme_id == scheme_id)
            .map(|verifier| verifier.program)
    }
}

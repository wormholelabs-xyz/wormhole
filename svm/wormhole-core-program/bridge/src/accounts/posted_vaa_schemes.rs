//! The schemes that verified a posted VAA, and the epoch they were verified in (plan 7.4).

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
    scheme_types::SchemeSet,
};

#[derive(Clone, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct PostedVAASchemesData {
    pub bump: u8,
    pub guardian_set_index: u32,
    pub policy_index: u64,
    pub verified_schemes: SchemeSet,
}

impl SchemeAccountData for PostedVAASchemesData {
    const DISCRIMINATOR: [u8; 8] = *b"PVAASCHM";

    fn bump(&self) -> u8 {
        self.bump
    }
}

pub fn posted_vaa_schemes_seeds(posted_vaa: &Pubkey) -> SchemeAccountSeeds {
    SchemeAccountSeeds::new(vec![
        b"PostedVAASchemes".to_vec(),
        posted_vaa.to_bytes().to_vec(),
    ])
}

/// The `(guardian set, policy)` under which scheme bits were verified.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SchemeVerificationEpoch {
    pub guardian_set_index: u32,
    pub policy_index: u64,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum EpochOrder {
    Same,
    Newer,
    OlderOrIncomparable,
}

impl SchemeVerificationEpoch {
    /// Newer: neither component is lower and at least one is higher.
    pub fn order_against(self, recorded: SchemeVerificationEpoch) -> EpochOrder {
        if self == recorded {
            EpochOrder::Same
        } else if self.guardian_set_index >= recorded.guardian_set_index
            && self.policy_index >= recorded.policy_index
        {
            EpochOrder::Newer
        } else {
            EpochOrder::OlderOrIncomparable
        }
    }
}

impl PostedVAASchemesData {
    pub fn epoch(&self) -> SchemeVerificationEpoch {
        SchemeVerificationEpoch {
            guardian_set_index: self.guardian_set_index,
            policy_index: self.policy_index,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn epoch(guardian_set_index: u32, policy_index: u64) -> SchemeVerificationEpoch {
        SchemeVerificationEpoch {
            guardian_set_index,
            policy_index,
        }
    }

    #[test]
    fn epoch_order_follows_the_plan_table() {
        let recorded = epoch(2, 3);
        assert_eq!(epoch(2, 3).order_against(recorded), EpochOrder::Same);
        assert_eq!(epoch(3, 3).order_against(recorded), EpochOrder::Newer);
        assert_eq!(epoch(2, 4).order_against(recorded), EpochOrder::Newer);
        assert_eq!(epoch(3, 4).order_against(recorded), EpochOrder::Newer);
        assert_eq!(
            epoch(1, 3).order_against(recorded),
            EpochOrder::OlderOrIncomparable
        );
        assert_eq!(
            epoch(2, 2).order_against(recorded),
            EpochOrder::OlderOrIncomparable
        );
        assert_eq!(
            epoch(1, 4).order_against(recorded),
            EpochOrder::OlderOrIncomparable
        );
        assert_eq!(
            epoch(3, 2).order_against(recorded),
            EpochOrder::OlderOrIncomparable
        );
    }
}

//! GuardianAccounts holds, for a guardian set created by a guardian account set upgrade, the Solana
//! account each guardian attests from. The guardian at index `i` of the set attests by signing an
//! `Attest` instruction with `accounts[i]`, either as a keypair or as a program-derived address
//! through `invoke_signed`.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use serde::{
    Deserialize,
    Serialize,
};
use solitaire::{
    processors::seeded::{
        Seeded,
        SingleOwned,
    },
    AccountOwner,
    AccountState,
    Data,
    Owned,
};

pub type GuardianAccounts<'b, const State: AccountState> = Data<'b, GuardianAccountsData, { State }>;

#[derive(Default, BorshSerialize, BorshDeserialize, Serialize, Deserialize)]
pub struct GuardianAccountsData {
    /// Index of the guardian set these accounts belong to.
    pub index: u32,

    /// Attesting account of each guardian, in guardian index order.
    pub accounts: Vec<[u8; 32]>,
}

/// GuardianAccounts PDAs are indexed by the guardian set index.
pub struct GuardianAccountsDerivationData {
    pub index: u32,
}

impl<'a, const State: AccountState> Seeded<&GuardianAccountsDerivationData>
    for GuardianAccounts<'a, { State }>
{
    fn seeds(data: &GuardianAccountsDerivationData) -> Vec<Vec<u8>> {
        vec![
            "GuardianAccounts".as_bytes().to_vec(),
            data.index.to_be_bytes().to_vec(),
        ]
    }
}

impl Owned for GuardianAccountsData {
    fn owner(&self) -> AccountOwner {
        AccountOwner::This
    }
}

impl SingleOwned for GuardianAccountsData {
}

//! PostedMessage

use borsh::{
    BorshDeserialize,
    BorshSerialize,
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

pub type SignatureSet<'b, const State: AccountState> = Data<'b, SignatureSetData, { State }>;

#[derive(Default, BorshSerialize, BorshDeserialize)]
pub struct SignatureSetData {
    /// Signatures of validators
    pub signatures: Vec<bool>,

    /// Hash of the data
    pub hash: [u8; 32],

    /// Index of the guardian set
    pub guardian_set_index: u32,
}

impl Owned for SignatureSetData {
    fn owner(&self) -> AccountOwner {
        AccountOwner::This
    }
}

impl SingleOwned for SignatureSetData {
}

/// A signature set created by `Attest` lives at a PDA instead of a keypair: one per guardian set and
/// VAA digest, keccak256(keccak256(body)), the same digest guardians sign and attest on every chain.
/// `signatures[i]` records that guardian `i` attested the digest. Its `hash` is keccak256(body), as
/// in any signature set, so the account is consumed by `PostVAA` exactly like a signature set filled
/// by `VerifySignatures`.
pub struct AttestationDerivationData {
    pub guardian_set_index: u32,
    pub digest: [u8; 32],
}

impl<'a, const State: AccountState> Seeded<&AttestationDerivationData>
    for SignatureSet<'a, { State }>
{
    fn seeds(data: &AttestationDerivationData) -> Vec<Vec<u8>> {
        vec![
            "Attestation".as_bytes().to_vec(),
            data.guardian_set_index.to_be_bytes().to_vec(),
            data.digest.to_vec(),
        ]
    }
}

/// The VAA digest of a VAA body hash: keccak256(hash), where hash = keccak256(body).
pub fn vaa_digest(hash: &[u8; 32]) -> [u8; 32] {
    use sha3::Digest;
    let mut h = sha3::Keccak256::default();
    h.update(hash);
    h.finalize().into()
}

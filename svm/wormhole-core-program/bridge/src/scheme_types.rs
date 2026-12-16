//! Domain types of the signature schemes (whitepaper 0018). Each type checks its invariant at construction.

use borsh::{
    BorshDeserialize,
    BorshSerialize,
};
use std::{
    convert::TryFrom,
    io::{
        Error as IoError,
        ErrorKind,
        Read,
        Write,
    },
    num::NonZeroU8,
};

/// `SchemeID`: 0 is invalid.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct SchemeId(NonZeroU8);

impl SchemeId {
    pub const SECP256K1: SchemeId = SchemeId::from_nonzero_constant(1);
    pub const MLDSA44: SchemeId = SchemeId::from_nonzero_constant(2);

    const fn from_nonzero_constant(scheme_id: u8) -> SchemeId {
        match NonZeroU8::new(scheme_id) {
            Some(scheme_id) => SchemeId(scheme_id),
            None => panic!("scheme 0"),
        }
    }

    pub fn new(scheme_id: u8) -> Option<SchemeId> {
        NonZeroU8::new(scheme_id).map(SchemeId)
    }

    pub fn get(self) -> u8 {
        self.0.get()
    }

    /// Schemes the core verifies without a verifier program.
    pub fn is_native(self) -> bool {
        self == SchemeId::SECP256K1
    }
}

fn invalid_data(reason: &str) -> IoError {
    IoError::new(ErrorKind::InvalidData, reason)
}

impl BorshSerialize for SchemeId {
    fn serialize<W: Write>(&self, writer: &mut W) -> std::io::Result<()> {
        writer.write_all(&[self.get()])
    }
}

impl BorshDeserialize for SchemeId {
    fn deserialize_reader<R: Read>(reader: &mut R) -> std::io::Result<Self> {
        let scheme_id = u8::deserialize_reader(reader)?;
        SchemeId::new(scheme_id).ok_or_else(|| invalid_data("scheme 0"))
    }
}

pub const SCHEME_SET_LEN: usize = 32;

/// Big-endian uint256 bitmap; bit n is SchemeID n. Construction rejects bit 0.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SchemeSet([u8; SCHEME_SET_LEN]);

impl SchemeSet {
    pub const EMPTY: SchemeSet = SchemeSet([0; SCHEME_SET_LEN]);
    pub const SECP256K1: SchemeSet = SchemeSet::single(SchemeId::SECP256K1);

    const fn bit_position(scheme_id: SchemeId) -> (usize, u8) {
        let scheme_id = scheme_id.0.get();
        (
            SCHEME_SET_LEN - 1 - (scheme_id / 8) as usize,
            1 << (scheme_id % 8),
        )
    }

    pub const fn single(scheme_id: SchemeId) -> SchemeSet {
        let (byte_index, mask) = SchemeSet::bit_position(scheme_id);
        let mut bitmap = [0; SCHEME_SET_LEN];
        bitmap[byte_index] = mask;
        SchemeSet(bitmap)
    }

    /// `None` if bit 0 is set.
    pub fn from_bitmap(bitmap: [u8; SCHEME_SET_LEN]) -> Option<SchemeSet> {
        if bitmap[SCHEME_SET_LEN - 1] & 1 != 0 {
            None
        } else {
            Some(SchemeSet(bitmap))
        }
    }

    pub fn to_bitmap(self) -> [u8; SCHEME_SET_LEN] {
        self.0
    }

    pub fn contains(self, scheme_id: SchemeId) -> bool {
        let (byte_index, mask) = SchemeSet::bit_position(scheme_id);
        self.0[byte_index] & mask != 0
    }

    pub fn with(self, scheme_id: SchemeId) -> SchemeSet {
        self.union(SchemeSet::single(scheme_id))
    }

    pub fn union(self, other: SchemeSet) -> SchemeSet {
        let mut bitmap = self.0;
        for (byte, other_byte) in bitmap.iter_mut().zip(other.0.iter()) {
            *byte |= other_byte;
        }
        SchemeSet(bitmap)
    }

    pub fn intersection(self, other: SchemeSet) -> SchemeSet {
        let mut bitmap = self.0;
        for (byte, other_byte) in bitmap.iter_mut().zip(other.0.iter()) {
            *byte &= other_byte;
        }
        SchemeSet(bitmap)
    }

    pub fn difference(self, other: SchemeSet) -> SchemeSet {
        let mut bitmap = self.0;
        for (byte, other_byte) in bitmap.iter_mut().zip(other.0.iter()) {
            *byte &= !other_byte;
        }
        SchemeSet(bitmap)
    }

    pub fn is_empty(self) -> bool {
        self == SchemeSet::EMPTY
    }

    pub fn is_subset_of(self, other: SchemeSet) -> bool {
        self.intersection(other) == self
    }

    /// Ascending.
    pub fn scheme_ids(self) -> impl Iterator<Item = SchemeId> {
        (1..=u8::MAX)
            .filter_map(SchemeId::new)
            .filter(move |scheme_id| self.contains(*scheme_id))
    }
}

impl BorshSerialize for SchemeSet {
    fn serialize<W: Write>(&self, writer: &mut W) -> std::io::Result<()> {
        writer.write_all(&self.0)
    }
}

impl BorshDeserialize for SchemeSet {
    fn deserialize_reader<R: Read>(reader: &mut R) -> std::io::Result<Self> {
        let mut bitmap = [0; SCHEME_SET_LEN];
        reader.read_exact(&mut bitmap)?;
        SchemeSet::from_bitmap(bitmap).ok_or_else(|| invalid_data("scheme 0 in a scheme set"))
    }
}

/// `keccak256` of a guardian public key (`sdk/vaa/schemes.go`).
#[derive(Clone, Copy, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct KeyCommitment(pub [u8; 32]);

impl KeyCommitment {
    /// For `SchemeSecp256k1`: the Ethereum address, `commitment[12..]`.
    pub fn secp256k1_address(&self) -> [u8; 20] {
        let mut address = [0; 20];
        address.copy_from_slice(&self.0[12..]);
        address
    }
}

pub const MLDSA44_SIGNATURE_LEN: usize = 2420;

/// FIPS 204 ML-DSA-44 signature. On the heap: the SBF stack frame is 4 KiB.
#[derive(Clone, PartialEq, Eq)]
pub struct MlDsa44Signature(Box<[u8; MLDSA44_SIGNATURE_LEN]>);

impl MlDsa44Signature {
    pub fn as_bytes(&self) -> &[u8; MLDSA44_SIGNATURE_LEN] {
        &self.0
    }
}

impl From<[u8; MLDSA44_SIGNATURE_LEN]> for MlDsa44Signature {
    fn from(signature: [u8; MLDSA44_SIGNATURE_LEN]) -> Self {
        MlDsa44Signature(Box::new(signature))
    }
}

/// Exactly `MLDSA44_SIGNATURE_LEN` raw bytes.
impl BorshSerialize for MlDsa44Signature {
    fn serialize<W: Write>(&self, writer: &mut W) -> std::io::Result<()> {
        writer.write_all(&self.0[..])
    }
}

impl BorshDeserialize for MlDsa44Signature {
    fn deserialize_reader<R: Read>(reader: &mut R) -> std::io::Result<Self> {
        let mut signature = vec![0u8; MLDSA44_SIGNATURE_LEN].into_boxed_slice();
        reader.read_exact(&mut signature)?;
        let signature = <Box<[u8; MLDSA44_SIGNATURE_LEN]>>::try_from(signature)
            .map_err(|_| invalid_data("ML-DSA-44 signature length"))?;
        Ok(MlDsa44Signature(signature))
    }
}

#[allow(deprecated)]
fn keccak256(parts: &[&[u8]]) -> [u8; 32] {
    solana_program::keccak::hashv(parts).to_bytes()
}

/// `keccak256(body)`: the `PostedVAA` seed and `SignatureSet.hash`.
#[derive(Clone, Copy, Debug, PartialEq, Eq, BorshSerialize, BorshDeserialize)]
pub struct VaaBodyHash(pub [u8; 32]);

impl VaaBodyHash {
    pub fn of_body(body: &[u8]) -> VaaBodyHash {
        VaaBodyHash(keccak256(&[body]))
    }

    pub fn signing_digest(&self) -> VaaSigningDigest {
        VaaSigningDigest(keccak256(&[&self.0]))
    }
}

/// `keccak256(keccak256(body))`: the digest the guardians sign. Only built from a `VaaBodyHash`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct VaaSigningDigest([u8; 32]);

impl VaaSigningDigest {
    pub fn as_bytes(&self) -> &[u8; 32] {
        &self.0
    }
}

/// Size of a guardian set, shared by all its schemes; 0 is invalid.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct GuardianCount(NonZeroU8);

impl GuardianCount {
    pub fn new(guardian_count: u8) -> Option<GuardianCount> {
        NonZeroU8::new(guardian_count).map(GuardianCount)
    }

    pub fn from_key_count(key_count: usize) -> Option<GuardianCount> {
        u8::try_from(key_count).ok().and_then(GuardianCount::new)
    }

    pub fn get(self) -> u8 {
        self.0.get()
    }

    pub fn as_usize(self) -> usize {
        usize::from(self.0.get())
    }

    /// The formula of `post_vaa`; equals ⌊2n/3⌋+1 (`Messages.sol` `quorum`).
    pub fn quorum(self) -> usize {
        let guardian_count = self.as_usize();
        let guardian_count_tenths = (guardian_count * 10) / 3;
        (guardian_count_tenths * 2) / 10 + 1
    }
}

impl BorshSerialize for GuardianCount {
    fn serialize<W: Write>(&self, writer: &mut W) -> std::io::Result<()> {
        writer.write_all(&[self.get()])
    }
}

impl BorshDeserialize for GuardianCount {
    fn deserialize_reader<R: Read>(reader: &mut R) -> std::io::Result<Self> {
        GuardianCount::new(u8::deserialize_reader(reader)?)
            .ok_or_else(|| invalid_data("zero guardians"))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scheme(scheme_id: u8) -> SchemeId {
        SchemeId::new(scheme_id).unwrap()
    }

    #[test]
    fn quorum_equals_two_thirds_floor_plus_one_for_every_guardian_count() {
        for guardian_count in 1..=u8::MAX {
            let expected = usize::from(guardian_count) * 2 / 3 + 1;
            assert_eq!(
                GuardianCount::new(guardian_count).unwrap().quorum(),
                expected,
                "{guardian_count} guardians"
            );
        }
    }

    #[test]
    fn zero_guardians_and_scheme_zero_are_unconstructible() {
        assert!(GuardianCount::new(0).is_none());
        assert!(GuardianCount::from_key_count(0).is_none());
        assert!(GuardianCount::from_key_count(256).is_none());
        assert!(SchemeId::new(0).is_none());
        assert!(SchemeId::try_from_slice(&[0]).is_err());
        assert!(GuardianCount::try_from_slice(&[0]).is_err());
    }

    #[test]
    fn scheme_set_uses_the_sdk_vaa_big_endian_bitmap() {
        let both = SchemeSet::SECP256K1.with(SchemeId::MLDSA44);
        let mut expected = [0u8; 32];
        expected[31] = 0x06;
        assert_eq!(both.to_bitmap(), expected);
        let high = SchemeSet::single(scheme(255));
        assert_eq!(high.to_bitmap()[0], 0x80);
        assert_eq!(
            both.scheme_ids().collect::<Vec<_>>(),
            vec![SchemeId::SECP256K1, SchemeId::MLDSA44]
        );
    }

    #[test]
    fn scheme_set_with_bit_zero_is_rejected() {
        let mut bitmap = [0u8; 32];
        bitmap[31] = 0x07;
        assert!(SchemeSet::from_bitmap(bitmap).is_none());
        assert!(SchemeSet::try_from_slice(&bitmap).is_err());
    }

    #[test]
    fn scheme_set_algebra() {
        let secp256k1 = SchemeSet::SECP256K1;
        let mldsa44 = SchemeSet::single(SchemeId::MLDSA44);
        let both = secp256k1.union(mldsa44);
        assert!(secp256k1.is_subset_of(both));
        assert!(!both.is_subset_of(secp256k1));
        assert!(SchemeSet::EMPTY.is_subset_of(secp256k1));
        assert!(secp256k1.intersection(mldsa44).is_empty());
        assert!(both.contains(SchemeId::MLDSA44));
        assert_eq!(both.difference(secp256k1), mldsa44);
    }

    #[test]
    fn mldsa44_signature_borsh_has_exactly_2420_bytes() {
        let bytes: Vec<u8> = (0..MLDSA44_SIGNATURE_LEN).map(|i| i as u8).collect();
        let signature = MlDsa44Signature::try_from_slice(&bytes).unwrap();
        assert_eq!(&signature.as_bytes()[..], &bytes[..]);
        assert_eq!(borsh::to_vec(&signature).unwrap(), bytes);
        assert!(MlDsa44Signature::try_from_slice(&bytes[1..]).is_err());
        let mut long = bytes.clone();
        long.push(0);
        assert!(MlDsa44Signature::try_from_slice(&long).is_err());
    }

    #[test]
    fn signing_digest_is_the_hash_of_the_body_hash() {
        let body_hash = VaaBodyHash::of_body(b"body");
        assert_eq!(
            body_hash.signing_digest().as_bytes(),
            &keccak256(&[&keccak256(&[b"body"])])
        );
    }

    #[test]
    fn secp256k1_address_is_the_last_twenty_commitment_bytes() {
        let mut commitment = [0u8; 32];
        commitment[12..].copy_from_slice(&[0xab; 20]);
        assert_eq!(KeyCommitment(commitment).secp256k1_address(), [0xab; 20]);
    }
}

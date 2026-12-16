//! Signature schemes, guardian set key commitments and the verification policy
//! (see whitepapers/0018_post_quantum_cryptography.md).

// The parser, shared with the bridges, defines secp256k1's
pub use crate::state::{
    SCHEME_SECP256K1,
    SECP256K1_SIGNATURE_LEN,
};
use {
    crate::byte_utils::ByteUtils,
    near_sdk::{
        env,
        near,
    },
};

// SchemeIDs. SchemeID 0 is reserved and invalid.

/// FIPS 204 ML-DSA-65, pure mode with the empty context string, over the
/// 32-byte message keccak256(VAA_DIGEST_PREFIX || digest).
pub const SCHEME_MLDSA65: u8 = 3;

pub const MLDSA65_SIGNATURE_LEN: usize = 3309;
pub const MLDSA65_PUBLIC_KEY_LEN: usize = 1952;

/// The prefix of a SchemeMLDSA65 VAA signature: Guardians sign
/// keccak256(VAA_DIGEST_PREFIX || digest), with the empty context string (see
/// whitepapers 0009 and 0018).
pub const VAA_DIGEST_PREFIX: &[u8] = b"vaa_digest_00000000000000000000000|";

/// A set of SchemeIDs, encoded as a uint256 bitmap in which bit n is SchemeID n
#[near(serializers = [borsh])]
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Schemes(pub [u8; 32]);

impl Schemes {
    pub const EMPTY: Schemes = Schemes([0; 32]);

    pub const fn of(scheme_id: u8) -> Self {
        let mut b = [0; 32];
        b[31 - (scheme_id / 8) as usize] = 1 << (scheme_id % 8);
        Schemes(b)
    }

    pub fn contains(&self, scheme_id: u8) -> bool {
        self.0[31 - (scheme_id / 8) as usize] & (1 << (scheme_id % 8)) != 0
    }

    pub fn insert(&mut self, scheme_id: u8) {
        self.0[31 - (scheme_id / 8) as usize] |= 1 << (scheme_id % 8);
    }

    pub fn is_empty(&self) -> bool {
        self.0 == [0; 32]
    }

    pub const fn union(&self, other: &Schemes) -> Schemes {
        let mut b = [0; 32];
        let mut i = 0;
        while i < 32 {
            b[i] = self.0[i] | other.0[i];
            i += 1;
        }
        Schemes(b)
    }

    /// The schemes in `self` that are not in `other`
    pub fn difference(&self, other: &Schemes) -> Schemes {
        let mut b = [0; 32];
        for (i, v) in b.iter_mut().enumerate() {
            *v = self.0[i] & !other.0[i];
        }
        Schemes(b)
    }

    pub fn is_subset(&self, other: &Schemes) -> bool {
        self.difference(other).is_empty()
    }

    /// The SchemeIDs in ascending order
    pub fn ids(&self) -> Vec<u8> {
        (0..=255u8).filter(|id| self.contains(*id)).collect()
    }

    pub fn from_ids(ids: &[u8]) -> Self {
        let mut s = Schemes::EMPTY;
        for id in ids {
            s.insert(*id);
        }
        s
    }
}

pub const SCHEMES_SECP256K1: Schemes = Schemes::of(SCHEME_SECP256K1);
pub const SCHEMES_MLDSA65: Schemes = Schemes::of(SCHEME_MLDSA65);
/// Schemes that Core verifies itself. NEAR has no verifiers: a verifier would be
/// another contract, and calling it is asynchronous, which `verify_vaa` and the
/// bridges' verification cannot wait for. Every accepted scheme is therefore
/// native, and a scheme is known to NEAR only if it is native.
pub const SCHEMES_NATIVE: Schemes = SCHEMES_SECP256K1.union(&SCHEMES_MLDSA65);

/// The key commitments of a guardian set created by GuardianSetUpgradeV2.
/// Sets created by the original guardian set upgrade (action 2) or by
/// `boot_wormhole` have none, and only have secp256k1 keys.
#[near(serializers = [borsh])]
pub struct GuardianSetKeys {
    pub num_guardians: u8,
    /// In strictly ascending SchemeID order, including schemes NEAR cannot verify
    pub schemes:       Vec<SchemeKeys>,
}

impl GuardianSetKeys {
    pub fn schemes(&self) -> Schemes {
        let mut s = Schemes::EMPTY;
        for k in &self.schemes {
            s.insert(k.scheme_id);
        }
        s
    }

    pub fn commitments(&self, scheme_id: u8) -> Option<&Vec<[u8; 32]>> {
        self.schemes
            .iter()
            .find(|k| k.scheme_id == scheme_id)
            .map(|k| &k.commitments)
    }
}

#[near(serializers = [borsh])]
#[derive(Clone)]
pub struct SchemeKeys {
    pub scheme_id:   u8,
    /// One commitment per guardian, in guardian index order
    pub commitments: Vec<[u8; 32]>,
}

#[near(serializers = [borsh])]
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct VerificationPolicy {
    pub index:               u64,
    pub accepted:            Schemes,
    pub required:            Schemes,
    /// Schemes in which governance VAAs must also reach quorum
    pub governance_required: Schemes,
}

impl VerificationPolicy {
    /// The initial policy: accept secp256k1 and require it for governance,
    /// which matches the behavior before VAA v2
    pub fn initial() -> Self {
        VerificationPolicy {
            index:               0,
            accepted:            SCHEMES_SECP256K1,
            required:            Schemes::EMPTY,
            governance_required: SCHEMES_SECP256K1,
        }
    }
}

/// The payload of a GuardianSetUpgradeV2 (action 6) after the module, action
/// and chain
pub struct GuardianSetUpgradeV2 {
    pub new_guardian_set_index: u32,
    pub keys:                   GuardianSetKeys,
}

impl GuardianSetUpgradeV2 {
    pub fn parse(data: &[u8]) -> Self {
        let new_guardian_set_index = data.get_u32(0);
        let num_guardians = data.get_u8(4);
        let num_schemes = data.get_u8(5);
        let mut pos = 6;

        let mut schemes = Vec::with_capacity(num_schemes as usize);
        let mut last_scheme_id = 0;
        for _ in 0..num_schemes {
            let scheme_id = data.get_u8(pos);
            pos += 1;
            // Strictly ascending, which also excludes SchemeID 0
            if scheme_id <= last_scheme_id {
                env::panic_str("InvalidGuardianSetUpgradeV2");
            }
            last_scheme_id = scheme_id;

            let mut commitments = Vec::with_capacity(num_guardians as usize);
            for _ in 0..num_guardians {
                commitments.push(data.get_const_bytes::<32>(pos));
                pos += 32;
            }
            schemes.push(SchemeKeys {
                scheme_id,
                commitments,
            });
        }

        if pos != data.len() {
            env::panic_str("InvalidGuardianSetUpgradeV2");
        }

        GuardianSetUpgradeV2 {
            new_guardian_set_index,
            keys: GuardianSetKeys {
                num_guardians,
                schemes,
            },
        }
    }
}

/// The payload of a SetVerificationPolicy (action 7) after the module, action
/// and chain
pub struct SetVerificationPolicy {
    pub policy:    VerificationPolicy,
    /// (SchemeID, verifier) in strictly ascending SchemeID order
    pub verifiers: Vec<(u8, [u8; 32])>,
}

impl SetVerificationPolicy {
    pub fn parse(data: &[u8]) -> Self {
        let index = data.get_u64(0);
        let accepted = Schemes(data.get_const_bytes::<32>(8));
        let required = Schemes(data.get_const_bytes::<32>(40));
        let governance_required = Schemes(data.get_const_bytes::<32>(72));
        let num_verifiers = data.get_u8(104);
        let mut pos = 105;

        let mut verifiers = Vec::with_capacity(num_verifiers as usize);
        let mut last_scheme_id = 0;
        for _ in 0..num_verifiers {
            let scheme_id = data.get_u8(pos);
            // Strictly ascending, which also excludes SchemeID 0
            if scheme_id <= last_scheme_id {
                env::panic_str("InvalidSetVerificationPolicy");
            }
            last_scheme_id = scheme_id;
            verifiers.push((scheme_id, data.get_const_bytes::<32>(pos + 1)));
            pos += 33;
        }

        if pos != data.len() {
            env::panic_str("InvalidSetVerificationPolicy");
        }

        SetVerificationPolicy {
            policy: VerificationPolicy {
                index,
                accepted,
                required,
                governance_required,
            },
            verifiers,
        }
    }
}

/// The message SchemeMLDSA65 signs for a VAA signing digest
pub fn mldsa65_vaa_message(digest: &[u8]) -> Vec<u8> {
    let mut m = Vec::with_capacity(VAA_DIGEST_PREFIX.len() + digest.len());
    m.extend_from_slice(VAA_DIGEST_PREFIX);
    m.extend_from_slice(digest);
    env::keccak256(&m)
}

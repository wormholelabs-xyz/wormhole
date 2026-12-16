// SPDX-License-Identifier: Apache 2

/// This module implements the key commitments of a guardian set created by
/// `GuardianSetUpgradeV2`: for each scheme in the upgrade, one 32-byte
/// commitment per guardian (see whitepapers/0018_post_quantum_cryptography.md).
///
/// Guardian sets created by the original guardian set upgrade, or when Wormhole
/// is set up, have none, and only have secp256k1 keys: the addresses in their
/// `GuardianSet`.
module wormhole::guardian_set_keys {
    use std::vector::{Self};

    use wormhole::bytes32::{Bytes32};
    use wormhole::verification_policy::{Self};

    /// The guardian set has no keys for this scheme.
    const E_NO_KEYS_FOR_SCHEME: u64 = 0;

    struct GuardianSetKeys has store, drop {
        num_guardians: u8,
        /// In strictly ascending order, including schemes that Sui does not
        /// verify, whose commitments are kept so that every chain's guardian
        /// set index advances together.
        scheme_ids: vector<u8>,
        /// Per scheme in `scheme_ids`, one commitment per guardian, in guardian
        /// index order.
        commitments: vector<vector<Bytes32>>
    }

    /// Create new `GuardianSetKeys`. `wormhole::update_guardian_set_v2` checks
    /// the encoding.
    public fun new(
        num_guardians: u8,
        scheme_ids: vector<u8>,
        commitments: vector<vector<Bytes32>>
    ): GuardianSetKeys {
        GuardianSetKeys { num_guardians, scheme_ids, commitments }
    }

    public fun num_guardians(self: &GuardianSetKeys): u64 {
        (self.num_guardians as u64)
    }

    public fun scheme_ids(self: &GuardianSetKeys): vector<u8> {
        self.scheme_ids
    }

    /// The schemes with keys, as a bitmap.
    public fun schemes(self: &GuardianSetKeys): u256 {
        verification_policy::from_ids(self.scheme_ids)
    }

    /// The commitments of one scheme, in guardian index order.
    public fun commitments(self: &GuardianSetKeys, scheme_id: u8): &vector<Bytes32> {
        let (found, i) = vector::index_of(&self.scheme_ids, &scheme_id);
        assert!(found, E_NO_KEYS_FOR_SCHEME);
        vector::borrow(&self.commitments, i)
    }
}

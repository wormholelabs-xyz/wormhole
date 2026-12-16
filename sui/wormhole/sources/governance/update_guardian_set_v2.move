// SPDX-License-Identifier: Apache 2

/// This module implements handling the `GuardianSetUpgradeV2` governance action
/// (action 6): a new guardian set with one key commitment per guardian for each
/// signature scheme (see whitepapers/0018_post_quantum_cryptography.md). As
/// with the original upgrade, the previous guardian set's expiration time is
/// set, for all schemes at once.
///
/// Commitments of schemes that Sui cannot verify are kept, so that every
/// chain's guardian set index advances together. The secp256k1 address of each
/// guardian is the last 20 bytes of its secp256k1 commitment.
module wormhole::update_guardian_set_v2 {
    use std::vector::{Self};
    use sui::clock::{Clock};

    use wormhole::bytes::{Self};
    use wormhole::bytes32::{Self, Bytes32};
    use wormhole::cursor::{Self};
    use wormhole::governance_message::{Self, DecreeTicket, DecreeReceipt};
    use wormhole::guardian::{Self, Guardian};
    use wormhole::guardian_set::{Self};
    use wormhole::guardian_set_keys::{Self, GuardianSetKeys};
    use wormhole::state::{Self, State, LatestOnly};
    use wormhole::verification_policy::{Self};

    /// The new guardian set has no guardians.
    const E_NO_GUARDIANS: u64 = 0;
    /// Guardian set index is not incremented from last known guardian set.
    const E_NON_INCREMENTAL_GUARDIAN_SETS: u64 = 1;
    /// Schemes are not in strictly ascending SchemeID order.
    const E_INVALID_SCHEME_ORDER: u64 = 2;
    /// An accepted scheme has no keys in the new guardian set: to retire a
    /// scheme, governance first stops accepting it.
    const E_MISSING_KEYS_FOR_ACCEPTED_SCHEME: u64 = 3;

    /// Specific governance payload ID (action) for GuardianSetUpgradeV2.
    const ACTION_UPDATE_GUARDIAN_SET_V2: u8 = 6;

    struct GovernanceWitness has drop {}

    /// Event reflecting a Guardian Set update.
    struct GuardianSetAdded has drop, copy {
        new_index: u32,
        scheme_ids: vector<u8>
    }

    struct UpdateGuardianSetV2 {
        new_index: u32,
        keys: GuardianSetKeys
    }

    /// GuardianSetUpgradeV2 is chain independent: its target chain is 0.
    public fun authorize_governance(
        wormhole_state: &State
    ): DecreeTicket<GovernanceWitness> {
        governance_message::authorize_verify_global(
            GovernanceWitness {},
            state::governance_chain(wormhole_state),
            state::governance_contract(wormhole_state),
            state::governance_module(),
            ACTION_UPDATE_GUARDIAN_SET_V2
        )
    }

    /// Redeem governance VAA to update the current Guardian set with a new
    /// set of key commitments.
    ///
    /// NOTE: This method is guarded by a minimum build version check. This
    /// method could break backward compatibility on an upgrade.
    public fun update_guardian_set_v2(
        wormhole_state: &mut State,
        receipt: DecreeReceipt<GovernanceWitness>,
        the_clock: &Clock
    ): u32 {
        // This capability ensures that the current build version is used.
        let latest_only = state::assert_latest_only(wormhole_state);

        let payload =
            governance_message::take_payload(
                state::borrow_mut_consumed_vaas(&latest_only, wormhole_state),
                receipt
            );

        handle_update_guardian_set_v2(
            &latest_only,
            wormhole_state,
            payload,
            the_clock
        )
    }

    fun handle_update_guardian_set_v2(
        latest_only: &LatestOnly,
        wormhole_state: &mut State,
        governance_payload: vector<u8>,
        the_clock: &Clock
    ): u32 {
        let UpdateGuardianSetV2 { new_index, keys } =
            deserialize(governance_payload);

        // Every new guardian set index must be incremental from the last known
        // guardian set.
        assert!(
            new_index == state::guardian_set_index(wormhole_state) + 1,
            E_NON_INCREMENTAL_GUARDIAN_SETS
        );

        // Guard against an accidental upgrade to an empty guardian set.
        assert!(guardian_set_keys::num_guardians(&keys) > 0, E_NO_GUARDIANS);

        // Every accepted scheme must keep keys.
        let policy = state::verification_policy(wormhole_state);
        assert!(
            verification_policy::is_subset(
                verification_policy::accepted(&policy),
                guardian_set_keys::schemes(&keys)
            ),
            E_MISSING_KEYS_FOR_ACCEPTED_SCHEME
        );

        // The secp256k1 address of each guardian is commitment[12:]. A set
        // without secp256k1 keys has no addresses.
        let guardians = vector::empty<Guardian>();
        let secp256k1 = verification_policy::scheme_secp256k1();
        if (
            verification_policy::contains(
                guardian_set_keys::schemes(&keys),
                secp256k1
            )
        ) {
            let commitments = guardian_set_keys::commitments(&keys, secp256k1);
            let (i, n) = (0, vector::length(commitments));
            while (i < n) {
                let commitment = bytes32::to_bytes(*vector::borrow(commitments, i));
                vector::push_back(
                    &mut guardians,
                    guardian::new(vector::copy_range(&commitment, 12, 32))
                );
                i = i + 1;
            };
        };

        // Expire the existing guardian set.
        state::expire_guardian_set(latest_only, wormhole_state, the_clock);

        // And store the new one.
        let scheme_ids = guardian_set_keys::scheme_ids(&keys);
        state::add_new_guardian_set(
            latest_only,
            wormhole_state,
            guardian_set::new(new_index, guardians)
        );
        state::add_guardian_set_keys(latest_only, wormhole_state, new_index, keys);

        sui::event::emit(GuardianSetAdded { new_index, scheme_ids });

        new_index
    }

    fun deserialize(payload: vector<u8>): UpdateGuardianSetV2 {
        let cur = cursor::new(payload);
        let new_index = bytes::take_u32_be(&mut cur);
        let num_guardians = bytes::take_u8(&mut cur);
        let num_schemes = bytes::take_u8(&mut cur);

        let scheme_ids = vector::empty();
        let commitments = vector::empty<vector<Bytes32>>();
        let last_scheme_id = 0;
        let i = 0;
        while (i < num_schemes) {
            // Strictly ascending, which also excludes SchemeID 0.
            let scheme_id = bytes::take_u8(&mut cur);
            assert!(scheme_id > last_scheme_id, E_INVALID_SCHEME_ORDER);
            last_scheme_id = scheme_id;

            let scheme_commitments = vector::empty();
            let j = 0;
            while (j < num_guardians) {
                vector::push_back(
                    &mut scheme_commitments,
                    bytes32::take_bytes(&mut cur)
                );
                j = j + 1;
            };
            vector::push_back(&mut scheme_ids, scheme_id);
            vector::push_back(&mut commitments, scheme_commitments);
            i = i + 1;
        };
        cursor::destroy_empty(cur);

        UpdateGuardianSetV2 {
            new_index,
            keys: guardian_set_keys::new(num_guardians, scheme_ids, commitments)
        }
    }

    #[test_only]
    public fun action(): u8 {
        ACTION_UPDATE_GUARDIAN_SET_V2
    }
}

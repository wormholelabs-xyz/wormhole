// SPDX-License-Identifier: Apache 2

/// This module implements handling the `SetVerificationPolicy` governance
/// action (action 7), which sets this chain's complete verification policy
/// (see whitepapers/0018_post_quantum_cryptography.md).
///
/// Sui verifies every scheme it accepts natively, so a policy names no
/// verifiers: a verifier would be another package, and Move cannot call a
/// package chosen at runtime.
module wormhole::set_verification_policy {
    use wormhole::bytes::{Self};
    use wormhole::bytes32::{Self};
    use wormhole::cursor::{Self};
    use wormhole::governance_message::{Self, DecreeTicket, DecreeReceipt};
    use wormhole::state::{Self, State};
    use wormhole::verification_policy::{Self, VerificationPolicy, contains, is_subset};

    /// The policy index is not greater than the current policy's.
    const E_POLICY_INDEX_MUST_INCREASE: u64 = 0;
    /// No scheme is accepted, or SchemeID 0 is.
    const E_INVALID_ACCEPTED_SCHEMES: u64 = 1;
    /// A required scheme is not accepted.
    const E_REQUIRED_SCHEMES_MUST_BE_ACCEPTED: u64 = 2;
    /// A governance-required scheme is not accepted.
    const E_GOVERNANCE_REQUIRED_SCHEMES_MUST_BE_ACCEPTED: u64 = 3;
    /// An accepted scheme is one that Sui cannot verify.
    const E_UNKNOWN_SCHEME: u64 = 4;
    /// The policy names a verifier, and Sui has none.
    const E_VERIFIER_FOR_NATIVE_OR_UNACCEPTED_SCHEME: u64 = 5;
    /// An accepted scheme has no keys in the current guardian set.
    const E_ACCEPTED_SCHEME_HAS_NO_KEYS: u64 = 6;
    /// Verifiers are not in strictly ascending SchemeID order.
    const E_INVALID_VERIFIER_ORDER: u64 = 7;

    /// Specific governance payload ID (action) for SetVerificationPolicy.
    const ACTION_SET_VERIFICATION_POLICY: u8 = 7;

    struct GovernanceWitness has drop {}

    /// Event reflecting a new verification policy.
    struct VerificationPolicySet has drop, copy {
        index: u64,
        accepted: vector<u8>,
        required: vector<u8>,
        governance_required: vector<u8>
    }

    /// SetVerificationPolicy is chain specific: its target chain is Sui's.
    public fun authorize_governance(
        wormhole_state: &State
    ): DecreeTicket<GovernanceWitness> {
        governance_message::authorize_verify_local(
            GovernanceWitness {},
            state::governance_chain(wormhole_state),
            state::governance_contract(wormhole_state),
            state::governance_module(),
            ACTION_SET_VERIFICATION_POLICY
        )
    }

    /// Redeem governance VAA to set this chain's verification policy. Returns
    /// the policy's index.
    ///
    /// NOTE: This method is guarded by a minimum build version check. This
    /// method could break backward compatibility on an upgrade.
    public fun set_verification_policy(
        wormhole_state: &mut State,
        receipt: DecreeReceipt<GovernanceWitness>
    ): u64 {
        // This capability ensures that the current build version is used.
        let latest_only = state::assert_latest_only(wormhole_state);

        let payload =
            governance_message::take_payload(
                state::borrow_mut_consumed_vaas(&latest_only, wormhole_state),
                receipt
            );

        let (policy, num_verifiers) = deserialize(payload);
        let accepted = verification_policy::accepted(&policy);
        let required = verification_policy::required(&policy);
        let governance_required =
            verification_policy::governance_required(&policy);

        // Policies never go backwards, but may skip ahead.
        let current = state::verification_policy(wormhole_state);
        assert!(
            verification_policy::index(&policy) > verification_policy::index(&current),
            E_POLICY_INDEX_MUST_INCREASE
        );

        // SchemeID 0 is invalid. Since required and governance-required must
        // be subsets of accepted, it is excluded from them too.
        assert!(
            accepted != 0 && !contains(accepted, 0),
            E_INVALID_ACCEPTED_SCHEMES
        );
        assert!(
            is_subset(required, accepted),
            E_REQUIRED_SCHEMES_MUST_BE_ACCEPTED
        );
        assert!(
            is_subset(governance_required, accepted),
            E_GOVERNANCE_REQUIRED_SCHEMES_MUST_BE_ACCEPTED
        );

        // Every accepted scheme must be known to this chain, which means
        // native, and so has no verifier.
        assert!(
            is_subset(accepted, verification_policy::native_schemes()),
            E_UNKNOWN_SCHEME
        );
        assert!(num_verifiers == 0, E_VERIFIER_FOR_NATIVE_OR_UNACCEPTED_SCHEME);

        // Every accepted scheme must have keys in the current guardian set.
        let current_index = state::guardian_set_index(wormhole_state);
        assert!(
            is_subset(
                accepted,
                state::guardian_set_schemes(wormhole_state, current_index)
            ),
            E_ACCEPTED_SCHEME_HAS_NO_KEYS
        );

        state::set_verification_policy(&latest_only, wormhole_state, policy);

        let index = verification_policy::index(&policy);
        sui::event::emit(
            VerificationPolicySet {
                index,
                accepted: verification_policy::to_ids(accepted),
                required: verification_policy::to_ids(required),
                governance_required: verification_policy::to_ids(
                    governance_required
                )
            }
        );

        index
    }

    /// Returns the policy and its number of verifiers.
    fun deserialize(payload: vector<u8>): (VerificationPolicy, u64) {
        let cur = cursor::new(payload);
        let index = bytes::take_u64_be(&mut cur);
        let accepted = bytes::take_u256_be(&mut cur);
        let required = bytes::take_u256_be(&mut cur);
        let governance_required = bytes::take_u256_be(&mut cur);

        let num_verifiers = (bytes::take_u8(&mut cur) as u64);
        let last_scheme_id = 0;
        let i = 0;
        while (i < num_verifiers) {
            // Strictly ascending, which also excludes SchemeID 0.
            let scheme_id = bytes::take_u8(&mut cur);
            assert!(scheme_id > last_scheme_id, E_INVALID_VERIFIER_ORDER);
            last_scheme_id = scheme_id;
            bytes32::take_bytes(&mut cur);
            i = i + 1;
        };
        cursor::destroy_empty(cur);

        (
            verification_policy::new(index, accepted, required, governance_required),
            num_verifiers
        )
    }

    #[test_only]
    public fun action(): u8 {
        ACTION_SET_VERIFICATION_POLICY
    }
}

// SPDX-License-Identifier: Apache 2

/// Tests of VAA v2, the verification policy and SchemeMLDSA65 (see
/// whitepapers/0018_post_quantum_cryptography.md), with 7 Guardians (quorum
/// 5) and the fixtures of `wormhole::pqc_fixtures`, signed by Go's crypto/mldsa
/// and verified here by `sui::mldsa::mldsa65_verify`.
#[test_only]
module wormhole::pqc_tests {
    use std::vector::{Self};
    use sui::clock::{Clock};
    use sui::mldsa::{Self};
    use sui::test_scenario::{Self, Scenario};

    use wormhole::bytes::{Self};
    use wormhole::bytes32::{Self};
    use wormhole::governance_message::{Self};
    use wormhole::guardian_set_keys::{Self};
    use wormhole::pqc_fixtures as f;
    use wormhole::public_keys::{Self};
    use wormhole::set_fee::{Self};
    use wormhole::set_verification_policy::{Self};
    use wormhole::state::{Self, State};
    use wormhole::update_guardian_set::{Self};
    use wormhole::update_guardian_set_v2::{Self};
    use wormhole::vaa::{Self, VAA};
    use wormhole::verification_policy::{Self};
    use wormhole::wormhole_scenario::{
        person,
        return_clock,
        return_state,
        set_up_wormhole_with_guardians,
        take_clock,
        take_state
    };

    const SECP: u8 = 1;
    const MLDSA44: u8 = 2;
    const MLDSA: u8 = 3;

    /// The largest pure argument of a Sui transaction.
    const MAX_PURE_ARGUMENT_SIZE: u64 = 16384;

    ////////////////////////////////////////////////////////////////////////////
    //
    //  Helpers
    //
    ////////////////////////////////////////////////////////////////////////////

    /// Guardians 0 to 4, a quorum of 7.
    fun quorum(): vector<u8> {
        vector[0, 1, 2, 3, 4]
    }

    /// Guardians 2 to 6, another quorum.
    fun other_quorum(): vector<u8> {
        vector[2, 3, 4, 5, 6]
    }

    /// A VAA v1 of `body` signed by `signers`.
    fun v1(
        index: u32,
        body: vector<u8>,
        sigs: vector<vector<u8>>,
        signers: vector<u8>
    ): vector<u8> {
        let buf = vector[1];
        bytes::push_u32_be(&mut buf, index);
        bytes::push_u8(&mut buf, (vector::length(&signers) as u8));
        let i = 0;
        while (i < vector::length(&signers)) {
            let signer = *vector::borrow(&signers, i);
            vector::push_back(&mut buf, signer);
            vector::append(&mut buf, *vector::borrow(&sigs, (signer as u64)));
            i = i + 1;
        };
        vector::append(&mut buf, body);
        buf
    }

    /// A VAA v2 signature block of `scheme_id` signed by `signers`.
    fun block(
        scheme_id: u8,
        sigs: vector<vector<u8>>,
        signers: vector<u8>
    ): vector<u8> {
        let rest = vector[(vector::length(&signers) as u8)];
        let i = 0;
        while (i < vector::length(&signers)) {
            let signer = *vector::borrow(&signers, i);
            vector::push_back(&mut rest, signer);
            vector::append(&mut rest, *vector::borrow(&sigs, (signer as u64)));
            i = i + 1;
        };
        let buf = vector[scheme_id];
        bytes::push_u32_be(&mut buf, (vector::length(&rest) as u32));
        vector::append(&mut buf, rest);
        buf
    }

    /// A VAA v2 of `body` with `blocks`.
    fun v2(index: u32, body: vector<u8>, blocks: vector<vector<u8>>): vector<u8> {
        let buf = vector[2];
        bytes::push_u32_be(&mut buf, index);
        bytes::push_u8(&mut buf, (vector::length(&blocks) as u8));
        vector::append(&mut buf, vector::flatten(blocks));
        vector::append(&mut buf, body);
        buf
    }

    /// A VAA v1 of a fixture body signed by a quorum.
    fun v1_quorum(
        index: u32,
        body: vector<u8>,
        secp_sigs: vector<vector<u8>>
    ): vector<u8> {
        v1(index, body, secp_sigs, quorum())
    }

    /// A VAA v2 of a fixture body signed by a quorum in ML-DSA-65 only.
    fun v2_mldsa(
        index: u32,
        body: vector<u8>,
        mldsa_sigs: vector<vector<u8>>
    ): vector<u8> {
        v2(index, body, vector[block(MLDSA, mldsa_sigs, quorum())])
    }

    /// A VAA v2 of a fixture body signed by a quorum in both schemes.
    fun v2_both(
        index: u32,
        body: vector<u8>,
        secp_sigs: vector<vector<u8>>,
        mldsa_sigs: vector<vector<u8>>
    ): vector<u8> {
        v2(
            index,
            body,
            vector[
                block(SECP, secp_sigs, quorum()),
                block(MLDSA, mldsa_sigs, other_quorum())
            ]
        )
    }

    /// Sets up Wormhole with the 7 fixture Guardians as guardian set 0.
    fun set_up(): (Scenario, State, Clock) {
        let scenario = test_scenario::begin(person());
        set_up_wormhole_with_guardians(&mut scenario, 0, f::guardian_addresses());
        test_scenario::next_tx(&mut scenario, person());
        let worm_state = take_state(&scenario);
        let the_clock = take_clock(&mut scenario);
        (scenario, worm_state, the_clock)
    }

    fun tear_down(scenario: Scenario, worm_state: State, the_clock: Clock) {
        return_state(worm_state);
        return_clock(the_clock);
        test_scenario::end(scenario);
    }

    fun verify(worm_state: &State, buf: vector<u8>, the_clock: &Clock): VAA {
        vaa::parse_and_verify(worm_state, buf, the_clock)
    }

    fun update_guardian_set_v2(
        worm_state: &mut State,
        buf: vector<u8>,
        the_clock: &Clock
    ): u32 {
        let verified = vaa::parse_and_verify(worm_state, buf, the_clock);
        let ticket = update_guardian_set_v2::authorize_governance(worm_state);
        let receipt = governance_message::verify_vaa(worm_state, verified, ticket);
        update_guardian_set_v2::update_guardian_set_v2(worm_state, receipt, the_clock)
    }

    fun update_guardian_set(
        worm_state: &mut State,
        buf: vector<u8>,
        the_clock: &Clock
    ): u32 {
        let verified = vaa::parse_and_verify(worm_state, buf, the_clock);
        let ticket = update_guardian_set::authorize_governance(worm_state);
        let receipt = governance_message::verify_vaa(worm_state, verified, ticket);
        update_guardian_set::update_guardian_set(worm_state, receipt, the_clock)
    }

    fun set_policy(
        worm_state: &mut State,
        buf: vector<u8>,
        the_clock: &Clock
    ): u64 {
        let verified = vaa::parse_and_verify(worm_state, buf, the_clock);
        let ticket = set_verification_policy::authorize_governance(worm_state);
        let receipt = governance_message::verify_vaa(worm_state, verified, ticket);
        set_verification_policy::set_verification_policy(worm_state, receipt)
    }

    fun set_message_fee(
        worm_state: &mut State,
        buf: vector<u8>,
        the_clock: &Clock
    ): u64 {
        let verified = vaa::parse_and_verify(worm_state, buf, the_clock);
        let ticket = set_fee::authorize_governance(worm_state);
        let receipt = governance_message::verify_vaa(worm_state, verified, ticket);
        set_fee::set_fee(worm_state, receipt)
    }

    fun publish_keys(worm_state: &mut State) {
        let keys = f::mldsa65_public_keys();
        let commitments = f::mldsa65_commitments();
        let i = 0;
        while (i < vector::length(&keys)) {
            let commitment = public_keys::publish_mldsa65_public_key(
                worm_state,
                *vector::borrow(&keys, i)
            );
            assert!(bytes32::to_bytes(commitment) == *vector::borrow(&commitments, i), 0);
            i = i + 1;
        };
    }

    /// Guardian set 1 with secp256k1, ML-DSA-44 and ML-DSA-65 keys, the
    /// ML-DSA-65 keys published, and ML-DSA-65 accepted.
    fun accept_mldsa65(worm_state: &mut State, the_clock: &Clock) {
        assert!(
            update_guardian_set_v2(
                worm_state,
                v1_quorum(0, f::gsu2_set1(), f::gsu2_set1_secp256k1()),
                the_clock
            ) == 1,
            0
        );
        publish_keys(worm_state);
        assert!(
            set_policy(
                worm_state,
                v1_quorum(1, f::policy1_accept(), f::policy1_accept_secp256k1()),
                the_clock
            ) == 1,
            0
        );
    }

    /// From `accept_mldsa65`, through requiring ML-DSA-65 for governance and
    /// then for every VAA.
    fun require_mldsa65(worm_state: &mut State, the_clock: &Clock) {
        accept_mldsa65(worm_state, the_clock);
        set_policy(
            worm_state,
            v1_quorum(1, f::policy2_governance(), f::policy2_governance_secp256k1()),
            the_clock
        );
        set_policy(
            worm_state,
            v2_both(
                1,
                f::policy3_require(),
                f::policy3_require_secp256k1(),
                f::policy3_require_mldsa65()
            ),
            the_clock
        );
    }

    fun assert_policy(
        worm_state: &State,
        index: u64,
        accepted: vector<u8>,
        required: vector<u8>,
        governance_required: vector<u8>
    ) {
        let policy = state::verification_policy(worm_state);
        assert!(verification_policy::index(&policy) == index, 0);
        assert!(
            verification_policy::to_ids(verification_policy::accepted(&policy)) == accepted,
            0
        );
        assert!(
            verification_policy::to_ids(verification_policy::required(&policy)) == required,
            0
        );
        assert!(
            verification_policy::to_ids(
                verification_policy::governance_required(&policy)
            ) == governance_required,
            0
        );
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  sui::mldsa
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    /// The ML-DSA-65 vectors from Go's crypto/mldsa, through Sui's native
    /// function.
    fun test_mldsa65_vectors() {
        let keys = f::mldsa65_public_keys();
        let (i, n) = (0, f::num_mldsa65_vectors());
        while (i < n) {
            let (key, digest, msg, sig, valid) = f::mldsa65_vector(i);
            // M = keccak256(VAA_DIGEST_PREFIX || digest)
            let expected = b"vaa_digest_00000000000000000000000|";
            vector::append(&mut expected, digest);
            assert!(sui::hash::keccak256(&expected) == msg, 0);
            assert!(
                mldsa::mldsa65_verify(&sig, vector::borrow(&keys, key), &msg) == valid,
                i
            );
            i = i + 1;
        };
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  Parsing
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    fun test_parse_v1_and_v2() {
        let body = f::message();
        let secp = f::message_secp256k1();

        let (version, scheme_ids, indices) =
            vaa::parse_blocks_test_only(v1_quorum(0, body, secp));
        assert!(version == 1, 0);
        assert!(scheme_ids == vector[SECP], 0);
        assert!(indices == vector[quorum()], 0);

        let (version, scheme_ids, indices) = vaa::parse_blocks_test_only(
            v2_both(0, body, secp, f::message_mldsa65())
        );
        assert!(version == 2, 0);
        assert!(scheme_ids == vector[SECP, MLDSA], 0);
        assert!(indices == vector[quorum(), other_quorum()], 0);

        // An empty block, and no blocks at all
        let empty = vector[MLDSA44, 0, 0, 0, 1, 0];
        let (_, scheme_ids, _) = vaa::parse_blocks_test_only(v2(0, body, vector[empty]));
        assert!(scheme_ids == vector[MLDSA44], 0);
        let (_, scheme_ids, _) = vaa::parse_blocks_test_only(v2(0, body, vector[]));
        assert!(scheme_ids == vector[], 0);

        // Both versions have the same body, digest and payload.
        let (_, a) = vaa::parse_test_only(v1_quorum(0, body, secp));
        let (_, b) = vaa::parse_test_only(v2(0, body, vector[block(SECP, secp, other_quorum())]));
        assert!(vaa::digest(&a) == vaa::digest(&b), 0);
        assert!(vaa::payload(&a) == b"hello, post-quantum Sui", 0);
        assert!(vaa::emitter_chain(&a) == 2, 0);
        vaa::destroy(a);
        vaa::destroy(b);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_WRONG_VERSION)]
    fun test_cannot_parse_version_3() {
        let buf = v2(0, f::message(), vector[]);
        *vector::borrow_mut(&mut buf, 0) = 3;
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK_ORDER)]
    fun test_cannot_parse_blocks_out_of_order() {
        let buf = v2(
            0,
            f::message(),
            vector[
                block(MLDSA, f::message_mldsa65(), quorum()),
                block(SECP, f::message_secp256k1(), quorum())
            ]
        );
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK_ORDER)]
    fun test_cannot_parse_duplicate_blocks() {
        let block = block(SECP, f::message_secp256k1(), quorum());
        let buf = v2(0, f::message(), vector[block, block]);
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK_ORDER)]
    fun test_cannot_parse_scheme_0() {
        let buf = v2(0, f::message(), vector[vector[0, 0, 0, 0, 1, 0]]);
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK)]
    fun test_cannot_parse_block_of_wrong_length() {
        // One byte too long for its signatures
        let block = block(MLDSA44, vector[x"0102", x"0304"], vector[0, 1]);
        *vector::borrow_mut(&mut block, 4) = 8;
        let buf = v2(0, f::message(), vector[block]);
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK)]
    fun test_cannot_parse_block_beyond_vaa() {
        let block = block(MLDSA44, vector[x"0102"], vector[0]);
        *vector::borrow_mut(&mut block, 1) = 1;
        let buf = v2(0, f::message(), vector[block]);
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_BLOCK)]
    fun test_cannot_parse_secp256k1_signature_of_wrong_length() {
        let sigs = f::message_secp256k1();
        let i = 0;
        while (i < vector::length(&sigs)) {
            vector::push_back(vector::borrow_mut(&mut sigs, i), 0);
            i = i + 1;
        };
        let buf = v2(0, f::message(), vector[block(SECP, sigs, quorum())]);
        vaa::parse_blocks_test_only(buf);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NON_INCREASING_SIGNERS)]
    fun test_cannot_parse_non_increasing_signers() {
        let buf = v2(
            0,
            f::message(),
            vector[block(MLDSA, f::message_mldsa65(), vector[0, 1, 3, 2, 4])]
        );
        vaa::parse_blocks_test_only(buf);
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  The initial policy
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    fun test_initial_policy() {
        let (scenario, worm_state, the_clock) = set_up();
        assert_policy(&worm_state, 0, vector[SECP], vector[], vector[SECP]);
        assert!(state::guardian_set_schemes(&worm_state, 0) == 2, 0);
        assert!(state::guardian_set_size(&worm_state, 0) == 7, 0);

        let body = f::message();
        let secp = f::message_secp256k1();

        // VAA v1, and VAA v2 with a secp256k1 block
        vaa::destroy(verify(&worm_state, v1_quorum(0, body, secp), &the_clock));
        vaa::destroy(verify(
            &worm_state,
            v2(0, body, vector[block(SECP, secp, other_quorum())]),
            &the_clock
        ));

        // Blocks of schemes that are not accepted are never verified, even if
        // they are invalid.
        vaa::destroy(verify(
            &worm_state,
            v2(
                0,
                body,
                vector[
                    block(SECP, secp, quorum()),
                    block(MLDSA44, vector[x"00", x"00"], vector[0, 1]),
                    block(MLDSA, vector[x"00", x"00"], vector[0, 1])
                ]
            ),
            &the_clock
        ));

        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NO_QUORUM)]
    fun test_cannot_verify_mldsa65_before_accepted() {
        let (scenario, worm_state, the_clock) = set_up();
        vaa::destroy(verify(
            &worm_state,
            v2_mldsa(0, f::message(), f::message_mldsa65()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NO_QUORUM)]
    fun test_cannot_verify_without_quorum() {
        let (scenario, worm_state, the_clock) = set_up();
        vaa::destroy(verify(
            &worm_state,
            v2(0, f::message(), vector[block(SECP, f::message_secp256k1(), vector[0, 1, 2, 3])]),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_verify_v2_invalid_secp256k1_signature() {
        let (scenario, worm_state, the_clock) = set_up();
        // Guardian 1's signature as guardian 2's
        let sigs = f::message_secp256k1();
        *vector::borrow_mut(&mut sigs, 2) = *vector::borrow(&sigs, 1);
        vaa::destroy(verify(
            &worm_state,
            v2(0, f::message(), vector[block(SECP, sigs, quorum())]),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_REQUIRED_SCHEME_NOT_ACCEPTED)]
    fun test_cannot_require_scheme_not_accepted() {
        let (scenario, worm_state, the_clock) = set_up();
        vaa::destroy(vaa::parse_and_verify_with_required_schemes(
            &worm_state,
            v2_both(0, f::message(), f::message_secp256k1(), f::message_mldsa65()),
            vector[MLDSA],
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_ACCEPTED_SCHEME_HAS_NO_KEYS)]
    fun test_cannot_accept_scheme_without_keys() {
        let (scenario, worm_state, the_clock) = set_up();
        set_policy(
            &mut worm_state,
            v1_quorum(0, f::policy1_accept(), f::policy1_accept_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  Rolling out ML-DSA-65
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    fun test_roll_out_mldsa65() {
        let (scenario, worm_state, the_clock) = set_up();

        // GuardianSetUpgradeV2, with secp256k1, ML-DSA-44 and ML-DSA-65 keys
        accept_mldsa65(&mut worm_state, &the_clock);
        assert!(state::guardian_set_index(&worm_state) == 1, 0);
        assert!(
            verification_policy::to_ids(state::guardian_set_schemes(&worm_state, 1))
                == vector[SECP, MLDSA44, MLDSA],
            0
        );
        assert!(state::guardian_set_size(&worm_state, 1) == 7, 0);
        let keys = state::guardian_set_keys_at(&worm_state, 1);
        let commitments = guardian_set_keys::commitments(keys, MLDSA);
        assert!(
            bytes32::to_bytes(*vector::borrow(commitments, 6))
                == *vector::borrow(&f::mldsa65_commitments(), 6),
            0
        );
        assert_policy(&worm_state, 1, vector[SECP, MLDSA], vector[], vector[SECP]);

        // Either accepted scheme suffices.
        let body = f::message();
        let secp = f::message_secp256k1();
        let mldsa = f::message_mldsa65();
        vaa::destroy(verify(&worm_state, v1_quorum(1, body, secp), &the_clock));
        vaa::destroy(verify(&worm_state, v2_mldsa(1, body, mldsa), &the_clock));
        vaa::destroy(verify(
            &worm_state,
            v2(1, body, vector[block(MLDSA, mldsa, other_quorum())]),
            &the_clock
        ));
        vaa::destroy(verify(&worm_state, v2_both(1, body, secp, mldsa), &the_clock));

        // An integrator can require both.
        vaa::destroy(vaa::parse_and_verify_with_required_schemes(
            &worm_state,
            v2_both(1, body, secp, mldsa),
            vector[SECP, MLDSA],
            &the_clock
        ));

        // A VAA v2 with a quorum of ML-DSA-65 signatures exceeds a pure
        // argument, so a transaction passes it in chunks and flattens them.
        let buf = v2_mldsa(1, body, mldsa);
        let len = vector::length(&buf);
        assert!(len > MAX_PURE_ARGUMENT_SIZE, 0);
        let chunks = vector[];
        let start = 0;
        while (start < len) {
            let end = start + MAX_PURE_ARGUMENT_SIZE;
            if (end > len) {
                end = len;
            };
            vector::push_back(&mut chunks, vector::copy_range(&buf, start, end));
            start = end;
        };
        assert!(vector::length(&chunks) == 2, 0);
        let verified = verify(&worm_state, vector::flatten(chunks), &the_clock);
        assert!(vaa::payload(&verified) == b"hello, post-quantum Sui", 0);
        vaa::destroy(verified);

        // Require ML-DSA-65 for governance: a governance VAA must now reach
        // quorum in both schemes.
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy2_governance(), f::policy2_governance_secp256k1()),
            &the_clock
        );
        assert_policy(&worm_state, 2, vector[SECP, MLDSA], vector[], vector[SECP, MLDSA]);
        assert!(
            set_message_fee(
                &mut worm_state,
                v2_both(1, f::set_fee(), f::set_fee_secp256k1(), f::set_fee_mldsa65()),
                &the_clock
            ) == 7,
            0
        );
        assert!(state::message_fee(&worm_state) == 7, 0);
        // Other VAAs still need only one scheme.
        vaa::destroy(verify(&worm_state, v1_quorum(1, body, secp), &the_clock));

        // Require ML-DSA-65.
        set_policy(
            &mut worm_state,
            v2_both(
                1,
                f::policy3_require(),
                f::policy3_require_secp256k1(),
                f::policy3_require_mldsa65()
            ),
            &the_clock
        );
        assert_policy(&worm_state, 3, vector[SECP, MLDSA], vector[MLDSA], vector[SECP, MLDSA]);
        vaa::destroy(verify(&worm_state, v2_mldsa(1, body, mldsa), &the_clock));

        // Retire secp256k1, then upgrade to a guardian set without its keys.
        set_policy(
            &mut worm_state,
            v2_both(
                1,
                f::policy4_retire_secp(),
                f::policy4_retire_secp_secp256k1(),
                f::policy4_retire_secp_mldsa65()
            ),
            &the_clock
        );
        assert_policy(&worm_state, 4, vector[MLDSA], vector[MLDSA], vector[MLDSA]);
        assert!(
            update_guardian_set_v2(
                &mut worm_state,
                v2_mldsa(
                    1,
                    f::gsu2_set2_mldsa65_only(),
                    f::gsu2_set2_mldsa65_only_mldsa65()
                ),
                &the_clock
            ) == 2,
            0
        );
        assert!(state::guardian_set_schemes(&worm_state, 2) == 8, 0);
        assert!(state::guardian_set_size(&worm_state, 2) == 7, 0);

        // The keys are already published, so set 2 verifies at once, and set
        // 1 until it expires.
        vaa::destroy(verify(&worm_state, v2_mldsa(2, body, mldsa), &the_clock));
        vaa::destroy(verify(&worm_state, v2_mldsa(1, body, mldsa), &the_clock));

        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    fun test_disable_and_accept_again() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);

        set_policy(
            &mut worm_state,
            v2_both(
                1,
                f::policy4_disable_mldsa65(),
                f::policy4_disable_mldsa65_secp256k1(),
                f::policy4_disable_mldsa65_mldsa65()
            ),
            &the_clock
        );
        assert_policy(&worm_state, 4, vector[SECP], vector[], vector[SECP]);
        let body = f::message();
        vaa::destroy(verify(&worm_state, v1_quorum(1, body, f::message_secp256k1()), &the_clock));

        // Governance needs only secp256k1 again, to accept ML-DSA-65 again.
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy5_accept(), f::policy5_accept_secp256k1()),
            &the_clock
        );
        assert_policy(&worm_state, 5, vector[SECP, MLDSA], vector[], vector[SECP]);
        vaa::destroy(verify(&worm_state, v2_mldsa(1, body, f::message_mldsa65()), &the_clock));

        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NO_QUORUM)]
    fun test_cannot_verify_mldsa65_once_disabled() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);
        set_policy(
            &mut worm_state,
            v2_both(
                1,
                f::policy4_disable_mldsa65(),
                f::policy4_disable_mldsa65_secp256k1(),
                f::policy4_disable_mldsa65_mldsa65()
            ),
            &the_clock
        );
        vaa::destroy(verify(
            &worm_state,
            v2_mldsa(1, f::message(), f::message_mldsa65()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    fun test_upgrade_to_set_with_keys_for_accepted_schemes() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);

        // Governance VAAs need both schemes.
        assert!(
            update_guardian_set_v2(
                &mut worm_state,
                v2_both(1, f::gsu2_set2(), f::gsu2_set2_secp256k1(), f::gsu2_set2_mldsa65()),
                &the_clock
            ) == 2,
            0
        );
        assert!(
            verification_policy::to_ids(state::guardian_set_schemes(&worm_state, 2))
                == vector[SECP, MLDSA44, MLDSA],
            0
        );
        let body = f::message();
        vaa::destroy(verify(
            &worm_state,
            v2_both(2, body, f::message_secp256k1(), f::message_mldsa65()),
            &the_clock
        ));

        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    fun test_policy_may_skip_indices() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy7_skip(), f::policy7_skip_secp256k1()),
            &the_clock
        );
        assert_policy(&worm_state, 7, vector[SECP, MLDSA], vector[], vector[SECP]);
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    fun test_publish_key_again() {
        let (scenario, worm_state, the_clock) = set_up();
        publish_keys(&mut worm_state);
        publish_keys(&mut worm_state);
        let commitment = bytes32::new(*vector::borrow(&f::mldsa65_commitments(), 3));
        assert!(state::has_public_key(&worm_state, commitment), 0);
        assert!(
            *state::public_key(&worm_state, commitment)
                == *vector::borrow(&f::mldsa65_public_keys(), 3),
            0
        );
        tear_down(scenario, worm_state, the_clock);
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  Verification failures
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    #[expected_failure(abort_code = vaa::E_PUBLIC_KEY_NOT_PUBLISHED)]
    fun test_cannot_verify_unpublished_key() {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(0, f::gsu2_set1(), f::gsu2_set1_secp256k1()),
            &the_clock
        );
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy1_accept(), f::policy1_accept_secp256k1()),
            &the_clock
        );
        vaa::destroy(verify(
            &worm_state,
            v2_mldsa(1, f::message(), f::message_mldsa65()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_verify_invalid_mldsa65_signature() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        let sigs = f::message_mldsa65();
        let byte = vector::borrow_mut(vector::borrow_mut(&mut sigs, 3), 100);
        *byte = *byte ^ 1;
        vaa::destroy(verify(&worm_state, v2_mldsa(1, f::message(), sigs), &the_clock));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_verify_mldsa65_signature_of_another_guardian() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        let sigs = f::message_mldsa65();
        *vector::borrow_mut(&mut sigs, 4) = *vector::borrow(&sigs, 5);
        vaa::destroy(verify(&worm_state, v2_mldsa(1, f::message(), sigs), &the_clock));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_verify_mldsa65_signature_of_another_message() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        vaa::destroy(verify(
            &worm_state,
            v2_mldsa(1, f::message(), f::set_fee_mldsa65()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE_LENGTH)]
    fun test_cannot_verify_mldsa65_signature_of_wrong_length() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        let sigs = f::message_mldsa65();
        let i = 0;
        while (i < vector::length(&sigs)) {
            vector::pop_back(vector::borrow_mut(&mut sigs, i));
            i = i + 1;
        };
        vaa::destroy(verify(&worm_state, v2_mldsa(1, f::message(), sigs), &the_clock));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NO_QUORUM)]
    fun test_cannot_verify_mldsa65_without_quorum() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        vaa::destroy(verify(
            &worm_state,
            v2(1, f::message(), vector[block(MLDSA, f::message_mldsa65(), vector[0, 1, 2, 3])]),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_GUARDIAN_INDEX_OUT_OF_BOUNDS)]
    fun test_cannot_verify_guardian_index_beyond_set() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        let sigs = f::message_mldsa65();
        let extra = *vector::borrow(&sigs, 0);
        vector::push_back(&mut sigs, extra);
        vaa::destroy(verify(
            &worm_state,
            v2(1, f::message(), vector[block(MLDSA, sigs, vector[0, 1, 2, 3, 7])]),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_SCHEME_HAS_NO_KEYS)]
    fun test_cannot_verify_scheme_without_keys_in_old_set() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        // Guardian set 0 has only secp256k1 keys.
        vaa::destroy(verify(
            &worm_state,
            v2_mldsa(0, f::message(), f::message_mldsa65()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME)]
    fun test_cannot_verify_without_scheme_integrator_requires() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        vaa::destroy(vaa::parse_and_verify_with_required_schemes(
            &worm_state,
            v2(1, f::message(), vector[block(SECP, f::message_secp256k1(), quorum())]),
            vector[SECP, MLDSA],
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_verify_invalid_required_scheme_with_other_valid() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        // Guardian 3's ML-DSA-65 signature as guardian 2's
        let sigs = f::message_mldsa65();
        *vector::borrow_mut(&mut sigs, 2) = *vector::borrow(&sigs, 3);
        vaa::destroy(vaa::parse_and_verify_with_required_schemes(
            &worm_state,
            v2_both(1, f::message(), f::message_secp256k1(), sigs),
            vector[MLDSA],
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME)]
    fun test_cannot_verify_v1_once_mldsa65_required() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);
        vaa::destroy(verify(
            &worm_state,
            v1_quorum(1, f::message(), f::message_secp256k1()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME)]
    fun test_cannot_verify_v2_secp256k1_once_mldsa65_required() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);
        vaa::destroy(verify(
            &worm_state,
            v2(1, f::message(), vector[block(SECP, f::message_secp256k1(), quorum())]),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_SECP256K1_NOT_ACCEPTED)]
    fun test_cannot_verify_v1_once_secp256k1_retired() {
        let (scenario, worm_state, the_clock) = set_up();
        require_mldsa65(&mut worm_state, &the_clock);
        set_policy(
            &mut worm_state,
            v2_both(
                1,
                f::policy4_retire_secp(),
                f::policy4_retire_secp_secp256k1(),
                f::policy4_retire_secp_mldsa65()
            ),
            &the_clock
        );
        vaa::destroy(verify(
            &worm_state,
            v1_quorum(1, f::message(), f::message_secp256k1()),
            &the_clock
        ));
        tear_down(scenario, worm_state, the_clock);
    }

    ////////////////////////////////////////////////////////////////////////////
    //
    //  Governance failures
    //
    ////////////////////////////////////////////////////////////////////////////

    #[test]
    #[expected_failure(abort_code = vaa::E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME)]
    fun test_cannot_govern_without_governance_required_scheme() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy2_governance(), f::policy2_governance_secp256k1()),
            &the_clock
        );
        // Any module's governance, here set_fee, with secp256k1 only
        set_message_fee(
            &mut worm_state,
            v1_quorum(1, f::set_fee(), f::set_fee_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME)]
    fun test_cannot_govern_with_mldsa65_only_while_secp256k1_governance_required() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        set_message_fee(
            &mut worm_state,
            v2_mldsa(1, f::set_fee(), f::set_fee_mldsa65()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = update_guardian_set::E_USE_GUARDIAN_SET_UPGRADE_V2)]
    fun test_cannot_upgrade_guardian_set_v1_once_mldsa65_accepted() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        update_guardian_set(
            &mut worm_state,
            v1_quorum(1, f::gsu1_set2(), f::gsu1_set2_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    fun test_upgrade_guardian_set_v1_before_mldsa65_accepted() {
        let (scenario, worm_state, the_clock) = set_up();
        assert!(
            update_guardian_set(
                &mut worm_state,
                v1_quorum(0, f::gsu1_set1(), f::gsu1_set1_secp256k1()),
                &the_clock
            ) == 1,
            0
        );
        assert!(!state::has_guardian_set_keys(&worm_state, 1), 0);
        assert!(state::guardian_set_schemes(&worm_state, 1) == 2, 0);
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = update_guardian_set_v2::E_MISSING_KEYS_FOR_ACCEPTED_SCHEME)]
    fun test_cannot_upgrade_guardian_set_without_keys_for_accepted_scheme() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(1, f::gsu2_set2_secp_only(), f::gsu2_set2_secp_only_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = update_guardian_set_v2::E_MISSING_KEYS_FOR_ACCEPTED_SCHEME)]
    fun test_cannot_upgrade_guardian_set_without_secp256k1_keys_while_accepted() {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(
                0,
                f::gsu2_set1_mldsa65_only(),
                f::gsu2_set1_mldsa65_only_secp256k1()
            ),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = update_guardian_set_v2::E_NO_GUARDIANS)]
    fun test_cannot_upgrade_to_empty_guardian_set() {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(0, f::gsu2_set1_empty(), f::gsu2_set1_empty_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = update_guardian_set_v2::E_NON_INCREMENTAL_GUARDIAN_SETS)]
    fun test_cannot_skip_guardian_set_index() {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(0, f::gsu2_set2(), f::gsu2_set2_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = governance_message::E_GOVERNANCE_TARGET_CHAIN_NONZERO)]
    fun test_cannot_upgrade_guardian_set_v2_for_one_chain() {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(0, f::gsu2_set1_sui(), f::gsu2_set1_sui_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_POLICY_INDEX_MUST_INCREASE)]
    fun test_cannot_set_older_policy() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy7_skip(), f::policy7_skip_secp256k1()),
            &the_clock
        );
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy5_accept(), f::policy5_accept_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_POLICY_INDEX_MUST_INCREASE)]
    fun test_cannot_set_same_policy_index() {
        let (scenario, worm_state, the_clock) = set_up();
        accept_mldsa65(&mut worm_state, &the_clock);
        // The same index as the current policy
        set_policy(
            &mut worm_state,
            v1_quorum(1, f::policy1_governance_any(), f::policy1_governance_any_secp256k1()),
            &the_clock
        );
        tear_down(scenario, worm_state, the_clock);
    }

    /// Sets up guardian set 1 with ML-DSA-65 keys under the initial policy,
    /// then applies an invalid policy.
    fun set_invalid_policy(body: vector<u8>, secp_sigs: vector<vector<u8>>) {
        let (scenario, worm_state, the_clock) = set_up();
        update_guardian_set_v2(
            &mut worm_state,
            v1_quorum(0, f::gsu2_set1(), f::gsu2_set1_secp256k1()),
            &the_clock
        );
        set_policy(&mut worm_state, v1_quorum(1, body, secp_sigs), &the_clock);
        tear_down(scenario, worm_state, the_clock);
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_UNKNOWN_SCHEME)]
    fun test_cannot_accept_scheme_sui_cannot_verify() {
        set_invalid_policy(f::policy_invalid_mldsa44(), f::policy_invalid_mldsa44_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_VERIFIER_FOR_NATIVE_OR_UNACCEPTED_SCHEME)]
    fun test_cannot_name_verifier() {
        set_invalid_policy(f::policy_invalid_verifier(), f::policy_invalid_verifier_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_INVALID_ACCEPTED_SCHEMES)]
    fun test_cannot_accept_nothing() {
        set_invalid_policy(f::policy_invalid_empty(), f::policy_invalid_empty_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_INVALID_ACCEPTED_SCHEMES)]
    fun test_cannot_accept_scheme_0() {
        set_invalid_policy(f::policy_invalid_scheme0(), f::policy_invalid_scheme0_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_REQUIRED_SCHEMES_MUST_BE_ACCEPTED)]
    fun test_cannot_require_scheme_not_accepted_in_policy() {
        set_invalid_policy(f::policy_invalid_required(), f::policy_invalid_required_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = set_verification_policy::E_GOVERNANCE_REQUIRED_SCHEMES_MUST_BE_ACCEPTED)]
    fun test_cannot_require_scheme_not_accepted_for_governance() {
        set_invalid_policy(
            f::policy_invalid_governance(),
            f::policy_invalid_governance_secp256k1()
        );
    }

    #[test]
    #[expected_failure(abort_code = governance_message::E_GOVERNANCE_TARGET_CHAIN_NOT_SUI)]
    fun test_cannot_set_policy_of_another_chain() {
        set_invalid_policy(f::policy_invalid_chain(), f::policy_invalid_chain_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = governance_message::E_GOVERNANCE_TARGET_CHAIN_NOT_SUI)]
    fun test_cannot_set_policy_of_every_chain() {
        set_invalid_policy(f::policy_invalid_chain0(), f::policy_invalid_chain0_secp256k1());
    }

    #[test]
    #[expected_failure(abort_code = public_keys::E_INVALID_PUBLIC_KEY_LENGTH)]
    fun test_cannot_publish_key_of_wrong_length() {
        let (scenario, worm_state, the_clock) = set_up();
        let key = *vector::borrow(&f::mldsa65_public_keys(), 0);
        vector::pop_back(&mut key);
        public_keys::publish_mldsa65_public_key(&mut worm_state, key);
        tear_down(scenario, worm_state, the_clock);
    }
}

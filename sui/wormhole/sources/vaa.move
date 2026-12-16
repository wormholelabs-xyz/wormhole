// SPDX-License-Identifier: Apache 2

/// This module implements a mechanism to parse and verify VAAs, which are
/// verified Wormhole messages (messages with Guardian signatures attesting to
/// its observation). Signatures on VAA are checked against an existing Guardian
/// set that exists in the `State` (see `wormhole::state`).
///
/// A Wormhole integrator is discouraged from integrating `parse_and_verify` in
/// his contract. If there is a breaking change to the `vaa` module, Wormhole
/// will be upgraded to prevent previous build versions of this module to work.
/// If an integrator happened to use `parse_and_verify` in his contract, he will
/// need to be prepared to upgrade his contract to take the change (by building
/// with the latest package implementation).
///
/// Instead, an integrator is encouraged to execute a transaction block, which
/// executes `parse_and_verify` from the latest Wormhole package ID and to
/// implement his methods that require redeeming a VAA to take `VAA` as an
/// argument.
///
/// A good example of how this methodology is implemented is how the Token
/// Bridge contract redeems its VAAs.
///
/// VAA v1 and v2 are both accepted (see
/// whitepapers/0018_post_quantum_cryptography.md). A VAA v2 carries a block of
/// signatures per signature scheme, and is valid if every scheme required by
/// this chain's verification policy, and at least one scheme it accepts, reaches
/// quorum. A VAA from the governance emitter must also reach quorum in every
/// governance-required scheme: `VAA` does not record which schemes verified it,
/// so `parse_and_verify` applies these for every module's governance. A VAA v1
/// is treated as a VAA v2 with only a secp256k1 block. Both versions have the
/// same digest, so replay protection covers every encoding of a message.
///
/// Sui caps each pure argument of a transaction at 16 KiB, and a VAA v2 with a
/// quorum of ML-DSA-65 signatures (3,310 bytes each) exceeds it. Pass such a VAA
/// in chunks: `MakeMoveVec` of the chunks, then `0x1::vector::flatten<u8>`, and
/// pass the result to `parse_and_verify`. A transaction is capped at 128 KiB.
module wormhole::vaa {
    use std::vector::{Self};
    use sui::clock::{Clock};
    use sui::hash::{keccak256};
    use sui::mldsa::{Self};

    use wormhole::bytes::{Self};
    use wormhole::bytes32::{Self, Bytes32};
    use wormhole::consumed_vaas::{Self, ConsumedVAAs};
    use wormhole::cursor::{Self};
    use wormhole::external_address::{Self, ExternalAddress};
    use wormhole::guardian::{Self};
    use wormhole::guardian_set::{Self};
    use wormhole::guardian_set_keys::{Self};
    use wormhole::guardian_signature::{Self, GuardianSignature};
    use wormhole::state::{Self, State};
    use wormhole::verification_policy::{Self, contains, is_subset};

    /// Incorrect VAA version.
    const E_WRONG_VERSION: u64 = 0;
    /// Not enough guardians attested to this Wormhole observation.
    const E_NO_QUORUM: u64 = 1;
    /// Signature does not match expected Guardian public key.
    const E_INVALID_SIGNATURE: u64 = 2;
    /// Prior guardian set is no longer valid.
    const E_GUARDIAN_SET_EXPIRED: u64 = 3;
    /// Guardian signature is encoded out of sequence.
    const E_NON_INCREASING_SIGNERS: u64 = 4;
    /// A VAA v2 signature block is malformed.
    const E_INVALID_SIGNATURE_BLOCK: u64 = 5;
    /// VAA v2 signature blocks are not in strictly ascending SchemeID order.
    const E_INVALID_SIGNATURE_BLOCK_ORDER: u64 = 6;
    /// A required scheme is not accepted on this chain.
    const E_REQUIRED_SCHEME_NOT_ACCEPTED: u64 = 7;
    /// secp256k1 is not accepted on this chain, so no VAA v1 is valid.
    const E_SECP256K1_NOT_ACCEPTED: u64 = 8;
    /// A required scheme did not reach quorum.
    const E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME: u64 = 9;
    /// The guardian set has no keys for a scheme.
    const E_SCHEME_HAS_NO_KEYS: u64 = 10;
    /// A guardian index is beyond the guardian set.
    const E_GUARDIAN_INDEX_OUT_OF_BOUNDS: u64 = 11;
    /// A guardian's ML-DSA-65 public key is not published (see
    /// `wormhole::public_keys`).
    const E_PUBLIC_KEY_NOT_PUBLISHED: u64 = 12;
    /// The guardian set has no guardians.
    const E_EMPTY_GUARDIAN_SET: u64 = 13;
    /// A signature has the wrong length for its scheme.
    const E_INVALID_SIGNATURE_LENGTH: u64 = 14;
    /// A scheme is accepted that Sui cannot verify. A policy cannot accept one,
    /// so this cannot happen.
    const E_UNKNOWN_SCHEME: u64 = 15;

    const VERSION_VAA: u8 = 1;
    const VERSION_VAA_V2: u8 = 2;

    const SECP256K1_SIGNATURE_LEN: u64 = 65;
    const MLDSA65_SIGNATURE_LEN: u64 = 3309;

    /// The prefix of a SchemeMLDSA65 VAA signature: Guardians sign
    /// keccak256(VAA_DIGEST_PREFIX || digest), with the empty context string
    /// (see whitepapers 0009 and 0018).
    const VAA_DIGEST_PREFIX: vector<u8> = b"vaa_digest_00000000000000000000000|";

    /// The signatures of one scheme: a VAA v2 signature block, or the
    /// signatures of a VAA v1.
    struct SignatureBlock has drop {
        scheme_id: u8,
        /// Length of each signature, excluding its guardian index.
        signature_length: u64,
        /// Guardian index of each signature.
        guardian_indices: vector<u8>,
        signatures: vector<vector<u8>>
    }

    /// Container storing verified Wormhole message info. This struct also
    /// caches the digest, which is a double Keccak256 hash of the message body.
    struct VAA {
        /// Guardian set index of Guardians that attested to observing the
        /// Wormhole message.
        guardian_set_index: u32,
        /// Time when Wormhole message was emitted or observed.
        timestamp: u32,
        /// A.K.A. Batch ID.
        nonce: u32,
        /// Wormhole chain ID from which network the message originated from.
        emitter_chain: u16,
        /// Address of contract (standardized to 32 bytes) that produced the
        /// message.
        emitter_address: ExternalAddress,
        /// Sequence number of emitter's Wormhole message.
        sequence: u64,
        /// A.K.A. Finality.
        consistency_level: u8,
        /// Arbitrary payload encoding data relevant to receiver.
        payload: vector<u8>,

        /// Double Keccak256 hash of message body.
        digest: Bytes32
    }

    public fun guardian_set_index(self: &VAA): u32 {
        self.guardian_set_index
    }

    public fun timestamp(self: &VAA): u32 {
         self.timestamp
    }

    public fun nonce(self: &VAA): u32 {
        self.nonce
    }

    public fun batch_id(self: &VAA): u32 {
        nonce(self)
    }

    public fun payload(self: &VAA): vector<u8> {
         self.payload
    }

    public fun digest(self: &VAA): Bytes32 {
         self.digest
    }

    public fun emitter_chain(self: &VAA): u16 {
         self.emitter_chain
    }

    public fun emitter_address(self: &VAA): ExternalAddress {
         self.emitter_address
    }

    public fun emitter_info(self: &VAA): (u16, ExternalAddress, u64) {
        (self.emitter_chain, self.emitter_address, self.sequence)
    }

    public fun sequence(self: &VAA): u64 {
         self.sequence
    }

    public fun consistency_level(self: &VAA): u8 {
        self.consistency_level
    }

    public fun finality(self: &VAA): u8 {
        consistency_level(self)
    }

    /// Destroy the `VAA` and take the Wormhole message payload.
    public fun take_payload(vaa: VAA): vector<u8> {
        let (_, _, payload) = take_emitter_info_and_payload(vaa);

        payload
    }

    /// Destroy the `VAA` and take emitter info (chain and address) and Wormhole
    /// message payload.
    public fun take_emitter_info_and_payload(
        vaa: VAA
    ): (u16, ExternalAddress, vector<u8>) {
        let VAA {
            guardian_set_index: _,
            timestamp: _,
            nonce: _,
            emitter_chain,
            emitter_address,
            sequence: _,
            consistency_level: _,
            digest: _,
            payload,
        } = vaa;
        (emitter_chain, emitter_address, payload)
    }

    #[test_only]
    public fun serialize_body(vaa: &VAA): vector<u8> {
        let buf = vector::empty();

        bytes::push_u32_be(&mut buf, vaa.timestamp);
        bytes::push_u32_be(&mut buf, vaa.nonce);
        bytes::push_u16_be(&mut buf, vaa.emitter_chain);
        vector::append(&mut buf, external_address::to_bytes(vaa.emitter_address));
        bytes::push_u64_be(&mut buf, vaa.sequence);
        bytes::push_u8(&mut buf, vaa.consistency_level);
        vector::append(&mut buf, vaa.payload);

        buf
    }

    #[test_only]
    public fun new_test_only(
        guardian_set_index: u32,
        timestamp: u32,
        nonce: u32,
        emitter_chain: u16,
        emitter_address: ExternalAddress,
        sequence: u64,
        consistency_level: u8,
        payload: vector<u8>
    ): VAA {
        let vaa =
            VAA {
                guardian_set_index,
                timestamp,
                nonce,
                emitter_chain,
                emitter_address,
                sequence,
                consistency_level,
                payload,
                digest: bytes32::default()
            };
        let digest = double_keccak256(serialize_body(&vaa));
        vaa.digest = digest;

        vaa
    }

    /// Parses a VAA v1 or v2 and verifies it under this chain's verification
    /// policy.
    ///
    /// NOTE: This and `parse_and_verify_with_required_schemes` are the only
    /// public functions that return a VAA, and it should be kept that way. This
    /// ensures that if an external module receives a `VAA`, it has been
    /// verified.
    public fun parse_and_verify(
        wormhole_state: &State,
        buf: vector<u8>,
        the_clock: &Clock
    ): VAA {
        parse_and_verify_with(wormhole_state, buf, 0, the_clock)
    }

    /// Like `parse_and_verify`, but also requires quorum in
    /// `required_scheme_ids`, beyond this chain's required schemes, so that an
    /// integrator can require hybrid verification. Each must be accepted on
    /// this chain.
    public fun parse_and_verify_with_required_schemes(
        wormhole_state: &State,
        buf: vector<u8>,
        required_scheme_ids: vector<u8>,
        the_clock: &Clock
    ): VAA {
        parse_and_verify_with(
            wormhole_state,
            buf,
            verification_policy::from_ids(required_scheme_ids),
            the_clock
        )
    }

    fun parse_and_verify_with(
        wormhole_state: &State,
        buf: vector<u8>,
        additional_required: u256,
        the_clock: &Clock
    ): VAA {
        state::assert_latest_only(wormhole_state);

        // Deserialize VAA buffer (and return `VAA` after verifying signatures).
        let (version, blocks, vaa) = parse(buf);

        let policy = state::verification_policy(wormhole_state);
        let required =
            verification_policy::required(&policy) | additional_required;

        // Governance VAAs must also reach quorum in the governance-required
        // schemes, whichever module's governance they are.
        if (
            vaa.emitter_chain == state::governance_chain(wormhole_state) &&
            vaa.emitter_address == state::governance_contract(wormhole_state)
        ) {
            required =
                required | verification_policy::governance_required(&policy);
        };

        verify(
            wormhole_state,
            version,
            &blocks,
            &vaa,
            verification_policy::accepted(&policy),
            required,
            the_clock
        );

        // Done.
        vaa
    }

    public fun consume(consumed: &mut ConsumedVAAs, parsed: &VAA) {
        consumed_vaas::consume(consumed, digest(parsed))
    }

    public fun compute_message_hash(parsed: &VAA): Bytes32 {
        let buf = vector::empty();

        bytes::push_u32_be(&mut buf, parsed.timestamp);
        bytes::push_u32_be(&mut buf, parsed.nonce);
        bytes::push_u16_be(&mut buf, parsed.emitter_chain);
        vector::append(
            &mut buf,
            external_address::to_bytes(parsed.emitter_address)
        );
        bytes::push_u64_be(&mut buf, parsed.sequence);
        bytes::push_u8(&mut buf, parsed.consistency_level);
        vector::append(&mut buf, parsed.payload);

        // Return hash.
        bytes32::new(keccak256(&buf))
    }

    /// Parses a VAA v1 or v2, returning its version and one signature block per
    /// scheme (a single secp256k1 block for a VAA v1).
    ///
    /// VAA v1: version (1) | guardian set index (u32) | number of signatures
    /// (u8) | per signature: guardian index (u8) and 65-byte signature | body
    ///
    /// VAA v2: version (2) | guardian set index (u32) | number of blocks (u8) |
    /// per block, in strictly ascending SchemeID order: SchemeID (u8), block
    /// length (u32, of the rest of the block), number of signatures (u8), and
    /// per signature, in strictly ascending guardian index order: guardian
    /// index (u8) and signature (of the same length within a block) | body
    ///
    /// Aborts unless every VAA v2 block is well-formed, whatever its scheme:
    /// its length must be 1 + number of signatures * (1 + signature length),
    /// with a non-empty signature length that is 65 for secp256k1. Other
    /// schemes' signature lengths are checked when they are verified.
    ///
    /// NOTE: This method does NOT perform any verification. This ensures the
    /// invariant that if an external module receives a `VAA` object, its
    /// signatures must have been verified, because the only public functions
    /// that return a `VAA` are `parse_and_verify` and
    /// `parse_and_verify_with_required_schemes`.
    fun parse(buf: vector<u8>): (u8, vector<SignatureBlock>, VAA) {
        let len = vector::length(&buf);

        // Check VAA version.
        let version = u8_at(&buf, 0);
        assert!(
            version == VERSION_VAA || version == VERSION_VAA_V2,
            E_WRONG_VERSION
        );

        let guardian_set_index = u32_at(&buf, 1);
        let count = (u8_at(&buf, 5) as u64);
        let pos = 6;

        // Deserialize guardian signatures.
        let blocks = vector::empty();
        if (version == VERSION_VAA) {
            let block = SignatureBlock {
                scheme_id: verification_policy::scheme_secp256k1(),
                signature_length: SECP256K1_SIGNATURE_LEN,
                guardian_indices: vector::empty(),
                signatures: vector::empty()
            };
            let i = 0;
            while (i < count) {
                push_signature(&mut block, &buf, pos);
                pos = pos + 1 + SECP256K1_SIGNATURE_LEN;
                i = i + 1;
            };
            vector::push_back(&mut blocks, block);
        } else {
            let last_scheme_id = 0;
            let i = 0;
            while (i < count) {
                // Strictly ascending, which also excludes SchemeID 0.
                let scheme_id = u8_at(&buf, pos);
                assert!(
                    scheme_id > last_scheme_id,
                    E_INVALID_SIGNATURE_BLOCK_ORDER
                );
                last_scheme_id = scheme_id;

                let block_len = (u32_at(&buf, pos + 1) as u64);
                pos = pos + 5;
                assert!(
                    block_len > 0 && pos + block_len <= len,
                    E_INVALID_SIGNATURE_BLOCK
                );

                let num_signatures = (u8_at(&buf, pos) as u64);
                let signature_length = if (num_signatures == 0) {
                    assert!(block_len == 1, E_INVALID_SIGNATURE_BLOCK);
                    0
                } else {
                    assert!(
                        (block_len - 1) % num_signatures == 0 &&
                            (block_len - 1) / num_signatures > 1,
                        E_INVALID_SIGNATURE_BLOCK
                    );
                    (block_len - 1) / num_signatures - 1
                };
                assert!(
                    (
                        scheme_id != verification_policy::scheme_secp256k1() ||
                        num_signatures == 0 ||
                        signature_length == SECP256K1_SIGNATURE_LEN
                    ),
                    E_INVALID_SIGNATURE_BLOCK
                );

                let block = SignatureBlock {
                    scheme_id,
                    signature_length,
                    guardian_indices: vector::empty(),
                    signatures: vector::empty()
                };
                let sig_pos = pos + 1;
                let j = 0;
                while (j < num_signatures) {
                    let guardian_index = u8_at(&buf, sig_pos);
                    assert!(
                        j == 0 ||
                            guardian_index > *vector::borrow(
                                &block.guardian_indices,
                                j - 1
                            ),
                        E_NON_INCREASING_SIGNERS
                    );
                    push_signature(&mut block, &buf, sig_pos);
                    sig_pos = sig_pos + 1 + signature_length;
                    j = j + 1;
                };
                vector::push_back(&mut blocks, block);

                pos = pos + block_len;
                i = i + 1;
            };
        };

        // Deserialize message body.
        let body_buf = vector::copy_range(&buf, pos, len);

        let cur = cursor::new(body_buf);
        let timestamp = bytes::take_u32_be(&mut cur);
        let nonce = bytes::take_u32_be(&mut cur);
        let emitter_chain = bytes::take_u16_be(&mut cur);
        let emitter_address = external_address::take_bytes(&mut cur);
        let sequence = bytes::take_u64_be(&mut cur);
        let consistency_level = bytes::take_u8(&mut cur);
        let payload = cursor::take_rest(cur);

        let parsed = VAA {
            guardian_set_index,
            timestamp,
            nonce,
            emitter_chain,
            emitter_address,
            sequence,
            consistency_level,
            digest: double_keccak256(body_buf),
            payload,
        };

        (version, blocks, parsed)
    }

    /// Adds the signature at `pos` (its guardian index, then the signature) to
    /// `block`.
    fun push_signature(block: &mut SignatureBlock, buf: &vector<u8>, pos: u64) {
        vector::push_back(&mut block.guardian_indices, u8_at(buf, pos));
        vector::push_back(
            &mut block.signatures,
            vector::copy_range(buf, pos + 1, pos + 1 + block.signature_length)
        );
    }

    fun u8_at(buf: &vector<u8>, pos: u64): u8 {
        *vector::borrow(buf, pos)
    }

    fun u32_at(buf: &vector<u8>, pos: u64): u32 {
        let value = 0;
        let i = 0;
        while (i < 4) {
            value = (value << 8) | (u8_at(buf, pos + i) as u32);
            i = i + 1;
        };
        value
    }

    fun double_keccak256(buf: vector<u8>): Bytes32 {
        use sui::hash::{keccak256};

        bytes32::new(keccak256(&keccak256(&buf)))
    }

    /// Aborts unless the VAA is valid: every scheme in `required`, and at least
    /// one scheme in `accepted`, must reach quorum against the VAA's guardian
    /// set. Blocks of schemes that are not accepted are never verified and
    /// never count. A VAA v1 is treated as a VAA v2 with only a secp256k1
    /// block.
    fun verify(
        wormhole_state: &State,
        version: u8,
        blocks: &vector<SignatureBlock>,
        vaa: &VAA,
        accepted: u256,
        required: u256,
        the_clock: &Clock
    ) {
        assert!(is_subset(required, accepted), E_REQUIRED_SCHEME_NOT_ACCEPTED);

        // Guardian set must be active (not expired).
        let index = vaa.guardian_set_index;
        let set = state::guardian_set_at(wormhole_state, index);
        assert!(
            guardian_set::is_active(set, the_clock),
            E_GUARDIAN_SET_EXPIRED
        );

        // An empty guardian set must never allow quorum with no signatures.
        let num_guardians = state::guardian_set_size(wormhole_state, index);
        assert!(num_guardians > 0, E_EMPTY_GUARDIAN_SET);

        let secp256k1 = verification_policy::scheme_secp256k1();
        if (version == VERSION_VAA) {
            assert!(contains(accepted, secp256k1), E_SECP256K1_NOT_ACCEPTED);
            assert!(
                is_subset(required, verification_policy::of(secp256k1)),
                E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME
            );
            let err = verify_block(
                wormhole_state,
                vaa,
                num_guardians,
                vector::borrow(blocks, 0)
            );
            assert!(err == 0, err);
            return
        };

        let verified = 0;
        let reason = E_NO_QUORUM;
        let (i, n) = (0, vector::length(blocks));
        while (i < n) {
            let block = vector::borrow(blocks, i);
            let scheme_id = block.scheme_id;
            i = i + 1;

            // With required schemes, verify exactly those. Without, one
            // accepted scheme suffices, so stop at the first that reaches
            // quorum (blocks are in ascending order, so secp256k1 first).
            let skip = !contains(accepted, scheme_id) || (
                if (required == 0) {
                    verified != 0
                } else {
                    !contains(required, scheme_id)
                }
            );
            if (!skip) {
                let err =
                    verify_block(wormhole_state, vaa, num_guardians, block);
                if (err == 0) {
                    verified = verified | verification_policy::of(scheme_id);
                } else {
                    assert!(!contains(required, scheme_id), err);
                    reason = err;
                };
            };
        };

        if (required != 0) {
            assert!(
                is_subset(required, verified),
                E_MISSING_SIGNATURES_FOR_REQUIRED_SCHEME
            );
        } else {
            assert!(verified != 0, reason);
        };
    }

    /// Verifies that one scheme's signatures reach quorum against the VAA's
    /// guardian set. Returns 0 if they do, or else the reason, so that a
    /// scheme that is accepted but not required can fail without aborting.
    fun verify_block(
        wormhole_state: &State,
        vaa: &VAA,
        num_guardians: u64,
        block: &SignatureBlock
    ): u64 {
        let index = vaa.guardian_set_index;
        let scheme_id = block.scheme_id;
        if (
            !contains(state::guardian_set_schemes(wormhole_state, index), scheme_id)
        ) {
            return E_SCHEME_HAS_NO_KEYS
        };

        // Number of signatures must be at least quorum.
        let n = vector::length(&block.signatures);
        if (n < quorum(num_guardians)) {
            return E_NO_QUORUM
        };

        // Ensure that the provided signatures are strictly increasing. This
        // check makes sure that no duplicate signers occur. VAA v2 blocks were
        // checked when parsed, VAA v1 signatures are checked here.
        let i = 0;
        while (i < n) {
            let guardian_index = *vector::borrow(&block.guardian_indices, i);
            if (
                i > 0 &&
                guardian_index <= *vector::borrow(&block.guardian_indices, i - 1)
            ) {
                return E_NON_INCREASING_SIGNERS
            };
            if ((guardian_index as u64) >= num_guardians) {
                return E_GUARDIAN_INDEX_OUT_OF_BOUNDS
            };
            i = i + 1;
        };

        if (scheme_id == verification_policy::scheme_secp256k1()) {
            // We are careful to only allow `wormhole:vaa` to control the hash
            // that gets used in the `ecdsa_k1` module by computing the hash
            // after deserializing the VAA message body. Even though `ecdsa_k1`
            // hashes a raw message (as of version 0.28), the "raw message" in
            // this case is a single keccak256 hash of the VAA message body.
            let message_hash = bytes32::to_bytes(compute_message_hash(vaa));
            let set = state::guardian_set_at(wormhole_state, index);
            let i = 0;
            while (i < n) {
                let guardian_index = *vector::borrow(&block.guardian_indices, i);
                let signature = to_guardian_signature(
                    guardian_index,
                    vector::borrow(&block.signatures, i)
                );
                // If the guardian pubkey cannot be recovered using the
                // signature and message hash, it is invalid.
                if (
                    !guardian::verify(
                        guardian_set::guardian_at(set, (guardian_index as u64)),
                        signature,
                        message_hash
                    )
                ) {
                    return E_INVALID_SIGNATURE
                };
                i = i + 1;
            };
            0
        } else if (scheme_id == verification_policy::scheme_mldsa65()) {
            // `mldsa65_verify` rejects a signature of the wrong length, but
            // report it as such.
            if (block.signature_length != MLDSA65_SIGNATURE_LEN) {
                return E_INVALID_SIGNATURE_LENGTH
            };
            let commitments = guardian_set_keys::commitments(
                state::guardian_set_keys_at(wormhole_state, index),
                scheme_id
            );
            let message = mldsa65_vaa_message(vaa.digest);
            let i = 0;
            while (i < n) {
                let guardian_index = *vector::borrow(&block.guardian_indices, i);
                let commitment =
                    *vector::borrow(commitments, (guardian_index as u64));
                if (!state::has_public_key(wormhole_state, commitment)) {
                    return E_PUBLIC_KEY_NOT_PUBLISHED
                };
                if (
                    !mldsa::mldsa65_verify(
                        vector::borrow(&block.signatures, i),
                        state::public_key(wormhole_state, commitment),
                        &message
                    )
                ) {
                    return E_INVALID_SIGNATURE
                };
                i = i + 1;
            };
            0
        } else {
            // Every accepted scheme is native, so this is defensive.
            E_UNKNOWN_SCHEME
        }
    }

    /// Returns the minimum number of signatures, in each scheme, for a VAA to
    /// be valid.
    fun quorum(num_guardians: u64): u64 {
        (num_guardians * 2) / 3 + 1
    }

    /// The message SchemeMLDSA65 signs for a VAA digest:
    /// keccak256(VAA_DIGEST_PREFIX || digest).
    fun mldsa65_vaa_message(digest: Bytes32): vector<u8> {
        let message = VAA_DIGEST_PREFIX;
        vector::append(&mut message, bytes32::to_bytes(digest));
        keccak256(&message)
    }

    fun to_guardian_signature(
        guardian_index: u8,
        signature: &vector<u8>
    ): GuardianSignature {
        guardian_signature::new(
            bytes32::new(vector::copy_range(signature, 0, 32)),
            bytes32::new(vector::copy_range(signature, 32, 64)),
            *vector::borrow(signature, 64),
            guardian_index
        )
    }

    /// Parses a VAA and returns its secp256k1 signatures.
    #[test_only]
    public fun parse_test_only(
        buf: vector<u8>
    ): (vector<GuardianSignature>, VAA) {
        let (_, blocks, vaa) = parse(buf);
        let signatures = vector::empty();
        let (i, n) = (0, vector::length(&blocks));
        while (i < n) {
            let block = vector::borrow(&blocks, i);
            if (block.scheme_id == verification_policy::scheme_secp256k1()) {
                let j = 0;
                while (j < vector::length(&block.signatures)) {
                    vector::push_back(
                        &mut signatures,
                        to_guardian_signature(
                            *vector::borrow(&block.guardian_indices, j),
                            vector::borrow(&block.signatures, j)
                        )
                    );
                    j = j + 1;
                };
            };
            i = i + 1;
        };
        (signatures, vaa)
    }

    /// The SchemeID and the guardian indices of each signature block of a VAA.
    #[test_only]
    public fun parse_blocks_test_only(
        buf: vector<u8>
    ): (u8, vector<u8>, vector<vector<u8>>) {
        let (version, blocks, vaa) = parse(buf);
        destroy(vaa);
        let (scheme_ids, indices) = (vector::empty(), vector::empty());
        while (!vector::is_empty(&blocks)) {
            let SignatureBlock {
                scheme_id,
                signature_length: _,
                guardian_indices,
                signatures: _
            } = vector::remove(&mut blocks, 0);
            vector::push_back(&mut scheme_ids, scheme_id);
            vector::push_back(&mut indices, guardian_indices);
        };
        (version, scheme_ids, indices)
    }

    #[test_only]
    public fun destroy(vaa: VAA) {
        take_payload(vaa);
    }

    #[test_only]
    public fun peel_payload_from_vaa(buf: &vector<u8>): vector<u8> {
        // Just make sure that we are passing version 1 VAAs to this method.
        assert!(*vector::borrow(buf, 0) == VERSION_VAA, E_WRONG_VERSION);

        // Find the location of the payload.
        let num_signatures = (*vector::borrow(buf, 5) as u64);
        let i = 57 + num_signatures * 66;

        // Push the payload bytes to `out` and return.
        let out = vector::empty();
        let len = vector::length(buf);
        while (i < len) {
            vector::push_back(&mut out, *vector::borrow(buf, i));
            i = i + 1;
        };

        // Return the payload.
        out
    }
}

#[test_only]
module wormhole::vaa_tests {
    use std::vector::{Self};
    use sui::test_scenario::{Self};

    use wormhole::bytes32::{Self};
    use wormhole::cursor::{Self};
    use wormhole::external_address::{Self};
    use wormhole::guardian_signature::{Self};
    use wormhole::state::{Self};
    use wormhole::vaa::{Self};
    use wormhole::version_control::{Self};
    use wormhole::wormhole_scenario::{
        guardians,
        person,
        return_clock,
        return_state,
        set_up_wormhole_with_guardians,
        take_clock,
        take_state
        //upgrade_wormhole
    };

    const VAA_1: vector<u8> =
        x"01000000000d009bafff633087a9587d9afb6d29bd74a3483b7a8d5619323a416fe9ca43b482cd5526fabe953157cfd42eea9ffa544babc0f3a025a8a6159217b96fc9ff586d560002c9367884940a43a1a4d86531ea33ccb41e52bd7d1679c106fdff756f3da2ca743f7c181fcf40d19151d0a8397335c1b71709279b6e4fa97b6e3de90824e841c801035a493b65bf12ab9b98aa4db3bfcb73df20ab854d8e5998a1552f3b3e57ea7cd3546187c62cd450d12d430cae0fb48124ae68034dae602fa3e2232b55257961f90104758e265101353923661f6df67cec3c38528ed1b68825099b5bb2ce3fb2e735c5073d90223bebd00cc10406a60413a6089b5fb9acee0a1b04a63a8d7db24c0bbc000587777306dd174e266c313f711e881086355b6ce66cf2bf1f5da58273a10be77813b5ffcafc1ba6b83645e326a7c1a3751496f279ba307a6cd554f2709c2f1eda0108ed23ba8264146c3e3cc0601c93260c25058bcdd25213a7834e51679afdc4b50104e3f3a3079ba45115e703096c7e0700354cd48348bbf686dcbc58be896c35a20009c2352cb46ef1d2ef9e185764650403aee87a1be071555b31cdcee0c346991da858defb8d5e164a293ce4377b54fc74b65e3acbdedcbb53c2bcc2688a0b5bd1c9010ae470b1573989f387f7c54a86325cc05978bbcbc13267e90e2fa2efb0e18bccb772252bd6d13ebf908f7f3f2caf20a45c17dec7168122a2535ea93d300fae7063000ba0e8770298d4e3567488f455455a33f1e723e1e629ba4f87928016aeaa5875561ec38bde5d934389dc657d80a927cd9d06a9d9c7ce910c98d77a576e3f31735c000eeeedc956cff4489ac55b52ca38233cdc11e88767e5cc82f664bd1d7c28dfb5a12d7d17620725aae08e499b021200919f42c50c05916cf425dcd6e59f24b4b233000f18d447c9608a076c066b30ee770910e3c133087d33e329ad0101f08f88d88e142623df87aa3842edcf34e10fd36271b49f7af73ff2a7bcf4a65a4306d59586f20111905fc99dc650d9b1b33c313e9b31dfdbc85ce57e9f31abc4841d5791a239f20e5f28e4e612db96aee2f49ae712f724466007aaf27309d0385005fe0264d33dd100127b46f2fbbbf12efb10c2e662b4449de404f6a408ad7f38c7ea40a46300930e9a3b1e02ce00b97e33fa8a87221c1fd9064ce966dc4772658b98f2ec1e28d13e7400000023280000000c002adeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef000000000000092a20416c6c20796f75722062617365206172652062656c6f6e6720746f207573";
    const VAA_DOUBLE_SIGNED: vector<u8> =
        x"01000000000d009bafff633087a9587d9afb6d29bd74a3483b7a8d5619323a416fe9ca43b482cd5526fabe953157cfd42eea9ffa544babc0f3a025a8a6159217b96fc9ff586d560002c9367884940a43a1a4d86531ea33ccb41e52bd7d1679c106fdff756f3da2ca743f7c181fcf40d19151d0a8397335c1b71709279b6e4fa97b6e3de90824e841c80102c9367884940a43a1a4d86531ea33ccb41e52bd7d1679c106fdff756f3da2ca743f7c181fcf40d19151d0a8397335c1b71709279b6e4fa97b6e3de90824e841c801035a493b65bf12ab9b98aa4db3bfcb73df20ab854d8e5998a1552f3b3e57ea7cd3546187c62cd450d12d430cae0fb48124ae68034dae602fa3e2232b55257961f90104758e265101353923661f6df67cec3c38528ed1b68825099b5bb2ce3fb2e735c5073d90223bebd00cc10406a60413a6089b5fb9acee0a1b04a63a8d7db24c0bbc000587777306dd174e266c313f711e881086355b6ce66cf2bf1f5da58273a10be77813b5ffcafc1ba6b83645e326a7c1a3751496f279ba307a6cd554f2709c2f1eda0108ed23ba8264146c3e3cc0601c93260c25058bcdd25213a7834e51679afdc4b50104e3f3a3079ba45115e703096c7e0700354cd48348bbf686dcbc58be896c35a20009c2352cb46ef1d2ef9e185764650403aee87a1be071555b31cdcee0c346991da858defb8d5e164a293ce4377b54fc74b65e3acbdedcbb53c2bcc2688a0b5bd1c9010ae470b1573989f387f7c54a86325cc05978bbcbc13267e90e2fa2efb0e18bccb772252bd6d13ebf908f7f3f2caf20a45c17dec7168122a2535ea93d300fae7063000ba0e8770298d4e3567488f455455a33f1e723e1e629ba4f87928016aeaa5875561ec38bde5d934389dc657d80a927cd9d06a9d9c7ce910c98d77a576e3f31735c000f18d447c9608a076c066b30ee770910e3c133087d33e329ad0101f08f88d88e142623df87aa3842edcf34e10fd36271b49f7af73ff2a7bcf4a65a4306d59586f20111905fc99dc650d9b1b33c313e9b31dfdbc85ce57e9f31abc4841d5791a239f20e5f28e4e612db96aee2f49ae712f724466007aaf27309d0385005fe0264d33dd100127b46f2fbbbf12efb10c2e662b4449de404f6a408ad7f38c7ea40a46300930e9a3b1e02ce00b97e33fa8a87221c1fd9064ce966dc4772658b98f2ec1e28d13e7400000023280000000c002adeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef000000000000092a20416c6c20796f75722062617365206172652062656c6f6e6720746f207573";
    const VAA_NO_QUORUM: vector<u8> =
        x"01000000000c009bafff633087a9587d9afb6d29bd74a3483b7a8d5619323a416fe9ca43b482cd5526fabe953157cfd42eea9ffa544babc0f3a025a8a6159217b96fc9ff586d560002c9367884940a43a1a4d86531ea33ccb41e52bd7d1679c106fdff756f3da2ca743f7c181fcf40d19151d0a8397335c1b71709279b6e4fa97b6e3de90824e841c801035a493b65bf12ab9b98aa4db3bfcb73df20ab854d8e5998a1552f3b3e57ea7cd3546187c62cd450d12d430cae0fb48124ae68034dae602fa3e2232b55257961f90104758e265101353923661f6df67cec3c38528ed1b68825099b5bb2ce3fb2e735c5073d90223bebd00cc10406a60413a6089b5fb9acee0a1b04a63a8d7db24c0bbc000587777306dd174e266c313f711e881086355b6ce66cf2bf1f5da58273a10be77813b5ffcafc1ba6b83645e326a7c1a3751496f279ba307a6cd554f2709c2f1eda0108ed23ba8264146c3e3cc0601c93260c25058bcdd25213a7834e51679afdc4b50104e3f3a3079ba45115e703096c7e0700354cd48348bbf686dcbc58be896c35a20009c2352cb46ef1d2ef9e185764650403aee87a1be071555b31cdcee0c346991da858defb8d5e164a293ce4377b54fc74b65e3acbdedcbb53c2bcc2688a0b5bd1c9010ae470b1573989f387f7c54a86325cc05978bbcbc13267e90e2fa2efb0e18bccb772252bd6d13ebf908f7f3f2caf20a45c17dec7168122a2535ea93d300fae7063000ba0e8770298d4e3567488f455455a33f1e723e1e629ba4f87928016aeaa5875561ec38bde5d934389dc657d80a927cd9d06a9d9c7ce910c98d77a576e3f31735c000f18d447c9608a076c066b30ee770910e3c133087d33e329ad0101f08f88d88e142623df87aa3842edcf34e10fd36271b49f7af73ff2a7bcf4a65a4306d59586f20111905fc99dc650d9b1b33c313e9b31dfdbc85ce57e9f31abc4841d5791a239f20e5f28e4e612db96aee2f49ae712f724466007aaf27309d0385005fe0264d33dd100127b46f2fbbbf12efb10c2e662b4449de404f6a408ad7f38c7ea40a46300930e9a3b1e02ce00b97e33fa8a87221c1fd9064ce966dc4772658b98f2ec1e28d13e7400000023280000000c002adeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef000000000000092a20416c6c20796f75722062617365206172652062656c6f6e6720746f207573";

    #[test]
    fun test_parse() {
        let (signatures, parsed) = vaa::parse_test_only(VAA_1);

        let expected_signatures =
            vector[
                guardian_signature::new(
                    bytes32::new(
                        x"9bafff633087a9587d9afb6d29bd74a3483b7a8d5619323a416fe9ca43b482cd"
                    ), // r
                    bytes32::new(
                        x"5526fabe953157cfd42eea9ffa544babc0f3a025a8a6159217b96fc9ff586d56"
                    ), // s
                    0, // recovery_id
                    0 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"c9367884940a43a1a4d86531ea33ccb41e52bd7d1679c106fdff756f3da2ca74"
                    ), // r
                    bytes32::new(
                        x"3f7c181fcf40d19151d0a8397335c1b71709279b6e4fa97b6e3de90824e841c8"
                    ), // s
                    1, // recovery_id
                    2 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"5a493b65bf12ab9b98aa4db3bfcb73df20ab854d8e5998a1552f3b3e57ea7cd3"
                    ), // r
                    bytes32::new(
                        x"546187c62cd450d12d430cae0fb48124ae68034dae602fa3e2232b55257961f9"
                    ), // s
                    1, // recovery_id
                    3 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"758e265101353923661f6df67cec3c38528ed1b68825099b5bb2ce3fb2e735c5"
                    ), // r
                    bytes32::new(
                        x"073d90223bebd00cc10406a60413a6089b5fb9acee0a1b04a63a8d7db24c0bbc"
                    ), // s
                    0, // recovery_id
                    4 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"87777306dd174e266c313f711e881086355b6ce66cf2bf1f5da58273a10be778"
                    ), // r
                    bytes32::new(
                        x"13b5ffcafc1ba6b83645e326a7c1a3751496f279ba307a6cd554f2709c2f1eda"
                    ), // s
                    1, // recovery_id
                    5 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"ed23ba8264146c3e3cc0601c93260c25058bcdd25213a7834e51679afdc4b501"
                    ), // r
                    bytes32::new(
                        x"04e3f3a3079ba45115e703096c7e0700354cd48348bbf686dcbc58be896c35a2"
                    ), // s
                    0, // recovery_id
                    8 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"c2352cb46ef1d2ef9e185764650403aee87a1be071555b31cdcee0c346991da8"
                    ), // r
                    bytes32::new(
                        x"58defb8d5e164a293ce4377b54fc74b65e3acbdedcbb53c2bcc2688a0b5bd1c9"
                    ), // s
                    1, // recovery_id
                    9 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"e470b1573989f387f7c54a86325cc05978bbcbc13267e90e2fa2efb0e18bccb7"
                    ), // r
                    bytes32::new(
                        x"72252bd6d13ebf908f7f3f2caf20a45c17dec7168122a2535ea93d300fae7063"
                    ), // s
                    0, // recovery_id
                    10 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"a0e8770298d4e3567488f455455a33f1e723e1e629ba4f87928016aeaa587556"
                    ), // r
                    bytes32::new(
                        x"1ec38bde5d934389dc657d80a927cd9d06a9d9c7ce910c98d77a576e3f31735c"
                    ), // s
                    0, // recovery_id
                    11 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"eeedc956cff4489ac55b52ca38233cdc11e88767e5cc82f664bd1d7c28dfb5a1"
                    ), // r
                    bytes32::new(
                        x"2d7d17620725aae08e499b021200919f42c50c05916cf425dcd6e59f24b4b233"
                    ), // s
                    0, // recovery_id
                    14 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"18d447c9608a076c066b30ee770910e3c133087d33e329ad0101f08f88d88e14"
                    ), // r
                    bytes32::new(
                        x"2623df87aa3842edcf34e10fd36271b49f7af73ff2a7bcf4a65a4306d59586f2"
                    ), // s
                    1, // recovery_id
                    15 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"905fc99dc650d9b1b33c313e9b31dfdbc85ce57e9f31abc4841d5791a239f20e"
                    ), // r
                    bytes32::new(
                        x"5f28e4e612db96aee2f49ae712f724466007aaf27309d0385005fe0264d33dd1"
                    ), // s
                    0, // recovery_id
                    17 // index
                ),
                guardian_signature::new(
                    bytes32::new(
                        x"7b46f2fbbbf12efb10c2e662b4449de404f6a408ad7f38c7ea40a46300930e9a"
                    ), // r
                    bytes32::new(
                        x"3b1e02ce00b97e33fa8a87221c1fd9064ce966dc4772658b98f2ec1e28d13e74"
                    ), // s
                    0, // recovery_id
                    18 // index
                )
            ];
        assert!(
            vector::length(&signatures) == vector::length(&expected_signatures),
            0
        );
        let left = cursor::new(signatures);
        let right = cursor::new(expected_signatures);
        while (!cursor::is_empty(&left)) {
            assert!(cursor::poke(&mut left) == cursor::poke(&mut right), 0);
        };
        cursor::destroy_empty(left);
        cursor::destroy_empty(right);

        assert!(vaa::guardian_set_index(&parsed) == 0, 0);
        assert!(vaa::timestamp(&parsed) == 9000, 0);

        let expected_batch_id = 12;
        assert!(vaa::batch_id(&parsed) == expected_batch_id, 0);
        assert!(vaa::nonce(&parsed) == expected_batch_id, 0);

        assert!(vaa::emitter_chain(&parsed) == 42, 0);

        let expected_emitter_address =
            external_address::from_address(
                @0xdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef
            );
        assert!(vaa::emitter_address(&parsed) == expected_emitter_address, 0);
        assert!(vaa::sequence(&parsed) == 2346, 0);

        let expected_finality = 32;
        assert!(vaa::finality(&parsed) == expected_finality, 0);
        assert!(vaa::consistency_level(&parsed) == expected_finality, 0);

        // The message Wormhole guardians sign is a hash of the actual message
        // body. So the hash we need to check against is keccak256 of this
        // message.
        let body_buf = {
            use wormhole::bytes::{Self};

            let buf = vector::empty();
            bytes::push_u32_be(&mut buf, vaa::timestamp(&parsed));
            bytes::push_u32_be(&mut buf, vaa::nonce(&parsed));
            bytes::push_u16_be(&mut buf, vaa::emitter_chain(&parsed));
            vector::append(
                &mut buf,
                external_address::to_bytes(vaa::emitter_address(&parsed))
            );
            bytes::push_u64_be(&mut buf, vaa::sequence(&parsed));
            bytes::push_u8(&mut buf, vaa::consistency_level(&parsed));
            vector::append(&mut buf, vaa::payload(&parsed));

            buf
        };

        let expected_message_hash =
            bytes32::new(sui::hash::keccak256(&body_buf));
        assert!(vaa::compute_message_hash(&parsed) == expected_message_hash, 0);

        let expected_digest =
            bytes32::new(
                sui::hash::keccak256(&sui::hash::keccak256(&body_buf))
            );
        assert!(vaa::digest(&parsed) == expected_digest, 0);

        assert!(
            vaa::take_payload(parsed) == b"All your base are belong to us",
            0
        );
    }

    #[test]
    fun test_new() {
        let (_, vaa1) = vaa::parse_test_only(VAA_1);
        let vaa2 = vaa::new_test_only(
            vaa::guardian_set_index(&vaa1),
            vaa::timestamp(&vaa1),
            vaa::nonce(&vaa1),
            vaa::emitter_chain(&vaa1),
            vaa::emitter_address(&vaa1),
            vaa::sequence(&vaa1),
            vaa::consistency_level(&vaa1),
            vaa::payload(&vaa1)
        );

        assert!(&vaa1 == &vaa2, 0);

        vaa::destroy(vaa1);
        vaa::destroy(vaa2);
    }

    #[test]
    fun test_parse_and_verify() {
        // Testing this method.
        use wormhole::vaa::{parse_and_verify};

        // Set up.
        let caller = person();
        let my_scenario = test_scenario::begin(caller);
        let scenario = &mut my_scenario;

        // Initialize Wormhole with 19 guardians.
        let wormhole_fee = 350;
        set_up_wormhole_with_guardians(scenario, wormhole_fee, guardians());

        // Prepare test to execute `parse_and_verify`.
        test_scenario::next_tx(scenario, caller);

        let worm_state = take_state(scenario);
        let the_clock = take_clock(scenario);

        let verified_vaa = parse_and_verify(&worm_state, VAA_1, &the_clock);

        // We verified all parsed output in `test_parse`. But in destroying the
        // parsed VAA, we will check the payload for the heck of it.
        assert!(
            vaa::take_payload(verified_vaa) == b"All your base are belong to us",
            0
        );

        // Clean up.
        return_state(worm_state);
        return_clock(the_clock);

        // Done.
        test_scenario::end(my_scenario);
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NO_QUORUM)]
    fun test_cannot_parse_and_verify_without_quorum() {
        // Testing this method.
        use wormhole::vaa::{parse_and_verify};

        // Set up.
        let caller = person();
        let my_scenario = test_scenario::begin(caller);
        let scenario = &mut my_scenario;

        // Initialize Wormhole with 19 guardians.
        let wormhole_fee = 350;
        set_up_wormhole_with_guardians(scenario, wormhole_fee, guardians());

        // Prepare test to execute `parse_and_verify`.
        test_scenario::next_tx(scenario, caller);

        let worm_state = take_state(scenario);
        let the_clock = take_clock(scenario);

        // You shall not pass!
        let verified_vaa = parse_and_verify(&worm_state, VAA_NO_QUORUM, &the_clock);

        // Clean up.
        vaa::destroy(verified_vaa);

        abort 42
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_NON_INCREASING_SIGNERS)]
    fun test_cannot_parse_and_verify_non_increasing() {
        // Testing this method.
        use wormhole::vaa::{parse_and_verify};

        // Set up.
        let caller = person();
        let my_scenario = test_scenario::begin(caller);
        let scenario = &mut my_scenario;

        // Initialize Wormhole with 19 guardians.
        let wormhole_fee = 350;
        set_up_wormhole_with_guardians(scenario, wormhole_fee, guardians());

        // Prepare test to execute `parse_and_verify`.
        test_scenario::next_tx(scenario, caller);

        let worm_state = take_state(scenario);
        let the_clock = take_clock(scenario);

        // You shall not pass!
        let verified_vaa =
            parse_and_verify(&worm_state, VAA_DOUBLE_SIGNED, &the_clock);

        // Clean up.
        vaa::destroy(verified_vaa);

        abort 42
    }

    #[test]
    #[expected_failure(abort_code = vaa::E_INVALID_SIGNATURE)]
    fun test_cannot_parse_and_verify_invalid_signature() {
        // Testing this method.
        use wormhole::vaa::{parse_and_verify};

        // Set up.
        let caller = person();
        let my_scenario = test_scenario::begin(caller);
        let scenario = &mut my_scenario;

        // Initialize Wormhole with 19 guardians. But reverse the order so the
        // signatures will not match.
        let initial_guardians = guardians();
        std::vector::reverse(&mut initial_guardians);

        let wormhole_fee = 350;
        set_up_wormhole_with_guardians(
            scenario,
            wormhole_fee,
            initial_guardians
        );

        // Prepare test to execute `parse_and_verify`.
        test_scenario::next_tx(scenario, caller);

        let worm_state = take_state(scenario);
        let the_clock = take_clock(scenario);

        // You shall not pass!
        let verified_vaa = parse_and_verify(&worm_state, VAA_1, &the_clock);

        // Clean up.
        vaa::destroy(verified_vaa);

        abort 42
    }

    #[test]
    #[expected_failure(abort_code = wormhole::package_utils::E_NOT_CURRENT_VERSION)]
    fun test_cannot_parse_and_verify_outdated_version() {
        // Testing this method.
        use wormhole::vaa::{parse_and_verify};

        // Set up.
        let caller = person();
        let my_scenario = test_scenario::begin(caller);
        let scenario = &mut my_scenario;

        // Initialize Wormhole with 19 guardians.
        let wormhole_fee = 350;
        set_up_wormhole_with_guardians(scenario, wormhole_fee, guardians());

        // Prepare test to execute `parse_and_verify`.
        test_scenario::next_tx(scenario, caller);

        let worm_state = take_state(scenario);
        let the_clock = take_clock(scenario);

        // Conveniently roll version back.
        state::reverse_migrate_version(&mut worm_state);

        // Simulate executing with an outdated build by upticking the minimum
        // required version for `publish_message` to something greater than
        // this build.
        state::migrate_version_test_only(
            &mut worm_state,
            version_control::previous_version_test_only(),
            version_control::next_version()
        );

        // You shall not pass!
        let verified_vaa = parse_and_verify(&worm_state, VAA_1, &the_clock);

        // Clean up.
        vaa::destroy(verified_vaa);

        abort 42
    }
}

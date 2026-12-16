// SPDX-License-Identifier: Apache 2

/// This module implements the publication of Guardians' ML-DSA-65 public keys,
/// which `wormhole::vaa` needs to verify SchemeMLDSA65 signatures since they
/// cannot be recovered from signatures (see
/// whitepapers/0018_post_quantum_cryptography.md).
///
/// Anyone may publish a key: a key is stored by its commitment,
/// keccak256(public key), and a guardian set refers to keys only by
/// commitment, so publishing a key authorizes nothing. A key kept across
/// guardian sets is published once. secp256k1 keys are recovered from
/// signatures, so they are not published.
module wormhole::public_keys {
    use sui::hash::{keccak256};
    use std::vector::{Self};

    use wormhole::bytes32::{Self, Bytes32};
    use wormhole::state::{Self, State};

    /// The public key is not a 1,952-byte ML-DSA-65 public key.
    const E_INVALID_PUBLIC_KEY_LENGTH: u64 = 0;

    const MLDSA65_PUBLIC_KEY_LEN: u64 = 1952;

    /// Event reflecting a newly published key.
    struct PublicKeyPublished has drop, copy {
        commitment: Bytes32
    }

    /// Publishes an ML-DSA-65 public key, encoded as in FIPS 204, and returns
    /// its commitment. Publishing a key again does nothing.
    public fun publish_mldsa65_public_key(
        wormhole_state: &mut State,
        public_key: vector<u8>
    ): Bytes32 {
        // This capability ensures that the current build version is used.
        let latest_only = state::assert_latest_only(wormhole_state);

        // FIPS 204 requires rejecting keys of any other length.
        assert!(
            vector::length(&public_key) == MLDSA65_PUBLIC_KEY_LEN,
            E_INVALID_PUBLIC_KEY_LENGTH
        );

        let commitment = bytes32::new(keccak256(&public_key));
        if (!state::has_public_key(wormhole_state, commitment)) {
            state::add_public_key(
                &latest_only,
                wormhole_state,
                commitment,
                public_key
            );
            sui::event::emit(PublicKeyPublished { commitment });
        };

        commitment
    }
}

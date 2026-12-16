// SPDX-License-Identifier: Apache 2

/// This module implements the signature schemes of VAA v2 and this chain's
/// verification policy (see whitepapers/0018_post_quantum_cryptography.md).
///
/// A set of schemes is a `u256` bitmap in which bit n is SchemeID n, as in
/// `SetVerificationPolicy`.
///
/// Sui verifies every scheme it accepts natively, in `wormhole::vaa`: a policy
/// cannot name verifiers, since Move cannot call a package chosen at runtime.
module wormhole::verification_policy {
    use std::vector::{Self};

    /// secp256k1 ECDSA, encoded exactly as a VAA v1 signature: r | s | v.
    const SCHEME_SECP256K1: u8 = 1;
    /// FIPS 204 ML-DSA-65, pure mode with the empty context string, over the
    /// 32-byte message keccak256(VAA_DIGEST_PREFIX || digest). Sui verifies it
    /// with `sui::mldsa::mldsa65_verify`.
    const SCHEME_MLDSA65: u8 = 3;

    const MAX_U256: u256 =
        0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff;

    /// This chain's verification policy:
    ///  - a valid VAA reaches quorum in at least one accepted scheme, and in
    ///    every required scheme
    ///  - a valid governance VAA also reaches quorum in every
    ///    governance-required scheme
    struct VerificationPolicy has store, copy, drop {
        /// Index of the `SetVerificationPolicy` that set this policy.
        index: u64,
        accepted: u256,
        required: u256,
        governance_required: u256
    }

    /// The initial policy: accept secp256k1 and require it for governance,
    /// which matches the behavior before VAA v2.
    public fun initial(): VerificationPolicy {
        let secp256k1 = of(SCHEME_SECP256K1);
        VerificationPolicy {
            index: 0,
            accepted: secp256k1,
            required: 0,
            governance_required: secp256k1
        }
    }

    public fun new(
        index: u64,
        accepted: u256,
        required: u256,
        governance_required: u256
    ): VerificationPolicy {
        VerificationPolicy { index, accepted, required, governance_required }
    }

    public fun index(self: &VerificationPolicy): u64 {
        self.index
    }

    public fun accepted(self: &VerificationPolicy): u256 {
        self.accepted
    }

    public fun required(self: &VerificationPolicy): u256 {
        self.required
    }

    public fun governance_required(self: &VerificationPolicy): u256 {
        self.governance_required
    }

    public fun scheme_secp256k1(): u8 {
        SCHEME_SECP256K1
    }

    public fun scheme_mldsa65(): u8 {
        SCHEME_MLDSA65
    }

    /// The schemes that Sui verifies itself.
    public fun native_schemes(): u256 {
        of(SCHEME_SECP256K1) | of(SCHEME_MLDSA65)
    }

    /// The set of only `scheme_id`.
    public fun of(scheme_id: u8): u256 {
        1u256 << scheme_id
    }

    public fun contains(schemes: u256, scheme_id: u8): bool {
        schemes & of(scheme_id) != 0
    }

    public fun is_subset(schemes: u256, of_schemes: u256): bool {
        schemes & (of_schemes ^ MAX_U256) == 0
    }

    public fun from_ids(scheme_ids: vector<u8>): u256 {
        let schemes = 0;
        let (i, n) = (0, vector::length(&scheme_ids));
        while (i < n) {
            schemes = schemes | of(*vector::borrow(&scheme_ids, i));
            i = i + 1;
        };
        schemes
    }

    /// The SchemeIDs in `schemes`, in ascending order.
    public fun to_ids(schemes: u256): vector<u8> {
        let ids = vector::empty();
        let id: u16 = 0;
        while (id < 256) {
            if (contains(schemes, (id as u8))) {
                vector::push_back(&mut ids, (id as u8));
            };
            id = id + 1;
        };
        ids
    }
}

#[test_only]
module wormhole::verification_policy_tests {
    use wormhole::verification_policy::{Self};

    #[test]
    fun test_schemes() {
        let schemes = verification_policy::from_ids(vector[1, 3, 255]);
        assert!(verification_policy::to_ids(schemes) == vector[1, 3, 255], 0);
        assert!(verification_policy::contains(schemes, 255), 0);
        assert!(!verification_policy::contains(schemes, 2), 0);
        assert!(verification_policy::is_subset(verification_policy::of(3), schemes), 0);
        assert!(!verification_policy::is_subset(verification_policy::of(2), schemes), 0);
        assert!(verification_policy::is_subset(0, 0), 0);
        assert!(verification_policy::native_schemes() == 0xa, 0);

        let initial = verification_policy::initial();
        assert!(verification_policy::index(&initial) == 0, 0);
        assert!(verification_policy::accepted(&initial) == 2, 0);
        assert!(verification_policy::required(&initial) == 0, 0);
        assert!(verification_policy::governance_required(&initial) == 2, 0);
    }
}

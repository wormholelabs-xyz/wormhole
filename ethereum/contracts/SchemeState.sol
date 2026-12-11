// contracts/SchemeState.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

// SchemeIDs (see whitepapers/0018_post_quantum_cryptography.md)
uint8 constant SCHEME_SECP256K1 = 1;

// Scheme bitmaps: bit n is SchemeID n
uint256 constant SCHEMES_SECP256K1 = 1 << SCHEME_SECP256K1;
// Schemes that Core verifies itself, without a verifier
uint256 constant SCHEMES_NATIVE = SCHEMES_SECP256K1;

/**
 * @dev Storage for signature schemes: guardian set key commitments and the
 * verification policy. It lives in its own ERC-7201 namespace rather than in
 * `Storage.WormholeState`, so it cannot collide with existing state.
 */
library SchemeState {
    struct GuardianSetSchemes {
        // Bit n is set if the set has keys for SchemeID n
        uint256 schemes;
        uint8 numGuardians;
    }

    /// @custom:storage-location erc7201:wormhole.core.schemes.storage
    struct Layout {
        // Mapping of guardian_set_index => schemes with keys in that set, and
        // its number of guardians. Unset for sets created by the original
        // guardian set upgrade (action 2), which only have secp256k1 keys.
        mapping(uint32 => GuardianSetSchemes) guardianSetSchemes;

        // Mapping of guardian_set_index => scheme_id => key commitments, in
        // guardian index order
        mapping(uint32 => mapping(uint8 => bytes32[])) guardianSetCommitments;

        // Verification policy. Zero acceptedSchemes means the initial policy,
        // which accepts only secp256k1 and requires it for governance.
        uint256 acceptedSchemes;
        uint256 requiredSchemes;
        // Schemes in which governance VAAs must also reach quorum
        uint256 governanceRequiredSchemes;
        uint64 verificationPolicyIndex;

        // Mapping of scheme_id => verifier, for accepted schemes that are not
        // verified natively
        mapping(uint8 => address) schemeVerifiers;
    }

    /// @dev `keccak256(abi.encode(uint256(keccak256("wormhole.core.schemes.storage")) - 1))
    ///       & ~bytes32(uint256(0xff))` — precomputed per ERC-7201.
    bytes32 internal constant LAYOUT_SLOT =
        0x0282942cba787faee19a31c0732740aa728eadd894906fff54c011b74a660600;

    function data() internal pure returns (Layout storage l) {
        bytes32 slot = LAYOUT_SLOT;
        assembly {
            l.slot := slot
        }
    }
}

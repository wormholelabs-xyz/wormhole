// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.4;

// The Core Foundry project (ethereum/) has the same remapping, so that its tests
// can use this verifier with Core. This file also builds with Core's solc 0.8.4.
import {ISchemeVerifier} from "wormhole-core/interfaces/ISchemeVerifier.sol";

/// @title  PreVerifiedSchemeVerifier: a scheme verifier that only accepts
///         signatures that were verified ahead of time
/// @notice PROOF OF CONCEPT. Verifying a quorum of 13 ML-DSA-44 signatures
///         costs more gas than one transaction may use under EIP-7825, so this
///         verifier splits the work: anyone first calls preVerify, over one or
///         more transactions, which checks signatures with the inner verifier
///         and records each (commitment, digest) that verified. The VAA then
///         carries the 1-byte PRE_VERIFIED marker in place of each signature,
///         and verify returns whether that key's signature of that digest was
///         recorded.
///
///         Core needs no change: it still checks guardian indices, quorum,
///         guardian set expiry and the policy, and asks this verifier about
///         each guardian's signature as it would any other verifier.
///
///         The records live here, not in Core, so a verification policy that
///         names a different verifier starts with no records: nothing that an
///         earlier inner verifier accepted carries over. Records are keyed by
///         key commitment, not guardian set, so a key kept across guardian
///         sets reuses them.
/// @dev    UNAUDITED. verify never checks a signature itself: a full signature
///         passed to it is rejected.
contract PreVerifiedSchemeVerifier is ISchemeVerifier {
    /// @notice The signature a VAA carries for a pre-verified signature. Core
    ///         requires every signature in a block to be at least 1 byte long.
    bytes1 public constant PRE_VERIFIED = 0x00;

    /// @notice The verifier that preVerify checks signatures with.
    ISchemeVerifier public immutable inner;

    /// @notice Whether the key with this commitment signed this digest, as
    ///         checked by preVerify.
    mapping(bytes32 => mapping(bytes32 => bool)) public preVerified;

    event SignaturePreVerified(bytes32 indexed commitment, bytes32 indexed digest);

    error InnerVerifierHasNoCode();
    error LengthMismatch();
    error InvalidSignature(uint256 index);

    constructor(ISchemeVerifier inner_) {
        if (address(inner_).code.length == 0) revert InnerVerifierHasNoCode();
        inner = inner_;
    }

    /// @notice Checks signatures of `digest` with the inner verifier and
    ///         records each one that is valid. Signatures already recorded are
    ///         skipped, so batches may overlap and anyone may submit them.
    ///         Reverts if any signature is invalid, so nothing is recorded.
    function preVerify(bytes32 digest, bytes32[] calldata commitments, bytes[] calldata signatures) external {
        if (commitments.length != signatures.length) revert LengthMismatch();
        for (uint256 i = 0; i < commitments.length; ++i) {
            bytes32 commitment = commitments[i];
            if (preVerified[commitment][digest]) continue;
            if (!_innerVerify(commitment, digest, signatures[i])) revert InvalidSignature(i);
            preVerified[commitment][digest] = true;
            emit SignaturePreVerified(commitment, digest);
        }
    }

    /// @notice True iff `signature` is the PRE_VERIFIED marker and the key
    ///         with this commitment's signature of `digest` was pre-verified.
    function verify(bytes32 commitment, bytes32 digest, bytes calldata signature)
        external
        view
        override
        returns (bool)
    {
        return signature.length == 1 && signature[0] == PRE_VERIFIED && preVerified[commitment][digest];
    }

    /// @dev As Core calls a verifier: one that reverts, or returns anything but
    ///      true, rejects the signature.
    function _innerVerify(bytes32 commitment, bytes32 digest, bytes calldata signature) private view returns (bool) {
        (
            bool success,
            bytes memory result
            // Not abi.encodeCall, which needs solc 0.8.11: Core builds with 0.8.4.
        ) = address(inner)
            .staticcall(abi.encodeWithSelector(ISchemeVerifier.verify.selector, commitment, digest, signature));
        return success && result.length == 32 && abi.decode(result, (uint256)) == 1;
    }
}

// contracts/interfaces/ISchemeVerifier.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

/**
 * @dev The standard interface of a signature scheme verifier on EVM (see
 * whitepapers/0018_post_quantum_cryptography.md). The verification policy
 * names one verifier for each accepted scheme that Core does not verify
 * natively. Core checks guardian indices, quorum, guardian set expiry and
 * the policy; the verifier only checks one signature. Verifiers SHOULD be
 * immutable.
 */
interface ISchemeVerifier {
    /// True iff `signature` is valid for `digest` under the key with this commitment.
    function verify(bytes32 commitment, bytes32 digest, bytes calldata signature) external view returns (bool);
}

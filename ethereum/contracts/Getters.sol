// contracts/Getters.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "./State.sol";
import "./SchemeState.sol";

contract Getters is State {
    function getGuardianSet(uint32 index) public view returns (Structs.GuardianSet memory) {
        return _state.guardianSets[index];
    }

    function getCurrentGuardianSetIndex() public view returns (uint32) {
        return _state.guardianSetIndex;
    }

    function getGuardianSetExpiry() public view returns (uint32) {
        return _state.guardianSetExpiry;
    }

    function governanceActionIsConsumed(bytes32 hash) public view returns (bool) {
        return _state.consumedGovernanceActions[hash];
    }

    function isInitialized(address impl) public view returns (bool) {
        return _state.initializedImplementations[impl];
    }

    function chainId() public view returns (uint16) {
        return _state.provider.chainId;
    }

    function evmChainId() public view returns (uint256) {
        return _state.evmChainId;
    }

    function isFork() public view returns (bool) {
        return evmChainId() != block.chainid;
    }

    function governanceChainId() public view returns (uint16){
        return _state.provider.governanceChainId;
    }

    function governanceContract() public view returns (bytes32){
        return _state.provider.governanceContract;
    }

    function messageFee() public view returns (uint256) {
        return _state.messageFee;
    }

    function nextSequence(address emitter) public view returns (uint64) {
        return _state.sequences[emitter];
    }

    /// @dev Bit n is set if guardian set `index` has keys for SchemeID n.
    function getGuardianSetSchemes(uint32 index) public view returns (uint256 schemes) {
        schemes = SchemeState.data().guardianSetSchemes[index].schemes;
        // Sets from the original guardian set upgrade only have secp256k1 keys
        if (schemes == 0 && _state.guardianSets[index].keys.length > 0) {
            schemes = SCHEMES_SECP256K1;
        }
    }

    /// @dev The number of guardians in guardian set `index`, which is shared by all its schemes.
    function getGuardianSetSize(uint32 index) public view returns (uint256 numGuardians) {
        numGuardians = SchemeState.data().guardianSetSchemes[index].numGuardians;
        if (numGuardians == 0) {
            numGuardians = _state.guardianSets[index].keys.length;
        }
    }

    /// @dev The key commitments of guardian set `index` for `schemeId`, in guardian index order.
    /// Empty for sets from the original guardian set upgrade, which only store addresses.
    function getGuardianSetCommitments(uint32 index, uint8 schemeId) public view returns (bytes32[] memory) {
        return SchemeState.data().guardianSetCommitments[index][schemeId];
    }

    /// @dev Bit n is set if SchemeID n is accepted on this chain.
    function getAcceptedSchemes() public view returns (uint256 accepted) {
        accepted = SchemeState.data().acceptedSchemes;
        if (accepted == 0) {
            accepted = SCHEMES_SECP256K1;
        }
    }

    /// @dev Bit n is set if SchemeID n is required on this chain.
    function getRequiredSchemes() public view returns (uint256) {
        return SchemeState.data().requiredSchemes;
    }

    /// @dev Bit n is set if governance VAAs must reach quorum in SchemeID n on this chain, in addition
    /// to the required schemes.
    function getGovernanceRequiredSchemes() public view returns (uint256) {
        SchemeState.Layout storage s = SchemeState.data();
        if (s.acceptedSchemes == 0) {
            // The initial policy
            return SCHEMES_SECP256K1;
        }
        return s.governanceRequiredSchemes;
    }

    function getVerificationPolicyIndex() public view returns (uint64) {
        return SchemeState.data().verificationPolicyIndex;
    }

    /// @dev The verifier of an accepted scheme that is not verified natively, otherwise zero.
    function getSchemeVerifier(uint8 schemeId) public view returns (address) {
        return SchemeState.data().schemeVerifiers[schemeId];
    }
}
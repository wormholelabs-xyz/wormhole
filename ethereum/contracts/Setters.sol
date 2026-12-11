// contracts/Setters.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "./State.sol";
import "./SchemeState.sol";

contract Setters is State {
    function updateGuardianSetIndex(uint32 newIndex) internal {
        _state.guardianSetIndex = newIndex;
    }

    function expireGuardianSet(uint32 index) internal {
        _state.guardianSets[index].expirationTime = uint32(block.timestamp) + 86400;
    }

    function storeGuardianSet(Structs.GuardianSet memory set, uint32 index) internal {
        uint setLength = set.keys.length;
        for (uint i = 0; i < setLength; i++) {
            require(set.keys[i] != address(0), "Invalid key");
        }
        _state.guardianSets[index] = set;
    }

    function storeGuardianSetSchemes(uint32 index, uint256 schemes, uint8 numGuardians) internal {
        SchemeState.data().guardianSetSchemes[index] = SchemeState.GuardianSetSchemes({
            schemes: schemes,
            numGuardians: numGuardians
        });
    }

    function storeGuardianSetCommitments(uint32 index, uint8 schemeId, bytes32[] memory commitments) internal {
        SchemeState.data().guardianSetCommitments[index][schemeId] = commitments;
    }

    function setVerificationPolicy(uint64 policyIndex, uint256 accepted, uint256 required, uint256 governanceRequired) internal {
        SchemeState.Layout storage s = SchemeState.data();
        s.verificationPolicyIndex = policyIndex;
        s.acceptedSchemes = accepted;
        s.requiredSchemes = required;
        s.governanceRequiredSchemes = governanceRequired;
    }

    function setSchemeVerifier(uint8 schemeId, address verifier) internal {
        SchemeState.data().schemeVerifiers[schemeId] = verifier;
    }

    function setInitialized(address implementatiom) internal {
        _state.initializedImplementations[implementatiom] = true;
    }

    function setGovernanceActionConsumed(bytes32 hash) internal {
        _state.consumedGovernanceActions[hash] = true;
    }

    function setChainId(uint16 chainId) internal {
        _state.provider.chainId = chainId;
    }

    function setGovernanceChainId(uint16 chainId) internal {
        _state.provider.governanceChainId = chainId;
    }

    function setGovernanceContract(bytes32 governanceContract) internal {
        _state.provider.governanceContract = governanceContract;
    }

    function setMessageFee(uint256 newFee) internal {
        _state.messageFee = newFee;
    }

    function setNextSequence(address emitter, uint64 sequence) internal {
        _state.sequences[emitter] = sequence;
    }

    function setEvmChainId(uint256 evmChainId) internal {
        require(evmChainId == block.chainid, "invalid evmChainId");
        _state.evmChainId = evmChainId;
    }
}
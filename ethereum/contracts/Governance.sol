// contracts/Governance.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "./Structs.sol";
import "./GovernanceStructs.sol";
import "./Messages.sol";
import "./Setters.sol";

import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Upgrade.sol";

/**
 * @dev `Governance` defines a means to enacting changes to the core bridge contract,
 * guardianSets, message fees, and transfer fees
 */
abstract contract Governance is GovernanceStructs, Messages, Setters, ERC1967Upgrade {
    event ContractUpgraded(address indexed oldContract, address indexed newContract);
    event GuardianSetAdded(uint32 indexed index);
    event VerificationPolicySet(uint64 indexed policyIndex, uint256 acceptedSchemes, uint256 requiredSchemes, uint256 governanceRequiredSchemes);

    // "Core" (left padded)
    bytes32 constant module = 0x00000000000000000000000000000000000000000000000000000000436f7265;

    /**
     * @dev Upgrades a contract via Governance VAA/VM
     */
    function submitContractUpgrade(bytes memory _vm) public {
        require(!isFork(), "invalid fork");

        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.ContractUpgrade memory upgrade = parseContractUpgrade(vm.payload);

        // Verify the VAA is for this module
        require(upgrade.module == module, "Invalid Module");

        // Verify the VAA is for this chain
        require(upgrade.chain == chainId(), "Invalid Chain");

        // Record the governance action as consumed
        setGovernanceActionConsumed(vm.hash);

        // Upgrades the implementation to the new contract
        upgradeImplementation(upgrade.newContract);
    }

    /**
     * @dev Sets a `messageFee` via Governance VAA/VM
     */
    function submitSetMessageFee(bytes memory _vm) public {
        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.SetMessageFee memory upgrade = parseSetMessageFee(vm.payload);

        // Verify the VAA is for this module
        require(upgrade.module == module, "Invalid Module");

        // Verify the VAA is for this chain
        require(upgrade.chain == chainId() && !isFork(), "Invalid Chain");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Updates the messageFee
        setMessageFee(upgrade.messageFee);
    }

    /**
     * @dev Deploys a new `guardianSet` via Governance VAA/VM
     */
    function submitNewGuardianSet(bytes memory _vm) public {
        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.GuardianSetUpgrade memory upgrade = parseGuardianSetUpgrade(vm.payload);

        // Verify the VAA is for this module
        require(upgrade.module == module, "invalid Module");

        // This upgrade only installs secp256k1 keys, so it would leave any other accepted scheme
        // without keys
        require(getAcceptedSchemes() & ~SCHEMES_SECP256K1 == 0, "use GuardianSetUpgradeV2");

        // Verify the VAA is for this chain
        require((upgrade.chain == chainId() && !isFork()) || upgrade.chain == 0, "invalid Chain");

        // Verify the Guardian Set keys are not empty, this guards
        // against the accidential upgrade to an empty GuardianSet
        require(upgrade.newGuardianSet.keys.length > 0, "new guardian set is empty");

        // Verify that the index is incrementing via a predictable +1 pattern
        require(upgrade.newGuardianSetIndex == getCurrentGuardianSetIndex() + 1, "index must increase in steps of 1");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Trigger a time-based expiry of current guardianSet
        expireGuardianSet(getCurrentGuardianSetIndex());

        // Add the new guardianSet to guardianSets
        storeGuardianSet(upgrade.newGuardianSet, upgrade.newGuardianSetIndex);

        // Makes the new guardianSet effective
        updateGuardianSetIndex(upgrade.newGuardianSetIndex);
    }

    /**
     * @dev Deploys a new `guardianSet` with key commitments for each scheme via Governance VAA/VM
     * (GuardianSetUpgradeV2). Commitments of schemes this chain cannot verify are kept, so that
     * every chain's guardian set index advances together.
     */
    function submitNewGuardianSetV2(bytes memory _vm) public {
        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.GuardianSetUpgradeV2 memory upgrade = parseGuardianSetUpgradeV2(vm.payload);

        // Verify the VAA is for this module
        require(upgrade.module == module, "invalid Module");

        // Verify the VAA is for this chain
        require((upgrade.chain == chainId() && !isFork()) || upgrade.chain == 0, "invalid Chain");

        // Guard against an accidental upgrade to an empty GuardianSet
        require(upgrade.numGuardians > 0, "new guardian set is empty");

        // Verify that the index is incrementing via a predictable +1 pattern
        uint32 newIndex = upgrade.newGuardianSetIndex;
        require(newIndex == getCurrentGuardianSetIndex() + 1, "index must increase in steps of 1");

        // Bit n is set if the new set has keys for SchemeID n
        uint256 schemes = 0;
        Structs.GuardianSet memory newGuardianSet;
        for (uint i = 0; i < upgrade.schemes.length; i++) {
            GovernanceStructs.SchemeKeys memory schemeKeys = upgrade.schemes[i];
            schemes |= uint256(1) << schemeKeys.schemeId;

            // The secp256k1 address of each guardian is commitment[12:]
            if (schemeKeys.schemeId == SCHEME_SECP256K1) {
                newGuardianSet.keys = new address[](upgrade.numGuardians);
                for (uint j = 0; j < upgrade.numGuardians; j++) {
                    newGuardianSet.keys[j] = address(uint160(uint256(schemeKeys.keyCommitments[j])));
                }
            }
        }

        // Every accepted scheme must keep keys; to retire a scheme, governance first stops accepting it
        require(getAcceptedSchemes() & ~schemes == 0, "missing keys for an accepted scheme");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Trigger a time-based expiry of current guardianSet, for all schemes at once
        expireGuardianSet(getCurrentGuardianSetIndex());

        // Add the new guardianSet to guardianSets (storeGuardianSet rejects zero addresses)
        storeGuardianSet(newGuardianSet, newIndex);
        storeGuardianSetSchemes(newIndex, schemes, upgrade.numGuardians);
        for (uint i = 0; i < upgrade.schemes.length; i++) {
            storeGuardianSetCommitments(newIndex, upgrade.schemes[i].schemeId, upgrade.schemes[i].keyCommitments);
        }

        // Makes the new guardianSet effective
        updateGuardianSetIndex(newIndex);
    }

    /**
     * @dev Sets this chain's complete verification policy via Governance VAA/VM
     * (SetVerificationPolicy): accepted, required and governance-required schemes, and a verifier for
     * each accepted scheme that is not verified natively.
     */
    function submitSetVerificationPolicy(bytes memory _vm) public {
        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.SetVerificationPolicy memory policy = parseSetVerificationPolicy(vm.payload);

        // Verify the VAA is for this module
        require(policy.module == module, "invalid Module");

        // Verify the VAA is for this chain
        require(policy.chain == chainId() && !isFork(), "invalid Chain");

        // Policies never go backwards, but may skip ahead
        require(policy.policyIndex > getVerificationPolicyIndex(), "policy index must increase");

        // SchemeID 0 is invalid. Since required and governance-required must be subsets of accepted,
        // their bit 0 is clear too.
        require(policy.accepted != 0 && policy.accepted & 1 == 0, "invalid accepted schemes");
        require(policy.required & ~policy.accepted == 0, "required schemes must be accepted");
        require(policy.governanceRequired & ~policy.accepted == 0, "governance-required schemes must be accepted");

        // Every accepted scheme must have keys in the current guardian set
        require(
            policy.accepted & ~getGuardianSetSchemes(getCurrentGuardianSetIndex()) == 0,
            "accepted scheme has no keys in the current guardian set"
        );

        // Exactly one verifier for each accepted scheme that is not native, and no others. The parser
        // checked that they are in strictly ascending SchemeID order, so none is repeated.
        uint256 needVerifiers = policy.accepted & ~SCHEMES_NATIVE;
        uint256 haveVerifiers = 0;
        for (uint i = 0; i < policy.verifiers.length; i++) {
            uint256 scheme = uint256(1) << policy.verifiers[i].schemeId;
            require(needVerifiers & scheme != 0, "verifier for a native or unaccepted scheme");
            require(uint256(policy.verifiers[i].verifier) >> 160 == 0, "invalid verifier address");
            require(address(uint160(uint256(policy.verifiers[i].verifier))).code.length > 0, "verifier has no code");
            haveVerifiers |= scheme;
        }
        require(haveVerifiers == needVerifiers, "missing verifier for an accepted scheme");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Remove the previous policy's verifiers, so a scheme accepted again names its verifier again
        uint256 oldVerifiers = getAcceptedSchemes() & ~SCHEMES_NATIVE;
        for (uint i = 0; oldVerifiers != 0; i++) {
            if (oldVerifiers & (uint256(1) << i) != 0) {
                setSchemeVerifier(uint8(i), address(0));
                oldVerifiers &= ~(uint256(1) << i);
            }
        }

        for (uint i = 0; i < policy.verifiers.length; i++) {
            setSchemeVerifier(policy.verifiers[i].schemeId, address(uint160(uint256(policy.verifiers[i].verifier))));
        }

        setVerificationPolicy(policy.policyIndex, policy.accepted, policy.required, policy.governanceRequired);

        emit VerificationPolicySet(policy.policyIndex, policy.accepted, policy.required, policy.governanceRequired);
    }

    /**
     * @dev Submits transfer fees to the recipient via Governance VAA/VM
     */
    function submitTransferFees(bytes memory _vm) public {
        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        // Obtains the transfer from the VAA payload
        GovernanceStructs.TransferFees memory transfer = parseTransferFees(vm.payload);

        // Verify the VAA is for this module
        require(transfer.module == module, "invalid Module");

        // Verify the VAA is for this chain
        require((transfer.chain == chainId() && !isFork()) || transfer.chain == 0, "invalid Chain");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Obtains the recipient address to be paid transfer fees
        address payable recipient = payable(address(uint160(uint256(transfer.recipient))));

        // Transfers transfer fees to the recipient
        recipient.transfer(transfer.amount);
    }

    /**
    * @dev Updates the `chainId` and `evmChainId` on a forked chain via Governance VAA/VM
    */
    function submitRecoverChainId(bytes memory _vm) public {
        require(isFork(), "not a fork");

        // Verify the VAA is valid before processing it
        Structs.VM memory vm = parseAndVerifyGovernanceVM(_vm);

        GovernanceStructs.RecoverChainId memory rci = parseRecoverChainId(vm.payload);

        // Verify the VAA is for this module
        require(rci.module == module, "invalid Module");

        // Verify the VAA is for this chain
        require(rci.evmChainId == block.chainid, "invalid EVM Chain");

        // Record the governance action as consumed to prevent reentry
        setGovernanceActionConsumed(vm.hash);

        // Update the chainIds
        setEvmChainId(rci.evmChainId);
        setChainId(rci.newChainId);
    }

    /**
     * @dev Upgrades the `currentImplementation` with a `newImplementation`
     */
    function upgradeImplementation(address newImplementation) internal {
        address currentImplementation = _getImplementation();

        _upgradeTo(newImplementation);

        // Call initialize function of the new implementation
        (bool success, bytes memory reason) = newImplementation.delegatecall(abi.encodeWithSignature("initialize()"));

        require(success, string(reason));

        emit ContractUpgraded(currentImplementation, newImplementation);
    }

    /**
     * @dev Parses a Governance VAA/VM (v1 or v2) and reverts unless it is valid. Governance VAAs
     * must also reach quorum in every governance-required scheme, so that a scheme can be accepted,
     * and its verifier exercised, before governance depends on it.
     */
    function parseAndVerifyGovernanceVM(bytes memory encodedVM) internal view returns (Structs.VM memory vm) {
        SignatureBlock[] memory blocks;
        (vm, blocks) = parseVMInternal(encodedVM);

        // Verify the VAA is valid, also requiring every governance-required scheme
        (bool isValid, string memory reason) = verifyParsedVM(vm, encodedVM, blocks, getGovernanceRequiredSchemes());
        require(isValid, reason);

        // only current guardianset can sign governance packets
        require(vm.guardianSetIndex == getCurrentGuardianSetIndex(), "not signed by current guardian set");

        // Verify the VAA is from the governance chain (Solana)
        require(uint16(vm.emitterChainId) == governanceChainId(), "wrong governance chain");

        // Verify the emitter contract is the governance contract (0x4 left padded)
        require(vm.emitterAddress == governanceContract(), "wrong governance contract");

        // Verify this governance action hasn't already been
        // consumed to prevent reentry and replay
        require(!governanceActionIsConsumed(vm.hash), "governance action already consumed");
    }
}
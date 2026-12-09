// contracts/Messages.sol
// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;
pragma experimental ABIEncoderV2;

import "./Getters.sol";
import "./Structs.sol";
import "./libraries/external/BytesLib.sol";
import "./interfaces/ISchemeVerifier.sol";


contract Messages is Getters {
    using BytesLib for bytes;

    /// @dev The signatures of one scheme: a VAA v2 signature block, or the signatures of a VAA v1
    struct SignatureBlock {
        uint8 schemeId;
        uint8 numSignatures;
        // Offset in the encoded VM of the first signature's guardian index
        uint256 offset;
        // Length of each signature, excluding its guardian index
        uint256 signatureLength;
    }

    /**
     * @dev parseAndVerifyVM serves to parse an encodedVM (VAA v1 or v2) and wholy validate it for
     * consumption, applying this chain's verification policy
     */
    function parseAndVerifyVM(bytes calldata encodedVM) public view returns (Structs.VM memory vm, bool valid, string memory reason) {
        return parseAndVerifyVMWithRequiredSchemes(encodedVM, 0);
    }

    /**
     * @dev Like parseAndVerifyVM, but also requires quorum in `additionalRequiredSchemes` (bit n is
     * SchemeID n), beyond this chain's required schemes. Each must be accepted on this chain, so an
     * integrator can require more schemes than the policy, but never fewer.
     */
    function parseAndVerifyVMWithRequiredSchemes(bytes calldata encodedVM, uint256 additionalRequiredSchemes) public view returns (Structs.VM memory vm, bool valid, string memory reason) {
        bytes memory encoded = encodedVM;
        SignatureBlock[] memory blocks;
        (vm, blocks) = parseVMInternal(encoded);
        (valid, reason) = verifyParsedVM(vm, encoded, blocks, additionalRequiredSchemes);
    }

    /**
     * @dev Verifies a VM parsed by parseVMInternal against this chain's verification policy, with
     * `additionalRequiredSchemes` also required
     */
    function verifyParsedVM(
        Structs.VM memory vm,
        bytes memory encodedVM,
        SignatureBlock[] memory blocks,
        uint256 additionalRequiredSchemes
    ) internal view returns (bool valid, string memory reason) {
        if (vm.version == 1) {
            (valid, reason) = checkVersion1Policy(additionalRequiredSchemes);
            if (!valid) {
                return (false, reason);
            }
            /// setting checkHash to false as we can trust the hash field in this case given that parseVMInternal computes and then sets the hash field
            return verifyVMInternal(vm, false);
        }
        return verifyVMv2Internal(vm, encodedVM, blocks, additionalRequiredSchemes);
    }

    /**
     * @dev A VAA v1 is treated as a VAA v2 with only a secp256k1 block, so it satisfies the policy only
     * if secp256k1 is accepted and no other scheme is required
     */
    function checkVersion1Policy(uint256 additionalRequiredSchemes) internal view returns (bool, string memory) {
        uint256 accepted = getAcceptedSchemes();
        uint256 required = getRequiredSchemes() | additionalRequiredSchemes;
        if (required & ~accepted != 0) {
            return (false, "required scheme not accepted");
        }
        if (accepted & SCHEMES_SECP256K1 == 0) {
            return (false, "secp256k1 not accepted");
        }
        if (required & ~SCHEMES_SECP256K1 != 0) {
            return (false, "missing signatures for a required scheme");
        }
        return (true, "");
    }

    /**
     * @dev Verifies a VAA v2 against this chain's verification policy: every required scheme, and at
     * least one accepted scheme, must reach quorum against the VAA's guardian set. Blocks of schemes
     * that are not accepted are never verified and never count.
     */
    function verifyVMv2Internal(
        Structs.VM memory vm,
        bytes memory encodedVM,
        SignatureBlock[] memory blocks,
        uint256 additionalRequiredSchemes
    ) internal view returns (bool valid, string memory reason) {
        uint256 accepted = getAcceptedSchemes();
        uint256 required = getRequiredSchemes() | additionalRequiredSchemes;
        if (required & ~accepted != 0) {
            return (false, "required scheme not accepted");
        }

        uint256 numGuardians = getGuardianSetSize(vm.guardianSetIndex);

        /// @dev WARNING: as in verifyVMInternal, this check is critical: an empty guardian set must
        /// never allow quorum with zero signatures.
        if (numGuardians == 0) {
            return (false, "invalid guardian set");
        }

        /// @dev Checks if VM guardian set index matches the current index (unless the current set is expired).
        if (vm.guardianSetIndex != getCurrentGuardianSetIndex() && _state.guardianSets[vm.guardianSetIndex].expirationTime < block.timestamp) {
            return (false, "guardian set has expired");
        }

        uint256 verified = 0;
        reason = "no quorum";
        for (uint i = 0; i < blocks.length; i++) {
            uint256 scheme = uint256(1) << blocks[i].schemeId;
            if (accepted & scheme == 0) {
                continue;
            }
            // With required schemes, verify exactly those. Without, one accepted scheme suffices, so
            // stop at the first that reaches quorum (blocks are in ascending order, so secp256k1 first).
            if (required != 0 ? required & scheme == 0 : verified != 0) {
                continue;
            }
            bool blockValid;
            (blockValid, reason) = verifySignatureBlock(vm.hash, vm.guardianSetIndex, numGuardians, encodedVM, blocks[i]);
            if (blockValid) {
                verified |= scheme;
            } else if (required & scheme != 0) {
                return (false, reason);
            }
        }

        if (required != 0) {
            if (verified & required != required) {
                return (false, "missing signatures for a required scheme");
            }
        } else if (verified == 0) {
            return (false, reason);
        }

        /// If we are here, every required scheme, and at least one accepted scheme, reached quorum.
        return (true, "");
    }

    /**
     * @dev Verifies that one scheme's signatures reach quorum against guardian set `guardianSetIndex`.
     * secp256k1 is verified natively; other schemes by the verifier named in the policy.
     */
    function verifySignatureBlock(
        bytes32 hash,
        uint32 guardianSetIndex,
        uint256 numGuardians,
        bytes memory encodedVM,
        SignatureBlock memory sigBlock
    ) internal view returns (bool, string memory) {
        if (getGuardianSetSchemes(guardianSetIndex) & (uint256(1) << sigBlock.schemeId) == 0) {
            return (false, "scheme has no keys in guardian set");
        }

        /// @dev WARNING: as in verifyVMInternal, this quorum check is critical.
        if (sigBlock.numSignatures < quorum(numGuardians)) {
            return (false, "no quorum");
        }

        if (sigBlock.schemeId == SCHEME_SECP256K1) {
            return verifySignatures(hash, secp256k1Signatures(encodedVM, sigBlock), getGuardianSet(guardianSetIndex));
        }

        address verifier = getSchemeVerifier(sigBlock.schemeId);
        // The policy names a verifier for every accepted scheme that is not native; this is defensive.
        if (verifier == address(0)) {
            return (false, "no verifier for scheme");
        }

        bytes32[] storage commitments = SchemeState.data().guardianSetCommitments[guardianSetIndex][sigBlock.schemeId];
        uint256 index = sigBlock.offset;
        for (uint i = 0; i < sigBlock.numSignatures; i++) {
            /// Guardian indices were checked to be strictly ascending when parsed
            uint8 guardianIndex = encodedVM.toUint8(index);
            require(guardianIndex < commitments.length, "guardian index out of bounds");

            bytes memory signature = encodedVM.slice(index + 1, sigBlock.signatureLength);
            if (!callVerifier(verifier, commitments[guardianIndex], hash, signature)) {
                return (false, "VM signature invalid");
            }
            index += 1 + sigBlock.signatureLength;
        }

        return (true, "");
    }

    /**
     * @dev Asks `verifier` whether `signature` is valid. A verifier that reverts, or returns anything
     * but true, rejects the signature.
     */
    function callVerifier(address verifier, bytes32 commitment, bytes32 digest, bytes memory signature) internal view returns (bool) {
        (bool success, bytes memory result) = verifier.staticcall(
            abi.encodeWithSelector(ISchemeVerifier.verify.selector, commitment, digest, signature)
        );
        return success && result.length == 32 && abi.decode(result, (uint256)) == 1;
    }

   /**
    * @dev `verifyVM` serves to validate an arbitrary vm against a valid Guardian set
    *  - it aims to make sure the VM is for a known guardianSet
    *  - it aims to ensure the guardianSet is not expired
    *  - it aims to ensure the VM has reached quorum
    *  - it aims to verify the signatures provided against the guardianSet
    *  - it aims to verify the hash field provided against the contents of the vm
    */
    function verifyVM(Structs.VM memory vm) public view returns (bool valid, string memory reason) {
        /// @dev verifyVM verifies VAA v1 only, applying this chain's verification policy
        (valid, reason) = checkVersion1Policy(0);
        if (!valid) {
            return (false, reason);
        }
        (valid, reason) = verifyVMInternal(vm, true);
    }

    /**
    * @dev `verifyVMInternal` serves to validate an arbitrary vm against a valid Guardian set
    * if checkHash is set then the hash field of the vm is verified against the hash of its contents
    * in the case that the vm is securely parsed and the hash field can be trusted, checkHash can be set to false
    * as the check would be redundant
    */
    function verifyVMInternal(Structs.VM memory vm, bool checkHash) internal view returns (bool valid, string memory reason) {
        /// @dev Obtain the current guardianSet for the guardianSetIndex provided
        Structs.GuardianSet memory guardianSet = getGuardianSet(vm.guardianSetIndex);

        /**
         * Verify that the hash field in the vm matches with the hash of the contents of the vm if checkHash is set
         * WARNING: This hash check is critical to ensure that the vm.hash provided matches with the hash of the body.
         * Without this check, it would not be safe to call verifyVM on it's own as vm.hash can be a valid signed hash
         * but the body of the vm could be completely different from what was actually signed by the guardians
         */
        if(checkHash){
            bytes memory body = abi.encodePacked(
                vm.timestamp,
                vm.nonce,
                vm.emitterChainId,
                vm.emitterAddress,
                vm.sequence,
                vm.consistencyLevel,
                vm.payload
            );

            bytes32 vmHash = keccak256(abi.encodePacked(keccak256(body)));

            if(vmHash != vm.hash){
                return (false, "vm.hash doesn't match body");
            }
        }

       /**
        * @dev Checks whether the guardianSet has zero keys
        * WARNING: This keys check is critical to ensure the guardianSet has keys present AND to ensure
        * that guardianSet key size doesn't fall to zero and negatively impact quorum assessment.  If guardianSet
        * key length is 0 and vm.signatures length is 0, this could compromise the integrity of both vm and
        * signature verification.
        */
        if(guardianSet.keys.length == 0){
            return (false, "invalid guardian set");
        }

        /// @dev Checks if VM guardian set index matches the current index (unless the current set is expired).
        if(vm.guardianSetIndex != getCurrentGuardianSetIndex() && guardianSet.expirationTime < block.timestamp){
            return (false, "guardian set has expired");
        }

       /**
        * @dev We're using a fixed point number transformation with 1 decimal to deal with rounding.
        *   WARNING: This quorum check is critical to assessing whether we have enough Guardian signatures to validate a VM
        *   if making any changes to this, obtain additional peer review. If guardianSet key length is 0 and
        *   vm.signatures length is 0, this could compromise the integrity of both vm and signature verification.
        */
        if (vm.signatures.length < quorum(guardianSet.keys.length)){
            return (false, "no quorum");
        }

        /// @dev Verify the proposed vm.signatures against the guardianSet
        (bool signaturesValid, string memory invalidReason) = verifySignatures(vm.hash, vm.signatures, guardianSet);
        if(!signaturesValid){
            return (false, invalidReason);
        }

        /// If we are here, we've validated the VM is a valid multi-sig that matches the guardianSet.
        return (true, "");
    }


    /**
     * @dev verifySignatures serves to validate arbitrary sigatures against an arbitrary guardianSet
     *  - it intentionally does not solve for expectations within guardianSet (you should use verifyVM if you need these protections)
     *  - it intentioanlly does not solve for quorum (you should use verifyVM if you need these protections)
     *  - it intentionally returns true when signatures is an empty set (you should use verifyVM if you need these protections)
     */
    function verifySignatures(bytes32 hash, Structs.Signature[] memory signatures, Structs.GuardianSet memory guardianSet) public pure returns (bool valid, string memory reason) {
        uint8 lastIndex = 0;
        uint256 guardianCount = guardianSet.keys.length;
        for (uint i = 0; i < signatures.length; i++) {
            Structs.Signature memory sig = signatures[i];
            address signatory = ecrecover(hash, sig.v, sig.r, sig.s);
            // ecrecover returns 0 for invalid signatures. We explicitly require valid signatures to avoid unexpected
            // behaviour due to the default storage slot value also being 0.
            require(signatory != address(0), "ecrecover failed with signature");

            /// Ensure that provided signature indices are ascending only
            require(i == 0 || sig.guardianIndex > lastIndex, "signature indices must be ascending");
            lastIndex = sig.guardianIndex;

            /// @dev Ensure that the provided signature index is within the
            /// bounds of the guardianSet. This is implicitly checked by the array
            /// index operation below, so this check is technically redundant.
            /// However, reverting explicitly here ensures that a bug is not
            /// introduced accidentally later due to the nontrivial storage
            /// semantics of solidity.
            require(sig.guardianIndex < guardianCount, "guardian index out of bounds");

            /// Check to see if the signer of the signature does not match a specific Guardian key at the provided index
            if(signatory != guardianSet.keys[sig.guardianIndex]){
                return (false, "VM signature invalid");
            }
        }

        /// If we are here, we've validated that the provided signatures are valid for the provided guardianSet
        return (true, "");
    }

    /**
     * @dev parseVM serves to parse an encodedVM (VAA v1 or v2) into a vm struct
     *  - it intentionally performs no validation functions, it simply parses raw into a struct
     *  - for a VAA v2, the signature list is empty: use parseAndVerifyVM to verify it
     */
    function parseVM(bytes memory encodedVM) public pure virtual returns (Structs.VM memory vm) {
        (vm, ) = parseVMInternal(encodedVM);
    }

    /**
     * @dev parseVMInternal parses an encodedVM and returns its signatures, one block per scheme.
     * VAA v2 signature blocks must be well-formed, otherwise it reverts.
     */
    function parseVMInternal(bytes memory encodedVM) internal pure returns (Structs.VM memory vm, SignatureBlock[] memory blocks) {
        uint index = 0;

        vm.version = encodedVM.toUint8(index);
        index += 1;
        // SECURITY: Note that the VM.version is not part of the hash
        // and for reasons described below it cannot be made part of the hash.
        // This means that this field's integrity is not protected and cannot be trusted.
        // A VAA v1 and a VAA v2 with the same body are the same message, so they intentionally
        // share a hash, and both are verified against the same verification policy.
        require(vm.version == 1 || vm.version == 2, "VM version incompatible");

        vm.guardianSetIndex = encodedVM.toUint32(index);
        index += 4;

        if (vm.version == 1) {
            // Parse Signatures
            blocks = new SignatureBlock[](1);
            blocks[0] = SignatureBlock({
                schemeId: SCHEME_SECP256K1,
                numSignatures: encodedVM.toUint8(index),
                offset: index + 1,
                signatureLength: 65
            });
            vm.signatures = secp256k1Signatures(encodedVM, blocks[0]);
            index = blocks[0].offset + 66 * uint256(blocks[0].numSignatures);
        } else {
            (blocks, index) = parseSignatureBlocks(encodedVM, index);
        }

        /*
        Hash the body

        SECURITY: Do not change the way the hash of a VM is computed! 
        Changing it could result into two different hashes for the same observation. 
        But xDapps rely on the hash of an observation for replay protection.
        */
        bytes memory body = encodedVM.slice(index, encodedVM.length - index);
        vm.hash = keccak256(abi.encodePacked(keccak256(body)));

        // Parse the body
        vm.timestamp = encodedVM.toUint32(index);
        index += 4;

        vm.nonce = encodedVM.toUint32(index);
        index += 4;

        vm.emitterChainId = encodedVM.toUint16(index);
        index += 2;

        vm.emitterAddress = encodedVM.toBytes32(index);
        index += 32;

        vm.sequence = encodedVM.toUint64(index);
        index += 8;

        vm.consistencyLevel = encodedVM.toUint8(index);
        index += 1;

        vm.payload = encodedVM.slice(index, encodedVM.length - index);
    }

    /**
     * @dev Parses the signature blocks of a VAA v2 starting at `index`, and returns them with the
     * index of the body. Reverts unless every block is well-formed:
     *  - blocks are in strictly ascending SchemeID order, which also excludes SchemeID 0
     *  - BlockLen == 1 + LenSignatures * (1 + signature length), with a non-empty signature length,
     *    which is 65 bytes for secp256k1
     *  - signatures are in strictly ascending guardian index order
     * The signature length of other schemes is checked by their verifiers.
     */
    function parseSignatureBlocks(bytes memory encodedVM, uint index) internal pure returns (SignatureBlock[] memory blocks, uint) {
        blocks = new SignatureBlock[](encodedVM.toUint8(index));
        index += 1;

        uint256 lastSchemeId = 0;
        for (uint i = 0; i < blocks.length; i++) {
            SignatureBlock memory sigBlock = blocks[i];

            sigBlock.schemeId = encodedVM.toUint8(index);
            index += 1;
            require(sigBlock.schemeId > lastSchemeId, "signature blocks must be in ascending scheme order");
            lastSchemeId = sigBlock.schemeId;

            uint256 blockLen = encodedVM.toUint32(index);
            index += 4;
            require(blockLen > 0, "invalid signature block");

            sigBlock.numSignatures = encodedVM.toUint8(index);
            sigBlock.offset = index + 1;
            if (sigBlock.numSignatures == 0) {
                require(blockLen == 1, "invalid signature block");
            } else {
                require((blockLen - 1) % sigBlock.numSignatures == 0, "invalid signature block");
                require((blockLen - 1) / sigBlock.numSignatures > 1, "invalid signature block");
                sigBlock.signatureLength = (blockLen - 1) / sigBlock.numSignatures - 1;
                require(sigBlock.schemeId != SCHEME_SECP256K1 || sigBlock.signatureLength == 65, "invalid signature block");
            }

            uint8 lastGuardianIndex = 0;
            for (uint j = 0; j < sigBlock.numSignatures; j++) {
                uint8 guardianIndex = encodedVM.toUint8(sigBlock.offset + j * (1 + sigBlock.signatureLength));
                require(j == 0 || guardianIndex > lastGuardianIndex, "signature indices must be ascending");
                lastGuardianIndex = guardianIndex;
            }

            index += blockLen;
            require(index <= encodedVM.length, "invalid signature block");
        }

        return (blocks, index);
    }

    /// @dev Parses the secp256k1 signatures of a block into Signature structs.
    function secp256k1Signatures(bytes memory encodedVM, SignatureBlock memory sigBlock) internal pure returns (Structs.Signature[] memory signatures) {
        signatures = new Structs.Signature[](sigBlock.numSignatures);
        uint256 index = sigBlock.offset;
        for (uint i = 0; i < signatures.length; i++) {
            signatures[i].guardianIndex = encodedVM.toUint8(index);
            index += 1;

            signatures[i].r = encodedVM.toBytes32(index);
            index += 32;
            signatures[i].s = encodedVM.toBytes32(index);
            index += 32;
            signatures[i].v = encodedVM.toUint8(index) + 27;
            index += 1;
        }
    }

    /**
     * @dev quorum serves solely to determine the number of signatures required to acheive quorum
     */
    function quorum(uint numGuardians) public pure virtual returns (uint numSignaturesRequiredForQuorum) {
        // The max number of guardians is 255
        require(numGuardians < 256, "too many guardians");
        return ((numGuardians * 2) / 3) + 1;
    }
}

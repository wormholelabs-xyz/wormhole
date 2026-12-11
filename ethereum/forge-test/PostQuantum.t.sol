// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "../contracts/Implementation.sol";
import "../contracts/Setup.sol";
import "../contracts/Wormhole.sol";
import "../contracts/SchemeState.sol";
import "../contracts/interfaces/ISchemeVerifier.sol";
import "../contracts/interfaces/IWormhole.sol";
import "forge-std/Test.sol";

// Tests of VAA v2, guardian set upgrade v2 and the verification policy
// (whitepapers/0018_post_quantum_cryptography.md). SchemeID 2 is verified by a
// mock verifier that stands in for an ML-DSA-44 verifier.

/// The mock's signature of `digest` under the key with `commitment`.
function mockSignature(bytes32 commitment, bytes32 digest) pure returns (bytes memory) {
    return abi.encodePacked(keccak256(abi.encodePacked(commitment, digest)), bytes8("mocksig!"));
}

contract MockSchemeVerifier is ISchemeVerifier {
    function verify(bytes32 commitment, bytes32 digest, bytes calldata signature) external pure override returns (bool) {
        return keccak256(signature) == keccak256(mockSignature(commitment, digest));
    }
}

contract RevertingSchemeVerifier is ISchemeVerifier {
    function verify(bytes32, bytes32, bytes calldata) external pure override returns (bool) {
        revert("verifier reverted");
    }
}

/// Returns 2, which is not a valid ABI-encoded bool.
contract BadReturnSchemeVerifier {
    fallback(bytes calldata) external returns (bytes memory) {
        return abi.encode(uint256(2));
    }
}

contract TestPostQuantum is Test {
    uint16 constant CHAINID = 2;
    uint256 constant EVMCHAINID = 1;
    uint16 constant GOVERNANCE_CHAIN = 1;
    bytes32 constant GOVERNANCE_CONTRACT = bytes32(uint256(4));
    bytes32 constant MODULE = 0x00000000000000000000000000000000000000000000000000000000436f7265;

    uint8 constant SECP = 1;
    uint8 constant PQ = 2;
    uint256 constant SECP_BIT = 1 << SECP;
    uint256 constant PQ_BIT = 1 << PQ;

    // quorum(4) == 3
    uint8 constant NUM_GUARDIANS = 4;

    struct Block {
        uint8 schemeId;
        uint8 numSignatures;
        bytes signatures;
    }

    Implementation wh;
    MockSchemeVerifier verifier;
    uint256[] guardianPks;
    uint64 sequence;

    function setUp() public {
        Setup setup = new Setup();
        Implementation impl = new Implementation();
        Wormhole proxy = new Wormhole(address(setup), bytes(""));

        address[] memory keys = new address[](NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            guardianPks.push(uint256(keccak256(abi.encodePacked("guardian", i))));
            keys[i] = vm.addr(guardianPks[i]);
        }

        vm.chainId(EVMCHAINID);
        Setup(address(proxy)).setup({
            implementation: address(impl),
            initialGuardians: keys,
            chainId: CHAINID,
            governanceChainId: GOVERNANCE_CHAIN,
            governanceContract: GOVERNANCE_CONTRACT,
            evmChainId: EVMCHAINID
        });

        wh = Implementation(payable(address(proxy)));
        verifier = new MockSchemeVerifier();
    }

    // --- Encoding helpers ---

    function _body(bytes memory payload) internal returns (bytes memory) {
        return abi.encodePacked(
            uint32(1700000000), uint32(0), uint16(5), bytes32(uint256(0xbeef)), sequence++, uint8(1), payload
        );
    }

    function _govBody(bytes memory payload) internal returns (bytes memory) {
        return abi.encodePacked(
            uint32(1700000000), uint32(0), GOVERNANCE_CHAIN, GOVERNANCE_CONTRACT, sequence++, uint8(32), payload
        );
    }

    function _digest(bytes memory body) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(keccak256(body)));
    }

    function _indices(uint256 n) internal pure returns (uint8[] memory idx) {
        idx = new uint8[](n);
        for (uint256 i = 0; i < n; i++) {
            idx[i] = uint8(i);
        }
    }

    function _secp(bytes32 digest, uint8[] memory idx) internal view returns (Block memory b) {
        b.schemeId = SECP;
        b.numSignatures = uint8(idx.length);
        for (uint256 i = 0; i < idx.length; i++) {
            (uint8 v, bytes32 r, bytes32 s) = vm.sign(guardianPks[idx[i]], digest);
            b.signatures = abi.encodePacked(b.signatures, idx[i], r, s, v - 27);
        }
    }

    function _pqCommitment(uint256 i) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("pq key", i));
    }

    function _pq(bytes32 digest, uint8[] memory idx) internal pure returns (Block memory b) {
        b.schemeId = PQ;
        b.numSignatures = uint8(idx.length);
        for (uint256 i = 0; i < idx.length; i++) {
            b.signatures = abi.encodePacked(b.signatures, idx[i], mockSignature(_pqCommitment(idx[i]), digest));
        }
    }

    function _v1(uint32 gsi, Block memory b, bytes memory body) internal pure returns (bytes memory) {
        return abi.encodePacked(uint8(1), gsi, b.numSignatures, b.signatures, body);
    }

    function _v2(uint32 gsi, Block[] memory blocks, bytes memory body) internal pure returns (bytes memory vaa) {
        vaa = abi.encodePacked(uint8(2), gsi, uint8(blocks.length));
        for (uint256 i = 0; i < blocks.length; i++) {
            vaa = abi.encodePacked(
                vaa,
                blocks[i].schemeId,
                uint32(1 + blocks[i].signatures.length),
                blocks[i].numSignatures,
                blocks[i].signatures
            );
        }
        vaa = abi.encodePacked(vaa, body);
    }

    function _blocks() internal pure returns (Block[] memory) {
        return new Block[](0);
    }

    function _blocks(Block memory a) internal pure returns (Block[] memory b) {
        b = new Block[](1);
        b[0] = a;
    }

    function _blocks(Block memory a, Block memory c) internal pure returns (Block[] memory b) {
        b = new Block[](2);
        b[0] = a;
        b[1] = c;
    }

    /// A VAA v1 from guardian set `gsi`, signed by a quorum.
    function _signedV1(uint32 gsi, bytes memory body) internal view returns (bytes memory) {
        return _v1(gsi, _secp(_digest(body), _indices(3)), body);
    }

    /// A VAA v2 from guardian set `gsi`, signed with the given schemes by a quorum.
    function _signedV2(uint32 gsi, bool withSecp, bool withPq, bytes memory body) internal view returns (bytes memory) {
        bytes32 digest = _digest(body);
        if (withSecp && withPq) return _v2(gsi, _blocks(_secp(digest, _indices(3)), _pq(digest, _indices(3))), body);
        if (withSecp) return _v2(gsi, _blocks(_secp(digest, _indices(3))), body);
        if (withPq) return _v2(gsi, _blocks(_pq(digest, _indices(3))), body);
        return _v2(gsi, _blocks(), body);
    }

    function _secpCommitment(uint256 i) internal returns (bytes32) {
        Vm.Wallet memory w = vm.createWallet(guardianPks[i]);
        return keccak256(abi.encodePacked(w.publicKeyX, w.publicKeyY));
    }

    function _upgradeV2Payload(uint16 chain, uint32 newIndex, uint8 numGuardians, uint8[] memory schemeIds, bytes32[][] memory commitments)
        internal
        pure
        returns (bytes memory p)
    {
        p = abi.encodePacked(MODULE, uint8(6), chain, newIndex, numGuardians, uint8(schemeIds.length));
        for (uint256 i = 0; i < schemeIds.length; i++) {
            p = abi.encodePacked(p, schemeIds[i]);
            for (uint256 j = 0; j < commitments[i].length; j++) {
                p = abi.encodePacked(p, commitments[i][j]);
            }
        }
    }

    /// A guardian set upgrade v2 with keys for each listed scheme: the guardians' secp256k1 keys,
    /// the mock PQ keys, and arbitrary commitments for any other scheme.
    function _upgradeV2(uint32 newIndex, uint8[] memory schemeIds) internal returns (bytes memory) {
        bytes32[][] memory commitments = new bytes32[][](schemeIds.length);
        for (uint256 i = 0; i < schemeIds.length; i++) {
            commitments[i] = new bytes32[](NUM_GUARDIANS);
            for (uint256 j = 0; j < NUM_GUARDIANS; j++) {
                if (schemeIds[i] == SECP) commitments[i][j] = _secpCommitment(j);
                else if (schemeIds[i] == PQ) commitments[i][j] = _pqCommitment(j);
                else commitments[i][j] = keccak256(abi.encodePacked("other key", schemeIds[i], j));
            }
        }
        return _upgradeV2Payload(0, newIndex, NUM_GUARDIANS, schemeIds, commitments);
    }

    function _schemes(uint8 a) internal pure returns (uint8[] memory s) {
        s = new uint8[](1);
        s[0] = a;
    }

    function _schemes(uint8 a, uint8 b) internal pure returns (uint8[] memory s) {
        s = new uint8[](2);
        s[0] = a;
        s[1] = b;
    }

    function _schemes(uint8 a, uint8 b, uint8 c) internal pure returns (uint8[] memory s) {
        s = new uint8[](3);
        s[0] = a;
        s[1] = b;
        s[2] = c;
    }

    function _policyPayloadRaw(
        uint16 chain,
        uint64 index,
        uint256 accepted,
        uint256 required,
        uint256 governanceRequired,
        uint8[] memory ids,
        bytes32[] memory verifiers
    ) internal pure returns (bytes memory p) {
        p = abi.encodePacked(MODULE, uint8(7), chain, index, accepted, required, governanceRequired, uint8(ids.length));
        for (uint256 i = 0; i < ids.length; i++) {
            p = abi.encodePacked(p, ids[i], verifiers[i]);
        }
    }

    /// A policy whose governance-required schemes are all of its accepted schemes.
    function _policyPayload(uint64 index, uint256 accepted, uint256 required, uint8[] memory ids, address[] memory verifiers)
        internal
        pure
        returns (bytes memory)
    {
        return _policyPayloadGov(index, accepted, required, accepted, ids, verifiers);
    }

    function _policyPayloadGov(
        uint64 index,
        uint256 accepted,
        uint256 required,
        uint256 governanceRequired,
        uint8[] memory ids,
        address[] memory verifiers
    ) internal pure returns (bytes memory) {
        bytes32[] memory v = new bytes32[](verifiers.length);
        for (uint256 i = 0; i < verifiers.length; i++) {
            v[i] = bytes32(uint256(uint160(verifiers[i])));
        }
        return _policyPayloadRaw(CHAINID, index, accepted, required, governanceRequired, ids, v);
    }

    function _addresses(address a) internal pure returns (address[] memory s) {
        s = new address[](1);
        s[0] = a;
    }

    function _addresses(address a, address b) internal pure returns (address[] memory s) {
        s = new address[](2);
        s[0] = a;
        s[1] = b;
    }

    /// A governance VAA v1, signed by a quorum of the current set.
    function _govV1(bytes memory payload) internal returns (bytes memory) {
        bytes memory body = _govBody(payload);
        return _v1(wh.getCurrentGuardianSetIndex(), _secp(_digest(body), _indices(3)), body);
    }

    /// A governance VAA v2, signed by a quorum of the current set in both schemes.
    function _govV2(bytes memory payload) internal returns (bytes memory) {
        return _signedV2(wh.getCurrentGuardianSetIndex(), true, true, _govBody(payload));
    }

    /// Guardian set 1, with secp256k1 and PQ keys.
    function _installPqKeys() internal {
        wh.submitNewGuardianSetV2(_govV1(_upgradeV2(1, _schemes(SECP, PQ))));
    }

    /// Accepts secp256k1 and PQ, with `required` required.
    function _acceptPq(uint64 index, uint256 required) internal {
        wh.submitSetVerificationPolicy(
            _govV2(_policyPayload(index, SECP_BIT | PQ_BIT, required, _schemes(PQ), _addresses(address(verifier))))
        );
    }

    function _check(bytes memory vaa) internal view returns (bool valid, string memory reason) {
        (, valid, reason) = wh.parseAndVerifyVM(vaa);
    }

    function _assertValid(bytes memory vaa) internal {
        (bool valid, string memory reason) = _check(vaa);
        assertTrue(valid, reason);
    }

    function _assertInvalid(bytes memory vaa, string memory expectedReason) internal {
        (bool valid, string memory reason) = _check(vaa);
        assertFalse(valid);
        assertEq(reason, expectedReason);
    }

    // --- Storage ---

    function testStorageLayout_NamespacedSlotMatchesERC7201() public {
        bytes32 expected =
            keccak256(abi.encode(uint256(keccak256("wormhole.core.schemes.storage")) - 1)) & ~bytes32(uint256(0xff));
        assertEq(SchemeState.LAYOUT_SLOT, expected);
    }

    function testInitialState() public {
        assertEq(wh.getAcceptedSchemes(), SECP_BIT);
        assertEq(wh.getRequiredSchemes(), 0);
        assertEq(wh.getGovernanceRequiredSchemes(), SECP_BIT);
        assertEq(wh.getVerificationPolicyIndex(), 0);
        assertEq(wh.getSchemeVerifier(PQ), address(0));
        // The initial set predates GuardianSetUpgradeV2: secp256k1 addresses only
        assertEq(wh.getGuardianSetSchemes(0), SECP_BIT);
        assertEq(wh.getGuardianSetSize(0), NUM_GUARDIANS);
        assertEq(wh.getGuardianSetCommitments(0, SECP).length, 0);
        // No such set
        assertEq(wh.getGuardianSetSchemes(1), 0);
        assertEq(wh.getGuardianSetSize(1), 0);
    }

    // --- VAA v2 parsing ---

    function testParseV2_MatchesV1() public {
        bytes memory body = _body("hello");
        bytes32 digest = _digest(body);
        IWormhole.VM memory v1 = IWormhole(address(wh)).parseVM(_v1(0, _secp(digest, _indices(3)), body));
        IWormhole.VM memory v2 =
            IWormhole(address(wh)).parseVM(_v2(0, _blocks(_secp(digest, _indices(3)), _pq(digest, _indices(3))), body));

        assertEq(v1.version, 1);
        assertEq(v2.version, 2);
        assertEq(v1.signatures.length, 3);
        assertEq(v2.signatures.length, 0, "parseVM returns no signatures for VAA v2");
        assertEq(v2.hash, digest);
        assertEq(v2.hash, v1.hash, "same hash across versions");
        assertEq(v2.guardianSetIndex, v1.guardianSetIndex);
        assertEq(v2.timestamp, v1.timestamp);
        assertEq(v2.nonce, v1.nonce);
        assertEq(v2.emitterChainId, v1.emitterChainId);
        assertEq(v2.emitterAddress, v1.emitterAddress);
        assertEq(v2.sequence, v1.sequence);
        assertEq(v2.consistencyLevel, v1.consistencyLevel);
        assertEq(v2.payload, v1.payload);
        assertEq(v2.payload, bytes("hello"));
    }

    // Blocks below are written as: LenSignatureBlocks, then per block
    // SchemeID | BlockLen (4 bytes) | LenSignatures | (Index | Signature)...

    function testParseV2_RejectsMalformedBlocks() public {
        // Scheme order: descending, duplicate, and SchemeID 0
        _expectParseRevert(hex"02" hex"02_00000001_00" hex"01_00000001_00", "signature blocks must be in ascending scheme order");
        _expectParseRevert(hex"02" hex"01_00000001_00" hex"01_00000001_00", "signature blocks must be in ascending scheme order");
        _expectParseRevert(hex"01" hex"00_00000001_00", "signature blocks must be in ascending scheme order");

        // BlockLen 0
        _expectParseRevert(hex"01" hex"05_00000000", "invalid signature block");
        // No signatures, but BlockLen > 1
        _expectParseRevert(hex"01" hex"05_00000002_00_00", "invalid signature block");
        // BlockLen - 1 not a multiple of LenSignatures
        _expectParseRevert(hex"01" hex"05_00000006_02_00_00000000", "invalid signature block");
        // Empty signatures
        _expectParseRevert(hex"01" hex"05_00000003_02_00_01", "invalid signature block");
        // secp256k1 signatures must be 65 bytes
        _expectParseRevert(abi.encodePacked(hex"01" hex"01_00000042_01_00", new bytes(64)), "invalid signature block");
        // Guardian indices descending, and repeated
        _expectParseRevert(hex"01" hex"05_0000000b_02_01_00000000_00_00000000", "signature indices must be ascending");
        _expectParseRevert(hex"01" hex"05_0000000b_02_01_00000000_01_00000000", "signature indices must be ascending");
        // Block runs past the end (no body follows)
        _expectParseRevert(hex"01" hex"05_000003e8_01_00_00000000", "invalid signature block");

        // Unknown version
        vm.expectRevert("VM version incompatible");
        wh.parseVM(abi.encodePacked(uint8(3), uint32(0), uint8(0), _body("")));
    }

    function _expectParseRevert(bytes memory blocks, string memory reason) internal {
        bytes memory vaa = abi.encodePacked(uint8(2), uint32(0), blocks, _body(""));
        vm.expectRevert(bytes(reason));
        wh.parseVM(vaa);
    }

    function testParseV2_UnknownSchemeWithAnySignatureLength() public {
        bytes memory body = _body("");
        // Scheme 9, two 3-byte signatures
        bytes memory vaa = abi.encodePacked(uint8(2), uint32(0), hex"01" hex"09_00000009_02_00_000001_03_000002", body);
        assertEq(wh.parseVM(vaa).hash, _digest(body));
    }

    // --- Initial policy: secp256k1 accepted, nothing required ---

    function testInitialPolicy_V1AndV2() public {
        _assertValid(_signedV1(0, _body("")));
        _assertValid(_signedV2(0, true, false, _body("")));
        // Blocks of schemes that are not accepted are ignored
        _assertValid(_signedV2(0, true, true, _body("")));
        _assertInvalid(_signedV2(0, false, true, _body("")), "no quorum");
        _assertInvalid(_signedV2(0, false, false, _body("")), "no quorum");

        bytes memory body = _body("");
        _assertInvalid(_v2(0, _blocks(_secp(_digest(body), _indices(2))), body), "no quorum");
    }

    function testInitialPolicy_UnknownSchemeBlockIgnored() public {
        bytes memory body = _body("");
        Block memory unknown = Block({schemeId: 9, numSignatures: 1, signatures: abi.encodePacked(uint8(0), "junk")});
        _assertValid(_v2(0, _blocks(_secp(_digest(body), _indices(3)), unknown), body));
        _assertInvalid(_v2(0, _blocks(unknown), body), "no quorum");
    }

    function testInitialPolicy_V2GovernanceWorks() public {
        wh.submitSetMessageFee(_govV2(abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7))));
        assertEq(wh.messageFee(), 7);
    }

    // --- GuardianSetUpgradeV2 ---

    function testUpgradeV2_StoresSchemes() public {
        wh.submitNewGuardianSetV2(_govV1(_upgradeV2(1, _schemes(SECP, PQ, 7))));

        assertEq(wh.getCurrentGuardianSetIndex(), 1);
        assertEq(wh.getGuardianSetSchemes(1), SECP_BIT | PQ_BIT | (1 << 7));
        assertEq(wh.getGuardianSetSize(1), NUM_GUARDIANS);

        IWormhole.GuardianSet memory set = IWormhole(address(wh)).getGuardianSet(1);
        bytes32[] memory secp = wh.getGuardianSetCommitments(1, SECP);
        bytes32[] memory pq = wh.getGuardianSetCommitments(1, PQ);
        // Schemes this chain cannot verify are kept too
        bytes32[] memory other = wh.getGuardianSetCommitments(1, 7);
        assertEq(set.keys.length, NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            // The address is commitment[12:] of keccak256(X || Y)
            assertEq(set.keys[i], vm.addr(guardianPks[i]));
            assertEq(set.keys[i], address(uint160(uint256(secp[i]))));
            assertEq(pq[i], _pqCommitment(i));
            assertEq(other[i], keccak256(abi.encodePacked("other key", uint8(7), i)));
        }

        // The previous set expires, for all schemes at once
        assertEq(IWormhole(address(wh)).getGuardianSet(0).expirationTime, block.timestamp + 86400);
    }

    function testUpgradeV2_OldSetExpires() public {
        _installPqKeys();
        _assertValid(_signedV2(0, true, false, _body("")));
        _assertValid(_signedV2(1, true, false, _body("")));
        vm.warp(block.timestamp + 86401);
        _assertInvalid(_signedV2(0, true, false, _body("")), "guardian set has expired");
        _assertValid(_signedV2(1, true, false, _body("")));
    }

    function testUpgradeV2_Validation() public {
        bytes32[][] memory one = new bytes32[][](1);
        one[0] = new bytes32[](NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            one[0][i] = _secpCommitment(i);
        }

        bytes memory wrongIndex = _govV1(_upgradeV2Payload(0, 2, NUM_GUARDIANS, _schemes(SECP), one));
        vm.expectRevert("index must increase in steps of 1");
        wh.submitNewGuardianSetV2(wrongIndex);

        bytes memory wrongChain = _govV1(_upgradeV2Payload(3, 1, NUM_GUARDIANS, _schemes(SECP), one));
        vm.expectRevert("invalid Chain");
        wh.submitNewGuardianSetV2(wrongChain);

        bytes memory empty = _govV1(_upgradeV2Payload(0, 1, 0, _schemes(SECP), new bytes32[][](1)));
        vm.expectRevert("new guardian set is empty");
        wh.submitNewGuardianSetV2(empty);

        // secp256k1 is accepted, so the new set must have secp256k1 keys
        bytes memory noSecp = _govV1(_upgradeV2(1, _schemes(PQ)));
        vm.expectRevert("missing keys for an accepted scheme");
        wh.submitNewGuardianSetV2(noSecp);

        one[0][1] = bytes32(uint256(0xff) << 160);
        bytes memory zeroAddress = _govV1(_upgradeV2Payload(0, 1, NUM_GUARDIANS, _schemes(SECP), one));
        vm.expectRevert("Invalid key");
        wh.submitNewGuardianSetV2(zeroAddress);

        // Schemes out of order
        bytes32[][] memory two = new bytes32[][](2);
        two[0] = new bytes32[](1);
        two[1] = new bytes32[](1);
        vm.expectRevert("invalid GuardianSetUpgradeV2");
        wh.parseGuardianSetUpgradeV2(_upgradeV2Payload(0, 1, 1, _schemes(PQ, SECP), two));
        vm.expectRevert("invalid GuardianSetUpgradeV2");
        wh.parseGuardianSetUpgradeV2(abi.encodePacked(_upgradeV2(1, _schemes(SECP)), uint8(0)));
    }

    // --- SetVerificationPolicy ---

    function testPolicy_AcceptPq() public {
        _installPqKeys();
        _acceptPq(1, 0);

        assertEq(wh.getAcceptedSchemes(), SECP_BIT | PQ_BIT);
        assertEq(wh.getRequiredSchemes(), 0);
        assertEq(wh.getGovernanceRequiredSchemes(), SECP_BIT | PQ_BIT);
        assertEq(wh.getVerificationPolicyIndex(), 1);
        assertEq(wh.getSchemeVerifier(PQ), address(verifier));
        assertEq(wh.getSchemeVerifier(SECP), address(0));
    }

    function testPolicy_Validation() public {
        _installPqKeys();
        address v = address(verifier);

        _expectPolicyRevert(_policyPayload(0, SECP_BIT, 0, new uint8[](0), new address[](0)), "policy index must increase");
        _expectPolicyRevert(_policyPayload(1, 0, 0, new uint8[](0), new address[](0)), "invalid accepted schemes");
        _expectPolicyRevert(_policyPayload(1, SECP_BIT | 1, 0, new uint8[](0), new address[](0)), "invalid accepted schemes");
        _expectPolicyRevert(_policyPayload(1, SECP_BIT, PQ_BIT, new uint8[](0), new address[](0)), "required schemes must be accepted");
        _expectPolicyRevert(_policyPayload(1, SECP_BIT, 1, new uint8[](0), new address[](0)), "required schemes must be accepted");
        // Scheme 3 has no keys in the current set
        _expectPolicyRevert(_policyPayload(1, SECP_BIT | (1 << 3), 0, _schemes(3), _addresses(v)), "accepted scheme has no keys in the current guardian set");
        // secp256k1 is native
        _expectPolicyRevert(_policyPayload(1, SECP_BIT | PQ_BIT, 0, _schemes(SECP, PQ), _addresses(v, v)), "verifier for a native or unaccepted scheme");
        // A verifier for a scheme that is not accepted
        _expectPolicyRevert(_policyPayload(1, SECP_BIT, 0, _schemes(PQ), _addresses(v)), "verifier for a native or unaccepted scheme");
        _expectPolicyRevert(_policyPayload(1, SECP_BIT | PQ_BIT, 0, new uint8[](0), new address[](0)), "missing verifier for an accepted scheme");
        _expectPolicyRevert(_policyPayload(1, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(address(0x1234))), "verifier has no code");

        bytes32[] memory highBits = new bytes32[](1);
        highBits[0] = bytes32(uint256(uint160(v)) | (1 << 160));
        _expectPolicyRevert(_policyPayloadRaw(CHAINID, 1, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), highBits), "invalid verifier address");

        // Governance-required schemes must be accepted
        _expectPolicyRevert(_policyPayloadGov(1, SECP_BIT, 0, PQ_BIT, new uint8[](0), new address[](0)), "governance-required schemes must be accepted");
        _expectPolicyRevert(_policyPayloadGov(1, SECP_BIT, 0, SECP_BIT | 1, new uint8[](0), new address[](0)), "governance-required schemes must be accepted");

        // Chain-specific: 0 and other chains are refused
        bytes32[] memory none = new bytes32[](0);
        _expectPolicyRevert(_policyPayloadRaw(0, 1, SECP_BIT, 0, SECP_BIT, new uint8[](0), none), "invalid Chain");
        _expectPolicyRevert(_policyPayloadRaw(CHAINID + 1, 1, SECP_BIT, 0, SECP_BIT, new uint8[](0), none), "invalid Chain");

        // Verifiers out of order, or repeated
        bytes32[] memory twoVerifiers = new bytes32[](2);
        vm.expectRevert("invalid SetVerificationPolicy");
        wh.parseSetVerificationPolicy(_policyPayloadRaw(CHAINID, 1, 0, 0, 0, _schemes(PQ, PQ), twoVerifiers));

        // A payload from before the governance-required schemes, or with trailing bytes
        bytes memory full = _policyPayloadRaw(CHAINID, 1, SECP_BIT, 0, SECP_BIT, new uint8[](0), none);
        bytes memory legacy = abi.encodePacked(MODULE, uint8(7), CHAINID, uint64(1), SECP_BIT, uint256(0), uint8(0));
        vm.expectRevert();
        wh.parseSetVerificationPolicy(legacy);
        vm.expectRevert("invalid SetVerificationPolicy");
        wh.parseSetVerificationPolicy(abi.encodePacked(full, uint8(0)));
    }

    function testPolicy_ParseRoundTrip() public {
        IWormhole.SetVerificationPolicy memory p = IWormhole(address(wh)).parseSetVerificationPolicy(
            _policyPayloadGov(4, SECP_BIT | PQ_BIT, PQ_BIT, SECP_BIT, _schemes(PQ), _addresses(address(verifier)))
        );
        assertEq(p.chain, CHAINID);
        assertEq(p.policyIndex, 4);
        assertEq(p.accepted, SECP_BIT | PQ_BIT);
        assertEq(p.required, PQ_BIT);
        assertEq(p.governanceRequired, SECP_BIT);
        assertEq(p.verifiers.length, 1);
        assertEq(p.verifiers[0].schemeId, PQ);
        assertEq(p.verifiers[0].verifier, bytes32(uint256(uint160(address(verifier)))));
    }

    function _expectPolicyRevert(bytes memory payload, string memory reason) internal {
        bytes memory vaa = _govV2(payload);
        vm.expectRevert(bytes(reason));
        wh.submitSetVerificationPolicy(vaa);
    }

    function testPolicy_IndexCanSkipButNotRepeat() public {
        _installPqKeys();
        _acceptPq(5, 0);
        bytes memory again = _govV2(_policyPayload(5, SECP_BIT, 0, new uint8[](0), new address[](0)));
        vm.expectRevert("policy index must increase");
        wh.submitSetVerificationPolicy(again);
        wh.submitSetVerificationPolicy(_govV2(_policyPayload(9, SECP_BIT, 0, new uint8[](0), new address[](0))));
        assertEq(wh.getVerificationPolicyIndex(), 9);
    }

    // --- Accepted, not required ---

    function testAccepted_EitherSchemeSuffices() public {
        _installPqKeys();
        _acceptPq(1, 0);

        _assertValid(_signedV1(1, _body("")));
        _assertValid(_signedV2(1, true, false, _body("")));
        _assertValid(_signedV2(1, false, true, _body("")));
        _assertValid(_signedV2(1, true, true, _body("")));
        _assertInvalid(_signedV2(1, false, false, _body("")), "no quorum");

        bytes memory body = _body("");
        bytes32 digest = _digest(body);
        bytes32 other = keccak256("other");
        // A bad block does not count, but another accepted scheme can still reach quorum
        _assertValid(_v2(1, _blocks(_secp(other, _indices(3)), _pq(digest, _indices(3))), body));
        _assertValid(_v2(1, _blocks(_secp(digest, _indices(3)), _pq(other, _indices(3))), body));
        _assertInvalid(_v2(1, _blocks(_secp(other, _indices(3)), _pq(other, _indices(3))), body), "VM signature invalid");
        _assertInvalid(_v2(1, _blocks(_pq(digest, _indices(2))), body), "no quorum");
    }

    function testAccepted_GovernanceRequiresEveryAcceptedScheme() public {
        _installPqKeys();
        _acceptPq(1, 0);

        bytes memory payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7));

        bytes memory v1 = _govV1(payload);
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(v1);

        bytes memory secpOnly = _signedV2(1, true, false, _govBody(payload));
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(secpOnly);

        bytes memory pqOnly = _signedV2(1, false, true, _govBody(payload));
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(pqOnly);

        bytes memory body = _govBody(payload);
        bytes memory badPq = _v2(1, _blocks(_secp(_digest(body), _indices(3)), _pq(keccak256("other"), _indices(3))), body);
        vm.expectRevert("VM signature invalid");
        wh.submitSetMessageFee(badPq);

        wh.submitSetMessageFee(_govV2(payload));
        assertEq(wh.messageFee(), 7);
    }

    function testAccepted_OriginalGuardianSetUpgradeRejected() public {
        _installPqKeys();
        _acceptPq(1, 0);

        address[] memory keys = new address[](1);
        keys[0] = vm.addr(guardianPks[0]);
        bytes memory upgrade = _govV2(abi.encodePacked(MODULE, uint8(2), uint16(0), uint32(2), uint8(1), keys[0]));
        vm.expectRevert("use GuardianSetUpgradeV2");
        wh.submitNewGuardianSet(upgrade);

        // A v2 upgrade must keep PQ keys
        bytes memory noPq = _govV2(_upgradeV2(2, _schemes(SECP)));
        vm.expectRevert("missing keys for an accepted scheme");
        wh.submitNewGuardianSetV2(noPq);

        wh.submitNewGuardianSetV2(_govV2(_upgradeV2(2, _schemes(SECP, PQ))));
        assertEq(wh.getCurrentGuardianSetIndex(), 2);
    }

    function testAccepted_AdditionalRequiredSchemes() public {
        _installPqKeys();
        _acceptPq(1, 0);

        bool valid;
        string memory reason;
        bytes memory secpOnly = _signedV2(1, true, false, _body(""));
        (, valid, reason) = wh.parseAndVerifyVMWithRequiredSchemes(secpOnly, PQ_BIT);
        assertFalse(valid);
        assertEq(reason, "missing signatures for a required scheme");

        (, valid,) = wh.parseAndVerifyVMWithRequiredSchemes(_signedV2(1, true, true, _body("")), PQ_BIT);
        assertTrue(valid);
        (, valid,) = wh.parseAndVerifyVMWithRequiredSchemes(_signedV2(1, true, true, _body("")), SECP_BIT | PQ_BIT);
        assertTrue(valid);

        bytes memory v1 = _signedV1(1, _body(""));
        (, valid,) = wh.parseAndVerifyVMWithRequiredSchemes(v1, SECP_BIT);
        assertTrue(valid);
        (, valid, reason) = wh.parseAndVerifyVMWithRequiredSchemes(v1, PQ_BIT);
        assertFalse(valid);
        assertEq(reason, "missing signatures for a required scheme");

        // Only accepted schemes can be required
        (, valid, reason) = wh.parseAndVerifyVMWithRequiredSchemes(_signedV2(1, true, true, _body("")), 1 << 3);
        assertFalse(valid);
        assertEq(reason, "required scheme not accepted");
        (, valid, reason) = wh.parseAndVerifyVMWithRequiredSchemes(v1, 1);
        assertFalse(valid);
        assertEq(reason, "required scheme not accepted");
    }

    // --- Required ---

    function testRequired_Pq() public {
        _installPqKeys();
        _acceptPq(1, PQ_BIT);

        bytes memory body = _body("");
        bytes memory v1 = _v1(1, _secp(_digest(body), _indices(3)), body);
        _assertInvalid(v1, "missing signatures for a required scheme");
        (bool valid, string memory reason) = IWormhole(address(wh)).verifyVM(IWormhole(address(wh)).parseVM(v1));
        assertFalse(valid);
        assertEq(reason, "missing signatures for a required scheme");

        _assertInvalid(_signedV2(1, true, false, _body("")), "missing signatures for a required scheme");
        _assertValid(_signedV2(1, false, true, _body("")));
        _assertValid(_signedV2(1, true, true, _body("")));

        body = _body("");
        _assertInvalid(_v2(1, _blocks(_secp(_digest(body), _indices(3)), _pq(keccak256("other"), _indices(3))), body), "VM signature invalid");
        _assertInvalid(_v2(1, _blocks(_pq(_digest(body), _indices(2))), body), "no quorum");

        // A guardian index beyond the set
        uint8[] memory idx = new uint8[](3);
        idx[0] = 0;
        idx[1] = 1;
        idx[2] = NUM_GUARDIANS;
        bytes memory outOfBounds = _v2(1, _blocks(_pq(_digest(body), idx)), body);
        vm.expectRevert("guardian index out of bounds");
        wh.parseAndVerifyVM(outOfBounds);

        // A PQ VAA from the legacy set, which has no PQ keys
        _assertInvalid(_signedV2(0, true, true, _body("")), "scheme has no keys in guardian set");
    }

    // --- Verifiers ---

    function testVerifier_RevertOrBadReturnRejects() public {
        _installPqKeys();
        address reverting = address(new RevertingSchemeVerifier());
        address badReturn = address(new BadReturnSchemeVerifier());

        wh.submitSetVerificationPolicy(_govV2(_policyPayload(1, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(reverting))));
        _assertInvalid(_signedV2(1, false, true, _body("")), "VM signature invalid");
        _assertValid(_signedV2(1, true, true, _body("")));

        // PQ is governance-required, so a verifier that rejects everything also blocks the
        // governance VAA that would replace it.
        bytes memory swap = _govV2(_policyPayload(2, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(badReturn)));
        vm.expectRevert("VM signature invalid");
        wh.submitSetVerificationPolicy(swap);
    }

    function testVerifier_BadReturnRejects() public {
        _installPqKeys();
        address badReturn = address(new BadReturnSchemeVerifier());
        wh.submitSetVerificationPolicy(_govV2(_policyPayload(1, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(badReturn))));
        _assertInvalid(_signedV2(1, false, true, _body("")), "VM signature invalid");
    }

    function testVerifier_DisableAndReplace() public {
        _installPqKeys();
        _acceptPq(1, 0);

        // Stop accepting PQ: its verifier is removed and its blocks no longer count
        wh.submitSetVerificationPolicy(_govV2(_policyPayload(2, SECP_BIT, 0, new uint8[](0), new address[](0))));
        assertEq(wh.getSchemeVerifier(PQ), address(0));
        _assertInvalid(_signedV2(1, false, true, _body("")), "no quorum");
        // Governance with secp256k1 alone, and the original upgrade, work again
        wh.submitSetMessageFee(_govV1(abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7))));

        // Accept it again with a different verifier
        MockSchemeVerifier replacement = new MockSchemeVerifier();
        wh.submitSetVerificationPolicy(_govV2(_policyPayload(3, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(address(replacement)))));
        assertEq(wh.getSchemeVerifier(PQ), address(replacement));
        _assertValid(_signedV2(1, false, true, _body("")));
    }

    // --- Governance-required schemes ---

    event VerificationPolicySet(uint64 indexed policyIndex, uint256 acceptedSchemes, uint256 requiredSchemes, uint256 governanceRequiredSchemes);

    function testGovernanceRequired_EmitsPolicy() public {
        _installPqKeys();
        bytes memory vaa = _govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), _addresses(address(verifier))));
        vm.expectEmit(true, true, true, true, address(wh));
        emit VerificationPolicySet(1, SECP_BIT | PQ_BIT, 0, SECP_BIT);
        wh.submitSetVerificationPolicy(vaa);
        assertEq(wh.getGovernanceRequiredSchemes(), SECP_BIT);
    }

    function testGovernanceRequired_AcceptedPqNotNeededForGovernance() public {
        _installPqKeys();
        // Accept PQ without requiring it for governance. The policy itself only needs secp256k1.
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), _addresses(address(verifier)))));

        // Ordinary VAAs verify with either scheme
        _assertValid(_signedV2(1, false, true, _body("")));

        bytes memory payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7));
        // Governance with secp256k1 alone, as v1 or v2, works
        wh.submitSetMessageFee(_govV1(payload));
        assertEq(wh.messageFee(), 7);
        payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(8));
        wh.submitSetMessageFee(_signedV2(1, true, false, _govBody(payload)));
        assertEq(wh.messageFee(), 8);

        // Governance with PQ alone does not
        payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(9));
        bytes memory pqOnly = _signedV2(1, false, true, _govBody(payload));
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(pqOnly);
    }

    function testGovernanceRequired_BrokenVerifierDoesNotLockGovernance() public {
        _installPqKeys();
        address badReturn = address(new BadReturnSchemeVerifier());

        // Accept PQ with a verifier that rejects valid signatures, without requiring it for governance
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), _addresses(badReturn))));
        _assertInvalid(_signedV2(1, false, true, _body("")), "VM signature invalid");

        // A secp256k1-only governance VAA replaces it, even though its PQ block would fail
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(2, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), _addresses(address(verifier)))));
        assertEq(wh.getSchemeVerifier(PQ), address(verifier));
        _assertValid(_signedV2(1, false, true, _body("")));
    }

    function testGovernanceRequired_Rollout() public {
        _installPqKeys();
        bytes memory payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7));

        // 1. Accept PQ
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, 0, SECP_BIT, _schemes(PQ), _addresses(address(verifier)))));

        // 2. Require it for governance
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(2, SECP_BIT | PQ_BIT, 0, SECP_BIT | PQ_BIT, _schemes(PQ), _addresses(address(verifier)))));
        bytes memory v1 = _govV1(payload);
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(v1);
        // Ordinary VAAs are unaffected
        _assertValid(_signedV1(1, _body("")));

        // 3. Require it for everything
        wh.submitSetVerificationPolicy(_govV2(_policyPayloadGov(3, SECP_BIT | PQ_BIT, PQ_BIT, SECP_BIT | PQ_BIT, _schemes(PQ), _addresses(address(verifier)))));
        _assertInvalid(_signedV1(1, _body("")), "missing signatures for a required scheme");
        wh.submitSetMessageFee(_govV2(payload));
        assertEq(wh.messageFee(), 7);
    }

    function testGovernanceRequired_RequiredSchemesStillApply() public {
        _installPqKeys();
        // PQ is required for every VAA but not listed as governance-required: governance still needs it
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, PQ_BIT, SECP_BIT, _schemes(PQ), _addresses(address(verifier)))));
        bytes memory payload = abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7));
        bytes memory secpOnly = _signedV2(1, true, false, _govBody(payload));
        vm.expectRevert("missing signatures for a required scheme");
        wh.submitSetMessageFee(secpOnly);
        wh.submitSetMessageFee(_govV2(payload));
        assertEq(wh.messageFee(), 7);
    }

    function testGovernanceRequired_EmptyMeansAnyAcceptedScheme() public {
        _installPqKeys();
        wh.submitSetVerificationPolicy(_govV1(_policyPayloadGov(1, SECP_BIT | PQ_BIT, 0, 0, _schemes(PQ), _addresses(address(verifier)))));
        assertEq(wh.getGovernanceRequiredSchemes(), 0);

        // Like an ordinary VAA, quorum in any accepted scheme suffices
        wh.submitSetMessageFee(_signedV2(1, false, true, _govBody(abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7)))));
        assertEq(wh.messageFee(), 7);
        wh.submitSetMessageFee(_govV1(abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(8))));
        assertEq(wh.messageFee(), 8);
    }

    // --- Retiring secp256k1 ---

    function testRetireSecp256k1() public {
        _installPqKeys();
        _acceptPq(1, PQ_BIT);

        // Stop accepting secp256k1
        wh.submitSetVerificationPolicy(_govV2(_policyPayload(2, PQ_BIT, PQ_BIT, _schemes(PQ), _addresses(address(verifier)))));
        assertEq(wh.getAcceptedSchemes(), PQ_BIT);

        bytes memory body = _body("");
        _assertInvalid(_v1(1, _secp(_digest(body), _indices(3)), body), "secp256k1 not accepted");
        _assertValid(_signedV2(1, false, true, _body("")));
        // secp256k1 blocks are ignored
        _assertValid(_signedV2(1, true, true, _body("")));

        // A set without secp256k1 keys
        wh.submitNewGuardianSetV2(_signedV2(1, false, true, _govBody(_upgradeV2(2, _schemes(PQ)))));
        assertEq(wh.getGuardianSetSchemes(2), PQ_BIT);
        assertEq(wh.getGuardianSetSize(2), NUM_GUARDIANS);
        assertEq(IWormhole(address(wh)).getGuardianSet(2).keys.length, 0);
        _assertValid(_signedV2(2, false, true, _body("")));

        // secp256k1 cannot be accepted again without keys in the current set
        bytes memory secpAgain = _signedV2(2, false, true, _govBody(_policyPayload(3, SECP_BIT | PQ_BIT, 0, _schemes(PQ), _addresses(address(verifier)))));
        vm.expectRevert("accepted scheme has no keys in the current guardian set");
        wh.submitSetVerificationPolicy(secpAgain);
    }
}

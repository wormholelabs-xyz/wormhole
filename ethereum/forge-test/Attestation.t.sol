// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "../contracts/Implementation.sol";
import "../contracts/Setup.sol";
import "../contracts/Wormhole.sol";
import "../contracts/interfaces/IWormhole.sol";
import "forge-std/Test.sol";

/// @dev Stand-in for a guardian's smart account (e.g. a multisig or a post-quantum account) on this chain.
contract GuardianAccount {
    address immutable owner;

    constructor(address _owner) {
        owner = _owner;
    }

    function attest(IWormhole wormhole, uint32 guardianSetIndex, uint8 guardianIndex, bytes32[] calldata digests) external {
        require(msg.sender == owner, "not owner");
        wormhole.attest(guardianSetIndex, guardianIndex, digests);
    }
}

contract TestAttestation is Test {
    uint16 constant CHAINID = 2;
    uint256 constant EVMCHAINID = 1;
    uint16 constant GOVERNANCE_CHAIN = 1;
    bytes32 constant MODULE = 0x00000000000000000000000000000000000000000000000000000000436f7265;
    bytes32 constant GOVERNANCE_CONTRACT = bytes32(uint256(4));

    uint256 constant NUM_GUARDIANS = 4; // quorum 3

    IWormhole wormhole;
    uint256[] pks;
    address[] keys;

    event Attested(uint32 indexed guardianSetIndex, uint8 indexed guardianIndex, bytes32 indexed digest);

    function setUp() public {
        Setup setup = new Setup();
        Implementation impl = new Implementation();
        Wormhole proxy = new Wormhole(address(setup), bytes(""));

        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            pks.push(uint256(keccak256(abi.encodePacked("guardian", i))));
            keys.push(vm.addr(pks[i]));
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

        wormhole = IWormhole(address(proxy));
    }

    // ------------------------------------------------------------------
    // helpers

    function body(uint16 emitterChain, bytes32 emitter, uint64 sequence, bytes memory payload) internal pure returns (bytes memory) {
        return abi.encodePacked(uint32(1700000000), uint32(0), emitterChain, emitter, sequence, uint8(1), payload);
    }

    function messageBody(uint64 sequence) internal pure returns (bytes memory) {
        return body(CHAINID, bytes32(uint256(0xbeef)), sequence, hex"deadbeef");
    }

    function digestOf(bytes memory b) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(keccak256(b)));
    }

    /// @dev Encodes a v1 VAA over `b` signed by the guardians at `signers` (ascending) using keys `signerPks`.
    function encodeVaa(uint32 guardianSetIndex, uint8[] memory signers, uint256[] memory signerPks, bytes memory b) internal pure returns (bytes memory encoded) {
        bytes32 digest = digestOf(b);
        encoded = abi.encodePacked(uint8(1), guardianSetIndex, uint8(signers.length));
        for (uint256 i = 0; i < signers.length; i++) {
            (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerPks[signers[i]], digest);
            encoded = abi.encodePacked(encoded, signers[i], r, s, v - 27);
        }
        encoded = abi.encodePacked(encoded, b);
    }

    function encodeVaa(uint8[] memory signers, bytes memory b) internal view returns (bytes memory) {
        return encodeVaa(0, signers, pks, b);
    }

    function indices(uint8 a) internal pure returns (uint8[] memory r) {
        r = new uint8[](1);
        r[0] = a;
    }

    function indices(uint8 a, uint8 b) internal pure returns (uint8[] memory r) {
        r = new uint8[](2);
        r[0] = a;
        r[1] = b;
    }

    function indices(uint8 a, uint8 b, uint8 c) internal pure returns (uint8[] memory r) {
        r = new uint8[](3);
        r[0] = a;
        r[1] = b;
        r[2] = c;
    }

    function one(bytes32 d) internal pure returns (bytes32[] memory r) {
        r = new bytes32[](1);
        r[0] = d;
    }

    function attestAs(uint8 guardianIndex, bytes32 digest) internal {
        vm.prank(keys[guardianIndex]);
        wormhole.attest(0, guardianIndex, one(digest));
    }

    function assertValid(bytes memory encoded) internal {
        (, bool valid, string memory reason) = wormhole.parseAndVerifyVM(encoded);
        assertEq(reason, "");
        assertTrue(valid);
    }

    function assertInvalid(bytes memory encoded, string memory expected) internal {
        (, bool valid, string memory reason) = wormhole.parseAndVerifyVM(encoded);
        assertFalse(valid);
        assertEq(reason, expected);
    }

    function accountSetPayload(uint16 chain, uint32 newIndex, bytes32[] memory accounts) internal pure returns (bytes memory payload) {
        payload = abi.encodePacked(MODULE, uint8(6), chain, newIndex, uint8(accounts.length));
        for (uint256 i = 0; i < accounts.length; i++) {
            payload = abi.encodePacked(payload, accounts[i]);
        }
    }

    function governanceBody(bytes memory payload) internal pure returns (bytes memory) {
        return body(GOVERNANCE_CHAIN, GOVERNANCE_CONTRACT, 0, payload);
    }

    // ------------------------------------------------------------------
    // verification

    function testSignaturesOnlyUnchanged() public {
        assertValid(encodeVaa(indices(0, 1, 2), messageBody(1)));
        assertInvalid(encodeVaa(indices(0, 1), messageBody(1)), "no quorum");
    }

    function testAttestationsOnly() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);

        attestAs(0, digest);
        attestAs(1, digest);
        assertInvalid(encodeVaa(new uint8[](0), b), "no quorum");

        attestAs(3, digest);
        assertEq(wormhole.getAttestations(0, digest), 0xb);
        assertValid(encodeVaa(new uint8[](0), b));
    }

    function testSignaturesAndAttestationsDoNotCombine() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        attestAs(2, digest);
        attestAs(3, digest);

        // A VM with signatures is verified by its signatures alone.
        assertInvalid(encodeVaa(indices(0, 1), b), "no quorum");
        // A VM without signatures is verified by attestations alone.
        assertInvalid(encodeVaa(new uint8[](0), b), "no quorum");
    }

    function testSignaturesIgnoreAttestationQuorum() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);

        // Attestations reach quorum, but a VM that carries signatures must reach quorum with them.
        assertValid(encodeVaa(new uint8[](0), b));
        assertInvalid(encodeVaa(indices(3), b), "no quorum");
    }

    function testAttestationIsPerDigest() public {
        bytes32 digest = digestOf(messageBody(1));
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);
        assertInvalid(encodeVaa(new uint8[](0), messageBody(2)), "no quorum");
    }

    function testInvalidSignatureNotRescuedByAttestations() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);

        // Quorum signatures, but guardian 3's slot signed with guardian 0's key.
        uint256[] memory wrongPks = new uint256[](NUM_GUARDIANS);
        wrongPks[0] = pks[0];
        wrongPks[1] = pks[1];
        wrongPks[3] = pks[0];
        assertInvalid(encodeVaa(0, indices(0, 1, 3), wrongPks, b), "VM signature invalid");
    }

    function testVerifyVMChecksHashWithAttestations() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);

        IWormhole.VM memory parsed = wormhole.parseVM(encodeVaa(new uint8[](0), b));
        parsed.payload = hex"00";
        (bool valid, string memory reason) = wormhole.verifyVM(parsed);
        assertFalse(valid);
        assertEq(reason, "vm.hash doesn't match body");
    }

    // ------------------------------------------------------------------
    // attest

    function testAttestRevertsForWrongAccount(address caller) public {
        vm.assume(caller != keys[0]);
        vm.prank(caller);
        vm.expectRevert("not the guardian's account");
        wormhole.attest(0, 0, one(bytes32(uint256(1))));
    }

    function testAttestRevertsOutOfBounds() public {
        vm.prank(keys[0]);
        vm.expectRevert("guardian index out of bounds");
        wormhole.attest(0, uint8(NUM_GUARDIANS), one(bytes32(uint256(1))));

        vm.prank(keys[0]);
        vm.expectRevert("guardian index out of bounds");
        wormhole.attest(1, 0, one(bytes32(uint256(1))));
    }

    function testAttestIsIdempotentAndBatched() public {
        bytes32[] memory digests = new bytes32[](2);
        digests[0] = bytes32(uint256(1));
        digests[1] = bytes32(uint256(2));

        vm.expectEmit(true, true, true, true);
        emit Attested(0, 2, digests[0]);
        vm.expectEmit(true, true, true, true);
        emit Attested(0, 2, digests[1]);
        vm.prank(keys[2]);
        wormhole.attest(0, 2, digests);

        vm.recordLogs();
        vm.prank(keys[2]);
        wormhole.attest(0, 2, digests);
        assertEq(vm.getRecordedLogs().length, 0);

        assertEq(wormhole.getAttestations(0, digests[0]), 4);
        assertEq(wormhole.getAttestations(0, digests[1]), 4);
    }

    // ------------------------------------------------------------------
    // guardian account sets

    function deployAccounts() internal returns (bytes32[] memory accounts, address[] memory owners) {
        accounts = new bytes32[](NUM_GUARDIANS);
        owners = new address[](NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            owners[i] = vm.addr(uint256(keccak256(abi.encodePacked("owner", i))));
            accounts[i] = bytes32(uint256(uint160(address(new GuardianAccount(owners[i])))));
        }
    }

    /// @dev Installs guardian set 1 of contract accounts by attestation alone: no signatures in the VAA.
    function installAccountSet() internal returns (bytes32[] memory accounts, address[] memory owners) {
        (accounts, owners) = deployAccounts();
        bytes memory b = governanceBody(accountSetPayload(CHAINID, 1, accounts));
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);
        wormhole.submitGuardianAccountSet(encodeVaa(new uint8[](0), b));
    }

    function testSubmitGuardianAccountSet() public {
        (bytes32[] memory accounts, address[] memory owners) = installAccountSet();

        assertEq(wormhole.getCurrentGuardianSetIndex(), 1);
        IWormhole.GuardianSet memory gs = wormhole.getGuardianSet(1);
        assertEq(gs.keys.length, NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            assertEq(gs.keys[i], address(uint160(uint256(accounts[i]))));
        }
        assertEq(wormhole.getGuardianSet(0).expirationTime, block.timestamp + 86400);

        bytes memory b = messageBody(7);
        bytes32 digest = digestOf(b);

        // The old guardian keys' signatures do not count for the new set: no key recovers to a contract.
        assertInvalid(encodeVaa(1, indices(0, 1, 2), pks, b), "VM signature invalid");

        // The new set approves by attesting from its accounts.
        for (uint8 i = 0; i < 3; i++) {
            vm.prank(owners[i]);
            GuardianAccount(address(uint160(uint256(accounts[i])))).attest(wormhole, 1, i, one(digest));
        }
        assertValid(encodeVaa(1, new uint8[](0), pks, b));
    }

    function testSubmitGuardianAccountSetWithEoasKeepsSignatures() public {
        // Same accounts as today's keys: VMs verify by signatures or, without signatures, by attestations.
        bytes32[] memory accounts = new bytes32[](NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            accounts[i] = bytes32(uint256(uint160(keys[i])));
        }
        wormhole.submitGuardianAccountSet(encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(CHAINID, 1, accounts))));

        bytes memory b = messageBody(1);
        assertValid(encodeVaa(1, indices(0, 1, 2), pks, b));

        for (uint8 i = 1; i < 4; i++) {
            vm.prank(keys[i]);
            wormhole.attest(1, i, one(digestOf(b)));
        }
        assertValid(encodeVaa(1, new uint8[](0), pks, b));
    }

    function testSubmitGuardianAccountSetRejectsChainZero() public {
        (bytes32[] memory accounts,) = deployAccounts();
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(0, 1, accounts)));
        vm.expectRevert("invalid Chain");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testSubmitGuardianAccountSetRejectsNonAddress() public {
        (bytes32[] memory accounts,) = deployAccounts();
        accounts[1] = bytes32(uint256(1) << 160);
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(CHAINID, 1, accounts)));
        vm.expectRevert("invalid account");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testSubmitGuardianAccountSetRejectsDuplicate() public {
        (bytes32[] memory accounts,) = deployAccounts();
        accounts[3] = accounts[0];
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(CHAINID, 1, accounts)));
        vm.expectRevert("duplicate account");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testSubmitGuardianAccountSetRejectsZero() public {
        (bytes32[] memory accounts,) = deployAccounts();
        accounts[2] = bytes32(0);
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(CHAINID, 1, accounts)));
        vm.expectRevert("Invalid key");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testSubmitGuardianAccountSetRejectsWrongIndex() public {
        (bytes32[] memory accounts,) = deployAccounts();
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(accountSetPayload(CHAINID, 2, accounts)));
        vm.expectRevert("index must increase in steps of 1");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testSubmitGuardianAccountSetRejectsWrongAction() public {
        (bytes32[] memory accounts,) = deployAccounts();
        bytes memory payload = accountSetPayload(CHAINID, 1, accounts);
        payload[32] = bytes1(uint8(2));
        bytes memory vaa = encodeVaa(indices(0, 1, 2), governanceBody(payload));
        vm.expectRevert("invalid GuardianAccountSetUpgrade");
        wormhole.submitGuardianAccountSet(vaa);
    }

    function testGovernanceAttestationRequiresCurrentSet() public {
        installAccountSet();

        // Guardian set 0 still verifies ordinary messages until it expires, but cannot approve governance.
        (bytes32[] memory accounts,) = deployAccounts();
        bytes memory b = governanceBody(accountSetPayload(CHAINID, 2, accounts));
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);
        attestAs(2, digest);
        vm.expectRevert("not signed by current guardian set");
        wormhole.submitGuardianAccountSet(encodeVaa(new uint8[](0), b));
    }

    // ------------------------------------------------------------------
    // expiry

    function testExpiredSet() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        attestAs(0, digest);
        attestAs(1, digest);

        installAccountSet();

        // Set 0 may still attest and verify during its expiry period.
        attestAs(2, digest);
        assertValid(encodeVaa(new uint8[](0), b));

        vm.warp(block.timestamp + 86401);

        vm.prank(keys[3]);
        vm.expectRevert("guardian set has expired");
        wormhole.attest(0, 3, one(digest));
        assertInvalid(encodeVaa(new uint8[](0), b), "guardian set has expired");
    }

    // ------------------------------------------------------------------
    // gas

    function testGas() public {
        bytes memory b = messageBody(1);
        bytes32 digest = digestOf(b);
        uint256 g;

        for (uint8 i = 0; i < 3; i++) {
            vm.prank(keys[i]);
            g = gasleft();
            wormhole.attest(0, i, one(digest));
            emit log_named_uint(i == 0 ? "attest (first)" : "attest (subsequent)", g - gasleft());
        }

        bytes memory attested = encodeVaa(new uint8[](0), b);
        g = gasleft();
        wormhole.parseAndVerifyVM(attested);
        emit log_named_uint("parseAndVerifyVM (3 attestations)", g - gasleft());

        bytes memory signed = encodeVaa(indices(0, 1, 2), messageBody(2));
        g = gasleft();
        wormhole.parseAndVerifyVM(signed);
        emit log_named_uint("parseAndVerifyVM (3 signatures)", g - gasleft());
    }
}

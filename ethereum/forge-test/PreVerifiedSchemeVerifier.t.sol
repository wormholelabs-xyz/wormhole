// SPDX-License-Identifier: Apache 2

pragma solidity ^0.8.0;

import "../contracts/Implementation.sol";
import "../contracts/Setup.sol";
import "../contracts/Wormhole.sol";
import "../contracts/interfaces/ISchemeVerifier.sol";
import "../mldsa/src/PreVerifiedSchemeVerifier.sol";
import {MockSchemeVerifier, mockSignature} from "./PostQuantum.t.sol";
import "forge-std/Test.sol";

/// Accepts any signature, so that a measurement of Core with it is Core's own
/// cost, without the cost of the verifier's cryptography.
contract FreeSchemeVerifier is ISchemeVerifier {
    function verify(bytes32, bytes32, bytes calldata) external pure override returns (bool) {
        return true;
    }
}

/// PreVerifiedSchemeVerifier (mldsa/src) with unchanged Core, with a 19-Guardian set: VAA v2
/// whose PQ block carries pre-verified markers, and the gas of verifying a VAA with a quorum of 13
/// today (VAA v1, secp256k1), with full ML-DSA-44 signatures, and with pre-verified markers. The
/// PQ scheme's cryptography is mocked here: mldsa/test/PreVerifiedMLDSA44.t.sol runs the same
/// verifier on the real ML-DSA-44 registry and fixtures, and measures that part.
contract TestPreVerifiedSchemeVerifier is Test {
    uint16 constant CHAINID = 2;
    uint256 constant EVMCHAINID = 1;
    uint16 constant GOVERNANCE_CHAIN = 1;
    bytes32 constant GOVERNANCE_CONTRACT = bytes32(uint256(4));
    bytes32 constant MODULE = 0x00000000000000000000000000000000000000000000000000000000436f7265;

    uint8 constant SECP = 1;
    uint8 constant PQ = 2;
    uint256 constant SECP_BIT = 1 << SECP;
    uint256 constant PQ_BIT = 1 << PQ;

    uint8 constant NUM_GUARDIANS = 19;
    uint8 constant QUORUM = 13;
    uint256 constant MLDSA44_SIG_SIZE = 2420;
    uint256 constant TX_GAS_CAP = 1 << 24; // EIP-7825

    Implementation wh;
    address impl;
    MockSchemeVerifier mock;
    PreVerifiedSchemeVerifier pre;
    uint256[] guardianPks;
    uint64 sequence;
    uint64 policyIndex;

    function setUp() public {
        Setup setup = new Setup();
        impl = address(new Implementation());
        Wormhole proxy = new Wormhole(address(setup), bytes(""));

        address[] memory keys = new address[](NUM_GUARDIANS);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            guardianPks.push(uint256(keccak256(abi.encodePacked("guardian", i))));
            keys[i] = vm.addr(guardianPks[i]);
        }

        vm.chainId(EVMCHAINID);
        Setup(address(proxy)).setup({
            implementation: impl,
            initialGuardians: keys,
            chainId: CHAINID,
            governanceChainId: GOVERNANCE_CHAIN,
            governanceContract: GOVERNANCE_CONTRACT,
            evmChainId: EVMCHAINID
        });

        wh = Implementation(payable(address(proxy)));
        mock = new MockSchemeVerifier();
        pre = new PreVerifiedSchemeVerifier(ISchemeVerifier(address(mock)));
    }

    // --- Encoding ---

    /// A body with a 133-byte payload, the size of a token bridge transfer.
    function _body() internal returns (bytes memory) {
        bytes memory payload = new bytes(133);
        for (uint256 i = 0; i < payload.length; i++) {
            payload[i] = bytes1(uint8(i + 1));
        }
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

    function _secpSigs(bytes32 digest, uint8 n) internal view returns (bytes memory sigs) {
        for (uint8 i = 0; i < n; i++) {
            (uint8 v, bytes32 r, bytes32 s) = vm.sign(guardianPks[i], digest);
            sigs = abi.encodePacked(sigs, i, r, s, v - 27);
        }
    }

    function _pqCommitment(uint256 i) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked("pq key", i));
    }

    /// The PQ block's signatures: each guardian's index, then its signature as `sigOf` makes it.
    function _pqSigs(bytes32 digest, uint8 n, uint8 kind) internal pure returns (bytes memory sigs) {
        for (uint8 i = 0; i < n; i++) {
            sigs = abi.encodePacked(sigs, i, _pqSig(digest, i, kind));
        }
    }

    uint8 constant MARKER = 0;
    uint8 constant MOCK = 1;
    uint8 constant FULL_SIZE = 2;

    function _pqSig(bytes32 digest, uint8 i, uint8 kind) internal pure returns (bytes memory sig) {
        if (kind == MARKER) return hex"00";
        if (kind == MOCK) return mockSignature(_pqCommitment(i), digest);
        // Random-looking bytes the size of an ML-DSA-44 signature
        for (uint256 j = 0; j < MLDSA44_SIG_SIZE; j += 32) {
            sig = abi.encodePacked(sig, keccak256(abi.encodePacked(digest, i, j)));
        }
        assembly {
            mstore(sig, MLDSA44_SIG_SIZE)
        }
    }

    function _block(uint8 schemeId, uint8 n, bytes memory sigs) internal pure returns (bytes memory) {
        return abi.encodePacked(schemeId, uint32(1 + sigs.length), n, sigs);
    }

    function _v1(uint32 gsi, bytes memory body) internal view returns (bytes memory) {
        return abi.encodePacked(uint8(1), gsi, QUORUM, _secpSigs(_digest(body), QUORUM), body);
    }

    /// A VAA v2 with a PQ block of `n` signatures of kind `kind`, and a secp256k1 block if `withSecp`.
    function _v2(uint32 gsi, bool withSecp, uint8 n, uint8 kind, bytes memory body) internal view returns (bytes memory) {
        bytes32 digest = _digest(body);
        bytes memory pq = _block(PQ, n, _pqSigs(digest, n, kind));
        if (!withSecp) return abi.encodePacked(uint8(2), gsi, uint8(1), pq, body);
        bytes memory secp = _block(SECP, QUORUM, _secpSigs(digest, QUORUM));
        return abi.encodePacked(uint8(2), gsi, uint8(2), secp, pq, body);
    }

    // --- Governance ---

    function _upgradeV2() internal returns (bytes memory p) {
        p = abi.encodePacked(MODULE, uint8(6), uint16(0), uint32(1), NUM_GUARDIANS, uint8(2), SECP);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            Vm.Wallet memory w = vm.createWallet(guardianPks[i]);
            p = abi.encodePacked(p, keccak256(abi.encodePacked(w.publicKeyX, w.publicKeyY)));
        }
        p = abi.encodePacked(p, PQ);
        for (uint256 i = 0; i < NUM_GUARDIANS; i++) {
            p = abi.encodePacked(p, _pqCommitment(i));
        }
    }

    /// A policy accepting secp256k1 and PQ with `verifier`, requiring `required` (and both for
    /// governance), signed with secp256k1 by guardian set 0.
    function _setPolicy(address verifier, uint256 required) internal {
        bytes memory p = abi.encodePacked(
            MODULE, uint8(7), CHAINID, ++policyIndex, SECP_BIT | PQ_BIT, required, SECP_BIT | PQ_BIT, uint8(1), PQ, bytes32(uint256(uint160(verifier)))
        );
        bytes memory body = _govBody(p);
        uint32 gsi = wh.getCurrentGuardianSetIndex();
        if (policyIndex == 1) {
            wh.submitSetVerificationPolicy(_v1(gsi, body));
        } else {
            // Governance now needs PQ too: pre-verify it with whichever verifier is named
            _preVerifyAll(_digest(body));
            wh.submitSetVerificationPolicy(_v2(gsi, true, QUORUM, _currentKind(), body));
        }
    }

    function _currentKind() internal view returns (uint8) {
        return wh.getSchemeVerifier(PQ) == address(pre) ? MARKER : MOCK;
    }

    /// Guardian set 1, with secp256k1 and PQ keys, and a policy that accepts both with `verifier`.
    function _installPq(address verifier, uint256 required) internal {
        wh.submitNewGuardianSetV2(_v1(0, _govBody(_upgradeV2())));
        _setPolicy(verifier, required);
    }

    function _preVerify(PreVerifiedSchemeVerifier p, bytes32 digest, uint8 n) internal {
        bytes32[] memory commitments = new bytes32[](n);
        bytes[] memory sigs = new bytes[](n);
        for (uint8 i = 0; i < n; i++) {
            commitments[i] = _pqCommitment(i);
            sigs[i] = mockSignature(commitments[i], digest);
        }
        p.preVerify(digest, commitments, sigs);
    }

    function _preVerifyAll(bytes32 digest) internal {
        if (wh.getSchemeVerifier(PQ) == address(pre)) _preVerify(pre, digest, QUORUM);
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

    // --- With Core ---

    function testPreVerified_Valid() public {
        _installPq(address(pre), PQ_BIT);
        bytes memory body = _body();
        _preVerify(pre, _digest(body), QUORUM);
        _assertValid(_v2(1, false, QUORUM, MARKER, body));
        // v1 is rejected, since PQ is required
        _assertInvalid(_v1(1, body), "missing signatures for a required scheme");
    }

    function testPreVerified_RequiresPreVerification() public {
        _installPq(address(pre), PQ_BIT);
        bytes memory body = _body();
        // Not yet pre-verified
        _assertInvalid(_v2(1, false, QUORUM, MARKER, body), "VM signature invalid");
        // Full signatures are not checked: they must be pre-verified
        _assertInvalid(_v2(1, false, QUORUM, MOCK, body), "VM signature invalid");
        // Short of a quorum pre-verified
        _preVerify(pre, _digest(body), QUORUM - 1);
        _assertInvalid(_v2(1, false, QUORUM, MARKER, body), "VM signature invalid");
        // Core still counts the quorum
        _assertInvalid(_v2(1, false, QUORUM - 1, MARKER, body), "no quorum");
        _preVerify(pre, _digest(body), QUORUM);
        _assertValid(_v2(1, false, QUORUM, MARKER, body));
        // Pre-verifying one digest says nothing about another
        _assertInvalid(_v2(1, false, QUORUM, MARKER, _body()), "VM signature invalid");
    }

    function testPreVerified_Governance() public {
        _installPq(address(pre), PQ_BIT);
        bytes memory body = _govBody(abi.encodePacked(MODULE, uint8(3), CHAINID, uint256(7)));
        bytes memory unverified = _v2(1, true, QUORUM, MARKER, body);
        vm.expectRevert("VM signature invalid");
        wh.submitSetMessageFee(unverified);
        _preVerify(pre, _digest(body), QUORUM);
        wh.submitSetMessageFee(_v2(1, true, QUORUM, MARKER, body));
        assertEq(wh.messageFee(), 7);
    }

    /// A policy naming a new verifier drops what the old one recorded.
    function testPreVerified_NewVerifierDropsRecords() public {
        _installPq(address(pre), PQ_BIT);
        bytes memory body = _body();
        _preVerify(pre, _digest(body), QUORUM);
        _assertValid(_v2(1, false, QUORUM, MARKER, body));

        PreVerifiedSchemeVerifier replacement = new PreVerifiedSchemeVerifier(ISchemeVerifier(address(mock)));
        _setPolicy(address(replacement), PQ_BIT);
        pre = replacement;
        _assertInvalid(_v2(1, false, QUORUM, MARKER, body), "VM signature invalid");
        _preVerify(replacement, _digest(body), QUORUM);
        _assertValid(_v2(1, false, QUORUM, MARKER, body));
    }

    // --- Gas ---

    /// Core's cost to verify a VAA with a quorum of 13 of 19: today's VAA v1, a VAA v2 with 13
    /// full-size ML-DSA-44 signatures (with a verifier that accepts anything, so the ML-DSA-44
    /// cost measured in mldsa/ is added on top), and a VAA v2 with 13 pre-verified markers (with
    /// the real pre-verifier). Each is measured as a parseAndVerifyVM call with every account
    /// cold, and as a transaction estimate that adds the EIP-7623 calldata cost and the base cost.
    function testGas_Quorum13() public {
        // Today: VAA v1, secp256k1
        bytes memory v1 = _v1(0, _body());
        (uint256 v1Exec, uint256 v1Tx) = _measure(v1);

        // Full-size ML-DSA-44 signatures, Core's own cost
        FreeSchemeVerifier free = new FreeSchemeVerifier();
        _installPq(address(free), PQ_BIT);
        bytes memory full = _v2(1, false, QUORUM, FULL_SIZE, _body());
        (uint256 fullExec, uint256 fullTx) = _measure(full);

        // Pre-verified markers, with the real pre-verifier
        _setPolicy(address(pre), PQ_BIT);
        bytes memory body = _body();
        _preVerify(pre, _digest(body), QUORUM);
        bytes memory marked = _v2(1, false, QUORUM, MARKER, body);
        (uint256 markedExec, uint256 markedTx) = _measure(marked);

        // During the transition, with both schemes required
        _setPolicy(address(pre), SECP_BIT | PQ_BIT);
        body = _body();
        _preVerify(pre, _digest(body), QUORUM);
        bytes memory both = _v2(1, true, QUORUM, MARKER, body);
        (uint256 bothExec, uint256 bothTx) = _measure(both);

        emit log_named_uint("v1 secp256k1: bytes", v1.length);
        emit log_named_uint("v1 secp256k1: parseAndVerifyVM", v1Exec);
        emit log_named_uint("v1 secp256k1: transaction", v1Tx);
        emit log_named_uint("v2 full ML-DSA-44: bytes", full.length);
        emit log_named_uint("v2 full ML-DSA-44: parseAndVerifyVM, Core only", fullExec);
        emit log_named_uint("v2 full ML-DSA-44: transaction, Core only", fullTx);
        emit log_named_uint("v2 pre-verified: bytes", marked.length);
        emit log_named_uint("v2 pre-verified: parseAndVerifyVM", markedExec);
        emit log_named_uint("v2 pre-verified: transaction", markedTx);
        emit log_named_uint("v2 secp256k1 + pre-verified: bytes", both.length);
        emit log_named_uint("v2 secp256k1 + pre-verified: parseAndVerifyVM", bothExec);
        emit log_named_uint("v2 secp256k1 + pre-verified: transaction", bothTx);
    }

    function _measure(bytes memory vaa) internal returns (uint256 exec, uint256 txGas) {
        address verifier = wh.getSchemeVerifier(PQ);
        if (verifier != address(0)) vm.cool(verifier);
        vm.cool(address(wh));
        vm.cool(impl);
        uint256 g = gasleft();
        (, bool valid, string memory reason) = wh.parseAndVerifyVM(vaa);
        exec = g - gasleft();
        assertTrue(valid, reason);
        txGas = _txGas(abi.encodeWithSelector(wh.parseAndVerifyVM.selector, vaa), exec);
        assertLt(txGas, TX_GAS_CAP);
    }

    /// A transaction's gas under EIP-7623: the base cost plus the larger of the standard calldata
    /// cost with execution, and the calldata floor.
    function _txGas(bytes memory data, uint256 execution) internal pure returns (uint256) {
        uint256 tokens;
        for (uint256 i = 0; i < data.length; ++i) {
            tokens += data[i] == 0 ? 1 : 4;
        }
        uint256 standard = 4 * tokens + execution;
        uint256 floor = 10 * tokens;
        return 21_000 + (standard > floor ? standard : floor);
    }
}

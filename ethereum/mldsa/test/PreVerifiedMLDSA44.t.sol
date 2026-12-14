// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

import {Test, console} from "forge-std/Test.sol";
import {MLDSA44Verifier} from "../vendor/fireblocks/src/MLDSA44Verifier.sol";
import {MLDSA44KeyRegistry} from "../src/MLDSA44KeyRegistry.sol";
import {PreVerifiedSchemeVerifier} from "../src/PreVerifiedSchemeVerifier.sol";
import {ISchemeVerifier} from "wormhole-core/interfaces/ISchemeVerifier.sol";
import {WormholeMLDSA44Test} from "./WormholeMLDSA44.t.sol";

/// PreVerifiedSchemeVerifier in front of MLDSA44KeyRegistry, checked against
/// the same fixtures as WormholeMLDSA44Test, and its gas compared with the
/// registry alone.
contract PreVerifiedMLDSA44Test is Test {
    // The fixtures' types are WormholeMLDSA44Test's: vm.parseJsonTypeArray needs struct names to be
    // unique in the project.
    string constant KEY_TYPE = "Key(bytes32 blobSha256,bytes pk,bool publishable)";
    string constant VECTOR_TYPE =
        "Vector(bytes ctx,bytes digest,uint256 key,bytes msg,bytes sig,string source,bool valid)";

    uint256 constant TX_GAS_CAP = 1 << 24; // EIP-7825
    uint256 constant QUORUM = 13; // of a 19-Guardian set

    address helper;
    MLDSA44Verifier verifier;
    MLDSA44KeyRegistry registry;
    PreVerifiedSchemeVerifier pre;

    function setUp() public {
        helper = _deployRaw(vm.parseBytes(string.concat("0x", vm.readFile("vendor/fireblocks/helpers/f1600_170.hex"))));
        verifier = new MLDSA44Verifier(helper);
        registry = new MLDSA44KeyRegistry(verifier, helper);
        pre = new PreVerifiedSchemeVerifier(ISchemeVerifier(address(registry)));
    }

    function _deployRaw(bytes memory runtime) internal returns (address a) {
        bytes memory init = abi.encodePacked(hex"61", uint16(runtime.length), hex"80600c6000396000f3", runtime);
        assembly {
            a := create(0, add(init, 32), mload(init))
        }
        require(a != address(0) && a.code.length == runtime.length, "raw deploy failed");
    }

    function _load()
        internal
        view
        returns (WormholeMLDSA44Test.Key[] memory keys, WormholeMLDSA44Test.Vector[] memory vectors)
    {
        string memory json = vm.readFile("test/fixtures/vectors.json");
        keys = abi.decode(vm.parseJsonTypeArray(json, ".keys", KEY_TYPE), (WormholeMLDSA44Test.Key[]));
        vectors = abi.decode(vm.parseJsonTypeArray(json, ".vectors", VECTOR_TYPE), (WormholeMLDSA44Test.Vector[]));
    }

    function _one(bytes32 a) internal pure returns (bytes32[] memory r) {
        r = new bytes32[](1);
        r[0] = a;
    }

    function _one(bytes memory a) internal pure returns (bytes[] memory r) {
        r = new bytes[](1);
        r[0] = a;
    }

    function _marker() internal view returns (bytes memory) {
        return abi.encodePacked(pre.PRE_VERIFIED());
    }

    /// The first valid Wormhole vector, with its key published.
    function _firstValid() internal returns (bytes32 commitment, bytes32 digest, bytes memory sig) {
        (WormholeMLDSA44Test.Key[] memory keys, WormholeMLDSA44Test.Vector[] memory vectors) = _load();
        for (uint256 i = 0; i < vectors.length; ++i) {
            WormholeMLDSA44Test.Vector memory v = vectors[i];
            if (!v.valid || v.digest.length != 32) continue;
            (commitment,) = registry.publish(keys[v.key].pk);
            return (commitment, bytes32(v.digest), v.sig);
        }
        revert("no valid wormhole vector");
    }

    // --- The fixtures, through the pre-verifier ---

    /// Every Wormhole vector, valid or not: preVerify records exactly the
    /// signatures the registry accepts, and verify then accepts the marker
    /// for exactly those. A full signature is never accepted by verify.
    function test_wormholeVectors() public {
        (WormholeMLDSA44Test.Key[] memory keys, WormholeMLDSA44Test.Vector[] memory vectors) = _load();
        uint256 checked;
        uint256 valid;
        for (uint256 i = 0; i < vectors.length; ++i) {
            WormholeMLDSA44Test.Vector memory v = vectors[i];
            if (v.digest.length != 32) continue;
            (bytes32 commitment,) = registry.publish(keys[v.key].pk);
            bytes32 digest = bytes32(v.digest);
            bool wasRecorded = pre.preVerified(commitment, digest);

            // The registry, as Core would call it today
            assertEq(registry.verify(commitment, digest, v.sig), v.valid, v.source);
            assertFalse(pre.verify(commitment, digest, v.sig), "a full signature must not verify");

            // An invalid vector may be for a (key, digest) that a valid one
            // already recorded, which preVerify skips without checking.
            if (!v.valid && !wasRecorded) {
                vm.expectRevert(abi.encodeWithSelector(PreVerifiedSchemeVerifier.InvalidSignature.selector, 0));
            }
            pre.preVerify(digest, _one(commitment), _one(v.sig));
            if (v.valid) ++valid;
            assertEq(pre.verify(commitment, digest, _marker()), v.valid || wasRecorded, v.source);
            ++checked;
        }
        console.log("wormhole vectors checked:", checked, "valid:", valid);
        assertGt(valid, 0);
        assertGt(checked, valid);
    }

    /// The 13-key quorum vectors, pre-verified in two batches, as a relayer
    /// would under the EIP-7825 cap.
    function test_quorumVectors() public {
        (bytes32[] memory commitments, bytes32 digest, bytes[] memory sigs) = _quorum();
        for (uint256 i = 0; i < QUORUM; ++i) {
            assertFalse(pre.verify(commitments[i], digest, _marker()), "not yet pre-verified");
        }
        (bytes32[] memory c1, bytes[] memory s1) = _slice(commitments, sigs, 0, 7);
        (bytes32[] memory c2, bytes[] memory s2) = _slice(commitments, sigs, 7, QUORUM);
        pre.preVerify(digest, c1, s1);
        pre.preVerify(digest, c2, s2);
        for (uint256 i = 0; i < QUORUM; ++i) {
            assertTrue(pre.verify(commitments[i], digest, _marker()));
            assertTrue(registry.verify(commitments[i], digest, sigs[i]), "registry still verifies the fixture");
        }
    }

    function test_requiresPreVerification() public {
        (bytes32 commitment, bytes32 digest, bytes memory sig) = _firstValid();
        assertTrue(registry.verify(commitment, digest, sig));
        assertFalse(pre.verify(commitment, digest, _marker()));
        assertFalse(pre.verify(commitment, digest, sig));
    }

    function test_recordIsPerKeyAndDigest() public {
        (bytes32 commitment, bytes32 digest, bytes memory sig) = _firstValid();
        pre.preVerify(digest, _one(commitment), _one(sig));
        assertTrue(pre.verify(commitment, digest, _marker()));
        assertFalse(pre.verify(commitment, ~digest, _marker()));
        assertFalse(pre.verify(~commitment, digest, _marker()));
    }

    function test_markerMustBeExact() public {
        (bytes32 commitment, bytes32 digest, bytes memory sig) = _firstValid();
        pre.preVerify(digest, _one(commitment), _one(sig));
        assertTrue(pre.verify(commitment, digest, hex"00"));
        assertFalse(pre.verify(commitment, digest, hex""));
        assertFalse(pre.verify(commitment, digest, hex"01"));
        assertFalse(pre.verify(commitment, digest, hex"0000"));
    }

    function test_preVerifyIsIdempotent() public {
        (bytes32 commitment, bytes32 digest, bytes memory sig) = _firstValid();
        pre.preVerify(digest, _one(commitment), _one(sig));
        uint256 g = gasleft();
        pre.preVerify(digest, _one(commitment), _one(sig));
        g -= gasleft();
        // Mostly copying the 2,420-byte signature, against ~1.24M to verify it
        assertLt(g, 100_000, "a recorded signature should be skipped");
        // A recorded signature is skipped even if the copy submitted again is not valid
        pre.preVerify(digest, _one(commitment), _one(bytes(hex"00")));
    }

    function test_invalidSignatureRecordsNothing() public {
        (bytes32[] memory commitments, bytes32 digest, bytes[] memory sigs) = _quorum();
        sigs[5] = sigs[4]; // another key's signature
        vm.expectRevert(abi.encodeWithSelector(PreVerifiedSchemeVerifier.InvalidSignature.selector, 5));
        pre.preVerify(digest, commitments, sigs);
        assertFalse(pre.verify(commitments[0], digest, _marker()));
    }

    function test_lengthMismatch() public {
        vm.expectRevert(PreVerifiedSchemeVerifier.LengthMismatch.selector);
        pre.preVerify(bytes32(0), new bytes32[](1), new bytes[](0));
    }

    /// A new pre-verifier, as a policy naming another verifier would use, has no records.
    function test_newVerifierStartsEmpty() public {
        (bytes32 commitment, bytes32 digest, bytes memory sig) = _firstValid();
        pre.preVerify(digest, _one(commitment), _one(sig));
        PreVerifiedSchemeVerifier replacement = new PreVerifiedSchemeVerifier(ISchemeVerifier(address(registry)));
        assertFalse(replacement.verify(commitment, digest, _marker()));
    }

    function test_rejectsInnerWithoutCode() public {
        vm.expectRevert(PreVerifiedSchemeVerifier.InnerVerifierHasNoCode.selector);
        new PreVerifiedSchemeVerifier(ISchemeVerifier(address(0x1234)));
    }

    // --- Gas ---

    /// Pre-verifying a quorum of 13 in two transactions (7 + 6), then the 13
    /// verify calls Core makes, compared with 13 registry.verify calls. The
    /// transaction estimates add the EIP-7623 calldata cost and the base cost
    /// to the measured execution. Accounts are cooled before each measurement,
    /// as they would be at the start of a transaction.
    function test_gasQuorum13() public {
        (bytes32[] memory commitments, bytes32 digest, bytes[] memory sigs) = _quorum();

        // Today's ML-DSA path: the registry verifies every signature in one call.
        _cool(commitments);
        uint256 g = gasleft();
        for (uint256 i = 0; i < QUORUM; ++i) {
            assertTrue(registry.verify(commitments[i], digest, sigs[i]));
        }
        uint256 inlineExec = g - gasleft();

        // Pre-verification, in two transactions
        uint256[2] memory batchTx;
        uint256[2] memory batchExec;
        uint256[3] memory bounds = [uint256(0), 7, QUORUM];
        for (uint256 b = 0; b < 2; ++b) {
            (bytes32[] memory c, bytes[] memory s) = _slice(commitments, sigs, bounds[b], bounds[b + 1]);
            _cool(commitments);
            g = gasleft();
            pre.preVerify(digest, c, s);
            batchExec[b] = g - gasleft();
            batchTx[b] = _txGas(abi.encodeCall(PreVerifiedSchemeVerifier.preVerify, (digest, c, s)), batchExec[b]);
            assertLt(batchTx[b], TX_GAS_CAP, "a pre-verification batch must fit in one transaction");
        }

        // What Core calls once the signatures are pre-verified
        _cool(commitments);
        bytes memory marker = _marker();
        g = gasleft();
        for (uint256 i = 0; i < QUORUM; ++i) {
            assertTrue(pre.verify(commitments[i], digest, marker));
        }
        uint256 preExec = g - gasleft();

        console.log("13 x registry.verify, execution:", inlineExec);
        console.log("preVerify 7, execution:", batchExec[0]);
        console.log("preVerify 7, transaction estimate:", batchTx[0]);
        console.log("preVerify 6, execution:", batchExec[1]);
        console.log("preVerify 6, transaction estimate:", batchTx[1]);
        console.log(
            "preVerify per signature, over registry.verify:", (batchExec[0] + batchExec[1] - inlineExec) / QUORUM
        );
        console.log("13 x pre.verify (marker), execution:", preExec);
        console.log("13 full signatures, bytes:", QUORUM * (1 + sigs[0].length));
        console.log("13 markers, bytes:", QUORUM * 2);
    }

    /// The 13 quorum vectors, with their keys published.
    function _quorum() internal returns (bytes32[] memory commitments, bytes32 digest, bytes[] memory sigs) {
        (WormholeMLDSA44Test.Key[] memory keys, WormholeMLDSA44Test.Vector[] memory vectors) = _load();
        commitments = new bytes32[](QUORUM);
        sigs = new bytes[](QUORUM);
        uint256 n;
        for (uint256 i = 0; i < vectors.length; ++i) {
            WormholeMLDSA44Test.Vector memory v = vectors[i];
            if (!_startsWith(v.source, "wormhole: quorum:")) continue;
            (commitments[n],) = registry.publish(keys[v.key].pk);
            if (n == 0) digest = bytes32(v.digest);
            assertEq(bytes32(v.digest), digest, "one digest");
            sigs[n] = v.sig;
            ++n;
        }
        assertEq(n, QUORUM, "quorum vectors");
    }

    function _slice(bytes32[] memory c, bytes[] memory s, uint256 from, uint256 to)
        internal
        pure
        returns (bytes32[] memory cs, bytes[] memory ss)
    {
        cs = new bytes32[](to - from);
        ss = new bytes[](to - from);
        for (uint256 i = from; i < to; ++i) {
            cs[i - from] = c[i];
            ss[i - from] = s[i];
        }
    }

    /// Marks every account a verification touches, and its storage, as cold.
    function _cool(bytes32[] memory commitments) internal {
        address[] memory blobs = new address[](commitments.length);
        for (uint256 i = 0; i < commitments.length; ++i) {
            blobs[i] = registry.preparedKey(commitments[i]);
        }
        for (uint256 i = 0; i < blobs.length; ++i) {
            vm.cool(blobs[i]);
        }
        vm.cool(address(pre));
        vm.cool(address(registry));
        vm.cool(address(verifier));
        vm.cool(helper);
    }

    /// A transaction's gas under EIP-7623: the base cost plus the larger of
    /// the standard calldata cost with execution, and the calldata floor.
    function _txGas(bytes memory data, uint256 execution) internal pure returns (uint256) {
        uint256 tokens;
        for (uint256 i = 0; i < data.length; ++i) {
            tokens += data[i] == 0 ? 1 : 4;
        }
        uint256 standard = 4 * tokens + execution;
        uint256 floor = 10 * tokens;
        return 21_000 + (standard > floor ? standard : floor);
    }

    function _startsWith(string memory s, string memory prefix) internal pure returns (bool) {
        bytes memory b = bytes(s);
        bytes memory p = bytes(prefix);
        if (b.length < p.length) return false;
        for (uint256 i = 0; i < p.length; ++i) {
            if (b[i] != p[i]) return false;
        }
        return true;
    }
}

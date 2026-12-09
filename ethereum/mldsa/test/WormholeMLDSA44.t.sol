// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

import {Test, console} from "forge-std/Test.sol";
import {MLDSA44Verifier} from "../vendor/fireblocks/src/MLDSA44Verifier.sol";
import {MLDSA44KeyRegistry} from "../src/MLDSA44KeyRegistry.sol";
import {ISchemeVerifier} from "wormhole-core/interfaces/ISchemeVerifier.sol";

contract WormholeMLDSA44Test is Test {
    // Fields in alphabetical order, as vm.parseJsonTypeArray requires.
    struct Key {
        bytes32 blobSha256;
        bytes pk;
        bool publishable;
    }

    struct Vector {
        bytes ctx;
        // For Wormhole vectors, the VAA digest that msg was derived from; else empty
        bytes digest;
        uint256 key;
        bytes msg;
        bytes sig;
        string source;
        bool valid;
    }

    string constant KEY_TYPE = "Key(bytes32 blobSha256,bytes pk,bool publishable)";
    string constant VECTOR_TYPE =
        "Vector(bytes ctx,bytes digest,uint256 key,bytes msg,bytes sig,string source,bool valid)";

    uint256 constant EIP170_LIMIT = 24576;
    uint256 constant TX_GAS_CAP = 1 << 24; // EIP-7825

    address helper;
    MLDSA44Verifier verifier;
    MLDSA44KeyRegistry registry;

    function setUp() public {
        helper = _deployRaw(vm.parseBytes(string.concat("0x", vm.readFile("vendor/fireblocks/helpers/f1600_170.hex"))));
        verifier = new MLDSA44Verifier(helper);
        registry = new MLDSA44KeyRegistry(verifier, helper);
    }

    /// Deploys `runtime` as raw contract code.
    function _deployRaw(bytes memory runtime) internal returns (address a) {
        bytes memory init = abi.encodePacked(hex"61", uint16(runtime.length), hex"80600c6000396000f3", runtime);
        assembly {
            a := create(0, add(init, 32), mload(init))
        }
        require(a != address(0) && a.code.length == runtime.length, "raw deploy failed");
    }

    function _load() internal view returns (Key[] memory keys, Vector[] memory vectors) {
        string memory json = vm.readFile("test/fixtures/vectors.json");
        keys = abi.decode(vm.parseJsonTypeArray(json, ".keys", KEY_TYPE), (Key[]));
        vectors = abi.decode(vm.parseJsonTypeArray(json, ".vectors", VECTOR_TYPE), (Vector[]));
    }

    /// Publishes every key, checking each prepared key against prepare.py.
    function _publishAll(Key[] memory keys) internal returns (address[] memory blobs) {
        blobs = new address[](keys.length);
        for (uint256 i = 0; i < keys.length; ++i) {
            if (!keys[i].publishable) {
                vm.expectRevert(MLDSA44KeyRegistry.InvalidPublicKeyLength.selector);
                registry.publish(keys[i].pk);
                continue;
            }
            (bytes32 commitment, address blob) = registry.publish(keys[i].pk);
            assertEq(commitment, keccak256(keys[i].pk), "commitment");
            assertEq(sha256(blob.code), keys[i].blobSha256, "prepared key differs from prepare.py");
            assertEq(registry.preparedKey(commitment), blob, "lookup");
            assertEq(registry.publicKey(commitment), keys[i].pk, "public key");
            blobs[i] = blob;
        }
    }

    /// A valid Wormhole vector: a SchemeMLDSA44 signature of a VAA digest.
    function _isWormholeVaa(Vector memory v) internal pure returns (bool) {
        return v.valid && v.digest.length == 32;
    }

    /// Reverting counts as not valid, as the vendored interface specifies.
    function _verify(address blob, Vector memory v) internal view returns (bool) {
        if (blob == address(0)) return false;
        try verifier.verify(blob, v.msg, v.sig) returns (bool ok) {
            return ok;
        } catch {
            return false;
        }
    }

    function test_preparedKeysMatchPrepareScript() public {
        (Key[] memory keys,) = _load();
        _publishAll(keys);
    }

    /// NIST ACVP, Wycheproof and Wormhole vectors with the empty context,
    /// which is the only context the vendored verifier supports. Vectors with
    /// other contexts still contribute their keys to the prepared-key checks.
    function test_vectors() public {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        address[] memory blobs = _publishAll(keys);
        uint256 checked;
        uint256 valid;
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (v.ctx.length != 0) continue;
            assertEq(_verify(blobs[v.key], v), v.valid, v.source);
            ++checked;
            if (v.valid) ++valid;
        }
        console.log("vectors checked:", checked, "valid:", valid);
        console.log("skipped, non-empty context:", vectors.length - checked);
    }

    /// The SchemeMLDSA44 entry point, through Core's verifier interface: the
    /// registry checks a signature of keccak256(prefix || digest).
    function test_wormholeVectors() public {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        _publishAll(keys);
        uint256 checked;
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (v.digest.length != 32) continue;
            assertEq(keccak256(abi.encodePacked(registry.VAA_DIGEST_PREFIX(), v.digest)), bytes32(v.msg), "message");
            bytes32 commitment = keccak256(keys[v.key].pk);
            assertEq(ISchemeVerifier(address(registry)).verify(commitment, bytes32(v.digest), v.sig), v.valid, v.source);
            ++checked;
        }
        assertGt(checked, 0);
    }

    function test_vaaDigestPrefix() public view {
        // The same length as the other Guardian Signer prefixes (whitepaper 0009)
        assertEq(registry.VAA_DIGEST_PREFIX(), bytes("vaa_digest_00000000000000000000000|"));
        assertEq(registry.VAA_DIGEST_PREFIX().length, bytes("query_response_0000000000000000000|").length);
    }

    function test_publishIsIdempotent() public {
        (Key[] memory keys,) = _load();
        (bytes32 c1, address b1) = registry.publish(keys[0].pk);
        uint256 g = gasleft();
        (bytes32 c2, address b2) = registry.publish(keys[0].pk);
        g -= gasleft();
        assertEq(c1, c2);
        assertEq(b1, b2);
        assertLt(g, 100_000, "republishing should only look up the key");
    }

    function test_unpublishedKeyIsNotValid() public view {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (!_isWormholeVaa(v)) continue;
            bytes32 commitment = keccak256(keys[v.key].pk);
            assertEq(registry.preparedKey(commitment), address(0));
            assertEq(registry.publicKey(commitment).length, 0);
            assertFalse(registry.verify(commitment, bytes32(v.digest), v.sig));
            return;
        }
        revert("no valid wormhole vector");
    }

    function test_changedPublicKeyIsNotReturned() public {
        (Key[] memory keys,) = _load();
        bytes memory pk = keys[0].pk;
        (bytes32 commitment,) = registry.publish(pk);
        assertEq(registry.publicKey(commitment), pk);

        // The CREATE2 address of the data contract holding 0x00 || pk
        bytes memory initCode = abi.encodePacked(hex"61052180600c6000396000f3", uint8(0), pk);
        address blob = address(
            uint160(uint256(keccak256(abi.encodePacked(bytes1(0xff), address(registry), commitment, keccak256(initCode)))))
        );
        assertEq(blob.code, abi.encodePacked(uint8(0), pk));

        bytes memory code = blob.code;
        code[code.length - 1] ^= 0x01;
        vm.etch(blob, code);
        assertEq(registry.publicKey(commitment).length, 0);
    }

    function test_changedPreparedKeyIsNotUsed() public {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (!_isWormholeVaa(v)) continue;
            (bytes32 commitment, address blob) = registry.publish(keys[v.key].pk);
            assertTrue(registry.verify(commitment, bytes32(v.digest), v.sig));

            // Replace the code at the prepared key's address with different code.
            bytes memory code = blob.code;
            code[code.length - 1] ^= 0x01;
            vm.etch(blob, code);
            assertEq(registry.preparedKey(commitment), address(0));
            assertFalse(registry.verify(commitment, bytes32(v.digest), v.sig));
            return;
        }
        revert("no valid wormhole vector");
    }

    function test_rejectsWrongHelper() public {
        address wrong = _deployRaw(hex"00");
        vm.expectRevert(MLDSA44Verifier.BadHelper.selector);
        new MLDSA44Verifier(wrong);
        vm.expectRevert(MLDSA44KeyRegistry.BadHelper.selector);
        new MLDSA44KeyRegistry(verifier, wrong);
    }

    function test_codeSizes() public view {
        console.log("verifier runtime bytes:", address(verifier).code.length);
        console.log("registry runtime bytes:", address(registry).code.length);
        assertLe(address(verifier).code.length, EIP170_LIMIT, "verifier exceeds EIP-170");
        assertLe(address(registry).code.length, EIP170_LIMIT, "registry exceeds EIP-170");
    }

    function test_gas() public {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (!_isWormholeVaa(v)) continue;
            bytes memory pk = keys[v.key].pk;

            uint256 g = gasleft();
            (bytes32 commitment, address blob) = registry.publish(pk);
            uint256 publishGas = g - gasleft();

            g = gasleft();
            bool ok = verifier.verify(blob, v.msg, v.sig);
            uint256 verifyGas = g - gasleft();
            assertTrue(ok);

            g = gasleft();
            ok = registry.verify(commitment, bytes32(v.digest), v.sig);
            uint256 registryVerifyGas = g - gasleft();
            assertTrue(ok);

            console.log("publish gas:", publishGas);
            console.log("verifier.verify gas:", verifyGas);
            console.log("registry.verify gas:", registryVerifyGas);
            assertLt(publishGas, TX_GAS_CAP, "publish must fit in one transaction");
            return;
        }
        revert("no valid wormhole vector");
    }

    /// Execution gas of verifying a quorum of a 19-Guardian set: 13 distinct
    /// keys signing one digest, verified one after another in one call. This
    /// is the measured row of the README's quorum table. It excludes calldata,
    /// the transaction base cost and VAA parsing, which the README estimates.
    function test_gasQuorum13() public {
        (Key[] memory keys, Vector[] memory vectors) = _load();
        bytes32[13] memory commitments;
        bytes32[13] memory digests;
        bytes[13] memory sigs;
        uint256 n;
        for (uint256 i = 0; i < vectors.length; ++i) {
            Vector memory v = vectors[i];
            if (!_startsWith(v.source, "wormhole: quorum:")) continue;
            (commitments[n],) = registry.publish(keys[v.key].pk);
            digests[n] = bytes32(v.digest);
            sigs[n] = v.sig;
            ++n;
        }
        assertEq(n, 13, "quorum vectors");
        for (uint256 i = 1; i < 13; ++i) {
            assertEq(digests[i], digests[0], "one digest");
            assertTrue(commitments[i] != commitments[i - 1], "distinct keys");
        }

        uint256 g = gasleft();
        for (uint256 i = 0; i < 13; ++i) {
            assertTrue(registry.verify(commitments[i], digests[i], sigs[i]));
        }
        uint256 used = g - gasleft();

        console.log("13 registry.verify calls, execution gas:", used);
        console.log("per signature:", used / 13);
        console.log("left under the EIP-7825 cap:", TX_GAS_CAP - used);
        assertLt(used, TX_GAS_CAP);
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

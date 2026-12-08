// SPDX-License-Identifier: MIT
// Derived from vendor/fireblocks/src/MLDSA44Verifier.sol
// (fireblocks-labs/evm-ml-dsa-verifier at cca262b537a5ac2ee55efb427e5c61de0308e566,
// Copyright (c) 2026 Fireblocks Ltd., MIT; see vendor/fireblocks/LICENSE).
//
// Changes from the original:
//   * The context string is no longer fixed to empty. verify() uses
//     SchemeMLDSA44's context "wormhole_vaa" over a 32-byte VAA digest.
//   * _verify() and _computeMu() take the formatted message M' instead of M,
//     so that tests can check other contexts through _verify() (the original
//     runtime is within 544 bytes of the EIP-170 limit, which leaves no room
//     for a second public entry point).
//   * Shared constants moved to MLDSA44PreparedKey.sol.
// The arithmetic, decoding and hashing are unchanged and come from the
// vendored files.
pragma solidity ^0.8.25;

import {shake256Fast170, shake256Batch170} from "../vendor/fireblocks/src/FastKeccak170.sol";
import {
    unpackHFast,
    unpackZPacked,
    useHintSwar,
    sampleInBallPacked,
    matvecRow
} from "../vendor/fireblocks/src/Decode.sol";
import {nttFwV3, nttFwTable} from "../vendor/fireblocks/src/Ntt.sol";
import {nttInvV3, nttInvTable} from "../vendor/fireblocks/src/InvNtt.sol";
import {F1600_CODEHASH, MLDSA44_SIG_SIZE, PK_SIZE, PK_T1_OFF, PK_A_OFF} from "./MLDSA44PreparedKey.sol";

/// @title  WormholeMLDSA44Verifier: FIPS 204 ML-DSA-44 verification for SchemeMLDSA44
/// @notice Implements ML-DSA.Verify (FIPS 204 Algorithm 3) for ML-DSA-44, pure
///         mode (not HashML-DSA). The public key is passed as the address of a
///         prepared key (see MLDSA44PreparedKey.sol), normally obtained from
///         MLDSA44KeyRegistry, which derives it on-chain from the 1,312-byte key.
/// @dev    UNAUDITED. The verifier trusts that pkBlob holds the prepared form of
///         a genuine key; it cannot check that itself. Look keys up through
///         MLDSA44KeyRegistry, which guarantees it.
contract WormholeMLDSA44Verifier {
    /// @dev Address of the Keccak-f[1600] helper, bound by F1600_CODEHASH.
    address private immutable F1600;

    error BadHelper(); // helper account's code hash does not match F1600_CODEHASH

    /// @param f1600Helper address of the deployed Keccak-f[1600] helper.
    // The code hash check also rules out the zero address.
    // forge-lint: disable-next-line(missing-zero-check)
    constructor(address f1600Helper) {
        if (f1600Helper.codehash != F1600_CODEHASH) revert BadHelper();
        F1600 = f1600Helper;
    }

    /// @notice Verifies a SchemeMLDSA44 signature: FIPS 204 pure ML-DSA-44 over
    ///         the 32-byte VAA digest with context "wormhole_vaa", i.e.
    ///         M' = 0x00 || 0x0c || "wormhole_vaa" || digest.
    /// @param pkBlob    address of the signer's prepared key
    /// @param digest    the VAA signing digest, keccak256(keccak256(body))
    /// @param signature 2,420-byte FIPS 204 signature
    /// @return true iff the signature is valid. A revert also means not valid.
    function verify(address pkBlob, bytes32 digest, bytes calldata signature) external view returns (bool) {
        if (F1600.codehash != F1600_CODEHASH) revert BadHelper();
        return _verify(pkBlob, abi.encodePacked(bytes2(0x000c), "wormhole_vaa", digest), signature);
    }

    /// FIPS 204 Algorithm 8 (ML-DSA.Verify_internal) on the formatted message
    /// M' = 0x00 || len(ctx) || ctx || M, with (tr, t1hat, Ahat) precomputed
    /// into the prepared key.
    function _verify(address pkPtr, bytes memory mPrime, bytes calldata sig) internal view returns (bool) {
        // sigDecode (FIPS 204 Alg. 27): fixed 2420-byte encoding for ML-DSA-44.
        if (sig.length != MLDSA44_SIG_SIZE) return false;

        if (!_pkSizeOk(pkPtr)) return false;

        // h = HintBitUnpack(sig[2336:2420]) with ALL of FIPS 204's validity
        // conditions (monotone indices, count bounds, zero padding); total
        // weight must not exceed omega = 80.
        uint256[4] memory hMasks;
        {
            bool hOk;
            uint256 hWeight;
            (hOk, hMasks, hWeight) = unpackHFast(sig[2336:2420]);
            if (!hOk || hWeight > 80) return false;
        }
        // z = sigDecode(sig[32:2336]) with the STRICT norm check
        // ||z||inf < gamma1 - beta (FIPS 204 Alg. 3 step; strict inequality).
        uint256[][] memory zp;
        {
            bool normOk;
            (zp, normOk) = unpackZPacked(sig[32:2336]);
            if (!normOk) return false;
        }

        bytes memory mu = _computeMu(pkPtr, mPrime);

        uint256[][] memory r = _wPrimeRows(pkPtr, bytes32(sig[0:32]), zp);

        bytes memory w1 = useHintSwar(hMasks, r);

        return _finalHash(mu, w1) == bytes32(sig[0:32]);
    }

    /// The prepared key's code size is checked EXACTLY up front, because
    /// EXTCODECOPY zero-pads silently: any absent, truncated or oversized key
    /// fails closed.
    function _pkSizeOk(address pkPtr) private view returns (bool pkOk) {
        assembly ("memory-safe") {
            // deployed code is 0x00 || payload (EIP-3541), payload at offset 1
            if eq(extcodesize(pkPtr), add(PK_SIZE, 1)) { pkOk := 1 }
        }
    }

    /// mu = SHAKE256(tr || M', 64), where tr is the payload's first 64 bytes.
    /// The helper's batched entry point cannot take an 800-byte input; that
    /// length falls back to the lane-level sponge, which is bit-identical.
    function _computeMu(address pkPtr, bytes memory mPrime) private view returns (bytes memory mu) {
        bytes memory muIn = new bytes(64 + mPrime.length);
        assembly ("memory-safe") {
            let d := add(muIn, 32)
            extcodecopy(pkPtr, d, 1, 64)
            mcopy(add(d, 64), add(mPrime, 32), mload(mPrime))
        }
        mu = muIn.length == 800 ? shake256Fast170(muIn, 64, F1600) : shake256Batch170(muIn, 64, F1600);
    }

    /// w'approx = NTT^-1(Ahat o NTT(z) - NTT(c) o t1hat), row by row.
    /// Unchanged from the original; see vendor/fireblocks/src/MLDSA44Verifier.sol
    /// for the bounds each step relies on.
    function _wPrimeRows(address pkPtr, bytes32 cTilde, uint256[][] memory zp)
        private
        view
        returns (uint256[][] memory r)
    {
        uint256[] memory ntProf = new uint256[](10);
        uint256 fwT = nttFwTable();
        uint256 invT = nttInvTable();

        uint256[] memory cHat = nttFwV3(sampleInBallPacked(cTilde, F1600), ntProf, fwT);

        for (uint256 j = 0; j < 4; ++j) {
            zp[j] = nttFwV3(zp[j], ntProf, fwT);
        }

        // reused 5,120-byte scratch: A row i (4,096 B) || t1hat row i (1,024 B)
        uint256 scratch;
        assembly ("memory-safe") {
            scratch := mload(0x40)
            mstore(0x40, add(scratch, 0x1400))
        }
        r = new uint256[][](4);
        for (uint256 i = 0; i < 4; ++i) {
            assembly ("memory-safe") {
                extcodecopy(pkPtr, scratch, add(1, add(PK_A_OFF, shl(12, i))), 0x1000)
                extcodecopy(pkPtr, add(scratch, 0x1000), add(1, add(PK_T1_OFF, shl(10, i))), 0x400)
            }
            uint256[] memory acc = matvecRow(scratch, zp, cHat, scratch + 0x1000);
            nttInvV3(acc, ntProf, invT);
            r[i] = acc;
        }
    }

    /// cTilde' = SHAKE256(mu || w1Encode(w1'), 32)
    function _finalHash(bytes memory mu, bytes memory w1) private view returns (bytes32 cPrime) {
        bytes memory fin;
        assembly ("memory-safe") {
            fin := mload(0x40)
            mstore(fin, 832)
            mstore(0x40, add(fin, 0x360))
            mcopy(add(fin, 32), add(mu, 32), 64)
            mcopy(add(fin, 96), add(w1, 32), 768)
        }
        bytes memory ct2 = shake256Batch170(fin, 32, F1600);
        assembly ("memory-safe") {
            cPrime := mload(add(ct2, 32))
        }
    }
}

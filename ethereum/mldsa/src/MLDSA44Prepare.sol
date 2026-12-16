// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

import {f1600Fast170, shake256Batch170} from "../vendor/fireblocks/src/FastKeccak170.sol";
import {PK_T1_OFF, PK_A_OFF} from "./MLDSA44PreparedKey.sol";

// On-chain equivalent of vendor/fireblocks/prepare/prepare.py: derives the
// prepared form of a 1,312-byte ML-DSA-44 public key (see MLDSA44PreparedKey.sol).
//
// This runs once per key, so it favours being easy to check against FIPS 204
// over gas: one coefficient per word, canonical (< q) values throughout, and
// the textbook NTT. Only the Keccak-f[1600] permutation comes from the
// vendored helper.

uint256 constant PREPARE_Q = 8380417;

/// @dev Byte-reverses a 64-bit value (Keccak lanes are little-endian).
function _bswap64(uint256 v) pure returns (uint256 r) {
    assembly ("memory-safe") {
        r := or(shl(8, and(v, 0x00ff00ff00ff00ff)), and(shr(8, v), 0x00ff00ff00ff00ff))
        r := or(shl(16, and(r, 0x0000ffff0000ffff)), and(shr(16, r), 0x0000ffff0000ffff))
        r := or(shl(32, and(r, 0x00000000ffffffff)), shr(32, r))
    }
}

/// @dev zetas[k] = 1753^brv8(k) mod q, the constants of FIPS 204 Algorithm 41.
function _zetaTable() pure returns (uint256[256] memory zetas) {
    assembly ("memory-safe") {
        let pw := 1
        for { let k := 0 } lt(k, 256) { k := add(k, 1) } {
            // zetas[brv8(k)] = 1753^k, since brv8 is its own inverse
            let b := or(shr(4, and(k, 0xf0)), shl(4, and(k, 0x0f)))
            b := or(shr(2, and(b, 0xcc)), shl(2, and(b, 0x33)))
            b := or(shr(1, and(b, 0xaa)), shl(1, and(b, 0x55)))
            mstore(add(zetas, shl(5, b)), pw)
            pw := mulmod(pw, 1753, PREPARE_Q)
        }
    }
}

/// @dev FIPS 204 Algorithm 41 (NTT), in place. Inputs and outputs are below q.
function _ntt(uint256[256] memory w, uint256[256] memory zetas) pure {
    assembly ("memory-safe") {
        let m := 0
        for { let len := 128 } gt(len, 0) { len := shr(1, len) } {
            let off := shl(5, len)
            for { let start := 0 } lt(start, 256) { start := add(start, shl(1, len)) } {
                m := add(m, 1)
                let z := mload(add(zetas, shl(5, m)))
                let p := add(w, shl(5, start))
                for { let end := add(p, off) } lt(p, end) { p := add(p, 32) } {
                    let t := mulmod(z, mload(add(p, off)), PREPARE_Q)
                    let a := mload(p)
                    mstore(add(p, off), addmod(a, sub(PREPARE_Q, t), PREPARE_Q))
                    mstore(p, addmod(a, t, PREPARE_Q))
                }
            }
        }
    }
}

/// @dev Writes a poly as 32 words of 8 x 32-bit coefficients (prepare.py's
///      compact32) at memory address dst.
function _packCompact32(uint256[256] memory a, uint256 dst) pure {
    assembly ("memory-safe") {
        for { let w := 0 } lt(w, 32) { w := add(w, 1) } {
            let src := add(a, shl(8, w)) // 8 coefficients = 256 bytes per word
            let word := 0
            for { let s := 0 } lt(s, 8) { s := add(s, 1) } {
                word := or(word, shl(shl(5, s), mload(add(src, shl(5, s)))))
            }
            mstore(add(dst, shl(5, w)), word)
        }
    }
}

/// @dev Row i of t1 scaled by 2^13 (pkDecode, FIPS 204 Algorithm 23): 256
///      10-bit coefficients packed little-endian, 5 bytes per 4 coefficients.
///      (2^10 - 1) * 2^13 = q - 1, so no reduction is needed.
function _decodeT1Row(bytes calldata pk, uint256 i, uint256[256] memory out) pure {
    assembly ("memory-safe") {
        let base := add(pk.offset, add(32, mul(320, i)))
        for { let g := 0 } lt(g, 64) { g := add(g, 1) } {
            let w := calldataload(add(base, mul(5, g)))
            let v :=
                or(
                    or(byte(0, w), shl(8, byte(1, w))),
                    or(or(shl(16, byte(2, w)), shl(24, byte(3, w))), shl(32, byte(4, w)))
                )
            let dst := add(out, shl(7, g)) // 4 coefficients = 128 bytes
            mstore(dst, shl(13, and(v, 0x3ff)))
            mstore(add(dst, 32), shl(13, and(shr(10, v), 0x3ff)))
            mstore(add(dst, 64), shl(13, and(shr(20, v), 0x3ff)))
            mstore(add(dst, 96), shl(13, and(shr(30, v), 0x3ff)))
        }
    }
}

/// @dev RejNTTPoly(rho || j || i) (FIPS 204 Algorithm 30), with SHAKE128
///      (rate 168 bytes = 21 lanes) built on the helper's raw permutation.
/// @param rhoLanes rho as four little-endian 64-bit lanes
/// @param buf      scratch of at least 192 bytes for one squeezed block
function _rejNttPoly(
    uint256[4] memory rhoLanes,
    uint256 j,
    uint256 i,
    address helper,
    uint256[25] memory st,
    uint256 buf,
    uint256[256] memory out
) view {
    // Absorb the 34-byte seed in one block: rho in lanes 0..3, then j and i,
    // then SHAKE's 0x1F padding at byte 34 and the final 0x80 at byte 167.
    for (uint256 k = 0; k < 25; ++k) {
        st[k] = 0;
    }
    st[0] = rhoLanes[0];
    st[1] = rhoLanes[1];
    st[2] = rhoLanes[2];
    st[3] = rhoLanes[3];
    st[4] = j | (i << 8) | (0x1f << 16);
    st[20] = 0x80 << 56;
    f1600Fast170(st, helper);

    uint256 count = 0;
    while (true) {
        // Squeeze one 168-byte block into buf, in stream byte order.
        for (uint256 k = 0; k < 21; ++k) {
            uint256 lane = _bswap64(st[k]);
            assembly ("memory-safe") {
                mstore(add(buf, shl(3, k)), shl(192, lane))
            }
        }
        // 168 bytes are exactly 56 three-byte candidates.
        assembly ("memory-safe") {
            for { let t := 0 } and(lt(t, 168), lt(count, 256)) { t := add(t, 3) } {
                let v := shr(232, mload(add(buf, t))) // b0 || b1 || b2
                let c := or(or(shr(16, v), and(v, 0xff00)), shl(16, and(v, 0x7f)))
                if lt(c, PREPARE_Q) {
                    mstore(add(out, shl(5, count)), c)
                    count := add(count, 1)
                }
            }
        }
        if (count == 256) break;
        f1600Fast170(st, helper);
    }
}

/// @notice Writes the 20,545-byte prepared key of a 1,312-byte public key at
///         memory address dst (which must be zeroed, for the 0x00 prefix).
/// @dev    The caller checks pk.length == 1312.
function prepareMLDSA44Key(bytes calldata pk, address helper, uint256 dst) view {
    // tr = SHAKE256(pk, 64), at code offset 1.
    bytes memory tr = shake256Batch170(pk, 64, helper);
    assembly ("memory-safe") {
        mcopy(add(dst, 1), add(tr, 32), 64)
    }

    uint256[256] memory zetas = _zetaTable();
    uint256[256] memory poly;

    // t1hat = NTT(2^13 * t1), 4 rows.
    for (uint256 i = 0; i < 4; ++i) {
        _decodeT1Row(pk, i, poly);
        _ntt(poly, zetas);
        _packCompact32(poly, dst + 1 + PK_T1_OFF + (i << 10));
    }

    // Ahat[i][j] = RejNTTPoly(rho || j || i), row-major.
    uint256[4] memory rhoLanes;
    {
        uint256 rho;
        assembly ("memory-safe") {
            rho := calldataload(pk.offset)
        }
        rhoLanes[0] = _bswap64(rho >> 192);
        rhoLanes[1] = _bswap64((rho >> 128) & 0xffffffffffffffff);
        rhoLanes[2] = _bswap64((rho >> 64) & 0xffffffffffffffff);
        rhoLanes[3] = _bswap64(rho & 0xffffffffffffffff);
    }
    uint256[25] memory st;
    bytes memory buf = new bytes(192);
    uint256 bufPtr;
    assembly ("memory-safe") {
        bufPtr := add(buf, 32)
    }
    for (uint256 i = 0; i < 4; ++i) {
        for (uint256 j = 0; j < 4; ++j) {
            _rejNttPoly(rhoLanes, j, i, helper, st, bufPtr, poly);
            _packCompact32(poly, dst + 1 + PK_A_OFF + (((i << 2) | j) << 10));
        }
    }
}

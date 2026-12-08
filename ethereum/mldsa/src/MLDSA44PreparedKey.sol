// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

// Layout of a prepared ML-DSA-44 public key, shared by the verifier and the
// registry. It is the layout of vendor/fireblocks/prepare/prepare.py.
//
// The prepared key is deployed as contract code:
//
//   [    0 ..     1)  0x00 (EIP-3541: code must not start with 0xEF)
//   [    1 ..    65)  tr    = SHAKE256(pk, 64)
//   [   65 ..  4161)  t1hat = NTT(2^13 * t1), 4 polys, 32 words each
//   [ 4161 .. 20545)  Ahat  = ExpandA(rho), NTT domain, 16 polys row-major i*4+j
//
// Each poly is 32 words; word w holds coefficients 8w..8w+7, coefficient 8w+s
// at bit offset 32*s, serialized big-endian. Every coefficient is below q.

/// @dev Size of the 1,312-byte FIPS 204 ML-DSA-44 public key (pkEncode).
uint256 constant MLDSA44_PK_SIZE = 1312;

/// @dev Size of the 2,420-byte FIPS 204 ML-DSA-44 signature (sigEncode).
uint256 constant MLDSA44_SIG_SIZE = 2420;

/// @dev Size of a prepared key's code, including the 0x00 prefix.
uint256 constant PREPARED_KEY_CODE_SIZE = 20545;

/// @dev Size of a prepared key's payload, after the 0x00 prefix.
uint256 constant PK_SIZE = 20544;

/// @dev Payload offset of t1hat.
uint256 constant PK_T1_OFF = 64;

/// @dev Payload offset of Ahat.
uint256 constant PK_A_OFF = 4160;

/// @dev keccak256 of the vendored Keccak-f[1600] helper runtime
///      (vendor/fireblocks/helpers/f1600_170.hex). Contracts that call the
///      helper bind it by this code hash, not by address.
bytes32 constant F1600_CODEHASH = 0x4afb4435879cdf8e50474c7aab2bc3a679caed432550ad6dba64f509309a817b;

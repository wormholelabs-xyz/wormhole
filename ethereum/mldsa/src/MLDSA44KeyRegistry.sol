// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

import {WormholeMLDSA44Verifier} from "./WormholeMLDSA44Verifier.sol";
import {prepareMLDSA44Key} from "./MLDSA44Prepare.sol";
import {F1600_CODEHASH, MLDSA44_PK_SIZE, PREPARED_KEY_CODE_SIZE} from "./MLDSA44PreparedKey.sol";

/// @title  MLDSA44KeyRegistry: prepared ML-DSA-44 keys, stored by commitment
/// @notice Anyone may publish a 1,312-byte ML-DSA-44 public key. The registry
///         derives its prepared form on-chain, deploys it as a data contract
///         and stores it under the key's commitment, keccak256(pk), which is
///         the SchemeMLDSA44 commitment in GuardianSetUpgradeV2. A Guardian Set
///         refers to keys only by commitment, so publishing a key authorizes
///         nothing: it only makes a committed key usable, and a key kept
///         across Guardian Sets is published once.
/// @dev    UNAUDITED. Keys are not checked for degeneracy (see the README):
///         a Guardian Set's keys are vetted by the Guardians that sign it.
contract MLDSA44KeyRegistry {
    struct PreparedKey {
        address blob;
        bytes32 codehash;
    }

    /// @notice The verifier that verify() uses.
    WormholeMLDSA44Verifier public immutable verifier;

    /// @dev Address of the Keccak-f[1600] helper, bound by F1600_CODEHASH.
    address private immutable F1600;

    mapping(bytes32 => PreparedKey) private _preparedKeys;

    event KeyPublished(bytes32 indexed commitment, address blob);

    error BadHelper(); // helper account's code hash does not match F1600_CODEHASH
    error InvalidPublicKeyLength();
    error DeployFailed();

    // The code hash check also rules out the zero address.
    // forge-lint: disable-next-line(missing-zero-check)
    constructor(WormholeMLDSA44Verifier verifier_, address f1600Helper) {
        if (f1600Helper.codehash != F1600_CODEHASH) revert BadHelper();
        verifier = verifier_;
        F1600 = f1600Helper;
    }

    /// @notice Publishes a public key. Publishing a key again is a no-op.
    /// @param  pk the 1,312-byte FIPS 204 ML-DSA-44 public key (pkEncode)
    /// @return commitment keccak256(pk)
    /// @return blob the address of the prepared key
    function publish(bytes calldata pk) external returns (bytes32 commitment, address blob) {
        // FIPS 204 requires rejecting keys of any other length. Accepting a
        // longer one and truncating it would let two encodings share a key.
        if (pk.length != MLDSA44_PK_SIZE) revert InvalidPublicKeyLength();
        if (F1600.codehash != F1600_CODEHASH) revert BadHelper();

        commitment = keccak256(pk);
        blob = _preparedKeys[commitment].blob;
        if (blob != address(0)) return (commitment, blob);

        // Init code: a 12-byte constructor that returns the 20,545 bytes after
        // it as the runtime code:
        //   PUSH2 0x5041 DUP1 PUSH1 0x0c PUSH1 0 CODECOPY PUSH1 0 RETURN
        bytes memory initCode = new bytes(12 + PREPARED_KEY_CODE_SIZE);
        uint256 code;
        assembly ("memory-safe") {
            let p := add(initCode, 32)
            mstore(p, or(mload(p), shl(160, 0x61504180600c6000396000f3)))
            code := add(p, 12)
        }
        prepareMLDSA44Key(pk, F1600, code);

        bytes32 codehash;
        assembly ("memory-safe") {
            codehash := keccak256(code, PREPARED_KEY_CODE_SIZE)
            blob := create2(0, add(initCode, 32), mload(initCode), commitment)
        }
        if (blob == address(0) || blob.codehash != codehash) revert DeployFailed();

        _preparedKeys[commitment] = PreparedKey(blob, codehash);
        // The only external calls are to the code-hash-bound helper and the
        // CREATE2 of the prepared key, whose init code is fixed above.
        // forge-lint: disable-next-line(reentrancy-events)
        emit KeyPublished(commitment, blob);
    }

    /// @notice The prepared key for a commitment, or address(0) if none has
    ///         been published. The code at the address is checked against the
    ///         code hash recorded at publication on every lookup.
    function preparedKey(bytes32 commitment) public view returns (address blob) {
        PreparedKey memory k = _preparedKeys[commitment];
        if (k.blob == address(0) || k.blob.codehash != k.codehash) return address(0);
        return k.blob;
    }

    /// @notice Verifies a SchemeMLDSA44 signature by the key with the given
    ///         commitment. False if the key has not been published.
    function verify(bytes32 commitment, bytes32 digest, bytes calldata signature) external view returns (bool) {
        address blob = preparedKey(commitment);
        if (blob == address(0)) return false;
        return verifier.verify(blob, digest, signature);
    }
}

// SPDX-License-Identifier: Apache 2
pragma solidity ^0.8.25;

import {ISchemeVerifier} from "wormhole-core/interfaces/ISchemeVerifier.sol";
import {IMLDSAVerifier} from "../vendor/fireblocks/src/IMLDSAVerifier.sol";
import {prepareMLDSA44Key} from "./MLDSA44Prepare.sol";
import {F1600_CODEHASH, MLDSA44_PK_SIZE, PREPARED_KEY_CODE_SIZE} from "./MLDSA44PreparedKey.sol";

/// @title  MLDSA44KeyRegistry: ML-DSA-44 keys, stored by commitment
/// @notice Anyone may publish a 1,312-byte ML-DSA-44 public key. The registry
///         stores the key, derives its prepared form on-chain, deploys both
///         as data contracts and stores them under the key's commitment,
///         keccak256(pk), which is the SchemeMLDSA44 commitment in
///         GuardianSetUpgradeV2. A Guardian Set refers to keys only by
///         commitment, so publishing a key authorizes nothing: it only makes
///         a committed key usable, and a key kept across Guardian Sets is
///         published once.
///
///         It is the SchemeMLDSA44 verifier for Core (ISchemeVerifier), and
///         the source of full public keys for Guardians (publicKey()).
/// @dev    UNAUDITED. Keys are not checked for degeneracy (see the README):
///         a Guardian Set's keys are vetted by the Guardians that sign it.
contract MLDSA44KeyRegistry is ISchemeVerifier {
    struct PreparedKey {
        address blob;
        bytes32 codehash;
        // Data contract holding 0x00 || pk
        address publicKey;
    }

    /// @notice The prefix of a SchemeMLDSA44 VAA signature: Guardians sign
    ///         keccak256(VAA_DIGEST_PREFIX || digest), with the empty context
    ///         string (see whitepapers 0009 and 0018).
    bytes public constant VAA_DIGEST_PREFIX = "vaa_digest_00000000000000000000000|";

    /// @notice The verifier that verify() uses: the vendored, unmodified
    ///         MLDSA44Verifier, which verifies with the empty context string.
    IMLDSAVerifier public immutable verifier;

    /// @dev Address of the Keccak-f[1600] helper, bound by F1600_CODEHASH.
    address private immutable F1600;

    mapping(bytes32 => PreparedKey) private _preparedKeys;

    event KeyPublished(bytes32 indexed commitment, address preparedKey, address publicKey);

    error BadHelper(); // helper account's code hash does not match F1600_CODEHASH
    error InvalidPublicKeyLength();
    error DeployFailed();

    // The code hash check also rules out the zero address.
    // forge-lint: disable-next-line(missing-zero-check)
    constructor(IMLDSAVerifier verifier_, address f1600Helper) {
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

        address publicKeyBlob = _deployPublicKey(pk, commitment);

        _preparedKeys[commitment] = PreparedKey(blob, codehash, publicKeyBlob);
        // The only external calls are to the code-hash-bound helper and the
        // CREATE2s of the data contracts, whose init code is fixed here.
        // forge-lint: disable-next-line(reentrancy-events)
        emit KeyPublished(commitment, blob, publicKeyBlob);
    }

    /// @dev Deploys 0x00 || pk as code. The 0x00 prefix keeps a key that
    ///      starts with 0xEF deployable (EIP-3541), as for the prepared key.
    function _deployPublicKey(bytes calldata pk, bytes32 salt) private returns (address a) {
        // A 12-byte constructor that returns the 1,313 bytes after it:
        //   PUSH2 0x0521 DUP1 PUSH1 0x0c PUSH1 0 CODECOPY PUSH1 0 RETURN
        bytes memory initCode = abi.encodePacked(hex"61052180600c6000396000f3", uint8(0), pk);
        assembly ("memory-safe") {
            a := create2(0, add(initCode, 32), mload(initCode), salt)
        }
        if (a == address(0)) revert DeployFailed();
    }

    /// @notice The full public key with this commitment, or empty if none
    ///         has been published. The key is checked against the commitment
    ///         on every lookup, so callers need not trust the registry's
    ///         storage, but should still check it against the Guardian Set's
    ///         commitment they read from Core.
    function publicKey(bytes32 commitment) external view returns (bytes memory pk) {
        address a = _preparedKeys[commitment].publicKey;
        if (a == address(0)) return "";
        pk = new bytes(MLDSA44_PK_SIZE);
        assembly ("memory-safe") {
            extcodecopy(a, add(pk, 32), 1, MLDSA44_PK_SIZE)
        }
        if (keccak256(pk) != commitment) return "";
    }

    /// @notice The prepared key for a commitment, or address(0) if none has
    ///         been published. The code at the address is checked against the
    ///         code hash recorded at publication on every lookup.
    function preparedKey(bytes32 commitment) public view returns (address blob) {
        // Read only the fields needed, not publicKey's slot.
        PreparedKey storage k = _preparedKeys[commitment];
        blob = k.blob;
        if (blob == address(0) || blob.codehash != k.codehash) return address(0);
    }

    /// @notice Verifies a SchemeMLDSA44 signature of the VAA digest `digest`
    ///         by the key with the given commitment. False if the key has not
    ///         been published.
    function verify(bytes32 commitment, bytes32 digest, bytes calldata signature)
        external
        view
        override
        returns (bool)
    {
        address blob = preparedKey(commitment);
        if (blob == address(0)) return false;
        bytes32 message = keccak256(abi.encodePacked(VAA_DIGEST_PREFIX, digest));
        return verifier.verify(blob, abi.encodePacked(message), signature);
    }
}

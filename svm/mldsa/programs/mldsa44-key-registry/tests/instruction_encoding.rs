//! Host tests of instruction encoding and the key commitment.

mod common;

use common::{decode_prefixed_hex, load_fixture_set};
use solana_ml_dsa::ml_dsa_44::{PUBLIC_KEY_LEN, SIGNATURE_LEN};
use wormhole_mldsa44_key_registry::{
    error::KeyRegistryError,
    instruction::{
        KeyRegistryInstruction, VAA_DIGEST_LEN, VaaDigest, encode_allocate_prepared_key_account,
        encode_prepare_published_key, encode_verify_digest_signature,
    },
    state::{KEY_COMMITMENT_LEN, KeyCommitment},
};

fn check_rejects_length_off_by_one(exact_instruction_data: &[u8]) {
    for data_len in [
        exact_instruction_data.len() - 1,
        exact_instruction_data.len() + 1,
    ] {
        let mut instruction_data = exact_instruction_data.to_vec();
        instruction_data.resize(data_len, 0);
        assert_eq!(
            KeyRegistryInstruction::from_instruction_data(&instruction_data).err(),
            Some(KeyRegistryError::InstructionDataLengthMismatch),
            "length {data_len}"
        );
    }
}

#[test]
fn allocate_round_trips_at_exact_length() {
    let commitment = KeyCommitment::from_bytes([0x11; KEY_COMMITMENT_LEN]);
    let instruction_data = encode_allocate_prepared_key_account(&commitment);
    assert_eq!(instruction_data.len(), 1 + KEY_COMMITMENT_LEN);
    assert!(matches!(
        KeyRegistryInstruction::from_instruction_data(&instruction_data),
        Ok(KeyRegistryInstruction::AllocatePreparedKeyAccount { commitment: decoded }) if decoded == commitment
    ));
    check_rejects_length_off_by_one(&instruction_data);
}

#[test]
fn prepare_round_trips_at_exact_length() {
    let public_key = [0x22; PUBLIC_KEY_LEN];
    let instruction_data = encode_prepare_published_key(&public_key);
    assert_eq!(instruction_data.len(), 1 + PUBLIC_KEY_LEN);
    assert!(matches!(
        KeyRegistryInstruction::from_instruction_data(&instruction_data),
        Ok(KeyRegistryInstruction::PreparePublishedKey { public_key: decoded }) if decoded.as_bytes() == &public_key
    ));
    check_rejects_length_off_by_one(&instruction_data);
}

#[test]
fn verify_round_trips_at_exact_length() {
    let commitment = KeyCommitment::from_bytes([0x33; KEY_COMMITMENT_LEN]);
    let digest = VaaDigest::from_bytes([0x44; VAA_DIGEST_LEN]);
    let signature = [0x55; SIGNATURE_LEN];
    let instruction_data = encode_verify_digest_signature(&commitment, &digest, &signature);
    assert_eq!(
        instruction_data.len(),
        1 + KEY_COMMITMENT_LEN + VAA_DIGEST_LEN + SIGNATURE_LEN
    );
    assert!(matches!(
        KeyRegistryInstruction::from_instruction_data(&instruction_data),
        Ok(KeyRegistryInstruction::VerifyDigestSignature { commitment: decoded_commitment, digest: decoded_digest, signature: decoded_signature })
            if decoded_commitment == commitment && decoded_digest == digest && decoded_signature.as_ref() == signature.as_slice()
    ));
    check_rejects_length_off_by_one(&instruction_data);
}

#[test]
fn rejects_empty_instruction_data_and_unknown_tag() {
    assert_eq!(
        KeyRegistryInstruction::from_instruction_data(&[]).err(),
        Some(KeyRegistryError::InstructionDataLengthMismatch)
    );
    assert_eq!(
        KeyRegistryInstruction::from_instruction_data(&[3]).err(),
        Some(KeyRegistryError::UnknownInstructionTag)
    );
}

/// Expected value from Foundry `cast keccak` over the same key bytes.
#[test]
fn key_commitment_matches_independent_keccak256_of_go_key_0() {
    let go_key_0 = load_fixture_set("wormhole_vectors.json").public_keys[0].clone();
    let expected_commitment =
        decode_prefixed_hex("0x72f5130e9a7bf08750ce5f33db2355b99bc6bd61268408be0a6437ab5831df2d");
    let commitment = KeyCommitment::of_public_key(&go_key_0.try_into().expect("1,312-byte key"));
    assert_eq!(
        commitment.as_bytes().as_slice(),
        expected_commitment.as_slice()
    );
}

/// Go derives `msg` as keccak256(VAA prefix ‖ digest) for every Wormhole vector.
#[test]
fn prefixed_vaa_digest_matches_go_message_for_every_wormhole_vector() {
    let mut checked_vector_count = 0;
    for file_name in ["wormhole_vectors.json", "vectors.json"] {
        for vector in load_fixture_set(file_name)
            .vectors
            .iter()
            .filter(|vector| !vector.vaa_digest.is_empty())
        {
            let digest = VaaDigest::from_bytes(
                vector
                    .vaa_digest
                    .as_slice()
                    .try_into()
                    .expect("32-byte digest"),
            );
            assert_eq!(
                digest.to_prefixed_digest().as_bytes().as_slice(),
                vector.message.as_slice(),
                "{}",
                vector.description
            );
            checked_vector_count += 1;
        }
    }
    assert_eq!(checked_vector_count, 28 + 28);
}

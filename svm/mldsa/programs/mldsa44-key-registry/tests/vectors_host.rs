//! The pinned `solana-ml-dsa` crate, in FIPS 204 SHAKE mode, against the EVM fixtures.

mod common;

use common::{FixtureVector, load_fixture_set};
use solana_ml_dsa::ml_dsa_44::{Signature, VerifyingKey};

/// `None` when an encoding has the wrong length; FIPS 204 rejects such inputs.
fn verify_with_compact_and_prepared_key(vector: &FixtureVector) -> Option<(bool, bool)> {
    let public_key = VerifyingKey::<false>::from_slice(&vector.public_key).ok()?;
    let signature = Signature::from_slice(&vector.signature).ok()?;
    let compact_accepts = public_key
        .verify_with_context(&vector.message, &vector.context, &signature)
        .is_ok();
    let prepared_accepts = public_key
        .prepare()
        .verify_with_context(&vector.message, &vector.context, &signature)
        .is_ok();
    Some((compact_accepts, prepared_accepts))
}

fn check_fixture_file_matches_expected_validity(file_name: &str, expected_vector_count: usize) {
    let fixtures = load_fixture_set(file_name);
    assert_eq!(fixtures.vectors.len(), expected_vector_count);
    for vector in &fixtures.vectors {
        match verify_with_compact_and_prepared_key(vector) {
            Some((compact_accepts, prepared_accepts)) => {
                assert_eq!(
                    compact_accepts, vector.expected_valid,
                    "compact key: {}",
                    vector.description
                );
                assert_eq!(
                    prepared_accepts, vector.expected_valid,
                    "prepared key: {}",
                    vector.description
                );
            }
            None => assert!(
                !vector.expected_valid,
                "wrong-length encoding marked valid: {}",
                vector.description
            ),
        }
    }
}

#[test]
fn pinned_crate_matches_evm_vectors() {
    check_fixture_file_matches_expected_validity("vectors.json", 253);
}

#[test]
fn pinned_crate_matches_go_wormhole_vectors() {
    check_fixture_file_matches_expected_validity("wormhole_vectors.json", 28);
}

use solana_pubkey::Pubkey;
use solana_sdk_ids::system_program;

use svm_accountant_tools_common::noreplay::BucketState;

fn noreplay_program() -> Pubkey {
    Pubkey::new_from_array([0x42; 32])
}

#[test]
fn system_owned_bucket_without_data_is_missing() {
    let prefunded = Some((system_program::ID, Vec::new()));
    assert_eq!(
        BucketState::from_account(&noreplay_program(), prefunded),
        BucketState::Missing
    );
}

#[test]
fn system_owned_bucket_with_data_is_missing() {
    let system_owned_with_data = Some((system_program::ID, vec![0u8; 16]));
    assert_eq!(
        BucketState::from_account(&noreplay_program(), system_owned_with_data),
        BucketState::Missing
    );
}

#[test]
fn bucket_owned_by_another_program_is_foreign() {
    let other_program = Pubkey::new_from_array([0x07; 32]);
    assert_eq!(
        BucketState::from_account(&noreplay_program(), Some((other_program, Vec::new()))),
        BucketState::Foreign(other_program)
    );
}

#[test]
fn absent_bucket_is_missing() {
    assert_eq!(
        BucketState::from_account(&noreplay_program(), None),
        BucketState::Missing
    );
}

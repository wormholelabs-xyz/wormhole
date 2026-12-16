//! T-ACC-1: scheme account bytes and existing account bytes never parse as each other.

use borsh::BorshDeserialize;
use solana_program::pubkey::Pubkey;
use std::convert::TryInto;

use crate::{
    accounts::{
        guardian_set_schemes::{
            GuardianSetSchemesData,
            SchemeKeyCommitments,
        },
        posted_vaa_schemes::PostedVAASchemesData,
        scheme_account_storage::{
            parse_scheme_account_bytes,
            serialize_scheme_account,
            SchemeAccountData,
        },
        scheme_signature_set::SchemeSignatureSetData,
        verification_policy::{
            SchemeVerifier,
            VerificationPolicyData,
        },
    },
    scheme_types::{
        GuardianCount,
        KeyCommitment,
        SchemeId,
        SchemeSet,
        VaaBodyHash,
    },
    BridgeData,
    ClaimData,
    GuardianSetData,
    PostedVAAData,
    SignatureSetData,
};

const GUARDIAN_COUNT: u8 = 7;

fn scheme_accounts_as_bytes() -> Vec<(&'static str, Vec<u8>)> {
    let both = SchemeSet::SECP256K1.with(SchemeId::MLDSA44);
    let commitments = vec![KeyCommitment([0x11; 32]); usize::from(GUARDIAN_COUNT)];
    vec![
        (
            "GuardianSetSchemes",
            serialize_scheme_account(&GuardianSetSchemesData {
                bump: 255,
                guardian_set_index: 1,
                schemes: both,
                guardian_count: GuardianCount::new(GUARDIAN_COUNT).unwrap(),
                scheme_key_commitments: vec![
                    SchemeKeyCommitments {
                        scheme_id: SchemeId::SECP256K1,
                        commitments: commitments.clone(),
                    },
                    SchemeKeyCommitments {
                        scheme_id: SchemeId::MLDSA44,
                        commitments,
                    },
                ],
            })
            .unwrap(),
        ),
        (
            "VerificationPolicy",
            serialize_scheme_account(&VerificationPolicyData {
                bump: 254,
                policy_index: 1,
                accepted: both,
                required: SchemeSet::EMPTY,
                governance_required: SchemeSet::SECP256K1,
                verifiers: vec![SchemeVerifier {
                    scheme_id: SchemeId::MLDSA44,
                    program: Pubkey::new_from_array([0x22; 32]),
                }],
            })
            .unwrap(),
        ),
        (
            "SchemeSignatureSet",
            serialize_scheme_account(&SchemeSignatureSetData {
                bump: 253,
                body_hash: VaaBodyHash([0x33; 32]),
                guardian_set_index: 1,
                scheme_id: SchemeId::MLDSA44,
                verifier_program: Pubkey::new_from_array([0x22; 32]),
                verified_guardians: vec![true; usize::from(GUARDIAN_COUNT)],
            })
            .unwrap(),
        ),
        (
            "PostedVAASchemes",
            serialize_scheme_account(&PostedVAASchemesData {
                bump: 252,
                guardian_set_index: 1,
                policy_index: 1,
                verified_schemes: both,
            })
            .unwrap(),
        ),
    ]
}

#[test]
fn scheme_account_sizes_match_the_plan() {
    let sizes: Vec<usize> = scheme_accounts_as_bytes()
        .iter()
        .map(|(_, account_data)| account_data.len())
        .collect();
    assert_eq!(sizes, vec![508, 150, 89, 53]);
}

#[test]
fn scheme_accounts_fail_every_existing_account_parser() {
    for (name, account_data) in scheme_accounts_as_bytes() {
        let signature_set_length =
            u32::from_le_bytes(account_data[..4].try_into().unwrap()) as usize;
        assert!(
            signature_set_length > account_data.len(),
            "{}: Vec<bool> length",
            name
        );
        assert!(
            SignatureSetData::try_from_slice(&account_data).is_err(),
            "{} as SignatureSetData",
            name
        );
        assert!(
            GuardianSetData::try_from_slice(&account_data).is_err(),
            "{} as GuardianSetData",
            name
        );
        assert!(
            BridgeData::try_from_slice(&account_data).is_err(),
            "{} as BridgeData",
            name
        );
        assert!(
            ClaimData::try_from_slice(&account_data).is_err(),
            "{} as ClaimData",
            name
        );
        assert!(
            PostedVAAData::try_from_slice(&account_data).is_err(),
            "{} as PostedVAAData",
            name
        );
    }
}

fn parses_as_any_scheme_account(account_data: &[u8]) -> bool {
    parse_scheme_account_bytes::<GuardianSetSchemesData>(account_data).is_some()
        || parse_scheme_account_bytes::<VerificationPolicyData>(account_data).is_some()
        || parse_scheme_account_bytes::<SchemeSignatureSetData>(account_data).is_some()
        || parse_scheme_account_bytes::<PostedVAASchemesData>(account_data).is_some()
}

#[test]
fn existing_accounts_fail_every_scheme_account_parser() {
    let existing_accounts = vec![
        (
            "SignatureSet",
            borsh::to_vec(&SignatureSetData {
                signatures: vec![true; usize::from(GUARDIAN_COUNT)],
                hash: [0x44; 32],
                guardian_set_index: 1,
            })
            .unwrap(),
        ),
        (
            "GuardianSet",
            borsh::to_vec(&GuardianSetData {
                index: 1,
                keys: vec![[0x55; 20]; usize::from(GUARDIAN_COUNT)],
                creation_time: 1,
                expiration_time: 0,
            })
            .unwrap(),
        ),
        ("Bridge", borsh::to_vec(&BridgeData::default()).unwrap()),
        (
            "Claim",
            borsh::to_vec(&ClaimData { claimed: true }).unwrap(),
        ),
        (
            "PostedVAA",
            borsh::to_vec(&PostedVAAData::default()).unwrap(),
        ),
    ];
    for (name, account_data) in existing_accounts {
        assert!(!parses_as_any_scheme_account(&account_data), "{}", name);
    }
}

#[test]
fn each_scheme_account_parses_only_as_itself() {
    let discriminators = [
        GuardianSetSchemesData::DISCRIMINATOR,
        VerificationPolicyData::DISCRIMINATOR,
        SchemeSignatureSetData::DISCRIMINATOR,
        PostedVAASchemesData::DISCRIMINATOR,
    ];
    for (name, account_data) in scheme_accounts_as_bytes() {
        let matching = discriminators
            .iter()
            .filter(|discriminator| account_data[..8] == discriminator[..])
            .count();
        assert_eq!(matching, 1, "{}", name);
        assert!(parses_as_any_scheme_account(&account_data), "{}", name);
        for magic in [b"vaa", b"msg", b"msu"] {
            assert_ne!(&account_data[..3], magic, "{}", name);
        }
    }
}

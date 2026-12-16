use solana_program::{
    instruction::{
        AccountMeta,
        Instruction,
    },
    pubkey::Pubkey,
    sysvar,
};

use byteorder::{
    BigEndian,
    WriteBytesExt,
};
use sha3::Digest;
use solitaire::{
    processors::seeded::Seeded,
    AccountState,
};
use std::io::{
    Cursor,
    Write,
};

use crate::{
    accounts::{
        guardian_set_schemes::guardian_set_schemes_seeds,
        posted_vaa_schemes::posted_vaa_schemes_seeds,
        scheme_signature_set::scheme_signature_set_seeds,
        verification_policy::verification_policy_seeds,
        Bridge,
        Claim,
        ClaimDerivationData,
        FeeCollector,
        GuardianSet,
        GuardianSetDerivationData,
        PostedVAA,
        PostedVAADerivationData,
        Sequence,
        SequenceDerivationData,
    },
    types::ConsistencyLevel,
    ClosePostedMessageData,
    CloseSignatureSetAndPostedVAAData,
    InitializeData,
    PostMessageData,
    PostVAAData,
    SetFeesData,
    SetVerificationPolicyData,
    TransferFeesData,
    UpgradeContractData,
    UpgradeGuardianSetData,
    UpgradeGuardianSetV2Data,
    VerifySchemeSignatureData,
    VerifySignaturesData,
    CHAIN_ID_GOVERNANCE,
};

pub fn verification_policy_address(program_id: &Pubkey) -> Pubkey {
    verification_policy_seeds().find_address(program_id).0
}

pub fn posted_vaa_schemes_address(program_id: &Pubkey, posted_vaa: &Pubkey) -> Pubkey {
    posted_vaa_schemes_seeds(posted_vaa)
        .find_address(program_id)
        .0
}

pub fn guardian_set_schemes_address(program_id: &Pubkey, guardian_set_index: u32) -> Pubkey {
    guardian_set_schemes_seeds(guardian_set_index)
        .find_address(program_id)
        .0
}

fn guardian_set_address(program_id: &Pubkey, guardian_set_index: u32) -> Pubkey {
    GuardianSet::<'_, { AccountState::Uninitialized }>::key(
        &GuardianSetDerivationData {
            index: guardian_set_index,
        },
        program_id,
    )
}

fn governance_claim_address(program_id: &Pubkey, emitter: &Pubkey, sequence: u64) -> Pubkey {
    Claim::<'_>::key(
        &ClaimDerivationData {
            emitter_address: emitter.to_bytes(),
            emitter_chain: CHAIN_ID_GOVERNANCE,
            sequence,
        },
        program_id,
    )
}

/// `verifier_accounts` are passed to the verifier read-only, after the core accounts.
pub fn verify_scheme_signature(
    program_id: Pubkey,
    payer: Pubkey,
    verifier_program: Pubkey,
    verifier_accounts: &[Pubkey],
    data: VerifySchemeSignatureData,
) -> Instruction {
    let scheme_signature_set = scheme_signature_set_seeds(
        &data.body_hash,
        data.guardian_set_index,
        data.scheme_id,
    )
    .find_address(&program_id)
    .0;
    let mut accounts = vec![
        AccountMeta::new(payer, true),
        AccountMeta::new_readonly(
            guardian_set_schemes_address(&program_id, data.guardian_set_index),
            false,
        ),
        AccountMeta::new_readonly(verification_policy_address(&program_id), false),
        AccountMeta::new(scheme_signature_set, false),
        AccountMeta::new_readonly(verifier_program, false),
        AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
    ];
    accounts.extend(
        verifier_accounts
            .iter()
            .map(|verifier_account| AccountMeta::new_readonly(*verifier_account, false)),
    );
    Instruction {
        program_id,
        accounts,
        data: borsh::to_vec(&(
            crate::instruction::Instruction::VerifySchemeSignature,
            data,
        ))
        .unwrap(),
    }
}

/// `post_vaa` with the scheme accounts. `secp256k1_signature_set` `None` puts the system program ID in
/// the `SignatureSet` slot. `scheme_signature_sets` in strictly ascending scheme order.
pub fn post_vaa_with_scheme_accounts(
    program_id: Pubkey,
    payer: Pubkey,
    secp256k1_signature_set: Option<Pubkey>,
    scheme_signature_sets: &[Pubkey],
    vaa: PostVAAData,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let posted_vaa = PostedVAA::<'_, { AccountState::MaybeInitialized }>::key(
        &PostedVAADerivationData {
            payload_hash: hash_vaa(&vaa).to_vec(),
        },
        &program_id,
    );
    let mut accounts = vec![
        AccountMeta::new_readonly(
            guardian_set_address(&program_id, vaa.guardian_set_index),
            false,
        ),
        AccountMeta::new_readonly(bridge, false),
        AccountMeta::new_readonly(
            secp256k1_signature_set.unwrap_or(solana_sdk_ids::system_program::id()),
            false,
        ),
        AccountMeta::new(posted_vaa, false),
        AccountMeta::new(payer, true),
        AccountMeta::new_readonly(sysvar::clock::id(), false),
        AccountMeta::new_readonly(sysvar::rent::id(), false),
        AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        AccountMeta::new_readonly(verification_policy_address(&program_id), false),
        AccountMeta::new_readonly(
            guardian_set_schemes_address(&program_id, vaa.guardian_set_index),
            false,
        ),
        AccountMeta::new(posted_vaa_schemes_address(&program_id, &posted_vaa), false),
    ];
    accounts.extend(
        scheme_signature_sets
            .iter()
            .map(|signature_set| AccountMeta::new_readonly(*signature_set, false)),
    );
    Instruction {
        program_id,
        accounts,
        data: borsh::to_vec(&(crate::instruction::Instruction::PostVAA, vaa)).unwrap(),
    }
}

pub fn upgrade_guardian_set_v2(
    program_id: Pubkey,
    payer: Pubkey,
    payload_message: Pubkey,
    emitter: Pubkey,
    old_index: u32,
    new_index: u32,
    sequence: u64,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Initialized }>::key(None, &program_id);
    Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new(bridge, false),
            AccountMeta::new_readonly(payload_message, false),
            AccountMeta::new_readonly(
                posted_vaa_schemes_address(&program_id, &payload_message),
                false,
            ),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
            AccountMeta::new(
                governance_claim_address(&program_id, &emitter, sequence),
                false,
            ),
            AccountMeta::new(guardian_set_address(&program_id, old_index), false),
            AccountMeta::new(guardian_set_address(&program_id, new_index), false),
            AccountMeta::new(guardian_set_schemes_address(&program_id, new_index), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::UpgradeGuardianSetV2,
            UpgradeGuardianSetV2Data {},
        ))
        .unwrap(),
    }
}

/// `verifier_programs` in the payload's verifier order.
#[allow(clippy::too_many_arguments)]
pub fn set_verification_policy(
    program_id: Pubkey,
    payer: Pubkey,
    payload_message: Pubkey,
    emitter: Pubkey,
    current_guardian_set_index: u32,
    verifier_programs: &[Pubkey],
    sequence: u64,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Initialized }>::key(None, &program_id);
    let mut accounts = vec![
        AccountMeta::new(payer, true),
        AccountMeta::new_readonly(bridge, false),
        AccountMeta::new_readonly(payload_message, false),
        AccountMeta::new_readonly(
            posted_vaa_schemes_address(&program_id, &payload_message),
            false,
        ),
        AccountMeta::new(verification_policy_address(&program_id), false),
        AccountMeta::new_readonly(
            guardian_set_address(&program_id, current_guardian_set_index),
            false,
        ),
        AccountMeta::new_readonly(
            guardian_set_schemes_address(&program_id, current_guardian_set_index),
            false,
        ),
        AccountMeta::new(
            governance_claim_address(&program_id, &emitter, sequence),
            false,
        ),
        AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
    ];
    accounts.extend(
        verifier_programs
            .iter()
            .map(|verifier_program| AccountMeta::new_readonly(*verifier_program, false)),
    );
    Instruction {
        program_id,
        accounts,
        data: borsh::to_vec(&(
            crate::instruction::Instruction::SetVerificationPolicy,
            SetVerificationPolicyData {},
        ))
        .unwrap(),
    }
}

pub fn initialize(
    program_id: Pubkey,
    payer: Pubkey,
    fee: u64,
    guardian_set_expiration_time: u32,
    initial_guardians: &[[u8; 20]],
) -> solitaire::Result<Instruction> {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let guardian_set = GuardianSet::<'_, { AccountState::Uninitialized }>::key(
        &GuardianSetDerivationData { index: 0 },
        &program_id,
    );
    let fee_collector = FeeCollector::key(None, &program_id);

    Ok(Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(bridge, false),
            AccountMeta::new(guardian_set, false),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new(payer, true),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::Initialize,
            InitializeData {
                initial_guardians: initial_guardians.to_vec(),
                fee,
                guardian_set_expiration_time,
            },
        ))?,
    })
}

pub fn post_message(
    program_id: Pubkey,
    payer: Pubkey,
    emitter: Pubkey,
    message: Pubkey,
    nonce: u32,
    payload: Vec<u8>,
    commitment: ConsistencyLevel,
) -> solitaire::Result<Instruction> {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let fee_collector = FeeCollector::<'_>::key(None, &program_id);
    let sequence = Sequence::<'_>::key(
        &SequenceDerivationData {
            emitter_key: &emitter,
        },
        &program_id,
    );

    Ok(Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(bridge, false),
            AccountMeta::new(message, true),
            AccountMeta::new_readonly(emitter, true),
            AccountMeta::new(sequence, false),
            AccountMeta::new(payer, true),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::PostMessage,
            PostMessageData {
                nonce,
                payload,
                consistency_level: commitment,
            },
        ))?,
    })
}

pub fn post_message_unreliable(
    program_id: Pubkey,
    payer: Pubkey,
    emitter: Pubkey,
    message: Pubkey,
    nonce: u32,
    payload: Vec<u8>,
    commitment: ConsistencyLevel,
) -> solitaire::Result<Instruction> {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let fee_collector = FeeCollector::<'_>::key(None, &program_id);
    let sequence = Sequence::<'_>::key(
        &SequenceDerivationData {
            emitter_key: &emitter,
        },
        &program_id,
    );

    Ok(Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(bridge, false),
            AccountMeta::new(message, true),
            AccountMeta::new_readonly(emitter, true),
            AccountMeta::new(sequence, false),
            AccountMeta::new(payer, true),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::PostMessageUnreliable,
            PostMessageData {
                nonce,
                payload,
                consistency_level: commitment,
            },
        ))?,
    })
}

pub fn verify_signatures(
    program_id: Pubkey,
    payer: Pubkey,
    guardian_set_index: u32,
    signature_set: Pubkey,
    data: VerifySignaturesData,
) -> solitaire::Result<Instruction> {
    let guardian_set = GuardianSet::<'_, { AccountState::Uninitialized }>::key(
        &GuardianSetDerivationData {
            index: guardian_set_index,
        },
        &program_id,
    );

    Ok(Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new_readonly(guardian_set, false),
            AccountMeta::new(signature_set, true),
            AccountMeta::new_readonly(sysvar::instructions::id(), false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
        ],

        data: borsh::to_vec(&(crate::instruction::Instruction::VerifySignatures, data))?,
    })
}

pub fn post_vaa(
    program_id: Pubkey,
    payer: Pubkey,
    signature_set: Pubkey,
    vaa: PostVAAData,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let guardian_set = GuardianSet::<'_, { AccountState::Uninitialized }>::key(
        &GuardianSetDerivationData {
            index: vaa.guardian_set_index,
        },
        &program_id,
    );

    let msg_derivation_data = &PostedVAADerivationData {
        payload_hash: hash_vaa(&vaa).to_vec(),
    };

    let message =
        PostedVAA::<'_, { AccountState::MaybeInitialized }>::key(msg_derivation_data, &program_id);

    Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new_readonly(guardian_set, false),
            AccountMeta::new_readonly(bridge, false),
            AccountMeta::new_readonly(signature_set, false),
            AccountMeta::new(message, false),
            AccountMeta::new(payer, true),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
        ],

        data: borsh::to_vec(&(crate::instruction::Instruction::PostVAA, vaa))
            .unwrap(),
    }
}

pub fn upgrade_contract(
    program_id: Pubkey,
    payer: Pubkey,
    payload_message: Pubkey,
    emitter: Pubkey,
    new_contract: Pubkey,
    spill: Pubkey,
    sequence: u64,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Initialized }>::key(None, &program_id);
    let claim = Claim::<'_>::key(
        &ClaimDerivationData {
            emitter_address: emitter.to_bytes(),
            emitter_chain: CHAIN_ID_GOVERNANCE,
            sequence,
        },
        &program_id,
    );

    let (upgrade_authority, _) = Pubkey::find_program_address(&["upgrade".as_bytes()], &program_id);

    let (program_data, _) = Pubkey::find_program_address(
        &[program_id.as_ref()],
        &solana_sdk_ids::bpf_loader_upgradeable::id(),
    );

    Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new(bridge, false),
            AccountMeta::new_readonly(payload_message, false),
            AccountMeta::new(claim, false),
            AccountMeta::new_readonly(upgrade_authority, false),
            AccountMeta::new(spill, false),
            AccountMeta::new(new_contract, false),
            AccountMeta::new(program_data, false),
            AccountMeta::new(program_id, false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::bpf_loader_upgradeable::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
            AccountMeta::new_readonly(posted_vaa_schemes_address(&program_id, &payload_message), false),
        ],

        data: borsh::to_vec(&(
            crate::instruction::Instruction::UpgradeContract,
            UpgradeContractData {},
        ))
            .unwrap(),
    }
}

pub fn upgrade_guardian_set(
    program_id: Pubkey,
    payer: Pubkey,
    payload_message: Pubkey,
    emitter: Pubkey,
    old_index: u32,
    new_index: u32,
    sequence: u64,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let claim = Claim::<'_>::key(
        &ClaimDerivationData {
            emitter_address: emitter.to_bytes(),
            emitter_chain: CHAIN_ID_GOVERNANCE,
            sequence,
        },
        &program_id,
    );

    let guardian_set_old = GuardianSet::<'_, { AccountState::Initialized }>::key(
        &GuardianSetDerivationData { index: old_index },
        &program_id,
    );

    let guardian_set_new = GuardianSet::<'_, { AccountState::Uninitialized }>::key(
        &GuardianSetDerivationData { index: new_index },
        &program_id,
    );

    Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new(bridge, false),
            AccountMeta::new_readonly(payload_message, false),
            AccountMeta::new(claim, false),
            AccountMeta::new(guardian_set_old, false),
            AccountMeta::new(guardian_set_new, false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
            AccountMeta::new_readonly(posted_vaa_schemes_address(&program_id, &payload_message), false),
        ],

        data: borsh::to_vec(&(
            crate::instruction::Instruction::UpgradeGuardianSet,
            UpgradeGuardianSetData {},
        ))
            .unwrap(),
    }
}

pub fn set_fees(
    program_id: Pubkey,
    payer: Pubkey,
    message: Pubkey,
    emitter: Pubkey,
    sequence: u64,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let claim = Claim::<'_>::key(
        &ClaimDerivationData {
            emitter_address: emitter.to_bytes(),
            emitter_chain: CHAIN_ID_GOVERNANCE,
            sequence,
        },
        &program_id,
    );

    Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new(bridge, false),
            AccountMeta::new_readonly(message, false),
            AccountMeta::new(claim, false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
            AccountMeta::new_readonly(posted_vaa_schemes_address(&program_id, &message), false),
        ],

        data: borsh::to_vec(&(crate::instruction::Instruction::SetFees, SetFeesData {}))
            .unwrap(),
    }
}

pub fn transfer_fees(
    program_id: Pubkey,
    payer: Pubkey,
    message: Pubkey,
    emitter: Pubkey,
    sequence: u64,
    recipient: Pubkey,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program_id);
    let claim = Claim::<'_>::key(
        &ClaimDerivationData {
            emitter_address: emitter.to_bytes(),
            emitter_chain: CHAIN_ID_GOVERNANCE,
            sequence,
        },
        &program_id,
    );

    let fee_collector = FeeCollector::key(None, &program_id);

    Instruction {
        program_id,

        accounts: vec![
            AccountMeta::new(payer, true),
            AccountMeta::new(bridge, false),
            AccountMeta::new_readonly(message, false),
            AccountMeta::new(claim, false),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new(recipient, false),
            AccountMeta::new_readonly(sysvar::rent::id(), false),
            AccountMeta::new_readonly(solana_sdk_ids::system_program::id(), false),
            AccountMeta::new_readonly(verification_policy_address(&program_id), false),
            AccountMeta::new_readonly(posted_vaa_schemes_address(&program_id, &message), false),
        ],

        data: borsh::to_vec(&(
            crate::instruction::Instruction::TransferFees,
            TransferFeesData {},
        ))
            .unwrap(),
    }
}

pub fn close_posted_message(program_id: Pubkey, message: Pubkey) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Initialized }>::key(None, &program_id);
    let fee_collector = FeeCollector::key(None, &program_id);
    let (event_authority, _) =
        Pubkey::find_program_address(&[solitaire::EVENT_AUTHORITY_SEED], &program_id);

    Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(bridge, false),
            AccountMeta::new(message, false),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
            AccountMeta::new_readonly(event_authority, false),
            AccountMeta::new_readonly(program_id, false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::ClosePostedMessage,
            ClosePostedMessageData {},
        ))
            .unwrap(),
    }
}

pub fn close_signature_set_and_posted_vaa(
    program_id: Pubkey,
    signature_set: Pubkey,
    posted_vaa: Pubkey,
    guardian_set_index: u32,
) -> Instruction {
    let bridge = Bridge::<'_, { AccountState::Initialized }>::key(None, &program_id);
    let guardian_set = GuardianSet::<'_, { AccountState::Initialized }>::key(
        &GuardianSetDerivationData {
            index: guardian_set_index,
        },
        &program_id,
    );
    let fee_collector = FeeCollector::key(None, &program_id);

    Instruction {
        program_id,
        accounts: vec![
            AccountMeta::new(bridge, false),
            AccountMeta::new(signature_set, false),
            AccountMeta::new(posted_vaa, false),
            AccountMeta::new_readonly(guardian_set, false),
            AccountMeta::new(fee_collector, false),
            AccountMeta::new_readonly(sysvar::clock::id(), false),
        ],
        data: borsh::to_vec(&(
            crate::instruction::Instruction::CloseSignatureSetAndPostedVAA,
            CloseSignatureSetAndPostedVAAData {},
        ))
            .unwrap(),
    }
}

// Convert a full VAA structure into the serialization of its unique components, this structure is
// what is hashed and verified by Guardians.
pub fn serialize_vaa(vaa: &PostVAAData) -> Vec<u8> {
    let mut v = Cursor::new(Vec::new());
    v.write_u32::<BigEndian>(vaa.timestamp).unwrap();
    v.write_u32::<BigEndian>(vaa.nonce).unwrap();
    v.write_u16::<BigEndian>(vaa.emitter_chain).unwrap();
    v.write_all(&vaa.emitter_address).unwrap();
    v.write_u64::<BigEndian>(vaa.sequence).unwrap();
    v.write_u8(vaa.consistency_level).unwrap();
    v.write_all(&vaa.payload).unwrap();
    v.into_inner()
}

// Hash a VAA, this combines serialization and hashing.
pub fn hash_vaa(vaa: &PostVAAData) -> [u8; 32] {
    let body = serialize_vaa(vaa);
    let mut h = sha3::Keccak256::default();
    h.write_all(body.as_slice()).unwrap();
    h.finalize().into()
}

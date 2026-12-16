//! Tests of VAA v2, GuardianSetUpgradeV2, SetVerificationPolicy and
//! SchemeMLDSA65 (whitepapers/0018_post_quantum_cryptography.md).
//!
//! Every signature comes from fixtures.json, which node/hack/mldsa65_vectors
//! generates with Go's crypto/mldsa and a secp256k1 library, independently of
//! the code under test. The fixtures sign VAA bodies; the tests assemble VAA
//! v1 and v2 from them, since the signed digest covers only the body. In unit
//! tests, `env::ml_dsa_verify` runs nearcore's own host function.

use {
    crate::{
        schemes::*,
        state::ParsedVAA,
        OldWormhole,
        Wormhole,
    },
    near_sdk::{
        collections::{
            LookupMap,
            UnorderedSet,
        },
        env,
        json_types::U64,
        test_utils::VMContextBuilder,
        testing_env,
        AccountId,
        Gas,
        NearToken,
        PublicKey,
    },
    serde::Deserialize,
    std::{
        collections::HashMap,
        panic::{
            catch_unwind,
            AssertUnwindSafe,
        },
        sync::OnceLock,
    },
};

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct GuardianFixture {
    address:            String,
    commitments:        HashMap<u8, String>,
    mldsa65_public_key: String,
}

#[derive(Deserialize)]
struct BodyFixture {
    body:       String,
    digest:     String,
    signatures: HashMap<u8, Vec<String>>,
}

#[derive(Deserialize)]
struct VectorFixture {
    key:     usize,
    digest:  String,
    msg:     String,
    sig:     String,
    valid:   bool,
    comment: String,
}

#[derive(Deserialize)]
struct Fixtures {
    guardians: Vec<GuardianFixture>,
    bodies:    HashMap<String, BodyFixture>,
    vectors:   Vec<VectorFixture>,
}

fn fixtures() -> &'static Fixtures {
    static FIXTURES: OnceLock<Fixtures> = OnceLock::new();
    FIXTURES.get_or_init(|| serde_json::from_str(include_str!("fixtures.json")).unwrap())
}

fn unhex(s: &str) -> Vec<u8> {
    hex::decode(s).unwrap()
}

fn body(name: &str) -> &'static BodyFixture {
    fixtures()
        .bodies
        .get(name)
        .unwrap_or_else(|| panic!("no body {name}"))
}

/// The signature of `name` by `guardian` in `scheme`
fn signature(name: &str, scheme: u8, guardian: u8) -> Vec<u8> {
    unhex(&body(name).signatures[&scheme][guardian as usize])
}

const SECP: u8 = SCHEME_SECP256K1;
const MLDSA: u8 = SCHEME_MLDSA65;
const ALL: &[u8] = &[0, 1, 2, 3];
const QUORUM: &[u8] = &[0, 1, 2];

/// A signature block of `scheme` from the given (guardian index, signature)s
fn raw_block(scheme: u8, signatures: &[(u8, Vec<u8>)]) -> Vec<u8> {
    let len: usize = 1 + signatures.iter().map(|(_, s)| 1 + s.len()).sum::<usize>();
    let mut b = vec![scheme];
    b.extend_from_slice(&(len as u32).to_be_bytes());
    b.push(signatures.len() as u8);
    for (i, s) in signatures {
        b.push(*i);
        b.extend_from_slice(s);
    }
    b
}

/// A signature block of `scheme` of `name` by `guardians`
fn block(name: &str, scheme: u8, guardians: &[u8]) -> Vec<u8> {
    let sigs: Vec<_> = guardians
        .iter()
        .map(|g| (*g, signature(name, scheme, *g)))
        .collect();
    raw_block(scheme, &sigs)
}

fn raw_v2(guardian_set_index: u32, blocks: &[Vec<u8>], body: &[u8]) -> Vec<u8> {
    let mut v = vec![2];
    v.extend_from_slice(&guardian_set_index.to_be_bytes());
    v.push(blocks.len() as u8);
    for b in blocks {
        v.extend_from_slice(b);
    }
    v.extend_from_slice(body);
    v
}

/// A VAA v2 of `name` with a block for each (scheme, guardians)
fn v2(guardian_set_index: u32, name: &str, blocks: &[(u8, &[u8])]) -> Vec<u8> {
    let blocks: Vec<_> = blocks.iter().map(|(s, g)| block(name, *s, g)).collect();
    raw_v2(guardian_set_index, &blocks, &unhex(&body(name).body))
}

/// A VAA v1 of `name` signed by `guardians`
fn v1(guardian_set_index: u32, name: &str, guardians: &[u8]) -> Vec<u8> {
    let mut v = vec![1];
    v.extend_from_slice(&guardian_set_index.to_be_bytes());
    v.push(guardians.len() as u8);
    for g in guardians {
        v.push(*g);
        v.extend_from_slice(&signature(name, SECP, *g));
    }
    v.extend_from_slice(&unhex(&body(name).body));
    v
}

const START: u64 = 1_000_000_000_000;
const DAY: u64 = 24 * 60 * 60 * 1_000_000_000;

fn owner() -> PublicKey {
    "ed25519:6E8sCci9badyRkXb3JoRpBj5p8C6Tw41ELDZoiihKEtp"
        .parse()
        .unwrap()
}

fn caller() -> AccountId {
    "relayer.near".parse().unwrap()
}

fn context(timestamp: u64, deposit: NearToken) {
    testing_env!(VMContextBuilder::new()
        .predecessor_account_id(caller())
        .signer_account_pk(owner())
        .attached_deposit(deposit)
        .prepaid_gas(Gas::from_tgas(300))
        .block_timestamp(timestamp)
        .build());
}

/// Replaces the mocked blockchain's storage
fn restore_storage(storage: HashMap<Vec<u8>, Vec<u8>>) {
    env::set_blockchain_interface(near_sdk::MockedBlockchain::new(
        VMContextBuilder::new().build(),
        near_sdk::test_vm_config(),
        near_sdk::RuntimeFeesConfig::test(),
        Default::default(),
        storage,
        Default::default(),
        None,
    ));
}

/// The panic message of `f`, which must panic
fn panic_message<T>(f: impl FnOnce() -> T) -> String {
    match catch_unwind(AssertUnwindSafe(f)) {
        Ok(_) => panic!("expected a panic"),
        Err(e) => e
            .downcast_ref::<String>()
            .cloned()
            .or_else(|| e.downcast_ref::<&str>().map(|s| s.to_string()))
            .unwrap_or_default(),
    }
}

#[track_caller]
fn assert_panics<T>(f: impl FnOnce() -> T, expected: &str) {
    let message = panic_message(f);
    assert!(
        message.contains(expected),
        "expected a panic with {expected:?}, got {message:?}"
    );
}

struct Test {
    wh:  Wormhole,
    now: u64,
}

impl Test {
    /// Core booted with guardian set 0 of the fixture guardians' secp256k1 addresses
    fn new() -> Self {
        context(START, NearToken::from_near(0));
        let mut wh = Wormhole::default();
        let addresses = fixtures()
            .guardians
            .iter()
            .map(|g| g.address.clone())
            .collect();
        wh.boot_wormhole(0, addresses);
        Test { wh, now: START }
    }

    /// Then guardian set 1, with secp256k1, ML-DSA-44 and ML-DSA-65 keys,
    /// and every ML-DSA-65 key published
    fn with_set1() -> Self {
        let mut t = Self::new();
        t.submit(&v1(0, "gsu2_set1", QUORUM));
        t.publish_keys(ALL);
        t
    }

    /// Then ML-DSA-65 accepted
    fn with_mldsa65_accepted() -> Self {
        let mut t = Self::with_set1();
        t.submit(&v1(1, "policy1_accept", QUORUM));
        t
    }

    fn submit(&mut self, vaa: &[u8]) {
        context(self.now, NearToken::from_near(1));
        let _ = self.wh.submit_vaa(hex::encode(vaa));
    }

    /// Submits a VAA that must fail. As on chain, a failed call changes no
    /// state: unit tests do not revert, so this restores storage and the
    /// contract itself.
    #[track_caller]
    fn submit_fails(&mut self, vaa: &[u8], expected: &str) {
        let storage = near_sdk::mock::with_mocked_blockchain(|b| b.take_storage());
        restore_storage(storage.clone());
        let state = near_sdk::borsh::to_vec(&self.wh).unwrap();

        assert_panics(|| self.submit(vaa), expected);

        restore_storage(storage);
        self.wh = near_sdk::borsh::from_slice(&state).unwrap();
    }

    fn verify(&self, vaa: &[u8]) -> u32 {
        self.verify_with(vaa, &[])
    }

    fn verify_with(&self, vaa: &[u8], additional_required: &[u8]) -> u32 {
        context(self.now, NearToken::from_near(0));
        self.wh
            .verify_vaa_with_required_schemes(hex::encode(vaa), additional_required.to_vec())
    }

    #[track_caller]
    fn verify_fails(&self, vaa: &[u8], expected: &str) {
        assert_panics(|| self.verify(vaa), expected);
    }

    fn publish_keys(&mut self, guardians: &[u8]) {
        for g in guardians {
            context(self.now, NearToken::from_near(1));
            let pk = fixtures().guardians[*g as usize].mldsa65_public_key.clone();
            self.wh.publish_public_key(MLDSA, pk);
        }
    }

    fn policy(&self) -> (Vec<u8>, Vec<u8>, Vec<u8>, u64) {
        let p = self.wh.get_verification_policy();
        (p.accepted, p.required, p.governance_required, p.index.0)
    }
}

// --- Fixtures and ML-DSA-65 ---

/// The Go vectors, verified with nearcore's ml_dsa_verify: SchemeMLDSA65 signs
/// keccak256(prefix || digest) in pure mode with the empty context
#[test]
fn mldsa65_vectors() {
    context(START, NearToken::from_near(0));
    assert!(!fixtures().vectors.is_empty());
    for v in &fixtures().vectors {
        let msg = mldsa65_vaa_message(&unhex(&v.digest));
        assert_eq!(hex::encode(&msg), v.msg, "{}", v.comment);

        let pk = unhex(&fixtures().guardians[v.key].mldsa65_public_key);
        let sig = unhex(&v.sig);
        let valid = env::ml_dsa_verify(
            sig.as_slice().try_into().unwrap(),
            &msg,
            pk.as_slice().try_into().unwrap(),
        );
        assert_eq!(valid, v.valid, "{}", v.comment);
    }
}

#[test]
fn fixture_commitments() {
    context(START, NearToken::from_near(0));
    for g in &fixtures().guardians {
        let pk = unhex(&g.mldsa65_public_key);
        assert_eq!(pk.len(), MLDSA65_PUBLIC_KEY_LEN);
        assert_eq!(hex::encode(env::keccak256(&pk)), g.commitments[&MLDSA]);
        assert_eq!(g.commitments[&SECP][24..], g.address);
    }
    for (name, b) in &fixtures().bodies {
        let digest = env::keccak256(env::keccak256(unhex(&b.body)));
        assert_eq!(hex::encode(digest), b.digest, "{name}");
    }
}

#[test]
fn schemes_bitmap() {
    assert_eq!(SCHEMES_SECP256K1.0[31], 0b10);
    assert_eq!(SCHEMES_MLDSA65.0[31], 0b1000);
    let s = Schemes::from_ids(&[1, 3, 8, 255]);
    assert_eq!(s.ids(), vec![1, 3, 8, 255]);
    assert_eq!(s.0[0], 0x80);
    assert_eq!(s.0[30], 1);
    assert!(SCHEMES_NATIVE.is_subset(&s));
    assert!(!s.is_subset(&SCHEMES_NATIVE));
    assert_eq!(s.difference(&SCHEMES_NATIVE).ids(), vec![8, 255]);
}

// --- Parsing ---

#[test]
fn parse_v2_matches_v1() {
    context(START, NearToken::from_near(0));
    let a = ParsedVAA::parse(&v1(0, "message", QUORUM));
    let b = ParsedVAA::parse(&v2(0, "message", &[(SECP, QUORUM), (MLDSA, ALL)]));
    assert_eq!(a.hash, b.hash);
    assert_eq!(hex::encode(env::keccak256(&b.hash)), body("message").digest);
    assert_eq!(a.payload, b"hello, post-quantum NEAR");
    assert_eq!(a.payload, b.payload);
    assert_eq!(a.emitter_chain, b.emitter_chain);
    assert_eq!(a.emitter_address, b.emitter_address);
    assert_eq!(a.sequence, b.sequence);
    assert_eq!(
        a.signature_blocks,
        vec![crate::state::SignatureBlock {
            scheme_id:        SECP,
            num_signatures:   3,
            offset:           6,
            signature_length: 65,
        }]
    );
    assert_eq!(b.version, 2);
    assert_eq!(b.signature_blocks.len(), 2);
    assert_eq!(b.signature_blocks[1].scheme_id, MLDSA);
    assert_eq!(b.signature_blocks[1].num_signatures, 4);
    assert_eq!(
        b.signature_blocks[1].signature_length,
        MLDSA65_SIGNATURE_LEN
    );
}

#[test]
fn parse_v2_rejects_malformed_blocks() {
    context(START, NearToken::from_near(0));
    let body = unhex(&body("message").body);
    let secp = block("message", SECP, QUORUM);
    let mldsa = block("message", MLDSA, QUORUM);
    let parse = |blocks: &[Vec<u8>]| ParsedVAA::parse(&raw_v2(0, blocks, &body));

    // Blocks in strictly ascending SchemeID order
    assert_panics(
        || parse(&[mldsa.clone(), secp.clone()]),
        "InvalidSignatureBlockOrder",
    );
    assert_panics(
        || parse(&[secp.clone(), secp.clone()]),
        "InvalidSignatureBlockOrder",
    );
    assert_panics(
        || parse(&[raw_block(0, &[(0, vec![1; 4])])]),
        "InvalidSignatureBlockOrder",
    );

    // BlockLen must be non-zero, fit the VAA and divide into equal signatures
    let mut zero_len = secp.clone();
    zero_len[1..5].copy_from_slice(&0u32.to_be_bytes());
    assert_panics(|| parse(&[zero_len]), "InvalidSignatureBlock");
    let mut uneven = mldsa.clone();
    uneven[1..5].copy_from_slice(&((mldsa.len() - 5 + 1) as u32).to_be_bytes());
    assert_panics(|| parse(&[uneven]), "InvalidSignatureBlock");
    let mut too_long = secp.clone();
    too_long[1..5].copy_from_slice(&(10_000_000u32).to_be_bytes());
    assert_panics(|| parse(&[too_long]), "InvalidSignatureBlock");
    // An empty block has BlockLen 1
    let mut empty = raw_block(SECP, &[]);
    empty[1..5].copy_from_slice(&2u32.to_be_bytes());
    assert_panics(|| parse(&[empty]), "InvalidSignatureBlock");
    // Signatures are at least one byte
    assert_panics(
        || parse(&[raw_block(9, &[(0, vec![]), (1, vec![])])]),
        "InvalidSignatureBlock",
    );

    // secp256k1 signatures are 65 bytes
    let short: Vec<_> = (0..3).map(|g| (g, vec![1u8; 64])).collect();
    assert_panics(
        || parse(&[raw_block(SECP, &short)]),
        "InvalidSignatureBlock",
    );

    // Guardian indices strictly ascending
    let descending = block("message", MLDSA, &[1, 0, 2]);
    assert_panics(|| parse(&[descending]), "WrongGuardianIndexOrder");
    let repeated = block("message", SECP, &[0, 0, 1]);
    assert_panics(|| parse(&[repeated]), "WrongGuardianIndexOrder");

    // Other versions
    let mut v3 = raw_v2(0, &[secp], &body);
    v3[0] = 3;
    assert_panics(|| ParsedVAA::parse(&v3), "InvalidVersion");

    // Empty blocks are well-formed
    let p = parse(&[raw_block(SECP, &[]), raw_block(MLDSA, &[])]);
    assert_eq!(p.signature_blocks.len(), 2);
}

/// A block of a scheme NEAR does not know may have any signature length, and
/// is ignored
#[test]
fn unknown_scheme_with_any_signature_length() {
    let t = Test::new();
    let unknown = raw_block(9, &[(0, vec![7; 5]), (1, vec![7; 5])]);
    let vaa = raw_v2(
        0,
        &[block("message", SECP, QUORUM), unknown],
        &unhex(&body("message").body),
    );
    t.verify(&vaa);
}

// --- Initial policy ---

#[test]
fn initial_state() {
    let t = Test::new();
    assert_eq!(t.policy(), (vec![SECP], vec![], vec![SECP], 0));
    assert_eq!(t.wh.get_guardian_set_schemes(0), vec![SECP]);
    assert_eq!(t.wh.get_guardian_set_size(0), 4);
    assert!(t.wh.get_guardian_set_commitments(0, SECP).is_empty());
    assert_eq!(t.wh.get_guardian_set_schemes(1), Vec::<u8>::new());
}

#[test]
fn initial_policy_v1_and_v2() {
    let t = Test::new();
    t.verify(&v1(0, "message", QUORUM));
    t.verify(&v2(0, "message", &[(SECP, QUORUM)]));
    t.verify(&v2(0, "message", &[(SECP, ALL), (MLDSA, ALL)]));
    // ML-DSA-65 is not accepted, so its block never counts
    t.verify_fails(&v2(0, "message", &[(MLDSA, ALL)]), "NoQuorum");
    // No quorum
    t.verify_fails(&v1(0, "message", &[0, 1]), "ContractError");
    t.verify_fails(&v2(0, "message", &[(SECP, &[0, 1])]), "ContractError");
    // A signature by another guardian: guardian 2's at index 3
    let mut vaa = v1(0, "message", QUORUM);
    vaa[6 + 2 * 66] = 3;
    t.verify_fails(&vaa, "GuardianSignatureError");
    // Guardian indices must ascend in VAA v1 too
    t.verify_fails(&v1(0, "message", &[1, 0, 2]), "WrongGuardianIndexOrder");
    // A scheme that is not accepted cannot be required
    assert_panics(
        || t.verify_with(&v2(0, "message", &[(SECP, QUORUM)]), &[MLDSA]),
        "RequiredSchemeNotAccepted",
    );
}

#[test]
fn initial_policy_v2_governance() {
    let mut t = Test::new();
    t.submit(&v2(0, "set_fee", &[(SECP, QUORUM)]));
    assert_eq!(t.wh.message_fee(), 7);
    // Replays are rejected, whatever the version
    t.submit_fails(&v1(0, "set_fee", QUORUM), "alreadyExecuted");
}

// --- GuardianSetUpgradeV2 ---

#[test]
fn upgrade_v2_stores_schemes() {
    let mut t = Test::new();
    t.submit(&v1(0, "gsu2_set1", QUORUM));
    assert_eq!(t.wh.get_guardian_set_index(), 1);
    // Including ML-DSA-44, which NEAR cannot verify
    assert_eq!(t.wh.get_guardian_set_schemes(1), vec![1, 2, 3]);
    assert_eq!(t.wh.get_guardian_set_size(1), 4);
    for scheme in [1, 2, 3] {
        let expected: Vec<_> = fixtures()
            .guardians
            .iter()
            .map(|g| g.commitments[&scheme].clone())
            .collect();
        assert_eq!(t.wh.get_guardian_set_commitments(1, scheme), expected);
    }
    // The secp256k1 addresses are the commitments' last 20 bytes
    t.verify(&v1(1, "message", QUORUM));
    t.verify(&v2(1, "message", &[(SECP, QUORUM)]));
}

#[test]
fn upgrade_v2_for_near_and_mldsa65_only() {
    let mut t = Test::new();
    t.submit(&v1(0, "gsu2_set1_near", QUORUM));
    assert_eq!(t.wh.get_guardian_set_schemes(1), vec![1, 3]);

    // secp256k1 is accepted, so it must keep keys (see retire_secp256k1 for
    // a set without them)
    let mut t = Test::new();
    t.submit_fails(
        &v1(0, "gsu2_set1_mldsa65_only", QUORUM),
        "MissingKeysForAcceptedScheme",
    );
    assert_eq!(t.wh.get_guardian_set_index(), 0);
}

#[test]
fn upgrade_v2_old_set_expires() {
    let mut t = Test::with_set1();
    t.verify(&v1(0, "message", QUORUM));
    t.now += DAY;
    t.verify(&v1(0, "message", QUORUM));
    t.now += 1;
    t.verify_fails(&v1(0, "message", QUORUM), "GuardianSetExpired");
    t.verify(&v1(1, "message", QUORUM));
}

#[test]
fn upgrade_v2_validation() {
    let mut t = Test::new();
    t.submit_fails(
        &v1(0, "gsu2_set1_wrong_chain", QUORUM),
        "InvalidGovernanceChain",
    );
    t.submit_fails(&v1(0, "gsu2_set1_empty", QUORUM), "EmptyGuardianSet");
    t.submit_fails(&v1(0, "gsu2_set2", QUORUM), "InvalidGovernanceSetIndex");
    t.submit(&v1(0, "gsu2_set1", QUORUM));
    // Only the current set signs governance
    t.submit_fails(&v1(0, "gsu2_set2", QUORUM), "InvalidGovernanceSet");
    t.submit(&v1(1, "gsu2_set2", QUORUM));
    assert_eq!(t.wh.get_guardian_set_index(), 2);
}

#[test]
fn upgrade_v2_parse() {
    context(START, NearToken::from_near(0));
    let payload = &ParsedVAA::parse(&v1(0, "gsu2_set1", QUORUM)).payload[35..];
    let gsu = GuardianSetUpgradeV2::parse(payload);
    assert_eq!(gsu.new_guardian_set_index, 1);
    assert_eq!(gsu.keys.num_guardians, 4);
    assert_eq!(gsu.keys.schemes().ids(), vec![1, 2, 3]);

    // Trailing bytes
    let mut long = payload.to_vec();
    long.push(0);
    assert_panics(
        || GuardianSetUpgradeV2::parse(&long),
        "InvalidGuardianSetUpgradeV2",
    );
    // Schemes out of order: swap the SchemeIDs of the first two
    let mut swapped = payload.to_vec();
    swapped[6] = 2;
    swapped[6 + 1 + 4 * 32] = 1;
    assert_panics(
        || GuardianSetUpgradeV2::parse(&swapped),
        "InvalidGuardianSetUpgradeV2",
    );
    // Truncated
    assert_panics(
        || GuardianSetUpgradeV2::parse(&payload[..payload.len() - 1]),
        "",
    );
}

// --- SetVerificationPolicy ---

#[test]
fn policy_accept_mldsa65() {
    let t = Test::with_mldsa65_accepted();
    assert_eq!(t.policy(), (vec![SECP, MLDSA], vec![], vec![SECP], 1));
    // Either scheme suffices
    t.verify(&v1(1, "message", QUORUM));
    t.verify(&v2(1, "message", &[(SECP, QUORUM)]));
    t.verify(&v2(1, "message", &[(MLDSA, QUORUM)]));
    t.verify(&v2(1, "message", &[(MLDSA, ALL)]));
    t.verify(&v2(1, "message", &[(SECP, ALL), (MLDSA, QUORUM)]));
    // An invalid secp256k1 block, but a valid ML-DSA-65 one
    t.verify(&v2(1, "message", &[(SECP, &[0, 1]), (MLDSA, QUORUM)]));
    // Neither reaches quorum: the last scheme's reason
    t.verify_fails(
        &v2(1, "message", &[(SECP, &[0, 1]), (MLDSA, &[0, 1])]),
        "ContractError",
    );
    t.verify_fails(&v2(1, "message", &[]), "NoQuorum");
}

#[test]
fn policy_validation() {
    // Every accepted scheme needs keys in the current guardian set
    let mut t = Test::new();
    t.submit_fails(&v1(0, "policy1_accept", QUORUM), "AcceptedSchemeHasNoKeys");

    let mut t = Test::with_set1();
    let cases = [
        ("policy_invalid_mldsa44", "UnknownScheme"),
        (
            "policy_invalid_verifier",
            "VerifierForNativeOrUnacceptedScheme",
        ),
        ("policy_invalid_empty", "InvalidAcceptedSchemes"),
        ("policy_invalid_scheme0", "InvalidAcceptedSchemes"),
        ("policy_invalid_required", "RequiredSchemesMustBeAccepted"),
        (
            "policy_invalid_governance",
            "GovernanceRequiredSchemesMustBeAccepted",
        ),
        ("policy_invalid_chain", "InvalidGovernanceChain"),
        ("policy_invalid_chain0", "InvalidGovernanceChain"),
    ];
    for (name, expected) in cases {
        t.submit_fails(&v1(1, name, QUORUM), expected);
    }
    assert_eq!(t.policy(), (vec![SECP], vec![], vec![SECP], 0));
}

#[test]
fn policy_parse_round_trip() {
    context(START, NearToken::from_near(0));
    let payload = &ParsedVAA::parse(&v1(0, "policy3_require", QUORUM)).payload[35..];
    let p = SetVerificationPolicy::parse(payload);
    assert_eq!(
        p.policy,
        VerificationPolicy {
            index:               3,
            accepted:            Schemes::from_ids(&[1, 3]),
            required:            Schemes::from_ids(&[3]),
            governance_required: Schemes::from_ids(&[1, 3]),
        }
    );
    assert!(p.verifiers.is_empty());

    let payload = &ParsedVAA::parse(&v1(0, "policy_invalid_verifier", QUORUM)).payload[35..];
    let p = SetVerificationPolicy::parse(payload);
    assert_eq!(p.verifiers.len(), 1);
    assert_eq!(p.verifiers[0].0, MLDSA);

    let mut long = payload.to_vec();
    long.push(0);
    assert_panics(
        || SetVerificationPolicy::parse(&long),
        "InvalidSetVerificationPolicy",
    );
    let mut scheme0 = payload.to_vec();
    scheme0[105] = 0;
    assert_panics(
        || SetVerificationPolicy::parse(&scheme0),
        "InvalidSetVerificationPolicy",
    );
}

#[test]
fn policy_index_can_skip_but_not_repeat() {
    let mut t = Test::with_set1();
    t.submit(&v1(1, "policy7_skip", QUORUM));
    assert_eq!(t.policy().3, 7);
    t.submit_fails(&v1(1, "policy5_accept", QUORUM), "PolicyIndexMustIncrease");
    t.submit_fails(
        &v1(1, "policy1_secp_only", QUORUM),
        "PolicyIndexMustIncrease",
    );
}

/// Governance VAAs must reach quorum in every governance-required scheme, and
/// accepting a scheme does not make governance depend on it
#[test]
fn governance_required() {
    let mut t = Test::with_mldsa65_accepted();
    // secp256k1 is governance-required, ML-DSA-65 is not
    t.submit_fails(
        &v2(1, "set_fee", &[(MLDSA, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    // A broken ML-DSA-65 block does not matter to governance yet
    let mut vaa = v2(1, "set_fee", &[(SECP, QUORUM), (MLDSA, QUORUM)]);
    let last = vaa.len() - unhex(&body("set_fee").body).len() - 1;
    vaa[last] ^= 1;
    t.submit(&vaa);
    assert_eq!(t.wh.message_fee(), 7);

    t.submit(&v1(1, "policy2_governance", QUORUM));
    assert_eq!(
        t.policy(),
        (vec![SECP, MLDSA], vec![], vec![SECP, MLDSA], 2)
    );
    // Governance now needs both schemes, so VAA v1 governance is over
    t.submit_fails(
        &v1(1, "gsu2_set2", QUORUM),
        "MissingSignaturesForRequiredScheme",
    );
    t.submit_fails(
        &v2(1, "gsu2_set2", &[(SECP, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    t.submit_fails(
        &v2(1, "gsu2_set2", &[(MLDSA, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    let mut vaa = v2(1, "gsu2_set2", &[(SECP, QUORUM), (MLDSA, QUORUM)]);
    let last = vaa.len() - unhex(&body("gsu2_set2").body).len() - 1;
    vaa[last] ^= 1;
    t.submit_fails(&vaa, "GuardianSignatureError");
    t.submit(&v2(1, "gsu2_set2", &[(SECP, QUORUM), (MLDSA, QUORUM)]));
    assert_eq!(t.wh.get_guardian_set_index(), 2);

    // Ordinary VAAs still need only one accepted scheme
    t.verify(&v1(2, "message", QUORUM));
    t.verify(&v2(2, "message", &[(MLDSA, QUORUM)]));
}

#[test]
fn governance_required_empty_means_any_accepted_scheme() {
    let mut t = Test::with_set1();
    t.submit(&v1(1, "policy1_governance_any", QUORUM));
    t.submit(&v2(1, "set_fee", &[(MLDSA, QUORUM)]));
    assert_eq!(t.wh.message_fee(), 7);
}

#[test]
fn original_guardian_set_upgrade() {
    // Allowed while only secp256k1 is accepted
    let mut t = Test::new();
    t.submit(&v1(0, "gsu1_set1", QUORUM));
    assert_eq!(t.wh.get_guardian_set_schemes(1), vec![SECP]);
    assert!(t.wh.get_guardian_set_commitments(1, SECP).is_empty());

    // Rejected once another scheme is accepted, since it would install a set
    // without its keys
    let mut t = Test::with_mldsa65_accepted();
    t.submit_fails(&v1(1, "gsu1_set2", QUORUM), "UseGuardianSetUpgradeV2");
}

#[test]
fn upgrade_v2_keeps_keys_of_accepted_schemes() {
    let mut t = Test::with_mldsa65_accepted();
    t.submit_fails(
        &v1(1, "gsu2_set2_secp_only", QUORUM),
        "MissingKeysForAcceptedScheme",
    );
    t.submit(&v1(1, "gsu2_set2", QUORUM));
}

#[test]
fn additional_required_schemes() {
    let t = Test::with_mldsa65_accepted();
    let both = v2(1, "message", &[(SECP, QUORUM), (MLDSA, QUORUM)]);
    t.verify_with(&both, &[MLDSA]);
    t.verify_with(&both, &[SECP, MLDSA]);
    assert_panics(
        || t.verify_with(&v2(1, "message", &[(SECP, QUORUM)]), &[MLDSA]),
        "MissingSignaturesForRequiredScheme",
    );
    assert_panics(
        || t.verify_with(&v1(1, "message", QUORUM), &[MLDSA]),
        "MissingSignaturesForRequiredScheme",
    );
    // Required schemes are verified even if another reached quorum first
    let mut bad = both.clone();
    let last = bad.len() - unhex(&body("message").body).len() - 1;
    bad[last] ^= 1;
    t.verify(&bad);
    assert_panics(|| t.verify_with(&bad, &[MLDSA]), "GuardianSignatureError");
    // Only accepted schemes can be required
    assert_panics(|| t.verify_with(&both, &[2]), "RequiredSchemeNotAccepted");
}

#[test]
fn required_mldsa65() {
    let mut t = Test::with_mldsa65_accepted();
    t.submit(&v1(1, "policy2_governance", QUORUM));
    t.submit(&v2(
        1,
        "policy3_require",
        &[(SECP, QUORUM), (MLDSA, QUORUM)],
    ));
    assert_eq!(
        t.policy(),
        (vec![SECP, MLDSA], vec![MLDSA], vec![SECP, MLDSA], 3)
    );

    t.verify(&v2(1, "message", &[(MLDSA, QUORUM)]));
    t.verify(&v2(1, "message", &[(SECP, QUORUM), (MLDSA, ALL)]));
    t.verify_fails(
        &v1(1, "message", QUORUM),
        "MissingSignaturesForRequiredScheme",
    );
    t.verify_fails(
        &v2(1, "message", &[(SECP, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    t.verify_fails(&v2(1, "message", &[(MLDSA, &[0, 1])]), "ContractError");
}

#[test]
fn mldsa65_block_failures() {
    let t = Test::with_mldsa65_accepted();
    let required = |vaa: &[u8]| t.verify_with(vaa, &[MLDSA]);
    let body_bytes = unhex(&body("message").body);

    // A signature by another guardian
    let swapped = raw_block(
        MLDSA,
        &[
            (0, signature("message", MLDSA, 1)),
            (1, signature("message", MLDSA, 0)),
            (2, signature("message", MLDSA, 2)),
        ],
    );
    assert_panics(
        || required(&raw_v2(1, &[swapped], &body_bytes)),
        "GuardianSignatureError",
    );

    // A signature of another message
    let other = raw_block(
        MLDSA,
        &[
            (0, signature("message", MLDSA, 0)),
            (1, signature("set_fee", MLDSA, 1)),
            (2, signature("message", MLDSA, 2)),
        ],
    );
    assert_panics(
        || required(&raw_v2(1, &[other], &body_bytes)),
        "GuardianSignatureError",
    );

    // A guardian index beyond the set
    let beyond = raw_block(
        MLDSA,
        &[
            (0, signature("message", MLDSA, 0)),
            (1, signature("message", MLDSA, 1)),
            (4, signature("message", MLDSA, 2)),
        ],
    );
    assert_panics(
        || required(&raw_v2(1, &[beyond], &body_bytes)),
        "GuardianIndexOutOfBounds",
    );

    // Signatures of the wrong length make the block invalid without
    // reaching the host function, which would abort
    for len in [MLDSA65_SIGNATURE_LEN - 1, MLDSA65_SIGNATURE_LEN + 1, 65] {
        let sigs: Vec<_> = (0..3)
            .map(|g| {
                let mut s = signature("message", MLDSA, g);
                s.resize(len, 0);
                (g, s)
            })
            .collect();
        let vaa = raw_v2(
            1,
            &[block("message", SECP, QUORUM), raw_block(MLDSA, &sigs)],
            &body_bytes,
        );
        t.verify(&vaa);
        assert_panics(|| required(&vaa), "InvalidSignatureLength");
    }
}

/// A signature of the right length that does not decode
#[test]
fn mldsa65_malformed_signature() {
    let t = Test::with_mldsa65_accepted();
    let body_bytes = unhex(&body("message").body);
    // The last 4 + 55 bytes of an ML-DSA-65 signature encode the hints: the
    // positions of up to 55 hints, then each polynomial's running count. A
    // count beyond 55 is malformed.
    let mut s = signature("message", MLDSA, 0);
    let n = s.len();
    for b in &mut s[n - 6..] {
        *b = 0xff;
    }
    let sigs = vec![
        (0, s),
        (1, signature("message", MLDSA, 1)),
        (2, signature("message", MLDSA, 2)),
    ];
    // The host function rejects it rather than aborting, so it only makes
    // the block invalid
    let vaa = raw_v2(
        1,
        &[block("message", SECP, QUORUM), raw_block(MLDSA, &sigs)],
        &body_bytes,
    );
    t.verify(&vaa);
    assert_panics(|| t.verify_with(&vaa, &[MLDSA]), "GuardianSignatureError");
}

#[test]
fn unpublished_key() {
    let mut t = Test::new();
    t.submit(&v1(0, "gsu2_set1", QUORUM));
    // Keys need not be published for the policy to accept the scheme
    t.publish_keys(&[0, 1, 2]);
    t.submit(&v1(1, "policy1_accept", QUORUM));
    t.verify(&v2(1, "message", &[(MLDSA, &[0, 1, 2])]));
    t.verify_fails(
        &v2(1, "message", &[(MLDSA, &[1, 2, 3])]),
        "PublicKeyNotPublished",
    );
    t.publish_keys(&[3]);
    t.verify(&v2(1, "message", &[(MLDSA, &[1, 2, 3])]));
}

#[test]
fn disable_and_accept_again() {
    let mut t = Test::with_mldsa65_accepted();
    t.submit(&v1(1, "policy4_disable_mldsa65", QUORUM));
    assert_eq!(t.policy(), (vec![SECP], vec![], vec![SECP], 4));
    t.verify_fails(&v2(1, "message", &[(MLDSA, QUORUM)]), "NoQuorum");
    t.verify(&v2(1, "message", &[(SECP, QUORUM), (MLDSA, QUORUM)]));
    t.submit(&v1(1, "policy5_accept", QUORUM));
    t.verify(&v2(1, "message", &[(MLDSA, QUORUM)]));
}

/// The full rollout: accept, require for governance, require, then retire
/// secp256k1, and a guardian set without secp256k1 keys
#[test]
fn retire_secp256k1() {
    let mut t = Test::with_mldsa65_accepted();
    t.submit(&v1(1, "policy2_governance", QUORUM));
    let both: &[(u8, &[u8])] = &[(SECP, QUORUM), (MLDSA, QUORUM)];
    t.submit(&v2(1, "policy3_require", both));
    t.submit(&v2(1, "policy4_retire_secp", both));
    assert_eq!(t.policy(), (vec![MLDSA], vec![MLDSA], vec![MLDSA], 4));

    t.verify_fails(&v1(1, "message", QUORUM), "Secp256k1NotAccepted");
    t.verify_fails(
        &v2(1, "message", &[(SECP, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    t.verify(&v2(1, "message", &[(MLDSA, QUORUM)]));
    // secp256k1 signatures are ignored: corrupt the first one, after the
    // header (6), block header (6) and guardian index (1)
    let mut vaa = v2(1, "message", &[(SECP, QUORUM), (MLDSA, QUORUM)]);
    vaa[13] ^= 1;
    t.verify(&vaa);

    t.submit(&v2(1, "gsu2_set2_mldsa65_only", &[(MLDSA, QUORUM)]));
    assert_eq!(t.wh.get_guardian_set_schemes(2), vec![MLDSA]);
    assert_eq!(t.wh.get_guardian_set_size(2), 4);
    t.verify(&v2(2, "message", &[(MLDSA, QUORUM)]));
    // A set without secp256k1 keys has no addresses
    t.verify_fails(
        &v2(2, "message", &[(SECP, QUORUM)]),
        "MissingSignaturesForRequiredScheme",
    );
    t.submit_fails(
        &v2(2, "policy5_accept", &[(MLDSA, QUORUM)]),
        "AcceptedSchemeHasNoKeys",
    );
}

// --- Key publication ---

#[test]
fn publish_public_key() {
    let mut t = Test::new();
    let g = &fixtures().guardians[0];
    let commitment = g.commitments[&MLDSA].clone();
    assert_eq!(t.wh.get_public_key(commitment.clone()), None);

    // Too little deposit for the storage
    context(START, NearToken::from_yoctonear(1));
    assert_panics(
        || t.wh.publish_public_key(MLDSA, g.mldsa65_public_key.clone()),
        "DepositUnderflowForPublicKey",
    );

    context(START, NearToken::from_near(1));
    assert_eq!(
        t.wh.publish_public_key(MLDSA, g.mldsa65_public_key.clone()),
        commitment
    );
    assert_eq!(
        t.wh.get_public_key(commitment.clone()),
        Some(g.mldsa65_public_key.clone())
    );

    // Publishing again stores nothing more
    let storage = env::storage_usage();
    context(START, NearToken::from_yoctonear(1));
    assert_eq!(
        t.wh.publish_public_key(MLDSA, g.mldsa65_public_key.clone()),
        commitment
    );
    assert_eq!(env::storage_usage(), storage);

    context(START, NearToken::from_near(1));
    assert_panics(
        || {
            t.wh.publish_public_key(MLDSA, g.mldsa65_public_key[2..].to_string())
        },
        "InvalidPublicKeyLength",
    );
    assert_panics(
        || t.wh.publish_public_key(2, g.mldsa65_public_key.clone()),
        "UnsupportedScheme",
    );
    assert_panics(
        || t.wh.publish_public_key(SECP, g.mldsa65_public_key.clone()),
        "UnsupportedScheme",
    );
    assert_panics(
        || t.wh.get_public_key("00".to_string()),
        "InvalidCommitment",
    );
    t.publish_keys(ALL);
}

// --- Migration ---

/// The state of the deployed contract, as near-sdk 4 wrote it, migrates
#[test]
fn migrate_from_v1_state() {
    context(START, NearToken::from_near(0));
    let old = OldWormhole {
        guardians:             LookupMap::new(b"gs".to_vec()),
        dups:                  UnorderedSet::new(b"d".to_vec()),
        emitters:              LookupMap::new(b"e".to_vec()),
        guardian_set_expirity: DAY,
        guardian_set_index:    4,
        owner_pk:              owner(),
        upgrade_hash:          vec![1, 2, 3],
        message_fee:           5,
        bank:                  6,
    };
    let bytes = near_sdk::borsh::to_vec(&old).unwrap();

    // The layout near-sdk 4 used: LookupMap { prefix }, UnorderedSet {
    // element_index: LookupMap, elements: Vector { len, prefix } }, and
    // PublicKey as its bytes, curve type first
    let mut expected = vec![];
    let push_vec = |e: &mut Vec<u8>, v: &[u8]| {
        e.extend_from_slice(&(v.len() as u32).to_le_bytes());
        e.extend_from_slice(v);
    };
    push_vec(&mut expected, b"gs");
    push_vec(&mut expected, b"di");
    expected.extend_from_slice(&0u64.to_le_bytes());
    push_vec(&mut expected, b"de");
    push_vec(&mut expected, b"e");
    expected.extend_from_slice(&DAY.to_le_bytes());
    expected.extend_from_slice(&4u32.to_le_bytes());
    let mut pk = vec![0u8];
    pk.extend_from_slice(&bs58_decode("6E8sCci9badyRkXb3JoRpBj5p8C6Tw41ELDZoiihKEtp"));
    push_vec(&mut expected, &pk);
    push_vec(&mut expected, &[1, 2, 3]);
    expected.extend_from_slice(&5u128.to_le_bytes());
    expected.extend_from_slice(&6u128.to_le_bytes());
    assert_eq!(bytes, expected);

    env::state_write(&old);
    let wh = Wormhole::migrate();
    assert_eq!(wh.guardian_set_index, 4);
    assert_eq!(wh.guardian_set_expirity, DAY);
    assert_eq!(wh.owner_pk, owner());
    assert_eq!(wh.upgrade_hash, vec![1, 2, 3]);
    assert_eq!(wh.message_fee, 5);
    assert_eq!(wh.bank, 6);
    assert_eq!(
        wh.get_verification_policy(),
        crate::VerificationPolicyView {
            index:               U64(0),
            accepted:            vec![SECP],
            required:            vec![],
            governance_required: vec![SECP],
        }
    );
}

/// A minimal base58 decoder, for the test key above
fn bs58_decode(s: &str) -> Vec<u8> {
    const ALPHABET: &[u8] = b"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
    let mut n: Vec<u8> = vec![];
    for c in s.bytes() {
        let mut carry = ALPHABET.iter().position(|a| *a == c).unwrap() as u32;
        for b in n.iter_mut().rev() {
            carry += (*b as u32) * 58;
            *b = carry as u8;
            carry >>= 8;
        }
        while carry > 0 {
            n.insert(0, carry as u8);
            carry >>= 8;
        }
    }
    let zeros = s.bytes().take_while(|c| *c == b'1').count();
    let mut out = vec![0; zeros];
    out.extend(n);
    out
}

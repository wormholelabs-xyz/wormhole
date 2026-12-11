//! Direct on-chain guardian attestation: guardian sets whose guardians approve VAAs by signing an
//! `Attest` instruction from their Solana account instead of producing secp256k1 signatures.

use libsecp256k1::SecretKey;
use solana_program::pubkey::Pubkey;
use solana_program_test::{
    tokio,
    BanksClient,
    BanksClientError,
    ProgramTestContext,
};
use solana_sdk::{
    commitment_config::CommitmentLevel,
    signature::{
        Keypair,
        Signer,
    },
};
use solitaire::{
    processors::seeded::Seeded,
    AccountState,
};

use bridge::{
    accounts::{
        vaa_digest,
        Bridge,
        BridgeData,
        GuardianAccountsData,
        GuardianAccountsDerivationData,
        GuardianSet,
        GuardianSetData,
        GuardianSetDerivationData,
        GuardianAccounts,
        PostedVAA,
        PostedVAAData,
        PostedVAADerivationData,
        SignatureSetData,
    },
    instructions,
    types::GovernancePayloadGuardianAccountSetChange,
    SerializeGovernancePayload,
};

// Shared with integration.rs, which uses more of it.
#[allow(dead_code)]
mod common;

// See integration.rs: the program must be built with this key's pubkey as `EMITTER_ADDRESS`.
const GOVERNANCE_KEY: [u8; 64] = [
    240, 133, 120, 113, 30, 67, 38, 184, 197, 72, 234, 99, 241, 21, 58, 225, 41, 157, 171, 44, 196,
    163, 134, 236, 92, 148, 110, 68, 127, 114, 177, 0, 173, 253, 199, 9, 242, 142, 201, 174, 108,
    197, 18, 102, 115, 0, 31, 205, 127, 188, 191, 56, 171, 228, 20, 247, 149, 170, 141, 231, 147,
    88, 97, 199,
];

/// 4 guardians, so quorum is 3.
const NUM_GUARDIANS: usize = 4;

struct Setup {
    test_ctx: ProgramTestContext,
    program: Pubkey,
    /// secp256k1 keys of guardian set 0.
    secret: Vec<SecretKey>,
    governance: Keypair,
    governance_sequence: u64,
}

impl Setup {
    async fn new() -> Self {
        let (public, secret) = common::generate_keys(NUM_GUARDIANS as u8);
        let (mut test_ctx, program) = common::setup().await;
        common::initialize(
            &mut test_ctx.banks_client,
            program,
            &test_ctx.payer,
            &public,
            500,
        )
        .await
        .unwrap();
        Setup {
            test_ctx,
            program,
            secret,
            governance: Keypair::from_bytes(&GOVERNANCE_KEY).unwrap(),
            governance_sequence: 0,
        }
    }

    fn client(&mut self) -> &mut BanksClient {
        &mut self.test_ctx.banks_client
    }

    fn payer(&self) -> Keypair {
        Keypair::from_bytes(&self.test_ctx.payer.to_bytes()).unwrap()
    }

    /// Attests `hash` as guardian `guardian_index` of `guardian_set_index`, signed by `attester`.
    async fn attest(
        &mut self,
        attester: &Keypair,
        guardian_set_index: u32,
        guardian_index: u8,
        hash: [u8; 32],
    ) -> Result<(), BanksClientError> {
        self.attest_many(attester, guardian_set_index, guardian_index, &[hash])
            .await
    }

    /// Attests several hashes in one transaction.
    async fn attest_many(
        &mut self,
        attester: &Keypair,
        guardian_set_index: u32,
        guardian_index: u8,
        hashes: &[[u8; 32]],
    ) -> Result<(), BanksClientError> {
        let payer = self.payer();
        let ixs: Vec<_> = hashes
            .iter()
            .map(|hash| {
                instructions::attest(
                    self.program,
                    payer.pubkey(),
                    attester.pubkey(),
                    guardian_set_index,
                    guardian_index,
                    *hash,
                )
                .unwrap()
            })
            .collect();
        common::execute(
            self.client(),
            &payer,
            &[&payer, attester],
            &ixs,
            CommitmentLevel::Processed,
        )
        .await
    }

    async fn post_vaa(
        &mut self,
        signature_set: Pubkey,
        vaa: bridge::PostVAAData,
    ) -> Result<(), BanksClientError> {
        let payer = self.payer();
        let program = self.program;
        common::post_vaa(self.client(), &program, &payer, signature_set, vaa).await
    }

    /// Builds a governance VAA for a guardian account set upgrade to `new_index`, under guardian
    /// set `guardian_set_index`. Returns the VAA, its body hash and its governance sequence.
    fn account_set_vaa(
        &mut self,
        payload: Vec<u8>,
        guardian_set_index: u32,
    ) -> (bridge::PostVAAData, [u8; 32], u64) {
        let sequence = self.governance_sequence;
        self.governance_sequence += 1;
        let (vaa, hash, _) =
            common::generate_vaa(&self.governance, payload, 0, sequence, guardian_set_index, 1);
        (vaa, hash, sequence)
    }

    /// Posts a governance VAA approved by the secp256k1 signatures of guardian set 0.
    async fn post_signed(&mut self, vaa: bridge::PostVAAData, hash: [u8; 32]) {
        let payer = self.payer();
        let program = self.program;
        let secret = self.secret.clone();
        let signature_set =
            common::verify_signatures(self.client(), &program, &payer, hash, &secret, 0)
                .await
                .unwrap();
        self.post_vaa(signature_set, vaa).await.unwrap();
    }

    async fn upgrade_guardian_account_set(
        &mut self,
        hash: [u8; 32],
        old_index: u32,
        new_index: u32,
        sequence: u64,
    ) -> Result<(), BanksClientError> {
        let payer = self.payer();
        let message = posted_vaa_address(&self.program, hash);
        let ix = instructions::upgrade_guardian_account_set(
            self.program,
            payer.pubkey(),
            message,
            self.governance.pubkey(),
            old_index,
            new_index,
            sequence,
        );
        common::execute(
            self.client(),
            &payer,
            &[&payer],
            &[ix],
            CommitmentLevel::Processed,
        )
        .await
    }

    /// Installs guardian set 1, made of attesting accounts, using the signatures of guardian set 0.
    async fn install_account_set(&mut self) -> Vec<Keypair> {
        let attesters: Vec<Keypair> = (0..NUM_GUARDIANS).map(|_| Keypair::new()).collect();
        let (vaa, hash, sequence) = self.account_set_vaa(account_set_payload(1, &attesters), 0);
        self.post_signed(vaa, hash).await;
        self.upgrade_guardian_account_set(hash, 0, 1, sequence)
            .await
            .unwrap();
        attesters
    }

    /// A message VAA under `guardian_set_index`, and its body hash.
    fn message_vaa(&self, guardian_set_index: u32, sequence: u64) -> (bridge::PostVAAData, [u8; 32]) {
        let emitter = Keypair::new();
        let (vaa, hash, _) =
            common::generate_vaa(&emitter, vec![1, 2, 3], 0, sequence, guardian_set_index, 2);
        (vaa, hash)
    }
}

fn account_set_payload(new_index: u32, attesters: &[Keypair]) -> Vec<u8> {
    GovernancePayloadGuardianAccountSetChange {
        new_guardian_set_index: new_index,
        new_guardian_accounts: attesters.iter().map(|k| k.pubkey().to_bytes()).collect(),
    }
    .try_to_vec()
    .unwrap()
}

fn posted_vaa_address(program: &Pubkey, hash: [u8; 32]) -> Pubkey {
    PostedVAA::<'_, { AccountState::MaybeInitialized }>::key(
        &PostedVAADerivationData {
            payload_hash: hash.to_vec(),
        },
        program,
    )
}

#[tokio::test]
async fn guardian_account_set_upgrade() {
    let mut s = Setup::new().await;
    let attesters = s.install_account_set().await;
    let program = s.program;

    let bridge: BridgeData = common::get_account_data(
        s.client(),
        Bridge::<'_, { AccountState::Uninitialized }>::key(None, &program),
    )
    .await;
    assert_eq!(bridge.guardian_set_index, 1);

    let guardian_set: GuardianSetData = common::get_account_data(
        s.client(),
        GuardianSet::<'_, { AccountState::Uninitialized }>::key(
            &GuardianSetDerivationData { index: 1 },
            &program,
        ),
    )
    .await;
    assert_eq!(guardian_set.index, 1);
    assert_eq!(guardian_set.keys, vec![[0u8; 20]; NUM_GUARDIANS]);
    assert_eq!(guardian_set.expiration_time, 0);

    let guardian_accounts: GuardianAccountsData = common::get_account_data(
        s.client(),
        GuardianAccounts::<'_, { AccountState::Uninitialized }>::key(
            &GuardianAccountsDerivationData { index: 1 },
            &program,
        ),
    )
    .await;
    assert_eq!(guardian_accounts.index, 1);
    assert_eq!(
        guardian_accounts.accounts,
        attesters
            .iter()
            .map(|k| k.pubkey().to_bytes())
            .collect::<Vec<_>>()
    );

    let old_set: GuardianSetData = common::get_account_data(
        s.client(),
        GuardianSet::<'_, { AccountState::Uninitialized }>::key(
            &GuardianSetDerivationData { index: 0 },
            &program,
        ),
    )
    .await;
    assert_ne!(old_set.expiration_time, 0);
}

#[tokio::test]
async fn attestations_post_vaa() {
    let mut s = Setup::new().await;
    let attesters = s.install_account_set().await;
    let program = s.program;

    let (vaa, hash) = s.message_vaa(1, 0);
    let attestation = instructions::attestation_address(&program, 1, vaa_digest(&hash));

    s.attest(&attesters[0], 1, 0, hash).await.unwrap();
    s.attest(&attesters[2], 1, 2, hash).await.unwrap();
    // Attesting twice is harmless.
    s.attest(&attesters[2], 1, 2, hash).await.unwrap();

    // Two of four guardians: no quorum.
    assert!(s.post_vaa(attestation, vaa.clone()).await.is_err());

    s.attest(&attesters[3], 1, 3, hash).await.unwrap();

    let signature_set: SignatureSetData = common::get_account_data(s.client(), attestation).await;
    assert_eq!(signature_set.signatures, vec![true, false, true, true]);
    assert_eq!(signature_set.hash, hash);
    assert_eq!(signature_set.guardian_set_index, 1);

    s.post_vaa(attestation, vaa.clone()).await.unwrap();

    let posted: PostedVAAData =
        common::get_account_data(s.client(), posted_vaa_address(&program, hash)).await;
    assert_eq!(posted.message.vaa_signature_account, attestation);
    assert_eq!(posted.message.payload, vaa.payload);
    assert_eq!(posted.message.sequence, vaa.sequence);
}

#[test]
fn attestation_digest_is_the_signed_vaa_digest() {
    // generate_vaa returns keccak256(body) and the digest guardians sign with secp256k1.
    let (_, hash, signed_digest) =
        common::generate_vaa(&Keypair::new(), vec![1, 2, 3], 0, 0, 1, 2);
    assert_eq!(vaa_digest(&hash), signed_digest);
}

#[tokio::test]
async fn attest_many_in_one_transaction() {
    let mut s = Setup::new().await;
    let attesters = s.install_account_set().await;
    let program = s.program;

    let vaas: Vec<_> = (0..4).map(|i| s.message_vaa(1, i)).collect();
    let hashes: Vec<[u8; 32]> = vaas.iter().map(|(_, h)| *h).collect();

    for i in 0..3 {
        s.attest_many(&attesters[i], 1, i as u8, &hashes)
            .await
            .unwrap();
    }

    for (vaa, hash) in vaas {
        s.post_vaa(
            instructions::attestation_address(&program, 1, vaa_digest(&hash)),
            vaa,
        )
            .await
            .unwrap();
    }
}

#[tokio::test]
async fn attest_rejects_wrong_account() {
    let mut s = Setup::new().await;
    let attesters = s.install_account_set().await;
    let (_, hash) = s.message_vaa(1, 0);

    // Guardian 1's account cannot attest as guardian 0, nor can an unknown account.
    assert!(s.attest(&attesters[1], 1, 0, hash).await.is_err());
    assert!(s.attest(&Keypair::new(), 1, 0, hash).await.is_err());
    // Out of bounds.
    assert!(s.attest(&attesters[0], 1, NUM_GUARDIANS as u8, hash).await.is_err());
    // Guardian set 2 does not exist.
    assert!(s.attest(&attesters[0], 2, 0, hash).await.is_err());

    s.attest(&attesters[0], 1, 0, hash).await.unwrap();
}

#[tokio::test]
async fn attest_rejects_set_without_accounts() {
    let mut s = Setup::new().await;
    let (_, hash) = s.message_vaa(0, 0);

    // Guardian set 0 was created with secp256k1 keys and has no attesting accounts.
    assert!(s.attest(&Keypair::new(), 0, 0, hash).await.is_err());
}

#[tokio::test]
async fn account_set_rejects_signatures() {
    let mut s = Setup::new().await;
    s.install_account_set().await;
    let program = s.program;
    let payer = s.payer();
    let secret = s.secret.clone();
    let (_, hash) = s.message_vaa(1, 0);

    // Set 0's keys signing for set 1, whose keys are all zero.
    assert!(
        common::verify_signatures(s.client(), &program, &payer, hash, &secret, 1)
            .await
            .is_err()
    );
}

#[tokio::test]
async fn governance_by_attestation() {
    let mut s = Setup::new().await;
    let attesters = s.install_account_set().await;

    // Guardian set 1 approves the next upgrade by attestation alone.
    let next: Vec<Keypair> = (0..NUM_GUARDIANS).map(|_| Keypair::new()).collect();
    let (vaa, hash, sequence) = s.account_set_vaa(account_set_payload(2, &next), 1);
    for i in 0..3 {
        s.attest(&attesters[i], 1, i as u8, hash).await.unwrap();
    }
    let attestation = instructions::attestation_address(&s.program, 1, vaa_digest(&hash));
    s.post_vaa(attestation, vaa).await.unwrap();
    s.upgrade_guardian_account_set(hash, 1, 2, sequence)
        .await
        .unwrap();

    let (_, message_hash) = s.message_vaa(2, 0);
    s.attest(&next[0], 2, 0, message_hash).await.unwrap();
    assert!(s.attest(&attesters[0], 2, 0, message_hash).await.is_err());
}

/// Posts a guardian account set upgrade signed by guardian set 0 and returns whether applying it
/// succeeded.
async fn try_upgrade(s: &mut Setup, payload: Vec<u8>, new_index: u32) -> bool {
    let (vaa, hash, sequence) = s.account_set_vaa(payload, 0);
    s.post_signed(vaa, hash).await;
    s.upgrade_guardian_account_set(hash, 0, new_index, sequence)
        .await
        .is_ok()
}

#[tokio::test]
async fn account_set_validation() {
    let attesters: Vec<Keypair> = (0..NUM_GUARDIANS).map(|_| Keypair::new()).collect();
    let accounts: Vec<[u8; 32]> = attesters.iter().map(|k| k.pubkey().to_bytes()).collect();
    let payload = |index: u32, accounts: Vec<[u8; 32]>| {
        GovernancePayloadGuardianAccountSetChange {
            new_guardian_set_index: index,
            new_guardian_accounts: accounts,
        }
        .try_to_vec()
        .unwrap()
    };

    // Duplicate account.
    let mut s = Setup::new().await;
    let mut duplicate = accounts.clone();
    duplicate[3] = duplicate[0];
    assert!(!try_upgrade(&mut s, payload(1, duplicate), 1).await);

    // Zero account.
    let mut zero = accounts.clone();
    zero[2] = [0u8; 32];
    assert!(!try_upgrade(&mut s, payload(1, zero), 1).await);

    // Empty set.
    assert!(!try_upgrade(&mut s, payload(1, vec![]), 1).await);

    // Index not incremented by one.
    assert!(!try_upgrade(&mut s, payload(2, accounts.clone()), 2).await);

    // Chain 0 (all chains): bytes 33..35 of the payload are the chain.
    let mut all_chains = payload(1, accounts.clone());
    all_chains[33] = 0;
    all_chains[34] = 0;
    assert!(!try_upgrade(&mut s, all_chains, 1).await);

    // The valid upgrade still applies afterwards.
    assert!(try_upgrade(&mut s, payload(1, accounts), 1).await);
}

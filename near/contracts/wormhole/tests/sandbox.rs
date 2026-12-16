//! The Core contract on a nearcore 2.14 sandbox (protocol 87, the first with
//! the `ml_dsa_verify` host function), with the fixtures of the unit tests
//! (src/tests/fixtures.json, from node/hack/mldsa65_vectors).
//!
//! These tests download a nearcore sandbox binary, so they are ignored by
//! default. Build the contract first:
//!
//!   cargo build --target wasm32-unknown-unknown --release
//!   cargo test --test sandbox -- --ignored
//!
//! `upgrade_from_deployed_contract` also needs the wasm of the contract
//! before VAA v2, built from main with its own toolchain, in OLD_WORMHOLE_WASM.
//! `token_bridge_vaa_v2` needs the token bridge's wasm, built in
//! ../token-bridge with its own toolchain (after ../ft, which it embeds).

use {
    anyhow::{
        ensure,
        Result,
    },
    near_workspaces::{
        network::Sandbox,
        result::ExecutionFinalResult,
        types::NearToken,
        Account,
        Contract,
        Worker,
    },
    serde::Deserialize,
    serde_json::json,
    sha2::{
        Digest,
        Sha256,
    },
    sha3::Keccak256,
    std::collections::HashMap,
};

const SANDBOX_VERSION: &str = "2.14.0";
const WASM: &str = "target/wasm32-unknown-unknown/release/near_wormhole.wasm";
const TOKEN_BRIDGE_WASM: &str =
    "../token-bridge/target/wasm32-unknown-unknown/release/near_token_bridge.wasm";

const SECP: u8 = 1;
const MLDSA: u8 = 3;
const QUORUM: &[u8] = &[0, 1, 2];

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct GuardianFixture {
    address:            String,
    mldsa65_public_key: String,
}

#[derive(Deserialize)]
struct BodyFixture {
    body:       String,
    signatures: HashMap<u8, Vec<String>>,
}

#[derive(Deserialize)]
struct Fixtures {
    guardians: Vec<GuardianFixture>,
    bodies:    HashMap<String, BodyFixture>,
}

fn fixtures() -> Fixtures {
    serde_json::from_str(include_str!("../src/tests/fixtures.json")).unwrap()
}

fn unhex(s: &str) -> Vec<u8> {
    hex::decode(s).unwrap()
}

fn keccak256(data: &[u8]) -> Vec<u8> {
    Keccak256::digest(data).to_vec()
}

/// A VAA of a fixture body: v1 if `blocks` is only secp256k1 and `v1`,
/// otherwise v2 with a block for each (scheme, guardians)
fn vaa(f: &Fixtures, version: u8, gsi: u32, name: &str, blocks: &[(u8, &[u8])]) -> String {
    let b = &f.bodies[name];
    let mut v = vec![version];
    v.extend_from_slice(&gsi.to_be_bytes());
    if version == 1 {
        let (_, guardians) = blocks[0];
        v.push(guardians.len() as u8);
        for g in guardians {
            v.push(*g);
            v.extend_from_slice(&unhex(&b.signatures[&SECP][*g as usize]));
        }
    } else {
        v.push(blocks.len() as u8);
        for (scheme, guardians) in blocks {
            let sigs: Vec<_> = guardians
                .iter()
                .map(|g| unhex(&b.signatures[scheme][*g as usize]))
                .collect();
            let len = 1 + sigs.iter().map(|s| 1 + s.len()).sum::<usize>();
            v.push(*scheme);
            v.extend_from_slice(&(len as u32).to_be_bytes());
            v.push(sigs.len() as u8);
            for (g, s) in guardians.iter().zip(sigs) {
                v.push(*g);
                v.extend_from_slice(&s);
            }
        }
    }
    v.extend_from_slice(&unhex(&b.body));
    hex::encode(v)
}

fn failure_message(result: &ExecutionFinalResult) -> String {
    format!("{:?}", result.clone().into_result().err())
}

struct Env {
    worker:   Worker<Sandbox>,
    contract: Contract,
    relayer:  Account,
    f:        Fixtures,
}

impl Env {
    /// Deploys `wasm` and boots guardian set 0 of the fixture guardians
    async fn new(wasm: &[u8]) -> Result<Env> {
        let worker = near_workspaces::sandbox_with_version(SANDBOX_VERSION).await?;
        let contract = worker.dev_deploy(wasm).await?;
        let relayer = worker.dev_create_account().await?;
        let f = fixtures();
        let addresses: Vec<_> = f.guardians.iter().map(|g| g.address.clone()).collect();
        contract
            .call("boot_wormhole")
            .args_json(json!({ "gset": 0, "addresses": addresses }))
            .transact()
            .await?
            .into_result()?;
        Ok(Env {
            worker,
            contract,
            relayer,
            f,
        })
    }

    async fn submit_result(&self, vaa: &str) -> Result<ExecutionFinalResult> {
        Ok(self
            .relayer
            .call(self.contract.id(), "submit_vaa")
            .args_json(json!({ "vaa": vaa }))
            .deposit(NearToken::from_near(1))
            .max_gas()
            .transact()
            .await?)
    }

    async fn submit(&self, vaa: &str) -> Result<()> {
        let r = self.submit_result(vaa).await?;
        ensure!(r.is_success(), "submit_vaa failed: {}", failure_message(&r));
        Ok(())
    }

    async fn submit_fails(&self, vaa: &str, expected: &str) -> Result<()> {
        let r = self.submit_result(vaa).await?;
        let message = failure_message(&r);
        ensure!(
            r.is_failure() && message.contains(expected),
            "expected {expected}, got {message}"
        );
        Ok(())
    }

    /// verify_vaa_with_required_schemes, as a transaction so that its gas is measured
    async fn verify(&self, vaa: &str, required: &[u8]) -> Result<ExecutionFinalResult> {
        Ok(self
            .relayer
            .call(self.contract.id(), "verify_vaa_with_required_schemes")
            .args_json(json!({ "vaa": vaa, "additional_required_schemes": required }))
            .max_gas()
            .transact()
            .await?)
    }

    async fn view<T: serde::de::DeserializeOwned>(
        &self,
        method: &str,
        args: serde_json::Value,
    ) -> Result<T> {
        Ok(self.contract.view(method).args_json(args).await?.json()?)
    }

    async fn publish_keys(&self) -> Result<()> {
        for g in &self.f.guardians {
            self.relayer
                .call(self.contract.id(), "publish_public_key")
                .args_json(json!({ "scheme_id": MLDSA, "public_key": g.mldsa65_public_key }))
                .deposit(NearToken::from_millinear(100))
                .max_gas()
                .transact()
                .await?
                .into_result()?;
        }
        Ok(())
    }

    /// From guardian set 0 and the initial policy, through accepting and
    /// requiring ML-DSA-65
    async fn roll_out_mldsa65(&self) -> Result<()> {
        let f = &self.f;
        self.publish_keys().await?;
        self.submit(&vaa(f, 1, 0, "gsu2_set1", &[(SECP, QUORUM)]))
            .await?;
        let schemes: Vec<u8> = self
            .view("get_guardian_set_schemes", json!({ "index": 1 }))
            .await?;
        ensure!(schemes == vec![1, 2, 3], "{schemes:?}");

        self.submit(&vaa(f, 1, 1, "policy1_accept", &[(SECP, QUORUM)]))
            .await?;
        let message_mldsa = vaa(f, 2, 1, "message", &[(MLDSA, QUORUM)]);
        let r = self.verify(&message_mldsa, &[]).await?;
        ensure!(r.is_success(), "{}", failure_message(&r));
        println!(
            "verify_vaa with 3 ML-DSA-65 signatures: {} Tgas",
            r.total_gas_burnt.as_tgas()
        );

        // Governance with both schemes once ML-DSA-65 is governance-required
        self.submit(&vaa(f, 1, 1, "policy2_governance", &[(SECP, QUORUM)]))
            .await?;
        let both: &[(u8, &[u8])] = &[(SECP, QUORUM), (MLDSA, QUORUM)];
        self.submit_fails(
            &vaa(f, 1, 1, "policy3_require", &[(SECP, QUORUM)]),
            "MissingSignaturesForRequiredScheme",
        )
        .await?;
        self.submit(&vaa(f, 2, 1, "policy3_require", both)).await?;

        // ML-DSA-65 is required
        let r = self
            .verify(&vaa(f, 1, 1, "message", &[(SECP, QUORUM)]), &[])
            .await?;
        ensure!(
            failure_message(&r).contains("MissingSignaturesForRequiredScheme"),
            "{}",
            failure_message(&r)
        );
        let r = self.verify(&message_mldsa, &[]).await?;
        ensure!(r.is_success(), "{}", failure_message(&r));

        // A corrupted ML-DSA-65 signature
        let mut bad = unhex(&message_mldsa);
        bad[20] ^= 1;
        let r = self.verify(&hex::encode(bad), &[]).await?;
        ensure!(
            failure_message(&r).contains("GuardianSignatureError"),
            "{}",
            failure_message(&r)
        );

        // A malformed one, of the right length, is rejected rather than aborting
        let mut malformed = unhex(&message_mldsa);
        let sig_end = 6 + 6 + 1 + 3309;
        for b in &mut malformed[sig_end - 6..sig_end] {
            *b = 0xff;
        }
        let r = self.verify(&hex::encode(malformed), &[]).await?;
        ensure!(
            failure_message(&r).contains("GuardianSignatureError"),
            "{}",
            failure_message(&r)
        );

        Ok(())
    }
}

#[tokio::test]
#[ignore = "downloads a nearcore sandbox; needs the release wasm"]
async fn mldsa65_on_sandbox() -> Result<()> {
    let wasm = std::fs::read(WASM).map_err(|e| anyhow::anyhow!("{WASM}: {e}; build it first"))?;
    let env = Env::new(&wasm).await?;
    env.roll_out_mldsa65().await
}

/// The secp256k1 key of fixture guardian `i`, derived as the Go generator does
fn guardian_secp_key(i: usize) -> near_crypto::SecretKey {
    let seed = Sha256::digest(format!("wormhole near secp256k1 test key {i}").as_bytes());
    format!("secp256k1:{}", bs58::encode(seed).into_string())
        .parse()
        .unwrap()
}

/// A VAA v1 of a governance payload, signed at test time by a quorum
fn sign_governance_v1(payload: &[u8], sequence: u64) -> String {
    let mut body = vec![];
    body.extend_from_slice(&1_700_000_000u32.to_be_bytes());
    body.extend_from_slice(&0u32.to_be_bytes());
    body.extend_from_slice(&1u16.to_be_bytes());
    let mut emitter = [0u8; 32];
    emitter[31] = 4;
    body.extend_from_slice(&emitter);
    body.extend_from_slice(&sequence.to_be_bytes());
    body.push(32);
    body.extend_from_slice(payload);
    let digest = keccak256(&keccak256(&body));

    let mut v = vec![1, 0, 0, 0, 0, QUORUM.len() as u8];
    for g in QUORUM {
        let near_crypto::Signature::SECP256K1(sig) = guardian_secp_key(*g as usize).sign(&digest)
        else {
            panic!("not a secp256k1 signature");
        };
        v.push(*g);
        v.extend_from_slice(&<[u8; 65]>::from(sig));
    }
    v.extend_from_slice(&body);
    hex::encode(v)
}

/// Upgrades the contract as deployed before VAA v2 (near-sdk 4) through
/// governance, and migrates its state
#[tokio::test]
#[ignore = "downloads a nearcore sandbox; needs the release wasm and OLD_WORMHOLE_WASM"]
async fn upgrade_from_deployed_contract() -> Result<()> {
    let old_wasm = std::fs::read(std::env::var("OLD_WORMHOLE_WASM")?)?;
    let wasm = std::fs::read(WASM)?;
    let env = Env::new(&old_wasm).await?;
    let f = &env.f;

    // State to carry over: a message fee, and replay protection
    env.submit(&vaa(f, 1, 0, "set_fee", &[(SECP, QUORUM)]))
        .await?;
    let fee: u128 = env.view("message_fee", json!({})).await?;
    ensure!(fee == 7);

    // ContractUpgrade (action 1) to the new code
    let mut payload = vec![0u8; 28];
    payload.extend_from_slice(b"Core");
    payload.push(1);
    payload.extend_from_slice(&15u16.to_be_bytes());
    payload.extend_from_slice(&Sha256::digest(&wasm));
    env.submit(&sign_governance_v1(&payload, 1_000)).await?;

    let r = env
        .relayer
        .call(env.contract.id(), "update_contract")
        .args(wasm)
        .deposit(NearToken::from_near(5))
        .max_gas()
        .transact()
        .await?;
    ensure!(
        r.is_success(),
        "update_contract failed: {}",
        failure_message(&r)
    );
    for outcome in r.receipt_outcomes() {
        ensure!(outcome.is_success(), "{outcome:?}");
    }

    // The old state, migrated, and the initial policy
    let fee: u128 = env.view("message_fee", json!({})).await?;
    ensure!(fee == 7);
    let policy: serde_json::Value = env.view("get_verification_policy", json!({})).await?;
    ensure!(
        policy
            == json!({ "index": "0", "accepted": [1], "required": [], "governance_required": [1] }),
        "{policy}"
    );
    env.submit_fails(
        &vaa(f, 1, 0, "set_fee", &[(SECP, QUORUM)]),
        "alreadyExecuted",
    )
    .await?;
    let r = env
        .verify(&vaa(f, 1, 0, "message", &[(SECP, QUORUM)]), &[])
        .await?;
    ensure!(r.is_success(), "{}", failure_message(&r));

    env.roll_out_mldsa65().await?;
    let _ = &env.worker;
    Ok(())
}

/// Submits a VAA to the token bridge. It takes two calls: the first has Core
/// verify the VAA and records its hash, the second acts on it.
async fn token_bridge_submit(
    env: &Env,
    token_bridge: &Contract,
    vaa: &str,
    deposit: NearToken,
) -> Result<ExecutionFinalResult> {
    Ok(env
        .relayer
        .call(token_bridge.id(), "submit_vaa")
        .args_json(json!({ "vaa": vaa }))
        .deposit(deposit)
        .max_gas()
        .transact()
        .await?)
}

/// (verified, executed) for a VAA, from the token bridge's replay protection
async fn token_bridge_status(token_bridge: &Contract, vaa: &str) -> Result<(bool, bool)> {
    Ok(token_bridge
        .view("is_transfer_completed")
        .args_json(json!({ "vaa": vaa }))
        .await?
        .json()?)
}

/// Every failure message of a transaction and its receipts
fn failures(r: &ExecutionFinalResult) -> String {
    format!("{:?}", r.receipt_failures())
}

/// The token bridge verifies VAA v2 through Core, and a message's replay
/// protection covers all its encodings
#[tokio::test]
#[ignore = "downloads a nearcore sandbox; needs the release wasm of Core and the token bridge"]
async fn token_bridge_vaa_v2() -> Result<()> {
    let wasm = std::fs::read(WASM)?;
    let tb_wasm = std::fs::read(TOKEN_BRIDGE_WASM)
        .map_err(|e| anyhow::anyhow!("{TOKEN_BRIDGE_WASM}: {e}; build it first"))?;
    let env = Env::new(&wasm).await?;
    let f = &env.f;

    // Core requires ML-DSA-65, so only VAA v2 is valid
    env.roll_out_mldsa65().await?;

    let tb = env.worker.dev_deploy(&tb_wasm).await?;
    tb.call("boot_portal")
        .args_json(json!({ "core": env.contract.id() }))
        .transact()
        .await?
        .into_result()?;

    // Governance: register Ethereum's token bridge, with a VAA v2
    let register = vaa(f, 2, 1, "tb_register_ethereum", &[(MLDSA, QUORUM)]);
    let r = token_bridge_submit(&env, &tb, &register, NearToken::from_near(1)).await?;
    ensure!(r.is_success(), "{}", failures(&r));
    ensure!(token_bridge_status(&tb, &register).await? == (true, false));
    let r = token_bridge_submit(&env, &tb, &register, NearToken::from_near(1)).await?;
    ensure!(r.is_success(), "{}", failures(&r));
    ensure!(token_bridge_status(&tb, &register).await? == (true, true));

    // A VAA v1 is no longer valid: Core rejects it, and the token bridge
    // records nothing
    let register_bsc = vaa(f, 1, 1, "tb_register_bsc", &[(SECP, QUORUM)]);
    let r = token_bridge_submit(&env, &tb, &register_bsc, NearToken::from_near(1)).await?;
    ensure!(
        failures(&r).contains("MissingSignaturesForRequiredScheme"),
        "{}",
        failures(&r)
    );
    ensure!(token_bridge_status(&tb, &register_bsc).await? == (false, false));

    // Attest a token from Ethereum's token bridge, with both schemes' blocks
    let attest = vaa(f, 2, 1, "tb_attest", &[(SECP, QUORUM), (MLDSA, QUORUM)]);
    let r = token_bridge_submit(&env, &tb, &attest, NearToken::from_near(1)).await?;
    ensure!(r.is_success(), "{}", failures(&r));
    ensure!(token_bridge_status(&tb, &attest).await? == (true, false));
    let r = token_bridge_submit(&env, &tb, &attest, NearToken::from_near(5)).await?;
    ensure!(
        r.is_success() && r.receipt_failures().is_empty(),
        "{}",
        failures(&r)
    );

    let token_address = hex::encode(Sha256::digest(b"ethereum token"));
    let wrapped: String = tb
        .view("get_foreign_asset")
        .args_json(json!({ "address": token_address, "chain": 2 }))
        .await?
        .json()?;
    ensure!(wrapped == format!("1.{}", tb.id()), "{wrapped}");
    let metadata: serde_json::Value = env
        .worker
        .view(&wrapped.parse()?, "ft_metadata")
        .await?
        .json()?;
    ensure!(
        metadata["symbol"] == "PQT" && metadata["name"] == "Post-Quantum Token",
        "{metadata}"
    );

    // Other encodings of the same message share its replay protection: a VAA
    // v2 with other blocks, and a VAA v1
    for other in [
        vaa(f, 2, 1, "tb_attest", &[(MLDSA, &[1, 2, 3])]),
        vaa(f, 1, 1, "tb_attest", &[(SECP, QUORUM)]),
    ] {
        ensure!(token_bridge_status(&tb, &other).await? == (true, true));
        let r = token_bridge_submit(&env, &tb, &other, NearToken::from_near(5)).await?;
        ensure!(failures(&r).contains("alreadyExecuted"), "{}", failures(&r));
    }

    Ok(())
}

use {
    near_sdk::{
        collections::{
            LookupMap,
            UnorderedSet,
        },
        env,
        json_types::U64,
        near,
        require,
        AccountId,
        Gas,
        NearToken,
        Promise,
        PromiseOrValue,
        PublicKey,
    },
    serde::Serialize,
};

// Without cfg(near), near-sdk compiles off-chain fallbacks in place of NEAR's
// host functions, which are not for on-chain use
#[cfg(all(target_arch = "wasm32", not(near)))]
compile_error!("build with `--cfg near`, as .cargo/config.toml does");

pub mod byte_utils;

pub mod schemes;

pub mod state;

#[cfg(test)]
mod tests;

use {
    crate::{
        byte_utils::{
            get_string_from_32,
            ByteUtils,
        },
        schemes::{
            mldsa65_vaa_message,
            GuardianSetKeys,
            GuardianSetUpgradeV2,
            Schemes,
            SetVerificationPolicy,
            VerificationPolicy,
            MLDSA65_PUBLIC_KEY_LEN,
            MLDSA65_SIGNATURE_LEN,
            SCHEMES_NATIVE,
            SCHEMES_SECP256K1,
            SCHEME_MLDSA65,
            SCHEME_SECP256K1,
        },
    },
    std::cmp::max,
};

const CHAIN_ID_NEAR: u16 = 15;
const CHAIN_ID_SOL: u16 = 1;

type Balance = u128;

#[near(serializers = [borsh])]
pub struct GuardianAddress {
    pub bytes: Vec<u8>,
}

#[near(serializers = [borsh])]
pub struct GuardianSetInfo {
    /// The secp256k1 address of each guardian. Empty if the set has no
    /// secp256k1 keys.
    pub addresses:       Vec<GuardianAddress>,
    pub expiration_time: u64, // Guardian set expiration time
}

/// The number of signatures of one scheme that reach quorum
pub fn quorum(num_guardians: usize) -> usize {
    ((num_guardians * 10 / 3) * 2) / 10 + 1
}

#[must_use]
#[derive(Serialize, Debug, Clone)]
pub struct WormholeEvent {
    standard: String,
    event:    String,
    data:     String,
    nonce:    u32,
    emitter:  String,
    seq:      u64,
    block:    u64,
}

impl WormholeEvent {
    fn to_json_string(&self) -> String {
        // Events cannot fail to serialize so fine to panic on error
        #[allow(clippy::redundant_closure)]
        serde_json::to_string(self)
            .ok()
            .unwrap_or_else(|| env::abort())
    }

    fn to_json_event_string(&self) -> String {
        format!("EVENT_JSON:{}", self.to_json_string())
    }

    /// Logs the event to the host. This is required to ensure that the event is triggered
    /// and to consume the event.
    pub(crate) fn emit(self) {
        near_sdk::env::log_str(&self.to_json_event_string());
    }
}

/// A verification policy, as the views return it
#[near(serializers = [json])]
#[derive(Debug, PartialEq, Eq)]
pub struct VerificationPolicyView {
    pub index:               U64,
    /// SchemeIDs, in ascending order
    pub accepted:            Vec<u8>,
    pub required:            Vec<u8>,
    pub governance_required: Vec<u8>,
}

/// The state before signature schemes (VAA v2), which `migrate` reads
#[near(serializers = [borsh])]
pub struct OldWormhole {
    guardians:             LookupMap<u32, GuardianSetInfo>,
    dups:                  UnorderedSet<Vec<u8>>,
    emitters:              LookupMap<String, u64>,
    guardian_set_expirity: u64,
    guardian_set_index:    u32,
    owner_pk:              PublicKey,
    upgrade_hash:          Vec<u8>,
    message_fee:           u128,
    bank:                  u128,
}

#[near(contract_state)]
pub struct Wormhole {
    guardians:             LookupMap<u32, GuardianSetInfo>,
    dups:                  UnorderedSet<Vec<u8>>,
    emitters:              LookupMap<String, u64>,
    guardian_set_expirity: u64,
    guardian_set_index:    u32,
    owner_pk:              PublicKey,
    upgrade_hash:          Vec<u8>,
    message_fee:           u128,
    bank:                  u128,

    /// Key commitments of guardian sets created by GuardianSetUpgradeV2
    guardian_set_keys:   LookupMap<u32, GuardianSetKeys>,
    /// Published ML-DSA-65 public keys, by commitment, keccak256(pk)
    public_keys:         LookupMap<[u8; 32], Vec<u8>>,
    verification_policy: VerificationPolicy,
}

// Storage prefixes. The new ones must not start with a prefix in use: "gs",
// "d" and "e" for the maps above, and "STATE".
const PREFIX_GUARDIAN_SET_KEYS: &[u8] = b"gk";
const PREFIX_PUBLIC_KEYS: &[u8] = b"pk";

impl Default for Wormhole {
    fn default() -> Self {
        Self {
            guardians:             LookupMap::new(b"gs".to_vec()),
            dups:                  UnorderedSet::new(b"d".to_vec()),
            emitters:              LookupMap::new(b"e".to_vec()),
            guardian_set_index:    u32::MAX,
            guardian_set_expirity: 24 * 60 * 60 * 1_000_000_000, // 24 hours in nanoseconds
            owner_pk:              env::signer_account_pk(),
            upgrade_hash:          b"".to_vec(),
            message_fee:           0,
            bank:                  0,
            guardian_set_keys:     LookupMap::new(PREFIX_GUARDIAN_SET_KEYS.to_vec()),
            public_keys:           LookupMap::new(PREFIX_PUBLIC_KEYS.to_vec()),
            verification_policy:   VerificationPolicy::initial(),
        }
    }
}

fn attached_deposit() -> Balance {
    env::attached_deposit().as_yoctonear()
}

fn storage_byte_cost() -> Balance {
    env::storage_byte_cost().as_yoctonear()
}

fn transfer(to: AccountId, amount: Balance) -> Promise {
    Promise::new(to).transfer(NearToken::from_yoctonear(amount))
}

fn refund(to: AccountId, deposit: Balance) -> PromiseOrValue<bool> {
    if deposit > 0 {
        PromiseOrValue::Promise(transfer(to, deposit))
    } else {
        PromiseOrValue::Value(true)
    }
}

impl Wormhole {
    /// The schemes with keys in a guardian set
    fn guardian_set_schemes(&self, index: u32, guardian_set: &GuardianSetInfo) -> Schemes {
        match self.guardian_set_keys.get(&index) {
            Some(keys) => keys.schemes(),
            // Sets from the original guardian set upgrade only have secp256k1 keys
            None if !guardian_set.addresses.is_empty() => SCHEMES_SECP256K1,
            None => Schemes::EMPTY,
        }
    }

    /// Parses a VAA v1 or v2 and panics unless it is valid under this chain's
    /// verification policy, with `additional_required` also required: every
    /// required scheme, and at least one accepted scheme, must reach quorum
    /// against the VAA's guardian set. Blocks of schemes that are not accepted
    /// are never verified and never count. A VAA v1 is treated as a VAA v2
    /// with only a secp256k1 block.
    fn parse_and_verify_vaa(&self, data: &[u8], additional_required: Schemes) -> state::ParsedVAA {
        let vaa = state::ParsedVAA::parse(data);

        let policy = &self.verification_policy;
        let accepted = policy.accepted;
        let required = policy.required.union(&additional_required);
        if !required.is_subset(&accepted) {
            env::panic_str("RequiredSchemeNotAccepted");
        }

        let guardian_set = self
            .guardians
            .get(&vaa.guardian_set_index)
            .expect("InvalidGuardianSetIndex");

        if guardian_set.expiration_time != 0
            && guardian_set.expiration_time < env::block_timestamp()
        {
            env::panic_str("GuardianSetExpired");
        }

        let keys = self.guardian_set_keys.get(&vaa.guardian_set_index);
        let num_guardians = match &keys {
            Some(keys) => keys.num_guardians as usize,
            None => guardian_set.addresses.len(),
        };
        // An empty guardian set must never allow quorum with zero signatures
        if num_guardians == 0 {
            env::panic_str("InvalidGuardianSet");
        }
        let schemes = self.guardian_set_schemes(vaa.guardian_set_index, &guardian_set);

        let digest = env::keccak256(&vaa.hash);
        let set = GuardianSetRef {
            info: &guardian_set,
            keys: keys.as_ref(),
            schemes,
            num_guardians,
        };

        if vaa.version == 1 {
            if !accepted.contains(SCHEME_SECP256K1) {
                env::panic_str("Secp256k1NotAccepted");
            }
            if !required.is_subset(&SCHEMES_SECP256K1) {
                env::panic_str("MissingSignaturesForRequiredScheme");
            }
            if let Err(e) =
                self.verify_signature_block(&digest, &set, data, &vaa.signature_blocks[0])
            {
                env::panic_str(e);
            }
            return vaa;
        }

        let mut verified = Schemes::EMPTY;
        let mut reason = "NoQuorum";
        for block in &vaa.signature_blocks {
            if !accepted.contains(block.scheme_id) {
                continue;
            }
            // With required schemes, verify exactly those. Without, one
            // accepted scheme suffices, so stop at the first that reaches
            // quorum (blocks are in ascending order, so secp256k1 first).
            let skip = if required.is_empty() {
                !verified.is_empty()
            } else {
                !required.contains(block.scheme_id)
            };
            if skip {
                continue;
            }
            match self.verify_signature_block(&digest, &set, data, block) {
                Ok(()) => verified.insert(block.scheme_id),
                Err(e) if required.contains(block.scheme_id) => env::panic_str(e),
                Err(e) => reason = e,
            }
        }

        if !required.is_empty() {
            if !required.is_subset(&verified) {
                env::panic_str("MissingSignaturesForRequiredScheme");
            }
        } else if verified.is_empty() {
            env::panic_str(reason);
        }

        vaa
    }

    /// Verifies that one scheme's signatures reach quorum against a guardian set
    fn verify_signature_block(
        &self,
        digest: &[u8],
        set: &GuardianSetRef,
        data: &[u8],
        block: &state::SignatureBlock,
    ) -> Result<(), &'static str> {
        if !set.schemes.contains(block.scheme_id) {
            return Err("SchemeHasNoKeysInGuardianSet");
        }

        // This quorum check is critical
        if block.num_signatures < quorum(set.num_guardians) {
            return Err("ContractError");
        }

        // We can't go backwards or use the same guardian over again. VAA v2
        // blocks were checked when parsed, VAA v1 signatures are checked here.
        let mut last_index: i32 = -1;
        for (index, _) in block.signatures(data) {
            if index as i32 <= last_index {
                return Err("WrongGuardianIndexOrder");
            }
            last_index = index as i32;
        }

        match block.scheme_id {
            SCHEME_SECP256K1 => {
                for (index, signature) in block.signatures(data) {
                    let key = set
                        .info
                        .addresses
                        .get(index as usize)
                        .ok_or("GuardianIndexOutOfBounds")?;
                    let v = env::ecrecover(digest, &signature[..64], signature[64], true)
                        .ok_or("cannot recover key")?;
                    let k = &env::keccak256(v)[12..32];
                    if k != key.bytes {
                        env::log_str(&format!(
                            "wormhole/{}#{}: signature_error: {} != {}",
                            file!(),
                            line!(),
                            hex::encode(k),
                            hex::encode(&key.bytes),
                        ));
                        return Err("GuardianSignatureError");
                    }
                }
                Ok(())
            }
            SCHEME_MLDSA65 => {
                // The host function aborts on a signature of the wrong length,
                // which must instead only make this block invalid
                if block.signature_length != MLDSA65_SIGNATURE_LEN {
                    return Err("InvalidSignatureLength");
                }
                let commitments = set
                    .keys
                    .and_then(|k| k.commitments(SCHEME_MLDSA65))
                    .ok_or("SchemeHasNoKeysInGuardianSet")?;
                let message = mldsa65_vaa_message(digest);
                for (index, signature) in block.signatures(data) {
                    let commitment = commitments
                        .get(index as usize)
                        .ok_or("GuardianIndexOutOfBounds")?;
                    let public_key = self
                        .public_keys
                        .get(commitment)
                        .ok_or("PublicKeyNotPublished")?;
                    let signature: &[u8; MLDSA65_SIGNATURE_LEN] =
                        signature.try_into().map_err(|_| "InvalidSignatureLength")?;
                    let public_key: &[u8; MLDSA65_PUBLIC_KEY_LEN] = public_key
                        .as_slice()
                        .try_into()
                        .map_err(|_| "InvalidPublicKey")?;
                    if !env::ml_dsa_verify(signature, &message, public_key) {
                        return Err("GuardianSignatureError");
                    }
                }
                Ok(())
            }
            // Every accepted scheme is native, so this is defensive
            _ => Err("UnknownScheme"),
        }
    }

    fn vaa_update_contract(
        &mut self,
        _vaa: &state::ParsedVAA,
        data: &[u8],
        deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        let uh = data.get_bytes32(0);
        env::log_str(&format!(
            "wormhole/{}#{}: vaa_update_contract: {}",
            file!(),
            line!(),
            hex::encode(uh)
        ));
        self.upgrade_hash = uh.to_vec();

        refund(refund_to, deposit)
    }

    fn vaa_update_guardian_set(
        &mut self,
        _vaa: &state::ParsedVAA,
        data: &[u8],
        deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        // This upgrade only installs secp256k1 keys, so it would leave any
        // other accepted scheme without keys
        if !self
            .verification_policy
            .accepted
            .is_subset(&SCHEMES_SECP256K1)
        {
            env::panic_str("UseGuardianSetUpgradeV2");
        }

        const ADDRESS_LEN: usize = 20;
        let new_guardian_set_index = data.get_u32(0);

        if self.guardian_set_index + 1 != new_guardian_set_index {
            env::panic_str("InvalidGovernanceSetIndex");
        }

        let n_guardians = data.get_u8(4);

        let mut addresses = vec![];

        for i in 0..n_guardians {
            let pos = 5 + (i as usize) * ADDRESS_LEN;
            addresses.push(GuardianAddress {
                bytes: data[pos..pos + ADDRESS_LEN].to_vec(),
            });
        }

        self.install_guardian_set(new_guardian_set_index, addresses, None, deposit, refund_to)
    }

    /// GuardianSetUpgradeV2 (action 6): a new guardian set with key
    /// commitments for each scheme. Commitments of schemes this chain cannot
    /// verify are kept, so that every chain's guardian set index advances
    /// together.
    fn vaa_update_guardian_set_v2(
        &mut self,
        data: &[u8],
        deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        let upgrade = GuardianSetUpgradeV2::parse(data);

        if self.guardian_set_index + 1 != upgrade.new_guardian_set_index {
            env::panic_str("InvalidGovernanceSetIndex");
        }

        // Guard against an accidental upgrade to an empty guardian set
        if upgrade.keys.num_guardians == 0 {
            env::panic_str("EmptyGuardianSet");
        }

        // Every accepted scheme must keep keys; to retire a scheme, governance
        // first stops accepting it
        if !self
            .verification_policy
            .accepted
            .is_subset(&upgrade.keys.schemes())
        {
            env::panic_str("MissingKeysForAcceptedScheme");
        }

        // The secp256k1 address of each guardian is commitment[12:]
        let addresses = upgrade
            .keys
            .commitments(SCHEME_SECP256K1)
            .map(|commitments| {
                commitments
                    .iter()
                    .map(|c| {
                        if c[12..] == [0; 20] {
                            env::panic_str("InvalidGuardianAddress");
                        }
                        GuardianAddress {
                            bytes: c[12..].to_vec(),
                        }
                    })
                    .collect()
            })
            .unwrap_or_default();

        self.install_guardian_set(
            upgrade.new_guardian_set_index,
            addresses,
            Some(upgrade.keys),
            deposit,
            refund_to,
        )
    }

    /// Expires the current guardian set, for all schemes at once, and makes
    /// a new one current, paying for its storage from `deposit`
    fn install_guardian_set(
        &mut self,
        new_guardian_set_index: u32,
        addresses: Vec<GuardianAddress>,
        keys: Option<GuardianSetKeys>,
        mut deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        let guardian_set = &mut self
            .guardians
            .get(&self.guardian_set_index)
            .expect("InvalidPreviousGuardianSetIndex");

        guardian_set.expiration_time = env::block_timestamp() + self.guardian_set_expirity;

        self.guardians
            .insert(&self.guardian_set_index, guardian_set);

        let g = GuardianSetInfo {
            addresses,
            expiration_time: 0,
        };

        let storage_used = env::storage_usage();

        self.guardians.insert(&new_guardian_set_index, &g);
        if let Some(keys) = keys {
            self.guardian_set_keys
                .insert(&new_guardian_set_index, &keys);
        }
        self.guardian_set_index = new_guardian_set_index;

        let required_cost =
            (Balance::from(env::storage_usage() - storage_used)) * storage_byte_cost();

        if required_cost > deposit {
            env::panic_str("DepositUnderflowForGuardianSet");
        }
        deposit -= required_cost;

        refund(refund_to, deposit)
    }

    /// SetVerificationPolicy (action 7): this chain's complete verification
    /// policy. NEAR verifies every scheme it accepts natively, so a policy
    /// names no verifiers.
    fn handle_set_verification_policy(
        &mut self,
        data: &[u8],
        deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        let SetVerificationPolicy { policy, verifiers } = SetVerificationPolicy::parse(data);

        // Policies never go backwards, but may skip ahead
        if policy.index <= self.verification_policy.index {
            env::panic_str("PolicyIndexMustIncrease");
        }

        // SchemeID 0 is invalid. Since required and governance-required must
        // be subsets of accepted, it is excluded from them too.
        if policy.accepted.is_empty() || policy.accepted.contains(0) {
            env::panic_str("InvalidAcceptedSchemes");
        }
        if !policy.required.is_subset(&policy.accepted) {
            env::panic_str("RequiredSchemesMustBeAccepted");
        }
        if !policy.governance_required.is_subset(&policy.accepted) {
            env::panic_str("GovernanceRequiredSchemesMustBeAccepted");
        }

        // Every accepted scheme must be known to this chain, which means native
        if !policy.accepted.is_subset(&SCHEMES_NATIVE) {
            env::panic_str("UnknownScheme");
        }
        // One verifier for each accepted scheme that is not native, and no others
        if !verifiers.is_empty() {
            env::panic_str("VerifierForNativeOrUnacceptedScheme");
        }

        // Every accepted scheme must have keys in the current guardian set
        let guardian_set = self
            .guardians
            .get(&self.guardian_set_index)
            .expect("InvalidGuardianSetIndex");
        if !policy
            .accepted
            .is_subset(&self.guardian_set_schemes(self.guardian_set_index, &guardian_set))
        {
            env::panic_str("AcceptedSchemeHasNoKeys");
        }

        env::log_str(&format!(
            "wormhole/{}#{}: set_verification_policy: {}",
            file!(),
            line!(),
            serde_json::to_string(&policy_view(&policy)).unwrap()
        ));
        self.verification_policy = policy;

        refund(refund_to, deposit)
    }

    fn handle_set_fee(
        &mut self,
        _vaa: &state::ParsedVAA,
        payload: &[u8],
        deposit: Balance,
        refund_to: AccountId,
    ) -> PromiseOrValue<bool> {
        let (_, amount) = payload.get_u256(0);

        self.message_fee = amount;

        refund(refund_to, deposit)
    }

    fn handle_transfer_fee(
        &mut self,
        _vaa: &state::ParsedVAA,
        payload: &[u8],
        deposit: Balance,
    ) -> PromiseOrValue<bool> {
        let (_, amount) = payload.get_u256(0);
        let destination = payload.get_bytes32(32).to_vec();

        if amount > self.bank {
            env::panic_str("bankUnderFlow");
        }

        // We only support addresses 32 bytes or shorter...  No, we don't
        // support hash addresses in this governance message
        let d: AccountId = get_string_from_32(&destination)
            .parse()
            .unwrap_or_else(|_| env::panic_str("InvalidAccountId"));

        if (deposit + amount) > 0 {
            self.bank -= amount;
            PromiseOrValue::Promise(transfer(d, deposit + amount))
        } else {
            PromiseOrValue::Value(true)
        }
    }

    fn update_contract_work(&mut self, v: Vec<u8>) -> Promise {
        let s = env::sha256(&v);

        env::log_str(&format!(
            "wormhole/{}#{}: update_contract: {}",
            file!(),
            line!(),
            hex::encode(&s)
        ));

        if s.to_vec() != self.upgrade_hash {
            env::panic_str("invalidUpgradeContract");
        }

        let storage_cost = ((v.len() + 32) as Balance) * storage_byte_cost();
        assert!(
            attached_deposit() >= storage_cost,
            "DepositUnderFlow:{}",
            storage_cost
        );

        Promise::new(env::current_account_id())
            .deploy_contract(v)
            .then(Self::ext(env::current_account_id()).migrate())
            .then(Self::ext(env::current_account_id()).update_contract_done(
                env::predecessor_account_id(),
                env::storage_usage(),
                attached_deposit(),
            ))
    }
}

/// A guardian set and its keys, as verification uses them
struct GuardianSetRef<'a> {
    info:          &'a GuardianSetInfo,
    keys:          Option<&'a GuardianSetKeys>,
    schemes:       Schemes,
    num_guardians: usize,
}

fn policy_view(policy: &VerificationPolicy) -> VerificationPolicyView {
    VerificationPolicyView {
        index:               U64(policy.index),
        accepted:            policy.accepted.ids(),
        required:            policy.required.ids(),
        governance_required: policy.governance_required.ids(),
    }
}

fn decode_commitment(commitment: &str) -> [u8; 32] {
    hex::decode(commitment)
        .ok()
        .and_then(|c| c.try_into().ok())
        .unwrap_or_else(|| env::panic_str("InvalidCommitment"))
}

#[near]
impl Wormhole {
    // I like passing the vaa's as strings around since it will show
    // up better in explorers... I'll let a near sensai talk me out
    // of this...
    /// Verifies a VAA v1 or v2 under this chain's verification policy, and
    /// panics unless it is valid.
    ///
    /// SECURITY: this returns nothing of the VAA, so callers parse the same
    /// bytes themselves. A caller must parse the VAA version it verifies: a
    /// parser of VAA v1 must reject any other version, or a VAA v2 would be
    /// misread, and its body could come from a signature block that Core never
    /// verifies. A parser of VAA v2 must find the body as `state::ParsedVAA`
    /// does, and replay protection must use the body hash, which is the same
    /// for every encoding of a message.
    pub fn verify_vaa(&self, vaa: String) -> u32 {
        self.verify_vaa_with_required_schemes(vaa, vec![])
    }

    /// Like `verify_vaa`, but also requires quorum in
    /// `additional_required_schemes` (SchemeIDs), beyond this chain's required
    /// schemes. Each must be accepted on this chain, so an integrator can
    /// require more schemes than the policy, but never fewer.
    pub fn verify_vaa_with_required_schemes(
        &self,
        vaa: String,
        additional_required_schemes: Vec<u8>,
    ) -> u32 {
        let g1 = env::used_gas();
        let h = hex::decode(vaa).expect("invalidVaa");
        self.parse_and_verify_vaa(&h, Schemes::from_ids(&additional_required_schemes));
        let g2 = env::used_gas();

        env::log_str(&format!(
            "wormhole/{}#{}: vaa_verify: {}",
            file!(),
            line!(),
            serde_json::to_string(&g2.saturating_sub(g1)).unwrap()
        ));

        self.guardian_set_index
    }

    #[payable]
    pub fn register_emitter(&mut self, emitter: String) -> PromiseOrValue<bool> {
        if self.emitters.contains_key(&emitter) {
            env::panic_str("AlreadyRegistered");
        }

        let storage_used = env::storage_usage();

        self.emitters.insert(&emitter, &1);

        if env::storage_usage() < storage_used {
            env::panic_str("ImpossibleSelf");
        }

        let required_cost =
            (Balance::from(env::storage_usage() - storage_used)) * storage_byte_cost();
        let mut deposit = attached_deposit();
        if required_cost > deposit {
            env::panic_str("DepositUnderflowForToken2");
        }

        deposit -= required_cost;

        if deposit > 0 {
            PromiseOrValue::Promise(transfer(env::predecessor_account_id(), deposit))
        } else {
            PromiseOrValue::Value(false)
        }
    }

    #[payable]
    pub fn publish_message(&mut self, data: String, nonce: u32) -> u64 {
        env::log_str(&format!(
            "wormhole/{}#{}: publish_message  prepaid_gas: {}   used_gas: {}  delta: {}",
            file!(),
            line!(),
            serde_json::to_string(&env::prepaid_gas()).unwrap(),
            serde_json::to_string(&env::used_gas()).unwrap(),
            serde_json::to_string(&env::prepaid_gas().saturating_sub(env::used_gas())).unwrap()
        ));

        require!(
            env::prepaid_gas() >= Gas::from_tgas(10),
            &format!(
                "wormhole/{}#{}: more gas is required {}",
                file!(),
                line!(),
                serde_json::to_string(&env::prepaid_gas()).unwrap()
            )
        );

        require!(
            attached_deposit() >= self.message_fee,
            "message_fee not provided"
        );
        self.bank += attached_deposit();

        let s = env::predecessor_account_id().to_string();

        if !self.emitters.contains_key(&s) {
            env::panic_str("EmitterNotRegistered");
        }

        let seq = self.emitters.get(&s).unwrap();

        self.emitters.insert(&s, &(seq + 1));

        WormholeEvent {
            standard: "wormhole".to_string(),
            event: "publish".to_string(),
            data,
            nonce,
            emitter: hex::encode(env::sha256(s.as_bytes())),
            seq,
            block: env::block_height(),
        }
        .emit();
        seq
    }

    #[payable]
    pub fn submit_vaa(&mut self, vaa: String) -> PromiseOrValue<bool> {
        env::log_str(&format!(
            "wormhole/{}#{}: submit_vaa   prepaid_gas: {}   used_gas: {}  delta: {}",
            file!(),
            line!(),
            serde_json::to_string(&env::prepaid_gas()).unwrap(),
            serde_json::to_string(&env::used_gas()).unwrap(),
            serde_json::to_string(&env::prepaid_gas().saturating_sub(env::used_gas())).unwrap()
        ));

        let refund_to = env::predecessor_account_id();
        let mut deposit = attached_deposit();

        if deposit == 0 {
            env::panic_str("PayForSelf");
        }

        if env::prepaid_gas().saturating_sub(env::used_gas()) < Gas::from_tgas(140) {
            env::panic_str("NotEnoughGas");
        }

        // Governance VAAs must also reach quorum in every governance-required
        // scheme, so that a scheme can be accepted, and its verification
        // exercised, before governance depends on it
        let h = hex::decode(vaa).expect("invalidVaa");
        let vaa = self.parse_and_verify_vaa(&h, self.verification_policy.governance_required);

        // Check if VAA with this hash was already accepted
        if self.dups.contains(&vaa.hash) {
            env::panic_str("alreadyExecuted");
        }

        let storage_used = env::storage_usage();
        self.dups.insert(&vaa.hash);
        let required_cost =
            (Balance::from(env::storage_usage() - storage_used)) * storage_byte_cost();

        if required_cost > deposit {
            env::panic_str("DepositUnderflowForDupSuppression");
        }
        deposit -= required_cost;

        if (CHAIN_ID_SOL != vaa.emitter_chain)
            || (hex::decode("0000000000000000000000000000000000000000000000000000000000000004")
                .unwrap()
                != vaa.emitter_address)
        {
            env::panic_str("InvalidGovernanceEmitter");
        }

        // This is the core contract... it SHOULD only get governance packets and be on the latest

        if self.guardian_set_index != vaa.guardian_set_index {
            env::panic_str("InvalidGovernanceSet");
        }

        let data: &[u8] = &vaa.payload;

        if data[0..32]
            != hex::decode("00000000000000000000000000000000000000000000000000000000436f7265")
                .unwrap()
        {
            env::panic_str("InvalidGovernanceModule");
        }

        let chain = data.get_u16(33);
        let action = data.get_u8(32);

        // Guardian set upgrades may be for every chain (0); everything else,
        // including SetVerificationPolicy, must be for this chain
        if !(((action == 2 || action == 6) && chain == 0) || chain == CHAIN_ID_NEAR) {
            env::panic_str("InvalidGovernanceChain");
        }

        let payload = &data[35..];

        env::log_str(&format!(
            "wormhole/{}#{}: submit_vaa   prepaid_gas: {}   used_gas: {}  delta: {}",
            file!(),
            line!(),
            serde_json::to_string(&env::prepaid_gas()).unwrap(),
            serde_json::to_string(&env::used_gas()).unwrap(),
            serde_json::to_string(&env::prepaid_gas().saturating_sub(env::used_gas())).unwrap()
        ));

        match action {
            1u8 => self.vaa_update_contract(&vaa, payload, deposit, refund_to),
            2u8 => self.vaa_update_guardian_set(&vaa, payload, deposit, refund_to),
            3u8 => self.handle_set_fee(&vaa, payload, deposit, refund_to),
            4u8 => self.handle_transfer_fee(&vaa, payload, deposit),
            6u8 => self.vaa_update_guardian_set_v2(payload, deposit, refund_to),
            7u8 => self.handle_set_verification_policy(payload, deposit, refund_to),
            _ => env::panic_str("InvalidGovernanceAction"),
        }
    }

    /// Publishes a guardian's full public key, which verification needs and
    /// cannot recover from signatures. Anyone may publish a key, paying for
    /// its storage: a key is stored by its commitment, keccak256(pk), and a
    /// guardian set refers to keys only by commitment, so publishing a key
    /// authorizes nothing. A key kept across guardian sets is published once,
    /// and publishing it again refunds the deposit. Only SchemeMLDSA65 keys
    /// are published; secp256k1 keys are recovered from signatures.
    ///
    /// Returns the key's commitment.
    #[payable]
    pub fn publish_public_key(&mut self, scheme_id: u8, public_key: String) -> String {
        if scheme_id != SCHEME_MLDSA65 {
            env::panic_str("UnsupportedScheme");
        }
        let pk = hex::decode(public_key).expect("InvalidPublicKey");
        // FIPS 204 requires rejecting keys of any other length
        if pk.len() != MLDSA65_PUBLIC_KEY_LEN {
            env::panic_str("InvalidPublicKeyLength");
        }

        let commitment: [u8; 32] = env::keccak256_array(&pk);
        let mut deposit = attached_deposit();

        if !self.public_keys.contains_key(&commitment) {
            let storage_used = env::storage_usage();
            self.public_keys.insert(&commitment, &pk);
            let required_cost =
                (Balance::from(env::storage_usage() - storage_used)) * storage_byte_cost();
            if required_cost > deposit {
                env::panic_str("DepositUnderflowForPublicKey");
            }
            deposit -= required_cost;

            env::log_str(&format!(
                "wormhole/{}#{}: publish_public_key: {} {}",
                file!(),
                line!(),
                scheme_id,
                hex::encode(commitment)
            ));
        }

        if deposit > 0 {
            transfer(env::predecessor_account_id(), deposit).detach();
        }

        hex::encode(commitment)
    }

    /// The published public key with this commitment (hex), or None. The key
    /// is checked against the commitment, but callers should still check it
    /// against the guardian set's commitment.
    pub fn get_public_key(&self, commitment: String) -> Option<String> {
        let commitment = decode_commitment(&commitment);
        self.public_keys
            .get(&commitment)
            .filter(|pk| env::keccak256_array(pk) == commitment)
            .map(hex::encode)
    }

    pub fn get_guardian_set_index(&self) -> u32 {
        self.guardian_set_index
    }

    /// The SchemeIDs with keys in guardian set `index`, in ascending order
    pub fn get_guardian_set_schemes(&self, index: u32) -> Vec<u8> {
        match self.guardians.get(&index) {
            Some(guardian_set) => self.guardian_set_schemes(index, &guardian_set).ids(),
            None => vec![],
        }
    }

    /// The number of guardians in guardian set `index`, which is shared by all its schemes
    pub fn get_guardian_set_size(&self, index: u32) -> u32 {
        match self.guardian_set_keys.get(&index) {
            Some(keys) => keys.num_guardians as u32,
            None => self
                .guardians
                .get(&index)
                .map_or(0, |g| g.addresses.len() as u32),
        }
    }

    /// The key commitments (hex) of guardian set `index` for `scheme_id`, in
    /// guardian index order. Empty for sets from the original guardian set
    /// upgrade, which only store addresses.
    pub fn get_guardian_set_commitments(&self, index: u32, scheme_id: u8) -> Vec<String> {
        self.guardian_set_keys
            .get(&index)
            .and_then(|keys| {
                keys.commitments(scheme_id)
                    .map(|c| c.iter().map(hex::encode).collect())
            })
            .unwrap_or_default()
    }

    pub fn get_verification_policy(&self) -> VerificationPolicyView {
        policy_view(&self.verification_policy)
    }

    pub fn message_fee(&self) -> u128 {
        self.message_fee
    }

    pub fn boot_wormhole(&mut self, gset: u32, addresses: Vec<String>) {
        if self.owner_pk != env::signer_account_pk() {
            env::panic_str("invalidSigner");
        }

        assert!(self.guardian_set_index == u32::MAX);

        let addr = addresses
            .iter()
            .map(|address| GuardianAddress {
                bytes: hex::decode(address).unwrap(),
            })
            .collect::<Vec<GuardianAddress>>();

        let g = GuardianSetInfo {
            addresses:       addr,
            expiration_time: 0,
        };
        self.guardians.insert(&gset, &g);
        self.guardian_set_index = gset;
        env::log_str(&format!("Booting guardian_set_index {}", gset));
    }

    #[private]
    pub fn update_contract_done(
        &mut self,
        refund_to: near_sdk::AccountId,
        storage_used: u64,
        attached_deposit: u128,
    ) {
        let delta =
            (env::storage_usage() as i128 - storage_used as i128) * storage_byte_cost() as i128;
        let delta = max(0, delta);

        let refund = attached_deposit as i128 - delta;
        if refund > 0 {
            env::log_str(&format!(
                "wormhole/{}#{}: update_contract_done: refund {} to {}",
                file!(),
                line!(),
                refund,
                refund_to
            ));
            transfer(refund_to, refund as u128).detach();
        }
    }

    #[payable]
    pub fn pass(&mut self) -> bool {
        env::log_str(&format!("wormhole::pass {} {}", file!(), line!()));

        true
    }

    /// Adds the signature scheme state to the state before VAA v2. Once
    /// deployed, a later upgrade must read `Wormhole` here instead.
    #[private]
    #[init(ignore_state)]
    pub fn migrate() -> Self {
        env::log_str(&format!("wormhole/{}#{}: migrate", file!(), line!(),));

        let old_state: OldWormhole = env::state_read().expect("failed");
        Self {
            guardians:             old_state.guardians,
            dups:                  old_state.dups,
            emitters:              old_state.emitters,
            guardian_set_expirity: old_state.guardian_set_expirity,
            guardian_set_index:    old_state.guardian_set_index,
            owner_pk:              old_state.owner_pk,
            upgrade_hash:          old_state.upgrade_hash,
            message_fee:           old_state.message_fee,
            bank:                  old_state.bank,
            guardian_set_keys:     LookupMap::new(PREFIX_GUARDIAN_SET_KEYS.to_vec()),
            public_keys:           LookupMap::new(PREFIX_PUBLIC_KEYS.to_vec()),
            verification_policy:   VerificationPolicy::initial(),
        }
    }
}

//  let result = await userAccount.functionCall({
//    contractId: config.wormholeAccount,
//    methodName: "update_contract",
//    args: await fs.readFileSync("...."),
//    attachedDeposit: "12500000000000000000000",
//    gas: 300000000000000,
//  });

#[no_mangle]
pub extern "C" fn update_contract() {
    env::setup_panic_hook();
    let mut contract: Wormhole = env::state_read().expect("Contract is not initialized");
    contract
        .update_contract_work(env::input().unwrap())
        .detach();
}

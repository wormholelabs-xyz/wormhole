use k256::ecdsa::SigningKey;
use solana_instruction::Instruction;
use solana_keccak_hasher::hashv;

pub const ETHEREUM_ADDRESS_LEN: usize = 20;
const SIGNATURE_OFFSETS_LEN: usize = 11;
const RECOVERABLE_SIGNATURE_LEN: usize = 65;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct GuardianEthereumAddress(pub [u8; ETHEREUM_ADDRESS_LEN]);

pub fn concat_guardian_addresses(guardian_addresses: &[GuardianEthereumAddress]) -> Vec<u8> {
    guardian_addresses
        .iter()
        .flat_map(|guardian_address| guardian_address.0)
        .collect()
}

pub struct GuardianSigningKey {
    signing_key: SigningKey,
}

impl GuardianSigningKey {
    pub fn for_guardian_index(guardian_index: u8) -> Self {
        let mut secret_scalar_bytes = [0u8; 32];
        secret_scalar_bytes[0] = 0x5a;
        secret_scalar_bytes[31] = guardian_index
            .checked_add(1)
            .expect("guardian index below 255");
        Self {
            signing_key: SigningKey::from_slice(&secret_scalar_bytes)
                .expect("valid secp256k1 scalar"),
        }
    }

    pub fn ethereum_address(&self) -> GuardianEthereumAddress {
        let uncompressed_public_key = self.signing_key.verifying_key().to_sec1_point(false);
        let public_key_hash = hashv(&[&uncompressed_public_key.as_bytes()[1..]]).to_bytes();
        GuardianEthereumAddress(public_key_hash[12..].try_into().expect("20-byte address"))
    }

    /// Signs `keccak256(message)`, as the precompile checks it; returns `r ‖ s ‖ recovery_id`.
    pub fn sign_precompile_message(&self, message: &[u8]) -> [u8; RECOVERABLE_SIGNATURE_LEN] {
        let digest = hashv(&[message]).to_bytes();
        let (signature, recovery_id) = self.signing_key.sign_prehash_recoverable(&digest);
        let mut recoverable_signature = [0u8; RECOVERABLE_SIGNATURE_LEN];
        recoverable_signature[..64].copy_from_slice(&signature.to_bytes());
        recoverable_signature[64] = recovery_id.to_byte();
        recoverable_signature
    }
}

pub struct PrecompileSignature {
    pub signer_ethereum_address: GuardianEthereumAddress,
    pub recoverable_signature: [u8; RECOVERABLE_SIGNATURE_LEN],
}

/// `instruction_index` is this instruction's position in its transaction.
pub fn secp256k1_precompile_instruction(
    precompile_signatures: &[PrecompileSignature],
    message: &[u8],
    instruction_index: u8,
) -> Instruction {
    let signature_count =
        u8::try_from(precompile_signatures.len()).expect("at most 255 signatures");
    let offsets_end = 1 + precompile_signatures.len() * SIGNATURE_OFFSETS_LEN;
    let signer_entry_len_bytes = ETHEREUM_ADDRESS_LEN + RECOVERABLE_SIGNATURE_LEN;
    let message_offset = offsets_end + precompile_signatures.len() * signer_entry_len_bytes;
    let offset_u16 = |offset: usize| {
        u16::try_from(offset)
            .expect("offset fits in u16")
            .to_le_bytes()
    };

    let mut instruction_data = vec![signature_count];
    for signature_position in 0..precompile_signatures.len() {
        let address_offset = offsets_end + signature_position * signer_entry_len_bytes;
        let signature_offset = address_offset + ETHEREUM_ADDRESS_LEN;
        instruction_data.extend_from_slice(&offset_u16(signature_offset));
        instruction_data.push(instruction_index);
        instruction_data.extend_from_slice(&offset_u16(address_offset));
        instruction_data.push(instruction_index);
        instruction_data.extend_from_slice(&offset_u16(message_offset));
        instruction_data.extend_from_slice(&offset_u16(message.len()));
        instruction_data.push(instruction_index);
    }
    for precompile_signature in precompile_signatures {
        instruction_data.extend_from_slice(&precompile_signature.signer_ethereum_address.0);
        instruction_data.extend_from_slice(&precompile_signature.recoverable_signature);
    }
    instruction_data.extend_from_slice(message);

    Instruction::new_with_bytes(
        solana_sdk_ids::secp256k1_program::ID,
        &instruction_data,
        vec![],
    )
}

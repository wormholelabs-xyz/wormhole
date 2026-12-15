use solana_keccak_hasher::hashv;

pub const VAA_VERSION_1: u8 = 1;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct VaaBody {
    pub timestamp_seconds: u32,
    pub nonce: u32,
    pub emitter_chain: u16,
    pub emitter_address: [u8; 32],
    pub sequence: u64,
    pub consistency_level: u8,
    pub payload: Vec<u8>,
}

impl VaaBody {
    pub fn signed_body_bytes(&self) -> Vec<u8> {
        [
            &self.timestamp_seconds.to_be_bytes()[..],
            &self.nonce.to_be_bytes(),
            &self.emitter_chain.to_be_bytes(),
            &self.emitter_address,
            &self.sequence.to_be_bytes(),
            &[self.consistency_level],
            &self.payload,
        ]
        .concat()
    }

    /// `keccak256(body)`: the secp256k1 precompile message and the posted VAA seed.
    pub fn body_hash(&self) -> [u8; 32] {
        hashv(&[&self.signed_body_bytes()]).to_bytes()
    }

    /// Borsh `PostVAAData`: little-endian fields, `u32` payload length.
    pub fn encode_post_vaa_data(&self, guardian_set_index: u32) -> Vec<u8> {
        let payload_length = u32::try_from(self.payload.len()).expect("payload length fits in u32");
        [
            &[VAA_VERSION_1][..],
            &guardian_set_index.to_le_bytes(),
            &self.timestamp_seconds.to_le_bytes(),
            &self.nonce.to_le_bytes(),
            &self.emitter_chain.to_le_bytes(),
            &self.emitter_address,
            &self.sequence.to_le_bytes(),
            &[self.consistency_level],
            &payload_length.to_le_bytes(),
            &self.payload,
        ]
        .concat()
    }
}

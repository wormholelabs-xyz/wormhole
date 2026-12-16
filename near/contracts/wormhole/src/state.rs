// The token and NFT bridges share this file with Core through symlinks, so it
// must build on their near-sdk 4 and Rust 1.63 as well, and use nothing else
// of Core's.

use {
    crate::byte_utils::ByteUtils,
    near_sdk::env,
};

/// secp256k1 ECDSA, encoded exactly as a VAA v1 signature: r(32) | s(32) | v(1)
pub const SCHEME_SECP256K1: u8 = 1;
pub const SECP256K1_SIGNATURE_LEN: usize = 65;

// Validator Action Approval(VAA) data

/// The signatures of one scheme: a VAA v2 signature block, or the signatures of a VAA v1
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SignatureBlock {
    pub scheme_id:        u8,
    pub num_signatures:   usize,
    /// Offset in the VAA of the first signature's guardian index
    pub offset:           usize,
    /// Length of each signature, excluding its guardian index
    pub signature_length: usize,
}

impl SignatureBlock {
    /// The guardian index and signature of each signature, in order
    pub fn signatures<'a>(&self, data: &'a [u8]) -> impl Iterator<Item = (u8, &'a [u8])> + 'a {
        let stride = 1 + self.signature_length;
        let offset = self.offset;
        let len = self.signature_length;
        (0..self.num_signatures).map(move |i| {
            let pos = offset + i * stride;
            (data[pos], &data[pos + 1..pos + 1 + len])
        })
    }
}

pub struct ParsedVAA {
    pub version:            u8,
    pub guardian_set_index: u32,
    pub timestamp:          u32,
    pub nonce:              u32,
    /// One block per scheme: for a VAA v1, a single secp256k1 block
    pub signature_blocks:   Vec<SignatureBlock>,

    pub emitter_chain:     u16,
    pub emitter_address:   Vec<u8>,
    pub sequence:          u64,
    pub consistency_level: u8,
    pub payload:           Vec<u8>,

    /// keccak256(body), identical across VAA versions
    pub hash: Vec<u8>,
}

impl ParsedVAA {
    /* VAA v1 format:

    header (length 6):
    0   uint8   version (0x01)
    1   uint32  guardian set index
    5   uint8   len signatures

    per signature (length 66):
    0   uint8       index of the signer (in guardian keys)
    1   [65]uint8   signature

    VAA v2 format:

    header:
    0   uint8   version (0x02)
    1   uint32  guardian set index
    5   uint8   len signature blocks

    per signature block, in strictly ascending scheme ID order:
    0   uint8   scheme ID
    1   uint32  block length, of the rest of the block
    5   uint8   len signatures
    6   per signature, in strictly ascending guardian index order:
        0   uint8   index of the signer
        1   []uint8 signature, of the same length for every signature in the block

    body (both versions):
    0   uint32      timestamp (unix in seconds)
    4   uint32      nonce
    8   uint16      emitter_chain
    10  [32]uint8   emitter_address
    42  uint64      sequence
    50  uint8       consistency_level
    51  []uint8     payload
    */

    pub const HEADER_LEN: usize = 6;
    pub const SIGNATURE_LEN: usize = 66;

    pub const GUARDIAN_SET_INDEX_POS: usize = 1;
    pub const LEN_SIGNER_POS: usize = 5;

    pub const VAA_NONCE_POS: usize = 4;
    pub const VAA_EMITTER_CHAIN_POS: usize = 8;
    pub const VAA_EMITTER_ADDRESS_POS: usize = 10;
    pub const VAA_SEQUENCE_POS: usize = 42;
    pub const VAA_CONSISTENCY_LEVEL_POS: usize = 50;
    pub const VAA_PAYLOAD_POS: usize = 51;

    /// Parses a VAA v1 or v2. Panics unless every VAA v2 signature block is well-formed.
    pub fn parse(data: &[u8]) -> Self {
        let version = data.get_u8(0);

        // SECURITY: the version is not part of the hash, so it cannot be
        // trusted. A VAA v1 and a VAA v2 with the same body are the same
        // message, so they intentionally share a hash, and both are verified
        // against the same verification policy.
        if version != 1 && version != 2 {
            env::panic_str("InvalidVersion");
        }

        // Load 4 bytes starting from index 1
        let guardian_set_index: u32 = data.get_u32(Self::GUARDIAN_SET_INDEX_POS);

        let (signature_blocks, body_offset) = if version == 1 {
            let len_signers = data.get_u8(Self::LEN_SIGNER_POS) as usize;
            let block = SignatureBlock {
                scheme_id:        SCHEME_SECP256K1,
                num_signatures:   len_signers,
                offset:           Self::HEADER_LEN,
                signature_length: SECP256K1_SIGNATURE_LEN,
            };
            (
                vec![block],
                Self::HEADER_LEN + Self::SIGNATURE_LEN * len_signers,
            )
        } else {
            Self::parse_signature_blocks(data, Self::LEN_SIGNER_POS)
        };

        // Hash the body
        if body_offset >= data.len() {
            env::panic_str("InvalidVAA");
        }
        let body = &data[body_offset..];

        let hash = env::keccak256(body);

        // Signatures valid, apply VAA
        if body_offset + Self::VAA_PAYLOAD_POS > data.len() {
            env::panic_str("InvalidVAA");
        }

        let timestamp = data.get_u32(body_offset);
        let nonce = data.get_u32(body_offset + Self::VAA_NONCE_POS);
        let emitter_chain = data.get_u16(body_offset + Self::VAA_EMITTER_CHAIN_POS);
        let emitter_address = data
            .get_bytes32(body_offset + Self::VAA_EMITTER_ADDRESS_POS)
            .to_vec();
        let sequence = data.get_u64(body_offset + Self::VAA_SEQUENCE_POS);
        let consistency_level = data.get_u8(body_offset + Self::VAA_CONSISTENCY_LEVEL_POS);
        let payload = data[body_offset + Self::VAA_PAYLOAD_POS..].to_vec();

        ParsedVAA {
            version,
            guardian_set_index,
            timestamp,
            nonce,
            signature_blocks,
            emitter_chain,
            emitter_address,
            sequence,
            consistency_level,
            payload,
            hash,
        }
    }

    /// Parses the signature blocks of a VAA v2 starting at `pos`, and returns
    /// them with the offset of the body. Panics unless every block is well-formed:
    ///  - blocks are in strictly ascending SchemeID order, which also excludes SchemeID 0
    ///  - BlockLen == 1 + LenSignatures * (1 + signature length), with a non-empty
    ///    signature length, which is 65 bytes for secp256k1
    ///  - signatures are in strictly ascending guardian index order
    ///
    /// The signature length of other schemes is checked when they are verified.
    fn parse_signature_blocks(data: &[u8], mut pos: usize) -> (Vec<SignatureBlock>, usize) {
        let num_blocks = data.get_u8(pos);
        pos += 1;

        let mut blocks = Vec::with_capacity(num_blocks as usize);
        let mut last_scheme_id = 0;
        for _ in 0..num_blocks {
            let scheme_id = data.get_u8(pos);
            if scheme_id <= last_scheme_id {
                env::panic_str("InvalidSignatureBlockOrder");
            }
            last_scheme_id = scheme_id;

            let block_len = data.get_u32(pos + 1) as usize;
            let num_signatures = data.get_u8(pos + 5) as usize;
            pos += 5;
            if block_len == 0 || pos + block_len > data.len() {
                env::panic_str("InvalidSignatureBlock");
            }

            let signature_length = if num_signatures == 0 {
                if block_len != 1 {
                    env::panic_str("InvalidSignatureBlock");
                }
                0
            } else {
                // Not is_multiple_of, which Rust 1.63 lacks
                #[allow(unknown_lints, clippy::manual_is_multiple_of)]
                if (block_len - 1) % num_signatures != 0 || (block_len - 1) / num_signatures <= 1 {
                    env::panic_str("InvalidSignatureBlock");
                }
                (block_len - 1) / num_signatures - 1
            };
            if scheme_id == SCHEME_SECP256K1
                && num_signatures != 0
                && signature_length != SECP256K1_SIGNATURE_LEN
            {
                env::panic_str("InvalidSignatureBlock");
            }

            let block = SignatureBlock {
                scheme_id,
                num_signatures,
                offset: pos + 1,
                signature_length,
            };

            let mut last_index: i32 = -1;
            for (index, _) in block.signatures(data) {
                if index as i32 <= last_index {
                    env::panic_str("WrongGuardianIndexOrder");
                }
                last_index = index as i32;
            }

            blocks.push(block);
            pos += block_len;
        }

        (blocks, pos)
    }
}

#![allow(dead_code)]

use std::path::{Path, PathBuf};

use serde_json::Value;

/// Shared with `ethereum/mldsa`, so both chains pass the same vectors.
pub fn evm_fixture_path(file_name: &str) -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../../../../ethereum/mldsa/test/fixtures")
        .join(file_name)
}

pub fn decode_prefixed_hex(prefixed_hex: &str) -> Vec<u8> {
    let hex_digits = prefixed_hex
        .strip_prefix("0x")
        .expect("fixture hex has a 0x prefix");
    assert_eq!(hex_digits.len() % 2, 0, "odd-length hex in fixture");
    (0..hex_digits.len())
        .step_by(2)
        .map(|index| {
            u8::from_str_radix(&hex_digits[index..index + 2], 16).expect("fixture hex digit")
        })
        .collect()
}

pub struct FixtureVector {
    pub public_key: Vec<u8>,
    pub context: Vec<u8>,
    /// The VAA digest that `message` is derived from; empty for non-Wormhole vectors.
    pub vaa_digest: Vec<u8>,
    pub message: Vec<u8>,
    pub signature: Vec<u8>,
    pub expected_valid: bool,
    pub description: String,
}

pub struct FixtureSet {
    pub public_keys: Vec<Vec<u8>>,
    pub vectors: Vec<FixtureVector>,
}

/// `vectors.json` stores keys as objects with `pk`; `wormhole_vectors.json` as bare hex strings.
pub fn load_fixture_set(file_name: &str) -> FixtureSet {
    let path = evm_fixture_path(file_name);
    let fixture_text = std::fs::read_to_string(&path)
        .unwrap_or_else(|error| panic!("read {}: {error}", path.display()));
    let fixture_root: Value = serde_json::from_str(&fixture_text).expect("fixture is JSON");
    let public_keys: Vec<Vec<u8>> = fixture_root["keys"]
        .as_array()
        .expect("keys array")
        .iter()
        .map(|key| match key {
            Value::String(hex) => decode_prefixed_hex(hex),
            Value::Object(fields) => decode_prefixed_hex(fields["pk"].as_str().expect("pk string")),
            unexpected_entry => panic!("unexpected key entry {unexpected_entry}"),
        })
        .collect();
    let vectors = fixture_root["vectors"]
        .as_array()
        .expect("vectors array")
        .iter()
        .map(|vector| {
            let key_index = usize::try_from(vector["key"].as_u64().expect("key index")).unwrap();
            FixtureVector {
                public_key: public_keys[key_index].clone(),
                context: vector
                    .get("ctx")
                    .and_then(Value::as_str)
                    .map(decode_prefixed_hex)
                    .unwrap_or_default(),
                vaa_digest: vector
                    .get("digest")
                    .and_then(Value::as_str)
                    .map(decode_prefixed_hex)
                    .unwrap_or_default(),
                message: decode_prefixed_hex(vector["msg"].as_str().expect("msg")),
                signature: decode_prefixed_hex(vector["sig"].as_str().expect("sig")),
                expected_valid: vector["valid"].as_bool().expect("valid flag"),
                description: vector
                    .get("source")
                    .or_else(|| vector.get("comment"))
                    .and_then(Value::as_str)
                    .unwrap_or("")
                    .to_owned(),
            }
        })
        .collect();
    FixtureSet {
        public_keys,
        vectors,
    }
}

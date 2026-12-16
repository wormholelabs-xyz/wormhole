//! Core governance actions 6 and 7 (`sdk/vaa/payloads_schemes.go`).

use byteorder::{
    BigEndian,
    ReadBytesExt,
    WriteBytesExt,
};
use solana_program::pubkey::Pubkey;
use solitaire::SolitaireError;
use std::io::{
    Cursor,
    Read,
    Write,
};

use crate::{
    accounts::{
        guardian_set_schemes::SchemeKeyCommitments,
        verification_policy::SchemeVerifier,
    },
    error::Error::{
        InvalidGovernanceAction,
        InvalidGovernanceChain,
        InvalidGovernanceModule,
        InvalidGuardianSetUpgradeV2Payload,
        InvalidVerificationPolicyPayload,
    },
    scheme_types::{
        GuardianCount,
        KeyCommitment,
        SchemeId,
        SchemeSet,
        SCHEME_SET_LEN,
    },
    DeserializeGovernancePayload,
    DeserializePayload,
    SerializeGovernancePayload,
    SerializePayload,
    OUR_CHAIN_ID,
};

const CHAIN_ID_ALL_CHAINS: u16 = 0;

/// Module, action and target chain; returns the target chain.
fn read_core_governance_header<T: SerializeGovernancePayload>(
    cursor: &mut Cursor<&[u8]>,
) -> Result<u16, SolitaireError> {
    let mut module = [0u8; 32];
    cursor.read_exact(&mut module)?;
    if module != format!("{:\0>32}", T::MODULE).as_bytes() {
        return Err(InvalidGovernanceModule.into());
    }
    if cursor.read_u8()? != T::ACTION {
        return Err(InvalidGovernanceAction.into());
    }
    Ok(cursor.read_u16::<BigEndian>()?)
}

fn check_fully_read(cursor: &Cursor<&[u8]>) -> Option<()> {
    if cursor.position() == cursor.get_ref().len() as u64 {
        Some(())
    } else {
        None
    }
}

fn read_scheme_set(cursor: &mut Cursor<&[u8]>) -> Option<SchemeSet> {
    let mut bitmap = [0u8; SCHEME_SET_LEN];
    cursor.read_exact(&mut bitmap).ok()?;
    SchemeSet::from_bitmap(bitmap)
}

/// Strictly ascending: rejects repeats and scheme 0.
fn read_next_scheme_id(cursor: &mut Cursor<&[u8]>, previous: Option<SchemeId>) -> Option<SchemeId> {
    let scheme_id = SchemeId::new(cursor.read_u8().ok()?)?;
    match previous {
        Some(previous) if scheme_id <= previous => None,
        _ => Some(scheme_id),
    }
}

/// Action 6. Target chain 0 only.
pub struct GovernancePayloadGuardianSetUpgradeV2 {
    pub new_guardian_set_index: u32,
    pub guardian_count: GuardianCount,
    /// At least one scheme; strictly ascending; `guardian_count` commitments each.
    pub scheme_key_commitments: Vec<SchemeKeyCommitments>,
}

impl GovernancePayloadGuardianSetUpgradeV2 {
    pub fn schemes(&self) -> SchemeSet {
        self.scheme_key_commitments
            .iter()
            .fold(SchemeSet::EMPTY, |schemes, scheme_keys| {
                schemes.with(scheme_keys.scheme_id)
            })
    }

    pub fn commitments_of(&self, scheme_id: SchemeId) -> Option<&[KeyCommitment]> {
        self.scheme_key_commitments
            .iter()
            .find(|scheme_keys| scheme_keys.scheme_id == scheme_id)
            .map(|scheme_keys| scheme_keys.commitments.as_slice())
    }

    fn parse_body(cursor: &mut Cursor<&[u8]>) -> Option<GovernancePayloadGuardianSetUpgradeV2> {
        let new_guardian_set_index = cursor.read_u32::<BigEndian>().ok()?;
        let guardian_count = GuardianCount::new(cursor.read_u8().ok()?)?;
        let scheme_count = cursor.read_u8().ok()?;
        if scheme_count == 0 {
            return None;
        }
        let mut scheme_key_commitments = Vec::with_capacity(usize::from(scheme_count));
        let mut previous = None;
        for _ in 0..scheme_count {
            let scheme_id = read_next_scheme_id(cursor, previous)?;
            previous = Some(scheme_id);
            let mut commitments = Vec::with_capacity(guardian_count.as_usize());
            for _ in 0..guardian_count.get() {
                let mut commitment = [0u8; 32];
                cursor.read_exact(&mut commitment).ok()?;
                commitments.push(KeyCommitment(commitment));
            }
            scheme_key_commitments.push(SchemeKeyCommitments {
                scheme_id,
                commitments,
            });
        }
        check_fully_read(cursor)?;
        Some(GovernancePayloadGuardianSetUpgradeV2 {
            new_guardian_set_index,
            guardian_count,
            scheme_key_commitments,
        })
    }
}

impl SerializePayload for GovernancePayloadGuardianSetUpgradeV2 {
    fn serialize<W: Write>(&self, writer: &mut W) -> Result<(), SolitaireError> {
        writer.write_u32::<BigEndian>(self.new_guardian_set_index)?;
        writer.write_u8(self.guardian_count.get())?;
        writer.write_u8(self.scheme_key_commitments.len() as u8)?;
        for scheme_keys in &self.scheme_key_commitments {
            writer.write_u8(scheme_keys.scheme_id.get())?;
            for commitment in &scheme_keys.commitments {
                writer.write_all(&commitment.0)?;
            }
        }
        Ok(())
    }
}

impl SerializeGovernancePayload for GovernancePayloadGuardianSetUpgradeV2 {
    const MODULE: &'static str = "Core";
    const ACTION: u8 = 6;
}

impl DeserializeGovernancePayload for GovernancePayloadGuardianSetUpgradeV2 {
}

impl DeserializePayload for GovernancePayloadGuardianSetUpgradeV2 {
    fn deserialize(buf: &mut &[u8]) -> Result<Self, SolitaireError> {
        let mut cursor = Cursor::new(*buf);
        let target_chain = read_core_governance_header::<Self>(&mut cursor)?;
        if target_chain != CHAIN_ID_ALL_CHAINS {
            return Err(InvalidGovernanceChain.into());
        }
        Self::parse_body(&mut cursor).ok_or_else(|| InvalidGuardianSetUpgradeV2Payload.into())
    }
}

/// Action 7. Target chain `OUR_CHAIN_ID` only.
pub struct GovernancePayloadSetVerificationPolicy {
    pub policy_index: u64,
    pub accepted: SchemeSet,
    pub required: SchemeSet,
    pub governance_required: SchemeSet,
    /// Strictly ascending scheme IDs.
    pub verifiers: Vec<SchemeVerifier>,
}

impl GovernancePayloadSetVerificationPolicy {
    pub fn verifier_schemes(&self) -> SchemeSet {
        self.verifiers
            .iter()
            .fold(SchemeSet::EMPTY, |schemes, verifier| {
                schemes.with(verifier.scheme_id)
            })
    }

    fn parse_body(cursor: &mut Cursor<&[u8]>) -> Option<GovernancePayloadSetVerificationPolicy> {
        let policy_index = cursor.read_u64::<BigEndian>().ok()?;
        let accepted = read_scheme_set(cursor)?;
        let required = read_scheme_set(cursor)?;
        let governance_required = read_scheme_set(cursor)?;
        let verifier_count = cursor.read_u8().ok()?;
        let mut verifiers = Vec::with_capacity(usize::from(verifier_count));
        let mut previous = None;
        for _ in 0..verifier_count {
            let scheme_id = read_next_scheme_id(cursor, previous)?;
            previous = Some(scheme_id);
            let mut program = [0u8; 32];
            cursor.read_exact(&mut program).ok()?;
            verifiers.push(SchemeVerifier {
                scheme_id,
                program: Pubkey::new_from_array(program),
            });
        }
        check_fully_read(cursor)?;
        Some(GovernancePayloadSetVerificationPolicy {
            policy_index,
            accepted,
            required,
            governance_required,
            verifiers,
        })
    }
}

impl SerializePayload for GovernancePayloadSetVerificationPolicy {
    fn serialize<W: Write>(&self, writer: &mut W) -> Result<(), SolitaireError> {
        writer.write_u64::<BigEndian>(self.policy_index)?;
        writer.write_all(&self.accepted.to_bitmap())?;
        writer.write_all(&self.required.to_bitmap())?;
        writer.write_all(&self.governance_required.to_bitmap())?;
        writer.write_u8(self.verifiers.len() as u8)?;
        for verifier in &self.verifiers {
            writer.write_u8(verifier.scheme_id.get())?;
            writer.write_all(verifier.program.as_ref())?;
        }
        Ok(())
    }
}

impl SerializeGovernancePayload for GovernancePayloadSetVerificationPolicy {
    const MODULE: &'static str = "Core";
    const ACTION: u8 = 7;
}

impl DeserializeGovernancePayload for GovernancePayloadSetVerificationPolicy {
}

impl DeserializePayload for GovernancePayloadSetVerificationPolicy {
    fn deserialize(buf: &mut &[u8]) -> Result<Self, SolitaireError> {
        let mut cursor = Cursor::new(*buf);
        let target_chain = read_core_governance_header::<Self>(&mut cursor)?;
        if target_chain != OUR_CHAIN_ID {
            return Err(InvalidGovernanceChain.into());
        }
        Self::parse_body(&mut cursor).ok_or_else(|| InvalidVerificationPolicyPayload.into())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// `node/hack/core_scheme_fixtures`: "set 3 with ML-DSA-44 keys only (phase 7b)".
    const GO_GUARDIAN_SET_UPGRADE_V2_HEX: &str = "00000000000000000000000000000000000000000000000000000000436f7265060000000000030701029fe4ec6cb4a2c5c1fb150bae07d47a307c3040b69560803a882fab33d0603d172b566aa82596a607f5362302decfeacff79f37a2dd771e7ed94566ed5d599e1d903634199e44c51ddc58991def0ca65330c0d65afdcaaac93b84732341987d41eac2cc9073aa6a0cb2837438d83e6210d036708b28df9333e3e1fab27f228729a18027fba6ee8f7093acee93b42eff8ef5c9cddcdd05cb2d751c4e982afcda31c0237d040211b3a019ee41718a5f37a07d32b9137079ed21a08b31541c71d997a387628a423af47ba93760be959d8dee6202a02bfba05b3e6d83b653c8040b8e";
    /// `node/hack/core_scheme_fixtures`: "phase 3.5", chain 1.
    const GO_VERIFICATION_POLICY_HEX: &str = "00000000000000000000000000000000000000000000000000000000436f7265070001000000000000000100000000000000000000000000000000000000000000000000000000000000060000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000201020e0b745506e0f27f8b6751f0ecd14f90320596beb4022bb903fa006c6ac03b79";

    fn decode_hex(hex: &str) -> Vec<u8> {
        (0..hex.len())
            .step_by(2)
            .map(|offset| u8::from_str_radix(&hex[offset..offset + 2], 16).unwrap())
            .collect()
    }

    fn error_code(error: SolitaireError) -> u64 {
        match error {
            SolitaireError::Custom(code) => code,
            _ => panic!("not a custom error"),
        }
    }

    #[test]
    fn go_guardian_set_upgrade_v2_vector_parses_and_round_trips() {
        let payload = decode_hex(GO_GUARDIAN_SET_UPGRADE_V2_HEX);
        let parsed = GovernancePayloadGuardianSetUpgradeV2::deserialize(&mut &payload[..])
            .ok()
            .unwrap();
        assert_eq!(parsed.new_guardian_set_index, 3);
        assert_eq!(parsed.guardian_count.get(), 7);
        assert_eq!(parsed.schemes(), SchemeSet::single(SchemeId::MLDSA44));
        assert_eq!(parsed.commitments_of(SchemeId::MLDSA44).unwrap().len(), 7);
        let mut with_chain_zero = SerializeGovernancePayload::try_to_vec(&parsed).unwrap();
        with_chain_zero[33..35].copy_from_slice(&0u16.to_be_bytes());
        assert_eq!(with_chain_zero, payload);
    }

    #[test]
    fn go_verification_policy_vector_parses_and_round_trips() {
        if OUR_CHAIN_ID != 1 {
            return;
        }
        let payload = decode_hex(GO_VERIFICATION_POLICY_HEX);
        let parsed = GovernancePayloadSetVerificationPolicy::deserialize(&mut &payload[..])
            .ok()
            .unwrap();
        assert_eq!(parsed.policy_index, 1);
        assert_eq!(
            parsed.accepted,
            SchemeSet::SECP256K1.with(SchemeId::MLDSA44)
        );
        assert_eq!(parsed.required, SchemeSet::EMPTY);
        assert_eq!(parsed.governance_required, SchemeSet::SECP256K1);
        assert_eq!(parsed.verifiers.len(), 1);
        assert_eq!(
            parsed.verifier_schemes(),
            SchemeSet::single(SchemeId::MLDSA44)
        );
        assert_eq!(
            SerializeGovernancePayload::try_to_vec(&parsed).unwrap(),
            payload
        );
    }

    #[test]
    fn guardian_set_upgrade_v2_rejects_a_chain_other_than_zero() {
        let mut payload = decode_hex(GO_GUARDIAN_SET_UPGRADE_V2_HEX);
        payload[33..35].copy_from_slice(&OUR_CHAIN_ID.to_be_bytes());
        let error = GovernancePayloadGuardianSetUpgradeV2::deserialize(&mut &payload[..])
            .err()
            .unwrap();
        assert_eq!(error_code(error), InvalidGovernanceChain as u64);
    }

    #[test]
    fn guardian_set_upgrade_v2_rejects_malformed_bodies() {
        let valid = decode_hex(GO_GUARDIAN_SET_UPGRADE_V2_HEX);
        let header_len = 35;
        let mut trailing = valid.clone();
        trailing.push(0);
        let mut zero_guardians = valid.clone();
        zero_guardians[header_len + 4] = 0;
        let mut zero_schemes = valid.clone();
        zero_schemes[header_len + 5] = 0;
        let mut scheme_zero = valid.clone();
        scheme_zero[header_len + 6] = 0;
        let truncated = valid[..valid.len() - 1].to_vec();
        for (case, payload) in [
            ("trailing byte", trailing),
            ("zero guardians", zero_guardians),
            ("zero schemes", zero_schemes),
            ("scheme 0", scheme_zero),
            ("truncated", truncated),
        ] {
            let error = GovernancePayloadGuardianSetUpgradeV2::deserialize(&mut &payload[..])
                .err()
                .unwrap_or_else(|| panic!("{}", case));
            assert_eq!(
                error_code(error),
                InvalidGuardianSetUpgradeV2Payload as u64,
                "{}",
                case
            );
        }
    }

    #[test]
    fn verification_policy_rejects_chain_zero_and_malformed_bodies() {
        if OUR_CHAIN_ID != 1 {
            return;
        }
        let valid = decode_hex(GO_VERIFICATION_POLICY_HEX);
        let mut chain_zero = valid.clone();
        chain_zero[33..35].copy_from_slice(&0u16.to_be_bytes());
        let error = GovernancePayloadSetVerificationPolicy::deserialize(&mut &chain_zero[..])
            .err()
            .unwrap();
        assert_eq!(error_code(error), InvalidGovernanceChain as u64);

        let accepted_last_byte = 35 + 8 + 31;
        let mut scheme_zero = valid.clone();
        scheme_zero[accepted_last_byte] |= 1;
        let mut trailing = valid.clone();
        trailing.push(0);
        let verifier_scheme_offset = 35 + 8 + 96 + 1;
        let mut verifier_scheme_zero = valid.clone();
        verifier_scheme_zero[verifier_scheme_offset] = 0;
        for (case, payload) in [
            ("scheme 0 in accepted", scheme_zero),
            ("trailing byte", trailing),
            ("verifier for scheme 0", verifier_scheme_zero),
        ] {
            let error = GovernancePayloadSetVerificationPolicy::deserialize(&mut &payload[..])
                .err()
                .unwrap_or_else(|| panic!("{}", case));
            assert_eq!(
                error_code(error),
                InvalidVerificationPolicyPayload as u64,
                "{}",
                case
            );
        }
    }
}

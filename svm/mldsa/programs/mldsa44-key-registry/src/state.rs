use core::mem::{align_of, offset_of, size_of};

use bytemuck_derive::{Pod, Zeroable};
use solana_ml_dsa::ml_dsa_44::{PUBLIC_KEY_LEN, PreparedVerifyingKey};

use crate::error::KeyRegistryError;

pub const PREPARED_KEY_SEED_PREFIX: &[u8] = b"mldsa44_prepared_key";
pub const PREPARED_KEY_DISCRIMINATOR: [u8; 8] = *b"MLDSA044";
/// Layout of `solana-ml-dsa` 0.1.0 `PreparedVerifyingKey`. Bump when a crate upgrade changes it.
pub const PREPARED_KEY_LAYOUT_VERSION: u8 = 1;
pub const KEY_COMMITMENT_LEN: usize = 32;

pub const PREPARED_KEY_HEADER_LEN: usize = size_of::<PreparedKeyHeaderLayout>();
pub const PREPARED_KEY_ACCOUNT_LEN: usize =
    PREPARED_KEY_HEADER_LEN + PreparedVerifyingKey::<false>::BYTE_LEN;
pub const PREPARED_KEY_STATE_OFFSET: usize = offset_of!(PreparedKeyHeaderLayout, state);
pub const PREPARED_KEY_LAYOUT_VERSION_OFFSET: usize =
    offset_of!(PreparedKeyHeaderLayout, prepared_layout_version);
pub const PREPARED_KEY_ZERO_PADDING_OFFSET: usize =
    offset_of!(PreparedKeyHeaderLayout, zero_padding);

const _: () = {
    assert!(PREPARED_KEY_HEADER_LEN == 48);
    assert!(size_of::<PreparedKeyHeader>() == PREPARED_KEY_HEADER_LEN);
    assert!(align_of::<PreparedKeyHeaderLayout>() == 1);
    assert!(offset_of!(PreparedKeyHeaderLayout, discriminator) == 0);
    assert!(offset_of!(PreparedKeyHeaderLayout, commitment) == 8);
    assert!(offset_of!(PreparedKeyHeaderLayout, bump) == 40);
    assert!(PREPARED_KEY_STATE_OFFSET == 41);
    assert!(PREPARED_KEY_LAYOUT_VERSION_OFFSET == 42);
    assert!(PREPARED_KEY_ZERO_PADDING_OFFSET == 43);
    // Account data is 8-byte aligned; the prepared key needs 4.
    assert!(PREPARED_KEY_HEADER_LEN.is_multiple_of(8));
    assert!(PREPARED_KEY_ACCOUNT_LEN == 20_592);
};

/// `keccak256(pk)` of a 1,312-byte FIPS 204 public key: the `SchemeMLDSA44`
/// commitment in `GuardianSetUpgradeV2`.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Pod, Zeroable)]
#[repr(transparent)]
pub struct KeyCommitment([u8; KEY_COMMITMENT_LEN]);

impl KeyCommitment {
    pub fn of_public_key(public_key: &[u8; PUBLIC_KEY_LEN]) -> Self {
        Self(solana_keccak_hasher::hash(public_key).to_bytes())
    }

    pub const fn from_bytes(bytes: [u8; KEY_COMMITMENT_LEN]) -> Self {
        Self(bytes)
    }

    pub const fn as_bytes(&self) -> &[u8; KEY_COMMITMENT_LEN] {
        &self.0
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u8)]
pub enum PreparedKeyState {
    Allocating = 0,
    Ready = 1,
}

/// Byte layout of the first 48 bytes of a prepared-key account. Private, because
/// every 48-byte pattern casts to it.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Pod, Zeroable)]
#[repr(C)]
struct PreparedKeyHeaderLayout {
    discriminator: [u8; 8],
    commitment: KeyCommitment,
    bump: u8,
    state: u8,
    prepared_layout_version: u8,
    zero_padding: [u8; 5],
}

/// A checked prepared-key header. Built only by [`Self::new`] or [`Self::from_account_data`].
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct PreparedKeyHeader(PreparedKeyHeaderLayout);

impl PreparedKeyHeader {
    pub const fn new(commitment: KeyCommitment, bump: u8, state: PreparedKeyState) -> Self {
        Self(PreparedKeyHeaderLayout {
            discriminator: PREPARED_KEY_DISCRIMINATOR,
            commitment,
            bump,
            state: state as u8,
            prepared_layout_version: PREPARED_KEY_LAYOUT_VERSION,
            zero_padding: [0; 5],
        })
    }

    /// Copies the first 48 bytes out and checks them.
    pub fn from_account_data(account_data: &[u8]) -> Result<Self, KeyRegistryError> {
        let header_bytes = account_data
            .get(..PREPARED_KEY_HEADER_LEN)
            .ok_or(KeyRegistryError::PreparedKeyHeaderMalformed)?;
        let layout: PreparedKeyHeaderLayout = bytemuck::try_pod_read_unaligned(header_bytes)
            .map_err(|_| KeyRegistryError::PreparedKeyHeaderMalformed)?;
        layout.check_well_formed()?;
        Ok(Self(layout))
    }

    pub fn write_to_account_data(&self, account_data: &mut [u8]) -> Result<(), KeyRegistryError> {
        account_data
            .get_mut(..PREPARED_KEY_HEADER_LEN)
            .ok_or(KeyRegistryError::PreparedKeyAccountLengthMismatch)?
            .copy_from_slice(bytemuck::bytes_of(&self.0));
        Ok(())
    }

    pub const fn with_state(self, state: PreparedKeyState) -> Self {
        let mut layout = self.0;
        layout.state = state as u8;
        Self(layout)
    }

    pub const fn commitment(&self) -> KeyCommitment {
        self.0.commitment
    }

    pub const fn bump(&self) -> u8 {
        self.0.bump
    }

    /// Fails closed: only the byte `1` reads as `Ready`.
    pub const fn state(&self) -> PreparedKeyState {
        if self.0.state == PreparedKeyState::Ready as u8 {
            PreparedKeyState::Ready
        } else {
            PreparedKeyState::Allocating
        }
    }
}

impl PreparedKeyHeaderLayout {
    fn check_well_formed(&self) -> Result<(), KeyRegistryError> {
        let state_is_known = self.state == PreparedKeyState::Allocating as u8
            || self.state == PreparedKeyState::Ready as u8;
        if self.discriminator != PREPARED_KEY_DISCRIMINATOR
            || !state_is_known
            || self.zero_padding != [0; 5]
        {
            return Err(KeyRegistryError::PreparedKeyHeaderMalformed);
        }
        if self.prepared_layout_version != PREPARED_KEY_LAYOUT_VERSION {
            return Err(KeyRegistryError::PreparedKeyLayoutVersionUnsupported);
        }
        Ok(())
    }
}

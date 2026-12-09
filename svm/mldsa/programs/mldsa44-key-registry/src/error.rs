use solana_program_error::ProgramError;

/// Returned as `ProgramError::Custom(code)`. Codes start at 1 and are stable.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[repr(u32)]
pub enum KeyRegistryError {
    InstructionDataLengthMismatch = 1,
    UnknownInstructionTag = 2,
    AccountCountMismatch = 3,
    PayerNotSigner = 4,
    PreparedKeyAccountNotWritable = 5,
    SystemProgramAccountMismatch = 6,
    PreparedKeyAddressMismatch = 7,
    PreparedKeyAccountNotOwnedByRegistry = 8,
    PreparedKeyAccountLengthMismatch = 9,
    PreparedKeyHeaderMalformed = 10,
    PreparedKeyNotReady = 11,
    PublicKeyHashDiffersFromCommitment = 12,
    RequestedCommitmentDiffersFromAccount = 13,
    PreparedKeyStorageMisaligned = 14,
    InvalidSignature = 15,
    PreparedKeyAccountNotFullyAllocated = 16,
    PreparedKeyLayoutVersionUnsupported = 17,
}

impl From<KeyRegistryError> for ProgramError {
    fn from(error: KeyRegistryError) -> Self {
        ProgramError::Custom(error as u32)
    }
}

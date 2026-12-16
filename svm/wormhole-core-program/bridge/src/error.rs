//! Define application level errors that can be returned by the various instruction handlers that
//! make up the wormhole bridge.

use crate::trace;
use solitaire::SolitaireError;

#[derive(Debug)]
pub enum Error {
    GuardianSetMismatch,
    InstructionAtWrongIndex,
    InsufficientFees,
    InvalidFeeRecipient,
    InvalidGovernanceAction,
    InvalidGovernanceChain,
    InvalidGovernanceKey,
    InvalidGovernanceModule,
    InvalidGovernanceWithdrawal,
    InvalidGuardianSetUpgrade,
    InvalidHash,
    InvalidSecpInstruction,
    MathOverflow,
    PostVAAConsensusFailed,
    PostVAAGuardianSetExpired,
    TooManyGuardians,
    VAAAlreadyExecuted,
    VAAInvalid,
    InvalidPayloadLength,
    EmitterChanged,
    InvalidAccountPrefix,
    MessageWithinRetentionWindow,
    InvalidDerivedAccount,
    GuardianSetStillActive,
    InvalidProgramOwner,
    InvalidSchemeAccountState,
    InvalidSchemeAccountAddress,
    SchemeAccountFieldMismatch,
    InvalidSystemProgram,
    PostedVAASchemesAccountMissing,
    VerificationPolicyAccountMissing,
    PostedVAASchemesPolicyIsStale,
    GovernanceVAADoesNotSatisfyPolicy,
    NotSignedByCurrentGuardianSet,
    InvalidGuardianSetUpgradeV2Payload,
    AcceptedSchemeHasNoKeys,
    InvalidVerificationPolicyPayload,
    PolicyIndexNotIncreasing,
    AcceptedSchemesEmpty,
    RequiredSchemesNotAccepted,
    GovernanceRequiredSchemesNotAccepted,
    InvalidSchemeVerifiers,
    SchemeVerifierNotExecutable,
    SchemeNotAccepted,
    SchemeVerifierMismatch,
    SchemeNotInGuardianSet,
    GuardianIndexOutOfRange,
    SchemeVerifierRejectedSignature,
    UnsupportedSchemeSignature,
    NoSignatureSetGiven,
    NoSignatureSetReachedQuorum,
    InvalidSchemeSignatureSetOrder,
    GuardianCountMismatch,
    PostedVAASchemesEpochIsOlder,
    VAADoesNotSatisfyPolicy,
    UseGuardianSetUpgradeV2,
}

/// Errors thrown by the program will bubble up to the solitaire wrapper, which needs a way to
/// translate these errors into something Solitaire can log and handle.
impl From<Error> for SolitaireError {
    fn from(e: Error) -> SolitaireError {
        trace!("ProgramError: {:?}", e);
        SolitaireError::Custom(e as u64)
    }
}

#[cfg(test)]
mod tests {
    use super::Error;

    #[test]
    fn existing_error_codes_are_unchanged_and_scheme_codes_follow() {
        assert_eq!(Error::InvalidProgramOwner as u64, 24);
        assert_eq!(Error::InvalidSchemeAccountState as u64, 25);
        assert_eq!(Error::VerificationPolicyAccountMissing as u64, 30);
        assert_eq!(Error::UseGuardianSetUpgradeV2 as u64, 55);
    }
}

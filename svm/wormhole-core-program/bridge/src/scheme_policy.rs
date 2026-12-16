//! Policy rules of whitepaper 0018 (`Messages.sol`, `Governance.sol`), on stored scheme state.

use solitaire::Result;

use crate::{
    accounts::{
        guardian_set_schemes::GuardianSetSchemesData,
        posted_vaa_schemes::{
            EpochOrder,
            PostedVAASchemesData,
            SchemeVerificationEpoch,
        },
        verification_policy::VerificationPolicyData,
    },
    error::Error::{
        AcceptedSchemeHasNoKeys,
        AcceptedSchemesEmpty,
        GovernanceRequiredSchemesNotAccepted,
        GovernanceVAADoesNotSatisfyPolicy,
        GuardianCountMismatch,
        InvalidSchemeVerifiers,
        NotSignedByCurrentGuardianSet,
        PolicyIndexNotIncreasing,
        PostedVAASchemesEpochIsOlder,
        PostedVAASchemesPolicyIsStale,
        RequiredSchemesNotAccepted,
        UseGuardianSetUpgradeV2,
        VAADoesNotSatisfyPolicy,
    },
    scheme_governance_payloads::GovernancePayloadSetVerificationPolicy,
    scheme_types::{
        GuardianCount,
        SchemeId,
        SchemeSet,
    },
    GuardianSetData,
};

/// Schemes the core verifies itself (`SchemeState.sol:12`).
pub const NATIVE_SCHEMES: SchemeSet = SchemeSet::SECP256K1;

/// The schemes and size of one guardian set (plan 5.2).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct GuardianSetSchemeSummary {
    pub schemes: SchemeSet,
    pub guardian_count: GuardianCount,
}

impl GuardianSetSchemeSummary {
    /// From `GuardianSetSchemes` if it has data, else from the legacy keys. Fails for a set of 0 guardians.
    pub fn of_guardian_set(
        guardian_set_schemes: Option<&GuardianSetSchemesData>,
        guardian_set: &GuardianSetData,
    ) -> Result<GuardianSetSchemeSummary> {
        match guardian_set_schemes {
            Some(guardian_set_schemes) => Ok(GuardianSetSchemeSummary {
                schemes: guardian_set_schemes.schemes,
                guardian_count: guardian_set_schemes.guardian_count,
            }),
            None => Ok(GuardianSetSchemeSummary {
                schemes: SchemeSet::SECP256K1,
                guardian_count: GuardianCount::from_key_count(guardian_set.keys.len())
                    .ok_or(GuardianCountMismatch)?,
            }),
        }
    }

    /// For a set with `GuardianSetSchemes` data and scheme 1, the legacy keys must count the same guardians.
    pub fn check_legacy_keys_match(&self, guardian_set: &GuardianSetData) -> Result<()> {
        if self.schemes.contains(SchemeId::SECP256K1)
            && guardian_set.keys.len() != self.guardian_count.as_usize()
        {
            return Err(GuardianCountMismatch.into());
        }
        Ok(())
    }
}

/// `Messages.sol` `verifyParsedVM`: one accepted scheme verified, every required scheme verified.
pub fn check_vaa_satisfies_policy(
    verified_schemes: SchemeSet,
    policy: &VerificationPolicyData,
) -> Result<()> {
    if verified_schemes.intersection(policy.accepted).is_empty()
        || !policy.required.is_subset_of(verified_schemes)
    {
        return Err(VAADoesNotSatisfyPolicy.into());
    }
    Ok(())
}

/// `posted_vaa_schemes` `None` (a `post_vaa` post) counts as secp256k1 only.
pub fn check_governance_vaa_satisfies_policy(
    posted_vaa_schemes: Option<&PostedVAASchemesData>,
    policy: &VerificationPolicyData,
) -> Result<()> {
    let verified_schemes = match posted_vaa_schemes {
        Some(posted_vaa_schemes) => {
            if posted_vaa_schemes.policy_index != policy.policy_index {
                return Err(PostedVAASchemesPolicyIsStale.into());
            }
            posted_vaa_schemes.verified_schemes
        }
        None => NATIVE_SCHEMES,
    };
    let governance_required = policy.required.union(policy.governance_required);
    if verified_schemes.intersection(policy.accepted).is_empty()
        || !governance_required.is_subset_of(verified_schemes)
    {
        return Err(GovernanceVAADoesNotSatisfyPolicy.into());
    }
    Ok(())
}

/// Actions 6 and 7 (`Governance.sol:317`).
pub fn check_signed_by_current_guardian_set(
    posted_vaa_schemes: Option<&PostedVAASchemesData>,
    current_guardian_set_index: u32,
) -> Result<()> {
    match posted_vaa_schemes {
        Some(posted_vaa_schemes)
            if posted_vaa_schemes.guardian_set_index == current_guardian_set_index =>
        {
            Ok(())
        }
        _ => Err(NotSignedByCurrentGuardianSet.into()),
    }
}

/// Action 2 (`Governance.sol:83-85`).
pub fn check_policy_accepts_only_secp256k1(policy: &VerificationPolicyData) -> Result<()> {
    if !policy.accepted.is_subset_of(SchemeSet::SECP256K1) {
        return Err(UseGuardianSetUpgradeV2.into());
    }
    Ok(())
}

/// Plan 7.4 record epoch rule.
pub fn schemes_to_record_after_post(
    posted_vaa_exists: bool,
    posted_vaa_schemes: Option<&PostedVAASchemesData>,
    post_epoch: SchemeVerificationEpoch,
    freshly_verified_schemes: SchemeSet,
) -> Result<SchemeSet> {
    let existing_record = match posted_vaa_schemes {
        Some(posted_vaa_schemes) if posted_vaa_exists => posted_vaa_schemes,
        _ => return Ok(freshly_verified_schemes),
    };
    match post_epoch.order_against(existing_record.epoch()) {
        EpochOrder::Same => Ok(existing_record
            .verified_schemes
            .union(freshly_verified_schemes)),
        EpochOrder::Newer => Ok(freshly_verified_schemes),
        EpochOrder::OlderOrIncomparable => Err(PostedVAASchemesEpochIsOlder.into()),
    }
}

/// `Governance.sol:188-213` for a new policy against the current policy and guardian set.
pub fn check_new_policy_is_valid(
    new_policy: &GovernancePayloadSetVerificationPolicy,
    current_policy_index: u64,
    current_guardian_set_schemes: SchemeSet,
) -> Result<()> {
    if new_policy.policy_index <= current_policy_index {
        return Err(PolicyIndexNotIncreasing.into());
    }
    if new_policy.accepted.is_empty() {
        return Err(AcceptedSchemesEmpty.into());
    }
    if !new_policy.required.is_subset_of(new_policy.accepted) {
        return Err(RequiredSchemesNotAccepted.into());
    }
    if !new_policy
        .governance_required
        .is_subset_of(new_policy.accepted)
    {
        return Err(GovernanceRequiredSchemesNotAccepted.into());
    }
    if !new_policy
        .accepted
        .is_subset_of(current_guardian_set_schemes)
    {
        return Err(AcceptedSchemeHasNoKeys.into());
    }
    let non_native_accepted = new_policy.accepted.difference(NATIVE_SCHEMES);
    if new_policy.verifier_schemes() != non_native_accepted {
        return Err(InvalidSchemeVerifiers.into());
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        accounts::verification_policy::SchemeVerifier,
        error::Error,
    };
    use solana_program::pubkey::Pubkey;
    use solitaire::SolitaireError;

    const SECP256K1: SchemeSet = SchemeSet::SECP256K1;

    fn mldsa44() -> SchemeSet {
        SchemeSet::single(SchemeId::MLDSA44)
    }

    fn both() -> SchemeSet {
        SECP256K1.union(mldsa44())
    }

    fn policy(
        policy_index: u64,
        accepted: SchemeSet,
        required: SchemeSet,
        governance_required: SchemeSet,
    ) -> VerificationPolicyData {
        VerificationPolicyData {
            bump: 0,
            policy_index,
            accepted,
            required,
            governance_required,
            verifiers: Vec::new(),
        }
    }

    fn record(
        guardian_set_index: u32,
        policy_index: u64,
        verified: SchemeSet,
    ) -> PostedVAASchemesData {
        PostedVAASchemesData {
            bump: 0,
            guardian_set_index,
            policy_index,
            verified_schemes: verified,
        }
    }

    fn error_of(result: Result<impl Sized>) -> u64 {
        match result.err().expect("an error") {
            SolitaireError::Custom(code) => code,
            _ => panic!("not a custom error"),
        }
    }

    #[test]
    fn vaa_policy_needs_one_accepted_and_every_required_scheme() {
        let phase_6 = policy(3, both(), both(), both());
        assert!(check_vaa_satisfies_policy(both(), &phase_6).is_ok());
        assert_eq!(
            error_of(check_vaa_satisfies_policy(SECP256K1, &phase_6)),
            Error::VAADoesNotSatisfyPolicy as u64
        );
        let mldsa44_only = policy(4, mldsa44(), SchemeSet::EMPTY, mldsa44());
        assert_eq!(
            error_of(check_vaa_satisfies_policy(SECP256K1, &mldsa44_only)),
            Error::VAADoesNotSatisfyPolicy as u64
        );
        assert!(check_vaa_satisfies_policy(SECP256K1, &VerificationPolicyData::initial()).is_ok());
    }

    #[test]
    fn governance_policy_adds_governance_required_and_rejects_stale_records() {
        let phase_4 = policy(2, both(), SchemeSet::EMPTY, both());
        assert_eq!(
            error_of(check_governance_vaa_satisfies_policy(None, &phase_4)),
            Error::GovernanceVAADoesNotSatisfyPolicy as u64
        );
        assert!(
            check_governance_vaa_satisfies_policy(Some(&record(1, 2, both())), &phase_4).is_ok()
        );
        assert_eq!(
            error_of(check_governance_vaa_satisfies_policy(
                Some(&record(1, 1, both())),
                &phase_4
            )),
            Error::PostedVAASchemesPolicyIsStale as u64
        );
        assert!(
            check_governance_vaa_satisfies_policy(None, &VerificationPolicyData::initial()).is_ok()
        );
    }

    #[test]
    fn actions_6_and_7_need_a_record_of_the_current_set() {
        assert!(check_signed_by_current_guardian_set(Some(&record(2, 0, SECP256K1)), 2).is_ok());
        assert_eq!(
            error_of(check_signed_by_current_guardian_set(
                Some(&record(1, 0, SECP256K1)),
                2
            )),
            Error::NotSignedByCurrentGuardianSet as u64
        );
        assert_eq!(
            error_of(check_signed_by_current_guardian_set(None, 0)),
            Error::NotSignedByCurrentGuardianSet as u64
        );
    }

    #[test]
    fn record_merges_in_the_same_epoch_and_overwrites_in_a_newer_one() {
        let existing = record(1, 1, SECP256K1);
        let epoch = |guardian_set_index, policy_index| SchemeVerificationEpoch {
            guardian_set_index,
            policy_index,
        };
        assert_eq!(
            schemes_to_record_after_post(true, Some(&existing), epoch(1, 1), mldsa44()).ok(),
            Some(both())
        );
        assert_eq!(
            schemes_to_record_after_post(true, Some(&existing), epoch(2, 1), mldsa44()).ok(),
            Some(mldsa44())
        );
        assert_eq!(
            error_of(schemes_to_record_after_post(
                true,
                Some(&existing),
                epoch(0, 1),
                mldsa44()
            )),
            Error::PostedVAASchemesEpochIsOlder as u64
        );
        assert_eq!(
            schemes_to_record_after_post(false, Some(&existing), epoch(0, 1), mldsa44()).ok(),
            Some(mldsa44())
        );
        assert_eq!(
            schemes_to_record_after_post(true, None, epoch(0, 0), mldsa44()).ok(),
            Some(mldsa44())
        );
    }

    fn new_policy(
        policy_index: u64,
        accepted: SchemeSet,
        required: SchemeSet,
        governance_required: SchemeSet,
        verifier_schemes: &[SchemeId],
    ) -> GovernancePayloadSetVerificationPolicy {
        GovernancePayloadSetVerificationPolicy {
            policy_index,
            accepted,
            required,
            governance_required,
            verifiers: verifier_schemes
                .iter()
                .map(|scheme_id| SchemeVerifier {
                    scheme_id: *scheme_id,
                    program: Pubkey::new_from_array([0xa1; 32]),
                })
                .collect(),
        }
    }

    #[test]
    fn new_policy_validation_follows_governance_sol() {
        let mldsa44_verifier = [SchemeId::MLDSA44];
        let scheme_3 = SchemeId::new(3).unwrap();
        let cases = [
            (
                new_policy(1, both(), SchemeSet::EMPTY, SECP256K1, &mldsa44_verifier),
                Error::PolicyIndexNotIncreasing,
            ),
            (
                new_policy(2, SchemeSet::EMPTY, SchemeSet::EMPTY, SchemeSet::EMPTY, &[]),
                Error::AcceptedSchemesEmpty,
            ),
            (
                new_policy(2, SECP256K1, mldsa44(), SchemeSet::EMPTY, &[]),
                Error::RequiredSchemesNotAccepted,
            ),
            (
                new_policy(2, SECP256K1, SchemeSet::EMPTY, mldsa44(), &[]),
                Error::GovernanceRequiredSchemesNotAccepted,
            ),
            (
                new_policy(
                    2,
                    both().with(scheme_3),
                    SchemeSet::EMPTY,
                    SECP256K1,
                    &[SchemeId::MLDSA44, scheme_3],
                ),
                Error::AcceptedSchemeHasNoKeys,
            ),
            (
                new_policy(2, both(), SchemeSet::EMPTY, SECP256K1, &[]),
                Error::InvalidSchemeVerifiers,
            ),
            (
                new_policy(
                    2,
                    both(),
                    SchemeSet::EMPTY,
                    SECP256K1,
                    &[SchemeId::SECP256K1, SchemeId::MLDSA44],
                ),
                Error::InvalidSchemeVerifiers,
            ),
            (
                new_policy(2, SECP256K1, SchemeSet::EMPTY, SECP256K1, &mldsa44_verifier),
                Error::InvalidSchemeVerifiers,
            ),
        ];
        for (candidate, expected) in cases {
            assert_eq!(
                error_of(check_new_policy_is_valid(&candidate, 1, both())),
                expected as u64,
                "policy index {}",
                candidate.policy_index
            );
        }
        assert!(check_new_policy_is_valid(
            &new_policy(5, both(), SchemeSet::EMPTY, SECP256K1, &mldsa44_verifier),
            1,
            both()
        )
        .is_ok());
        assert!(check_new_policy_is_valid(
            &new_policy(2, mldsa44(), mldsa44(), mldsa44(), &mldsa44_verifier),
            1,
            mldsa44()
        )
        .is_ok());
    }

    #[test]
    fn action_2_is_refused_once_a_scheme_other_than_secp256k1_is_accepted() {
        assert!(check_policy_accepts_only_secp256k1(&VerificationPolicyData::initial()).is_ok());
        assert_eq!(
            error_of(check_policy_accepts_only_secp256k1(&policy(
                1,
                both(),
                SchemeSet::EMPTY,
                SECP256K1
            ))),
            Error::UseGuardianSetUpgradeV2 as u64
        );
    }

    #[test]
    fn missing_guardian_set_schemes_reads_as_secp256k1_with_the_legacy_key_count() {
        let guardian_set = GuardianSetData {
            index: 0,
            keys: vec![[1; 20]; 7],
            creation_time: 0,
            expiration_time: 0,
        };
        let summary = GuardianSetSchemeSummary::of_guardian_set(None, &guardian_set)
            .ok()
            .unwrap();
        assert_eq!(summary.schemes, SECP256K1);
        assert_eq!(summary.guardian_count.get(), 7);
        let no_keys = GuardianSetData {
            keys: Vec::new(),
            ..guardian_set
        };
        assert_eq!(
            error_of(GuardianSetSchemeSummary::of_guardian_set(None, &no_keys)),
            Error::GuardianCountMismatch as u64
        );
    }
}

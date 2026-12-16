//! `submit_observations`: NTT quorum tracker over
//! [`accountant_operational_core::support::quorum`].
//!
//! A pending PDA ([`global_accountant_definitions::PendingObservationsKey`]) accumulates
//! guardian signatures. The quorum-completing observation marks NoReplay, emits the commit
//! log, applies balances keyed on the sender's hub, and closes the pending PDA. Another
//! guardian set, content digest or source transaction id uses its own sibling PDA;
//! `close_pending` reclaims the losers.

use anchor_lang::prelude::*;
use anchor_lang::solana_program::program_error::ProgramError;

use accountant_operational_core::accounts::chain_registration;
use accountant_operational_core::cpi::noreplay;
use accountant_operational_core::support::quorum::{self, ParsedObservation};
use accountant_operational_core::support::{commit_log, pda};
use accountant_operational_core::{transfer, ProgramResult};

use crate::definitions::{
    normalize_trimmed_amount, GlobalAccountantError, NoReplayNamespace,
    NttSubmitObservationsIxData, PendingObservationsLayout, TransceiverHubKey,
    TransceiverHubLayout, NTT_SUBMIT_OBSERVATION_PREFIX,
};
use crate::err;
use crate::instructions::ntt_transfer;

/// `data`: [`NttSubmitObservationsIxData`], 252 bytes fixed.
pub fn process(program_id: &Pubkey, accounts: &[AccountInfo], data: &[u8]) -> ProgramResult {
    let ix = NttSubmitObservationsIxData::from_bytes(data).map_err(err)?;
    let tx_id = ix.tx_id().map_err(err)?;
    let fields = ix.fields_and_digest();

    let digests = quorum::observation_digests(NTT_SUBMIT_OBSERVATION_PREFIX, tx_id, &fields);

    let parsed = ParsedObservation {
        content_digest: digests.content,
        tx_id,
        chain: ix.chain(),
        emitter: ix.emitter,
        sequence: ix.sequence(),
        guardian_set_index: ix.guardian_set_index(),
        guardian_index: ix.guardian_index,
        signature: ix.signature,
    };

    // Accounts:
    //   0. `[WRITE, SIGNER]` submitter (rent payer)
    //   1. `[WRITE]`         pending PDA
    //   2. `[]`              Core Bridge `GuardianSet` PDA
    //   3. `[WRITE]`         NoReplay bitmap PDA
    //   4. `[]`              system program
    //   5. `[]`              NoReplay program
    //   6. `[]`              NoReplay authority PDA
    //   7. `[WRITE]`         source-chain balance PDA for the hub token
    //   8. `[WRITE]`         recipient-chain balance PDA for the hub token
    //   9. `[WRITE]`         rent recipient; must equal the recorded payer
    //  10. `[]`              relayer `ChainRegistration` PDA for the emitter chain
    //  11. `[]`              `TransceiverHub` PDA at `(chain, sender)`
    //  12. `[]`              `TransceiverPeer` PDA at `(chain, sender, recipient_chain)`
    //  13. `[]`              `TransceiverPeer` PDA at `(recipient_chain, source_peer, chain)`
    //  14. `[]`              instructions sysvar
    let [submitter, pending_pda, guardian_set, noreplay_bucket, system_program_acc, _noreplay_program, noreplay_authority, source_balance, dest_balance, rent_recipient, relayer_registration_pda, hub_pda, peer_src_pda, peer_dst_pda, instructions_sysvar] =
        accounts
    else {
        return Err(ProgramError::NotEnoughAccountKeys);
    };
    quorum::require_first_top_level_instruction(instructions_sysvar)?;
    if !submitter.is_signer {
        return Err(ProgramError::MissingRequiredSignature);
    }

    noreplay::reject_if_marked(
        noreplay_bucket,
        program_id,
        parsed.chain,
        &parsed.emitter,
        parsed.sequence,
    )?;

    // SECURITY: `sender` differs from `emitter` only for a registered Standard Relayer, as in
    // `submit_vaas`. Any other combination is a malformed or forged observation.
    let relayed = chain_registration::is_registered_emitter(
        program_id,
        relayer_registration_pda,
        parsed.chain,
        &parsed.emitter,
    )?;
    if relayed != (ix.sender != parsed.emitter) {
        return Err(err(if relayed {
            GlobalAccountantError::InvalidInstructionData
        } else {
            GlobalAccountantError::UnregisteredEmitter
        }));
    }

    // SECURITY: the hub gate and the peer gate run before signature recovery, ahead of the
    // pending write, as in wormchain's `handle_observation`. Only a routable message reaches
    // the pending PDA. Every observation passes these gates, so the commit below only moves
    // balances.
    let sender_key = TransceiverHubKey::new(parsed.chain, ix.sender);
    pda::check(program_id, hub_pda, &sender_key)?;
    let hub = pda::read_if_initialised::<TransceiverHubLayout>(program_id, hub_pda)?
        .ok_or_else(|| err(GlobalAccountantError::MissingTransceiverHub))?
        .hub();
    ntt_transfer::check_route(
        program_id,
        peer_src_pda,
        peer_dst_pda,
        parsed.chain,
        ix.sender,
        ix.recipient_chain(),
    )?;

    // Quorum derives from the live set size; governance can resize the set.
    let num_guardians = quorum::verify_signature(
        guardian_set,
        parsed.guardian_set_index,
        parsed.guardian_index,
        &digests.signing,
        &parsed.signature,
    )?;
    let quorum_threshold = PendingObservationsLayout::quorum_for(num_guardians);

    let action = quorum::decide_pending_action(program_id, pending_pda, &parsed)?;
    let (layout, quorum_reached) = quorum::apply_action_and_accumulate(
        program_id,
        submitter,
        pending_pda,
        &parsed,
        action,
        quorum_threshold,
    )?;
    if !quorum_reached {
        return Ok(());
    }

    // Commit: NoReplay mark, commit log, balances, pending close. Any error rolls back all.
    noreplay::mark_used(
        submitter,
        noreplay_bucket,
        noreplay_authority,
        system_program_acc,
        program_id,
        &NoReplayNamespace::new(parsed.chain, parsed.emitter),
        parsed.sequence,
    )?;

    commit_log::emit(
        parsed.chain,
        &parsed.emitter,
        parsed.sequence,
        &parsed.content_digest,
        parsed.guardian_set_index,
    );

    let amount = normalize_trimmed_amount(ix.trimmed_decimals, ix.trimmed_amount())
        .ok_or_else(|| err(GlobalAccountantError::InvalidInstructionData))?;
    transfer::apply_transfer(
        program_id,
        submitter,
        source_balance,
        dest_balance,
        parsed.chain,
        ix.recipient_chain(),
        hub.chain(),
        &hub.address,
        amount,
    )?;

    quorum::close_pending_pda(pending_pda, rent_recipient, &layout.payer)
}

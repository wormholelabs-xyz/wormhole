// Submission worker for the svm/accountant programs. It signs each pending observation
// with the guardian key. It builds one submit_observations transaction per observation.
// The configured Solana keypair pays the fee. The worker sends each transaction and
// confirms it. One worker runs for each program family.

package accountant

import (
	"context"
	"errors"
	"fmt"
	"math"
	"time"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/solacctconn"
	ethCommon "github.com/ethereum/go-ethereum/common"
	"github.com/gagliardetto/solana-go"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"go.uber.org/zap"
)

const (
	// Twice MAX_QUORUM_BRANCH_CU, mollusk submit_observations.rs. The NTT quorum-closing path
	// is 71,026 CU (ntt-global-accountant benches/compute_units.md), so one limit covers both.
	solanaSubmitComputeUnitLimit = 150_000

	// The accountant and NoReplay program data at the 10 MiB runtime maximum each, plus 1 MiB
	// for the other accounts, so it holds after any upgrade. The cost model charges the
	// requested limit. An unset v1 field means 0 bytes.
	solanaProgramDataMaxBytes               = 10 * 1024 * 1024
	solanaSubmitLoadedAccountsDataSizeLimit = 2*solanaProgramDataMaxBytes + 1024*1024

	// Round two covers the recorded-payer race and a stale blockhash. A preflight
	// PayerMismatch carries the recorded payer, which round two uses directly.
	maxSolanaSubmitRounds = 2

	// Status polls before the audit takes over a round.
	maxSolanaConfirmPolls = 300

	// submit_observations.rs of each program.
	sharedSubmitAccountCount          = 11
	submitObservationsAccountCount    = 12
	nttSubmitObservationsAccountCount = 15
)

// solanaTxDisposition is what the worker does with one transaction result.
type solanaTxDisposition uint8

const (
	solanaTxFailed solanaTxDisposition = iota
	solanaTxAlreadyDone
	solanaTxAlreadyAccounted
	solanaTxRetryNextRound
	solanaTxFeePayerCannotPay
	solanaTxInsufficientBalance
)

// solanaGuardianIdentity is the guardian set and index one batch submits under.
type solanaGuardianIdentity struct {
	guardianSetIndex uint32
	guardianIndex    uint8
	guardianSetPDA   solana.PublicKey // Core Bridge GuardianSet at guardianSetIndex
}

// solanaNttRoute is the NTT routing accounts of one observation, slots 11 to 13.
type solanaNttRoute struct {
	hubPDA     solana.PublicKey
	peerSrcPDA solana.PublicKey
	// Derived from the peer that peerSrcPDA names. resolveSolanaNttRoutes sets it with the
	// hub balances.
	peerDstPDA solana.PublicKey
	resolved   bool
}

// solanaSubmission is one observation in flight.
type solanaSubmission struct {
	msgId  string
	msg    *common.MessagePublication
	record solanaObservationRecord
	txID   solanaTxID

	pendingPDA     solana.PublicKey
	noreplayBucket solana.PublicKey
	sourceBalance  solana.PublicKey
	destBalance    solana.PublicKey
	// Token Bridge ChainRegistration for WTT, relayer ChainRegistration for NTT.
	chainRegistrationPDA solana.PublicKey
	// Set for the NTT family only.
	nttRoute *solanaNttRoute

	// The payer recorded in the pending PDA, or the fee payer when the PDA is absent. The
	// program checks it on the quorum-closing call.
	rentRecipient solana.PublicKey
	// The recorded payer from the ACCPAYR entry of a PayerMismatch preflight. The next round
	// uses it in place of a pending PDA read, then clears it.
	loggedPayer *solana.PublicKey

	// Set on the first build and reused by the retry round.
	guardianSignature []byte

	txSignature          solana.Signature
	lastValidBlockHeight uint64
}

// solanaBaseWorker is the entry point for the Token Bridge Solana submission worker.
func (acct *Accountant) solanaBaseWorker(ctx context.Context) error {
	if acct.solana == nil {
		return errors.New("acctsolworker: the solana backend is not configured")
	}
	return acct.solanaWorker(ctx, acct.solana)
}

// solanaNttWorker is the entry point for the NTT Solana submission worker.
func (acct *Accountant) solanaNttWorker(ctx context.Context) error {
	if acct.solanaNtt == nil {
		return errors.New("acctsolnttworker: the solana NTT backend is not configured")
	}
	return acct.solanaWorker(ctx, acct.solanaNtt)
}

// isNilSolanaRecord reports whether r is nil or a typed nil pointer.
func isNilSolanaRecord(r solanaObservationRecord) bool {
	switch v := r.(type) {
	case nil:
		return true
	case *solanaObservationFields:
		return v == nil
	case *solanaNttObservationFields:
		return v == nil
	}
	return false
}

// solanaWorker drains the backend's submission channel until the context ends.
func (acct *Accountant) solanaWorker(ctx context.Context, b *solanaBackend) error {
	for {
		select {
		case <-ctx.Done():
			return nil
		default:
			if err := acct.handleSolanaBatch(ctx, b); err != nil && ctx.Err() == nil {
				return err
			}
		}
	}
}

// solanaObservationSigningDigest is keccak256(prefix ‖ tx_id ‖ fields), matching
// operational-core hash.rs observation_signing_digest.
func solanaObservationSigningDigest(prefix []byte, txID solanaTxID, record solanaObservationRecord) (ethCommon.Hash, error) {
	if !txID.valid() {
		return ethCommon.Hash{}, errors.New("observation signing digest: no tx id")
	}
	if isNilSolanaRecord(record) {
		return ethCommon.Hash{}, errors.New("observation signing digest: no observation fields")
	}
	packed, err := record.pack()
	if err != nil {
		return ethCommon.Hash{}, fmt.Errorf("observation signing digest: %w", err)
	}
	return vaa.MessageSigningDigest(prefix, append(txID.Bytes(), packed...))
}

// encodeSubmitObservationsIxData is the inverse of parseSubmitObservationsIxData and
// parseNttSubmitObservationsIxData. Both layouts share every byte before the fields.
//
// SECURITY: preconditions are a submitSignatureLen signature, a constructed tx id and a
// non-nil record.
func encodeSubmitObservationsIxData(guardianSetIndex uint32, guardianIndex uint8, signature []byte, txID solanaTxID, record solanaObservationRecord) ([]byte, error) {
	if len(signature) != submitSignatureLen {
		return nil, fmt.Errorf("submit_observations instruction data: signature is %d bytes, want %d", len(signature), submitSignatureLen)
	}
	if !txID.valid() {
		return nil, errors.New("submit_observations instruction data: no tx id")
	}
	if isNilSolanaRecord(record) {
		return nil, errors.New("submit_observations instruction data: no observation fields")
	}
	return record.submitInstructionData(solanaSubmitHead{
		guardianSetIndex: guardianSetIndex,
		guardianIndex:    guardianIndex,
		signature:        [submitSignatureLen]byte(signature),
		txID:             txID,
	})
}

// deriveSolanaSubmission resolves every account one observation touches. An NTT
// observation leaves its balances and slot 13 to resolveSolanaNttRoutes.
func (b *solanaBackend) deriveSolanaSubmission(guardianSetIndex uint32, msg *common.MessagePublication, record solanaObservationRecord) (*solanaSubmission, error) {
	if isNilSolanaRecord(record) {
		return nil, errors.New("solana submission: no observation fields")
	}
	// SECURITY: the cached content digest seeds the pending PDA. A stale digest derives the
	// address of a different observation.
	contentDigest := record.committedDigest()
	digest, err := record.computeContentDigest()
	if err != nil {
		return nil, fmt.Errorf("solana submission: %w", err)
	}
	if contentDigest != digest {
		return nil, errors.New("solana submission: the content digest does not match the fields")
	}
	chain, emitter, sequence := record.identity()

	// The program accepts only a 32-byte or 64-byte tx id.
	txID, err := newSolanaTxID(msg.TxID)
	if err != nil {
		return nil, fmt.Errorf("solana submission: %w", err)
	}

	sub := &solanaSubmission{
		msgId:  msg.MessageIDString(),
		msg:    msg,
		record: record,
		txID:   txID,
	}

	if sub.pendingPDA, err = derivePendingObservationsPDA(b.program, chain, emitter, sequence, guardianSetIndex, contentDigest, txID); err != nil {
		return nil, err
	}
	if sub.noreplayBucket, err = deriveNoreplayBucketPDA(b.noreplay, b.authority, chain, emitter, sequence); err != nil {
		return nil, err
	}
	if sub.chainRegistrationPDA, err = deriveChainRegistrationPDA(b.program, chain); err != nil {
		return nil, err
	}

	switch fields := record.(type) {
	case *solanaObservationFields:
		if b.family != solanaFamilyWTT {
			return nil, fmt.Errorf("solana submission: a WTT record on the %s backend", b.family)
		}
		return b.deriveWTTBalances(sub, fields)
	case *solanaNttObservationFields:
		if b.family != solanaFamilyNTT {
			return nil, fmt.Errorf("solana submission: an NTT record on the %s backend", b.family)
		}
		route := &solanaNttRoute{}
		if route.hubPDA, err = deriveTransceiverHubPDA(b.program, fields.Chain, fields.Sender); err != nil {
			return nil, err
		}
		if route.peerSrcPDA, err = deriveTransceiverPeerPDA(b.program, fields.Chain, fields.Sender, fields.RecipientChain); err != nil {
			return nil, err
		}
		sub.nttRoute = route
		return sub, nil
	}
	return nil, fmt.Errorf("solana submission: unknown observation record %T", record)
}

// deriveWTTBalances sets the Token Bridge balance slots of sub.
func (b *solanaBackend) deriveWTTBalances(sub *solanaSubmission, fields *solanaObservationFields) (*solanaSubmission, error) {
	var err error
	// The program reads the balance slots only for a transfer. For other actions, the
	// on-chain tests fill them with the authority PDA.
	if !vaa.IsTransfer([]byte{fields.Action}) {
		sub.sourceBalance = b.authority
		sub.destBalance = b.authority
		return sub, nil
	}

	if sub.sourceBalance, err = deriveBalanceAccountPDA(b.program, fields.Chain, fields.TokenChain, fields.TokenAddress); err != nil {
		return nil, err
	}
	if sub.destBalance, err = deriveBalanceAccountPDA(b.program, fields.RecipientChain, fields.TokenChain, fields.TokenAddress); err != nil {
		return nil, err
	}
	return sub, nil
}

// readBatch reads up to submitObservationBatchSize messages within batchTimeout and drops
// those no longer pending.
func (acct *Accountant) readBatch(ctx context.Context, subChan chan *common.MessagePublication, tag string, backend accountantBackend) ([]*common.MessagePublication, error) {
	readCtx, cancel := context.WithTimeout(ctx, batchTimeout)
	defer cancel()

	msgs, err := common.ReadFromChannelWithTimeout[*common.MessagePublication](readCtx, subChan, acct.submitObservationBatchSize)
	if err != nil && !errors.Is(err, context.DeadlineExceeded) {
		return nil, fmt.Errorf("failed to read messages from channel for %s: %w", tag, err)
	}
	if len(msgs) == 0 {
		return nil, nil
	}
	return acct.removeCompleted(msgs, backend), nil
}

var errGuardianSetNotLoaded = errors.New("failed to get the guardian set")

// guardianIndex returns the live guardian set and this guardian's index in it. Callers
// bound the index for their encoding.
func (acct *Accountant) guardianIndex() (*common.GuardianSet, int, error) {
	gs := acct.gst.Get()
	if gs == nil {
		return nil, 0, errGuardianSetNotLoaded
	}
	index, found := gs.KeyIndex(acct.guardianAddr)
	if !found {
		return nil, 0, errors.New("this guardian is not in the current guardian set")
	}
	if index < 0 {
		return nil, 0, fmt.Errorf("negative guardian index %d", index)
	}
	return gs, index, nil
}

// handleSolanaBatch reads one batch from the backend channel and submits each observation
// as its own transaction.
func (acct *Accountant) handleSolanaBatch(ctx context.Context, b *solanaBackend) error {
	msgs, err := acct.readBatch(ctx, b.subChan, b.tag, b.backend)
	if err != nil {
		return err
	}
	if len(msgs) == 0 {
		return nil
	}

	// Every exit below leaves the batch retryable by the audit.
	defer acct.clearSubmitPendingFlags(msgs, b.backend)

	// confirmSolanaSubmissions reads the status of every transaction of the batch in one call.
	if len(msgs) > solacctconn.MaxStatusesPerCall {
		b.metrics.submitFailures.Add(float64(len(msgs) - solacctconn.MaxStatusesPerCall))
		acct.logger.Warn("the solana batch is past the status read limit, the audit will retry the rest",
			zap.String("backend", b.tag),
			zap.Int("numMsgs", len(msgs)),
			zap.Int("limit", solacctconn.MaxStatusesPerCall),
		)
		msgs = msgs[:solacctconn.MaxStatusesPerCall]
	}

	gs, index, err := acct.guardianIndex()
	if err != nil {
		acct.failSolanaBatch(b, msgs, err)
		return nil
	}
	// SECURITY: the index is inside the 128-bit signature bitmap.
	if index >= pendingObservationsMaxGuardians {
		acct.failSolanaBatch(b, msgs, fmt.Errorf("guardian index %d is outside the %d-bit bitmap", index, pendingObservationsMaxGuardians))
		return nil
	}
	guardianSetPDA, err := deriveGuardianSetPDA(b.coreBridge, gs.Index)
	if err != nil {
		acct.failSolanaBatch(b, msgs, err)
		return nil
	}
	guardian := solanaGuardianIdentity{
		guardianSetIndex: gs.Index,
		guardianIndex:    uint8(index), // #nosec G115 -- bounded above
		guardianSetPDA:   guardianSetPDA,
	}

	work := acct.deriveSolanaSubmissions(b, msgs, gs.Index)
	if b.family == solanaFamilyNTT {
		work = acct.resolveSolanaNttRoutes(ctx, b, work)
	}
	for round := 0; round < maxSolanaSubmitRounds && len(work) != 0; round++ {
		work = acct.submitSolanaRound(ctx, b, guardian, work)
	}

	for _, sub := range work {
		b.metrics.submitFailures.Inc()
		acct.logger.Error("gave up submitting an observation to the solana accountant, the audit will retry", zap.String("backend", b.tag), zap.String("msgId", sub.msgId))
	}
	return nil
}

// failSolanaBatch counts and logs a failure that stops the whole batch.
func (acct *Accountant) failSolanaBatch(b *solanaBackend, msgs []*common.MessagePublication, err error) {
	b.metrics.submitFailures.Add(float64(len(msgs)))
	acct.logger.Error("failed to submit a batch to the solana accountant, the audit will retry", zap.String("backend", b.tag), zap.Int("numMsgs", len(msgs)), zap.Error(err))
}

// deriveSolanaSubmissions resolves each message to its accounts, dropping transfers the
// watcher already released. It grabs the pending transfer lock.
func (acct *Accountant) deriveSolanaSubmissions(b *solanaBackend, msgs []*common.MessagePublication, guardianSetIndex uint32) []*solanaSubmission {
	type pendingObservation struct {
		msg    *common.MessagePublication
		record solanaObservationRecord
	}

	pending := make([]pendingObservation, 0, len(msgs))
	acct.pendingTransfersLock.Lock()
	for _, msg := range msgs {
		pe, exists := acct.pendingTransfers[msg.MessageIDString()]
		if !exists || pe.backendSettled(b.backend) {
			acct.logger.Debug("skipping a solana observation, the transfer is no longer pending on this backend", zap.String("backend", b.tag), zap.String("msgId", msg.MessageIDString()))
			continue
		}
		record := pe.solanaRecord(b.family)
		if record == nil {
			b.metrics.submitFailures.Inc()
			acct.logger.Error("skipping a solana observation, the transfer has no record for this program", zap.String("backend", b.tag), zap.String("msgId", msg.MessageIDString()), zap.Bool("isNTT", pe.isNTT))
			continue
		}
		pending = append(pending, pendingObservation{msg: msg, record: record})
	}
	acct.pendingTransfersLock.Unlock()

	out := make([]*solanaSubmission, 0, len(pending))
	for _, obs := range pending {
		sub, err := b.deriveSolanaSubmission(guardianSetIndex, obs.msg, obs.record)
		if err != nil {
			b.metrics.submitFailures.Inc()
			acct.logger.Error("failed to derive the accounts for a solana observation", zap.String("backend", b.tag), zap.String("msgId", obs.msg.MessageIDString()), zap.Error(err))
			continue
		}
		out = append(out, sub)
	}
	return out
}

// submitSolanaRound sends and confirms one transaction per observation. It returns the
// observations that can still land after a fresh read. These are the recorded-payer race
// and a stale blockhash.
func (acct *Accountant) submitSolanaRound(ctx context.Context, b *solanaBackend, guardian solanaGuardianIdentity, work []*solanaSubmission) []*solanaSubmission {
	ready := acct.resolveSolanaRentRecipients(ctx, b, guardian.guardianIndex, work)
	if len(ready) == 0 {
		return nil
	}

	blockhash, err := b.conn.GetLatestBlockhash(ctx)
	if err != nil {
		b.metrics.submitFailures.Add(float64(len(ready)))
		acct.logger.Error("failed to read a solana blockhash", zap.String("backend", b.tag), zap.Int("numMsgs", len(ready)), zap.Error(err))
		return nil
	}

	sent := make([]*solanaSubmission, 0, len(ready))
	retry := make([]*solanaSubmission, 0, len(ready))
	for _, sub := range ready {
		tx, err := acct.buildSolanaSubmitTx(ctx, b, guardian, sub, blockhash.Hash)
		if err != nil {
			b.metrics.submitFailures.Inc()
			acct.logger.Error("failed to build a solana observation transaction", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Error(err))
			continue
		}

		sig, err := b.conn.SendTransaction(ctx, tx)
		if err != nil {
			if acct.handleSolanaTxError(b, sub, err, "send") == solanaTxRetryNextRound {
				acct.recordSolanaLoggedPayer(b, sub, err)
				retry = append(retry, sub)
			}
			continue
		}

		sub.txSignature = sig
		sub.lastValidBlockHeight = blockhash.LastValidBlockHeight
		sent = append(sent, sub)
	}

	return append(retry, acct.confirmSolanaSubmissions(ctx, b, sent)...)
}

// recordSolanaLoggedPayer keeps the recorded payer from the ACCPAYR entry of a preflight
// PayerMismatch. A parse failure leaves the next round to read the pending PDA.
func (acct *Accountant) recordSolanaLoggedPayer(b *solanaBackend, sub *solanaSubmission, err error) {
	var txErr *solacctconn.TxError
	if !errors.As(err, &txErr) || !txErr.HasCustomCode || txErr.CustomCode != solanaErrPayerMismatch || txErr.Logs == nil {
		return
	}
	payer, parseErr := parseSolanaPayerLog(txErr.Logs, b.program, sub.pendingPDA)
	if parseErr != nil {
		acct.logger.Warn("failed to read the recorded payer from a solana preflight, the next round reads the pending account", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Error(parseErr))
		return
	}
	sub.loggedPayer = &payer
}

// resolveSolanaRentRecipients reads each pending PDA and returns the observations still
// worth sending. If the PDA is absent, the fee payer is the rent recipient. If the PDA is
// present, it records its own payer. If this guardian's bit is set, the work is done.
// An observation with a logged payer takes it directly and joins the result unread.
//
// The read uses confirmed commitment, the same as preflight. Thus a PDA that another
// guardian created in the previous round is visible before it finalizes.
func (acct *Accountant) resolveSolanaRentRecipients(ctx context.Context, b *solanaBackend, guardianIndex uint8, work []*solanaSubmission) []*solanaSubmission {
	if len(work) == 0 {
		return nil
	}

	ready := make([]*solanaSubmission, 0, len(work))
	unread := make([]*solanaSubmission, 0, len(work))
	for _, sub := range work {
		// SECURITY: the PayerMismatch rolled back this guardian's bit, so the signed check
		// below cannot apply. A parallel quorum gives AlreadyAccounted, a done result.
		if sub.loggedPayer != nil {
			sub.rentRecipient = *sub.loggedPayer
			sub.loggedPayer = nil
			ready = append(ready, sub)
			continue
		}
		unread = append(unread, sub)
	}
	if len(unread) == 0 {
		return ready
	}

	addrs := make([]solana.PublicKey, len(unread))
	for idx, sub := range unread {
		addrs[idx] = sub.pendingPDA
	}

	accounts, err := b.conn.GetOwnedAccounts(ctx, addrs, b.program, solacctconn.CommitmentConfirmed)
	if err != nil {
		b.metrics.submitFailures.Add(float64(len(unread)))
		acct.logger.Error("failed to read the solana pending accounts", zap.String("backend", b.tag), zap.Int("numMsgs", len(unread)), zap.Error(err))
		return ready
	}
	if len(accounts) != len(unread) {
		b.metrics.submitFailures.Add(float64(len(unread)))
		acct.logger.Error("the solana pending account read returned the wrong number of results", zap.String("backend", b.tag), zap.Int("want", len(unread)), zap.Int("got", len(accounts)))
		return ready
	}

	feePayer := b.feePayer.PublicKey()
	for idx, sub := range unread {
		account := accounts[idx]
		switch account.State {
		case solacctconn.AccountAbsent:
			sub.rentRecipient = feePayer
			ready = append(ready, sub)
			continue
		case solacctconn.AccountUninitialised:
			// SECURITY: create_pending_pda records the submitter as payer over a prefund.
			acct.logger.Warn("a solana pending account is prefunded, creating it", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Stringer("pendingPda", sub.pendingPDA))
			sub.rentRecipient = feePayer
			ready = append(ready, sub)
			continue
		case solacctconn.AccountInitialised:
		default:
			b.metrics.submitFailures.Inc()
			acct.logger.Error("a solana pending account read returned an unknown state", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Uint8("state", uint8(account.State)))
			continue
		}

		obs, signed, err := checkPendingObservationsAccount(account.Data, sub.record.committedDigest(), sub.txID, guardianIndex)
		if err != nil {
			b.metrics.submitFailures.Inc()
			acct.logger.Error("failed to check a solana pending account", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Stringer("pendingPda", sub.pendingPDA), zap.Error(err))
			continue
		}
		if signed {
			acct.logger.Debug("the solana accountant already holds this guardian's observation", zap.String("backend", b.tag), zap.String("msgId", sub.msgId))
			continue
		}

		sub.rentRecipient = obs.Payer
		ready = append(ready, sub)
	}
	return ready
}

// buildSolanaSubmitTx builds the legacy transaction that carries the observation. It signs
// the observation on first use. The runtime requires the compute budget instructions first.
func (acct *Accountant) buildSolanaSubmitTx(ctx context.Context, b *solanaBackend, guardian solanaGuardianIdentity, sub *solanaSubmission, blockhash solana.Hash) (*solana.Transaction, error) {
	if sub.guardianSignature == nil {
		digest, err := solanaObservationSigningDigest(b.prefix, sub.txID, sub.record)
		if err != nil {
			return nil, err
		}
		signature, err := acct.guardianSigner.Sign(ctx, digest.Bytes())
		if err != nil {
			return nil, fmt.Errorf("failed to sign the observation: %w", err)
		}
		sub.guardianSignature = signature
	}
	data, err := encodeSubmitObservationsIxData(guardian.guardianSetIndex, guardian.guardianIndex, sub.guardianSignature, sub.txID, sub.record)
	if err != nil {
		return nil, err
	}
	accounts, err := b.submitAccountMetas(guardian, sub)
	if err != nil {
		return nil, err
	}
	feePayer := b.feePayer.PublicKey()

	// SECURITY: the program requires instruction index 0, so the accountant instruction is
	// the only one. A v1 config field left unset means 0, so every limit is set.
	config := solana.TransactionConfig{}.
		WithComputeUnitLimit(solanaSubmitComputeUnitLimit).
		WithLoadedAccountsDataSizeLimit(solanaSubmitLoadedAccountsDataSizeLimit).
		WithPriorityFee(b.priorityFee)
	tx, err := solana.NewTransaction(
		[]solana.Instruction{solana.NewInstruction(b.program, accounts, data)},
		blockhash,
		solana.TransactionPayer(feePayer),
		solana.TransactionV1Config(config),
	)
	if err != nil {
		return nil, fmt.Errorf("failed to build the transaction: %w", err)
	}
	if version := tx.Message.GetVersion(); version != solana.MessageVersionV1 {
		return nil, fmt.Errorf("built a transaction of message version %d, want v1", version)
	}
	if len(tx.Message.Instructions) != 1 {
		return nil, fmt.Errorf("built a transaction with %d instructions, want 1", len(tx.Message.Instructions))
	}
	if _, err := tx.Sign(func(key solana.PublicKey) *solana.PrivateKey {
		if key.Equals(feePayer) {
			return &b.feePayer
		}
		return nil
	}); err != nil {
		return nil, fmt.Errorf("failed to sign the transaction: %w", err)
	}
	wire, err := tx.MarshalBinary()
	if err != nil {
		return nil, fmt.Errorf("failed to serialize the transaction: %w", err)
	}
	if len(wire) > solana.MaxTransactionSizeV1 {
		return nil, fmt.Errorf("transaction is %d bytes, over the v1 limit of %d", len(wire), solana.MaxTransactionSizeV1)
	}
	return tx, nil
}

// submitAccountMetas lists the submit_observations accounts of sub. Order and writability
// match the account list in each program's submit_observations.rs. Slots 0 to 10 are shared,
// and the instructions sysvar is last.
func (b *solanaBackend) submitAccountMetas(guardian solanaGuardianIdentity, sub *solanaSubmission) ([]*solana.AccountMeta, error) {
	feePayer := b.feePayer.PublicKey()
	shared := [sharedSubmitAccountCount]*solana.AccountMeta{
		solana.NewAccountMeta(feePayer, true, true),
		solana.NewAccountMeta(sub.pendingPDA, true, false),
		solana.NewAccountMeta(guardian.guardianSetPDA, false, false),
		solana.NewAccountMeta(sub.noreplayBucket, true, false),
		solana.NewAccountMeta(solana.SystemProgramID, false, false),
		solana.NewAccountMeta(b.noreplay, false, false),
		solana.NewAccountMeta(b.authority, false, false),
		solana.NewAccountMeta(sub.sourceBalance, true, false),
		solana.NewAccountMeta(sub.destBalance, true, false),
		solana.NewAccountMeta(sub.rentRecipient, true, false),
		solana.NewAccountMeta(sub.chainRegistrationPDA, false, false),
	}

	switch b.family {
	case solanaFamilyWTT:
		if sub.nttRoute != nil {
			return nil, errors.New("solana submission: an NTT route on a WTT observation")
		}
		var metas [submitObservationsAccountCount]*solana.AccountMeta
		copy(metas[:], shared[:])
		metas[11] = solana.NewAccountMeta(solana.SysVarInstructionsPubkey, false, false)
		return metas[:], nil
	case solanaFamilyNTT:
		// SECURITY: an unresolved route has zero balance and slot 13 keys.
		if sub.nttRoute == nil || !sub.nttRoute.resolved {
			return nil, errors.New("solana submission: the NTT route is unresolved")
		}
		var metas [nttSubmitObservationsAccountCount]*solana.AccountMeta
		copy(metas[:], shared[:])
		metas[11] = solana.NewAccountMeta(sub.nttRoute.hubPDA, false, false)
		metas[12] = solana.NewAccountMeta(sub.nttRoute.peerSrcPDA, false, false)
		metas[13] = solana.NewAccountMeta(sub.nttRoute.peerDstPDA, false, false)
		metas[14] = solana.NewAccountMeta(solana.SysVarInstructionsPubkey, false, false)
		return metas[:], nil
	}
	return nil, fmt.Errorf("solana submission: unknown program family %s", b.family)
}

// confirmSolanaSubmissions polls signature statuses until every transaction resolves, the
// blockhash of the oldest expires, or the poll budget runs out. It returns the submissions
// to retry next round.
func (acct *Accountant) confirmSolanaSubmissions(ctx context.Context, b *solanaBackend, sent []*solanaSubmission) []*solanaSubmission {
	if len(sent) == 0 {
		return nil
	}

	outstanding := make(map[solana.Signature]*solanaSubmission, len(sent))
	minLastValidBlockHeight := uint64(math.MaxUint64)
	for _, sub := range sent {
		outstanding[sub.txSignature] = sub
		if sub.lastValidBlockHeight < minLastValidBlockHeight {
			minLastValidBlockHeight = sub.lastValidBlockHeight
		}
	}

	retry := make([]*solanaSubmission, 0, len(sent))
	for poll := 0; poll < maxSolanaConfirmPolls && len(outstanding) != 0; poll++ {
		select {
		case <-ctx.Done():
			acct.logger.Warn("stopped confirming solana transactions, the context ended", zap.String("backend", b.tag), zap.Int("outstanding", len(outstanding)))
			return retry
		default:
		}

		// The loop reads the height before the statuses. Thus a signature that is still unknown
		// after a height past its expiry cannot land.
		height, heightErr := b.conn.GetBlockHeight(ctx)
		if heightErr != nil {
			acct.logger.Warn("failed to read the solana block height", zap.String("backend", b.tag), zap.Error(heightErr))
		}

		sigs := make([]solana.Signature, 0, len(outstanding))
		for sig := range outstanding {
			sigs = append(sigs, sig)
		}

		statuses, err := b.conn.GetSignatureStatuses(ctx, sigs)
		if err != nil {
			b.metrics.submitFailures.Add(float64(len(outstanding)))
			acct.logger.Error("failed to read solana signature statuses", zap.String("backend", b.tag), zap.Int("outstanding", len(outstanding)), zap.Error(err))
			return retry
		}
		if len(statuses) != len(sigs) {
			b.metrics.submitFailures.Add(float64(len(outstanding)))
			acct.logger.Error("the solana signature status read returned the wrong number of results", zap.String("backend", b.tag), zap.Int("want", len(sigs)), zap.Int("got", len(statuses)))
			return retry
		}

		unseen := make([]solana.Signature, 0, len(sigs))
		for idx, status := range statuses {
			sig := sigs[idx]
			sub := outstanding[sig]
			switch classifySolanaSignatureStatus(status) {
			case solanaSignatureUnseen:
				unseen = append(unseen, sig)
			case solanaSignatureUnconfirmed:
			case solanaSignatureConfirmedFailure:
				delete(outstanding, sig)
				if acct.handleSolanaTxError(b, sub, status.Err, "confirm") == solanaTxRetryNextRound {
					retry = append(retry, sub)
				}
			case solanaSignatureConfirmedSuccess:
				delete(outstanding, sig)
				b.metrics.transfersSubmitted.Inc()
				acct.logger.Info("submitted an observation to the solana accountant", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Stringer("signature", sub.txSignature))
			}
		}
		if len(outstanding) == 0 {
			break
		}

		// A processed transaction can still confirm, so the loop drops only unseen transactions.
		if heightErr == nil && height > minLastValidBlockHeight {
			for _, sig := range unseen {
				sub := outstanding[sig]
				b.metrics.submitFailures.Inc()
				acct.logger.Error("a solana observation was dropped, the audit will retry",
					zap.String("backend", b.tag),
					zap.String("msgId", sub.msgId),
					zap.Stringer("signature", sub.txSignature),
					zap.Uint64("blockHeight", height),
					zap.Uint64("lastValidBlockHeight", sub.lastValidBlockHeight),
				)
				delete(outstanding, sig)
			}
			if len(outstanding) == 0 {
				break
			}
		}

		select {
		case <-ctx.Done():
			acct.logger.Warn("stopped confirming solana transactions, the context ended", zap.String("backend", b.tag), zap.Int("outstanding", len(outstanding)))
			return retry
		case <-time.After(solanaConfirmPollInterval):
		}
	}

	for _, sub := range outstanding {
		b.metrics.submitFailures.Inc()
		acct.logger.Error("a solana observation did not confirm in time, the audit will retry", zap.String("backend", b.tag), zap.String("msgId", sub.msgId), zap.Stringer("signature", sub.txSignature))
	}
	return retry
}

// solanaCommitFinalityGrace is the time the live subscription gets to deliver a commit that
// preflight saw at confirmed commitment.
const solanaCommitFinalityGrace = 30 * time.Second

// requestSolanaAuditIfStillUnsettled requests one audit of b after solanaCommitFinalityGrace if
// msgId is then pending and unsettled for b.
func (acct *Accountant) requestSolanaAuditIfStillUnsettled(b *solanaBackend, msgId string) {
	time.AfterFunc(solanaCommitFinalityGrace, func() {
		acct.pendingTransfersLock.Lock()
		pe, exists := acct.pendingTransfers[msgId]
		unsettled := exists && !pe.backendSettled(b.backend)
		acct.pendingTransfersLock.Unlock()
		if unsettled {
			b.requestAudit()
		}
	})
}

// handleSolanaTxError counts and logs one transaction error and returns its disposition.
func (acct *Accountant) handleSolanaTxError(b *solanaBackend, sub *solanaSubmission, txErr error, phase string) solanaTxDisposition {
	disposition, reason := classifySolanaTxError(txErr)

	fields := []zap.Field{
		zap.String("backend", b.tag),
		zap.String("msgId", sub.msgId),
		zap.String("phase", phase),
		zap.String("reason", reason),
		zap.Error(txErr),
	}

	switch disposition {
	case solanaTxAlreadyDone:
		acct.logger.Info("a solana observation did not apply", fields...)
	case solanaTxAlreadyAccounted:
		acct.logger.Info("a solana observation did not apply", fields...)
		acct.requestSolanaAuditIfStillUnsettled(b, sub.msgId)
	case solanaTxRetryNextRound:
		acct.logger.Warn("retrying a solana observation", fields...)
	case solanaTxFeePayerCannotPay:
		b.metrics.feePayerErrors.Inc()
		acct.logger.Error("the solana fee payer cannot pay", append(fields, zap.Stringer("feePayer", b.feePayer.PublicKey()))...)
	case solanaTxInsufficientBalance:
		balanceErrors.Inc()
		acct.logger.Error("insufficient balance error detected", fields...)
		acct.handleRejectedTransfer(sub.msgId, b.backend, "insufficient balance")
	case solanaTxFailed:
		b.metrics.submitFailures.Inc()
		acct.logger.Error("a solana observation failed", fields...)
	}
	return disposition
}

type solanaSignatureStatusClass uint8

const (
	solanaSignatureUnseen solanaSignatureStatusClass = iota + 1
	solanaSignatureUnconfirmed
	solanaSignatureConfirmedSuccess
	solanaSignatureConfirmedFailure
)

// SECURITY: a processed status can come from a fork that the cluster drops, so its error is
// unconfirmed.
func classifySolanaSignatureStatus(status *solacctconn.SignatureStatus) solanaSignatureStatusClass {
	switch {
	case status == nil:
		return solanaSignatureUnseen
	case !status.Confirmed:
		return solanaSignatureUnconfirmed
	case status.Err != nil:
		return solanaSignatureConfirmedFailure
	default:
		return solanaSignatureConfirmedSuccess
	}
}

// classifySolanaTxError maps a transaction error to its disposition and a reason for the
// log.
func classifySolanaTxError(err error) (solanaTxDisposition, string) {
	var txErr *solacctconn.TxError
	if !errors.As(err, &txErr) {
		return solanaTxFailed, "transaction error"
	}

	if txErr.HasCustomCode {
		switch txErr.CustomCode {
		case solanaErrAlreadySigned:
			return solanaTxAlreadyDone, "this guardian already signed"
		case solanaErrAlreadyAccounted:
			return solanaTxAlreadyAccounted, "the transfer reached quorum without this observation"
		case solanaErrPayerMismatch:
			return solanaTxRetryNextRound, "the recorded payer changed"
		case solanaErrBalanceOverflow, solanaErrBalanceUnderflow:
			// SECURITY: wormchain parity. Both are "insufficient balance" there, which drops the transfer.
			return solanaTxInsufficientBalance, "insufficient balance"
		case solanaErrExpiredGuardianSet:
			return solanaTxFailed, "the guardian set expired"
		case solanaErrInvalidGuardianIndex:
			return solanaTxFailed, "the guardian index is outside the set"
		case solanaErrUnregisteredEmitter:
			return solanaTxFailed, "the emitter is not registered"
		case solanaErrMissingChainRegistration:
			return solanaTxFailed, "the chain is not registered"
		case solanaErrInvalidSignature:
			return solanaTxFailed, "the program rejected the signature"
		case solanaErrInvalidInstructionData:
			return solanaTxFailed, "the program rejected the instruction data"
		case solanaErrMalformedNttMessage:
			return solanaTxFailed, "the program rejected the NTT message"
		case solanaErrMissingTransceiverHub:
			return solanaTxFailed, "the sender has no transceiver hub"
		case solanaErrMissingSourcePeer:
			return solanaTxFailed, "the sender has no peer on the recipient chain"
		case solanaErrMissingDestinationPeer:
			return solanaTxFailed, "the peer has no entry for the source chain"
		case solanaErrPeersNotCrossRegistered:
			return solanaTxFailed, "the peers are not cross-registered"
		case solanaErrInstructionNotFirst:
			return solanaTxFailed, "transaction build defect: the accountant instruction is not at index 0"
		case solanaErrCpiInvocation:
			return solanaTxFailed, "transaction build defect: the accountant instruction is not top-level"
		}
		return solanaTxFailed, fmt.Sprintf("custom program error %d", txErr.CustomCode)
	}

	switch txErr.Kind {
	case solacctconn.TxErrBlockhashNotFound:
		return solanaTxRetryNextRound, "the blockhash expired"
	case solacctconn.TxErrAlreadyProcessed:
		// The earlier transaction can have failed on chain.
		return solanaTxRetryNextRound, "the transaction was already processed"
	case solacctconn.TxErrAccountNotFound:
		return solanaTxFeePayerCannotPay, "the fee payer account does not exist"
	case solacctconn.TxErrInsufficientFundsForFee:
		return solanaTxFeePayerCannotPay, "the fee payer cannot cover the fee"
	}
	return solanaTxFailed, "transaction error"
}

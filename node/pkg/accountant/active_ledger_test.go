package accountant

import (
	"bytes"
	"context"
	"fmt"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// activeLedgerFamily is one program family with a wormchain and a Solana ledger enabled.
type activeLedgerFamily struct {
	name          string
	opts          solanaTestOpts
	transfer      func(t *testing.T, sequence uint64) *common.MessagePublication
	isNTT         bool
	solanaBackend accountantBackend
	solanaFamily  solanaProgramFamily
	solanaTag     string
	wormchainTag  string
}

func activeLedgerFamilies() []activeLedgerFamily {
	return []activeLedgerFamily{
		{
			name:          "wtt",
			opts:          solanaTestOpts{wormchainContract: "0xdeadbeef", enforce: true},
			transfer:      solanaTestTransfer,
			solanaBackend: backendSolana,
			solanaFamily:  solanaFamilyWTT,
			solanaTag:     "solana-accountant",
			wormchainTag:  "accountant",
		},
		{
			name: "ntt",
			opts: solanaTestOpts{nttContract: "0xdeadbeef", enforce: true, solanaNtt: true},
			transfer: func(t *testing.T, sequence uint64) *common.MessagePublication {
				return solanaTestNttTransfer(t, sequence, false)
			},
			isNTT:         true,
			solanaBackend: backendSolanaNTT,
			solanaFamily:  solanaFamilyNTT,
			solanaTag:     "solana-ntt-accountant",
			wormchainTag:  "ntt-accountant",
		},
	}
}

// withActiveLedger returns the family options with ledger active for the family.
func (f activeLedgerFamily) withActiveLedger(ledger Ledger) solanaTestOpts {
	opts := f.opts
	if f.isNTT {
		opts.activeLedgers.NTT = ledger
	} else {
		opts.activeLedgers.WTT = ledger
	}
	return opts
}

func submitTestPendingTransfer(t *testing.T, acct *Accountant, msg *common.MessagePublication) *pendingEntry {
	t.Helper()
	shouldPublish, err := acct.SubmitObservation(msg)
	require.NoError(t, err)
	require.False(t, shouldPublish)
	pe := acct.pendingTransfers[msg.MessageIDString()]
	require.NotNil(t, pe)
	return pe
}

func reportSolanaDigest(acct *Accountant, f activeLedgerFamily, pe *pendingEntry, digest [32]byte) bool {
	acct.pendingTransfersLock.Lock()
	defer acct.pendingTransfersLock.Unlock()
	return acct.processCommittedDigest(pe.msgId, digest, f.solanaFamily, "test")
}

var conflictingSolanaDigest = [32]byte{0xde, 0xad}

func TestMirrorCommitDoesNotRelease(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 41))

			assert.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
			assert.Empty(t, msgChan, "a mirror commit does not release")
			require.Contains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, backendOutcomeCommitted, pe.backendOutcome(f.solanaBackend))
			assert.False(t, pe.isReleasedByActiveLedger())

			acct.handleCommittedTransfer(pe.msgId)
			require.Len(t, msgChan, 1)
			assert.Equal(t, pe.msg, <-msgChan)
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
		})
	}
}

func TestSolanaActiveReleasesOnlyOnSolanaCommit(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.withActiveLedger(LedgerSolana))
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 42))

			acct.handleCommittedTransfer(pe.msgId)
			assert.Empty(t, msgChan, "a wormchain mirror commit does not release")
			require.Contains(t, acct.pendingTransfers, pe.msgId)

			assert.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
			require.Len(t, msgChan, 1)
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
		})
	}
}

func TestActiveCommitKeepsEntryForMirror(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 43))
			syncedBefore := testutil.ToFloat64(mirrorSynced.WithLabelValues(f.solanaTag))

			acct.handleCommittedTransfer(pe.msgId)
			require.Len(t, msgChan, 1)
			<-msgChan
			require.Contains(t, acct.pendingTransfers, pe.msgId, "the mirror still needs the transfer")
			assert.True(t, pe.isReleasedByActiveLedger())

			msgs := []*common.MessagePublication{pe.msg}
			assert.Len(t, acct.removeCompleted(msgs, f.solanaBackend), 1)
			assert.Empty(t, acct.removeCompleted(msgs, backendWormchain))
			solana := acct.solana
			if f.isNTT {
				solana = acct.solanaNtt
			}
			assert.Len(t, acct.snapshotSolanaOwnPendingTransfers(solana, 0), 1)
			assert.Empty(t, acct.createAuditMap(f.isNTT))

			assert.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
			assert.Empty(t, msgChan, "the mirror commit does not publish again")
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, 1.0, testutil.ToFloat64(mirrorSynced.WithLabelValues(f.solanaTag))-syncedBefore)
		})
	}
}

func TestMirrorRejectionStopsMirrorSubmissions(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 44))
			divergencesBefore := testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))

			assert.False(t, reportSolanaDigest(acct, f, pe, conflictingSolanaDigest))
			assert.Equal(t, 1.0, testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))-divergencesBefore)
			assert.Equal(t, backendOutcomeRejected, pe.backendOutcome(f.solanaBackend))
			require.Contains(t, acct.pendingTransfers, pe.msgId, "a mirror rejection does not drop the transfer")
			assert.False(t, acct.submitObservation(ctx, pe, f.solanaBackend, false))

			acct.handleCommittedTransfer(pe.msgId)
			require.Len(t, msgChan, 1)
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
		})
	}
}

func TestActiveRejectionDropsEntry(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 45))

			acct.handleTransferError(pe.msgId, "insufficient balance", "test")
			assert.Empty(t, msgChan)
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
		})
	}
}

func TestActiveRejectionAfterMirrorCommitCountsDivergence(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 46))
			divergencesBefore := testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))

			assert.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
			acct.handleTransferError(pe.msgId, "insufficient balance", "test")
			assert.Empty(t, msgChan)
			assert.NotContains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, 1.0, testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))-divergencesBefore)
		})
	}
}

func TestBackendCommitIsIdempotent(t *testing.T) {
	ctx := context.Background()
	f := activeLedgerFamilies()[0]
	acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
	pe := submitTestPendingTransfer(t, acct, f.transfer(t, 47))

	for range 3 {
		acct.handleCommittedTransfer(pe.msgId)
	}
	assert.Len(t, msgChan, 1)
	assert.Equal(t, 0.0, testutil.ToFloat64(transfersOutstanding))
	assert.Equal(t, 1.0, testutil.ToFloat64(mirrorPendingTransfers))
}

func TestReobservationOfReleasedEntryPublishes(t *testing.T) {
	ctx := context.Background()
	f := activeLedgerFamilies()[0]
	acct, _, _ := newSolanaTestAccountant(t, ctx, f.opts)
	msg := f.transfer(t, 48)
	pe := submitTestPendingTransfer(t, acct, msg)
	acct.handleCommittedTransfer(pe.msgId)

	shouldPublish, err := acct.SubmitObservation(msg)
	require.NoError(t, err)
	assert.True(t, shouldPublish)
}

func TestExpireStalledMirrors(t *testing.T) {
	tests := []struct {
		name        string
		releasedAgo time.Duration
		wantExpired bool
	}{
		{name: "past the deadline", releasedAgo: 25 * time.Hour, wantExpired: true},
		{name: "within the deadline", releasedAgo: 23 * time.Hour},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			ctx := context.Background()
			f := activeLedgerFamilies()[0]
			acct, _, _ := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 49))
			acct.handleCommittedTransfer(pe.msgId)
			pe.stateLock.Lock()
			pe.state.releasedAt = time.Now().Add(-tt.releasedAgo)
			pe.stateLock.Unlock()
			timeoutsBefore := testutil.ToFloat64(mirrorTimeouts.WithLabelValues(f.solanaTag))

			acct.expireStalledMirrors()

			if tt.wantExpired {
				assert.NotContains(t, acct.pendingTransfers, pe.msgId)
				assert.Equal(t, backendOutcomeMirrorTimedOut, pe.backendOutcome(f.solanaBackend))
				assert.Equal(t, 1.0, testutil.ToFloat64(mirrorTimeouts.WithLabelValues(f.solanaTag))-timeoutsBefore)
			} else {
				assert.Contains(t, acct.pendingTransfers, pe.msgId)
				assert.Equal(t, 0.0, testutil.ToFloat64(mirrorTimeouts.WithLabelValues(f.solanaTag))-timeoutsBefore)
			}
		})
	}
}

func TestResolveActiveLedger(t *testing.T) {
	tests := []struct {
		name             string
		requested        Ledger
		wormchainEnabled bool
		solanaEnabled    bool
		want             Ledger
	}{
		{name: "unset, wormchain only", wormchainEnabled: true, want: LedgerWormchain},
		{name: "unset, solana only", solanaEnabled: true, want: LedgerSolana},
		{name: "unset, both", wormchainEnabled: true, solanaEnabled: true, want: LedgerWormchain},
		{name: "unset, neither", want: LedgerUnset},
		{name: "explicit solana, both", requested: LedgerSolana, wormchainEnabled: true, solanaEnabled: true, want: LedgerSolana},
		{name: "explicit wormchain, both", requested: LedgerWormchain, wormchainEnabled: true, solanaEnabled: true, want: LedgerWormchain},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			assert.Equal(t, tt.want, resolveActiveLedger(tt.requested, tt.wormchainEnabled, tt.solanaEnabled))
		})
	}
}

func TestStartRejectsActiveLedgerThatIsNotEnabled(t *testing.T) {
	tests := []struct {
		name    string
		opts    solanaTestOpts
		wantErr bool
	}{
		{name: "wtt solana without solana", opts: solanaTestOpts{wormchainContract: "0xdeadbeef", disableSolana: true, activeLedgers: ActiveLedgers{WTT: LedgerSolana}}, wantErr: true},
		{name: "wtt wormchain without wormchain", opts: solanaTestOpts{activeLedgers: ActiveLedgers{WTT: LedgerWormchain}}, wantErr: true},
		{name: "ntt wormchain uses the ntt contract", opts: solanaTestOpts{wormchainContract: "0xdeadbeef", solanaNtt: true, activeLedgers: ActiveLedgers{NTT: LedgerWormchain}}, wantErr: true},
		{name: "ntt wormchain with the ntt contract", opts: solanaTestOpts{nttContract: "0xdeadbeef", solanaNtt: true, activeLedgers: ActiveLedgers{NTT: LedgerWormchain}}},
		{name: "families are independent", opts: solanaTestOpts{wormchainContract: "0xdeadbeef", nttContract: "0xdeadbeef", solanaNtt: true, activeLedgers: ActiveLedgers{WTT: LedgerSolana, NTT: LedgerWormchain}}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, _ := newUnstartedSolanaTestAccountant(t, ctx, tt.opts, nil)
			err := acct.Start(ctx)
			if tt.wantErr {
				assert.Error(t, err)
			} else {
				assert.NoError(t, err)
			}
		})
	}
}

func TestParseLedger(t *testing.T) {
	tests := []struct {
		flagValue string
		want      Ledger
		wantErr   bool
	}{
		{flagValue: "", want: LedgerUnset},
		{flagValue: "wormchain", want: LedgerWormchain},
		{flagValue: "solana", want: LedgerSolana},
		{flagValue: "Solana", wantErr: true},
		{flagValue: "ethereum", wantErr: true},
	}
	for _, tt := range tests {
		t.Run(tt.flagValue, func(t *testing.T) {
			got, err := ParseLedger(tt.flagValue)
			if tt.wantErr {
				assert.Error(t, err)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tt.want, got)
			if tt.want != LedgerUnset {
				assert.Equal(t, tt.flagValue, got.String())
			}
		})
	}
}

func TestSolanaBalanceErrorRejectsTransfer(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		for _, active := range []Ledger{LedgerSolana, LedgerWormchain} {
			t.Run(f.name+"/active "+active.String(), func(t *testing.T) {
				ctx := context.Background()
				acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.withActiveLedger(active))
				pe := submitTestPendingTransfer(t, acct, f.transfer(t, 51))
				balanceErrorsBefore := testutil.ToFloat64(balanceErrors)
				divergencesBefore := testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))

				solana := acct.solana
				if f.isNTT {
					solana = acct.solanaNtt
				}
				disposition := acct.handleSolanaTxError(solana, &solanaSubmission{msgId: pe.msgId, msg: pe.msg}, customTxError(solanaErrBalanceUnderflow), "confirm")

				assert.Equal(t, solanaTxInsufficientBalance, disposition)
				assert.Equal(t, 1.0, testutil.ToFloat64(balanceErrors)-balanceErrorsBefore)
				assert.Empty(t, msgChan)
				if active == LedgerSolana {
					assert.NotContains(t, acct.pendingTransfers, pe.msgId)
					return
				}
				require.Contains(t, acct.pendingTransfers, pe.msgId)
				assert.Equal(t, backendOutcomeRejected, pe.backendOutcome(f.solanaBackend))
				assert.Equal(t, 1.0, testutil.ToFloat64(mirrorDivergences.WithLabelValues(f.solanaTag))-divergencesBefore)
			})
		}
	}
}

// transferRejectedBySolanaParser is a covered Token Bridge transfer with one byte past the
// 133-byte head, which the Solana record build rejects.
func transferRejectedBySolanaParser(t *testing.T, sequence uint64) *common.MessagePublication {
	t.Helper()
	msg := solanaTestTransfer(t, sequence)
	msg.Payload = append(msg.Payload, 0)
	return msg
}

func TestSolanaRecordBuildFailureKeepsWormchain(t *testing.T) {
	ctx := context.Background()
	acct, _, msgChan := newSolanaTestAccountant(t, ctx, solanaTestOpts{wormchainContract: "0xdeadbeef", enforce: true})
	divergencesBefore := testutil.ToFloat64(mirrorDivergences.WithLabelValues("solana-accountant"))

	pe := submitTestPendingTransfer(t, acct, transferRejectedBySolanaParser(t, 52))
	assert.Equal(t, backendOutcomeRejected, pe.backendOutcome(backendSolana))
	assert.Equal(t, 1.0, testutil.ToFloat64(mirrorDivergences.WithLabelValues("solana-accountant"))-divergencesBefore)
	assert.False(t, acct.submitObservation(ctx, pe, backendSolana, false))

	acct.handleCommittedTransfer(pe.msgId)
	require.Len(t, msgChan, 1)
	assert.NotContains(t, acct.pendingTransfers, pe.msgId)
}

func TestSolanaRecordBuildFailureDropsWhenSolanaActive(t *testing.T) {
	ctx := context.Background()
	acct, _, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{wormchainContract: "0xdeadbeef", enforce: true, activeLedgers: ActiveLedgers{WTT: LedgerSolana}})
	msg := transferRejectedBySolanaParser(t, 53)

	shouldPublish, err := acct.SubmitObservation(msg)
	require.NoError(t, err)
	assert.False(t, shouldPublish)
	assert.NotContains(t, acct.pendingTransfers, msg.MessageIDString())
}

func TestLoadPendingTransfersKeepsEntryWithoutSolanaRecord(t *testing.T) {
	ctx := context.Background()
	msg := transferRejectedBySolanaParser(t, 54)
	acct, _, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{
		wormchainContract: "0xdeadbeef",
		enforce:           true,
		db:                &fakeAccountantDB{data: []*common.MessagePublication{msg}},
	})

	pe := acct.pendingTransfers[msg.MessageIDString()]
	require.NotNil(t, pe)
	assert.Equal(t, backendOutcomeRejected, pe.backendOutcome(backendSolana))
	assert.Equal(t, backendOutcomePending, pe.backendOutcome(backendWormchain))
}

// anchorInstructionFallbackNotFound is the error the backfill image returns for an
// operational instruction.
const anchorInstructionFallbackNotFound = 101

func TestSolanaFailedSubmissionStaysPendingForMirror(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 55))
			acct.handleCommittedTransfer(pe.msgId)
			require.Len(t, msgChan, 1)

			solana := acct.solana
			if f.isNTT {
				solana = acct.solanaNtt
			}
			disposition := acct.handleSolanaTxError(solana, &solanaSubmission{msgId: pe.msgId, msg: pe.msg}, customTxError(anchorInstructionFallbackNotFound), "confirm")

			assert.Equal(t, solanaTxFailed, disposition)
			require.Contains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, backendOutcomePending, pe.backendOutcome(f.solanaBackend))
			assert.Len(t, acct.deriveSolanaSubmissions(solana, []*common.MessagePublication{pe.msg}, 0), 1, "the next round submits the transfer again")
		})
	}
}

func wasmObservationOf(msg *common.MessagePublication) *WasmObservation {
	return &WasmObservation{
		TxHash:           msg.TxID,
		Timestamp:        uint32(msg.Timestamp.Unix()),
		Nonce:            msg.Nonce,
		EmitterChain:     uint16(msg.EmitterChain),
		EmitterAddress:   msg.EmitterAddress,
		Sequence:         msg.Sequence,
		ConsistencyLevel: msg.ConsistencyLevel,
		Payload:          msg.Payload,
	}
}

func TestBackendOutcomeAfterCommit(t *testing.T) {
	cases := []struct {
		current            backendOutcome
		wantNext           backendOutcome
		wantNewlyCommitted bool
	}{
		{backendOutcomePending, backendOutcomeCommitted, true},
		{backendOutcomeCommitted, backendOutcomeCommitted, false},
		{backendOutcomeRejected, backendOutcomeRejected, false},
		{backendOutcomeMirrorTimedOut, backendOutcomeMirrorTimedOut, false},
	}
	for _, tc := range cases {
		next, newlyCommitted := backendOutcomeAfterCommit(tc.current)
		assert.Equal(t, tc.wantNext, next)
		assert.Equal(t, tc.wantNewlyCommitted, newlyCommitted)
	}
}

func TestRepeatedWormchainCommitCountsOneApproval(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, _ := newSolanaTestAccountant(t, ctx, f.withActiveLedger(LedgerSolana))
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 61))
			approvedBefore := testutil.ToFloat64(transfersApproved)

			acct.handleCommittedTransfer(pe.msgId)
			acct.handleCommittedTransfer(pe.msgId)
			acct.processPendingTransfer(wasmObservationOf(pe.msg), f.wormchainTag)

			require.Contains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, backendOutcomeCommitted, pe.backendOutcome(backendWormchain))
			assert.Equal(t, 1.0, testutil.ToFloat64(transfersApproved)-approvedBefore)
		})
	}
}

func TestRepeatedSolanaCommitCountsOneApproval(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		t.Run(f.name, func(t *testing.T) {
			ctx := context.Background()
			acct, _, _ := newSolanaTestAccountant(t, ctx, f.opts)
			pe := submitTestPendingTransfer(t, acct, f.transfer(t, 62))

			assert.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
			assert.False(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest), "a repeated commit is not a new approval")
			require.Contains(t, acct.pendingTransfers, pe.msgId)
			assert.Equal(t, backendOutcomeCommitted, pe.backendOutcome(f.solanaBackend))
		})
	}
}

func TestSolanaRecordRequiresTxIDOfSupportedLength(t *testing.T) {
	for _, f := range activeLedgerFamilies() {
		for _, activeLedger := range []Ledger{LedgerWormchain, LedgerSolana} {
			for _, txIDLen := range []int{0, 31, 32, 33, 40, 63, 64, 65, 255} {
				t.Run(fmt.Sprintf("%s/%s/%d", f.name, activeLedger, txIDLen), func(t *testing.T) {
					acct, _, _ := newSolanaTestAccountant(t, context.Background(), f.withActiveLedger(activeLedger))
					msg := f.transfer(t, uint64(70+txIDLen))
					msg.TxID = bytes.Repeat([]byte{0x5a}, txIDLen)
					supported := txIDLen == hashTxIDLen || txIDLen == signatureTxIDLen

					shouldPublish, err := acct.SubmitObservation(msg)
					require.NoError(t, err)
					assert.False(t, shouldPublish)
					pe, present := acct.pendingTransfers[msg.MessageIDString()]

					switch {
					case supported:
						require.True(t, present)
						assert.Equal(t, backendOutcomePending, pe.backendOutcome(f.solanaBackend))
						assert.NotNil(t, pe.solanaRecord(f.solanaFamily))
					case activeLedger == LedgerSolana:
						assert.False(t, present, "the active solana ledger cannot account the transfer")
					default:
						require.True(t, present, "the wormchain ledger still accounts the transfer")
						assert.Equal(t, backendOutcomeRejected, pe.backendOutcome(f.solanaBackend))
						assert.Nil(t, pe.solanaRecord(f.solanaFamily))
					}
				})
			}
		}
	}
}

func TestDecideAccountantStartup(t *testing.T) {
	ledgers := []Ledger{LedgerUnset, LedgerWormchain, LedgerSolana}
	ledgerConfigured := func(requested Ledger, wormchain bool, solana bool) bool {
		switch requested {
		case LedgerWormchain:
			return wormchain
		case LedgerSolana:
			return solana
		}
		return true
	}
	caseCount := 0
	for _, requestedWTT := range ledgers {
		for _, requestedNTT := range ledgers {
			for backendBits := range 1 << 5 {
				requested := ActiveLedgers{WTT: requestedWTT, NTT: requestedNTT}
				configured := ConfiguredBackends{
					WormchainWTT:     backendBits&1 != 0,
					WormchainNTT:     backendBits&2 != 0,
					SolanaWTT:        backendBits&4 != 0,
					SolanaNTT:        backendBits&8 != 0,
					SolanaConnection: backendBits&16 != 0,
				}
				label := fmt.Sprintf("%+v %+v", requested, configured)
				startup, err := DecideAccountantStartup(requested, configured)

				switch {
				case !ledgerConfigured(requestedWTT, configured.WormchainWTT, configured.SolanaWTT) ||
					!ledgerConfigured(requestedNTT, configured.WormchainNTT, configured.SolanaNTT):
					assert.Error(t, err, label)
				case configured == ConfiguredBackends{}:
					require.NoError(t, err, label)
					assert.Equal(t, AccountantStartupDisabled, startup, label)
				default:
					require.NoError(t, err, label)
					assert.Equal(t, AccountantStartupEnabled, startup, label)
				}
				if err == nil && startup == AccountantStartupDisabled {
					assert.Equal(t, ActiveLedgers{}, requested, "a disabled accountant has no active ledger request: %s", label)
				}
				caseCount++
			}
		}
	}
	assert.Equal(t, 288, caseCount)
}

// hangingAuditWormchainConn blocks every query until its context ends.
type hangingAuditWormchainConn struct {
	AuditMockWormchainConn
	queryEntered chan struct{}
}

func (c *hangingAuditWormchainConn) SubmitQuery(ctx context.Context, _ string, _ []byte) ([]byte, error) {
	select {
	case c.queryEntered <- struct{}{}:
	default:
	}
	<-ctx.Done()
	return nil, ctx.Err()
}

func TestMirrorExpiryRunsWhileWormchainAuditQueryHangs(t *testing.T) {
	f := activeLedgerFamilies()[0]
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	acct, _, msgChan := newSolanaTestAccountant(t, ctx, f.withActiveLedger(LedgerSolana))
	pe := submitTestPendingTransfer(t, acct, f.transfer(t, 81))
	require.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
	require.Len(t, msgChan, 1)
	pe.stateLock.Lock()
	pe.state.releasedAt = time.Now().Add(-maxMirrorPendingAfterRelease - time.Hour)
	pe.stateLock.Unlock()

	hangingConn := &hangingAuditWormchainConn{queryEntered: make(chan struct{}, 1)}
	acct.wormchainConn = hangingConn
	auditDone := make(chan struct{})
	go func() {
		defer close(auditDone)
		acct.runAudit(ctx)
	}()
	select {
	case <-hangingConn.queryEntered:
	case <-time.After(5 * time.Second):
		t.Fatal("the wormchain audit did not reach its query")
	}
	acct.pendingTransfersLock.Lock()
	_, presentDuringAudit := acct.pendingTransfers[pe.msgId]
	acct.pendingTransfersLock.Unlock()
	assert.True(t, presentDuringAudit, "the wormchain audit leaves mirror expiry to its own runnable")

	timeoutsBefore := testutil.ToFloat64(mirrorTimeouts.WithLabelValues(f.wormchainTag))
	go func() { _ = acct.expireStalledMirrorsEvery(ctx, 10*time.Millisecond) }()
	require.Eventually(t, func() bool {
		acct.pendingTransfersLock.Lock()
		defer acct.pendingTransfersLock.Unlock()
		_, present := acct.pendingTransfers[pe.msgId]
		return !present
	}, 5*time.Second, 10*time.Millisecond)

	assert.Equal(t, backendOutcomeMirrorTimedOut, pe.backendOutcome(backendWormchain))
	assert.Equal(t, 1.0, testutil.ToFloat64(mirrorTimeouts.WithLabelValues(f.wormchainTag))-timeoutsBefore)
	acct.pendingTransfersLock.Lock()
	assert.Equal(t, 0, acct.releasedEntryCount)
	acct.pendingTransfersLock.Unlock()
	cancel()
	<-auditDone
}

func TestIsMirrorStalled(t *testing.T) {
	releasedAt := time.Unix(1_700_000_000, 0)
	assert.False(t, isMirrorStalled(false, releasedAt, releasedAt.Add(maxMirrorPendingAfterRelease+time.Hour)))
	assert.False(t, isMirrorStalled(true, releasedAt, releasedAt.Add(maxMirrorPendingAfterRelease)))
	assert.True(t, isMirrorStalled(true, releasedAt, releasedAt.Add(maxMirrorPendingAfterRelease+time.Nanosecond)))
}

func TestOutcomeAfterMirrorExpiry(t *testing.T) {
	cases := map[backendOutcome]backendOutcome{
		backendOutcomePending:        backendOutcomeMirrorTimedOut,
		backendOutcomeCommitted:      backendOutcomeCommitted,
		backendOutcomeRejected:       backendOutcomeRejected,
		backendOutcomeMirrorTimedOut: backendOutcomeMirrorTimedOut,
	}
	for outcome, want := range cases {
		assert.Equal(t, want, outcomeAfterMirrorExpiry(outcome))
		assert.Equal(t, want, outcomeAfterMirrorExpiry(outcomeAfterMirrorExpiry(outcome)))
	}
}

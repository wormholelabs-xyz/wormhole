package canton

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"
)

func (f *fakeClient) setLedgerEnd(ledgerEnd int64) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.ledgerEnd = ledgerEnd
}

// newCursorTestWatcher runs in unsafe dev mode with unversioned pins: the gate admits both roles at startup.
func newCursorTestWatcher(t *testing.T, msgC chan<- *common.MessagePublication, obsvReqC <-chan *gossipv1.ObservationRequest) *Watcher {
	t.Helper()
	w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testUpgradeWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, true, msgC, obsvReqC)
	require.NoError(t, err)
	return w
}

func startCursorTestWatcher(t *testing.T, fake *fakeClient) (*Watcher, <-chan *common.MessagePublication, chan<- *gossipv1.ObservationRequest) {
	t.Helper()
	msgC := make(chan *common.MessagePublication, 16)
	obsvReqC := make(chan *gossipv1.ObservationRequest, 4)
	w := newCursorTestWatcher(t, msgC, obsvReqC)
	runWatcherUnderSupervisor(t, w, fake)
	return w, msgC, obsvReqC
}

// sampleTransaction holds one current-role message per sequence, all at participantOffset.
func sampleTransaction(participantOffset int64, sequences ...uint64) cantonclient.CantonTransaction {
	messageEvents := make([]cantonclient.CantonMessageEvent, 0, len(sequences))
	for _, sequence := range sequences {
		messageEvent := sampleEvent(participantOffset)
		messageEvent.Message.Sequence = sequence
		messageEvents = append(messageEvents, messageEvent)
	}
	return transactionOf(messageEvents...)
}

func requireStoredResumeOffset(t *testing.T, w *Watcher, wantOffset int64) {
	t.Helper()
	require.Eventually(t, func() bool {
		offset, isSet := w.resumeCursor.storedOffset()
		return isSet && offset == wantOffset
	}, 5*time.Second, 10*time.Millisecond, "resume offset never reached %d", wantOffset)
}

func requireResubscribedAt(t *testing.T, fake *fakeClient, wantBeginExclusive int64) {
	t.Helper()
	fake.waitSubscribed(t)
	begin, _, _ := fake.subscribeArgs()
	assert.Equal(t, wantBeginExclusive, begin)
}

// F-20: a transaction is committed only after the processor took every message. A cancel at any point before
// that leaves the cursor, and the next pump publishes the whole transaction.
func TestPumpCommitsTransactionOnlyAfterEveryMessageIsHandedOver(t *testing.T) {
	cases := []struct {
		name                 string
		handedOverBeforeStop int
	}{
		{name: "cancel while blocked on the first message", handedOverBeforeStop: 0},
		{name: "cancel after the first message", handedOverBeforeStop: 1},
		{name: "cancel after the second message", handedOverBeforeStop: 2},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication)
			w := newCursorTestWatcher(t, msgC, nil)
			fake := newFakeClient()
			transaction := sampleTransaction(100, 5, 6, 7)

			runID, beginExclusive, _ := w.resumeCursor.claimForRun(50)
			ctx, cancel := context.WithCancel(context.Background())
			pumpErr := make(chan error, 1)
			go func() { pumpErr <- w.pumpStreamTransactions(ctx, zap.NewNop(), fake, runID, beginExclusive) }()
			fake.waitSubscribed(t)
			fake.pushTransaction(transaction)
			for index := range tc.handedOverBeforeStop {
				assert.Equal(t, transaction.Messages[index].Sequence, (<-msgC).Sequence)
			}
			cancel()
			select {
			case err := <-pumpErr:
				require.ErrorIs(t, err, context.Canceled)
			case <-time.After(5 * time.Second):
				t.Fatal("pump did not stop on cancel")
			}
			storedOffset, isSet := w.resumeCursor.storedOffset()
			require.True(t, isSet)
			assert.Equal(t, int64(50), storedOffset, "a cancelled transaction must not move the cursor")

			runID, beginExclusive, isResumed := w.resumeCursor.claimForRun(90)
			require.True(t, isResumed)
			require.Equal(t, int64(50), beginExclusive)
			ctx, cancel = context.WithCancel(context.Background())
			defer cancel()
			go func() { pumpErr <- w.pumpStreamTransactions(ctx, zap.NewNop(), fake, runID, beginExclusive) }()
			fake.waitSubscribed(t)
			fake.pushTransaction(transaction)
			for _, message := range transaction.Messages {
				assert.Equal(t, message.Sequence, (<-msgC).Sequence)
			}
			requireStoredResumeOffset(t, w, 100)
		})
	}
}

// F-19: the first ledger end is the cursor from the start, so a Run that fails before any transaction resumes there.
func TestRunResumesAtFirstLedgerEndWhenFirstRunFailsEarly(t *testing.T) {
	cases := []struct {
		name               string
		metadataErrByCall  map[int]error
		failFirstStream    bool
		wantSubscribeCount int
	}{
		{name: "stream fails before any message", failFirstStream: true, wantSubscribeCount: 2},
		{name: "startup metadata check fails after the ledger end", metadataErrByCall: map[int]error{1: errors.New("unavailable")}, wantSubscribeCount: 1},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 77
			fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata}}
			fake.vettedPackageMetadataErrByCall = tc.metadataErrByCall
			msgC := make(chan *common.MessagePublication, 4)
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, false, msgC, nil)
			require.NoError(t, err)
			runWatcherUnderSupervisor(t, w, fake)

			if tc.failFirstStream {
				fake.waitSubscribed(t)
				fake.setLedgerEnd(90)
				fake.failSubscription(errors.New("stream ended: token expired"))
			} else {
				require.Eventually(t, func() bool { return fake.vettedPackageMetadataCallCount() >= 1 }, 5*time.Second, 10*time.Millisecond)
				fake.setLedgerEnd(90)
			}

			requireResubscribedAt(t, fake, 77)
			assert.Equal(t, tc.wantSubscribeCount, fake.subscribeCount())
		})
	}
}

func TestRunResumesAfterLastCommittedTransaction(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 50
	w, msgC, _ := startCursorTestWatcher(t, fake)
	fake.waitSubscribed(t)

	fake.pushTransaction(sampleTransaction(100, 5))
	requireEmittedSequence(t, msgC, 5, false)
	requireStoredResumeOffset(t, w, 100)
	fake.failSubscription(errors.New("stream ended: token expired"))

	requireResubscribedAt(t, fake, 100)
	fake.pushTransaction(sampleTransaction(200, 6))
	requireEmittedSequence(t, msgC, 6, false)
	requireStoredResumeOffset(t, w, 200)
}

// Offset-only events move the cursor on a quiet ledger.
func TestRunAdvancesCursorOnOffsetOnlyEvents(t *testing.T) {
	cases := []struct {
		name                string
		offsetOnlyPositions []cantonclient.UpdateStreamPosition
		wantResumeOffset    int64
	}{
		{name: "transaction without a message", offsetOnlyPositions: []cantonclient.UpdateStreamPosition{cantonclient.TransactionWithoutMessages{ParticipantOffset: 120}}, wantResumeOffset: 120},
		{name: "offset checkpoint", offsetOnlyPositions: []cantonclient.UpdateStreamPosition{cantonclient.OffsetCheckpoint{ParticipantOffset: 130}}, wantResumeOffset: 130},
		{name: "transaction without a message, then a checkpoint above it", offsetOnlyPositions: []cantonclient.UpdateStreamPosition{cantonclient.TransactionWithoutMessages{ParticipantOffset: 120}, cantonclient.OffsetCheckpoint{ParticipantOffset: 130}}, wantResumeOffset: 130},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 50
			w, msgC, _ := startCursorTestWatcher(t, fake)
			fake.waitSubscribed(t)

			for _, offsetOnlyPosition := range tc.offsetOnlyPositions {
				fake.pushTransaction(offsetOnlyPosition)
			}
			requireStoredResumeOffset(t, w, tc.wantResumeOffset)
			assert.Equal(t, 1, fake.subscribeCount())
			requireNothingEmitted(t, msgC)
			fake.failSubscription(errors.New("stream ended: token expired"))

			requireResubscribedAt(t, fake, tc.wantResumeOffset)
		})
	}
}

func TestPublishStreamTransactionRejectsOutOfOrderEvents(t *testing.T) {
	cases := []struct {
		name            string
		committedOffset int64
		position        cantonclient.UpdateStreamPosition
		wantErr         string
	}{
		{name: "offset below the committed offset", committedOffset: 100, position: sampleTransaction(99, 5), wantErr: "precedes"},
		{name: "checkpoint below the committed offset", committedOffset: 100, position: cantonclient.OffsetCheckpoint{ParticipantOffset: 99}, wantErr: "precedes"},
		{name: "transaction without a message below the committed offset", committedOffset: 100, position: cantonclient.TransactionWithoutMessages{ParticipantOffset: 99}, wantErr: "precedes"},
		{name: "transaction repeats the committed offset", committedOffset: 100, position: sampleTransaction(100, 5), wantErr: "repeats"},
		{name: "checkpoint repeats the committed offset", committedOffset: 100, position: cantonclient.OffsetCheckpoint{ParticipantOffset: 100}, wantErr: "repeats"},
		{name: "transaction without a message repeats the committed offset", committedOffset: 100, position: cantonclient.TransactionWithoutMessages{ParticipantOffset: 100}, wantErr: "repeats"},
		{name: "zero offset", committedOffset: 0, position: cantonclient.OffsetCheckpoint{ParticipantOffset: 0}, wantErr: "not positive"},
		{name: "transaction without a message", committedOffset: 100, position: cantonclient.CantonTransaction{ParticipantOffset: 101, UpdateID: mustParseUpdateID(sampleUpdateIDHex)}, wantErr: "has no message"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 4)
			w := newCursorTestWatcher(t, msgC, nil)

			_, err := w.publishStreamPosition(context.Background(), zap.NewNop(), newFakeClient(), tc.committedOffset, tc.position)

			require.ErrorContains(t, err, tc.wantErr)
			assert.Empty(t, msgC)
		})
	}
}

const testPrunedStreamErrorMessage = "PARTICIPANT_PRUNED_DATA_ACCESSED(9,0): Transactions request from 100 precedes pruned offset 300"

// A pruned cursor resumes at the participant's pruned-up-to offset, never at the ledger end.
func TestRunResumesPrunedCursorAtParticipantPrunedOffset(t *testing.T) {
	prunedStreamErr := status.Error(codes.FailedPrecondition, testPrunedStreamErrorMessage)
	cases := []struct {
		name                       string
		streamErr                  error
		prunedUpToInclusive        int64
		prunedUpToInclusiveErr     error
		wantBeginExclusive         int64
		wantSkipIncrease           float64
		wantSkippedOffsetsIncrease float64
		wantNotAboveCursorIncrease float64
		wantReadFailedIncrease     float64
	}{
		{name: "pruned resume offset", streamErr: prunedStreamErr, prunedUpToInclusive: 300, wantBeginExclusive: 300, wantSkipIncrease: 1, wantSkippedOffsetsIncrease: 200},
		{name: "pruned offset at the cursor keeps the cursor", streamErr: prunedStreamErr, prunedUpToInclusive: 100, wantBeginExclusive: 100, wantNotAboveCursorIncrease: 1},
		{name: "pruned offset below the cursor keeps the cursor", streamErr: prunedStreamErr, prunedUpToInclusive: 80, wantBeginExclusive: 100, wantNotAboveCursorIncrease: 1},
		{name: "pruned offset read error keeps the cursor", streamErr: prunedStreamErr, prunedUpToInclusiveErr: errors.New("unavailable"), wantBeginExclusive: 100, wantReadFailedIncrease: 1},
		{name: "other stream error keeps the cursor", streamErr: status.Error(codes.Unavailable, "connection reset"), prunedUpToInclusive: 300, wantBeginExclusive: 100},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			skipsBefore := testutil.ToFloat64(cantonPrunedResumeOffsetSkips)
			skippedOffsetsBefore := testutil.ToFloat64(cantonPrunedResumeSkippedOffsets)
			notAboveCursorBefore := testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonNotAboveCursor))
			readFailedBefore := testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonReadFailed))
			fake := newFakeClient()
			fake.ledgerEnd = 50
			fake.participantPrunedUpToInclusive = tc.prunedUpToInclusive
			fake.participantPrunedUpToInclusiveErr = tc.prunedUpToInclusiveErr
			w, msgC, _ := startCursorTestWatcher(t, fake)
			fake.waitSubscribed(t)
			fake.pushTransaction(sampleTransaction(100, 5))
			requireEmittedSequence(t, msgC, 5, false)
			requireStoredResumeOffset(t, w, 100)

			fake.setLedgerEnd(500)
			fake.failSubscription(tc.streamErr)

			requireResubscribedAt(t, fake, tc.wantBeginExclusive)
			assert.Equal(t, tc.wantSkipIncrease, testutil.ToFloat64(cantonPrunedResumeOffsetSkips)-skipsBefore)
			assert.Equal(t, tc.wantSkippedOffsetsIncrease, testutil.ToFloat64(cantonPrunedResumeSkippedOffsets)-skippedOffsetsBefore)
			assert.Equal(t, tc.wantNotAboveCursorIncrease, testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonNotAboveCursor))-notAboveCursorBefore)
			assert.Equal(t, tc.wantReadFailedIncrease, testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonReadFailed))-readFailedBefore)
		})
	}
}

func TestPrunedResumeCursorSkipLogsTheSkippedRangeAtErrorLevel(t *testing.T) {
	w := newCursorTestWatcher(t, make(chan *common.MessagePublication, 1), nil)
	fake := newFakeClient()
	fake.participantPrunedUpToInclusive = 300
	runID, _, _ := w.resumeCursor.claimForRun(100)
	observedCore, observedLogs := observer.New(zapcore.ErrorLevel)

	w.moveResumeCursorPastPrunedRange(context.Background(), zap.New(observedCore), fake, runID,
		status.Error(codes.FailedPrecondition, testPrunedStreamErrorMessage))

	storedOffset, isSet := w.resumeCursor.storedOffset()
	require.True(t, isSet)
	assert.Equal(t, int64(300), storedOffset)
	entries := observedLogs.FilterMessage(prunedResumeRangeSkippedMessage).All()
	require.Len(t, entries, 1)
	fields := entries[0].ContextMap()
	assert.Equal(t, int64(100), fields["skippedAfterOffset"])
	assert.Equal(t, int64(300), fields["skippedThroughOffset"])
	assert.Equal(t, int64(200), fields["skippedOffsetCount"])
}

// The participant reports the resume offset pruned, but the cursor stays: its pruned-up-to offset is not above the
// cursor, or its read fails. Each run can restart at the same cursor. The metric and the error log show this loop.
func TestPrunedResumeOffsetKeptLogsAndCounts(t *testing.T) {
	testCases := []struct {
		name                   string
		prunedUpToInclusive    int64
		prunedUpToInclusiveErr error
		wantReason             string
		wantLogMessage         string
	}{
		{name: "pruned offset at the cursor", prunedUpToInclusive: 100, wantReason: prunedResumeOffsetKeptReasonNotAboveCursor, wantLogMessage: prunedOffsetNotAboveResumeCursorMessage},
		{name: "pruned offset below the cursor", prunedUpToInclusive: 80, wantReason: prunedResumeOffsetKeptReasonNotAboveCursor, wantLogMessage: prunedOffsetNotAboveResumeCursorMessage},
		{name: "pruned offset read fails", prunedUpToInclusiveErr: errors.New("unavailable"), wantReason: prunedResumeOffsetKeptReasonReadFailed, wantLogMessage: prunedOffsetReadFailedMessage},
		{name: "pruned offset above the cursor", prunedUpToInclusive: 101},
	}
	reasons := []string{prunedResumeOffsetKeptReasonNotAboveCursor, prunedResumeOffsetKeptReasonReadFailed}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			w := newCursorTestWatcher(t, make(chan *common.MessagePublication, 1), nil)
			fake := newFakeClient()
			fake.participantPrunedUpToInclusive = testCase.prunedUpToInclusive
			fake.participantPrunedUpToInclusiveErr = testCase.prunedUpToInclusiveErr
			runID, _, _ := w.resumeCursor.claimForRun(100)
			observedCore, observedLogs := observer.New(zapcore.ErrorLevel)
			countsBefore := map[string]float64{}
			for _, reason := range reasons {
				countsBefore[reason] = testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(reason))
			}

			w.moveResumeCursorPastPrunedRange(context.Background(), zap.New(observedCore), fake, runID,
				status.Error(codes.FailedPrecondition, testPrunedStreamErrorMessage))

			for _, reason := range reasons {
				wantIncrease := 0.0
				if reason == testCase.wantReason {
					wantIncrease = 1
				}
				assert.Equal(t, wantIncrease, testutil.ToFloat64(cantonPrunedResumeOffsetKept.WithLabelValues(reason))-countsBefore[reason], reason)
			}
			if testCase.wantLogMessage == "" {
				assert.Zero(t, observedLogs.FilterMessage(prunedOffsetNotAboveResumeCursorMessage).Len())
				assert.Zero(t, observedLogs.FilterMessage(prunedOffsetReadFailedMessage).Len())
				return
			}
			entries := observedLogs.FilterMessage(testCase.wantLogMessage).All()
			require.Len(t, entries, 1)
			assert.Equal(t, int64(100), entries[0].ContextMap()["resumeOffset"])
		})
	}
}

// The pump checks ctx after the last send: a cancel that races the send leaves the cursor before the transaction.
func TestPumpDoesNotCommitWhenCancelRacesTheLastSend(t *testing.T) {
	const maxAttempts = 256
	const wantSentAttempts = 4
	sentAttempts := 0
	for attempt := 0; attempt < maxAttempts && sentAttempts < wantSentAttempts; attempt++ {
		msgC := make(chan *common.MessagePublication, 1)
		w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, true, msgC, nil)
		require.NoError(t, err)
		fake := newFakeClient()
		fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata}}
		ctx, cancel := context.WithCancel(context.Background())
		// The on-demand dev-mode check cancels ctx after the pump took the transaction and before the send.
		fake.onListVettedPackageMetadata = cancel
		runID, beginExclusive, _ := w.resumeCursor.claimForRun(50)
		pumpErr := make(chan error, 1)
		go func() { pumpErr <- w.pumpStreamTransactions(ctx, zap.NewNop(), fake, runID, beginExclusive) }()
		fake.waitSubscribed(t)
		fake.pushTransaction(sampleTransaction(100, 5))

		select {
		case err := <-pumpErr:
			require.ErrorIs(t, err, context.Canceled)
		case <-time.After(5 * time.Second):
			t.Fatal("pump did not stop on cancel")
		}
		storedOffset, isSet := w.resumeCursor.storedOffset()
		require.True(t, isSet)
		require.Equal(t, int64(50), storedOffset, "attempt %d: a cancel during the transaction must not move the cursor", attempt)
		if len(msgC) == 1 {
			sentAttempts++
		}
		cancel()
	}
	require.Equal(t, wantSentAttempts, sentAttempts, "the send never won the race against the cancel")
}

// A message that the dev-mode gate drops holds the cursor before its transaction for the rest of the Run.
func TestPumpHoldsResumeCursorBeforeDevModeDroppedMessage(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 50
	fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata}}
	msgC := make(chan *common.MessagePublication, 16)
	w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, true, msgC, nil)
	require.NoError(t, err)
	runWatcherUnderSupervisor(t, w, fake)
	fake.waitSubscribed(t)

	fake.pushTransaction(sampleTransaction(90, 4))
	requireEmittedSequence(t, msgC, 4, false)
	requireStoredResumeOffset(t, w, 90)
	fake.pushEvent(eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring))
	fake.pushTransaction(sampleTransaction(101, 6))
	requireEmittedSequence(t, msgC, 6, false)
	fake.pushTransaction(cantonclient.OffsetCheckpoint{ParticipantOffset: 102})
	fake.pushTransaction(sampleTransaction(103, 7))
	requireEmittedSequence(t, msgC, 7, false)
	requireNothingEmitted(t, msgC)

	storedOffset, isSet := w.resumeCursor.storedOffset()
	require.True(t, isSet)
	assert.Equal(t, int64(90), storedOffset, "the cursor must stay before the dropped message")
	assert.Equal(t, 1, fake.subscribeCount())
	fake.failSubscription(errors.New("stream ended: token expired"))
	requireResubscribedAt(t, fake, 90)
}

// A reobservation of a newer transaction while the stream runs must not move the cursor.
func TestRunReobservationLeavesResumeCursor(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 50
	reobsUpdateID := mustParseUpdateID(reobsUpdateIDHex)
	reobservedTransaction := sampleTransaction(555, 9)
	reobservedTransaction.UpdateID = reobsUpdateID
	fake.byUpdateID[reobsUpdateID] = cantonclient.CantonTransaction{
		ParticipantOffset: reobservedTransaction.ParticipantOffset,
		UpdateID:          reobsUpdateID,
		EffectiveAt:       reobservedTransaction.EffectiveAt,
		Messages:          reobservedTransaction.Messages,
	}
	w, msgC, obsvReqC := startCursorTestWatcher(t, fake)
	fake.waitSubscribed(t)
	fake.pushTransaction(sampleTransaction(100, 5))
	requireEmittedSequence(t, msgC, 5, false)
	requireStoredResumeOffset(t, w, 100)

	obsvReqC <- &gossipv1.ObservationRequest{ChainId: uint32(vaa.ChainIDCanton), TxHash: reobsUpdateID.TxID()}
	requireEmittedSequence(t, msgC, 9, true)

	storedOffset, _ := w.resumeCursor.storedOffset()
	assert.Equal(t, int64(100), storedOffset)
	fake.failSubscription(errors.New("stream ended: token expired"))
	requireResubscribedAt(t, fake, 100)
}

func TestStreamResumeCursor(t *testing.T) {
	t.Run("the zero cursor resumes at the ledger end", func(t *testing.T) {
		var cursor streamResumeCursor
		storedOffset, isSet := cursor.storedOffset()
		assert.False(t, isSet)
		assert.Equal(t, int64(0), storedOffset)
		assert.Equal(t, resumeAtLedgerEnd{}, cursor.positionLocked())
	})
	t.Run("claim stores the ledger end once", func(t *testing.T) {
		var cursor streamResumeCursor
		firstRunID, beginExclusive, isResumed := cursor.claimForRun(77)
		assert.Equal(t, int64(77), beginExclusive)
		assert.False(t, isResumed)
		secondRunID, beginExclusive, isResumed := cursor.claimForRun(90)
		assert.Equal(t, int64(77), beginExclusive)
		assert.True(t, isResumed)
		assert.Equal(t, firstRunID+1, secondRunID)
	})
	t.Run("an older run cannot move the cursor", func(t *testing.T) {
		var cursor streamResumeCursor
		olderRunID, _, _ := cursor.claimForRun(10)
		newerRunID, _, _ := cursor.claimForRun(20)
		assert.False(t, cursor.advanceForRun(olderRunID, 30))
		assert.True(t, cursor.advanceForRun(newerRunID, 40))
		storedOffset, isSet := cursor.storedOffset()
		assert.True(t, isSet)
		assert.Equal(t, int64(40), storedOffset)
	})
	t.Run("offset zero is a valid resume point", func(t *testing.T) {
		var cursor streamResumeCursor
		cursor.claimForRun(0)
		_, beginExclusive, isResumed := cursor.claimForRun(77)
		assert.Equal(t, int64(0), beginExclusive)
		assert.True(t, isResumed)
	})
	panicCases := []struct {
		name          string
		cursorAction  func(cursor *streamResumeCursor)
		wantPanicText string
	}{
		{name: "negative stored offset", cursorAction: func(cursor *streamResumeCursor) {
			cursor.position = resumeAfterOffset{beginExclusive: -1}
			cursor.claimForRun(10)
		}, wantPanicText: "canton: negative resume offset"},
		{name: "negative ledger end", cursorAction: func(cursor *streamResumeCursor) { cursor.claimForRun(-1) }, wantPanicText: "canton: negative ledger end -1"},
		{name: "offset moves back", cursorAction: func(cursor *streamResumeCursor) {
			runID, _, _ := cursor.claimForRun(10)
			cursor.advanceForRun(runID, 9)
		}, wantPanicText: "canton: resume offset 9 moves back from 10"},
		{name: "advance before a claim", cursorAction: func(cursor *streamResumeCursor) {
			cursor.advanceForRun(0, 11)
		}, wantPanicText: "canton: advance of a resume cursor that is not set"},
	}
	for _, tc := range panicCases {
		t.Run(tc.name, func(t *testing.T) {
			var cursor streamResumeCursor
			assert.PanicsWithValue(t, tc.wantPanicText, func() { tc.cursorAction(&cursor) })
		})
	}
}

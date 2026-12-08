package cantondisclosure

import (
	"fmt"
	"testing"
	"time"

	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
)

// decodedGenesisSnapshotWithAnotherFirstSingleton is decodedGenesisSnapshot with another contract id for the first
// singleton template: the index holds a stale instance and misses the live one.
func decodedGenesisSnapshotWithAnotherFirstSingleton(t *testing.T, ledger cantonclienttest.CoreContractLedger, replayNodes ...cantonclienttest.CoreContractEvent) []cantonclient.CreatedCoreContract {
	t.Helper()
	snapshot := decodedGenesisSnapshot(t, ledger, replayNodes...)
	snapshot[0] = ledger.DecodeCreated(t, decodedSingletonEvent(testGenesisSerialBase+50, singletonTemplates[0]))
	return snapshot
}

func differenceCount(kind SnapshotDifferenceKind) float64 {
	return testutil.ToFloat64(resnapshotDifferencesCounter.WithLabelValues(kind.String()))
}

func TestWriterSuspendsOnADriftFoundByAnEarlyEndedResnapshot(t *testing.T) {
	ledger := testDecodingLedger()
	heldNode := decodedReplayNodeEvent(1, "0")
	nodeAfterTheBootstrapFullReadEnd := decodedReplayNodeEvent(2, "a")
	nodeMissingFromTheIndex := decodedReplayNodeEvent(3, "b")
	receivedEntryCountOfOneNode := len(singletonTemplates) + 1
	testCases := []struct {
		name                     string
		bootstrap                func(t *testing.T) fakeSnapshotResponse
		earlyEndedResnapshot     func(t *testing.T) fakeSnapshotResponse
		replacement              func(t *testing.T) fakeSnapshotResponse
		expectedMissingFromIndex float64
		expectedStaleInIndex     float64
		expectedFinalStatus      ServiceReadinessStatus
	}{
		{
			name: "full index, received replay node missing from the index",
			bootstrap: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, heldNode)}
			},
			earlyEndedResnapshot: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, nodeMissingFromTheIndex, heldNode),
					fullReadEntryCount: receivedEntryCountOfOneNode, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling}
			},
			replacement: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, nodeMissingFromTheIndex, heldNode)}
			},
			expectedMissingFromIndex: 1,
			expectedFinalStatus:      ServiceReadinessStatusReady,
		},
		{
			name: "full index, singleton stale in the index",
			bootstrap: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, heldNode)}
			},
			earlyEndedResnapshot: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshotWithAnotherFirstSingleton(t, ledger, heldNode),
					fullReadEntryCount: receivedEntryCountOfOneNode, fullReadEnd: cantonclient.ReplayNodeTruncationFullReadDeadline}
			},
			replacement: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshotWithAnotherFirstSingleton(t, ledger, heldNode)}
			},
			expectedMissingFromIndex: 1,
			expectedStaleInIndex:     1,
			expectedFinalStatus:      ServiceReadinessStatusReady,
		},
		{
			name: "index of an early full read end, singleton stale in the index",
			bootstrap: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, heldNode, nodeAfterTheBootstrapFullReadEnd),
					fullReadEntryCount: receivedEntryCountOfOneNode, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling}
			},
			earlyEndedResnapshot: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshotWithAnotherFirstSingleton(t, ledger, heldNode, nodeAfterTheBootstrapFullReadEnd),
					fullReadEntryCount: receivedEntryCountOfOneNode, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling}
			},
			replacement: func(t *testing.T) fakeSnapshotResponse {
				return fakeSnapshotResponse{contracts: decodedGenesisSnapshotWithAnotherFirstSingleton(t, ledger, heldNode, nodeAfterTheBootstrapFullReadEnd),
					fullReadEntryCount: receivedEntryCountOfOneNode, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling}
			},
			expectedMissingFromIndex: 1,
			expectedStaleInIndex:     1,
			expectedFinalStatus:      ServiceReadinessStatusReadyFullReadEndedEarly,
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			replacementGate := make(chan struct{})
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{testCase.bootstrap(t), testCase.earlyEndedResnapshot(t), testCase.replacement(t)},
				snapshotReadGates: []chan struct{}{nil, nil, replacementGate},
			}
			timing := testWriterTiming()
			timing.ResnapshotInterval = 20 * time.Millisecond
			timing.RebuildInitialDelay = time.Hour
			timing.RebuildMaxDelay = time.Hour
			rebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
			missingBefore := differenceCount(SnapshotDifferenceMissingFromIndex)
			staleBefore := differenceCount(SnapshotDifferenceStaleInIndex)
			served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)

			requireEventuallyServiceStatus(t, served, "index_resnapshot_difference")
			_, err := served.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
			requireIndexNotReady(t, err, IndexReadinessResnapshotDifference)
			require.Equal(t, missingBefore+testCase.expectedMissingFromIndex, differenceCount(SnapshotDifferenceMissingFromIndex))
			require.Equal(t, staleBefore+testCase.expectedStaleInIndex, differenceCount(SnapshotDifferenceStaleInIndex))

			close(replacementGate)
			requireEventuallyServiceStatus(t, served, testCase.expectedFinalStatus)
			require.NoError(t, stop())
			require.Equal(t, rebuildsBefore+1, rebuildCount(IndexRebuildReasonResnapshotDifference))
		})
	}
}

func TestWriterKeepsAnEarlyEndIndexWhenAnEarlyEndedResnapshotFindsNoDrift(t *testing.T) {
	ledger := testDecodingLedger()
	heldNode := decodedReplayNodeEvent(1, "0")
	nodeAfterTheBootstrapFullReadEnd := decodedReplayNodeEvent(2, "a")
	// The resnapshot receives a node past the bootstrap full read end; an early-end index skips the received-node check.
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: decodedGenesisSnapshot(t, ledger, heldNode, nodeAfterTheBootstrapFullReadEnd),
				fullReadEntryCount: len(singletonTemplates) + 1, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling},
			{contracts: decodedGenesisSnapshot(t, ledger, nodeAfterTheBootstrapFullReadEnd, heldNode),
				fullReadEntryCount: len(singletonTemplates) + 2, fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling},
		},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 5 * time.Millisecond
	rebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	missingBefore := differenceCount(SnapshotDifferenceMissingFromIndex)
	served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 4
	}, 5*time.Second, time.Millisecond)
	require.Equal(t, ServiceReadinessStatusReadyFullReadEndedEarly, served.ServiceReadiness().Status())
	require.NoError(t, stop())
	require.Equal(t, rebuildsBefore, rebuildCount(IndexRebuildReasonResnapshotDifference))
	require.Equal(t, missingBefore, differenceCount(SnapshotDifferenceMissingFromIndex))
}

func TestWriterReportsEveryCauseOfAnEarlyFullReadEndAboveTheReplayNodeLimit(t *testing.T) {
	ledger := testDecodingLedger()
	replayNodes := decodedReplayNodesAboveTheSnapshotLimit()
	snapshot := decodedGenesisSnapshot(t, ledger, replayNodes...)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: snapshot, fullReadEntryCount: len(snapshot),
			fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 5 * time.Millisecond
	entryCeilingBefore := snapshotTruncationCount(cantonclient.ReplayNodeTruncationEntryCeiling)
	replayNodeLimitBefore := snapshotTruncationCount(cantonclient.ReplayNodeTruncationReplayNodeLimit)
	observedCore, observedLogs := observer.New(zapcore.WarnLevel)
	served, err := NewServedIndex(time.Minute)
	require.NoError(t, err)
	stop := runTestWriterOnWithLogger(t, reader, served, testReplayNodeLimitByteCapBytes, timing, zap.New(observedCore))
	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 3
	}, 5*time.Second, time.Millisecond)
	require.NoError(t, stop())

	status, _ := served.IndexStatus()
	require.True(t, status.BootstrapFullReadEndedEarly)
	require.Equal(t, IndexReadinessFullReadEndedEarly, status.Readiness)
	require.GreaterOrEqual(t, snapshotTruncationCount(cantonclient.ReplayNodeTruncationEntryCeiling), entryCeilingBefore+2, "bootstrap and resnapshot")
	require.GreaterOrEqual(t, snapshotTruncationCount(cantonclient.ReplayNodeTruncationReplayNodeLimit), replayNodeLimitBefore+2, "bootstrap and resnapshot")

	expectedCauses := []interface{}{cantonclient.ReplayNodeTruncationEntryCeiling.String(), cantonclient.ReplayNodeTruncationReplayNodeLimit.String()}
	for _, message := range []string{logMessageBootstrapFullReadEndedEarly, logMessageResnapshotFullReadEndedEarly} {
		entries := observedLogs.FilterMessage(message).All()
		require.NotEmpty(t, entries, message)
		require.Equal(t, expectedCauses, entries[0].ContextMap()["causes"], message)
	}
}

func TestRecordResnapshotOutcomeCountsAConversionFailureOfAnEarlyEndedRead(t *testing.T) {
	fullReadProbe := newEarlyFullReadEndTestIndex(t).freezeForResnapshot()
	conversionErr := fmt.Errorf("cantondisclosure: snapshot at offset %d: %w", testBootstrapOffset, ErrDuplicateCreate)
	outcome := decideResnapshotOutcome(fullReadProbe, convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationEntryCeiling, conversionErr: conversionErr})
	require.Equal(t, resnapshotOutcomeRebuild, outcome.kind)
	require.Equal(t, IndexRebuildReasonResnapshotDifference, outcome.rebuildReason)

	observedCore, observedLogs := observer.New(zapcore.WarnLevel)
	writer := &CoreContractIndexWriter{logger: zap.New(observedCore)}
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
	writer.recordResnapshotOutcome(testBootstrapOffset, outcome, []cantonclient.ReplayNodeTruncation{cantonclient.ReplayNodeTruncationEntryCeiling})
	require.Equal(t, failuresBefore+1, testutil.ToFloat64(resnapshotFailuresCounter))
	failureEntries := observedLogs.FilterMessage(logMessageResnapshotComparisonFailed).All()
	require.Len(t, failureEntries, 1)
	require.Equal(t, zapcore.ErrorLevel, failureEntries[0].Level)
	require.Equal(t, cantonclient.ReplayNodeTruncationEntryCeiling.String(), failureEntries[0].ContextMap()["truncation"])
}

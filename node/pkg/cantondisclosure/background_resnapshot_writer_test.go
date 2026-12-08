package cantondisclosure

import (
	"testing"
	"time"

	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
)

func requireEventuallySnapshotReads(t *testing.T, reader *fakeCoreContractLedgerReader, expectedSnapshotReads int) {
	t.Helper()
	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads == expectedSnapshotReads
	}, 5*time.Second, time.Millisecond, "snapshot reads %d", expectedSnapshotReads)
}

func requireReadinessStaysReadyFor(t *testing.T, served *ServedIndex, duration time.Duration) {
	t.Helper()
	sampledUntil := time.Now().Add(duration)
	requireReadinessStaysReadyUntil(t, served, func() bool { return time.Now().After(sampledUntil) })
}

func TestWriterAppliesAdvancesDuringAGatedResnapshotRead(t *testing.T) {
	ledger := testDecodingLedger()
	frozenNode := decodedReplayNodeEvent(1, "a")
	nodeCreatedAfterTheFreeze := decodedReplayNodeEvent(2, "a")
	stateAtTheFreeze := fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, frozenNode)}
	comparisonGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:           testBootstrapOffset,
		snapshotResponses:   []fakeSnapshotResponse{stateAtTheFreeze, stateAtTheFreeze, {contracts: decodedGenesisSnapshot(t, ledger, nodeCreatedAfterTheFreeze)}},
		snapshotReadGates:   []chan struct{}{nil, comparisonGate},
		subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	// The lag starts 1 s below the minimum bound, so a loop that stops for 1 s fails the readiness.
	clockSkew := minLedgerLagBound - time.Second
	served, err := newServedIndexWithClock(minLedgerLagBound, func() time.Time { return time.Now().Add(clockSkew) })
	require.NoError(t, err)
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	resnapshotDifferenceRebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	stop := runTestWriterOn(t, reader, served, testLargeIndexByteCap, timing)
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReady)
	requireEventuallySnapshotReads(t, reader, 2)

	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeTransaction(t, testBootstrapOffset, testBootstrapOffset+2,
		cantonclienttest.Archived(frozenNode), cantonclienttest.Created(nodeCreatedAfterTheFreeze))
	requireReadinessStaysReadyUntil(t, served, func() bool {
		status, _ := served.IndexStatus()
		return status.Offset == testBootstrapOffset+2 && served.LedgerOffsetsBehind() == 0
	})
	requireReadinessStaysReadyFor(t, served, 2*time.Second)
	require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset}, reader.recordedSnapshotOffsets(), "the comparison reads at the frozen offset")

	close(comparisonGate)
	requireReadinessStaysReadyUntil(t, served, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 3
	})
	require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset, testBootstrapOffset + 2}, reader.recordedSnapshotOffsets()[:3])
	result, err := served.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
	require.NoError(t, err)
	require.Equal(t, testContractIDHex(2), result.Contract().ContractID().String())
	require.NoError(t, stop())
	require.Equal(t, resnapshotDifferenceRebuildsBefore, rebuildCount(IndexRebuildReasonResnapshotDifference))
	require.Equal(t, []int64{testBootstrapOffset}, reader.recordedSubscribeBeginOffsets())
}

func TestWriterSuspendsOnAResnapshotDifferenceFoundAfterLaterAdvances(t *testing.T) {
	ledger := testDecodingLedger()
	frozenNode := decodedReplayNodeEvent(1, "a")
	testCases := []struct {
		name                   string
		snapshotAtTheFreeze    func(t *testing.T) fakeSnapshotResponse
		expectedDifferenceKind SnapshotDifferenceKind
	}{
		{name: "contract stale in the index", snapshotAtTheFreeze: func(t *testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger)}
		}, expectedDifferenceKind: SnapshotDifferenceStaleInIndex},
		{name: "contract missing from the index", snapshotAtTheFreeze: func(t *testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, ledger, frozenNode, decodedReplayNodeEvent(3, "b"))}
		}, expectedDifferenceKind: SnapshotDifferenceMissingFromIndex},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			comparisonGate := make(chan struct{})
			replacementGate := make(chan struct{})
			advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd: testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{
					{contracts: decodedGenesisSnapshot(t, ledger, frozenNode)},
					testCase.snapshotAtTheFreeze(t),
					{contracts: decodedGenesisSnapshot(t, ledger, frozenNode)},
				},
				snapshotReadGates:   []chan struct{}{nil, comparisonGate, replacementGate},
				subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
			}
			timing := testWriterTiming()
			timing.ResnapshotInterval = 20 * time.Millisecond
			timing.RebuildInitialDelay = time.Hour
			timing.RebuildMaxDelay = time.Hour
			rebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
			differencesBefore := testutil.ToFloat64(resnapshotDifferencesCounter.WithLabelValues(testCase.expectedDifferenceKind.String()))
			served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
			requireEventuallySnapshotReads(t, reader, 2)

			reader.setLedgerEndTwoOffsetsPastBootstrap()
			advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
			requireEventuallyIndexOffset(t, served, testBootstrapOffset+2)
			require.Equal(t, ServiceReadinessStatusReady, served.ServiceReadiness().Status())

			close(comparisonGate)
			requireEventuallyServiceStatus(t, served, "index_resnapshot_difference")
			requireEventuallySnapshotReads(t, reader, 3)
			status, _ := served.IndexStatus()
			require.Equal(t, testBootstrapOffset+2, status.Offset)
			_, err := served.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
			requireIndexNotReady(t, err, IndexReadinessResnapshotDifference)

			close(replacementGate)
			requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReady)
			require.NoError(t, stop())
			require.Equal(t, rebuildsBefore+1, rebuildCount(IndexRebuildReasonResnapshotDifference))
			require.Equal(t, differencesBefore+1, testutil.ToFloat64(resnapshotDifferencesCounter.WithLabelValues(testCase.expectedDifferenceKind.String())))
			require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset, testBootstrapOffset + 2}, reader.recordedSnapshotOffsets()[:3])
		})
	}
}

func TestWriterAppliesAdvancesDuringAGatedFullReadOfAnEarlyEndIndex(t *testing.T) {
	ledger := testDecodingLedger()
	fullSnapshot := decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "0"), decodedReplayNodeEvent(2, "a"))
	fullReadGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: fullSnapshot, fullReadEntryCount: len(singletonTemplates) + 1, fullReadEnd: cantonclient.ReplayNodeTruncationFullReadDeadline},
			{contracts: fullSnapshot},
		},
		snapshotReadGates:   []chan struct{}{nil, fullReadGate},
		subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	fullReadCompletedRebuildsBefore := rebuildCount(IndexRebuildReasonFullReadCompleted)
	served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReadyFullReadEndedEarly)
	requireEventuallySnapshotReads(t, reader, 2)

	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
	requireReadinessStaysReadyUntil(t, served, func() bool {
		status, _ := served.IndexStatus()
		return status.Offset == testBootstrapOffset+2 && served.LedgerOffsetsBehind() == 0
	})
	require.Equal(t, ServiceReadinessStatusReadyFullReadEndedEarly, served.ServiceReadiness().Status())

	close(fullReadGate)
	requireReadinessStaysReadyUntil(t, served, func() bool { return served.ServiceReadiness().Status() == ServiceReadinessStatusReady })
	require.NoError(t, stop())
	require.Equal(t, fullReadCompletedRebuildsBefore+1, rebuildCount(IndexRebuildReasonFullReadCompleted))
	require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset, testBootstrapOffset + 2}, reader.recordedSnapshotOffsets()[:3])
}

func TestWriterRetriesAFailedResnapshotReadAtTheNextTick(t *testing.T) {
	ledger := testDecodingLedger()
	testCases := []struct {
		name    string
		readErr error
	}{
		{name: "pruned offset", readErr: status.Error(codes.FailedPrecondition, "PARTICIPANT_PRUNED_DATA_ACCESSED(9,0): pruned")},
		{name: "unavailable", readErr: status.Error(codes.Unavailable, "down")},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			failedReadGate := make(chan struct{})
			// The retry read waits until the writer stops.
			retryReadGate := make(chan struct{})
			advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd: testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{
					{contracts: decodedGenesisSnapshot(t, ledger)},
					{err: testCase.readErr},
					{contracts: decodedGenesisSnapshot(t, ledger)},
				},
				snapshotReadGates:   []chan struct{}{nil, failedReadGate, retryReadGate},
				subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
			}
			timing := testWriterTiming()
			timing.ResnapshotInterval = 20 * time.Millisecond
			failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
			prunedRebuildsBefore := rebuildCount(IndexRebuildReasonPrunedOffset)
			served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
			requireEventuallySnapshotReads(t, reader, 2)
			reader.setLedgerEndTwoOffsetsPastBootstrap()
			advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
			requireEventuallyIndexOffset(t, served, testBootstrapOffset+2)

			close(failedReadGate)
			requireEventuallySnapshotReads(t, reader, 3)
			require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset, testBootstrapOffset + 2}, reader.recordedSnapshotOffsets())
			require.Equal(t, failuresBefore+1, testutil.ToFloat64(resnapshotFailuresCounter))
			require.Equal(t, ServiceReadinessStatusReady, served.ServiceReadiness().Status())

			require.NoError(t, stop())
			require.Equal(t, failuresBefore+1, testutil.ToFloat64(resnapshotFailuresCounter), "a cancelled read counts no failure")
			require.Equal(t, prunedRebuildsBefore, rebuildCount(IndexRebuildReasonPrunedOffset))
			require.Equal(t, []int64{testBootstrapOffset}, reader.recordedSubscribeBeginOffsets())
		})
	}
}

func TestWriterRunsOneResnapshotComparisonAtATime(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:           testBootstrapOffset,
		snapshotResponses:   []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger)}},
		snapshotReadGates:   []chan struct{}{nil, comparisonGate},
		subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 2 * time.Millisecond
	served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	requireEventuallySnapshotReads(t, reader, 2)
	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
	requireEventuallyIndexOffset(t, served, testBootstrapOffset+2)
	<-time.After(50 * timing.ResnapshotInterval)
	snapshotReads, _ := reader.callCounts()
	require.Equal(t, 2, snapshotReads, "ticks during a comparison start no second read")

	close(comparisonGate)
	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 4
	}, 5*time.Second, time.Millisecond)
	require.NoError(t, stop())
	require.Equal(t, 1, reader.recordedMaxRunningSnapshotReads())
}

func TestWriterStopsARunningResnapshotComparisonAtTheEndOfRun(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:         testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger)}},
		snapshotReadGates: []chan struct{}{nil, comparisonGate},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
	_, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	requireEventuallySnapshotReads(t, reader, 2)
	require.NoError(t, stop())
	reader.mutex.Lock()
	runningSnapshotReads := reader.runningSnapshotReads
	reader.mutex.Unlock()
	require.Zero(t, runningSnapshotReads, "Run returns after the comparison read ends")
	require.Equal(t, failuresBefore, testutil.ToFloat64(resnapshotFailuresCounter))
}

func TestWriterStartsAByteCapRetryDuringAResnapshotComparison(t *testing.T) {
	ledger := testDecodingLedger()
	const byteCapBytes = int64(20_000)
	oversizedNode := decodedReplayNodeEvent(1, "")
	oversizedNode.CreatedEventBlob = testBlob(1, int(byteCapBytes))
	comparisonGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		// A cancelled read returns its ctx error before it takes a response.
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: decodedGenesisSnapshot(t, ledger)},
			{contracts: decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(2, ""))},
		},
		snapshotReadGates:   []chan struct{}{nil, comparisonGate},
		subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	byteCapRetriesBefore := rebuildCount(IndexRebuildReasonByteCapRetry)
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
	served, stop := runTestWriter(t, reader, byteCapBytes, timing)
	requireEventuallySnapshotReads(t, reader, 2)

	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeTransaction(t, testBootstrapOffset, testBootstrapOffset+2, cantonclienttest.Created(oversizedNode))
	requireEventuallySnapshotReads(t, reader, 3)
	requireReadinessStaysReadyUntil(t, served, func() bool { return served.ServiceReadiness().Status() == ServiceReadinessStatusReady })
	result, err := served.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
	require.NoError(t, err)
	require.Equal(t, testContractIDHex(2), result.Contract().ContractID().String())
	require.NoError(t, stop())
	require.Equal(t, byteCapRetriesBefore+1, rebuildCount(IndexRebuildReasonByteCapRetry))
	require.Equal(t, failuresBefore, testutil.ToFloat64(resnapshotFailuresCounter), "the cancelled comparison counts no failure")
	require.Equal(t, []int64{testBootstrapOffset, testBootstrapOffset, testBootstrapOffset + 2}, reader.recordedSnapshotOffsets()[:3])
}

func TestWriterStartsARehostReplacementDuringAResnapshotComparison(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	replacementGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		// A cancelled read returns its ctx error before it takes a response.
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, ""))},
			{contracts: decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(2, ""))},
		},
		snapshotReadGates:      []chan struct{}{nil, comparisonGate, replacementGate},
		gatedReadsIgnoreCancel: true,
		subscriptionScripts:    []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	rehostRebuildsBefore := rebuildCount(IndexRebuildReasonReadPartyRehosted)
	resnapshotDifferenceRebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
	served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	requireEventuallySnapshotReads(t, reader, 2)

	reader.setReadPartyHosting(true, nil)
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReadPartyNotHosted)
	reader.setReadPartyHosting(false, nil)
	requireEventuallySnapshotReads(t, reader, 3)
	// The cancelled comparison read still waits at its gate; the writer applies advances meanwhile.
	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
	requireEventuallyIndexOffset(t, served, testBootstrapOffset+2)

	close(comparisonGate)
	close(replacementGate)
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReady)
	result, err := served.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
	require.NoError(t, err)
	require.Equal(t, testContractIDHex(2), result.Contract().ContractID().String())
	require.NoError(t, stop())
	require.Equal(t, rehostRebuildsBefore+1, rebuildCount(IndexRebuildReasonReadPartyRehosted))
	require.Equal(t, resnapshotDifferenceRebuildsBefore, rebuildCount(IndexRebuildReasonResnapshotDifference))
	require.Equal(t, failuresBefore, testutil.ToFloat64(resnapshotFailuresCounter))
}

func TestWriterDropsTheResnapshotComparisonOfARefusedUpdate(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	advanceFeed := make(chan cantonclient.CoreContractLedgerAdvance)
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		// A cancelled read returns its ctx error before it takes a response.
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, ""))},
			{contracts: decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, ""))},
		},
		snapshotReadGates:   []chan struct{}{nil, comparisonGate},
		subscriptionScripts: []fakeSubscriptionScript{{advanceFeed: advanceFeed}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	refusedRebuildsBefore := rebuildCount(IndexRebuildReasonIndexUpdateRefused)
	resnapshotDifferenceRebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)
	served, stop := runTestWriter(t, reader, testLargeIndexByteCap, timing)
	requireEventuallySnapshotReads(t, reader, 2)

	reader.setLedgerEndTwoOffsetsPastBootstrap()
	advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+2)
	advanceFeed <- ledger.DecodeOffsetCheckpoint(t, testBootstrapOffset, testBootstrapOffset+1)
	requireEventuallySnapshotReads(t, reader, 3)
	require.Equal(t, testBootstrapOffset+2, reader.recordedSnapshotOffsets()[2], "the rebuild reads at the ledger end")
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReady)
	require.NoError(t, stop())
	require.Equal(t, refusedRebuildsBefore+1, rebuildCount(IndexRebuildReasonIndexUpdateRefused))
	require.Equal(t, resnapshotDifferenceRebuildsBefore, rebuildCount(IndexRebuildReasonResnapshotDifference))
	require.Equal(t, failuresBefore, testutil.ToFloat64(resnapshotFailuresCounter))
	close(comparisonGate)
}

func TestWriterAppliesAResnapshotOutcomeBeforeTheResubscribe(t *testing.T) {
	ledger := testDecodingLedger()
	staleNode := decodedReplayNodeEvent(1, "")
	streamFailureGate := make(chan struct{})
	comparisonGate := make(chan struct{})
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd: testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{
			{contracts: decodedGenesisSnapshot(t, ledger, staleNode)},
			{contracts: decodedGenesisSnapshot(t, ledger)},
			{contracts: decodedGenesisSnapshot(t, ledger)},
		},
		snapshotReadGates: []chan struct{}{nil, comparisonGate},
		subscriptionScripts: []fakeSubscriptionScript{
			{finalErr: status.Error(codes.Unavailable, "connection reset"), finalErrGate: streamFailureGate},
		},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	timing.ReconnectInitialDelay = time.Second
	timing.ReconnectMaxDelay = time.Second
	timing.RebuildInitialDelay = time.Hour
	timing.RebuildMaxDelay = time.Hour
	rebuildsBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	served, err := NewServedIndex(time.Minute)
	require.NoError(t, err)
	indexReadinessAtResubscribe := make(chan IndexReadiness, 1)
	reader.onSubscribe = func(subscribeCount int) {
		if subscribeCount == 2 {
			indexReadinessAtResubscribe <- served.ServiceReadiness().IndexReadiness
		}
	}
	stop := runTestWriterOn(t, reader, served, testLargeIndexByteCap, timing)
	requireEventuallySnapshotReads(t, reader, 2)

	close(streamFailureGate)
	require.Eventually(t, func() bool { return !served.ServiceReadiness().StreamConnected }, 5*time.Second, time.Millisecond, "the writer sees the stream failure during the comparison")
	close(comparisonGate)
	select {
	case indexReadiness := <-indexReadinessAtResubscribe:
		require.Equal(t, IndexReadinessResnapshotDifference, indexReadiness, "the outcome applies before the resubscribe")
	case <-time.After(5 * time.Second):
		t.Fatal("the writer did not resubscribe")
	}
	requireEventuallyServiceStatus(t, served, ServiceReadinessStatusReady)
	require.NoError(t, stop())
	require.Equal(t, rebuildsBefore+1, rebuildCount(IndexRebuildReasonResnapshotDifference))
}

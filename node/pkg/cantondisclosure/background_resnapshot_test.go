package cantondisclosure

import (
	"context"
	"fmt"
	"slices"
	"testing"
	"time"

	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

func TestFreezeForResnapshotKeepsTheStateAtTheFrozenOffset(t *testing.T) {
	frozenNode := newTestReplayNodeContract(t, 1, testNamespace, "a", testReplayNodeBlobBytes)
	nodeCreatedAfterTheFreeze := newTestReplayNodeContract(t, 2, testNamespace, "a", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap, frozenNode)

	frozen := index.freezeForResnapshot()
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1, []coreContractIndexUpdate{archivedIndexUpdate(frozenNode), createdIndexUpdate(nodeCreatedAfterTheFreeze)}))

	require.Equal(t, frozenResnapshotVariantComparableState, frozen.variant)
	require.Equal(t, testBootstrapOffset, frozen.offset)
	require.Equal(t, testPartyID(t, testGuardianGovernance), frozen.guardianGovernance)
	require.Len(t, frozen.liveContractsByID, len(singletonTemplates)+1)
	frozenCopy, isFrozen := frozen.liveContractsByID[frozenNode.contractID]
	require.True(t, isFrozen, "an archive after the freeze leaves the frozen copy")
	require.True(t, frozenCopy.hasEqualContent(frozenNode))
	_, isCreatedAfter := frozen.liveContractsByID[nodeCreatedAfterTheFreeze.contractID]
	require.False(t, isCreatedAfter, "a create after the freeze stays out of the frozen copy")
	require.Equal(t, testBootstrapOffset+1, index.Status().Offset)
}

func TestFreezeForResnapshotVariants(t *testing.T) {
	node := newTestReplayNodeContract(t, 1, testNamespace, "a", testReplayNodeBlobBytes)
	bootstrappedIndexOf := func(t *testing.T, replayNodeTruncation cantonclient.ReplayNodeTruncation) *CoreContractIndex {
		index := newTestIndex(t, testLargeIndexByteCap)
		require.NoError(t, index.applyBootstrapSnapshot(testBootstrapOffset, append(testGenesisSingletons(t), node), replayNodeTruncation))
		return index
	}
	testCases := []struct {
		name            string
		index           func(t *testing.T) *CoreContractIndex
		expectPanic     bool
		expectedVariant frozenResnapshotVariant
	}{
		{name: "full index", index: func(t *testing.T) *CoreContractIndex {
			return bootstrappedIndexOf(t, cantonclient.ReplayNodeTruncationNone)
		}, expectedVariant: frozenResnapshotVariantComparableState},
		{name: "bootstrap full read ended at the entry ceiling", index: func(t *testing.T) *CoreContractIndex {
			return bootstrappedIndexOf(t, cantonclient.ReplayNodeTruncationEntryCeiling)
		}, expectedVariant: frozenResnapshotVariantFullReadProbe},
		{name: "bootstrap full read ended at the deadline", index: func(t *testing.T) *CoreContractIndex {
			return bootstrappedIndexOf(t, cantonclient.ReplayNodeTruncationFullReadDeadline)
		}, expectedVariant: frozenResnapshotVariantFullReadProbe},
		{name: "replay node create skipped at the byte cap", index: func(t *testing.T) *CoreContractIndex {
			return bootstrappedIndexOf(t, cantonclient.ReplayNodeTruncationReplayNodeLimit)
		}, expectPanic: true},
		{name: "awaiting bootstrap", index: func(t *testing.T) *CoreContractIndex {
			return newTestIndex(t, testLargeIndexByteCap)
		}, expectPanic: true},
		{name: "inconsistent", index: func(t *testing.T) *CoreContractIndex {
			index := bootstrappedIndexOf(t, cantonclient.ReplayNodeTruncationNone)
			require.ErrorIs(t, index.applyTransactionUpdates(testBootstrapOffset+1, []coreContractIndexUpdate{createdIndexUpdate(node)}), ErrDuplicateCreate)
			return index
		}, expectPanic: true},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := testCase.index(t)
			if testCase.expectPanic {
				require.Panics(t, func() { index.freezeForResnapshot() })
				return
			}
			frozen := index.freezeForResnapshot()
			require.Equal(t, testCase.expectedVariant, frozen.variant)
			require.Equal(t, testBootstrapOffset, frozen.offset)
			require.Len(t, frozen.liveSingletonsByID, len(singletonTemplates))
			for _, singleton := range testGenesisSingletons(t) {
				frozenSingleton, isFrozen := frozen.liveSingletonsByID[singleton.contractID]
				require.True(t, isFrozen)
				require.True(t, frozenSingleton.hasEqualContent(singleton))
			}
			if testCase.expectedVariant == frozenResnapshotVariantFullReadProbe {
				require.Nil(t, frozen.liveContractsByID, "a full read probe copies the singletons only")
				return
			}
			require.Len(t, frozen.liveContractsByID, index.Status().LiveContractCount)
		})
	}
}

func TestDecideResnapshotOutcome(t *testing.T) {
	frozenNode := newTestReplayNodeContract(t, 1, testNamespace, "a", testReplayNodeBlobBytes)
	nodeWithOtherBlob := frozenNode
	nodeWithOtherBlob.createdEventBlob = testBlob(9, testReplayNodeBlobBytes)
	otherNode := newTestReplayNodeContract(t, 2, testNamespace, "b", testReplayNodeBlobBytes)
	comparableFrozenState := newBootstrappedTestIndex(t, testLargeIndexByteCap, frozenNode).freezeForResnapshot()
	fullReadProbe := newEarlyFullReadEndTestIndex(t, frozenNode).freezeForResnapshot()
	snapshotOf := func(contracts ...IndexedCoreContract) convertedResnapshotRead {
		return convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationNone, contracts: append(testGenesisSingletons(t), contracts...)}
	}
	earlyEndedSnapshotOf := func(fullReadEnd cantonclient.ReplayNodeTruncation, singletons []IndexedCoreContract, replayNodes ...IndexedCoreContract) convertedResnapshotRead {
		return convertedResnapshotRead{replayNodeTruncation: fullReadEnd, contracts: append(slices.Clone(singletons), replayNodes...)}
	}
	genesisSingletons := testGenesisSingletons(t)
	singletonsWithAnotherFirstInstance := testGenesisSingletons(t)
	singletonsWithAnotherFirstInstance[0] = newTestSingletonContract(t, testGenesisSerialBase+50, singletonTemplates[0], testSingletonBlobBytes)
	singletonsWithAnotherFirstBlob := testGenesisSingletons(t)
	singletonsWithAnotherFirstBlob[0].createdEventBlob = testBlob(7, testSingletonBlobBytes)
	singletonsWithoutTheLast := testGenesisSingletons(t)[:len(singletonTemplates)-1]
	entryCeiling := cantonclient.ReplayNodeTruncationEntryCeiling
	fullReadDeadline := cantonclient.ReplayNodeTruncationFullReadDeadline
	conversionErr := fmt.Errorf("cantondisclosure: snapshot at offset %d: %w", testBootstrapOffset, ErrDuplicateCreate)
	testCases := []struct {
		name                     string
		frozen                   frozenResnapshotState
		snapshot                 convertedResnapshotRead
		expectedKind             resnapshotOutcomeKind
		expectedReason           IndexRebuildReason
		expectedErr              error
		expectComparison         bool
		expectedContentMismatch  int
		expectedMissingFromIndex int
		expectedStaleInIndex     int
	}{
		{name: "full read probe ends early at the entry ceiling with equal singletons", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons, frozenNode), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "full read probe ends early at the deadline with equal singletons", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(fullReadDeadline, genesisSingletons), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "full read probe ends early with a received node that the index lacks", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons, otherNode), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "full read probe ends early with a singleton missing from the index", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(entryCeiling, singletonsWithAnotherFirstInstance), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedMissingFromIndex: 1, expectedStaleInIndex: 1},
		{name: "full read probe ends early with a singleton stale in the index", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(fullReadDeadline, singletonsWithoutTheLast), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedStaleInIndex: 1},
		{name: "full read probe ends early with a singleton content mismatch", frozen: fullReadProbe,
			snapshot: earlyEndedSnapshotOf(entryCeiling, singletonsWithAnotherFirstBlob), expectedKind: resnapshotOutcomeNoAction,
			expectComparison: true, expectedContentMismatch: 1},
		{name: "comparison read ends early with equal singletons and a held node", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(fullReadDeadline, genesisSingletons, frozenNode), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "comparison read ends early before the held node", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "comparison read ends early with a received node missing from the index", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons, otherNode), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedMissingFromIndex: 1},
		{name: "comparison read ends early with a received node content mismatch", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons, nodeWithOtherBlob), expectedKind: resnapshotOutcomeNoAction,
			expectComparison: true, expectedContentMismatch: 1},
		{name: "comparison read ends early with a singleton stale in the index", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(fullReadDeadline, singletonsWithoutTheLast, frozenNode), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedStaleInIndex: 1},
		{name: "comparison read ends early and repeats a contract id", frozen: comparableFrozenState,
			snapshot: earlyEndedSnapshotOf(entryCeiling, genesisSingletons, frozenNode, frozenNode), expectedKind: resnapshotOutcomeRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectedErr: ErrSnapshotRepeatsContractID},
		{name: "early-ended snapshot conversion fails", frozen: fullReadProbe,
			snapshot:     convertedResnapshotRead{replayNodeTruncation: entryCeiling, conversionErr: conversionErr},
			expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonResnapshotDifference, expectedErr: ErrDuplicateCreate},
		{name: "full read probe completes", frozen: fullReadProbe,
			snapshot: convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationNone}, expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonFullReadCompleted},
		{name: "full read probe completes above the replay node limit", frozen: fullReadProbe,
			snapshot: convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationReplayNodeLimit}, expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonFullReadCompleted},
		{name: "snapshot above the replay node limit", frozen: comparableFrozenState,
			snapshot: convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationReplayNodeLimit}, expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonSnapshotReplayNodeLimit},
		{name: "snapshot conversion fails", frozen: comparableFrozenState,
			snapshot:     convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationNone, conversionErr: conversionErr},
			expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonResnapshotDifference, expectedErr: ErrDuplicateCreate},
		{name: "snapshot repeats a contract id", frozen: comparableFrozenState, snapshot: snapshotOf(frozenNode, frozenNode),
			expectedKind: resnapshotOutcomeRebuild, expectedReason: IndexRebuildReasonResnapshotDifference, expectedErr: ErrSnapshotRepeatsContractID},
		{name: "snapshot matches", frozen: comparableFrozenState, snapshot: snapshotOf(frozenNode), expectedKind: resnapshotOutcomeNoAction, expectComparison: true},
		{name: "content mismatch only", frozen: comparableFrozenState, snapshot: snapshotOf(nodeWithOtherBlob), expectedKind: resnapshotOutcomeNoAction,
			expectComparison: true, expectedContentMismatch: 1},
		{name: "contract missing from the index", frozen: comparableFrozenState, snapshot: snapshotOf(frozenNode, otherNode), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedMissingFromIndex: 1},
		{name: "contract stale in the index", frozen: comparableFrozenState, snapshot: snapshotOf(), expectedKind: resnapshotOutcomeSuspendAndRebuild,
			expectedReason: IndexRebuildReasonResnapshotDifference, expectComparison: true, expectedStaleInIndex: 1},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			outcome := decideResnapshotOutcome(testCase.frozen, testCase.snapshot)
			require.Equal(t, testCase.expectedKind, outcome.kind)
			require.Equal(t, testCase.expectedReason, outcome.rebuildReason)
			require.Equal(t, testCase.snapshot.replayNodeTruncation, outcome.replayNodeTruncation)
			if testCase.expectedErr == nil {
				require.NoError(t, outcome.err)
			} else {
				require.ErrorIs(t, outcome.err, testCase.expectedErr)
			}
			if !testCase.expectComparison {
				require.Nil(t, outcome.comparison)
				return
			}
			require.NotNil(t, outcome.comparison)
			require.Equal(t, testBootstrapOffset, outcome.comparison.Offset())
			require.Equal(t, testCase.expectedContentMismatch, outcome.comparison.ContentMismatchCount())
			require.Equal(t, testCase.expectedMissingFromIndex, outcome.comparison.MissingFromIndexCount())
			require.Equal(t, testCase.expectedStaleInIndex, outcome.comparison.StaleInIndexCount())
		})
	}
}

func TestDecideResnapshotOutcomeRefusesAMalformedFrozenState(t *testing.T) {
	comparableFrozenState := newBootstrappedTestIndex(t, testLargeIndexByteCap).freezeForResnapshot()
	snapshot := convertedResnapshotRead{replayNodeTruncation: cantonclient.ReplayNodeTruncationNone}
	testCases := []struct {
		name   string
		frozen frozenResnapshotState
	}{
		{name: "unknown variant", frozen: frozenResnapshotState{offset: testBootstrapOffset}},
		{name: "full read probe with live contracts", frozen: frozenResnapshotState{variant: frozenResnapshotVariantFullReadProbe, liveContractsByID: comparableFrozenState.liveContractsByID, liveSingletonsByID: comparableFrozenState.liveSingletonsByID}},
		{name: "full read probe without live singletons", frozen: frozenResnapshotState{variant: frozenResnapshotVariantFullReadProbe}},
		{name: "comparable state without live contracts", frozen: frozenResnapshotState{variant: frozenResnapshotVariantComparableState, liveSingletonsByID: comparableFrozenState.liveSingletonsByID}},
		{name: "comparable state without live singletons", frozen: frozenResnapshotState{variant: frozenResnapshotVariantComparableState, liveContractsByID: comparableFrozenState.liveContractsByID}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			require.Panics(t, func() { decideResnapshotOutcome(testCase.frozen, snapshot) })
		})
	}
	require.Panics(t, func() { rebuildResnapshotOutcome("", nil, cantonclient.ReplayNodeTruncationNone) })
	require.Panics(t, func() {
		suspendAndRebuildResnapshotOutcome(SnapshotComparison{offset: testBootstrapOffset}, cantonclient.ReplayNodeTruncationNone)
	})
	require.Panics(t, func() {
		suspendAndRebuildResnapshotOutcome(SnapshotComparison{offset: testBootstrapOffset, staleInIndexCount: 1}, cantonclient.ReplayNodeTruncationReplayNodeLimit)
	})
}

func TestConvertResnapshotReadConvertsOnlyAComparedSnapshot(t *testing.T) {
	ledger := testDecodingLedger()
	guardianGovernance := testPartyID(t, testGuardianGovernance)
	limit, err := cantonclient.NewReplayNodeSnapshotLimit(16, testLargeIndexByteCap, indexEntryOverheadBytes)
	require.NoError(t, err)
	fullSnapshot, err := cantonclient.CollectActiveCoreContractsForTest(decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "a")), guardianGovernance, limit)
	require.NoError(t, err)
	earlyEndSnapshot, err := cantonclient.CollectActiveCoreContractsWithEarlyFullReadEndForTest(decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "a")), guardianGovernance, limit, len(singletonTemplates), cantonclient.ReplayNodeTruncationEntryCeiling)
	require.NoError(t, err)
	comparableFrozenState := newBootstrappedTestIndex(t, testLargeIndexByteCap).freezeForResnapshot()
	fullReadProbe := newEarlyFullReadEndTestIndex(t).freezeForResnapshot()
	otherGuardianGovernance := comparableFrozenState
	otherGuardianGovernance.guardianGovernance = testPartyID(t, testConsumer)
	testCases := []struct {
		name                  string
		frozen                frozenResnapshotState
		snapshot              cantonclient.ActiveCoreContracts
		expectedContractCount int
		expectConversionErr   bool
	}{
		{name: "comparable state, full snapshot", frozen: comparableFrozenState, snapshot: fullSnapshot, expectedContractCount: len(singletonTemplates) + 1},
		{name: "comparable state, early end", frozen: comparableFrozenState, snapshot: earlyEndSnapshot, expectedContractCount: len(singletonTemplates)},
		{name: "full read probe, full snapshot", frozen: fullReadProbe, snapshot: fullSnapshot},
		{name: "full read probe, early end", frozen: fullReadProbe, snapshot: earlyEndSnapshot, expectedContractCount: len(singletonTemplates)},
		{name: "another guardianGovernance", frozen: otherGuardianGovernance, snapshot: fullSnapshot, expectConversionErr: true},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			converted := convertResnapshotRead(testCase.frozen, testCase.snapshot)
			require.Equal(t, testCase.snapshot.ReplayNodeTruncation(), converted.replayNodeTruncation)
			require.Len(t, converted.contracts, testCase.expectedContractCount)
			require.Equal(t, testCase.expectConversionErr, converted.conversionErr != nil)
		})
	}
}

func newTestLedgerFollowSession(t *testing.T, reader *fakeCoreContractLedgerReader, index *CoreContractIndex) *ledgerFollowSession {
	t.Helper()
	served, clock := newTestServedIndex(t)
	swapTestIndex(served, index, clock)
	writer, err := NewCoreContractIndexWriter(reader, served, testPartyID(t, testGuardianGovernance), testLargeIndexByteCap, testWriterTiming(), zap.NewNop())
	require.NoError(t, err)
	return &ledgerFollowSession{writer: writer, followed: &followedIndex{index: index}}
}

func TestSessionKeepsACancelledComparisonUntilItsGoroutineEnds(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:              testBootstrapOffset,
		snapshotResponses:      []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger)}},
		snapshotReadGates:      []chan struct{}{comparisonGate},
		gatedReadsIgnoreCancel: true,
	}
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
	session := newTestLedgerFollowSession(t, reader, index)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	session.handleResnapshotTick(ctx)
	cancelledComparison := session.comparison
	require.NotNil(t, cancelledComparison)
	requireEventuallySnapshotReads(t, reader, 1)
	require.Equal(t, 1.0, testutil.ToFloat64(resnapshotComparisonRunningGauge))
	session.cancelResnapshotComparison()
	for tickIndex := 0; tickIndex < 3; tickIndex++ {
		session.handleResnapshotTick(ctx)
	}
	require.Same(t, cancelledComparison, session.comparison)
	snapshotReads, _ := reader.callCounts()
	require.Equal(t, 1, snapshotReads, "a cancelled comparison that overruns blocks a second read")

	close(comparisonGate)
	outcome := <-session.resnapshotOutcomes()
	session.applyResnapshotOutcome(ctx, outcome)
	require.Nil(t, session.comparison)
	require.Nil(t, session.replacement)
	require.Equal(t, 0.0, testutil.ToFloat64(resnapshotComparisonRunningGauge))
	require.Equal(t, IndexReadinessReady, index.Status().Readiness)

	session.handleResnapshotTick(ctx)
	require.NotNil(t, session.comparison)
	session.stopResnapshotComparison()
	require.Nil(t, session.comparison)
	require.Equal(t, 1, reader.recordedMaxRunningSnapshotReads())
}

func TestReplacementBuildCancelsTheRunningComparison(t *testing.T) {
	ledger := testDecodingLedger()
	comparisonGate := make(chan struct{})
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:         testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger)}},
		snapshotReadGates: []chan struct{}{comparisonGate},
	}
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
	session := newTestLedgerFollowSession(t, reader, index)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	failuresBefore := testutil.ToFloat64(resnapshotFailuresCounter)

	session.handleResnapshotTick(ctx)
	runningComparison := session.comparison
	require.NotNil(t, runningComparison)
	session.startReplacementBuild(ctx, IndexRebuildReasonReadPartyRehosted)
	require.True(t, runningComparison.canceled)
	require.NotNil(t, session.replacement)
	session.handleResnapshotTick(ctx)
	require.Same(t, runningComparison, session.comparison, "a tick during a replacement starts nothing")

	select {
	case outcome := <-session.resnapshotOutcomes():
		session.applyResnapshotOutcome(ctx, outcome)
	case <-time.After(5 * time.Second):
		t.Fatal("the cancelled comparison sent no outcome")
	}
	require.Nil(t, session.comparison)
	require.Equal(t, IndexReadinessReady, index.Status().Readiness, "the loop drops a superseded outcome")
	require.Equal(t, failuresBefore, testutil.ToFloat64(resnapshotFailuresCounter))
	session.stopReplacementBuild()
	close(comparisonGate)
}

// BenchmarkFreezeForResnapshot measures the copy and the used-byte check on the writer goroutine at 1M live entries.
func BenchmarkFreezeForResnapshot(b *testing.B) {
	const liveEntryCount = 1 << 20
	guardianGovernance, err := cantonclient.ParsePartyID(testGuardianGovernance)
	require.NoError(b, err)
	packageID, err := cantonclient.ParsePackageID("3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a3a")
	require.NoError(b, err)
	synchronizerID, err := cantonclient.ParseSynchronizerID(testSynchronizer)
	require.NoError(b, err)
	namespace, err := cantonclient.ParseReplayNamespace(testNamespace)
	require.NoError(b, err)
	contracts := make([]IndexedCoreContract, 0, liveEntryCount+len(singletonTemplates))
	for templateIndex, template := range singletonTemplates {
		contractID, singletonErr := cantonclient.ParseContractID(fmt.Sprintf("00%064x", testGenesisSerialBase+templateIndex))
		require.NoError(b, singletonErr)
		contract, singletonErr := newIndexedCoreContract(contractID, packageID, template, synchronizerID, replayNodeLocation{}, testBlob(templateIndex, testSingletonBlobBytes))
		require.NoError(b, singletonErr)
		contracts = append(contracts, contract)
	}
	for serial := 0; serial < liveEntryCount; serial++ {
		contractID, replayNodeErr := cantonclient.ParseContractID(fmt.Sprintf("01%064x", serial))
		require.NoError(b, replayNodeErr)
		prefix, replayNodeErr := cantonclient.ParseDigestNibblePrefix(fmt.Sprintf("%05x", serial))
		require.NoError(b, replayNodeErr)
		contract, replayNodeErr := newIndexedCoreContract(contractID, packageID, cantonclient.CoreContractTemplateGuardianGovernanceReplayNode, synchronizerID, replayNodeLocation{namespace: namespace, prefix: prefix}, testBlob(serial, 16))
		require.NoError(b, replayNodeErr)
		contracts = append(contracts, contract)
	}
	index, err := NewCoreContractIndex(guardianGovernance, maxIndexByteCapBytes)
	require.NoError(b, err)
	require.NoError(b, index.applyBootstrapSnapshot(testBootstrapOffset, contracts, cantonclient.ReplayNodeTruncationNone))
	require.Equal(b, liveEntryCount+len(singletonTemplates), index.Status().LiveContractCount)
	b.ResetTimer()
	for b.Loop() {
		frozen := index.freezeForResnapshot()
		if len(frozen.liveContractsByID) != liveEntryCount+len(singletonTemplates) {
			b.Fatalf("frozen %d entries", len(frozen.liveContractsByID))
		}
	}
}

// newEarlyFullReadEndTestIndex bootstraps the genesis singletons plus replayNodes after a full read that ended at the
// entry ceiling.
func newEarlyFullReadEndTestIndex(t *testing.T, replayNodes ...IndexedCoreContract) *CoreContractIndex {
	t.Helper()
	index := newTestIndex(t, testLargeIndexByteCap)
	require.NoError(t, index.applyBootstrapSnapshot(testBootstrapOffset, append(testGenesisSingletons(t), replayNodes...), cantonclient.ReplayNodeTruncationEntryCeiling))
	return index
}

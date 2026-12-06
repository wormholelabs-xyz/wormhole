package cantondisclosure

import (
	"slices"
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
)

func TestByteCapSkipsReplayNodeCreatesAndKeepsHeldNodes(t *testing.T) {
	const byteCapBytes = int64(20_000)
	testCases := []struct {
		name                    string
		bootstrapReplayNodes    []IndexedCoreContract
		transaction             func() []coreContractIndexUpdate
		expectedSkippedCreates  uint64
		expectedLiveReplayNodes int
	}{
		{
			name:                 "replay node create above the cap",
			bootstrapReplayNodes: []IndexedCoreContract{newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "a", testReplayNodeBlobBytes)},
			transaction: func() []coreContractIndexUpdate {
				oversizedNode := newTestReplayNodeContract(t, 2, testServedReplayConsumer, testNamespace, "b", int(byteCapBytes))
				return []coreContractIndexUpdate{createdIndexUpdate(oversizedNode)}
			},
			expectedSkippedCreates:  1,
			expectedLiveReplayNodes: 1,
		},
		{
			name: "bootstrap snapshot above the cap",
			bootstrapReplayNodes: []IndexedCoreContract{
				newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "a", testReplayNodeBlobBytes),
				newTestReplayNodeContract(t, 2, testServedReplayConsumer, testNamespace, "b", int(byteCapBytes)),
				newTestReplayNodeContract(t, 3, testServedReplayConsumer, testNamespace, "c", testReplayNodeBlobBytes),
			},
			expectedSkippedCreates:  1,
			expectedLiveReplayNodes: 2,
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newBootstrappedTestIndex(t, byteCapBytes, testCase.bootstrapReplayNodes...)
			if testCase.transaction != nil {
				require.Equal(t, IndexReadinessReady, index.Status().Readiness)
				require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1, testCase.transaction()))
			}
			status := index.Status()
			require.Equal(t, IndexReadinessByteCapReached, status.Readiness)
			require.True(t, status.ReplayNodeCreateSkippedAtByteCap)
			require.Equal(t, testCase.expectedLiveReplayNodes, status.LiveReplayNodeCount)
			require.Equal(t, len(singletonTemplates)+testCase.expectedLiveReplayNodes, status.LiveContractCount)
			require.Equal(t, testCase.expectedSkippedCreates, status.SkippedReplayNodeCreateCount)
			require.LessOrEqual(t, status.UsedBytes, replayNodeByteBudgetBytesOf(byteCapBytes))

			for _, template := range singletonTemplates {
				_, err := index.LookupSingleton(template)
				require.NoError(t, err, template.String())
			}
			held, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
			require.NoError(t, err)
			require.Equal(t, testCase.bootstrapReplayNodes[0].ContractID(), held.Contract().ContractID())
			_, err = index.LookupClaimedRootsNode(testPartyID(t, testConsumer), testReplayNamespace(t, testNamespace))
			require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip)
			_, err = index.compareWithIndexedSnapshot(status.Offset, testGenesisSingletons(t))
			require.ErrorIs(t, err, ErrReplayNodeCreateSkippedAtByteCap)
		})
	}
}

func TestByteCapReachedKeepsApplyingUpdates(t *testing.T) {
	const byteCapBytes = int64(20_000)
	index := newBootstrappedTestIndex(t, byteCapBytes, newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "", int(byteCapBytes)))
	require.Equal(t, IndexReadinessByteCapReached, index.Status().Readiness)

	current, err := index.LookupSingleton(cantonclient.CoreContractTemplateEmitterRegistry)
	require.NoError(t, err)
	replacement := newTestSingletonContract(t, 901, cantonclient.CoreContractTemplateEmitterRegistry, testSingletonBlobBytes)
	smallNode := newTestReplayNodeContract(t, 2, testServedReplayConsumer, testNamespace, "", testReplayNodeBlobBytes)
	require.NoError(t, index.applyTransactionUpdates(11, []coreContractIndexUpdate{
		archivedIndexUpdate(current.Contract()),
		createdIndexUpdate(replacement),
		createdIndexUpdate(smallNode),
	}))
	require.NoError(t, index.AdvanceOffset(12))

	status := index.Status()
	require.Equal(t, IndexReadinessByteCapReached, status.Readiness)
	require.Equal(t, int64(12), status.Offset)
	require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
	require.Equal(t, 1, status.LiveReplayNodeCount)
	result, err := index.LookupSingleton(cantonclient.CoreContractTemplateEmitterRegistry)
	require.NoError(t, err)
	require.Equal(t, replacement.ContractID(), result.Contract().ContractID())
	require.Equal(t, int64(12), result.LiveAtIndexOffset())
}

func TestAdvanceOffset(t *testing.T) {
	testCases := []struct {
		name            string
		prepare         func(t *testing.T) *CoreContractIndex
		offset          int64
		expectedError   error
		expectedOffset  int64
		expectNotReady  bool
		expectReadiness IndexReadiness
	}{
		{name: "before bootstrap", prepare: func(t *testing.T) *CoreContractIndex { return newTestIndex(t, testLargeIndexByteCap) }, offset: 11, expectedError: ErrIndexNotBootstrapped, expectedOffset: 0},
		{name: "equal to the index offset", prepare: func(t *testing.T) *CoreContractIndex { return newBootstrappedTestIndex(t, testLargeIndexByteCap) }, offset: testBootstrapOffset, expectedError: ErrOffsetNotIncreasing, expectedOffset: testBootstrapOffset},
		{name: "below the index offset", prepare: func(t *testing.T) *CoreContractIndex { return newBootstrappedTestIndex(t, testLargeIndexByteCap) }, offset: testBootstrapOffset - 1, expectedError: ErrOffsetNotIncreasing, expectedOffset: testBootstrapOffset},
		{name: "next offset", prepare: func(t *testing.T) *CoreContractIndex { return newBootstrappedTestIndex(t, testLargeIndexByteCap) }, offset: testBootstrapOffset + 1, expectedOffset: testBootstrapOffset + 1},
		{name: "offset gap", prepare: func(t *testing.T) *CoreContractIndex { return newBootstrappedTestIndex(t, testLargeIndexByteCap) }, offset: testBootstrapOffset + 1_000_000, expectedOffset: testBootstrapOffset + 1_000_000},
		{
			name: "inconsistent index",
			prepare: func(t *testing.T) *CoreContractIndex {
				node := newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "", testReplayNodeBlobBytes)
				index := newBootstrappedTestIndex(t, testLargeIndexByteCap, node)
				require.Error(t, index.applyTransactionUpdates(11, []coreContractIndexUpdate{createdIndexUpdate(node)}))
				return index
			},
			offset: 12, expectedError: ErrIndexNotReady, expectedOffset: testBootstrapOffset,
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := testCase.prepare(t)
			readinessBefore := index.Status().Readiness
			err := index.AdvanceOffset(testCase.offset)
			if testCase.expectedError != nil {
				require.ErrorIs(t, err, testCase.expectedError)
			} else {
				require.NoError(t, err)
				result, lookupErr := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
				require.NoError(t, lookupErr)
				require.Equal(t, testCase.offset, result.LiveAtIndexOffset())
			}
			require.Equal(t, testCase.expectedOffset, index.Status().Offset)
			require.Equal(t, readinessBefore, index.Status().Readiness)
		})
	}
}

func TestTransactionUpdateCountLimit(t *testing.T) {
	testCases := []struct {
		name          string
		updateCount   int
		expectedError error
	}{
		{name: "maximum", updateCount: maxCoreContractUpdatesPerTransaction},
		{name: "maximum plus one", updateCount: maxCoreContractUpdatesPerTransaction + 1, expectedError: ErrTransactionUpdateCount},
	}
	require.Equal(t, 65536, maxCoreContractUpdatesPerTransaction)
	unknownNode := newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "", 1)
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
			updates := make([]coreContractIndexUpdate, testCase.updateCount)
			for updateIndex := range updates {
				updates[updateIndex] = archivedIndexUpdate(unknownNode)
			}
			err := index.applyTransactionUpdates(11, updates)
			if testCase.expectedError != nil {
				require.ErrorIs(t, err, testCase.expectedError)
				require.Equal(t, testBootstrapOffset, index.Status().Offset)
				require.ErrorIs(t, index.ApplyTransaction(11, make([]cantonclient.CoreContractUpdate, testCase.updateCount)), testCase.expectedError)
				return
			}
			require.NoError(t, err)
			require.Equal(t, uint64(testCase.updateCount), index.Status().IgnoredUnheldReplayNodeArchiveCount)
			publicErr := index.ApplyTransaction(12, make([]cantonclient.CoreContractUpdate, testCase.updateCount))
			require.Error(t, publicErr)
			require.NotErrorIs(t, publicErr, ErrTransactionUpdateCount)
		})
	}
}

func TestUnknownIndexUpdateKindIsRefusedBeforeAnyChange(t *testing.T) {
	node := newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
	statusBefore := index.Status()
	err := index.applyTransactionUpdates(11, []coreContractIndexUpdate{createdIndexUpdate(node), {kind: cantonclient.CoreContractUpdateKind(0)}})
	require.ErrorContains(t, err, "unknown kind 0")
	require.Equal(t, statusBefore, index.Status())
}

func TestSnapshotComparisonRecomputesUsedBytes(t *testing.T) {
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
	_, err := index.compareWithIndexedSnapshot(testBootstrapOffset, testGenesisSingletons(t))
	require.NoError(t, err)
	index.usedBytes++
	require.Panics(t, func() {
		_, _ = index.compareWithIndexedSnapshot(testBootstrapOffset, testGenesisSingletons(t))
	})
}

func TestIndexReadinessServesLookups(t *testing.T) {
	testCases := []struct {
		readiness     IndexReadiness
		servesLookups bool
	}{
		{readiness: IndexReadinessBootstrapping},
		{readiness: IndexReadinessReady, servesLookups: true},
		{readiness: IndexReadinessReadyNearByteCap, servesLookups: true},
		{readiness: IndexReadinessSingletonMissing},
		{readiness: IndexReadinessSingletonConflict},
		{readiness: IndexReadinessByteCapReached, servesLookups: true},
		{readiness: IndexReadinessInconsistent},
		{readiness: IndexReadinessResnapshotDifference},
		{readiness: IndexReadinessFullReadEndedEarly, servesLookups: true},
		{readiness: IndexReadiness(0)},
	}
	for _, testCase := range testCases {
		t.Run(testCase.readiness.String(), func(t *testing.T) {
			require.Equal(t, testCase.servesLookups, testCase.readiness.ServesLookups())
		})
	}
}

func TestTruncatedBootstrapSnapshot(t *testing.T) {
	ledger := testDecodingLedger()
	thirdPartyNode := decodedReplayNodeEvent(3, "")
	thirdPartyNode.ConsumerText = testConsumer
	testCases := []struct {
		name                    string
		snapshot                func(t *testing.T) []cantonclient.CreatedCoreContract
		expectedLiveReplayNodes int
		expectedErrorText       string
	}{
		{name: "singletons", snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract { return decodedGenesisSnapshot(t, ledger) }},
		{name: "a replay node within the limit", snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "a"))
		}, expectedLiveReplayNodes: 1},
		{name: "a third-party replay node", snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger, thirdPartyNode)
		}, expectedErrorText: "the index holds only the replay nodes of guardianGovernance"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newTestIndex(t, testLargeIndexByteCap)
			err := index.ApplyTruncatedBootstrapSnapshot(testBootstrapOffset, testCase.snapshot(t))
			if testCase.expectedErrorText != "" {
				require.ErrorContains(t, err, testCase.expectedErrorText)
				require.Equal(t, IndexReadinessBootstrapping, index.Status().Readiness)
				return
			}
			require.NoError(t, err)
			status := index.Status()
			require.Equal(t, IndexReadinessByteCapReached, status.Readiness)
			require.True(t, status.ReplayNodeCreateSkippedAtByteCap)
			require.Equal(t, testBootstrapOffset, status.Offset)
			require.Equal(t, testCase.expectedLiveReplayNodes, status.LiveReplayNodeCount)
			for _, template := range singletonTemplates {
				_, lookupErr := index.LookupSingleton(template)
				require.NoError(t, lookupErr, template.String())
			}
			_, err = index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, "b"+testCoveredDigestHexText[1:]))
			require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip)

			node := ledger.DecodeTransaction(t, testBootstrapOffset, 11, cantonclienttest.Created(decodedReplayNodeEvent(2, "b")))
			require.NoError(t, index.ApplyTransaction(node.Offset(), node.Updates()))
			require.Equal(t, testCase.expectedLiveReplayNodes+1, index.Status().LiveReplayNodeCount)
			result, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, "b"+testCoveredDigestHexText[1:]))
			require.NoError(t, err)
			require.Equal(t, testContractIDHex(2), result.Contract().ContractID().String())
		})
	}
}

// A snapshot lists ReplayNodes before singletons. The cap holds the singletons plus one entry overhead, as
// canton/localnet/disclosure_service_check.sh D9 sets it.
func TestBootstrapSnapshotAdmitsSingletonsBeforeReplayNodes(t *testing.T) {
	singletonEntryBytes := int64(len(singletonTemplates)) * (testSingletonBlobBytes + indexEntryOverheadBytes)
	replayNodes := []IndexedCoreContract{
		newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "a", testReplayNodeBlobBytes),
		newTestReplayNodeContract(t, 2, testServedReplayConsumer, testNamespace, "b", testReplayNodeBlobBytes),
	}
	testCases := []struct {
		name                    string
		byteCapBytes            int64
		snapshot                func() []IndexedCoreContract
		expectedError           error
		expectedLiveReplayNodes int
		expectedSkippedCreates  uint64
	}{
		{
			name:                   "replay nodes first, cap of the singletons",
			byteCapBytes:           singletonEntryBytes + indexEntryOverheadBytes,
			snapshot:               func() []IndexedCoreContract { return append(slices.Clone(replayNodes), testGenesisSingletons(t)...) },
			expectedSkippedCreates: uint64(len(replayNodes)),
		},
		{
			name:                   "singletons first, cap of the singletons",
			byteCapBytes:           singletonEntryBytes + indexEntryOverheadBytes,
			snapshot:               func() []IndexedCoreContract { return append(testGenesisSingletons(t), replayNodes...) },
			expectedSkippedCreates: uint64(len(replayNodes)),
		},
		{
			name:                    "replay nodes first, large cap",
			byteCapBytes:            testLargeIndexByteCap,
			snapshot:                func() []IndexedCoreContract { return append(slices.Clone(replayNodes), testGenesisSingletons(t)...) },
			expectedLiveReplayNodes: len(replayNodes),
		},
		{
			name:          "replay nodes first, cap one byte below the singletons",
			byteCapBytes:  singletonEntryBytes - 1,
			snapshot:      func() []IndexedCoreContract { return append(slices.Clone(replayNodes), testGenesisSingletons(t)...) },
			expectedError: ErrByteCapExceeded,
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newTestIndex(t, testCase.byteCapBytes)
			err := index.applyBootstrapSnapshot(testBootstrapOffset, testCase.snapshot(), cantonclient.ReplayNodeTruncationNone)
			if testCase.expectedError != nil {
				require.ErrorIs(t, err, testCase.expectedError)
				return
			}
			require.NoError(t, err)
			status := index.Status()
			require.Equal(t, testCase.expectedLiveReplayNodes, status.LiveReplayNodeCount)
			require.Equal(t, testCase.expectedSkippedCreates, status.SkippedReplayNodeCreateCount)
			require.Equal(t, len(singletonTemplates)+testCase.expectedLiveReplayNodes, status.LiveContractCount)
			for _, template := range singletonTemplates {
				_, err := index.LookupSingleton(template)
				require.NoError(t, err, template.String())
			}
			if testCase.expectedSkippedCreates > 0 {
				require.Equal(t, IndexReadinessByteCapReached, status.Readiness)
			} else {
				require.Equal(t, IndexReadinessReady, status.Readiness)
			}
		})
	}
}

func TestEarlyFullReadEndBootstrapSnapshot(t *testing.T) {
	ledger := testDecodingLedger()
	thirdPartyNode := decodedReplayNodeEvent(3, "")
	thirdPartyNode.ConsumerText = testConsumer
	testCases := []struct {
		name                    string
		fullReadEnd             cantonclient.ReplayNodeTruncation
		byteCapBytes            int64
		snapshot                func(t *testing.T) []cantonclient.CreatedCoreContract
		expectedLiveReplayNodes int
		expectedSkippedAtCap    bool
		expectedErrorText       string
	}{
		{name: "singletons", fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling, byteCapBytes: testLargeIndexByteCap, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract { return decodedGenesisSnapshot(t, ledger) }},
		{name: "a replay node", fullReadEnd: cantonclient.ReplayNodeTruncationFullReadDeadline, byteCapBytes: testLargeIndexByteCap, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "a"))
		}, expectedLiveReplayNodes: 1},
		{name: "a replay node above the byte cap", fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling, byteCapBytes: 20_000, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			oversizedNode := decodedReplayNodeEvent(1, "a")
			oversizedNode.CreatedEventBlob = testBlob(1, 20_000)
			return decodedGenesisSnapshot(t, ledger, oversizedNode)
		}, expectedSkippedAtCap: true},
		{name: "a third-party replay node", fullReadEnd: cantonclient.ReplayNodeTruncationEntryCeiling, byteCapBytes: testLargeIndexByteCap, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger, thirdPartyNode)
		}, expectedErrorText: "the index holds only the replay nodes of guardianGovernance"},
		{name: "no truncation", fullReadEnd: cantonclient.ReplayNodeTruncationNone, byteCapBytes: testLargeIndexByteCap, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger)
		}, expectedErrorText: "truncation none does not end the full read early"},
		{name: "replay node limit truncation", fullReadEnd: cantonclient.ReplayNodeTruncationReplayNodeLimit, byteCapBytes: testLargeIndexByteCap, snapshot: func(t *testing.T) []cantonclient.CreatedCoreContract {
			return decodedGenesisSnapshot(t, ledger)
		}, expectedErrorText: "truncation replay_node_limit does not end the full read early"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newTestIndex(t, testCase.byteCapBytes)
			err := index.ApplyEarlyFullReadEndBootstrapSnapshot(testBootstrapOffset, testCase.snapshot(t), testCase.fullReadEnd)
			if testCase.expectedErrorText != "" {
				require.ErrorContains(t, err, testCase.expectedErrorText)
				require.Equal(t, IndexReadinessBootstrapping, index.Status().Readiness)
				require.False(t, index.Status().BootstrapFullReadEndedEarly)
				return
			}
			require.NoError(t, err)
			status := index.Status()
			require.Equal(t, IndexReadinessFullReadEndedEarly, status.Readiness)
			require.True(t, status.BootstrapFullReadEndedEarly)
			require.Equal(t, testCase.expectedSkippedAtCap, status.ReplayNodeCreateSkippedAtByteCap)
			require.Equal(t, testBootstrapOffset, status.Offset)
			require.Equal(t, testCase.expectedLiveReplayNodes, status.LiveReplayNodeCount)
			for _, template := range singletonTemplates {
				_, lookupErr := index.LookupSingleton(template)
				require.NoError(t, lookupErr, template.String())
			}
			_, err = index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, "b"+testCoveredDigestHexText[1:]))
			require.ErrorIs(t, err, ErrReplayNodeMissAfterEarlyFullReadEnd)
			_, err = index.CompareWithSnapshot(testBootstrapOffset, testCase.snapshot(t))
			require.ErrorIs(t, err, ErrBootstrapFullReadEndedEarly)

			node := ledger.DecodeTransaction(t, testBootstrapOffset, 11, cantonclienttest.Created(decodedReplayNodeEvent(2, "b")))
			require.NoError(t, index.ApplyTransaction(node.Offset(), node.Updates()))
			result, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, "b"+testCoveredDigestHexText[1:]))
			require.NoError(t, err)
			require.Equal(t, testContractIDHex(2), result.Contract().ContractID().String())
			require.Equal(t, IndexReadinessFullReadEndedEarly, index.Status().Readiness)
		})
	}
}

func TestBootstrapSnapshotKeepsTheFullReadFlagOffForTheOtherSnapshots(t *testing.T) {
	ledger := testDecodingLedger()
	testCases := []struct {
		name      string
		bootstrap func(index *CoreContractIndex, snapshot []cantonclient.CreatedCoreContract) error
		expected  IndexReadiness
	}{
		{name: "full snapshot", bootstrap: func(index *CoreContractIndex, snapshot []cantonclient.CreatedCoreContract) error {
			return index.ApplyBootstrapSnapshot(testBootstrapOffset, snapshot)
		}, expected: IndexReadinessReady},
		{name: "snapshot truncated at the replay node limit", bootstrap: func(index *CoreContractIndex, snapshot []cantonclient.CreatedCoreContract) error {
			return index.ApplyTruncatedBootstrapSnapshot(testBootstrapOffset, snapshot)
		}, expected: IndexReadinessByteCapReached},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newTestIndex(t, testLargeIndexByteCap)
			require.NoError(t, testCase.bootstrap(index, decodedGenesisSnapshot(t, ledger, decodedReplayNodeEvent(1, "a"))))
			require.False(t, index.Status().BootstrapFullReadEndedEarly)
			require.Equal(t, testCase.expected, index.Status().Readiness)
		})
	}
}

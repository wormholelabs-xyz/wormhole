package cantondisclosure

import (
	"context"
	"strings"
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

const testOneReplayNodeEntryBytes = int64(testReplayNodeBlobBytes) + indexEntryOverheadBytes

// newTestNttGovernanceFillerLeavingRoomFor is an NTT governance node that leaves room for exactly nodeCount nodes of
// testReplayNodeBlobBytes below the replay node byte budget of testScopeByteCapBytes.
func newTestNttGovernanceFillerLeavingRoomFor(t *testing.T, nodeCount int64) IndexedCoreContract {
	t.Helper()
	return newTestNttGovernanceFillerLeavingRoomUnderCapFor(t, testScopeByteCapBytes, nodeCount)
}

// newTestNttGovernanceFillerLeavingRoomUnderCapFor is newTestNttGovernanceFillerLeavingRoomFor for byteCapBytes.
func newTestNttGovernanceFillerLeavingRoomUnderCapFor(t *testing.T, byteCapBytes int64, nodeCount int64) IndexedCoreContract {
	t.Helper()
	fillerBlobBytes := testReplayNodeRoomBytesOf(byteCapBytes) - indexEntryOverheadBytes - nodeCount*testOneReplayNodeEntryBytes
	require.Positive(t, fillerBlobBytes)
	return newTestReplayNodeContract(t, 1, testOtherNttGovernanceNamespace, "", int(fillerBlobBytes))
}

func applyTestTransaction(t *testing.T, index *CoreContractIndex, updates ...coreContractIndexUpdate) {
	t.Helper()
	require.NoError(t, index.applyTransactionUpdates(index.Status().Offset+1, updates))
}

func requireUsedBytesMatchLiveContracts(t *testing.T, index *CoreContractIndex) {
	t.Helper()
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	require.NotPanics(t, index.checkUsedBytesMatchLiveContractsLocked)
}

func TestHigherPriorityLiveCreateEvictsHeldLowerPriorityNodes(t *testing.T) {
	testCases := []struct {
		name string
		// applyScenario returns the index, the nodes it must hold and the nodes it must have evicted.
		applyScenario func(t *testing.T) (index *CoreContractIndex, heldNodes []IndexedCoreContract, evictedNodes []IndexedCoreContract)
	}{
		{name: "NTT governance successor larger than its archived predecessor evicts a claimed-roots node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			governanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			largerSuccessor := newTestReplayNodeContract(t, 4, testNttGovernanceNamespace, "", 2*testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 2), governanceNode)
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, archivedIndexUpdate(governanceNode), createdIndexUpdate(largerSuccessor))
			return index, []IndexedCoreContract{largerSuccessor}, []IndexedCoreContract{claimedRootsNode}
		}},
		{name: "NTT governance split children evict a claimed-roots node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			governanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			lowChild := newTestReplayNodeContract(t, 4, testNttGovernanceNamespace, "0", testReplayNodeBlobBytes)
			highChild := newTestReplayNodeContract(t, 5, testNttGovernanceNamespace, "1", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 2), governanceNode)
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, archivedIndexUpdate(governanceNode), createdIndexUpdate(lowChild), createdIndexUpdate(highChild))
			return index, []IndexedCoreContract{lowChild, highChild}, []IndexedCoreContract{claimedRootsNode}
		}},
		{name: "NTT manager nodes go before claimed-roots nodes, the latest first", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			governanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			earlierManagerNode := newTestReplayNodeContract(t, 4, testNamespace, "", testReplayNodeBlobBytes)
			latestManagerNode := newTestReplayNodeContract(t, 5, testOtherNamespace, "", testReplayNodeBlobBytes)
			largerSuccessor := newTestReplayNodeContract(t, 6, testNttGovernanceNamespace, "", 2*testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 4), governanceNode)
			applyTestTransaction(t, index, createdIndexUpdate(earlierManagerNode))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(latestManagerNode))
			applyTestTransaction(t, index, archivedIndexUpdate(governanceNode), createdIndexUpdate(largerSuccessor))
			return index, []IndexedCoreContract{largerSuccessor, claimedRootsNode, earlierManagerNode}, []IndexedCoreContract{latestManagerNode}
		}},
		{name: "claimed-roots create evicts an NTT manager node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			return index, []IndexedCoreContract{claimedRootsNode}, []IndexedCoreContract{managerNode}
		}},
		{name: "a node held from the bootstrap snapshot is evicted", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			claimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			governanceNode := newTestReplayNodeContract(t, 3, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1), claimedRootsNode)
			applyTestTransaction(t, index, createdIndexUpdate(governanceNode))
			return index, []IndexedCoreContract{governanceNode}, []IndexedCoreContract{claimedRootsNode}
		}},
		{name: "one create evicts every NTT manager node, then the latest claimed-roots node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			earlierClaimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "0", testReplayNodeBlobBytes)
			latestClaimedRootsNode := newTestReplayNodeContract(t, 4, cantonclient.ClaimedRootsReplayNamespace, "1", testReplayNodeBlobBytes)
			twoNodeGovernanceNode := newTestReplayNodeContract(t, 5, testNttGovernanceNamespace, "", int(testReplayNodeBlobBytes+testOneReplayNodeEntryBytes))
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 3))
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			applyTestTransaction(t, index, createdIndexUpdate(earlierClaimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(latestClaimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(twoNodeGovernanceNode))
			return index, []IndexedCoreContract{twoNodeGovernanceNode, earlierClaimedRootsNode}, []IndexedCoreContract{managerNode, latestClaimedRootsNode}
		}},
		{name: "eviction removes one of two nodes at one location", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			earlierManagerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			latestManagerNode := newTestReplayNodeContract(t, 3, testNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 4, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 2))
			applyTestTransaction(t, index, createdIndexUpdate(earlierManagerNode))
			applyTestTransaction(t, index, createdIndexUpdate(latestManagerNode))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			location, _ := earlierManagerNode.replayNodeLocationOf()
			index.mutex.RLock()
			require.Equal(t, []cantonclient.ContractID{earlierManagerNode.ContractID()}, index.replayNodeContractIDsByLocation[location])
			index.mutex.RUnlock()
			return index, []IndexedCoreContract{claimedRootsNode, earlierManagerNode}, []IndexedCoreContract{latestManagerNode}
		}},
		{name: "an archived claimed-roots node leaves the eviction order", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			earlierClaimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "0", testReplayNodeBlobBytes)
			archivedClaimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "1", testReplayNodeBlobBytes)
			latestClaimedRootsNode := newTestReplayNodeContract(t, 4, cantonclient.ClaimedRootsReplayNamespace, "2", testReplayNodeBlobBytes)
			governanceNode := newTestReplayNodeContract(t, 5, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 2))
			applyTestTransaction(t, index, createdIndexUpdate(earlierClaimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(archivedClaimedRootsNode))
			applyTestTransaction(t, index, archivedIndexUpdate(archivedClaimedRootsNode), createdIndexUpdate(latestClaimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(governanceNode))
			return index, []IndexedCoreContract{governanceNode, earlierClaimedRootsNode}, []IndexedCoreContract{latestClaimedRootsNode}
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index, heldNodes, evictedNodes := testCase.applyScenario(t)

			for _, heldNode := range heldNodes {
				require.True(t, indexHoldsContract(index, heldNode.ContractID()), "held %s", heldNode.ContractID())
			}
			for _, evictedNode := range evictedNodes {
				require.False(t, indexHoldsContract(index, evictedNode.ContractID()), "evicted %s", evictedNode.ContractID())
			}
			status := index.Status()
			require.Equal(t, uint64(len(evictedNodes)), status.EvictedReplayNodeCount)
			require.Equal(t, uint64(0), status.SkippedReplayNodeCreateCount)
			require.True(t, status.ReplayNodesLeftOutAtByteBudget, "an eviction leaves the index without a ledger node")
			require.Equal(t, IndexReadinessByteCapReached, status.Readiness)
			require.LessOrEqual(t, index.budgetedReplayNodeBytes, replayNodeByteBudgetBytesOf(testScopeByteCapBytes))
			require.LessOrEqual(t, status.UsedBytes, testScopeByteCapBytes)
			requireUsedBytesMatchLiveContracts(t, index)
		})
	}
}

func TestLookupOfAnEvictedNodeIsAByteCapSkipMiss(t *testing.T) {
	managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
	claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
	applyTestTransaction(t, index, createdIndexUpdate(managerNode))
	applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))

	digest := testReplayDigest(t, testCoveredDigestHexText)
	_, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), digest)
	require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip)
	_, err = index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testOtherNamespace), digest)
	require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip, "after an eviction a miss can be an evicted node")
	held, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, cantonclient.ClaimedRootsReplayNamespace), digest)
	require.NoError(t, err)
	require.Equal(t, claimedRootsNode.ContractID(), held.Contract().ContractID())
}

func TestArchiveOfAnEvictedNodeIsCountedAsUnheld(t *testing.T) {
	managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
	claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
	applyTestTransaction(t, index, createdIndexUpdate(managerNode))
	applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
	usedBytesBefore := index.Status().UsedBytes

	applyTestTransaction(t, index, archivedIndexUpdate(managerNode))

	status := index.Status()
	require.Equal(t, uint64(1), status.IgnoredUnheldReplayNodeArchiveCount)
	require.Equal(t, usedBytesBefore, status.UsedBytes)
	requireUsedBytesMatchLiveContracts(t, index)
}

func TestLiveCreateDoesNotEvictWhenEvictionCannotMakeRoom(t *testing.T) {
	testCases := []struct {
		name string
		// applyScenario returns the index, the held nodes and the skipped create.
		applyScenario func(t *testing.T) (index *CoreContractIndex, heldNodes []IndexedCoreContract, skippedNode IndexedCoreContract)
	}{
		{name: "NTT governance create larger than all lower-priority nodes", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			claimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			oversizedGovernanceNode := newTestReplayNodeContract(t, 3, testNttGovernanceNamespace, "", int(2*testOneReplayNodeEntryBytes))
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(oversizedGovernanceNode))
			return index, []IndexedCoreContract{claimedRootsNode}, oversizedGovernanceNode
		}},
		{name: "split children where the second child does not fit after all evictions", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			governanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			lowChild := newTestReplayNodeContract(t, 4, testNttGovernanceNamespace, "0", testReplayNodeBlobBytes)
			oversizedHighChild := newTestReplayNodeContract(t, 5, testNttGovernanceNamespace, "1", int(2*testOneReplayNodeEntryBytes))
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 2), governanceNode)
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, archivedIndexUpdate(governanceNode), createdIndexUpdate(lowChild), createdIndexUpdate(oversizedHighChild))
			return index, []IndexedCoreContract{lowChild, claimedRootsNode}, oversizedHighChild
		}},
		{name: "NTT manager create evicts no claimed-roots node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			claimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			managerNode := newTestReplayNodeContract(t, 3, testNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			return index, []IndexedCoreContract{claimedRootsNode}, managerNode
		}},
		{name: "NTT manager create evicts no other NTT manager node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			heldManagerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			managerNode := newTestReplayNodeContract(t, 3, testOtherNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(heldManagerNode))
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			return index, []IndexedCoreContract{heldManagerNode}, managerNode
		}},
		{name: "claimed-roots create evicts no NTT governance node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			governanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(governanceNode))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			return index, []IndexedCoreContract{governanceNode}, claimedRootsNode
		}},
		{name: "claimed-roots create evicts no other claimed-roots node", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			heldClaimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "0", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "1", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(heldClaimedRootsNode))
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			return index, []IndexedCoreContract{heldClaimedRootsNode}, claimedRootsNode
		}},
		{name: "bootstrap snapshot over the budget", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, IndexedCoreContract) {
			managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, managerNode, newTestNttGovernanceFillerLeavingRoomFor(t, 1), claimedRootsNode)
			return index, []IndexedCoreContract{claimedRootsNode}, managerNode
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index, heldNodes, skippedNode := testCase.applyScenario(t)

			for _, heldNode := range heldNodes {
				require.True(t, indexHoldsContract(index, heldNode.ContractID()), "held %s", heldNode.ContractID())
			}
			require.False(t, indexHoldsContract(index, skippedNode.ContractID()))
			status := index.Status()
			require.Equal(t, uint64(0), status.EvictedReplayNodeCount)
			require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
			requireUsedBytesMatchLiveContracts(t, index)
		})
	}
}

func TestResnapshotTickAfterAnEvictionStartsAByteCapRetryBuild(t *testing.T) {
	testCases := []struct {
		name                         string
		evictDuringRunningComparison bool
	}{
		{name: "no comparison runs"},
		{name: "eviction after the freeze of a running comparison", evictDuringRunningComparison: true},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, newTestNttGovernanceFillerLeavingRoomFor(t, 1))
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			comparisonGate := make(chan struct{})
			defer close(comparisonGate)
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         index.Status().Offset,
				snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, testDecodingLedger())}},
				snapshotReadGates: []chan struct{}{comparisonGate},
			}
			session := newTestLedgerFollowSession(t, reader, index)
			ctx, cancel := context.WithCancel(context.Background())
			defer cancel()
			var runningComparison *resnapshotComparison
			if testCase.evictDuringRunningComparison {
				session.handleResnapshotTick(ctx)
				runningComparison = session.comparison
				require.NotNil(t, runningComparison)
			}

			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			require.Equal(t, uint64(1), index.Status().EvictedReplayNodeCount)
			session.handleResnapshotTick(ctx)

			require.NotNil(t, session.replacement)
			require.Equal(t, IndexRebuildReasonByteCapRetry, session.replacement.reason)
			if testCase.evictDuringRunningComparison {
				require.True(t, runningComparison.canceled, "the replacement supersedes the comparison")
			} else {
				require.Nil(t, session.comparison)
			}
			session.stopReplacementBuild()
			session.stopResnapshotComparison()
		})
	}
}

// Characterization of current behavior: an NTT manager node evicts nothing, so a consume or split of a held manager
// node at a full replay node byte budget leaves the manager without its covering node until a rebuild.
func TestReplayNodeBudgetFullSkipsLargerSuccessorAndSplitChildrenOfAnNttManagerNode(t *testing.T) {
	const consumedDigestBytes = replayDigestNibbleCount / 2
	// Room for a parent and its 16 split children.
	const splitScaleByteCapBytes = int64(40_000)
	splitChildPrefixes := strings.Split("0123456789abcdef", "")
	testCases := []struct {
		name string
		// roomForNodeCount is the budget room beside the filler, in nodes of testOneReplayNodeEntryBytes; the predecessor
		// takes one.
		roomForNodeCount            int64
		successorPrefixes           []string
		successorBlobBytes          int
		expectedHeldPrefixes        []string
		expectedSkippedCreateCount  uint64
		expectedCoveringPrefix      string
		expectedCoveringLookupError error
	}{
		{
			name:                        "full budget: consume successor with one more digest is skipped",
			roomForNodeCount:            1,
			successorPrefixes:           []string{""},
			successorBlobBytes:          testReplayNodeBlobBytes + consumedDigestBytes,
			expectedSkippedCreateCount:  1,
			expectedCoveringLookupError: ErrReplayNodeMissAfterByteCapSkip,
		},
		{
			name:                   "room for one more node: consume successor with one more digest is held",
			roomForNodeCount:       2,
			successorPrefixes:      []string{""},
			successorBlobBytes:     testReplayNodeBlobBytes + consumedDigestBytes,
			expectedHeldPrefixes:   []string{""},
			expectedCoveringPrefix: "",
		},
		{
			name:                        "full budget: split keeps the first child and skips the other 15",
			roomForNodeCount:            1,
			successorPrefixes:           splitChildPrefixes,
			successorBlobBytes:          testReplayNodeBlobBytes,
			expectedHeldPrefixes:        []string{"0"},
			expectedSkippedCreateCount:  15,
			expectedCoveringLookupError: ErrReplayNodeMissAfterByteCapSkip,
		},
		{
			name:                   "room for 16 children: split children are held",
			roomForNodeCount:       16,
			successorPrefixes:      splitChildPrefixes,
			successorBlobBytes:     testReplayNodeBlobBytes,
			expectedHeldPrefixes:   splitChildPrefixes,
			expectedCoveringPrefix: "a",
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			require.Equal(t, uint64(len(testCase.successorPrefixes)), uint64(len(testCase.expectedHeldPrefixes))+testCase.expectedSkippedCreateCount)
			predecessorNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, splitScaleByteCapBytes, newTestNttGovernanceFillerLeavingRoomUnderCapFor(t, splitScaleByteCapBytes, testCase.roomForNodeCount), predecessorNode)
			require.True(t, indexHoldsContract(index, predecessorNode.ContractID()))
			require.False(t, index.Status().ReplayNodesLeftOutAtByteBudget)

			successorNodesByPrefix := make(map[string]IndexedCoreContract, len(testCase.successorPrefixes))
			transactionUpdates := []coreContractIndexUpdate{archivedIndexUpdate(predecessorNode)}
			for successorIndex, successorPrefix := range testCase.successorPrefixes {
				successorNode := newTestReplayNodeContract(t, 3+successorIndex, testNamespace, successorPrefix, testCase.successorBlobBytes)
				successorNodesByPrefix[successorPrefix] = successorNode
				transactionUpdates = append(transactionUpdates, createdIndexUpdate(successorNode))
			}
			applyTestTransaction(t, index, transactionUpdates...)

			heldSuccessorCount := 0
			for successorPrefix, successorNode := range successorNodesByPrefix {
				if indexHoldsContract(index, successorNode.ContractID()) {
					require.Contains(t, testCase.expectedHeldPrefixes, successorPrefix)
					heldSuccessorCount++
				}
			}
			require.Equal(t, len(testCase.expectedHeldPrefixes), heldSuccessorCount)
			require.False(t, indexHoldsContract(index, predecessorNode.ContractID()))
			status := index.Status()
			require.Equal(t, testCase.expectedSkippedCreateCount, status.SkippedReplayNodeCreateCount)
			require.Equal(t, uint64(0), status.EvictedReplayNodeCount, "an NTT manager create evicts nothing")
			require.Equal(t, testCase.expectedSkippedCreateCount > 0, status.ReplayNodesLeftOutAtByteBudget)
			requireUsedBytesMatchLiveContracts(t, index)

			covering, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
			if testCase.expectedCoveringLookupError != nil {
				require.ErrorIs(t, err, testCase.expectedCoveringLookupError)
				return
			}
			require.NoError(t, err)
			require.Equal(t, successorNodesByPrefix[testCase.expectedCoveringPrefix].ContractID(), covering.Contract().ContractID())
		})
	}
}

package cantondisclosure

import (
	"context"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
	"go.uber.org/zap"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
)

// testParityByteCapBytes has a replay node byte budget of 90_000 bytes and a reserve of 10_000 bytes, above the
// genesis singletons (genesisUsedBytes = 4908) plus one core governance node of testOneReplayNodeEntryBytes.
const testParityByteCapBytes = int64(100_000)

func testParityReplayNodeBudgetBytes() int64 {
	return replayNodeByteBudgetBytesOf(testParityByteCapBytes)
}

func decodedReplayNodeEventIn(serial int, namespaceText string, prefixNibbles string, blobByteCount int64) cantonclienttest.CoreContractEvent {
	event := decodedReplayNodeEvent(serial, prefixNibbles)
	event.NamespaceText = namespaceText
	event.CreatedEventBlob = testBlob(serial, int(blobByteCount))
	return event
}

// decodedSnapshotWithNonCoreNodesAtTheBudget holds one core governance node and two NTT manager nodes whose entry
// bytes sum to exactly the replay node byte budget of testParityByteCapBytes.
func decodedSnapshotWithNonCoreNodesAtTheBudget(t *testing.T) []cantonclient.CreatedCoreContract {
	t.Helper()
	coreGovernanceNode := decodedReplayNodeEventIn(1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
	fillerBlobBytes := testParityReplayNodeBudgetBytes() - 2*indexEntryOverheadBytes - testReplayNodeBlobBytes
	fillerManagerNode := decodedReplayNodeEventIn(2, testNamespace, "", fillerBlobBytes)
	lastManagerNode := decodedReplayNodeEventIn(3, testOtherNamespace, "", testReplayNodeBlobBytes)
	return decodedGenesisSnapshot(t, testDecodingLedger(), coreGovernanceNode, fillerManagerNode, lastManagerNode)
}

func TestCompleteSnapshotAtTheBudgetBootstrapsWithoutSkips(t *testing.T) {
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:         testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: decodedSnapshotWithNonCoreNodesAtTheBudget(t)}},
	}
	served, _ := newTestServedIndex(t)
	writer, err := NewCoreContractIndexWriter(reader, served, testPartyID(t, testGuardianGovernance), testParityByteCapBytes, testWriterTiming(), zap.NewNop())
	require.NoError(t, err)

	built, err := writer.readBootstrappedIndex(context.Background(), earlyFullReadEndAccepted)
	require.NoError(t, err)

	status := built.index.Status()
	require.Equal(t, 3, status.LiveReplayNodeCount, "the index holds every node of the complete snapshot")
	require.Equal(t, uint64(0), status.SkippedReplayNodeCreateCount)
	require.False(t, status.ReplayNodesLeftOutAtByteBudget)
	require.False(t, status.ReserveExceeded())
	require.Equal(t, IndexReadinessReadyNearByteCap, status.Readiness)
	require.Equal(t, testParityReplayNodeBudgetBytes(), built.index.budgetedReplayNodeBytes)
}

func TestWriterKeepsACompleteSnapshotAtTheBudgetWithoutRebuilds(t *testing.T) {
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:         testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: decodedSnapshotWithNonCoreNodesAtTheBudget(t)}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	byteCapRetriesBefore := rebuildCount(IndexRebuildReasonByteCapRetry)
	resnapshotDifferencesBefore := rebuildCount(IndexRebuildReasonResnapshotDifference)
	served, stop := runTestWriter(t, reader, testParityByteCapBytes, timing)

	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 4
	}, 5*time.Second, time.Millisecond, "a bootstrap read and at least three comparison reads")
	require.NoError(t, stop())

	require.Equal(t, byteCapRetriesBefore, rebuildCount(IndexRebuildReasonByteCapRetry), "a complete snapshot needs no byte cap retry")
	require.Equal(t, resnapshotDifferencesBefore, rebuildCount(IndexRebuildReasonResnapshotDifference), "each comparison ends with no action")
	status, isServed := served.IndexStatus()
	require.True(t, isServed)
	require.False(t, status.ReplayNodesLeftOutAtByteBudget)
}

func TestWriterWithTheReserveExceededStaysStable(t *testing.T) {
	reader := &fakeCoreContractLedgerReader{
		ledgerEnd:         testBootstrapOffset,
		snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, testDecodingLedger())}},
	}
	timing := testWriterTiming()
	timing.ResnapshotInterval = 20 * time.Millisecond
	served, stop := runTestWriter(t, reader, testSmallByteCapBytes, timing)

	require.Eventually(t, func() bool {
		snapshotReads, _ := reader.callCounts()
		return snapshotReads >= 4
	}, 5*time.Second, time.Millisecond, "a bootstrap read and at least three comparison reads")
	require.NoError(t, stop(), "the writer keeps following; no rebuild attempt limit")

	status, isServed := served.IndexStatus()
	require.True(t, isServed)
	require.True(t, status.ReserveExceeded())
}

func TestLiveReplayNodeAdmissionChargesTheBudgetAndTheCap(t *testing.T) {
	budgetBytes := testParityReplayNodeBudgetBytes()
	testCases := []struct {
		name string
		// applyScenario returns the index, the nodes it must hold and the nodes it must not hold.
		applyScenario              func(t *testing.T) (index *CoreContractIndex, heldNodes []IndexedCoreContract, absentNodes []IndexedCoreContract)
		expectedSkippedCreateCount uint64
		expectedEvictedNodeCount   uint64
		expectReserveExceeded      bool
	}{
		{name: "non-core create fits the budget while a core governance node uses the reserve", applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			coreGovernanceNode := newTestReplayNodeContract(t, 1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
			filler := newTestReplayNodeContract(t, 2, testOtherNttGovernanceNamespace, "", int(budgetBytes-testOneReplayNodeEntryBytes-indexEntryOverheadBytes))
			managerNode := newTestReplayNodeContract(t, 3, testNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testParityByteCapBytes, coreGovernanceNode, filler)
			applyTestTransaction(t, index, createdIndexUpdate(managerNode))
			return index, []IndexedCoreContract{coreGovernanceNode, filler, managerNode}, nil
		}},
		{name: "non-core create one byte over the budget", expectedSkippedCreateCount: 1, applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			coreGovernanceNode := newTestReplayNodeContract(t, 1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
			filler := newTestReplayNodeContract(t, 2, testOtherNttGovernanceNamespace, "", int(budgetBytes-testOneReplayNodeEntryBytes-indexEntryOverheadBytes))
			oversizedManagerNode := newTestReplayNodeContract(t, 3, testNamespace, "", testReplayNodeBlobBytes+1)
			index := newBootstrappedTestIndex(t, testParityByteCapBytes, coreGovernanceNode, filler)
			applyTestTransaction(t, index, createdIndexUpdate(oversizedManagerNode))
			return index, []IndexedCoreContract{coreGovernanceNode, filler}, []IndexedCoreContract{oversizedManagerNode}
		}},
		{name: "budget binds: NTT governance create evicts a claimed-roots node", expectedEvictedNodeCount: 1, applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			coreGovernanceNode := newTestReplayNodeContract(t, 1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
			filler := newTestReplayNodeContract(t, 2, testOtherNttGovernanceNamespace, "", int(budgetBytes-testOneReplayNodeEntryBytes-indexEntryOverheadBytes))
			claimedRootsNode := newTestReplayNodeContract(t, 3, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			governanceNode := newTestReplayNodeContract(t, 4, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			index := newBootstrappedTestIndex(t, testParityByteCapBytes, coreGovernanceNode, filler)
			applyTestTransaction(t, index, createdIndexUpdate(claimedRootsNode))
			require.Less(t, index.Status().UsedBytes+testOneReplayNodeEntryBytes, testParityByteCapBytes, "the cap is not binding")
			applyTestTransaction(t, index, createdIndexUpdate(governanceNode))
			return index, []IndexedCoreContract{filler, governanceNode}, []IndexedCoreContract{claimedRootsNode}
		}},
		{name: "cap binds: NTT governance create evicts an NTT manager node", expectedEvictedNodeCount: 1, expectReserveExceeded: true, applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			index, managerNode := newIndexWithTheCapBindingBeforeTheBudget(t)
			governanceNode := newTestReplayNodeContract(t, 5, testNttGovernanceNamespace, "0", testReplayNodeBlobBytes)
			applyTestTransaction(t, index, createdIndexUpdate(governanceNode))
			return index, []IndexedCoreContract{governanceNode}, []IndexedCoreContract{managerNode}
		}},
		{name: "cap binds: NTT manager create evicts nothing", expectedSkippedCreateCount: 1, expectReserveExceeded: true, applyScenario: func(t *testing.T) (*CoreContractIndex, []IndexedCoreContract, []IndexedCoreContract) {
			index, managerNode := newIndexWithTheCapBindingBeforeTheBudget(t)
			otherManagerNode := newTestReplayNodeContract(t, 5, testOtherNamespace, "", testReplayNodeBlobBytes)
			applyTestTransaction(t, index, createdIndexUpdate(otherManagerNode))
			return index, []IndexedCoreContract{managerNode}, []IndexedCoreContract{otherManagerNode}
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index, heldNodes, absentNodes := testCase.applyScenario(t)

			for _, heldNode := range heldNodes {
				require.True(t, indexHoldsContract(index, heldNode.ContractID()), "held %s", heldNode.ContractID())
			}
			for _, absentNode := range absentNodes {
				require.False(t, indexHoldsContract(index, absentNode.ContractID()), "absent %s", absentNode.ContractID())
			}
			status := index.Status()
			require.Equal(t, testCase.expectedSkippedCreateCount, status.SkippedReplayNodeCreateCount)
			require.Equal(t, testCase.expectedEvictedNodeCount, status.EvictedReplayNodeCount)
			require.Equal(t, testCase.expectReserveExceeded, status.ReserveExceeded())
			require.LessOrEqual(t, index.budgetedReplayNodeBytes, budgetBytes)
			require.LessOrEqual(t, status.UsedBytes, testParityByteCapBytes)
			requireUsedBytesMatchLiveContracts(t, index)
		})
	}
}

// newIndexWithTheCapBindingBeforeTheBudget has core governance nodes above the reserve and an NTT manager node, so
// that a node of testOneReplayNodeEntryBytes fits the budget but not the cap.
func newIndexWithTheCapBindingBeforeTheBudget(t *testing.T) (*CoreContractIndex, IndexedCoreContract) {
	t.Helper()
	const coreGovernanceEntryBytes = int64(10_092)
	coreGovernanceNode := newTestReplayNodeContract(t, 1, cantonclient.CoreGovernanceReplayNamespace, "", int(coreGovernanceEntryBytes-indexEntryOverheadBytes))
	freeBelowTheCapBytes := testParityByteCapBytes - genesisUsedBytes - coreGovernanceEntryBytes
	governanceFillerEntryBytes := freeBelowTheCapBytes - testOneReplayNodeEntryBytes
	governanceFiller := newTestReplayNodeContract(t, 2, testOtherNttGovernanceNamespace, "", int(governanceFillerEntryBytes-indexEntryOverheadBytes))
	managerNode := newTestReplayNodeContract(t, 3, testNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testParityByteCapBytes, coreGovernanceNode, governanceFiller)
	applyTestTransaction(t, index, createdIndexUpdate(managerNode))
	require.True(t, indexHoldsContract(index, managerNode.ContractID()))
	require.Equal(t, testParityByteCapBytes, index.Status().UsedBytes, "the cap is full")
	require.LessOrEqual(t, index.budgetedReplayNodeBytes+testOneReplayNodeEntryBytes, testParityReplayNodeBudgetBytes(), "the budget has room")
	return index, managerNode
}

func TestBudgetedReplayNodeBytesFollowArchivesOfNttGovernanceNodes(t *testing.T) {
	archivedGovernanceNode := newTestReplayNodeContract(t, 1, testNttGovernanceNamespace, "0", testReplayNodeBlobBytes)
	heldGovernanceNode := newTestReplayNodeContract(t, 2, testNttGovernanceNamespace, "1", testReplayNodeBlobBytes)
	coreGovernanceNode := newTestReplayNodeContract(t, 3, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testParityByteCapBytes, archivedGovernanceNode, heldGovernanceNode, coreGovernanceNode)
	require.Equal(t, 2*testOneReplayNodeEntryBytes, index.budgetedReplayNodeBytes, "the core governance node is outside the budget")

	applyTestTransaction(t, index, archivedIndexUpdate(archivedGovernanceNode))

	require.Equal(t, testOneReplayNodeEntryBytes, index.budgetedReplayNodeBytes)
	requireUsedBytesMatchLiveContracts(t, index)
}

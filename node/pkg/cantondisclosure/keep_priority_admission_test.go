package cantondisclosure

import (
	"strings"
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

var (
	testNttGovernanceNamespace      = cantonclient.NttGovernanceReplayNamespacePrefix + strings.Repeat("c3", 32)
	testOtherNttGovernanceNamespace = cantonclient.NttGovernanceReplayNamespacePrefix + strings.Repeat("d4", 32)
)

// newTestFillerOfAllButOneReplayNode is an NTT governance node that leaves room for exactly one node of
// testReplayNodeBlobBytes below the replay node byte budget of byteCapBytes.
func newTestFillerOfAllButOneReplayNode(t *testing.T, byteCapBytes int64) IndexedCoreContract {
	t.Helper()
	oneNodeBytes := int64(testReplayNodeBlobBytes) + indexEntryOverheadBytes
	fillerBlobBytes := int(replayNodeByteBudgetBytesOf(byteCapBytes) - genesisUsedBytes - indexEntryOverheadBytes - oneNodeBytes)
	return newTestReplayNodeContract(t, 1, testOtherNttGovernanceNamespace, "", fillerBlobBytes)
}

func indexHoldsContract(index *CoreContractIndex, contractID cantonclient.ContractID) bool {
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	_, isLive := index.contractsByID[contractID]
	return isLive
}

func TestClaimedRootsAndNttGovernanceNodesAreEachAdmittedBeforeNttManagerNodes(t *testing.T) {
	priorityNodeCases := []struct {
		name          string
		namespaceText string
	}{
		{name: "claimed-roots node", namespaceText: cantonclient.ClaimedRootsReplayNamespace},
		{name: "NTT governance node", namespaceText: testNttGovernanceNamespace},
	}
	admissionCases := []struct {
		name  string
		apply func(t *testing.T, filler IndexedCoreContract, managerNode IndexedCoreContract, priorityNode IndexedCoreContract) *CoreContractIndex
	}{
		{name: "bootstrap snapshot", apply: func(t *testing.T, filler IndexedCoreContract, managerNode IndexedCoreContract, priorityNode IndexedCoreContract) *CoreContractIndex {
			return newBootstrappedTestIndex(t, testScopeByteCapBytes, filler, managerNode, priorityNode)
		}},
		{name: "transaction", apply: func(t *testing.T, filler IndexedCoreContract, managerNode IndexedCoreContract, priorityNode IndexedCoreContract) *CoreContractIndex {
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, filler)
			require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1,
				[]coreContractIndexUpdate{createdIndexUpdate(managerNode), createdIndexUpdate(priorityNode)}))
			return index
		}},
	}
	for _, priorityNodeCase := range priorityNodeCases {
		for _, admissionCase := range admissionCases {
			t.Run(priorityNodeCase.name+" in a "+admissionCase.name, func(t *testing.T) {
				filler := newTestFillerOfAllButOneReplayNode(t, testScopeByteCapBytes)
				managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
				priorityNode := newTestReplayNodeContract(t, 3, priorityNodeCase.namespaceText, "", testReplayNodeBlobBytes)
				index := admissionCase.apply(t, filler, managerNode, priorityNode)

				status := index.Status()
				require.Equal(t, 2, status.LiveReplayNodeCount)
				require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
				require.Equal(t, uint64(0), status.EvictedReplayNodeCount, "a lower-priority create of the same transaction is skipped, not evicted")
				require.True(t, indexHoldsContract(index, filler.ContractID()))
				require.True(t, indexHoldsContract(index, priorityNode.ContractID()), "the priority node takes the last room")
				require.False(t, indexHoldsContract(index, managerNode.ContractID()), "the manager node is skipped")
			})
		}
	}
}

func TestNttManagerNodeIsHeldWhenItFitsAfterThePriorityNodes(t *testing.T) {
	filler := newTestFillerOfAllButOneReplayNode(t, testScopeByteCapBytes)
	managerNode := newTestReplayNodeContract(t, 2, testNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testScopeByteCapBytes, managerNode, filler)
	require.Equal(t, 2, index.Status().LiveReplayNodeCount)
	require.Equal(t, uint64(0), index.Status().SkippedReplayNodeCreateCount)
	require.True(t, indexHoldsContract(index, managerNode.ContractID()))
}

func TestBootstrapAdmissionPhaseOfEachReplayNodeFamily(t *testing.T) {
	testCases := []struct {
		name          string
		contract      func(t *testing.T) IndexedCoreContract
		expectedPhase bootstrapAdmissionPhase
	}{
		{name: "singleton", contract: func(t *testing.T) IndexedCoreContract { return testGenesisSingletons(t)[0] }, expectedPhase: admitSingletons},
		{name: "core governance trie", contract: func(t *testing.T) IndexedCoreContract {
			return newTestReplayNodeContract(t, 1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
		}, expectedPhase: admitCoreGovernanceReplayNodes},
		{name: "claimed-roots tree", contract: func(t *testing.T) IndexedCoreContract {
			return newTestReplayNodeContract(t, 1, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
		}, expectedPhase: admitClaimedRootsReplayNodes},
		{name: "NTT governance trie", contract: func(t *testing.T) IndexedCoreContract {
			return newTestReplayNodeContract(t, 1, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
		}, expectedPhase: admitNttGovernanceReplayNodes},
		{name: "NTT manager trie", contract: func(t *testing.T) IndexedCoreContract {
			return newTestReplayNodeContract(t, 1, testNamespace, "", testReplayNodeBlobBytes)
		}, expectedPhase: admitNttManagerReplayNodes},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			require.Equal(t, testCase.expectedPhase, bootstrapAdmissionPhaseOf(testCase.contract(t)))
		})
	}
	require.Equal(t, [...]bootstrapAdmissionPhase{admitSingletons, admitCoreGovernanceReplayNodes, admitNttGovernanceReplayNodes,
		admitClaimedRootsReplayNodes, admitNttManagerReplayNodes}, bootstrapAdmissionPhases)
}

func TestNttGovernanceNodesAreAdmittedBeforeClaimedRootsNodes(t *testing.T) {
	admissionCases := []struct {
		name  string
		apply func(t *testing.T, filler IndexedCoreContract, claimedRootsNode IndexedCoreContract, nttGovernanceNode IndexedCoreContract) *CoreContractIndex
	}{
		{name: "bootstrap snapshot", apply: func(t *testing.T, filler IndexedCoreContract, claimedRootsNode IndexedCoreContract, nttGovernanceNode IndexedCoreContract) *CoreContractIndex {
			return newBootstrappedTestIndex(t, testScopeByteCapBytes, filler, claimedRootsNode, nttGovernanceNode)
		}},
		{name: "transaction", apply: func(t *testing.T, filler IndexedCoreContract, claimedRootsNode IndexedCoreContract, nttGovernanceNode IndexedCoreContract) *CoreContractIndex {
			index := newBootstrappedTestIndex(t, testScopeByteCapBytes, filler)
			require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1,
				[]coreContractIndexUpdate{createdIndexUpdate(claimedRootsNode), createdIndexUpdate(nttGovernanceNode)}))
			return index
		}},
	}
	for _, admissionCase := range admissionCases {
		t.Run(admissionCase.name, func(t *testing.T) {
			filler := newTestFillerOfAllButOneReplayNode(t, testScopeByteCapBytes)
			claimedRootsNode := newTestReplayNodeContract(t, 2, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
			nttGovernanceNode := newTestReplayNodeContract(t, 3, testNttGovernanceNamespace, "", testReplayNodeBlobBytes)
			index := admissionCase.apply(t, filler, claimedRootsNode, nttGovernanceNode)

			require.Equal(t, 2, index.Status().LiveReplayNodeCount)
			require.Equal(t, uint64(1), index.Status().SkippedReplayNodeCreateCount)
			require.True(t, indexHoldsContract(index, nttGovernanceNode.ContractID()), "the NTT governance node takes the last room")
			require.False(t, indexHoldsContract(index, claimedRootsNode.ContractID()), "the claimed-roots node is skipped")
		})
	}
}

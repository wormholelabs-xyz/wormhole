package cantondisclosure

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

func TestReplayNodeEvictionOrderDropsRemovedIDsAndKeepsInsertOrder(t *testing.T) {
	testCases := []struct {
		name                     string
		heldNodeCount            int
		removedNodeCount         int
		expectedLatestHeldSerial int
	}{
		{name: "below the compaction minimum length", heldNodeCount: 10, removedNodeCount: 8, expectedLatestHeldSerial: 2},
		{name: "removals above the held nodes compact", heldNodeCount: 200, removedNodeCount: 150, expectedLatestHeldSerial: 50},
		{name: "every node removed but one", heldNodeCount: 200, removedNodeCount: 199, expectedLatestHeldSerial: 1},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			liveContractsByID := map[cantonclient.ContractID]IndexedCoreContract{}
			var evictionOrder replayNodeEvictionOrder
			for serial := 0; serial < testCase.heldNodeCount; serial++ {
				contract := newTestReplayNodeContract(t, serial+1, cantonclient.ClaimedRootsReplayNamespace, "", testReplayNodeBlobBytes)
				liveContractsByID[contract.ContractID()] = contract
				evictionOrder.recordHeldNode(contract.ContractID(), contract.indexEntryByteCount())
			}
			// Removes the latest nodes first, so the remaining nodes are serials 1 to heldNodeCount-removedNodeCount.
			for serial := testCase.heldNodeCount; serial > testCase.heldNodeCount-testCase.removedNodeCount; serial-- {
				contractID := testContractID(t, serial)
				entryBytes := liveContractsByID[contractID].indexEntryByteCount()
				delete(liveContractsByID, contractID)
				evictionOrder.recordRemovedNode(entryBytes, liveContractsByID)
			}

			require.Equal(t, testCase.heldNodeCount-testCase.removedNodeCount, evictionOrder.heldNodeCount)
			require.Equal(t, int64(evictionOrder.heldNodeCount)*testOneReplayNodeEntryBytes, evictionOrder.heldBytes)
			require.LessOrEqual(t, len(evictionOrder.insertOrderedContractIDs), max(evictionOrderCompactionMinimumLength, evictionOrder.heldNodeCount+evictionOrder.heldNodeCount/2+1))
			require.Equal(t, testContractID(t, testCase.expectedLatestHeldSerial), evictionOrder.dropRemovedTailAndReturnLatestHeldContractID(liveContractsByID))
		})
	}
}

func TestReplayNodeEvictionOrderRefusesMalformedUse(t *testing.T) {
	testCases := []struct {
		name   string
		misuse func(t *testing.T)
	}{
		{name: "latest node of an empty order", misuse: func(*testing.T) {
			var evictionOrder replayNodeEvictionOrder
			evictionOrder.dropRemovedTailAndReturnLatestHeldContractID(map[cantonclient.ContractID]IndexedCoreContract{})
		}},
		{name: "held node of zero bytes", misuse: func(t *testing.T) {
			var evictionOrder replayNodeEvictionOrder
			evictionOrder.recordHeldNode(testContractID(t, 1), 0)
		}},
		{name: "removal from an empty order", misuse: func(*testing.T) {
			var evictionOrder replayNodeEvictionOrder
			evictionOrder.recordRemovedNode(testOneReplayNodeEntryBytes, map[cantonclient.ContractID]IndexedCoreContract{})
		}},
		{name: "held count without a live listed node", misuse: func(t *testing.T) {
			var evictionOrder replayNodeEvictionOrder
			evictionOrder.recordHeldNode(testContractID(t, 1), testOneReplayNodeEntryBytes)
			evictionOrder.dropRemovedTailAndReturnLatestHeldContractID(map[cantonclient.ContractID]IndexedCoreContract{})
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			require.Panics(t, func() { testCase.misuse(t) })
		})
	}
}

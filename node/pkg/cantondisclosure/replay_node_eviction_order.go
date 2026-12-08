package cantondisclosure

import (
	"fmt"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

// evictionOrderCompactionMinimumLength keeps a small eviction order from compacting on every removal.
const evictionOrderCompactionMinimumLength = 64

// replayNodeEvictionOrder is the held nodes of one evictable keep priority family, in insert order.
// A removed contract id stays in insertOrderedContractIDs until an eviction pops it or a compaction drops it. Canton
// creates each contract id once, so an id that is not live is a removed node.
// Memory: at most max(evictionOrderCompactionMinimumLength, 2*heldNodeCount) ids plus slice growth, inside the
// headroom of indexEntryOverheadBytes.
type replayNodeEvictionOrder struct {
	insertOrderedContractIDs []cantonclient.ContractID
	heldNodeCount            int
	heldBytes                int64
}

func (order *replayNodeEvictionOrder) recordHeldNode(contractID cantonclient.ContractID, entryBytes int64) {
	if entryBytes <= 0 {
		panic(fmt.Sprintf("cantondisclosure: eviction order entry of %d bytes", entryBytes))
	}
	order.insertOrderedContractIDs = append(order.insertOrderedContractIDs, contractID)
	order.heldNodeCount++
	order.heldBytes += entryBytes
}

// recordRemovedNode counts a removal. Call it after the node left liveContractsByID.
func (order *replayNodeEvictionOrder) recordRemovedNode(entryBytes int64, liveContractsByID map[cantonclient.ContractID]IndexedCoreContract) {
	order.heldNodeCount--
	order.heldBytes -= entryBytes
	if order.heldNodeCount < 0 {
		panic("cantondisclosure: eviction order holds a negative node count")
	}
	if order.heldBytes < 0 {
		panic("cantondisclosure: eviction order holds negative bytes")
	}
	removedIDCount := len(order.insertOrderedContractIDs) - order.heldNodeCount
	if len(order.insertOrderedContractIDs) > evictionOrderCompactionMinimumLength && removedIDCount > order.heldNodeCount {
		order.dropRemovedContractIDs(liveContractsByID)
	}
}

// dropRemovedContractIDs keeps the live ids in their insert order.
func (order *replayNodeEvictionOrder) dropRemovedContractIDs(liveContractsByID map[cantonclient.ContractID]IndexedCoreContract) {
	heldContractIDs := make([]cantonclient.ContractID, 0, order.heldNodeCount)
	for _, contractID := range order.insertOrderedContractIDs {
		if _, isLive := liveContractsByID[contractID]; isLive {
			heldContractIDs = append(heldContractIDs, contractID)
		}
	}
	if len(heldContractIDs) != order.heldNodeCount {
		panic(fmt.Sprintf("cantondisclosure: eviction order lists %d live nodes, expected %d", len(heldContractIDs), order.heldNodeCount))
	}
	order.insertOrderedContractIDs = heldContractIDs
}

// latestHeldNode pops removed ids from the end and returns the latest live id. The order must hold a node.
func (order *replayNodeEvictionOrder) latestHeldNode(liveContractsByID map[cantonclient.ContractID]IndexedCoreContract) cantonclient.ContractID {
	if order.heldNodeCount == 0 {
		panic("cantondisclosure: latest node of an empty eviction order")
	}
	// Bounded by the listed ids.
	for len(order.insertOrderedContractIDs) > 0 {
		lastIndex := len(order.insertOrderedContractIDs) - 1
		contractID := order.insertOrderedContractIDs[lastIndex]
		if _, isLive := liveContractsByID[contractID]; isLive {
			return contractID
		}
		order.insertOrderedContractIDs = order.insertOrderedContractIDs[:lastIndex]
	}
	panic("cantondisclosure: eviction order lists no live node")
}

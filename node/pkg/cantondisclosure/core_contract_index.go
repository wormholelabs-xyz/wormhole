package cantondisclosure

import (
	"errors"
	"fmt"
	"maps"
	"strings"
	"sync"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

// ProductionIndexByteCapBytes is the production byte cap of a CoreContractIndex: 4 GiB.
const ProductionIndexByteCapBytes int64 = 4 << 30

// maxIndexByteCapBytes keeps usedBytes*100 inside int64.
const maxIndexByteCapBytes int64 = 1 << 40

// byteCapWarningPercent is the used-byte percentage of the cap at which readiness is IndexReadinessReadyNearByteCap.
const byteCapWarningPercent = 80

// percentDenominator converts a percent to a fraction.
const percentDenominator = 100

// replayNodeByteBudgetPercent is the share of the cap that the ReplayNodes outside the core governance trie can use.
// The rest of the cap is the reserve of the singletons and the core governance trie nodes.
const replayNodeByteBudgetPercent = 90

// replayNodeByteBudgetBytesOf is the bytes that the ReplayNodes outside the core governance trie can use.
// SECURITY: the snapshot reader charges the same nodes against the same limit, so that a complete snapshot fits.
func replayNodeByteBudgetBytesOf(byteCapBytes int64) int64 {
	return byteCapBytes * replayNodeByteBudgetPercent / percentDenominator
}

// maxCoreContractUpdatesPerTransaction bounds one ApplyTransaction call.
const maxCoreContractUpdatesPerTransaction = 1 << 16

type indexLifecycle int

const (
	indexLifecycleAwaitingBootstrap indexLifecycle = iota + 1
	indexLifecycleLive
	indexLifecycleInconsistent
)

// CoreContractIndex holds the live disclosed core contracts of one guardianGovernance party with their
// created event blobs and the GuardianGovernanceReplayNodes: the claimed-roots tree, the core governance trie and the
// NTT governance and NTT manager tries. An integrator reads its own ReplayNodes.
// One goroutine applies the snapshot and the transactions; any goroutine can look up.
type CoreContractIndex struct {
	guardianGovernance        cantonclient.PartyID
	byteCapBytes              int64
	replayNodeByteBudgetBytes int64

	mutex                               sync.RWMutex
	lifecycle                           indexLifecycle
	offset                              int64
	usedBytes                           int64
	contractsByID                       map[cantonclient.ContractID]IndexedCoreContract
	singletonContractIDsByTemplate      map[cantonclient.CoreContractTemplate]map[cantonclient.ContractID]struct{}
	replayNodeContractIDsByLocation     map[replayNodeLocation][]cantonclient.ContractID
	liveReplayNodeCount                 int
	ignoredUnknownArchiveCount          uint64
	ignoredUnheldReplayNodeArchiveCount uint64
	// budgetedReplayNodeBytes is the entry bytes of the held ReplayNodes outside the core governance trie.
	budgetedReplayNodeBytes int64
	// replayNodesLeftOutAtByteBudget: the index lacks a ReplayNode of the ledger: a create did not fit the replay node
	// byte budget, or an eviction made room for a node of a higher keep priority. Held ReplayNodes keep serving; a
	// covering lookup miss is ErrReplayNodeMissAfterByteCapSkip until a rebuild.
	replayNodesLeftOutAtByteBudget bool
	// bootstrapFullReadEndedEarly: the bootstrap snapshot lacks the ReplayNodes after its full read ended at the entry
	// ceiling or deadline. Held ReplayNodes keep serving; a covering lookup miss is ErrReplayNodeMissAfterEarlyFullReadEnd.
	bootstrapFullReadEndedEarly  bool
	skippedReplayNodeCreateCount uint64
	evictedReplayNodeCount       uint64
	// SECURITY: a live create evicts held nodes of a lower keep priority, as the snapshot reader does, so that
	// permissionless growth cannot keep a fitting NTT governance or claimed-roots node out of the index.
	claimedRootsEvictionOrder replayNodeEvictionOrder
	nttManagerEvictionOrder   replayNodeEvictionOrder
	// lookupsSuspended: a resnapshot found a stale or missing contract. The index keeps applying updates.
	lookupsSuspended bool
}

// IndexStatus is a point-in-time copy of the index counters.
type IndexStatus struct {
	Readiness           IndexReadiness
	Offset              int64
	UsedBytes           int64
	ByteCapBytes        int64
	LiveContractCount   int
	LiveReplayNodeCount int
	// IgnoredUnknownArchiveCount counts archives of unknown singleton contract ids.
	IgnoredUnknownArchiveCount uint64
	// IgnoredUnheldReplayNodeArchiveCount counts archives of GuardianGovernanceReplayNodes that the index skipped.
	IgnoredUnheldReplayNodeArchiveCount uint64
	ReplayNodesLeftOutAtByteBudget      bool
	// SkippedReplayNodeCreateCount counts the GuardianGovernanceReplayNode creates skipped at the byte budget.
	SkippedReplayNodeCreateCount uint64
	// EvictedReplayNodeCount counts the held GuardianGovernanceReplayNodes evicted for a node of a higher keep priority.
	EvictedReplayNodeCount uint64
	// BootstrapFullReadEndedEarly: the bootstrap snapshot came from a full read that ended at its entry ceiling or deadline.
	BootstrapFullReadEndedEarly bool
	// ReserveUsedBytes is the share of UsedBytes that the singletons and the core governance trie nodes use.
	ReserveUsedBytes int64
	// ReserveBytes is the share of the byte cap above the replay node byte budget.
	ReserveBytes int64
}

// ReserveExceeded is true when the singletons and the core governance trie nodes use more than the reserve. The
// byte cap then binds before the replay node byte budget, and a singleton create can reach the cap.
func (status IndexStatus) ReserveExceeded() bool {
	return status.ReserveUsedBytes > status.ReserveBytes
}

// CoreContractLookupResult is a live contract and the index offset at which it is live.
type CoreContractLookupResult struct {
	contract          IndexedCoreContract
	liveAtIndexOffset int64
}

func (result CoreContractLookupResult) Contract() IndexedCoreContract { return result.contract }

func (result CoreContractLookupResult) LiveAtIndexOffset() int64 { return result.liveAtIndexOffset }

// NewCoreContractIndex returns an index that waits for its bootstrap snapshot.
// byteCapBytes bounds the blob bytes plus indexEntryOverheadBytes per entry.
func NewCoreContractIndex(guardianGovernance cantonclient.PartyID, byteCapBytes int64) (*CoreContractIndex, error) {
	if guardianGovernance == (cantonclient.PartyID{}) {
		return nil, errors.New("cantondisclosure: missing guardianGovernance party")
	}
	if byteCapBytes <= indexEntryOverheadBytes {
		return nil, fmt.Errorf("cantondisclosure: byte cap %d is not above the entry overhead %d", byteCapBytes, indexEntryOverheadBytes)
	}
	if byteCapBytes > maxIndexByteCapBytes {
		return nil, fmt.Errorf("cantondisclosure: byte cap %d exceeds %d", byteCapBytes, maxIndexByteCapBytes)
	}
	singletonContractIDsByTemplate := make(map[cantonclient.CoreContractTemplate]map[cantonclient.ContractID]struct{}, len(singletonTemplates))
	for _, template := range singletonTemplates {
		singletonContractIDsByTemplate[template] = map[cantonclient.ContractID]struct{}{}
	}
	return &CoreContractIndex{
		guardianGovernance:              guardianGovernance,
		byteCapBytes:                    byteCapBytes,
		replayNodeByteBudgetBytes:       replayNodeByteBudgetBytesOf(byteCapBytes),
		lifecycle:                       indexLifecycleAwaitingBootstrap,
		contractsByID:                   map[cantonclient.ContractID]IndexedCoreContract{},
		singletonContractIDsByTemplate:  singletonContractIDsByTemplate,
		replayNodeContractIDsByLocation: map[replayNodeLocation][]cantonclient.ContractID{},
	}, nil
}

// ApplyBootstrapSnapshot applies the active core contracts at offset. Call it once, before ApplyTransaction.
func (index *CoreContractIndex) ApplyBootstrapSnapshot(offset int64, snapshot []cantonclient.CreatedCoreContract) error {
	return index.applyCreatedBootstrapSnapshot(offset, snapshot, cantonclient.ReplayNodeTruncationNone)
}

// ApplyTruncatedBootstrapSnapshot applies a snapshot that lacks some GuardianGovernanceReplayNodes.
// The index starts at IndexReadinessByteCapReached: its ReplayNodes serve, and a covering lookup miss is
// ErrReplayNodeMissAfterByteCapSkip.
func (index *CoreContractIndex) ApplyTruncatedBootstrapSnapshot(offset int64, snapshot []cantonclient.CreatedCoreContract) error {
	return index.applyCreatedBootstrapSnapshot(offset, snapshot, cantonclient.ReplayNodeTruncationReplayNodeLimit)
}

// ApplyEarlyFullReadEndBootstrapSnapshot applies a snapshot whose full read ended at its entry ceiling or deadline.
// The index starts at IndexReadinessFullReadEndedEarly: its ReplayNodes serve, and a covering lookup miss is
// ErrReplayNodeMissAfterEarlyFullReadEnd.
func (index *CoreContractIndex) ApplyEarlyFullReadEndBootstrapSnapshot(offset int64, snapshot []cantonclient.CreatedCoreContract, fullReadEnd cantonclient.ReplayNodeTruncation) error {
	if !fullReadEnd.EndsTheFullReadEarly() {
		return fmt.Errorf("cantondisclosure: truncation %s does not end the full read early", fullReadEnd)
	}
	return index.applyCreatedBootstrapSnapshot(offset, snapshot, fullReadEnd)
}

func (index *CoreContractIndex) applyCreatedBootstrapSnapshot(offset int64, snapshot []cantonclient.CreatedCoreContract, replayNodeTruncation cantonclient.ReplayNodeTruncation) error {
	if len(snapshot) > cantonclient.MaxActiveCoreContractsPerSnapshot {
		return fmt.Errorf("cantondisclosure: bootstrap snapshot of %d contracts exceeds %d", len(snapshot), cantonclient.MaxActiveCoreContractsPerSnapshot)
	}
	contracts, err := index.indexedContractsFromSnapshot(snapshot)
	if err != nil {
		return fmt.Errorf("cantondisclosure: bootstrap snapshot at offset %d: %w", offset, err)
	}
	return index.applyBootstrapSnapshot(offset, contracts, replayNodeTruncation)
}

// ApplyTransaction applies every update of the transaction at offset in one step.
// offset must exceed the index offset, and every update must carry offset.
//
// The archives apply first, then the creates in the bootstrap admission order.
//
// SECURITY: a duplicate create, a create of a contract that the same transaction
// archives, an archive whose template differs from the live entry, or a singleton
// above the byte cap makes the index terminal (inconsistent), and every lookup then
// fails. A ReplayNode create above its byte budget evicts held nodes of a lower keep
// priority when that makes room, and is skipped otherwise; the held contracts keep serving.
func (index *CoreContractIndex) ApplyTransaction(offset int64, updates []cantonclient.CoreContractUpdate) error {
	if len(updates) < 1 || len(updates) > maxCoreContractUpdatesPerTransaction {
		return fmt.Errorf("%w: %d updates at offset %d, expected [1, %d]", ErrTransactionUpdateCount, len(updates), offset, maxCoreContractUpdatesPerTransaction)
	}
	indexUpdates := make([]coreContractIndexUpdate, 0, len(updates))
	for updateIndex, update := range updates {
		indexUpdate, err := indexUpdateFromCoreContractUpdate(update, offset, index.guardianGovernance)
		if err != nil {
			return fmt.Errorf("cantondisclosure: transaction at offset %d: update %d: %w", offset, updateIndex, err)
		}
		indexUpdates = append(indexUpdates, indexUpdate)
	}
	return index.applyTransactionUpdates(offset, indexUpdates)
}

// AdvanceOffset moves the index offset to an offset checkpoint. The stream refuses a transaction without core contract events.
func (index *CoreContractIndex) AdvanceOffset(offset int64) error {
	index.mutex.Lock()
	defer index.mutex.Unlock()
	if err := index.checkAcceptsTransactionsLocked(); err != nil {
		return err
	}
	if offset <= index.offset {
		return fmt.Errorf("%w: offset %d after index offset %d", ErrOffsetNotIncreasing, offset, index.offset)
	}
	index.offset = offset
	index.checkInvariantsLocked()
	return nil
}

// SuspendLookupsUntilReplaced fails every lookup from now on with IndexReadinessResnapshotDifference.
// The index keeps applying updates until the writer swaps in its replacement.
func (index *CoreContractIndex) SuspendLookupsUntilReplaced() {
	index.mutex.Lock()
	defer index.mutex.Unlock()
	if index.lifecycle == indexLifecycleAwaitingBootstrap {
		panic("cantondisclosure: suspend the lookups of an index without a bootstrap snapshot")
	}
	index.lookupsSuspended = true
	if index.readinessLocked().ServesLookups() {
		panic("cantondisclosure: suspended index serves lookups")
	}
}

// CompareWithSnapshot compares the live index with a snapshot read at the index offset.
func (index *CoreContractIndex) CompareWithSnapshot(snapshotOffset int64, snapshot []cantonclient.CreatedCoreContract) (SnapshotComparison, error) {
	if len(snapshot) > cantonclient.MaxActiveCoreContractsPerSnapshot {
		return SnapshotComparison{}, fmt.Errorf("cantondisclosure: snapshot of %d contracts exceeds %d", len(snapshot), cantonclient.MaxActiveCoreContractsPerSnapshot)
	}
	contracts, err := index.indexedContractsFromSnapshot(snapshot)
	if err != nil {
		return SnapshotComparison{}, fmt.Errorf("cantondisclosure: snapshot at offset %d: %w", snapshotOffset, err)
	}
	return index.compareWithIndexedSnapshot(snapshotOffset, contracts)
}

func (index *CoreContractIndex) indexedContractsFromSnapshot(snapshot []cantonclient.CreatedCoreContract) ([]IndexedCoreContract, error) {
	return indexedContractsFromSnapshotOf(snapshot, index.guardianGovernance)
}

// indexedContractsFromSnapshotOf converts every snapshot contract and requires guardianGovernance on each.
func indexedContractsFromSnapshotOf(snapshot []cantonclient.CreatedCoreContract, guardianGovernance cantonclient.PartyID) ([]IndexedCoreContract, error) {
	contracts := make([]IndexedCoreContract, 0, len(snapshot))
	for contractIndex, created := range snapshot {
		contract, err := indexedCoreContractFromCreated(created, guardianGovernance)
		if err != nil {
			return nil, fmt.Errorf("contract %d: %w", contractIndex, err)
		}
		contracts = append(contracts, contract)
	}
	if len(contracts) != len(snapshot) {
		panic("cantondisclosure: snapshot conversion lost contracts")
	}
	return contracts, nil
}

func (index *CoreContractIndex) applyBootstrapSnapshot(offset int64, contracts []IndexedCoreContract, replayNodeTruncation cantonclient.ReplayNodeTruncation) error {
	switch replayNodeTruncation {
	case cantonclient.ReplayNodeTruncationNone, cantonclient.ReplayNodeTruncationReplayNodeLimit,
		cantonclient.ReplayNodeTruncationEntryCeiling, cantonclient.ReplayNodeTruncationFullReadDeadline:
	default:
		return fmt.Errorf("cantondisclosure: unknown replay node truncation %s", replayNodeTruncation)
	}
	index.mutex.Lock()
	defer index.mutex.Unlock()
	if index.lifecycle != indexLifecycleAwaitingBootstrap {
		return fmt.Errorf("%w (readiness %s)", ErrIndexAlreadyBootstrapped, index.readinessLocked())
	}
	if offset < 0 {
		return fmt.Errorf("cantondisclosure: negative bootstrap offset %d", offset)
	}
	if len(contracts) > cantonclient.MaxActiveCoreContractsPerSnapshot {
		return fmt.Errorf("cantondisclosure: bootstrap snapshot of %d contracts exceeds %d", len(contracts), cantonclient.MaxActiveCoreContractsPerSnapshot)
	}
	index.replayNodesLeftOutAtByteBudget = replayNodeTruncation == cantonclient.ReplayNodeTruncationReplayNodeLimit
	index.bootstrapFullReadEndedEarly = replayNodeTruncation.EndsTheFullReadEarly()
	// Singletons, then the GuardianGovernanceReplayNodes in GuardianGovernanceKeepPriority order: a node earlier in the
	// snapshot must not take the bytes of a contract of a higher priority.
	for _, admissionPhase := range bootstrapAdmissionPhases {
		for contractIndex, contract := range contracts {
			if bootstrapAdmissionPhaseOf(contract) != admissionPhase {
				continue
			}
			if err := index.insertContractLocked(contract); err != nil {
				return fmt.Errorf("cantondisclosure: bootstrap snapshot at offset %d: contract %d: %w", offset, contractIndex, err)
			}
		}
	}
	index.offset = offset
	index.lifecycle = indexLifecycleLive
	if index.evictedReplayNodeCount != 0 {
		panic("cantondisclosure: bootstrap admission order evicted a replay node")
	}
	if uint64(len(index.contractsByID))+index.skippedReplayNodeCreateCount != uint64(len(contracts)) {
		panic("cantondisclosure: bootstrap live and skipped contract counts differ from the snapshot")
	}
	index.checkInvariantsLocked()
	return nil
}

func (index *CoreContractIndex) applyTransactionUpdates(offset int64, updates []coreContractIndexUpdate) error {
	index.mutex.Lock()
	defer index.mutex.Unlock()
	if err := index.checkAcceptsTransactionsLocked(); err != nil {
		return err
	}
	if offset <= index.offset {
		return fmt.Errorf("%w: offset %d after index offset %d", ErrOffsetNotIncreasing, offset, index.offset)
	}
	if len(updates) < 1 || len(updates) > maxCoreContractUpdatesPerTransaction {
		return fmt.Errorf("%w: %d updates at offset %d, expected [1, %d]", ErrTransactionUpdateCount, len(updates), offset, maxCoreContractUpdatesPerTransaction)
	}
	archivedContractIDs := make(map[cantonclient.ContractID]struct{}, len(updates))
	for updateIndex, update := range updates {
		if update.kind != cantonclient.CoreContractUpdateKindCreated && update.kind != cantonclient.CoreContractUpdateKindArchived {
			return fmt.Errorf("cantondisclosure: transaction at offset %d: update %d has unknown kind %d", offset, updateIndex, int(update.kind))
		}
		if update.kind == cantonclient.CoreContractUpdateKindArchived {
			archivedContractIDs[update.archived.contractID] = struct{}{}
		}
	}
	// SECURITY: the reordering below needs disjoint create and archive sets, which an ACS_DELTA transaction has.
	for updateIndex, update := range updates {
		if _, isArchived := archivedContractIDs[update.created.contractID]; update.kind == cantonclient.CoreContractUpdateKindCreated && isArchived {
			index.lifecycle = indexLifecycleInconsistent
			return fmt.Errorf("%w: transaction at offset %d: update %d creates %s, which the transaction archives", ErrIndexInconsistent, offset, updateIndex, update.created.contractID)
		}
	}
	// SECURITY: archives free bytes first; then creates in the bootstrap admission order, so that a replay node
	// create cannot take the bytes of a singleton or a node of a higher keep priority in the same transaction.
	appliedUpdateCount := 0
	for updateIndex, update := range updates {
		if update.kind != cantonclient.CoreContractUpdateKindArchived {
			continue
		}
		if err := index.removeArchivedContractLocked(update.archived); err != nil {
			return fmt.Errorf("cantondisclosure: transaction at offset %d: update %d: %w", offset, updateIndex, err)
		}
		appliedUpdateCount++
	}
	for _, admissionPhase := range bootstrapAdmissionPhases {
		for updateIndex, update := range updates {
			if update.kind != cantonclient.CoreContractUpdateKindCreated || bootstrapAdmissionPhaseOf(update.created) != admissionPhase {
				continue
			}
			if err := index.insertContractLocked(update.created); err != nil {
				return fmt.Errorf("cantondisclosure: transaction at offset %d: update %d: %w", offset, updateIndex, err)
			}
			appliedUpdateCount++
		}
	}
	if appliedUpdateCount != len(updates) {
		panic(fmt.Sprintf("cantondisclosure: applied %d of %d transaction updates", appliedUpdateCount, len(updates)))
	}
	index.offset = offset
	index.checkInvariantsLocked()
	return nil
}

// isChargedToReplayNodeBudget: every ReplayNode outside the core governance trie.
// SECURITY: a governance relay needs the covering core governance trie node; app trie growth must not push it out.
func isChargedToReplayNodeBudget(keepPriority cantonclient.GuardianGovernanceKeepPriority) bool {
	switch keepPriority {
	case cantonclient.KeepPriorityCoreGovernanceTrie:
		return false
	case cantonclient.KeepPriorityNttGovernanceTries, cantonclient.KeepPriorityClaimedRootsTree, cantonclient.KeepPriorityNttManagerTries:
		return true
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown keep priority %s", keepPriority))
	}
}

// replayNodeFitsWithRoomForLocked is true when a ReplayNode of entryBytes fits the byte cap, and the replay node
// byte budget for a node outside the core governance trie, after freeing freedBytes of budgeted nodes.
func (index *CoreContractIndex) replayNodeFitsWithRoomForLocked(entryBytes int64, keepPriority cantonclient.GuardianGovernanceKeepPriority, freedBytes int64) bool {
	fitsTheByteCap := entryBytes <= index.byteCapBytes-index.usedBytes+freedBytes
	if !isChargedToReplayNodeBudget(keepPriority) {
		return fitsTheByteCap
	}
	fitsTheReplayNodeBudget := entryBytes <= index.replayNodeByteBudgetBytes-index.budgetedReplayNodeBytes+freedBytes
	return fitsTheByteCap && fitsTheReplayNodeBudget
}

type bootstrapAdmissionPhase int

const (
	admitSingletons bootstrapAdmissionPhase = iota + 1
	admitCoreGovernanceReplayNodes
	admitNttGovernanceReplayNodes
	admitClaimedRootsReplayNodes
	admitNttManagerReplayNodes
)

// bootstrapAdmissionPhases is the create order of a bootstrap snapshot and of one transaction.
var bootstrapAdmissionPhases = [...]bootstrapAdmissionPhase{
	admitSingletons,
	admitCoreGovernanceReplayNodes,
	admitNttGovernanceReplayNodes,
	admitClaimedRootsReplayNodes,
	admitNttManagerReplayNodes,
}

func bootstrapAdmissionPhaseOf(contract IndexedCoreContract) bootstrapAdmissionPhase {
	location, isReplayNode := contract.replayNodeLocationOf()
	if !isReplayNode {
		return admitSingletons
	}
	keepPriority := location.namespace.GuardianGovernanceKeepPriority()
	switch keepPriority {
	case cantonclient.KeepPriorityCoreGovernanceTrie:
		return admitCoreGovernanceReplayNodes
	case cantonclient.KeepPriorityNttGovernanceTries:
		return admitNttGovernanceReplayNodes
	case cantonclient.KeepPriorityClaimedRootsTree:
		return admitClaimedRootsReplayNodes
	case cantonclient.KeepPriorityNttManagerTries:
		return admitNttManagerReplayNodes
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown keep priority %s", keepPriority))
	}
}

func (index *CoreContractIndex) checkAcceptsTransactionsLocked() error {
	switch index.lifecycle {
	case indexLifecycleAwaitingBootstrap:
		return ErrIndexNotBootstrapped
	case indexLifecycleLive:
		return nil
	case indexLifecycleInconsistent:
		return IndexNotReadyError{Readiness: index.readinessLocked()}
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown index lifecycle %d", int(index.lifecycle)))
	}
}

// insertContractLocked refuses a live contract id and makes the index terminal. A GuardianGovernanceReplayNode that
// does not fit evicts held nodes of a lower keep priority when that makes room, and is skipped otherwise. Every node
// must fit the byte cap; a node outside the core governance trie must also fit the replay node byte budget. A
// singleton above the byte cap makes the index terminal.
func (index *CoreContractIndex) insertContractLocked(contract IndexedCoreContract) error {
	if _, isLive := index.contractsByID[contract.contractID]; isLive {
		index.lifecycle = indexLifecycleInconsistent
		return fmt.Errorf("%w: %s %s", ErrDuplicateCreate, contract.template, contract.contractID)
	}
	entryBytes := contract.indexEntryByteCount()
	location, isReplayNode := contract.replayNodeLocationOf()
	if isReplayNode {
		keepPriority := location.namespace.GuardianGovernanceKeepPriority()
		if !index.replayNodeFitsWithRoomForLocked(entryBytes, keepPriority, 0) {
			index.evictLowerPriorityReplayNodesToFitLocked(entryBytes, keepPriority)
		}
		if !index.replayNodeFitsWithRoomForLocked(entryBytes, keepPriority, 0) {
			index.replayNodesLeftOutAtByteBudget = true
			index.skippedReplayNodeCreateCount++
			return nil
		}
	} else if entryBytes > index.byteCapBytes-index.usedBytes {
		index.lifecycle = indexLifecycleInconsistent
		return ByteCapExceededError{UsedBytes: index.usedBytes, EntryBytes: entryBytes, CapBytes: index.byteCapBytes}
	}
	index.contractsByID[contract.contractID] = contract
	index.usedBytes += entryBytes
	if isReplayNode {
		index.replayNodeContractIDsByLocation[location] = append(index.replayNodeContractIDsByLocation[location], contract.contractID)
		index.liveReplayNodeCount++
		keepPriority := location.namespace.GuardianGovernanceKeepPriority()
		if isChargedToReplayNodeBudget(keepPriority) {
			index.budgetedReplayNodeBytes += entryBytes
		}
		if evictionOrder := index.evictionOrderOf(keepPriority); evictionOrder != nil {
			evictionOrder.recordHeldNode(contract.contractID, entryBytes)
		}
	} else {
		index.singletonContractIDsByTemplate[contract.template][contract.contractID] = struct{}{}
	}
	if index.usedBytes > index.byteCapBytes {
		panic("cantondisclosure: used bytes exceed the byte cap after an insert")
	}
	return nil
}

// removeArchivedContractLocked matches by contract id. An unknown contract id is counted and ignored:
// the index serves only the contracts it holds, and the snapshot comparison reports any drift.
func (index *CoreContractIndex) removeArchivedContractLocked(archived archivedCoreContract) error {
	contract, isLive := index.contractsByID[archived.contractID]
	if !isLive {
		if archived.template == cantonclient.CoreContractTemplateGuardianGovernanceReplayNode {
			index.ignoredUnheldReplayNodeArchiveCount++
			return nil
		}
		index.ignoredUnknownArchiveCount++
		return nil
	}
	if contract.template != archived.template {
		index.lifecycle = indexLifecycleInconsistent
		return fmt.Errorf("%w: archive of %s names template %s, live entry is %s", ErrIndexInconsistent, archived.contractID, archived.template, contract.template)
	}
	index.removeHeldContractLocked(contract)
	return nil
}

// removeHeldContractLocked removes a live contract from every index structure.
func (index *CoreContractIndex) removeHeldContractLocked(contract IndexedCoreContract) {
	if _, isLive := index.contractsByID[contract.contractID]; !isLive {
		panic(fmt.Sprintf("cantondisclosure: remove %s, which is not live", contract.contractID))
	}
	delete(index.contractsByID, contract.contractID)
	index.usedBytes -= contract.indexEntryByteCount()
	if location, isReplayNode := contract.replayNodeLocationOf(); isReplayNode {
		index.removeReplayNodeLocationLocked(location, contract.contractID)
		index.liveReplayNodeCount--
		keepPriority := location.namespace.GuardianGovernanceKeepPriority()
		if isChargedToReplayNodeBudget(keepPriority) {
			index.budgetedReplayNodeBytes -= contract.indexEntryByteCount()
		}
		if index.budgetedReplayNodeBytes < 0 {
			panic("cantondisclosure: budgeted replay node bytes are negative after a removal")
		}
		if evictionOrder := index.evictionOrderOf(keepPriority); evictionOrder != nil {
			evictionOrder.recordRemovedNode(contract.indexEntryByteCount(), index.contractsByID)
		}
	} else {
		delete(index.singletonContractIDsByTemplate[contract.template], contract.contractID)
	}
	if index.usedBytes < 0 {
		panic("cantondisclosure: used bytes are negative after a removal")
	}
}

// evictionOrderOf is the eviction order of the held nodes of keepPriority; nil for the two governance families.
func (index *CoreContractIndex) evictionOrderOf(keepPriority cantonclient.GuardianGovernanceKeepPriority) *replayNodeEvictionOrder {
	switch keepPriority {
	case cantonclient.KeepPriorityClaimedRootsTree:
		return &index.claimedRootsEvictionOrder
	case cantonclient.KeepPriorityNttManagerTries:
		return &index.nttManagerEvictionOrder
	case cantonclient.KeepPriorityCoreGovernanceTrie, cantonclient.KeepPriorityNttGovernanceTries:
		return nil
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown keep priority %s", keepPriority))
	}
}

// evictionOrdersBelow is the eviction orders that a node of keepPriority evicts from, the lowest family first. It
// matches the tiers of the snapshot reader. A core governance trie node has the byte cap as its budget.
func (index *CoreContractIndex) evictionOrdersBelow(keepPriority cantonclient.GuardianGovernanceKeepPriority) []*replayNodeEvictionOrder {
	switch keepPriority {
	case cantonclient.KeepPriorityNttGovernanceTries:
		return []*replayNodeEvictionOrder{&index.nttManagerEvictionOrder, &index.claimedRootsEvictionOrder}
	case cantonclient.KeepPriorityClaimedRootsTree:
		return []*replayNodeEvictionOrder{&index.nttManagerEvictionOrder}
	case cantonclient.KeepPriorityCoreGovernanceTrie, cantonclient.KeepPriorityNttManagerTries:
		return nil
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown keep priority %s", keepPriority))
	}
}

// evictLowerPriorityReplayNodesToFitLocked evicts the latest held nodes of the families below keepPriority, the lowest
// family first, until a node of entryBytes fits the byte cap and the replay node byte budget. Each evicted node is
// charged to both, so each eviction frees its bytes on both. It evicts only when evicting all of them makes room.
// Each eviction leaves the index without a ledger node, so it sets replayNodesLeftOutAtByteBudget.
func (index *CoreContractIndex) evictLowerPriorityReplayNodesToFitLocked(entryBytes int64, keepPriority cantonclient.GuardianGovernanceKeepPriority) {
	evictionOrders := index.evictionOrdersBelow(keepPriority)
	evictableBytes := int64(0)
	for _, evictionOrder := range evictionOrders {
		evictableBytes += evictionOrder.heldBytes
	}
	if !index.replayNodeFitsWithRoomForLocked(entryBytes, keepPriority, evictableBytes) {
		return
	}
	usedBytesBefore := index.usedBytes
	for _, evictionOrder := range evictionOrders {
		// Bounded by the held nodes of the family.
		for evictionOrder.heldNodeCount > 0 && !index.replayNodeFitsWithRoomForLocked(entryBytes, keepPriority, 0) {
			latestContractID := evictionOrder.dropRemovedTailAndReturnLatestHeldContractID(index.contractsByID)
			index.removeHeldContractLocked(index.contractsByID[latestContractID])
			index.evictedReplayNodeCount++
			index.replayNodesLeftOutAtByteBudget = true
		}
	}
	if usedBytesBefore-index.usedBytes > evictableBytes {
		panic("cantondisclosure: replay node evictions freed more than the evictable bytes")
	}
	if !index.replayNodeFitsWithRoomForLocked(entryBytes, keepPriority, 0) {
		panic("cantondisclosure: planned replay node evictions left no room")
	}
}

func (index *CoreContractIndex) removeReplayNodeLocationLocked(location replayNodeLocation, contractID cantonclient.ContractID) {
	contractIDs := index.replayNodeContractIDsByLocation[location]
	remainingContractIDs := make([]cantonclient.ContractID, 0, len(contractIDs))
	for _, locationContractID := range contractIDs {
		if locationContractID != contractID {
			remainingContractIDs = append(remainingContractIDs, locationContractID)
		}
	}
	if len(remainingContractIDs) != len(contractIDs)-1 {
		panic(fmt.Sprintf("cantondisclosure: replay node %s is not listed exactly once at its location", contractID))
	}
	if len(remainingContractIDs) == 0 {
		delete(index.replayNodeContractIDsByLocation, location)
		return
	}
	index.replayNodeContractIDsByLocation[location] = remainingContractIDs
}

func (index *CoreContractIndex) checkInvariantsLocked() {
	if index.usedBytes < 0 || index.usedBytes > index.byteCapBytes {
		panic(fmt.Sprintf("cantondisclosure: used bytes %d outside [0, %d]", index.usedBytes, index.byteCapBytes))
	}
	singletonCount := 0
	for _, contractIDs := range index.singletonContractIDsByTemplate {
		singletonCount += len(contractIDs)
	}
	if len(index.contractsByID) != singletonCount+index.liveReplayNodeCount {
		panic(fmt.Sprintf("cantondisclosure: %d live contracts, but %d singletons and %d replay nodes", len(index.contractsByID), singletonCount, index.liveReplayNodeCount))
	}
	if len(index.singletonContractIDsByTemplate) != len(singletonTemplates) {
		panic("cantondisclosure: singleton template set changed")
	}
	if index.skippedReplayNodeCreateCount > 0 && !index.replayNodesLeftOutAtByteBudget {
		panic("cantondisclosure: the index skipped a replay node create without the left-out flag")
	}
	if index.evictedReplayNodeCount > 0 && !index.replayNodesLeftOutAtByteBudget {
		panic("cantondisclosure: the index evicted a replay node without the left-out flag")
	}
	if index.claimedRootsEvictionOrder.heldNodeCount+index.nttManagerEvictionOrder.heldNodeCount > index.liveReplayNodeCount {
		panic("cantondisclosure: eviction orders hold more nodes than the index")
	}
	if index.budgetedReplayNodeBytes < 0 || index.budgetedReplayNodeBytes > index.replayNodeByteBudgetBytes {
		panic(fmt.Sprintf("cantondisclosure: budgeted replay node bytes %d outside [0, %d]", index.budgetedReplayNodeBytes, index.replayNodeByteBudgetBytes))
	}
	if index.budgetedReplayNodeBytes > index.usedBytes {
		panic("cantondisclosure: budgeted replay node bytes exceed the used bytes")
	}
	if index.claimedRootsEvictionOrder.heldBytes+index.nttManagerEvictionOrder.heldBytes > index.budgetedReplayNodeBytes {
		panic("cantondisclosure: eviction orders hold more bytes than the replay node budget charge")
	}
}

// checkUsedBytesMatchLiveContractsLocked recomputes the used bytes, the budgeted replay node bytes and the eviction
// order counts from every live entry.
func (index *CoreContractIndex) checkUsedBytesMatchLiveContractsLocked() {
	recomputedUsedBytes := int64(0)
	recomputedBudgetedReplayNodeBytes := int64(0)
	recomputedEvictionOrders := map[*replayNodeEvictionOrder]replayNodeEvictionOrder{}
	for _, contract := range index.contractsByID {
		recomputedUsedBytes += contract.indexEntryByteCount()
		location, isReplayNode := contract.replayNodeLocationOf()
		if !isReplayNode {
			continue
		}
		keepPriority := location.namespace.GuardianGovernanceKeepPriority()
		if isChargedToReplayNodeBudget(keepPriority) {
			recomputedBudgetedReplayNodeBytes += contract.indexEntryByteCount()
		}
		if evictionOrder := index.evictionOrderOf(keepPriority); evictionOrder != nil {
			recomputedEvictionOrder := recomputedEvictionOrders[evictionOrder]
			recomputedEvictionOrder.heldNodeCount++
			recomputedEvictionOrder.heldBytes += contract.indexEntryByteCount()
			recomputedEvictionOrders[evictionOrder] = recomputedEvictionOrder
		}
	}
	if recomputedUsedBytes != index.usedBytes {
		panic(fmt.Sprintf("cantondisclosure: used bytes %d, but the live entries sum to %d", index.usedBytes, recomputedUsedBytes))
	}
	if recomputedBudgetedReplayNodeBytes != index.budgetedReplayNodeBytes {
		panic(fmt.Sprintf("cantondisclosure: budgeted replay node bytes %d, but the live entries sum to %d", index.budgetedReplayNodeBytes, recomputedBudgetedReplayNodeBytes))
	}
	for _, evictionOrder := range [...]*replayNodeEvictionOrder{&index.claimedRootsEvictionOrder, &index.nttManagerEvictionOrder} {
		recomputedEvictionOrder := recomputedEvictionOrders[evictionOrder]
		if recomputedEvictionOrder.heldNodeCount != evictionOrder.heldNodeCount || recomputedEvictionOrder.heldBytes != evictionOrder.heldBytes {
			panic(fmt.Sprintf("cantondisclosure: eviction order holds %d nodes of %d bytes, but the live entries are %d nodes of %d bytes",
				evictionOrder.heldNodeCount, evictionOrder.heldBytes, recomputedEvictionOrder.heldNodeCount, recomputedEvictionOrder.heldBytes))
		}
	}
}

func (index *CoreContractIndex) readinessLocked() IndexReadiness {
	switch index.lifecycle {
	case indexLifecycleAwaitingBootstrap:
		return IndexReadinessBootstrapping
	case indexLifecycleInconsistent:
		return IndexReadinessInconsistent
	case indexLifecycleLive:
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown index lifecycle %d", int(index.lifecycle)))
	}
	if index.lookupsSuspended {
		return IndexReadinessResnapshotDifference
	}
	hasSingletonConflict := false
	hasMissingSingleton := false
	for _, template := range singletonTemplates {
		liveCount := len(index.singletonContractIDsByTemplate[template])
		hasSingletonConflict = hasSingletonConflict || liveCount > 1
		hasMissingSingleton = hasMissingSingleton || liveCount == 0
	}
	if hasSingletonConflict {
		return IndexReadinessSingletonConflict
	}
	if hasMissingSingleton {
		return IndexReadinessSingletonMissing
	}
	if index.bootstrapFullReadEndedEarly {
		return IndexReadinessFullReadEndedEarly
	}
	if index.replayNodesLeftOutAtByteBudget {
		return IndexReadinessByteCapReached
	}
	if index.usedBytes*percentDenominator >= index.byteCapBytes*byteCapWarningPercent {
		return IndexReadinessReadyNearByteCap
	}
	return IndexReadinessReady
}

func (index *CoreContractIndex) checkServesLookupsLocked() error {
	readiness := index.readinessLocked()
	if !readiness.ServesLookups() {
		return IndexNotReadyError{Readiness: readiness}
	}
	return nil
}

// Status is a copy of the index counters.
func (index *CoreContractIndex) Status() IndexStatus {
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	return IndexStatus{
		Readiness:                           index.readinessLocked(),
		Offset:                              index.offset,
		UsedBytes:                           index.usedBytes,
		ByteCapBytes:                        index.byteCapBytes,
		LiveContractCount:                   len(index.contractsByID),
		LiveReplayNodeCount:                 index.liveReplayNodeCount,
		IgnoredUnknownArchiveCount:          index.ignoredUnknownArchiveCount,
		IgnoredUnheldReplayNodeArchiveCount: index.ignoredUnheldReplayNodeArchiveCount,
		ReplayNodesLeftOutAtByteBudget:      index.replayNodesLeftOutAtByteBudget,
		SkippedReplayNodeCreateCount:        index.skippedReplayNodeCreateCount,
		EvictedReplayNodeCount:              index.evictedReplayNodeCount,
		BootstrapFullReadEndedEarly:         index.bootstrapFullReadEndedEarly,
		ReserveUsedBytes:                    index.usedBytes - index.budgetedReplayNodeBytes,
		ReserveBytes:                        index.byteCapBytes - index.replayNodeByteBudgetBytes,
	}
}

// LookupSingleton returns the one live CoreState, EmitterRegistry or ReplayRootRegistry.
func (index *CoreContractIndex) LookupSingleton(template cantonclient.CoreContractTemplate) (CoreContractLookupResult, error) {
	if !isSingletonTemplate(template) {
		return CoreContractLookupResult{}, fmt.Errorf("cantondisclosure: template %d is not a singleton core template", int(template))
	}
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	if err := index.checkServesLookupsLocked(); err != nil {
		return CoreContractLookupResult{}, err
	}
	contractIDs := index.singletonContractIDsByTemplate[template]
	if len(contractIDs) != 1 {
		panic(fmt.Sprintf("cantondisclosure: ready index has %d live %s", len(contractIDs), template))
	}
	for contractID := range contractIDs {
		return index.lookupResultLocked(contractID), nil
	}
	panic("unreachable: a set of one contract id yields one contract id")
}

// LookupCoveringReplayNode returns the one live GuardianGovernanceReplayNode of the namespace trie that covers digest.
// A consumer other than guardianGovernance is ErrReplayConsumerNotServed: integrator tries are ReplayNodes.
func (index *CoreContractIndex) LookupCoveringReplayNode(consumer cantonclient.PartyID, namespace cantonclient.ReplayNamespace, digest ReplayDigest) (CoreContractLookupResult, error) {
	if consumer == (cantonclient.PartyID{}) || namespace == (cantonclient.ReplayNamespace{}) || digest == (ReplayDigest{}) {
		return CoreContractLookupResult{}, errors.New("cantondisclosure: covering replay node lookup needs a consumer, a namespace and a digest")
	}
	if consumer != index.guardianGovernance {
		return CoreContractLookupResult{}, fmt.Errorf("%w: consumer %s", ErrReplayConsumerNotServed, consumer)
	}
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	if err := index.checkServesLookupsLocked(); err != nil {
		return CoreContractLookupResult{}, err
	}
	return index.lookupCoveringReplayNodeLocked(namespace, digest)
}

// LookupClaimedRootsNode returns the node of the claimed-roots tree that a claim of (consumer, namespace) consumes in:
// namespace claimedRootsNamespace, digest ClaimedRootDigest(consumer, namespace). ClaimReplayRoot and
// ClaimGuardianGovernanceReplayRoot (consumer guardianGovernance) consume in that tree.
func (index *CoreContractIndex) LookupClaimedRootsNode(consumer cantonclient.PartyID, namespace cantonclient.ReplayNamespace) (CoreContractLookupResult, error) {
	if consumer == (cantonclient.PartyID{}) || namespace == (cantonclient.ReplayNamespace{}) {
		return CoreContractLookupResult{}, errors.New("cantondisclosure: claimed-roots node lookup needs a consumer and a namespace")
	}
	if strings.HasPrefix(namespace.String(), coreReplayNamespacePrefix) {
		return CoreContractLookupResult{}, ErrReservedReplayNamespace
	}
	claimedRootsReplayNamespace, err := cantonclient.ParseReplayNamespace(claimedRootsNamespace)
	if err != nil {
		panic(fmt.Sprintf("cantondisclosure: claimed-roots namespace: %v", err))
	}
	pairDigest := ClaimedRootDigest(consumer, namespace)
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	if err := index.checkServesLookupsLocked(); err != nil {
		return CoreContractLookupResult{}, err
	}
	return index.lookupCoveringReplayNodeLocked(claimedRootsReplayNamespace, pairDigest)
}

// lookupCoveringReplayNodeLocked checks every prefix depth 0 to maxReplayNodePrefixNibbles,
// so that two covering nodes at different depths are an error. After an early full read end, a miss is
// ErrReplayNodeMissAfterEarlyFullReadEnd; after a skipped create, ErrReplayNodeMissAfterByteCapSkip: the left-out node can
// cover the digest.
func (index *CoreContractIndex) lookupCoveringReplayNodeLocked(namespace cantonclient.ReplayNamespace, digest ReplayDigest) (CoreContractLookupResult, error) {
	if namespace == (cantonclient.ReplayNamespace{}) {
		panic("cantondisclosure: covering lookup without a namespace")
	}
	coveringNodeCount := 0
	var firstCoveringContractID cantonclient.ContractID
	checkedPrefixCount := 0
	for nibbleCount := 0; nibbleCount < coveringPrefixCandidateCount; nibbleCount++ {
		prefix, err := digest.prefixOfNibbleCount(nibbleCount)
		if err != nil {
			panic(fmt.Sprintf("cantondisclosure: prefix of a parsed digest: %v", err))
		}
		contractIDs := index.replayNodeContractIDsByLocation[replayNodeLocation{namespace: namespace, prefix: prefix}]
		if coveringNodeCount == 0 && len(contractIDs) > 0 {
			firstCoveringContractID = contractIDs[0]
		}
		coveringNodeCount += len(contractIDs)
		checkedPrefixCount++
	}
	if checkedPrefixCount != coveringPrefixCandidateCount {
		panic("cantondisclosure: covering lookup skipped a prefix depth")
	}
	switch coveringNodeCount {
	case 0:
		if index.bootstrapFullReadEndedEarly {
			return CoreContractLookupResult{}, ErrReplayNodeMissAfterEarlyFullReadEnd
		}
		if index.replayNodesLeftOutAtByteBudget {
			return CoreContractLookupResult{}, ErrReplayNodeMissAfterByteCapSkip
		}
		return CoreContractLookupResult{}, ErrNoCoveringReplayNode
	case 1:
	default:
		return CoreContractLookupResult{}, MultipleCoveringReplayNodesError{CoveringNodeCount: coveringNodeCount}
	}
	result := index.lookupResultLocked(firstCoveringContractID)
	location, isReplayNode := result.contract.replayNodeLocationOf()
	if !isReplayNode || location.namespace != namespace {
		panic("cantondisclosure: covering node is not a replay node of the requested trie")
	}
	if !strings.HasPrefix(digest.String(), location.prefix.String()) {
		panic("cantondisclosure: covering node prefix does not prefix the digest")
	}
	return result, nil
}

func (index *CoreContractIndex) lookupResultLocked(contractID cantonclient.ContractID) CoreContractLookupResult {
	contract, isLive := index.contractsByID[contractID]
	if !isLive {
		panic(fmt.Sprintf("cantondisclosure: lookup key names %s, which is not live", contractID))
	}
	if contract.contractID != contractID {
		panic("cantondisclosure: live entry has another contract id than its key")
	}
	return CoreContractLookupResult{contract: contract, liveAtIndexOffset: index.offset}
}

// frozenResnapshotVariant is what a resnapshot read at the frozen offset decides.
type frozenResnapshotVariant int

const (
	// frozenResnapshotVariantFullReadProbe: the bootstrap full read ended early. A complete read rebuilds; an early-ended
	// read compares the singletons, so the frozen state holds the singletons only.
	frozenResnapshotVariantFullReadProbe frozenResnapshotVariant = iota + 1
	// frozenResnapshotVariantComparableState: the frozen state holds the live contracts for a snapshot comparison.
	frozenResnapshotVariantComparableState
)

// frozenResnapshotState is the compared state of an index at offset. The writer goroutine takes it; a background
// comparison reads it while the index keeps applying advances.
type frozenResnapshotState struct {
	variant            frozenResnapshotVariant
	offset             int64
	guardianGovernance cantonclient.PartyID
	// liveContractsByID is a shallow copy of the live contracts: each blob is immutable and each other field is a value.
	// Nil for frozenResnapshotVariantFullReadProbe.
	liveContractsByID map[cantonclient.ContractID]IndexedCoreContract
	// liveSingletonsByID is a copy of the live singletons, in both variants.
	liveSingletonsByID map[cantonclient.ContractID]IndexedCoreContract
}

// freezeForResnapshot copies the compared state at the index offset. The index must be live, and an index that left
// out a replay node at the byte budget must be rebuilt first, unless the bootstrap full read ended early.
// The copy and the used-byte check are O(live contracts) under the read lock.
func (index *CoreContractIndex) freezeForResnapshot() frozenResnapshotState {
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	if index.lifecycle != indexLifecycleLive {
		panic(fmt.Sprintf("cantondisclosure: freeze an index with readiness %s for a resnapshot", index.readinessLocked()))
	}
	liveSingletonsByID := index.copyLiveSingletonsLocked()
	if index.bootstrapFullReadEndedEarly {
		return frozenResnapshotState{
			variant:            frozenResnapshotVariantFullReadProbe,
			offset:             index.offset,
			guardianGovernance: index.guardianGovernance,
			liveSingletonsByID: liveSingletonsByID,
		}
	}
	if index.replayNodesLeftOutAtByteBudget {
		panic("cantondisclosure: freeze an index that left out a replay node; rebuild it first")
	}
	index.checkUsedBytesMatchLiveContractsLocked()
	liveContractsByID := maps.Clone(index.contractsByID)
	if len(liveContractsByID) != len(index.contractsByID) {
		panic("cantondisclosure: frozen live contracts differ in count from the index")
	}
	return frozenResnapshotState{
		variant:            frozenResnapshotVariantComparableState,
		offset:             index.offset,
		guardianGovernance: index.guardianGovernance,
		liveContractsByID:  liveContractsByID,
		liveSingletonsByID: liveSingletonsByID,
	}
}

// copyLiveSingletonsLocked copies the live singletons of every singleton template.
func (index *CoreContractIndex) copyLiveSingletonsLocked() map[cantonclient.ContractID]IndexedCoreContract {
	liveSingletonsByID := map[cantonclient.ContractID]IndexedCoreContract{}
	for _, contractIDs := range index.singletonContractIDsByTemplate {
		for contractID := range contractIDs {
			singleton, isLive := index.contractsByID[contractID]
			if !isLive {
				panic(fmt.Sprintf("cantondisclosure: singleton %s is not live", contractID))
			}
			if _, isReplayNode := singleton.replayNodeLocationOf(); isReplayNode {
				panic(fmt.Sprintf("cantondisclosure: singleton entry %s is a replay node", contractID))
			}
			liveSingletonsByID[contractID] = singleton
		}
	}
	return liveSingletonsByID
}

func (index *CoreContractIndex) compareWithIndexedSnapshot(snapshotOffset int64, snapshot []IndexedCoreContract) (SnapshotComparison, error) {
	index.mutex.RLock()
	defer index.mutex.RUnlock()
	if index.lifecycle == indexLifecycleAwaitingBootstrap {
		return SnapshotComparison{}, ErrIndexNotBootstrapped
	}
	if index.bootstrapFullReadEndedEarly {
		return SnapshotComparison{}, ErrBootstrapFullReadEndedEarly
	}
	if index.replayNodesLeftOutAtByteBudget {
		return SnapshotComparison{}, ErrReplayNodesLeftOutAtByteBudget
	}
	if snapshotOffset != index.offset {
		return SnapshotComparison{}, fmt.Errorf("%w: snapshot offset %d, index offset %d", ErrSnapshotOffsetMismatch, snapshotOffset, index.offset)
	}
	index.checkUsedBytesMatchLiveContractsLocked()
	return compareSnapshotWithLiveContracts(snapshotOffset, snapshot, index.contractsByID)
}

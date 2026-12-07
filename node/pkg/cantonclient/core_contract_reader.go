package cantonclient

import (
	"context"
	"errors"
	"fmt"
	"io"
	"slices"
	"strings"
	"time"

	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/status"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

// CoreContractReader reads the disclosed core contracts as the guardianGovernance party.
type CoreContractReader interface {
	// GetLedgerEnd maps to StateService.GetLedgerEnd.
	GetLedgerEnd(ctx context.Context) (int64, error)

	// ReadPartyIsHosted is true when a connected synchronizer hosts the guardianGovernance party on this participant, at any permission.
	ReadPartyIsHosted(ctx context.Context) (bool, error)

	// ReadActiveCoreContracts returns the active disclosed core contracts at activeAtOffset with their created event blobs.
	// It reads the singletons and the GuardianGovernanceReplayNodes; integrator ReplayNodes are outside its filter.
	// It keeps each node of the core governance trie, up to MaxCoreGovernanceReplayNodesPerSnapshot. Within
	// replayNodeLimit it keeps the other GuardianGovernanceReplayNodes in GuardianGovernanceKeepPriority order, and
	// above it reports ReplayNodeTruncationReplayNodeLimit. A full read that ends at its entry ceiling or its deadline
	// keeps the GuardianGovernanceReplayNodes received before, rereads the singletons and reports that cause first.
	ReadActiveCoreContracts(ctx context.Context, activeAtOffset int64, replayNodeLimit ReplayNodeSnapshotLimit, readTimeouts ActiveCoreContractReadTimeouts) (ActiveCoreContracts, error)

	// SubscribeCoreContractUpdates delivers one CoreContractLedgerAdvance per core contract transaction and per
	// offset checkpoint after beginExclusive, in ledger order with strictly increasing offsets (ACS_DELTA shape).
	SubscribeCoreContractUpdates(ctx context.Context, beginExclusive int64, advanceSink chan<- CoreContractLedgerAdvance) (*Subscription, error)

	Close() error
}

// MaxActiveCoreContractsPerSnapshot bounds the GuardianGovernanceReplayNode count of one ReadActiveCoreContracts call.
const MaxActiveCoreContractsPerSnapshot = 1 << 23

// maxReceivedEntriesPerFullRead bounds the entries of one GetActiveContracts read of the singletons and the
// GuardianGovernanceReplayNodes. Above it the read keeps the nodes received before and rereads the singletons.
// SECURITY: NTT manager tries are permissionless GuardianGovernanceReplayNode tries; an overflow truncates, so their
// growth cannot stop the singleton disclosures.
const maxReceivedEntriesPerFullRead = 1 << 25

// Byte-term bounds of a ReplayNodeSnapshotLimit; they keep each sum inside int64.
const (
	maxReplayNodeSnapshotChargedBytes         int64 = 1 << 40
	maxReplayNodeSnapshotOverheadBytesPerNode int64 = 1 << 20
)

// ReplayNodeSnapshotLimit bounds the ReplayNodes of one ReadActiveCoreContracts call: at most maxReplayNodeCount nodes
// and maxChargedBytes of blob bytes plus overheadBytesPerNode per node.
type ReplayNodeSnapshotLimit struct {
	maxReplayNodeCount   int
	maxChargedBytes      int64
	overheadBytesPerNode int64
}

// NewReplayNodeSnapshotLimit requires maxReplayNodeCount in [1, MaxActiveCoreContractsPerSnapshot],
// maxChargedBytes in [1, 2^40] and overheadBytesPerNode in [0, 2^20].
func NewReplayNodeSnapshotLimit(maxReplayNodeCount int, maxChargedBytes int64, overheadBytesPerNode int64) (ReplayNodeSnapshotLimit, error) {
	if maxReplayNodeCount < 1 || maxReplayNodeCount > MaxActiveCoreContractsPerSnapshot {
		return ReplayNodeSnapshotLimit{}, fmt.Errorf("maximum replay node count %d is outside [1, %d]", maxReplayNodeCount, MaxActiveCoreContractsPerSnapshot)
	}
	if maxChargedBytes < 1 || maxChargedBytes > maxReplayNodeSnapshotChargedBytes {
		return ReplayNodeSnapshotLimit{}, fmt.Errorf("maximum replay node bytes %d is outside [1, %d]", maxChargedBytes, maxReplayNodeSnapshotChargedBytes)
	}
	if overheadBytesPerNode < 0 || overheadBytesPerNode > maxReplayNodeSnapshotOverheadBytesPerNode {
		return ReplayNodeSnapshotLimit{}, fmt.Errorf("replay node overhead bytes %d is outside [0, %d]", overheadBytesPerNode, maxReplayNodeSnapshotOverheadBytesPerNode)
	}
	return ReplayNodeSnapshotLimit{maxReplayNodeCount: maxReplayNodeCount, maxChargedBytes: maxChargedBytes, overheadBytesPerNode: overheadBytesPerNode}, nil
}

// MaxReplayNodeCount is the largest ReplayNode count that the limit keeps.
func (limit ReplayNodeSnapshotLimit) MaxReplayNodeCount() int { return limit.maxReplayNodeCount }

// MaxChargedBytes is the largest sum of blob bytes plus overhead bytes of the kept ReplayNodes.
func (limit ReplayNodeSnapshotLimit) MaxChargedBytes() int64 { return limit.maxChargedBytes }

// MaxCoreGovernanceReplayNodesPerSnapshot bounds the core governance trie nodes of one read. One node holds 128
// digests before a 16-way split, so the bound is far above the governance actions of the guardian set.
const MaxCoreGovernanceReplayNodesPerSnapshot = 1 << 12

// maxActiveSingletonContractsPerTemplate bounds the kept instances of each singleton template; two show a conflict.
const maxActiveSingletonContractsPerTemplate = 3

// maxActiveSingletonContractsPerSnapshot bounds the singleton entries of one read.
const maxActiveSingletonContractsPerSnapshot = maxActiveSingletonContractsPerTemplate * len(singletonCoreContractTemplates)

// ReplayNodeTruncation is the cause of a snapshot that lacks some GuardianGovernanceReplayNodes.
type ReplayNodeTruncation int

const (
	ReplayNodeTruncationNone ReplayNodeTruncation = iota
	// ReplayNodeTruncationReplayNodeLimit: the full read had more GuardianGovernanceReplayNodes than its ReplayNodeSnapshotLimit.
	ReplayNodeTruncationReplayNodeLimit
	// ReplayNodeTruncationEntryCeiling: the full read reached its entry ceiling.
	ReplayNodeTruncationEntryCeiling
	// ReplayNodeTruncationFullReadDeadline: the full read reached its deadline.
	ReplayNodeTruncationFullReadDeadline
)

func (truncation ReplayNodeTruncation) String() string {
	switch truncation {
	case ReplayNodeTruncationNone:
		return "none"
	case ReplayNodeTruncationReplayNodeLimit:
		return "replay_node_limit"
	case ReplayNodeTruncationEntryCeiling:
		return "entry_ceiling"
	case ReplayNodeTruncationFullReadDeadline:
		return "full_read_deadline"
	default:
		return fmt.Sprintf("unknown_replay_node_truncation_%d", int(truncation))
	}
}

// EndsTheFullReadEarly is true for the entry ceiling and the full read deadline: the full read did not receive every entry.
func (truncation ReplayNodeTruncation) EndsTheFullReadEarly() bool {
	return truncation == ReplayNodeTruncationEntryCeiling || truncation == ReplayNodeTruncationFullReadDeadline
}

// maxActiveCoreContractReadTimeout bounds each timeout of an ActiveCoreContractReadTimeouts.
const maxActiveCoreContractReadTimeout = time.Hour

// ActiveCoreContractReadTimeouts bounds the full read and the singleton reread of one ReadActiveCoreContracts call.
type ActiveCoreContractReadTimeouts struct {
	fullRead        time.Duration
	singletonReread time.Duration
}

// NewActiveCoreContractReadTimeouts requires each timeout in (0, 1h].
func NewActiveCoreContractReadTimeouts(fullRead time.Duration, singletonReread time.Duration) (ActiveCoreContractReadTimeouts, error) {
	if fullRead <= 0 || fullRead > maxActiveCoreContractReadTimeout {
		return ActiveCoreContractReadTimeouts{}, fmt.Errorf("full read timeout %s is outside (0, %s]", fullRead, maxActiveCoreContractReadTimeout)
	}
	if singletonReread <= 0 || singletonReread > maxActiveCoreContractReadTimeout {
		return ActiveCoreContractReadTimeouts{}, fmt.Errorf("singleton reread timeout %s is outside (0, %s]", singletonReread, maxActiveCoreContractReadTimeout)
	}
	return ActiveCoreContractReadTimeouts{fullRead: fullRead, singletonReread: singletonReread}, nil
}

// ActiveCoreContracts is the active core contracts at one offset. A truncation other than ReplayNodeTruncationNone
// means it lacks some GuardianGovernanceReplayNodes.
type ActiveCoreContracts struct {
	contracts            []CreatedCoreContract
	replayNodeTruncation ReplayNodeTruncation
	// replayNodeLimitReachedBeforeEarlyEnd: the full read also left out nodes at the replay node limit. Only with a
	// replayNodeTruncation that ends the full read early.
	replayNodeLimitReachedBeforeEarlyEnd bool
}

// Contracts is a copy of the kept contracts in snapshot order.
func (snapshot ActiveCoreContracts) Contracts() []CreatedCoreContract {
	return slices.Clone(snapshot.contracts)
}

// ReplayNodesTruncated is true when the snapshot had more GuardianGovernanceReplayNodes than it keeps.
func (snapshot ActiveCoreContracts) ReplayNodesTruncated() bool {
	return snapshot.replayNodeTruncation != ReplayNodeTruncationNone
}

// ReplayNodeTruncation is the cause of ReplayNodesTruncated.
func (snapshot ActiveCoreContracts) ReplayNodeTruncation() ReplayNodeTruncation {
	return snapshot.replayNodeTruncation
}

// ReplayNodeTruncationCauses is every cause of ReplayNodesTruncated: ReplayNodeTruncation first, then
// ReplayNodeTruncationReplayNodeLimit when it also applied before an early full read end. Empty without truncation.
func (snapshot ActiveCoreContracts) ReplayNodeTruncationCauses() []ReplayNodeTruncation {
	if snapshot.replayNodeLimitReachedBeforeEarlyEnd && !snapshot.replayNodeTruncation.EndsTheFullReadEarly() {
		panic("cantonclient: replay node limit reached before an early end without an early end")
	}
	switch {
	case snapshot.replayNodeTruncation == ReplayNodeTruncationNone:
		return []ReplayNodeTruncation{}
	case snapshot.replayNodeLimitReachedBeforeEarlyEnd:
		return []ReplayNodeTruncation{snapshot.replayNodeTruncation, ReplayNodeTruncationReplayNodeLimit}
	default:
		return []ReplayNodeTruncation{snapshot.replayNodeTruncation}
	}
}

// activeCoreContractCollector keeps the GuardianGovernanceReplayNodes within replayNodeLimit and at most
// maxActiveSingletonContractsPerTemplate instances of each singleton template.
// The zero limit makes a singleton-only collector that refuses every GuardianGovernanceReplayNode.
type activeCoreContractCollector struct {
	guardianGovernance    PartyID
	replayNodeLimit       ReplayNodeSnapshotLimit
	maxFullReadEntryCount int
	// contracts holds the kept contracts in snapshot order; an evicted position holds the zero value.
	contracts            []CreatedCoreContract
	evictedContractCount int
	// keptOrEvictedContractIDs keeps the id of an evicted node, so a repeat of it fails the read. At most
	// maxKeptOrEvictedContractCount entries.
	keptOrEvictedContractIDs map[ContractID]bool
	// replayNodeCount and replayNodeChargedBytes count the kept nodes outside the core governance trie.
	replayNodeCount           int
	governanceReplayNodeCount int
	replayNodeChargedBytes    int64
	claimedRootsReplayNodes   evictableReplayNodeTier
	nttManagerReplayNodes     evictableReplayNodeTier
	replayNodesTruncated      bool
	singletonCountsByTemplate map[CoreContractTemplate]int
	receivedEntryCount        int
}

// evictableReplayNodeTier is the kept nodes of one evictable keep priority: their contracts positions in keep order,
// and their charged bytes. Eviction takes the last position first.
type evictableReplayNodeTier struct {
	positions    []int
	chargedBytes int64
}

// newActiveCoreContractCollector requires maxFullReadEntryCount in [1, maxReceivedEntriesPerFullRead].
func newActiveCoreContractCollector(guardianGovernance PartyID, replayNodeLimit ReplayNodeSnapshotLimit, maxFullReadEntryCount int) (*activeCoreContractCollector, error) {
	if guardianGovernance == (PartyID{}) {
		return nil, errors.New("collector needs the guardianGovernance party")
	}
	if replayNodeLimit.maxReplayNodeCount < 1 || replayNodeLimit.maxChargedBytes < 1 {
		return nil, fmt.Errorf("replay node limit %+v is not from NewReplayNodeSnapshotLimit", replayNodeLimit)
	}
	if maxFullReadEntryCount < 1 || maxFullReadEntryCount > maxReceivedEntriesPerFullRead {
		return nil, fmt.Errorf("full read entry count %d is outside [1, %d]", maxFullReadEntryCount, maxReceivedEntriesPerFullRead)
	}
	return newCollectorWithReplayNodeLimit(guardianGovernance, replayNodeLimit, maxFullReadEntryCount), nil
}

func newSingletonContractCollector(guardianGovernance PartyID) *activeCoreContractCollector {
	return newCollectorWithReplayNodeLimit(guardianGovernance, ReplayNodeSnapshotLimit{}, 0)
}

func newCollectorWithReplayNodeLimit(guardianGovernance PartyID, replayNodeLimit ReplayNodeSnapshotLimit, maxFullReadEntryCount int) *activeCoreContractCollector {
	return &activeCoreContractCollector{
		guardianGovernance:        guardianGovernance,
		replayNodeLimit:           replayNodeLimit,
		maxFullReadEntryCount:     maxFullReadEntryCount,
		contracts:                 []CreatedCoreContract{},
		keptOrEvictedContractIDs:  map[ContractID]bool{},
		singletonCountsByTemplate: map[CoreContractTemplate]int{},
	}
}

func (collector *activeCoreContractCollector) isSingletonOnly() bool {
	return collector.replayNodeLimit.maxReplayNodeCount == 0
}

func (collector *activeCoreContractCollector) maxReceivedEntryCount() int {
	if collector.isSingletonOnly() {
		return maxActiveSingletonContractsPerSnapshot
	}
	return collector.maxFullReadEntryCount
}

// admitReceivedEntry reports entryCeilingReached for a full read above maxReceivedEntryCount; a singleton read fails there.
func (collector *activeCoreContractCollector) admitReceivedEntry() (entryCeilingReached bool, err error) {
	if collector.receivedEntryCount == collector.maxReceivedEntryCount() {
		if collector.isSingletonOnly() {
			return false, fmt.Errorf("more than %d entries", collector.maxReceivedEntryCount())
		}
		return true, nil
	}
	collector.receivedEntryCount++
	return false, nil
}

// keepActiveContract keeps a GuardianGovernanceReplayNode outside the core governance trie within the count and
// byte limit. A node at the limit evicts the latest kept nodes of lower keep priorities, the lowest priority first,
// when that makes room; otherwise the node is left out. A core governance trie above
// MaxCoreGovernanceReplayNodesPerSnapshot fails the read. A contract id kept or evicted before fails the read.
func (collector *activeCoreContractCollector) keepActiveContract(contract CreatedCoreContract) error {
	if collector.keptOrEvictedContractIDs[contract.ContractID()] {
		return fmt.Errorf("repeats contract id %s on synchronizer %s", contract.ContractID(), contract.SynchronizerID())
	}
	template := contract.TemplateID().Template()
	if template != CoreContractTemplateGuardianGovernanceReplayNode {
		if collector.singletonCountsByTemplate[template] == maxActiveSingletonContractsPerTemplate {
			return fmt.Errorf("more than %d active %s", maxActiveSingletonContractsPerTemplate, template)
		}
		collector.singletonCountsByTemplate[template]++
		return collector.appendKeptContract(contract)
	}
	if collector.isSingletonOnly() {
		return fmt.Errorf("singleton read returned replay node %s", contract.ContractID())
	}
	replayNodeKey, isReplayNode := contract.GuardianGovernanceReplayNodeKey()
	if !isReplayNode {
		panic("cantonclient: decoded GuardianGovernanceReplayNode without a replay node key")
	}
	keepPriority := replayNodeKey.Namespace().GuardianGovernanceKeepPriority()
	switch keepPriority {
	case KeepPriorityCoreGovernanceTrie:
		if collector.governanceReplayNodeCount == MaxCoreGovernanceReplayNodesPerSnapshot {
			return fmt.Errorf("more than %d core governance replay nodes", MaxCoreGovernanceReplayNodesPerSnapshot)
		}
		collector.governanceReplayNodeCount++
		return collector.appendKeptContract(contract)
	case KeepPriorityNttGovernanceTries, KeepPriorityClaimedRootsTree, KeepPriorityNttManagerTries:
		nodeChargedBytes := collector.replayNodeChargedBytesOf(contract)
		collector.evictLowerPriorityReplayNodesToFit(nodeChargedBytes, keepPriority)
		return collector.keepReplayNodeWithinTheLimit(contract, nodeChargedBytes, keepPriority)
	default:
		panic(fmt.Sprintf("cantonclient: unknown keep priority %s", keepPriority))
	}
}

// evictableReplayNodeTiersBelow is the tiers that a node of keepPriority evicts, in eviction order.
func (collector *activeCoreContractCollector) evictableReplayNodeTiersBelow(keepPriority GuardianGovernanceKeepPriority) []*evictableReplayNodeTier {
	switch keepPriority {
	case KeepPriorityNttGovernanceTries:
		return []*evictableReplayNodeTier{&collector.nttManagerReplayNodes, &collector.claimedRootsReplayNodes}
	case KeepPriorityClaimedRootsTree:
		return []*evictableReplayNodeTier{&collector.nttManagerReplayNodes}
	case KeepPriorityNttManagerTries:
		return nil
	default:
		panic(fmt.Sprintf("cantonclient: keep priority %s is outside the replay node limit", keepPriority))
	}
}

// replayNodeChargedBytesOf is the blob bytes plus the per-node overhead. The gRPC message size bounds the blob, so
// the sum stays inside int64.
func (collector *activeCoreContractCollector) replayNodeChargedBytesOf(contract CreatedCoreContract) int64 {
	return int64(contract.CreatedEventBlobByteCount()) + collector.replayNodeLimit.overheadBytesPerNode
}

func (collector *activeCoreContractCollector) replayNodeFitsTheLimit(nodeChargedBytes int64) bool {
	isBelowCountLimit := collector.replayNodeCount < collector.replayNodeLimit.maxReplayNodeCount
	isWithinByteLimit := collector.replayNodeChargedBytes+nodeChargedBytes <= collector.replayNodeLimit.maxChargedBytes
	return isBelowCountLimit && isWithinByteLimit
}

// keepReplayNodeWithinTheLimit keeps a node outside the core governance trie, or leaves it out above the limit.
func (collector *activeCoreContractCollector) keepReplayNodeWithinTheLimit(contract CreatedCoreContract, nodeChargedBytes int64, keepPriority GuardianGovernanceKeepPriority) error {
	if keepPriority != KeepPriorityNttGovernanceTries && keepPriority != KeepPriorityClaimedRootsTree && keepPriority != KeepPriorityNttManagerTries {
		panic(fmt.Sprintf("cantonclient: keep priority %s is outside the replay node limit", keepPriority))
	}
	if !collector.replayNodeFitsTheLimit(nodeChargedBytes) {
		// A left-out node is not in the snapshot, so a repeat of its id can neither duplicate nor replace a kept node.
		collector.replayNodesTruncated = true
		return nil
	}
	position := len(collector.contracts)
	if err := collector.appendKeptContract(contract); err != nil {
		return err
	}
	collector.replayNodeCount++
	collector.replayNodeChargedBytes += nodeChargedBytes
	var keptTier *evictableReplayNodeTier
	switch keepPriority {
	case KeepPriorityClaimedRootsTree:
		keptTier = &collector.claimedRootsReplayNodes
	case KeepPriorityNttManagerTries:
		keptTier = &collector.nttManagerReplayNodes
	default:
		return nil
	}
	keptTier.positions = append(keptTier.positions, position)
	keptTier.chargedBytes += nodeChargedBytes
	return nil
}

// maxEvictedReplayNodeCount bounds the evictions of one read. Below the count limit an eviction replaces one node
// with one node of a higher tier, so at most maxReplayNodeCount NTT manager and maxReplayNodeCount claimed-roots nodes
// are evicted. Byte-limit evictions past the bound leave the node out.
func (collector *activeCoreContractCollector) maxEvictedReplayNodeCount() int {
	return 2 * collector.replayNodeLimit.maxReplayNodeCount
}

// maxKeptOrEvictedContractCount bounds keptOrEvictedContractIDs.
func (collector *activeCoreContractCollector) maxKeptOrEvictedContractCount() int {
	return collector.replayNodeLimit.maxReplayNodeCount + collector.maxEvictedReplayNodeCount() +
		MaxCoreGovernanceReplayNodesPerSnapshot + maxActiveSingletonContractsPerSnapshot
}

// evictionCountToFit is the number of latest kept nodes of evictableTiers, the lowest tier first, whose eviction makes
// a node of nodeChargedBytes fit; fits is false when evicting all of them does not.
func (collector *activeCoreContractCollector) evictionCountToFit(nodeChargedBytes int64, evictableTiers []*evictableReplayNodeTier) (evictionCount int, fits bool) {
	countAfterEvictions := collector.replayNodeCount
	chargedBytesAfterEvictions := collector.replayNodeChargedBytes
	fitsAfterEvictions := func() bool {
		return countAfterEvictions < collector.replayNodeLimit.maxReplayNodeCount &&
			chargedBytesAfterEvictions+nodeChargedBytes <= collector.replayNodeLimit.maxChargedBytes
	}
	for _, tier := range evictableTiers {
		// Bounded by the kept nodes of the tier.
		for positionIndex := len(tier.positions) - 1; positionIndex >= 0 && !fitsAfterEvictions(); positionIndex-- {
			countAfterEvictions--
			chargedBytesAfterEvictions -= collector.replayNodeChargedBytesOf(collector.contracts[tier.positions[positionIndex]])
			evictionCount++
		}
	}
	return evictionCount, fitsAfterEvictions()
}

// evictLowerPriorityReplayNodesToFit evicts the latest kept nodes of the tiers below keepPriority, the lowest tier
// first, until a node of nodeChargedBytes fits. It evicts only when that makes room within maxEvictedReplayNodeCount.
func (collector *activeCoreContractCollector) evictLowerPriorityReplayNodesToFit(nodeChargedBytes int64, keepPriority GuardianGovernanceKeepPriority) {
	if collector.replayNodeFitsTheLimit(nodeChargedBytes) {
		return
	}
	evictableTiers := collector.evictableReplayNodeTiersBelow(keepPriority)
	evictionCount, fits := collector.evictionCountToFit(nodeChargedBytes, evictableTiers)
	if !fits || collector.evictedContractCount+evictionCount > collector.maxEvictedReplayNodeCount() {
		return
	}
	evictedCountBefore := collector.evictedContractCount
	for _, tier := range evictableTiers {
		// Bounded by the kept nodes of the tier.
		for remaining := len(tier.positions); remaining > 0 && !collector.replayNodeFitsTheLimit(nodeChargedBytes); remaining-- {
			collector.evictLatestReplayNodeOf(tier)
		}
	}
	if collector.evictedContractCount-evictedCountBefore != evictionCount {
		panic("cantonclient: evictions differ from the planned eviction count")
	}
	if !collector.replayNodeFitsTheLimit(nodeChargedBytes) {
		panic("cantonclient: planned evictions left no room")
	}
}

func (collector *activeCoreContractCollector) evictLatestReplayNodeOf(tier *evictableReplayNodeTier) {
	lastIndex := len(tier.positions) - 1
	position := tier.positions[lastIndex]
	tier.positions = tier.positions[:lastIndex]
	evictedNode := collector.contracts[position]
	if evictedNode.ContractID() == (ContractID{}) {
		panic("cantonclient: eviction of an evicted position")
	}
	evictedChargedBytes := collector.replayNodeChargedBytesOf(evictedNode)
	collector.contracts[position] = CreatedCoreContract{}
	collector.evictedContractCount++
	collector.replayNodeCount--
	collector.replayNodeChargedBytes -= evictedChargedBytes
	tier.chargedBytes -= evictedChargedBytes
	collector.replayNodesTruncated = true
	if tier.chargedBytes < 0 || collector.replayNodeCount < 0 || collector.replayNodeChargedBytes < 0 {
		panic("cantonclient: eviction counted below zero")
	}
	if collector.replayNodeCount > collector.replayNodeLimit.maxReplayNodeCount {
		panic("cantonclient: kept replay nodes exceed the count limit after an eviction")
	}
	if collector.replayNodeChargedBytes > collector.replayNodeLimit.maxChargedBytes {
		panic("cantonclient: kept replay node bytes exceed the byte limit after an eviction")
	}
	if collector.evictedContractCount > collector.maxEvictedReplayNodeCount() {
		panic("cantonclient: evictions exceed the eviction bound")
	}
}

func (collector *activeCoreContractCollector) appendKeptContract(contract CreatedCoreContract) error {
	if collector.keptOrEvictedContractIDs[contract.ContractID()] {
		return fmt.Errorf("repeats contract id %s on synchronizer %s", contract.ContractID(), contract.SynchronizerID())
	}
	collector.keptOrEvictedContractIDs[contract.ContractID()] = true
	if len(collector.keptOrEvictedContractIDs) > collector.maxKeptOrEvictedContractCount() {
		panic("cantonclient: kept or evicted contract ids exceed their bound")
	}
	collector.contracts = append(collector.contracts, contract)
	return nil
}

// collectedActiveCoreContracts returns the kept contracts in snapshot order; a singleton-only collector reports
// truncated ReplayNodes.
func (collector *activeCoreContractCollector) collectedActiveCoreContracts() ActiveCoreContracts {
	keptContracts := make([]CreatedCoreContract, 0, len(collector.contracts)-collector.evictedContractCount)
	for _, contract := range collector.contracts {
		if contract.ContractID() == (ContractID{}) {
			continue
		}
		keptContracts = append(keptContracts, contract)
	}
	if len(keptContracts) != len(collector.contracts)-collector.evictedContractCount {
		panic("cantonclient: evicted position count differs from the eviction count")
	}
	if len(keptContracts) != len(collector.keptOrEvictedContractIDs)-collector.evictedContractCount {
		panic("cantonclient: kept contract count differs from the kept contract ids")
	}
	if len(collector.keptOrEvictedContractIDs) > collector.maxKeptOrEvictedContractCount() {
		panic("cantonclient: kept or evicted contract ids exceed their bound")
	}
	singletonCount := 0
	for _, templateCount := range collector.singletonCountsByTemplate {
		singletonCount += templateCount
	}
	if len(keptContracts) != collector.replayNodeCount+collector.governanceReplayNodeCount+singletonCount {
		panic("cantonclient: kept contract count differs from the replay node and singleton counts")
	}
	if collector.replayNodeChargedBytes > collector.replayNodeLimit.maxChargedBytes {
		panic("cantonclient: kept replay node bytes exceed the limit")
	}
	if collector.replayNodeCount > collector.replayNodeLimit.maxReplayNodeCount {
		panic("cantonclient: kept replay nodes exceed the count limit")
	}
	isSingletonOnly := collector.isSingletonOnly()
	if isSingletonOnly && collector.replayNodeCount+collector.governanceReplayNodeCount != 0 {
		panic("cantonclient: singleton read kept replay nodes")
	}
	for _, contract := range keptContracts {
		if contract.GuardianGovernance() != collector.guardianGovernance {
			panic("cantonclient: collector kept a contract of another guardianGovernance")
		}
	}
	replayNodeTruncation := ReplayNodeTruncationNone
	if isSingletonOnly || collector.replayNodesTruncated {
		replayNodeTruncation = ReplayNodeTruncationReplayNodeLimit
	}
	return ActiveCoreContracts{contracts: keptContracts, replayNodeTruncation: replayNodeTruncation}
}

// collectedReplayNodes returns the kept ReplayNodes in snapshot order.
func (collector *activeCoreContractCollector) collectedReplayNodes() []CreatedCoreContract {
	keptContracts := collector.collectedActiveCoreContracts().contracts
	replayNodes := make([]CreatedCoreContract, 0, collector.replayNodeCount+collector.governanceReplayNodeCount)
	for _, contract := range keptContracts {
		if contract.TemplateID().Template() == CoreContractTemplateGuardianGovernanceReplayNode {
			replayNodes = append(replayNodes, contract)
		}
	}
	if len(replayNodes) != collector.replayNodeCount+collector.governanceReplayNodeCount {
		panic("cantonclient: collected replay node count differs from the kept replay node counts")
	}
	return replayNodes
}

// corePackageNameReference is the package-name reference that template filters require.
const corePackageNameReference = "#" + CorePackageName

// CoreContractUpdateKind is the ledger effect of one CoreContractUpdate.
type CoreContractUpdateKind int

const (
	CoreContractUpdateKindCreated CoreContractUpdateKind = iota + 1
	CoreContractUpdateKindArchived
)

// CoreContractUpdate is one create or archive of a disclosed core contract at offset.
type CoreContractUpdate struct {
	offset   int64
	kind     CoreContractUpdateKind
	created  CreatedCoreContract
	archived ArchivedCoreContract
}

func (update CoreContractUpdate) Offset() int64 { return update.offset }

func (update CoreContractUpdate) Kind() CoreContractUpdateKind { return update.kind }

func (update CoreContractUpdate) Created() (CreatedCoreContract, bool) {
	if update.kind != CoreContractUpdateKindCreated {
		return CreatedCoreContract{}, false
	}
	return update.created, true
}

func (update CoreContractUpdate) Archived() (ArchivedCoreContract, bool) {
	if update.kind != CoreContractUpdateKindArchived {
		return ArchivedCoreContract{}, false
	}
	return update.archived, true
}

// maxCoreContractUpdatesPerTransaction bounds the core contract events of one delivered transaction.
const maxCoreContractUpdatesPerTransaction = 1 << 16

// CoreContractLedgerAdvance is one stream element: the core contract updates of a transaction, or an offset checkpoint.
type CoreContractLedgerAdvance struct {
	offset  int64
	updates []CoreContractUpdate
}

// Offset is the participant offset reached.
func (advance CoreContractLedgerAdvance) Offset() int64 { return advance.offset }

// Updates is a copy of the updates in event order; empty for an offset checkpoint.
func (advance CoreContractLedgerAdvance) Updates() []CoreContractUpdate {
	return slices.Clone(advance.updates)
}

// IsOffsetCheckpoint is true when the advance carries no core contract update.
func (advance CoreContractLedgerAdvance) IsOffsetCheckpoint() bool { return len(advance.updates) == 0 }

type grpcCoreContractReader struct {
	conn    *grpc.ClientConn
	state   apiv2.StateServiceClient
	update  apiv2.UpdateServiceClient
	decoder coreContractDecoder
	// maxFullReadEntryCount is maxReceivedEntriesPerFullRead outside tests.
	maxFullReadEntryCount int
}

// NewCoreContractReader dials the Ledger API at rpc; readScope must be a guardianGovernance scope.
// transportCreds follows NewCantonGrpcClient.
func NewCoreContractReader(rpc string, readScope ReadScope, approved ApprovedCorePackages, transportCreds credentials.TransportCredentials, opts ...grpc.DialOption) (CoreContractReader, error) {
	decoder, err := newCoreContractDecoder(readScope, approved)
	if err != nil {
		return nil, err
	}
	conn, err := dialLedgerAPI(rpc, transportCreds, opts...)
	if err != nil {
		return nil, err
	}
	return &grpcCoreContractReader{
		conn:                  conn,
		state:                 apiv2.NewStateServiceClient(conn),
		update:                apiv2.NewUpdateServiceClient(conn),
		decoder:               decoder,
		maxFullReadEntryCount: maxReceivedEntriesPerFullRead,
	}, nil
}

func newCoreContractDecoder(readScope ReadScope, approved ApprovedCorePackages) (coreContractDecoder, error) {
	if err := readScope.CheckWasConstructed(); err != nil {
		return coreContractDecoder{}, err
	}
	guardianGovernance, isGuardianGovernance := readScope.GuardianGovernanceParty()
	if !isGuardianGovernance {
		return coreContractDecoder{}, errors.New("cantonclient: core contract reads require a guardianGovernance read scope")
	}
	if len(approved.entries) == 0 {
		return coreContractDecoder{}, errors.New("cantonclient: core contract reads require approved core packages")
	}
	return coreContractDecoder{guardianGovernance: guardianGovernance, approved: approved}, nil
}

func (reader *grpcCoreContractReader) Close() error {
	return reader.conn.Close()
}

func (reader *grpcCoreContractReader) GetLedgerEnd(ctx context.Context) (int64, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := reader.state.GetLedgerEnd(ctx, &apiv2.GetLedgerEndRequest{})
	if err != nil {
		return 0, fmt.Errorf("GetLedgerEnd: %w", err)
	}
	return response.GetOffset(), nil
}

func (reader *grpcCoreContractReader) ReadPartyIsHosted(ctx context.Context) (bool, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := reader.state.GetConnectedSynchronizers(ctx, &apiv2.GetConnectedSynchronizersRequest{Party: reader.decoder.guardianGovernance.String()})
	if err != nil {
		return false, fmt.Errorf("GetConnectedSynchronizers: %w", err)
	}
	for _, synchronizer := range response.GetConnectedSynchronizers() {
		if synchronizer.GetPermission() != apiv2.ParticipantPermission_PARTICIPANT_PERMISSION_UNSPECIFIED {
			return true, nil
		}
	}
	return false, nil
}

// eventFormat filters the disclosed core templates of every core package version for guardianGovernance, with created event blobs.
// Template filters take a package name; the decoder rejects each unapproved package id.
// SECURITY: guardianGovernance signs each integrator ReplayNode. The ReplayNode template is outside this filter, so a
// read never streams the integrator tries (F-32).
func (decoder coreContractDecoder) eventFormat() *apiv2.EventFormat {
	return decoder.eventFormatForTemplates(disclosedCoreContractTemplates[:])
}

// singletonEventFormat is eventFormat without GuardianGovernanceReplayNode.
func (decoder coreContractDecoder) singletonEventFormat() *apiv2.EventFormat {
	return decoder.eventFormatForTemplates(singletonCoreContractTemplates[:])
}

func (decoder coreContractDecoder) eventFormatForTemplates(templates []CoreContractTemplate) *apiv2.EventFormat {
	cumulativeFilters := make([]*apiv2.CumulativeFilter, 0, len(templates))
	for _, template := range templates {
		cumulativeFilters = append(cumulativeFilters, &apiv2.CumulativeFilter{
			IdentifierFilter: &apiv2.CumulativeFilter_TemplateFilter{
				TemplateFilter: &apiv2.TemplateFilter{
					TemplateId: &apiv2.Identifier{
						PackageId:  corePackageNameReference,
						ModuleName: template.ModuleName(),
						EntityName: template.EntityName(),
					},
					IncludeCreatedEventBlob: true,
				},
			},
		})
	}
	return &apiv2.EventFormat{
		FiltersByParty: map[string]*apiv2.Filters{
			decoder.guardianGovernance.String(): {Cumulative: cumulativeFilters},
		},
		Verbose: true,
	}
}

// ReadActiveCoreContracts reads every disclosed core contract. A full read that ends at its entry ceiling or its
// deadline keeps its GuardianGovernanceReplayNodes and rereads the singletons alone at the same offset.
func (reader *grpcCoreContractReader) ReadActiveCoreContracts(ctx context.Context, activeAtOffset int64, replayNodeLimit ReplayNodeSnapshotLimit, readTimeouts ActiveCoreContractReadTimeouts) (ActiveCoreContracts, error) {
	if activeAtOffset < 0 {
		return ActiveCoreContracts{}, fmt.Errorf("GetActiveContracts: negative offset %d", activeAtOffset)
	}
	if readTimeouts.fullRead <= 0 || readTimeouts.singletonReread <= 0 {
		return ActiveCoreContracts{}, fmt.Errorf("GetActiveContracts: read timeouts %+v are not from NewActiveCoreContractReadTimeouts", readTimeouts)
	}
	collector, err := newActiveCoreContractCollector(reader.decoder.guardianGovernance, replayNodeLimit, reader.maxFullReadEntryCount)
	if err != nil {
		return ActiveCoreContracts{}, fmt.Errorf("GetActiveContracts: %w", err)
	}
	fullReadEnd, err := reader.receiveFullRead(ctx, activeAtOffset, readTimeouts.fullRead, collector)
	if err != nil {
		return ActiveCoreContracts{}, err
	}
	if fullReadEnd == ReplayNodeTruncationNone {
		return collector.collectedActiveCoreContracts(), nil
	}
	singletonCollector := newSingletonContractCollector(reader.decoder.guardianGovernance)
	singletonCtx, cancelSingletonReread := context.WithTimeout(ctx, readTimeouts.singletonReread)
	defer cancelSingletonReread()
	if _, err := reader.receiveActiveCoreContracts(singletonCtx, activeAtOffset, reader.decoder.singletonEventFormat(), singletonCollector); err != nil {
		return ActiveCoreContracts{}, fmt.Errorf("singleton read: %w", err)
	}
	snapshot, err := joinTruncatedSnapshot(reader.decoder.guardianGovernance, replayNodeLimit, collector.collectedReplayNodes(), singletonCollector.collectedActiveCoreContracts(), fullReadEnd, collector.replayNodesTruncated)
	if err != nil {
		return ActiveCoreContracts{}, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
	}
	return snapshot, nil
}

// receiveFullRead feeds the full read into collector within fullReadTimeout. It returns ReplayNodeTruncationNone
// after io.EOF, and the entry ceiling or the full read deadline when the read ends there. The end of ctx fails it.
func (reader *grpcCoreContractReader) receiveFullRead(ctx context.Context, activeAtOffset int64, fullReadTimeout time.Duration, collector *activeCoreContractCollector) (ReplayNodeTruncation, error) {
	fullReadCtx, cancelFullRead := context.WithTimeout(ctx, fullReadTimeout)
	defer cancelFullRead()
	entryCeilingReached, err := reader.receiveActiveCoreContracts(fullReadCtx, activeAtOffset, reader.decoder.eventFormat(), collector)
	if err != nil {
		fullReadDeadlineReached := errors.Is(fullReadCtx.Err(), context.DeadlineExceeded) && ctx.Err() == nil
		streamEndedAtTheDeadline := status.Code(err) == codes.DeadlineExceeded || errors.Is(err, context.DeadlineExceeded)
		if fullReadDeadlineReached && streamEndedAtTheDeadline {
			return ReplayNodeTruncationFullReadDeadline, nil
		}
		return ReplayNodeTruncationNone, err
	}
	if entryCeilingReached {
		return ReplayNodeTruncationEntryCeiling, nil
	}
	return ReplayNodeTruncationNone, nil
}

// joinTruncatedSnapshot is the snapshot of a full read that ended early: the singletons of singletonSnapshot, then
// replayNodes from the full read. replayNodeLimitReachedBeforeTheEnd is the second truncation cause. It refuses
// inputs that the collectors cannot produce.
func joinTruncatedSnapshot(guardianGovernance PartyID, replayNodeLimit ReplayNodeSnapshotLimit, replayNodes []CreatedCoreContract, singletonSnapshot ActiveCoreContracts, replayNodeTruncation ReplayNodeTruncation, replayNodeLimitReachedBeforeTheEnd bool) (ActiveCoreContracts, error) {
	if !replayNodeTruncation.EndsTheFullReadEarly() {
		return ActiveCoreContracts{}, fmt.Errorf("truncation %s does not end the full read early", replayNodeTruncation)
	}
	joinedContracts := make([]CreatedCoreContract, 0, len(singletonSnapshot.contracts)+len(replayNodes))
	joinedContractIDs := make(map[ContractID]bool, len(singletonSnapshot.contracts)+len(replayNodes))
	appendJoinedContract := func(contract CreatedCoreContract) error {
		if joinedContractIDs[contract.ContractID()] {
			return fmt.Errorf("joined snapshot repeats contract id %s", contract.ContractID())
		}
		joinedContractIDs[contract.ContractID()] = true
		joinedContracts = append(joinedContracts, contract)
		return nil
	}
	for _, contract := range singletonSnapshot.contracts {
		if contract.TemplateID().Template() == CoreContractTemplateGuardianGovernanceReplayNode {
			return ActiveCoreContracts{}, fmt.Errorf("singleton snapshot holds replay node %s", contract.ContractID())
		}
		if err := appendJoinedContract(contract); err != nil {
			return ActiveCoreContracts{}, err
		}
	}
	governanceReplayNodeCount := 0
	otherReplayNodeCount := 0
	otherReplayNodeChargedBytes := int64(0)
	for _, contract := range replayNodes {
		replayNodeKey, isReplayNode := contract.GuardianGovernanceReplayNodeKey()
		if contract.TemplateID().Template() != CoreContractTemplateGuardianGovernanceReplayNode || !isReplayNode || contract.GuardianGovernance() != guardianGovernance {
			return ActiveCoreContracts{}, fmt.Errorf("%s is not a GuardianGovernanceReplayNode of %s", contract.ContractID(), guardianGovernance)
		}
		if replayNodeKey.Namespace().IsCoreGovernanceReplayNamespace() {
			governanceReplayNodeCount++
		} else {
			otherReplayNodeCount++
			otherReplayNodeChargedBytes += int64(contract.CreatedEventBlobByteCount()) + replayNodeLimit.overheadBytesPerNode
		}
		if err := appendJoinedContract(contract); err != nil {
			return ActiveCoreContracts{}, err
		}
	}
	if governanceReplayNodeCount > MaxCoreGovernanceReplayNodesPerSnapshot {
		return ActiveCoreContracts{}, fmt.Errorf("%d core governance replay nodes exceed %d", governanceReplayNodeCount, MaxCoreGovernanceReplayNodesPerSnapshot)
	}
	if otherReplayNodeCount > replayNodeLimit.maxReplayNodeCount {
		return ActiveCoreContracts{}, fmt.Errorf("%d replay nodes exceed the limit of %d", otherReplayNodeCount, replayNodeLimit.maxReplayNodeCount)
	}
	if otherReplayNodeChargedBytes > replayNodeLimit.maxChargedBytes {
		return ActiveCoreContracts{}, fmt.Errorf("%d replay node bytes exceed the limit of %d", otherReplayNodeChargedBytes, replayNodeLimit.maxChargedBytes)
	}
	if len(joinedContracts) != len(singletonSnapshot.contracts)+len(replayNodes) {
		panic("cantonclient: joined snapshot lost a contract")
	}
	snapshot := ActiveCoreContracts{
		contracts:                            joinedContracts,
		replayNodeTruncation:                 replayNodeTruncation,
		replayNodeLimitReachedBeforeEarlyEnd: replayNodeLimitReachedBeforeTheEnd,
	}
	if !snapshot.ReplayNodesTruncated() {
		panic("cantonclient: joined snapshot does not report truncated replay nodes")
	}
	if snapshot.ReplayNodeTruncationCauses()[0] != replayNodeTruncation {
		panic("cantonclient: joined snapshot reports another first truncation cause")
	}
	return snapshot, nil
}

// receiveActiveCoreContracts feeds one GetActiveContracts stream into collector until io.EOF or the entry ceiling of a full read.
func (reader *grpcCoreContractReader) receiveActiveCoreContracts(ctx context.Context, activeAtOffset int64, eventFormat *apiv2.EventFormat, collector *activeCoreContractCollector) (entryCeilingReached bool, err error) {
	streamCtx, cancel := context.WithCancel(ctx)
	defer cancel()
	stream, err := reader.state.GetActiveContracts(streamCtx, &apiv2.GetActiveContractsRequest{
		ActiveAtOffset:                 activeAtOffset,
		EventFormat:                    eventFormat,
		IncludeIncompleteReassignments: false,
	})
	if err != nil {
		return false, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
	}
	// One entry per synchronizer a contract is active on; the collector refuses a repeated kept contract id.
	// collector.maxReceivedEntryCount bounds the loop.
	for entryIndex := 0; ; entryIndex++ {
		response, err := stream.Recv()
		if errors.Is(err, io.EOF) {
			return false, nil
		}
		if err != nil {
			return false, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
		}
		entryCeilingReached, err := collector.admitReceivedEntry()
		if err != nil {
			return false, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
		}
		if entryCeilingReached {
			return true, nil
		}
		activeContract := response.GetActiveContract()
		if activeContract == nil {
			return false, fmt.Errorf("GetActiveContracts(%d): entry %d is not an active contract", activeAtOffset, entryIndex)
		}
		createdEvent := activeContract.GetCreatedEvent()
		if createdEvent.GetOffset() <= 0 || createdEvent.GetOffset() > activeAtOffset {
			return false, fmt.Errorf("GetActiveContracts(%d): created event offset %d is outside [1, %d]", activeAtOffset, createdEvent.GetOffset(), activeAtOffset)
		}
		contract, err := reader.decoder.decodeCreatedCoreContract(createdEvent, activeContract.GetSynchronizerId())
		if err != nil {
			return false, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
		}
		if err := collector.keepActiveContract(contract); err != nil {
			return false, fmt.Errorf("GetActiveContracts(%d): %w", activeAtOffset, err)
		}
	}
}

func (reader *grpcCoreContractReader) SubscribeCoreContractUpdates(ctx context.Context, beginExclusive int64, advanceSink chan<- CoreContractLedgerAdvance) (*Subscription, error) {
	if beginExclusive < 0 {
		return nil, fmt.Errorf("GetUpdates: negative begin offset %d", beginExclusive)
	}
	streamCtx, cancel := context.WithCancel(ctx)
	stream, err := reader.update.GetUpdates(streamCtx, &apiv2.GetUpdatesRequest{
		BeginExclusive: beginExclusive,
		UpdateFormat: &apiv2.UpdateFormat{
			IncludeTransactions: &apiv2.TransactionFormat{
				TransactionShape: apiv2.TransactionShape_TRANSACTION_SHAPE_ACS_DELTA,
				EventFormat:      reader.decoder.eventFormat(),
			},
			// A core contract moving between synchronizers fails the stream.
			IncludeReassignments: reader.decoder.eventFormat(),
		},
	})
	if err != nil {
		cancel()
		return nil, fmt.Errorf("GetUpdates: %w", err)
	}
	subscription := NewSubscription(cancel)
	go func() {
		defer subscription.Close()
		previousOffset := beginExclusive
		// Runs until cancellation or a stream error.
		for {
			response, err := stream.Recv()
			if err != nil {
				if streamCtx.Err() != nil {
					return
				}
				subscription.Fail(fmt.Errorf("GetUpdates stream ended: %w", err))
				return
			}
			advance, movesTheOffset, err := reader.decoder.decodeUpdatesResponse(response, previousOffset)
			if err != nil {
				subscription.Fail(fmt.Errorf("GetUpdates: %w: %w", ErrCoreContractStreamDecode, err))
				return
			}
			if !movesTheOffset {
				continue
			}
			previousOffset = advance.offset
			select {
			case <-streamCtx.Done():
				return
			case advanceSink <- advance:
			}
		}
	}()
	return subscription, nil
}

// decodeUpdatesResponse returns movesTheOffset false for a checkpoint at previousOffset.
func (decoder coreContractDecoder) decodeUpdatesResponse(response *apiv2.GetUpdatesResponse, previousOffset int64) (advance CoreContractLedgerAdvance, movesTheOffset bool, err error) {
	switch update := response.GetUpdate().(type) {
	case *apiv2.GetUpdatesResponse_Transaction:
		updates, err := decoder.decodeTransactionCoreContractUpdates(update.Transaction, previousOffset)
		if err != nil {
			return CoreContractLedgerAdvance{}, false, err
		}
		if len(updates) == 0 || len(updates) > maxCoreContractUpdatesPerTransaction {
			return CoreContractLedgerAdvance{}, false, fmt.Errorf("transaction at offset %d has %d core contract updates, expected [1, %d]", update.Transaction.GetOffset(), len(updates), maxCoreContractUpdatesPerTransaction)
		}
		return CoreContractLedgerAdvance{offset: update.Transaction.GetOffset(), updates: updates}, true, nil
	case *apiv2.GetUpdatesResponse_OffsetCheckpoint:
		checkpointOffset := update.OffsetCheckpoint.GetOffset()
		if checkpointOffset < previousOffset {
			return CoreContractLedgerAdvance{}, false, fmt.Errorf("offset checkpoint %d is below offset %d", checkpointOffset, previousOffset)
		}
		if checkpointOffset == previousOffset {
			return CoreContractLedgerAdvance{}, false, nil
		}
		return CoreContractLedgerAdvance{offset: checkpointOffset}, true, nil
	default:
		return CoreContractLedgerAdvance{}, false, fmt.Errorf("unexpected update %T after offset %d", update, previousOffset)
	}
}

// ErrCoreContractStreamDecode wraps a SubscribeCoreContractUpdates failure on an update the decoder refuses; a reconnect from the same offset receives it again.
var ErrCoreContractStreamDecode = errors.New("cantonclient: core contract update refused by the decoder")

// prunedDataAccessedErrorID is the Canton error id of a read below the pruning offset.
const prunedDataAccessedErrorID = "PARTICIPANT_PRUNED_DATA_ACCESSED"

// IsPrunedOffsetError is true for FAILED_PRECONDITION/PARTICIPANT_PRUNED_DATA_ACCESSED anywhere in the error chain.
func IsPrunedOffsetError(err error) bool {
	grpcStatus, hasStatus := status.FromError(err)
	if !hasStatus || err == nil {
		return false
	}
	return grpcStatus.Code() == codes.FailedPrecondition && strings.Contains(grpcStatus.Message(), prunedDataAccessedErrorID)
}

// decodeTransactionCoreContractUpdates decodes every event of an ACS_DELTA transaction; its offset must follow previousOffset.
func (decoder coreContractDecoder) decodeTransactionCoreContractUpdates(transaction *apiv2.Transaction, previousOffset int64) ([]CoreContractUpdate, error) {
	if transaction == nil {
		return nil, errors.New("missing transaction")
	}
	offset := transaction.GetOffset()
	if offset <= previousOffset {
		return nil, fmt.Errorf("transaction offset %d does not follow offset %d", offset, previousOffset)
	}
	if len(transaction.GetEvents()) == 0 {
		return nil, fmt.Errorf("transaction at offset %d has no events", offset)
	}
	updates := make([]CoreContractUpdate, 0, len(transaction.GetEvents()))
	for eventIndex, event := range transaction.GetEvents() {
		switch ledgerEvent := event.GetEvent().(type) {
		case *apiv2.Event_Created:
			if ledgerEvent.Created.GetOffset() != offset {
				return nil, fmt.Errorf("transaction at offset %d: event %d has offset %d", offset, eventIndex, ledgerEvent.Created.GetOffset())
			}
			created, err := decoder.decodeCreatedCoreContract(ledgerEvent.Created, transaction.GetSynchronizerId())
			if err != nil {
				return nil, fmt.Errorf("transaction at offset %d: event %d: %w", offset, eventIndex, err)
			}
			updates = append(updates, CoreContractUpdate{offset: offset, kind: CoreContractUpdateKindCreated, created: created})
		case *apiv2.Event_Archived:
			if ledgerEvent.Archived.GetOffset() != offset {
				return nil, fmt.Errorf("transaction at offset %d: event %d has offset %d", offset, eventIndex, ledgerEvent.Archived.GetOffset())
			}
			archived, err := decoder.decodeArchivedCoreContract(ledgerEvent.Archived)
			if err != nil {
				return nil, fmt.Errorf("transaction at offset %d: event %d: %w", offset, eventIndex, err)
			}
			updates = append(updates, CoreContractUpdate{offset: offset, kind: CoreContractUpdateKindArchived, archived: archived})
		default:
			return nil, fmt.Errorf("transaction at offset %d: event %d is %T, expected a created or archived event", offset, eventIndex, ledgerEvent)
		}
	}
	return updates, nil
}

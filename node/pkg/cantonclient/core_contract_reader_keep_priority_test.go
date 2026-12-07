package cantonclient

import (
	"bytes"
	"context"
	"strings"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

var testNttGovernanceReplayNamespace = NttGovernanceReplayNamespacePrefix + strings.Repeat("d4", 32)

func replayNodeResponseInNamespace(serial int, namespace string) *apiv2.GetActiveContractsResponse {
	return activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, snapshotContractIDHex(serial),
		map[string]*apiv2.Value{"namespace": textValue(namespace)}))
}

func claimedRootsReplayNodeResponse(serial int) *apiv2.GetActiveContractsResponse {
	return replayNodeResponseInNamespace(serial, ClaimedRootsReplayNamespace)
}

func nttGovernanceReplayNodeResponse(serial int) *apiv2.GetActiveContractsResponse {
	return replayNodeResponseInNamespace(serial, testNttGovernanceReplayNamespace)
}

func withCreatedEventBlobByteCount(response *apiv2.GetActiveContractsResponse, byteCount int) *apiv2.GetActiveContractsResponse {
	response.GetActiveContract().GetCreatedEvent().CreatedEventBlob = bytes.Repeat([]byte{0x5a}, byteCount)
	return response
}

func snapshotContractIDsOf(snapshot ActiveCoreContracts) []string {
	contractIDs := []string{}
	for _, contract := range snapshot.Contracts() {
		contractIDs = append(contractIDs, contract.ContractID().String())
	}
	return contractIDs
}

func snapshotContractIDHexes(serials ...int) []string {
	contractIDs := make([]string, 0, len(serials))
	for _, serial := range serials {
		contractIDs = append(contractIDs, snapshotContractIDHex(serial))
	}
	return contractIDs
}

func TestGuardianGovernanceKeepPriorityOfReplayNamespace(t *testing.T) {
	cases := []struct {
		name          string
		namespaceText string
		wantPriority  GuardianGovernanceKeepPriority
	}{
		{name: "core governance trie", namespaceText: CoreGovernanceReplayNamespace, wantPriority: KeepPriorityCoreGovernanceTrie},
		{name: "claimed-roots tree", namespaceText: ClaimedRootsReplayNamespace, wantPriority: KeepPriorityClaimedRootsTree},
		{name: "NTT governance trie", namespaceText: testNttGovernanceReplayNamespace, wantPriority: KeepPriorityNttGovernanceTries},
		{name: "NTT manager trie", namespaceText: testNttManagerReplayNamespace, wantPriority: KeepPriorityNttManagerTries},
		{name: "NTT governance prefix with 63 nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("d", 63), wantPriority: KeepPriorityNttManagerTries},
		{name: "NTT governance prefix with 65 nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("d", 65), wantPriority: KeepPriorityNttManagerTries},
		{name: "NTT governance prefix with uppercase nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("D4", 32), wantPriority: KeepPriorityNttManagerTries},
		{name: "claimed-roots namespace with a trailing space", namespaceText: ClaimedRootsReplayNamespace + " ", wantPriority: KeepPriorityNttManagerTries},
		{name: "core governance namespace in uppercase", namespaceText: strings.ToUpper(CoreGovernanceReplayNamespace), wantPriority: KeepPriorityNttManagerTries},
		{name: "integrator namespace", namespaceText: "app", wantPriority: KeepPriorityNttManagerTries},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			namespace, err := ParseReplayNamespace(tc.namespaceText)
			require.NoError(t, err)
			assert.Equal(t, tc.wantPriority, namespace.GuardianGovernanceKeepPriority())
		})
	}
}

func TestGuardianGovernanceKeepPriorityOrderAndText(t *testing.T) {
	cases := []struct {
		priority GuardianGovernanceKeepPriority
		wantText string
	}{
		{priority: KeepPriorityCoreGovernanceTrie, wantText: "core_governance_trie"},
		{priority: KeepPriorityNttGovernanceTries, wantText: "ntt_governance_tries"},
		{priority: KeepPriorityClaimedRootsTree, wantText: "claimed_roots_tree"},
		{priority: KeepPriorityNttManagerTries, wantText: "ntt_manager_tries"},
		{priority: GuardianGovernanceKeepPriority(0), wantText: "unknown_guardian_governance_keep_priority_0"},
		{priority: GuardianGovernanceKeepPriority(5), wantText: "unknown_guardian_governance_keep_priority_5"},
	}
	for _, tc := range cases {
		t.Run(tc.wantText, func(t *testing.T) {
			assert.Equal(t, tc.wantText, tc.priority.String())
		})
	}
	assert.Less(t, KeepPriorityCoreGovernanceTrie, KeepPriorityNttGovernanceTries)
	assert.Less(t, KeepPriorityNttGovernanceTries, KeepPriorityClaimedRootsTree)
	assert.Less(t, KeepPriorityClaimedRootsTree, KeepPriorityNttManagerTries)
}

func TestReadActiveCoreContractsKeepsTheReplayNodeFamiliesInPriorityOrder(t *testing.T) {
	coreState := activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 1, snapshotContractIDHex(100), nil))
	manager := guardianGovernanceReplayNodeResponse
	cases := []struct {
		name            string
		maxReplayNodes  int
		responses       []*apiv2.GetActiveContractsResponse
		wantContractIDs []string
		wantTruncated   bool
	}{
		{name: "every family within the limit keeps snapshot order", maxReplayNodes: 3,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), claimedRootsReplayNodeResponse(2), nttGovernanceReplayNodeResponse(3), coreState},
			wantContractIDs: snapshotContractIDHexes(1, 2, 3, 100)},
		{name: "claimed-roots node after manager nodes at the limit takes the latest manager slot", maxReplayNodes: 2,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), manager(2), claimedRootsReplayNodeResponse(3)},
			wantContractIDs: snapshotContractIDHexes(1, 3), wantTruncated: true},
		{name: "NTT governance node after manager nodes at the limit takes the latest manager slot", maxReplayNodes: 2,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), manager(2), nttGovernanceReplayNodeResponse(3)},
			wantContractIDs: snapshotContractIDHexes(1, 3), wantTruncated: true},
		{name: "two priority nodes take the two latest manager slots", maxReplayNodes: 3,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), manager(2), manager(3), claimedRootsReplayNodeResponse(4), nttGovernanceReplayNodeResponse(5)},
			wantContractIDs: snapshotContractIDHexes(1, 4, 5), wantTruncated: true},
		{name: "manager node does not take a claimed-roots slot", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), manager(2)},
			wantContractIDs: snapshotContractIDHexes(1), wantTruncated: true},
		{name: "manager node does not take an NTT governance slot", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{nttGovernanceReplayNodeResponse(1), manager(2)},
			wantContractIDs: snapshotContractIDHexes(1), wantTruncated: true},
		{name: "claimed-roots node does not take an NTT governance slot", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{nttGovernanceReplayNodeResponse(1), claimedRootsReplayNodeResponse(2)},
			wantContractIDs: snapshotContractIDHexes(1), wantTruncated: true},
		{name: "NTT governance node takes the latest claimed-roots slot", maxReplayNodes: 2,
			responses:       []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), claimedRootsReplayNodeResponse(2), nttGovernanceReplayNodeResponse(3)},
			wantContractIDs: snapshotContractIDHexes(1, 3), wantTruncated: true},
		{name: "NTT governance node takes the latest manager slots before a claimed-roots slot", maxReplayNodes: 3,
			responses: []*apiv2.GetActiveContractsResponse{manager(1), claimedRootsReplayNodeResponse(2), manager(3),
				nttGovernanceReplayNodeResponse(4), nttGovernanceReplayNodeResponse(5), nttGovernanceReplayNodeResponse(6)},
			wantContractIDs: snapshotContractIDHexes(4, 5, 6), wantTruncated: true},
		{name: "second NTT governance node takes the claimed-roots slot after the manager slot", maxReplayNodes: 2,
			responses: []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), manager(2),
				nttGovernanceReplayNodeResponse(3), nttGovernanceReplayNodeResponse(4)},
			wantContractIDs: snapshotContractIDHexes(3, 4), wantTruncated: true},
		{name: "claimed-roots node takes a manager slot and keeps the other claimed-roots node", maxReplayNodes: 2,
			responses: []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), manager(2), claimedRootsReplayNodeResponse(3),
				claimedRootsReplayNodeResponse(4)},
			wantContractIDs: snapshotContractIDHexes(1, 3), wantTruncated: true},
		{name: "NTT governance node does not take an NTT governance slot", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{nttGovernanceReplayNodeResponse(1), nttGovernanceReplayNodeResponse(2)},
			wantContractIDs: snapshotContractIDHexes(1), wantTruncated: true},
		{name: "core governance trie stays outside the limit", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), coreGovernanceReplayNodeResponse(2), claimedRootsReplayNodeResponse(3)},
			wantContractIDs: snapshotContractIDHexes(2, 3), wantTruncated: true},
		{name: "singletons keep their snapshot position", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), coreState, nttGovernanceReplayNodeResponse(2)},
			wantContractIDs: snapshotContractIDHexes(100, 2), wantTruncated: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.responses...)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, tc.maxReplayNodes), testReadTimeouts(t))
			require.NoError(t, err)
			assert.Len(t, service.requests, 1)
			assert.Equal(t, tc.wantTruncated, snapshot.ReplayNodesTruncated())
			assert.Equal(t, tc.wantContractIDs, snapshotContractIDsOf(snapshot))
		})
	}
}

func TestReadActiveCoreContractsKeepsTheReplayNodeFamiliesInPriorityOrderAtTheByteLimit(t *testing.T) {
	const overheadBytesPerNode = 10
	nodeChargedBytes := int64(len(testCreatedEventBlob)) + overheadBytesPerNode
	manager := guardianGovernanceReplayNodeResponse
	cases := []struct {
		name            string
		maxChargedBytes int64
		responses       []*apiv2.GetActiveContractsResponse
		wantContractIDs []string
	}{
		{name: "claimed-roots node takes the bytes of the latest manager node", maxChargedBytes: 2 * nodeChargedBytes,
			responses:       []*apiv2.GetActiveContractsResponse{manager(1), manager(2), claimedRootsReplayNodeResponse(3)},
			wantContractIDs: snapshotContractIDHexes(1, 3)},
		{name: "a large NTT governance node takes the bytes of as many manager nodes as it needs", maxChargedBytes: 3 * nodeChargedBytes,
			responses: []*apiv2.GetActiveContractsResponse{manager(1), manager(2), manager(3),
				withCreatedEventBlobByteCount(nttGovernanceReplayNodeResponse(4), 2*len(testCreatedEventBlob)+overheadBytesPerNode)},
			wantContractIDs: snapshotContractIDHexes(1, 4)},
		{name: "a claimed-roots node above the whole byte limit takes nothing", maxChargedBytes: 2 * nodeChargedBytes,
			responses: []*apiv2.GetActiveContractsResponse{manager(1), manager(2),
				withCreatedEventBlobByteCount(claimedRootsReplayNodeResponse(3), int(2*nodeChargedBytes))},
			wantContractIDs: snapshotContractIDHexes(1, 2)},
		{name: "a claimed-roots node that does not fit after the manager nodes takes nothing", maxChargedBytes: 3 * nodeChargedBytes,
			responses: []*apiv2.GetActiveContractsResponse{nttGovernanceReplayNodeResponse(1), nttGovernanceReplayNodeResponse(2), manager(3),
				withCreatedEventBlobByteCount(claimedRootsReplayNodeResponse(4), 2*len(testCreatedEventBlob))},
			wantContractIDs: snapshotContractIDHexes(1, 2, 3)},
		{name: "a large NTT governance node takes the bytes of the manager node, then of the latest claimed-roots node", maxChargedBytes: 3 * nodeChargedBytes,
			responses: []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), claimedRootsReplayNodeResponse(2), manager(3),
				withCreatedEventBlobByteCount(nttGovernanceReplayNodeResponse(4), 2*len(testCreatedEventBlob)+overheadBytesPerNode)},
			wantContractIDs: snapshotContractIDHexes(1, 4)},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, _ := testCoreContractReaderWithSnapshot(t, tc.responses...)
			limit, err := NewReplayNodeSnapshotLimit(MaxActiveCoreContractsPerSnapshot, tc.maxChargedBytes, overheadBytesPerNode)
			require.NoError(t, err)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, limit, testReadTimeouts(t))
			require.NoError(t, err)
			assert.True(t, snapshot.ReplayNodesTruncated())
			assert.Equal(t, tc.wantContractIDs, snapshotContractIDsOf(snapshot))
		})
	}
}

// 2^12 manager trie nodes before and 2^12 after the claimed-roots and NTT governance nodes, at a limit of 8 nodes.
func TestReadActiveCoreContractsKeepsTheClaimedRootsAndNttGovernanceNodesAgainstAManagerFlood(t *testing.T) {
	const managerNodeCountPerSide = 1 << 12
	const maxReplayNodes = 8
	const claimedRootsSerial = 1
	const nttGovernanceSerial = 2
	const firstManagerSerial = 10
	responses := nttManagerReplayNodeResponses(firstManagerSerial, managerNodeCountPerSide)
	responses = append(responses, claimedRootsReplayNodeResponse(claimedRootsSerial), nttGovernanceReplayNodeResponse(nttGovernanceSerial))
	responses = append(responses, nttManagerReplayNodeResponses(firstManagerSerial+managerNodeCountPerSide, managerNodeCountPerSide)...)
	limitCases := []struct {
		name  string
		limit func(t *testing.T) ReplayNodeSnapshotLimit
	}{
		{name: "count limit", limit: func(t *testing.T) ReplayNodeSnapshotLimit { return replayNodeCountLimit(t, maxReplayNodes) }},
		{name: "byte limit", limit: func(t *testing.T) ReplayNodeSnapshotLimit {
			limit, err := NewReplayNodeSnapshotLimit(MaxActiveCoreContractsPerSnapshot, maxReplayNodes*int64(len(testCreatedEventBlob)), 0)
			require.NoError(t, err)
			return limit
		}},
	}
	for _, limitCase := range limitCases {
		t.Run(limitCase.name, func(t *testing.T) {
			reader, _ := testCoreContractReaderWithSnapshot(t, responses...)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, limitCase.limit(t), testReadTimeouts(t))
			require.NoError(t, err)
			assert.True(t, snapshot.ReplayNodesTruncated())
			wantContractIDs := []string{}
			for serial := firstManagerSerial; serial < firstManagerSerial+maxReplayNodes-2; serial++ {
				wantContractIDs = append(wantContractIDs, snapshotContractIDHex(serial))
			}
			wantContractIDs = append(wantContractIDs, snapshotContractIDHex(claimedRootsSerial), snapshotContractIDHex(nttGovernanceSerial))
			assert.Equal(t, wantContractIDs, snapshotContractIDsOf(snapshot))
		})
	}
}

func TestReadActiveCoreContractsReportsEveryTruncationCause(t *testing.T) {
	const maxFullReadEntryCount = 3
	manager := guardianGovernanceReplayNodeResponse
	cases := []struct {
		name                     string
		fullResponses            []*apiv2.GetActiveContractsResponse
		fullReadWaitsForDeadline bool
		maxReplayNodes           int
		wantCauses               []ReplayNodeTruncation
	}{
		{name: "complete read within the limit", fullResponses: []*apiv2.GetActiveContractsResponse{manager(1)},
			maxReplayNodes: 2, wantCauses: []ReplayNodeTruncation{}},
		{name: "complete read above the replay node limit", fullResponses: []*apiv2.GetActiveContractsResponse{manager(1), manager(2)},
			maxReplayNodes: 1, wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationReplayNodeLimit}},
		{name: "entry ceiling within the replay node limit", fullResponses: nttManagerReplayNodeResponses(1, maxFullReadEntryCount+1),
			maxReplayNodes: maxFullReadEntryCount, wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationEntryCeiling}},
		{name: "entry ceiling after the replay node limit", fullResponses: nttManagerReplayNodeResponses(1, maxFullReadEntryCount+1),
			maxReplayNodes: 1, wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationEntryCeiling, ReplayNodeTruncationReplayNodeLimit}},
		{name: "full read deadline within the replay node limit", fullResponses: []*apiv2.GetActiveContractsResponse{manager(1)},
			fullReadWaitsForDeadline: true, maxReplayNodes: 2, wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationFullReadDeadline}},
		{name: "full read deadline after the replay node limit", fullResponses: []*apiv2.GetActiveContractsResponse{manager(1), manager(2)},
			fullReadWaitsForDeadline: true, maxReplayNodes: 1, wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationFullReadDeadline, ReplayNodeTruncationReplayNodeLimit}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.fullResponses...)
			reader.maxFullReadEntryCount = maxFullReadEntryCount
			service.stream.waitsForStreamEnd = tc.fullReadWaitsForDeadline
			service.singletonStream = &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{responses: singletonSnapshotResponses()}
			readTimeouts, err := NewActiveCoreContractReadTimeouts(50*time.Millisecond, time.Minute)
			require.NoError(t, err)
			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()

			snapshot, err := reader.ReadActiveCoreContracts(ctx, 7, replayNodeCountLimit(t, tc.maxReplayNodes), readTimeouts)
			require.NoError(t, err)
			causes := snapshot.ReplayNodeTruncationCauses()
			assert.Equal(t, tc.wantCauses, causes)
			if len(tc.wantCauses) == 0 {
				assert.Equal(t, ReplayNodeTruncationNone, snapshot.ReplayNodeTruncation())
				return
			}
			assert.Equal(t, tc.wantCauses[0], snapshot.ReplayNodeTruncation(), "the first cause decides the index state")
			causes[0] = ReplayNodeTruncationNone
			assert.Equal(t, tc.wantCauses, snapshot.ReplayNodeTruncationCauses(), "the causes are a copy")
		})
	}
}

func TestJoinTruncatedSnapshotReportsTheReplayNodeLimitReachedBeforeTheEnd(t *testing.T) {
	guardianGovernance := testCoreContractDecoder(t).guardianGovernance
	nttNode := decodedSnapshotContractFromEvent(t, guardianGovernanceReplayNodeResponse(1))
	cases := []struct {
		name                   string
		truncation             ReplayNodeTruncation
		replayNodeLimitReached bool
		wantCauses             []ReplayNodeTruncation
	}{
		{name: "entry ceiling only", truncation: ReplayNodeTruncationEntryCeiling,
			wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationEntryCeiling}},
		{name: "entry ceiling and replay node limit", truncation: ReplayNodeTruncationEntryCeiling, replayNodeLimitReached: true,
			wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationEntryCeiling, ReplayNodeTruncationReplayNodeLimit}},
		{name: "full read deadline and replay node limit", truncation: ReplayNodeTruncationFullReadDeadline, replayNodeLimitReached: true,
			wantCauses: []ReplayNodeTruncation{ReplayNodeTruncationFullReadDeadline, ReplayNodeTruncationReplayNodeLimit}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			snapshot, err := joinTruncatedSnapshot(guardianGovernance, replayNodeCountLimit(t, 1), []CreatedCoreContract{nttNode}, decodedSingletonSnapshot(t), tc.truncation, tc.replayNodeLimitReached)
			require.NoError(t, err)
			assert.Equal(t, tc.truncation, snapshot.ReplayNodeTruncation())
			assert.Equal(t, tc.wantCauses, snapshot.ReplayNodeTruncationCauses())
		})
	}
}

// 2^12 claimed-roots nodes before and 2^12 after an NTT governance node, at a limit of 8 nodes: claims are
// permissionless, so the claimed-roots tree must not take the room of an NTT governance trie.
func TestReadActiveCoreContractsKeepsTheNttGovernanceNodeAgainstAClaimsFlood(t *testing.T) {
	const claimedRootsNodeCountPerSide = 1 << 12
	const maxReplayNodes = 8
	const nttGovernanceSerial = 1
	const firstClaimedRootsSerial = 10
	responses := make([]*apiv2.GetActiveContractsResponse, 0, 2*claimedRootsNodeCountPerSide+1)
	for serial := firstClaimedRootsSerial; serial < firstClaimedRootsSerial+claimedRootsNodeCountPerSide; serial++ {
		responses = append(responses, claimedRootsReplayNodeResponse(serial))
	}
	responses = append(responses, nttGovernanceReplayNodeResponse(nttGovernanceSerial))
	for serial := firstClaimedRootsSerial + claimedRootsNodeCountPerSide; serial < firstClaimedRootsSerial+2*claimedRootsNodeCountPerSide; serial++ {
		responses = append(responses, claimedRootsReplayNodeResponse(serial))
	}
	reader, _ := testCoreContractReaderWithSnapshot(t, responses...)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, maxReplayNodes), testReadTimeouts(t))
	require.NoError(t, err)
	assert.True(t, snapshot.ReplayNodesTruncated())
	wantContractIDs := []string{}
	for serial := firstClaimedRootsSerial; serial < firstClaimedRootsSerial+maxReplayNodes-1; serial++ {
		wantContractIDs = append(wantContractIDs, snapshotContractIDHex(serial))
	}
	wantContractIDs = append(wantContractIDs, snapshotContractIDHex(nttGovernanceSerial))
	assert.Equal(t, wantContractIDs, snapshotContractIDsOf(snapshot))
}

func TestReadActiveCoreContractsRefusesAContractIDRepeatedAfterItsEviction(t *testing.T) {
	cases := []struct {
		name            string
		responses       []*apiv2.GetActiveContractsResponse
		wantErr         bool
		wantContractIDs []string
	}{
		{name: "evicted manager node received again", responses: []*apiv2.GetActiveContractsResponse{
			guardianGovernanceReplayNodeResponse(1), claimedRootsReplayNodeResponse(2), guardianGovernanceReplayNodeResponse(1)}, wantErr: true},
		{name: "evicted claimed-roots node received again", responses: []*apiv2.GetActiveContractsResponse{
			claimedRootsReplayNodeResponse(1), nttGovernanceReplayNodeResponse(2), claimedRootsReplayNodeResponse(1)}, wantErr: true},
		{name: "kept node received again", responses: []*apiv2.GetActiveContractsResponse{
			nttGovernanceReplayNodeResponse(1), nttGovernanceReplayNodeResponse(1)}, wantErr: true},
		{name: "node left out without a keep received again stays left out", responses: []*apiv2.GetActiveContractsResponse{
			nttGovernanceReplayNodeResponse(1), guardianGovernanceReplayNodeResponse(2), guardianGovernanceReplayNodeResponse(2)},
			wantContractIDs: snapshotContractIDHexes(1)},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, _ := testCoreContractReaderWithSnapshot(t, tc.responses...)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, 1), testReadTimeouts(t))
			if tc.wantErr {
				require.ErrorContains(t, err, "repeats contract id")
				assert.Equal(t, ActiveCoreContracts{}, snapshot)
				return
			}
			require.NoError(t, err)
			assert.True(t, snapshot.ReplayNodesTruncated())
			assert.Equal(t, tc.wantContractIDs, snapshotContractIDsOf(snapshot))
		})
	}
}

// At a count limit of 2, byte-limit evictions of two nodes for one free a count slot; the eviction cap of
// 2 * maxReplayNodeCount then leaves the last NTT governance node out instead of evicting a claimed-roots node.
func TestReadActiveCoreContractsLeavesANodeOutAtTheEvictionCap(t *testing.T) {
	manager := guardianGovernanceReplayNodeResponse
	limit, err := NewReplayNodeSnapshotLimit(2, 33, 0)
	require.NoError(t, err)
	responses := []*apiv2.GetActiveContractsResponse{
		withCreatedEventBlobByteCount(manager(1), 13), withCreatedEventBlobByteCount(manager(2), 13),
		withCreatedEventBlobByteCount(claimedRootsReplayNodeResponse(3), 25), // evicts 2 and 1: 2 evictions
		withCreatedEventBlobByteCount(manager(4), 8),                         // fits the freed count slot
		withCreatedEventBlobByteCount(claimedRootsReplayNodeResponse(5), 8),  // evicts 4: 3 evictions
		withCreatedEventBlobByteCount(nttGovernanceReplayNodeResponse(6), 8), // evicts 5: 4 evictions, the cap
		withCreatedEventBlobByteCount(nttGovernanceReplayNodeResponse(7), 8), // would evict 3; left out at the cap
	}
	reader, _ := testCoreContractReaderWithSnapshot(t, responses...)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, limit, testReadTimeouts(t))
	require.NoError(t, err)
	assert.True(t, snapshot.ReplayNodesTruncated())
	assert.Equal(t, snapshotContractIDHexes(3, 6), snapshotContractIDsOf(snapshot))
}

func TestReadActiveCoreContractsReportsBothCausesWhenAnEvictionPrecedesTheEarlyEnd(t *testing.T) {
	const maxFullReadEntryCount = 3
	responses := []*apiv2.GetActiveContractsResponse{
		guardianGovernanceReplayNodeResponse(1), claimedRootsReplayNodeResponse(2), nttGovernanceReplayNodeResponse(3), guardianGovernanceReplayNodeResponse(4),
	}
	reader, service := testCoreContractReaderWithSnapshot(t, responses...)
	reader.maxFullReadEntryCount = maxFullReadEntryCount
	service.singletonStream = &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{responses: singletonSnapshotResponses()}
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 7, replayNodeCountLimit(t, 1), testReadTimeouts(t))
	require.NoError(t, err)
	assert.Equal(t, []ReplayNodeTruncation{ReplayNodeTruncationEntryCeiling, ReplayNodeTruncationReplayNodeLimit}, snapshot.ReplayNodeTruncationCauses())
	assert.Equal(t, append(snapshotContractIDHexes(100, 101, 102), snapshotContractIDHex(3)), snapshotContractIDsOf(snapshot))
}

// The decoder applies ParseGuardianGovernanceReplayNamespace, so a malformed NTT governance namespace never reaches
// the keep priority; GuardianGovernanceKeepPriority ranks it last for namespaces from ParseReplayNamespace.
func TestParseGuardianGovernanceReplayNamespaceRefusesMalformedNttGovernanceNamespaces(t *testing.T) {
	cases := []struct {
		name          string
		namespaceText string
		wantErr       bool
	}{
		{name: "64 lowercase nibbles", namespaceText: testNttGovernanceReplayNamespace},
		{name: "63 nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("d", 63), wantErr: true},
		{name: "65 nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("d", 65), wantErr: true},
		{name: "uppercase nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("D4", 32), wantErr: true},
		{name: "non-hex nibbles", namespaceText: NttGovernanceReplayNamespacePrefix + strings.Repeat("g4", 32), wantErr: true},
		{name: "prefix only", namespaceText: NttGovernanceReplayNamespacePrefix, wantErr: true},
		{name: "prefix without the colon", namespaceText: "ntt-governance" + strings.Repeat("d4", 32), wantErr: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			namespace, err := ParseGuardianGovernanceReplayNamespace(tc.namespaceText)
			if tc.wantErr {
				require.ErrorContains(t, err, "outside the guardianGovernance namespace set")
				assert.Equal(t, ReplayNamespace{}, namespace)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, KeepPriorityNttGovernanceTries, namespace.GuardianGovernanceKeepPriority())
		})
	}
}

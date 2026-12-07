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
		{name: "claimed-roots tree", namespaceText: ClaimedRootsReplayNamespace, wantPriority: KeepPriorityClaimedRootsAndNttGovernanceTries},
		{name: "NTT governance trie", namespaceText: testNttGovernanceReplayNamespace, wantPriority: KeepPriorityClaimedRootsAndNttGovernanceTries},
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
		{priority: KeepPriorityClaimedRootsAndNttGovernanceTries, wantText: "claimed_roots_and_ntt_governance_tries"},
		{priority: KeepPriorityNttManagerTries, wantText: "ntt_manager_tries"},
		{priority: GuardianGovernanceKeepPriority(0), wantText: "unknown_guardian_governance_keep_priority_0"},
		{priority: GuardianGovernanceKeepPriority(4), wantText: "unknown_guardian_governance_keep_priority_4"},
	}
	for _, tc := range cases {
		t.Run(tc.wantText, func(t *testing.T) {
			assert.Equal(t, tc.wantText, tc.priority.String())
		})
	}
	assert.Less(t, KeepPriorityCoreGovernanceTrie, KeepPriorityClaimedRootsAndNttGovernanceTries)
	assert.Less(t, KeepPriorityClaimedRootsAndNttGovernanceTries, KeepPriorityNttManagerTries)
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
		{name: "NTT governance node does not take a claimed-roots slot", maxReplayNodes: 1,
			responses:       []*apiv2.GetActiveContractsResponse{claimedRootsReplayNodeResponse(1), nttGovernanceReplayNodeResponse(2)},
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
func TestReadActiveCoreContractsKeepsTheClaimedRootsAndNttGovernanceNodesAgainstManyManagerNodes(t *testing.T) {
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

package cantonclient

import (
	"context"
	"errors"
	"fmt"
	"io"
	"slices"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

// scriptedCoreContractStream embeds grpc.ClientStream (nil) and returns responses in order, then io.EOF.
// With waitsForStreamEnd, it waits for the end of streamCtx after the responses, as a stream past its deadline does.
type scriptedCoreContractStream[Response any] struct {
	grpc.ClientStream
	responses         []*Response
	finalErr          error
	waitsForStreamEnd bool
	streamCtx         context.Context
}

func (stream *scriptedCoreContractStream[Response]) Recv() (*Response, error) {
	if len(stream.responses) == 0 {
		if stream.waitsForStreamEnd {
			<-stream.streamCtx.Done()
			return nil, status.FromContextError(stream.streamCtx.Err()).Err()
		}
		if stream.finalErr != nil {
			return nil, stream.finalErr
		}
		return nil, io.EOF
	}
	response := stream.responses[0]
	stream.responses = stream.responses[1:]
	return response, nil
}

// fakeActiveContractsService returns stream for the first request and singletonStream for later requests.
type fakeActiveContractsService struct {
	apiv2.StateServiceClient
	stream          *scriptedCoreContractStream[apiv2.GetActiveContractsResponse]
	singletonStream *scriptedCoreContractStream[apiv2.GetActiveContractsResponse]
	request         *apiv2.GetActiveContractsRequest
	requests        []*apiv2.GetActiveContractsRequest
}

func (service *fakeActiveContractsService) GetActiveContracts(ctx context.Context, request *apiv2.GetActiveContractsRequest, _ ...grpc.CallOption) (apiv2.StateService_GetActiveContractsClient, error) {
	service.requests = append(service.requests, request)
	if len(service.requests) > 1 {
		if service.singletonStream == nil {
			return nil, errors.New("fake state service: unexpected second GetActiveContracts")
		}
		service.singletonStream.streamCtx = ctx
		return service.singletonStream, nil
	}
	service.request = request
	service.stream.streamCtx = ctx
	return service.stream, nil
}

type fakeCoreUpdatesService struct {
	apiv2.UpdateServiceClient
	stream  apiv2.UpdateService_GetUpdatesClient
	request *apiv2.GetUpdatesRequest
}

func (service *fakeCoreUpdatesService) GetUpdates(_ context.Context, request *apiv2.GetUpdatesRequest, _ ...grpc.CallOption) (apiv2.UpdateService_GetUpdatesClient, error) {
	service.request = request
	return service.stream, nil
}

func activeContractResponse(event *apiv2.CreatedEvent) *apiv2.GetActiveContractsResponse {
	return &apiv2.GetActiveContractsResponse{ContractEntry: &apiv2.GetActiveContractsResponse_ActiveContract{
		ActiveContract: &apiv2.ActiveContract{CreatedEvent: event, SynchronizerId: testSynchronizerID},
	}}
}

func testCoreContractReaderWithSnapshot(t *testing.T, responses ...*apiv2.GetActiveContractsResponse) (*grpcCoreContractReader, *fakeActiveContractsService) {
	t.Helper()
	service := &fakeActiveContractsService{stream: &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{responses: responses}}
	return &grpcCoreContractReader{state: service, decoder: testCoreContractDecoder(t), maxFullReadEntryCount: maxReceivedEntriesPerFullRead}, service
}

// checkFiltersTheDisclosedCoreTemplates requires the guardianGovernance party filter with blobs for the four disclosed
// core templates; the integrator ReplayNode template is outside it.
func checkFiltersTheDisclosedCoreTemplates(t *testing.T, eventFormat *apiv2.EventFormat) {
	t.Helper()
	require.NotNil(t, eventFormat)
	assert.True(t, eventFormat.GetVerbose())
	assert.Nil(t, eventFormat.GetFiltersForAnyParty())
	require.Len(t, eventFormat.GetFiltersByParty(), 1)
	filters, found := eventFormat.GetFiltersByParty()[governanceParty]
	require.True(t, found)
	wantTemplates := []string{
		"#wormhole-core-bridge:Wormhole.Core.State:CoreState",
		"#wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry",
		"#wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry",
		"#wormhole-core-bridge:Wormhole.Core.Replay:GuardianGovernanceReplayNode",
	}
	gotTemplates := []string{}
	for _, cumulativeFilter := range filters.GetCumulative() {
		templateFilter := cumulativeFilter.GetTemplateFilter()
		require.NotNil(t, templateFilter)
		assert.True(t, templateFilter.GetIncludeCreatedEventBlob())
		identifier := templateFilter.GetTemplateId()
		gotTemplates = append(gotTemplates, identifier.GetPackageId()+":"+identifier.GetModuleName()+":"+identifier.GetEntityName())
	}
	assert.Equal(t, wantTemplates, gotTemplates)
	assert.NotContains(t, gotTemplates, "#wormhole-core-bridge:Wormhole.Core.Replay:ReplayNode")
}

func TestReadActiveCoreContractsReturnsEveryEntry(t *testing.T) {
	reader, service := testCoreContractReaderWithSnapshot(t,
		activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 10, testOtherContractIDHex, nil)),
	)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 10, replayNodeCountLimit(t, 2), testReadTimeouts(t))
	require.NoError(t, err)
	assert.False(t, snapshot.ReplayNodesTruncated())
	contracts := snapshot.Contracts()
	require.Len(t, contracts, 2)
	assert.Equal(t, CoreContractTemplateCoreState, contracts[0].TemplateID().Template())
	assert.Equal(t, testCoreContractIDHex, contracts[0].ContractID().String())
	assert.Equal(t, CoreContractTemplateGuardianGovernanceReplayNode, contracts[1].TemplateID().Template())
	assert.Equal(t, testOtherContractIDHex, contracts[1].ContractID().String())
	assert.Equal(t, len(testCreatedEventBlob), contracts[1].CreatedEventBlobByteCount())

	assert.Equal(t, int64(10), service.request.GetActiveAtOffset())
	assert.False(t, service.request.GetIncludeIncompleteReassignments())
	checkFiltersTheDisclosedCoreTemplates(t, service.request.GetEventFormat())
}

func TestReadActiveCoreContractsEmptySnapshot(t *testing.T) {
	reader, _ := testCoreContractReaderWithSnapshot(t)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 10, replayNodeCountLimit(t, 1), testReadTimeouts(t))
	require.NoError(t, err)
	assert.Empty(t, snapshot.Contracts())
	assert.False(t, snapshot.ReplayNodesTruncated())
}

func TestReadActiveCoreContractsReplayNodeLimit(t *testing.T) {
	snapshotResponses := []*apiv2.GetActiveContractsResponse{
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, testCoreContractIDHex, nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 2, testOtherContractIDHex, nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testThirdContractIDHex, nil)),
	}
	cases := []struct {
		name               string
		maxReplayNodes     int
		wantContractIDs    []string
		wantReplayTruncate bool
	}{
		{name: "limit above the replay node count", maxReplayNodes: 3, wantContractIDs: []string{testCoreContractIDHex, testOtherContractIDHex, testThirdContractIDHex}},
		{name: "limit equal to the replay node count", maxReplayNodes: 2, wantContractIDs: []string{testCoreContractIDHex, testOtherContractIDHex, testThirdContractIDHex}},
		{name: "limit one below the replay node count keeps the nodes within the limit", maxReplayNodes: 1, wantContractIDs: []string{testCoreContractIDHex, testThirdContractIDHex}, wantReplayTruncate: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, snapshotResponses...)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, tc.maxReplayNodes), testReadTimeouts(t))
			require.NoError(t, err)
			assert.Len(t, service.requests, 1)
			assert.Equal(t, tc.wantReplayTruncate, snapshot.ReplayNodesTruncated())
			contractIDs := []string{}
			for _, contract := range snapshot.Contracts() {
				contractIDs = append(contractIDs, contract.ContractID().String())
			}
			assert.Equal(t, tc.wantContractIDs, contractIDs)
		})
	}
}

// replayNodeCountLimit is a limit of count ReplayNodes with no byte bound below maxReplayNodeSnapshotChargedBytes.
func replayNodeCountLimit(t *testing.T, count int) ReplayNodeSnapshotLimit {
	t.Helper()
	limit, err := NewReplayNodeSnapshotLimit(count, maxReplayNodeSnapshotChargedBytes, 0)
	require.NoError(t, err)
	return limit
}

func TestNewReplayNodeSnapshotLimit(t *testing.T) {
	cases := []struct {
		name                 string
		maxReplayNodeCount   int
		maxChargedBytes      int64
		overheadBytesPerNode int64
		wantErr              string
	}{
		{name: "smallest", maxReplayNodeCount: 1, maxChargedBytes: 1, overheadBytesPerNode: 0},
		{name: "largest", maxReplayNodeCount: MaxActiveCoreContractsPerSnapshot, maxChargedBytes: maxReplayNodeSnapshotChargedBytes, overheadBytesPerNode: maxReplayNodeSnapshotOverheadBytesPerNode},
		{name: "zero count", maxReplayNodeCount: 0, maxChargedBytes: 1, wantErr: "count 0 is outside [1, 8388608]"},
		{name: "negative count", maxReplayNodeCount: -1, maxChargedBytes: 1, wantErr: "count -1 is outside [1, 8388608]"},
		{name: "count above the upper bound", maxReplayNodeCount: MaxActiveCoreContractsPerSnapshot + 1, maxChargedBytes: 1, wantErr: "is outside [1, 8388608]"},
		{name: "zero bytes", maxReplayNodeCount: 1, maxChargedBytes: 0, wantErr: "bytes 0 is outside"},
		{name: "bytes above the upper bound", maxReplayNodeCount: 1, maxChargedBytes: maxReplayNodeSnapshotChargedBytes + 1, wantErr: "is outside [1, 1099511627776]"},
		{name: "negative overhead", maxReplayNodeCount: 1, maxChargedBytes: 1, overheadBytesPerNode: -1, wantErr: "overhead bytes -1 is outside"},
		{name: "overhead above the upper bound", maxReplayNodeCount: 1, maxChargedBytes: 1, overheadBytesPerNode: maxReplayNodeSnapshotOverheadBytesPerNode + 1, wantErr: "is outside [0, 1048576]"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			limit, err := NewReplayNodeSnapshotLimit(tc.maxReplayNodeCount, tc.maxChargedBytes, tc.overheadBytesPerNode)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Equal(t, ReplayNodeSnapshotLimit{}, limit)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.maxReplayNodeCount, limit.MaxReplayNodeCount())
			assert.Equal(t, tc.maxChargedBytes, limit.MaxChargedBytes())
		})
	}
	_, err := newActiveCoreContractCollector(testCoreContractDecoder(t).guardianGovernance, ReplayNodeSnapshotLimit{}, maxReceivedEntriesPerFullRead)
	require.ErrorContains(t, err, "not from NewReplayNodeSnapshotLimit")
	_, err = newActiveCoreContractCollector(PartyID{}, replayNodeCountLimit(t, 1), maxReceivedEntriesPerFullRead)
	require.ErrorContains(t, err, "needs the guardianGovernance party")
}

func TestReadActiveCoreContractsReplayNodeByteLimit(t *testing.T) {
	snapshotResponses := []*apiv2.GetActiveContractsResponse{
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, testCoreContractIDHex, nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 2, testOtherContractIDHex, nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testThirdContractIDHex, nil)),
	}
	const overheadBytesPerNode = 100
	nodeChargedBytes := int64(len(testCreatedEventBlob)) + overheadBytesPerNode
	cases := []struct {
		name               string
		maxChargedBytes    int64
		wantContractIDs    []string
		wantReplayTruncate bool
	}{
		{name: "bytes of both nodes", maxChargedBytes: 2 * nodeChargedBytes, wantContractIDs: []string{testCoreContractIDHex, testOtherContractIDHex, testThirdContractIDHex}},
		{name: "one byte below both nodes keeps the first node", maxChargedBytes: 2*nodeChargedBytes - 1, wantContractIDs: []string{testCoreContractIDHex, testThirdContractIDHex}, wantReplayTruncate: true},
		{name: "one byte below one node keeps the singletons", maxChargedBytes: nodeChargedBytes - 1, wantContractIDs: []string{testThirdContractIDHex}, wantReplayTruncate: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, snapshotResponses...)
			limit, err := NewReplayNodeSnapshotLimit(MaxActiveCoreContractsPerSnapshot, tc.maxChargedBytes, overheadBytesPerNode)
			require.NoError(t, err)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, limit, testReadTimeouts(t))
			require.NoError(t, err)
			assert.Len(t, service.requests, 1)
			assert.Equal(t, tc.wantReplayTruncate, snapshot.ReplayNodesTruncated())
			contractIDs := []string{}
			for _, contract := range snapshot.Contracts() {
				contractIDs = append(contractIDs, contract.ContractID().String())
			}
			assert.Equal(t, tc.wantContractIDs, contractIDs)
		})
	}
}

func snapshotContractIDHex(serial int) string {
	return fmt.Sprintf("00%064x", serial)
}

func decodedSnapshotContract(t *testing.T, template CoreContractTemplate, serial int) CreatedCoreContract {
	t.Helper()
	contract, err := testCoreContractDecoder(t).decodeCreatedCoreContract(createdCoreEvent(template, 1, snapshotContractIDHex(serial), nil), testSynchronizerID)
	require.NoError(t, err)
	return contract
}

// checkFiltersTemplates requires the guardianGovernance party filter with blobs for exactly wantTemplates.
func checkFiltersTemplates(t *testing.T, eventFormat *apiv2.EventFormat, wantTemplates []string) {
	t.Helper()
	filters, found := eventFormat.GetFiltersByParty()[governanceParty]
	require.True(t, found)
	gotTemplates := []string{}
	for _, cumulativeFilter := range filters.GetCumulative() {
		templateFilter := cumulativeFilter.GetTemplateFilter()
		require.NotNil(t, templateFilter)
		assert.True(t, templateFilter.GetIncludeCreatedEventBlob())
		identifier := templateFilter.GetTemplateId()
		gotTemplates = append(gotTemplates, identifier.GetPackageId()+":"+identifier.GetModuleName()+":"+identifier.GetEntityName())
	}
	assert.Equal(t, wantTemplates, gotTemplates)
}

func testReadTimeouts(t *testing.T) ActiveCoreContractReadTimeouts {
	t.Helper()
	readTimeouts, err := NewActiveCoreContractReadTimeouts(time.Minute, time.Minute)
	require.NoError(t, err)
	return readTimeouts
}

func singletonSnapshotResponses() []*apiv2.GetActiveContractsResponse {
	return []*apiv2.GetActiveContractsResponse{
		activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 1, snapshotContractIDHex(100), nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateEmitterRegistry, 1, snapshotContractIDHex(101), nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateReplayRootRegistry, 1, snapshotContractIDHex(102), nil)),
	}
}

// nttManagerReplayNodeResponses are guardianGovernance nodes of an NTT manager trie: the permissionless growth that
// the entry ceiling bounds.
func nttManagerReplayNodeResponses(firstSerial int, count int) []*apiv2.GetActiveContractsResponse {
	responses := make([]*apiv2.GetActiveContractsResponse, 0, count)
	for serial := firstSerial; serial < firstSerial+count; serial++ {
		responses = append(responses, guardianGovernanceReplayNodeResponse(serial))
	}
	return responses
}

func TestReadActiveCoreContractsKeepsCollectedGovernanceNodesAtTheEntryCeiling(t *testing.T) {
	const maxFullReadEntryCount = 3
	singletonContractIDs := []string{snapshotContractIDHex(100), snapshotContractIDHex(101), snapshotContractIDHex(102)}
	cases := []struct {
		name                     string
		fullResponses            []*apiv2.GetActiveContractsResponse
		fullReadWaitsForDeadline bool
		maxFullReadEntryCount    int
		wantContractIDs          []string
		wantTruncation           ReplayNodeTruncation
		wantRequestCount         int
	}{
		{
			name: "governance and NTT nodes before the ceiling",
			fullResponses: append([]*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1), guardianGovernanceReplayNodeResponse(2)},
				nttManagerReplayNodeResponses(3, 50)...),
			maxFullReadEntryCount: maxFullReadEntryCount,
			wantContractIDs:       append(slices.Clone(singletonContractIDs), snapshotContractIDHex(1), snapshotContractIDHex(2), snapshotContractIDHex(3)),
			wantTruncation:        ReplayNodeTruncationEntryCeiling,
			wantRequestCount:      2,
		},
		{
			name: "core governance node only after the ceiling",
			fullResponses: append(nttManagerReplayNodeResponses(3, maxFullReadEntryCount),
				guardianGovernanceReplayNodeResponse(1), coreGovernanceReplayNodeResponse(2)),
			maxFullReadEntryCount: maxFullReadEntryCount,
			wantContractIDs:       append(slices.Clone(singletonContractIDs), snapshotContractIDHex(3), snapshotContractIDHex(4)),
			wantTruncation:        ReplayNodeTruncationEntryCeiling,
			wantRequestCount:      2,
		},
		{
			name:                     "full read deadline before the ceiling",
			fullResponses:            []*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1), guardianGovernanceReplayNodeResponse(3), guardianGovernanceReplayNodeResponse(2)},
			fullReadWaitsForDeadline: true,
			maxFullReadEntryCount:    maxReceivedEntriesPerFullRead,
			wantContractIDs:          append(slices.Clone(singletonContractIDs), snapshotContractIDHex(1), snapshotContractIDHex(3), snapshotContractIDHex(2)),
			wantTruncation:           ReplayNodeTruncationFullReadDeadline,
			wantRequestCount:         2,
		},
		{
			name: "below the ceiling",
			fullResponses: append([]*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1), guardianGovernanceReplayNodeResponse(3)},
				singletonSnapshotResponses()...),
			maxFullReadEntryCount: len(singletonContractIDs) + 2,
			wantContractIDs:       []string{snapshotContractIDHex(1), snapshotContractIDHex(3), snapshotContractIDHex(100), snapshotContractIDHex(101), snapshotContractIDHex(102)},
			wantTruncation:        ReplayNodeTruncationNone,
			wantRequestCount:      1,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.fullResponses...)
			reader.maxFullReadEntryCount = tc.maxFullReadEntryCount
			service.stream.waitsForStreamEnd = tc.fullReadWaitsForDeadline
			service.singletonStream = &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{responses: singletonSnapshotResponses()}
			readTimeouts, err := NewActiveCoreContractReadTimeouts(50*time.Millisecond, time.Minute)
			require.NoError(t, err)

			ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			defer cancel()
			snapshot, err := reader.ReadActiveCoreContracts(ctx, 7, replayNodeCountLimit(t, 2), readTimeouts)
			require.NoError(t, err)
			assert.Equal(t, tc.wantTruncation, snapshot.ReplayNodeTruncation())
			assert.Equal(t, tc.wantTruncation != ReplayNodeTruncationNone, snapshot.ReplayNodesTruncated())
			contractIDs := []string{}
			for _, contract := range snapshot.Contracts() {
				contractIDs = append(contractIDs, contract.ContractID().String())
			}
			assert.Equal(t, tc.wantContractIDs, contractIDs)

			require.Len(t, service.requests, tc.wantRequestCount)
			for _, request := range service.requests {
				assert.Equal(t, int64(7), request.GetActiveAtOffset())
			}
			checkFiltersTheDisclosedCoreTemplates(t, service.requests[0].GetEventFormat())
			if tc.wantRequestCount == 1 {
				return
			}
			if tc.wantTruncation == ReplayNodeTruncationEntryCeiling {
				receivedFullEntryCount := len(tc.fullResponses) - len(service.stream.responses)
				assert.Equal(t, tc.maxFullReadEntryCount+1, receivedFullEntryCount, "the full read stops at the first entry above the ceiling")
			}
			assert.Empty(t, service.singletonStream.responses)
			checkFiltersTemplates(t, service.requests[1].GetEventFormat(), []string{
				"#wormhole-core-bridge:Wormhole.Core.State:CoreState",
				"#wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry",
				"#wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry",
			})
		})
	}
}

func TestReadActiveCoreContractsFailsWithoutAFullReadEndOrASingletonReread(t *testing.T) {
	cases := []struct {
		name                      string
		fullResponses             []*apiv2.GetActiveContractsResponse
		fullReadWaitsForStreamEnd bool
		fullReadFinalErr          error
		maxFullReadEntryCount     int
		singletonWaitsForDeadline bool
		singletonFinalErr         error
		cancelParentAfter         time.Duration
		parentTimeout             time.Duration
		wantErr                   string
	}{
		{
			name:                      "singleton reread deadline after the entry ceiling",
			fullResponses:             nttManagerReplayNodeResponses(3, 3),
			maxFullReadEntryCount:     1,
			singletonWaitsForDeadline: true,
			wantErr:                   "singleton read: GetActiveContracts(5): rpc error: code = DeadlineExceeded",
		},
		{
			name:                      "singleton reread fails after the full read deadline",
			fullResponses:             []*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1)},
			fullReadWaitsForStreamEnd: true,
			maxFullReadEntryCount:     maxReceivedEntriesPerFullRead,
			singletonFinalErr:         errors.New("connection reset"),
			wantErr:                   "singleton read: GetActiveContracts(5): connection reset",
		},
		{
			name:                      "parent context ends during the full read",
			fullResponses:             []*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1)},
			fullReadWaitsForStreamEnd: true,
			maxFullReadEntryCount:     maxReceivedEntriesPerFullRead,
			cancelParentAfter:         10 * time.Millisecond,
			wantErr:                   "GetActiveContracts(5): rpc error: code = Canceled",
		},
		{
			name:                      "parent context deadline before the full read deadline",
			fullResponses:             []*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1)},
			fullReadWaitsForStreamEnd: true,
			maxFullReadEntryCount:     maxReceivedEntriesPerFullRead,
			parentTimeout:             10 * time.Millisecond,
			wantErr:                   "GetActiveContracts(5): rpc error: code = DeadlineExceeded",
		},
		{
			name:                  "full read stream error",
			fullResponses:         []*apiv2.GetActiveContractsResponse{coreGovernanceReplayNodeResponse(1)},
			fullReadFinalErr:      status.Error(codes.Unavailable, "participant down"),
			maxFullReadEntryCount: maxReceivedEntriesPerFullRead,
			wantErr:               "GetActiveContracts(5): rpc error: code = Unavailable desc = participant down",
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.fullResponses...)
			reader.maxFullReadEntryCount = tc.maxFullReadEntryCount
			service.stream.waitsForStreamEnd = tc.fullReadWaitsForStreamEnd
			service.stream.finalErr = tc.fullReadFinalErr
			service.singletonStream = &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{
				responses: singletonSnapshotResponses()[:1], waitsForStreamEnd: tc.singletonWaitsForDeadline, finalErr: tc.singletonFinalErr,
			}
			fullReadTimeout := 50 * time.Millisecond
			if tc.cancelParentAfter > 0 || tc.parentTimeout > 0 {
				fullReadTimeout = time.Minute
			}
			parentTimeout := 10 * time.Second
			if tc.parentTimeout > 0 {
				parentTimeout = tc.parentTimeout
			}
			readTimeouts, err := NewActiveCoreContractReadTimeouts(fullReadTimeout, 50*time.Millisecond)
			require.NoError(t, err)
			ctx, cancel := context.WithTimeout(context.Background(), parentTimeout)
			defer cancel()
			if tc.cancelParentAfter > 0 {
				time.AfterFunc(tc.cancelParentAfter, cancel)
			}

			snapshot, err := reader.ReadActiveCoreContracts(ctx, 5, replayNodeCountLimit(t, 1), readTimeouts)
			require.ErrorContains(t, err, tc.wantErr)
			assert.Equal(t, ActiveCoreContracts{}, snapshot)
		})
	}
}

func TestNewActiveCoreContractReadTimeouts(t *testing.T) {
	cases := []struct {
		name            string
		fullRead        time.Duration
		singletonReread time.Duration
		wantErr         string
	}{
		{name: "smallest", fullRead: time.Nanosecond, singletonReread: time.Nanosecond},
		{name: "largest", fullRead: time.Hour, singletonReread: time.Hour},
		{name: "zero full read", fullRead: 0, singletonReread: time.Minute, wantErr: "full read timeout 0s is outside (0, 1h0m0s]"},
		{name: "full read above the largest", fullRead: time.Hour + 1, singletonReread: time.Minute, wantErr: "full read timeout 1h0m0.000000001s is outside"},
		{name: "zero singleton reread", fullRead: time.Minute, singletonReread: 0, wantErr: "singleton reread timeout 0s is outside (0, 1h0m0s]"},
		{name: "singleton reread above the largest", fullRead: time.Minute, singletonReread: time.Hour + 1, wantErr: "singleton reread timeout 1h0m0.000000001s is outside"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			readTimeouts, err := NewActiveCoreContractReadTimeouts(tc.fullRead, tc.singletonReread)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Equal(t, ActiveCoreContractReadTimeouts{}, readTimeouts)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.fullRead, readTimeouts.fullRead)
			assert.Equal(t, tc.singletonReread, readTimeouts.singletonReread)
		})
	}
}

func TestReadActiveCoreContractsRejectsUnconstructedReadTimeouts(t *testing.T) {
	reader, service := testCoreContractReaderWithSnapshot(t, singletonSnapshotResponses()...)
	_, err := reader.ReadActiveCoreContracts(context.Background(), 5, replayNodeCountLimit(t, 1), ActiveCoreContractReadTimeouts{})
	require.ErrorContains(t, err, "read timeouts {fullRead:0 singletonReread:0} are not from NewActiveCoreContractReadTimeouts")
	assert.Empty(t, service.requests)
}

func decodedSnapshotContractFromEvent(t *testing.T, response *apiv2.GetActiveContractsResponse) CreatedCoreContract {
	t.Helper()
	contract, err := testCoreContractDecoder(t).decodeCreatedCoreContract(response.GetActiveContract().GetCreatedEvent(), testSynchronizerID)
	require.NoError(t, err)
	return contract
}

func decodedSingletonSnapshot(t *testing.T) ActiveCoreContracts {
	t.Helper()
	singletonCollector := newSingletonContractCollector(testCoreContractDecoder(t).guardianGovernance)
	for _, response := range singletonSnapshotResponses() {
		require.NoError(t, singletonCollector.keepActiveContract(decodedSnapshotContractFromEvent(t, response)))
	}
	return singletonCollector.collectedActiveCoreContracts()
}

func TestJoinTruncatedSnapshot(t *testing.T) {
	guardianGovernance := testCoreContractDecoder(t).guardianGovernance
	nttNode := decodedSnapshotContractFromEvent(t, guardianGovernanceReplayNodeResponse(1))
	secondNttNode := decodedSnapshotContractFromEvent(t, guardianGovernanceReplayNodeResponse(2))
	governanceNode := decodedSnapshotContractFromEvent(t, coreGovernanceReplayNodeResponse(3))
	nodeOfAnotherGuardianGovernance := decodedSnapshotContractFromEvent(t, guardianGovernanceReplayNodeResponse(4))
	otherGuardianGovernance, err := ParsePartyID(testConsumerPartyID)
	require.NoError(t, err)
	nodeOfAnotherGuardianGovernance.guardianGovernance = otherGuardianGovernance
	coreState := decodedSnapshotContractFromEvent(t, singletonSnapshotResponses()[0])
	nodeWithCoreStateID := decodedSnapshotContractFromEvent(t, guardianGovernanceReplayNodeResponse(100))
	tooManyGovernanceNodes := make([]CreatedCoreContract, 0, MaxCoreGovernanceReplayNodesPerSnapshot+1)
	for serial := range MaxCoreGovernanceReplayNodesPerSnapshot + 1 {
		tooManyGovernanceNodes = append(tooManyGovernanceNodes, decodedSnapshotContractFromEvent(t, coreGovernanceReplayNodeResponse(1000+serial)))
	}
	byteLimit, err := NewReplayNodeSnapshotLimit(2, int64(nttNode.CreatedEventBlobByteCount())+1, 1)
	require.NoError(t, err)
	singletonSnapshotWithReplayNode := ActiveCoreContracts{contracts: append(decodedSingletonSnapshot(t).Contracts(), nttNode), replayNodeTruncation: ReplayNodeTruncationReplayNodeLimit}
	cases := []struct {
		name              string
		replayNodeLimit   ReplayNodeSnapshotLimit
		replayNodes       []CreatedCoreContract
		singletonSnapshot ActiveCoreContracts
		truncation        ReplayNodeTruncation
		wantContractIDs   []string
		wantErr           string
	}{
		{
			name: "entry ceiling", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: []CreatedCoreContract{nttNode, governanceNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling,
			wantContractIDs: []string{snapshotContractIDHex(100), snapshotContractIDHex(101), snapshotContractIDHex(102), snapshotContractIDHex(1), snapshotContractIDHex(3)},
		},
		{
			name: "full read deadline without replay nodes", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: nil,
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationFullReadDeadline,
			wantContractIDs: []string{snapshotContractIDHex(100), snapshotContractIDHex(101), snapshotContractIDHex(102)},
		},
		{
			name: "replay node of another guardianGovernance", replayNodeLimit: replayNodeCountLimit(t, 2), replayNodes: []CreatedCoreContract{nttNode, nodeOfAnotherGuardianGovernance},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "is not a GuardianGovernanceReplayNode of",
		},
		{
			name: "singleton among the replay nodes", replayNodeLimit: replayNodeCountLimit(t, 2), replayNodes: []CreatedCoreContract{coreState},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "is not a GuardianGovernanceReplayNode of",
		},
		{
			name: "replay nodes above the count limit", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: []CreatedCoreContract{nttNode, secondNttNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "2 replay nodes exceed the limit of 1",
		},
		{
			name: "replay nodes above the byte limit", replayNodeLimit: byteLimit, replayNodes: []CreatedCoreContract{nttNode, secondNttNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "replay node bytes exceed the limit of",
		},
		{
			name: "core governance nodes above their bound", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: tooManyGovernanceNodes,
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "4097 core governance replay nodes exceed 4096",
		},
		{
			name: "repeated contract id across the reads", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: []CreatedCoreContract{nodeWithCoreStateID},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "repeats contract id " + snapshotContractIDHex(100),
		},
		{
			name: "repeated replay node", replayNodeLimit: replayNodeCountLimit(t, 2), replayNodes: []CreatedCoreContract{nttNode, nttNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationEntryCeiling, wantErr: "repeats contract id " + snapshotContractIDHex(1),
		},
		{
			name: "replay node in the singleton snapshot", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: nil,
			singletonSnapshot: singletonSnapshotWithReplayNode, truncation: ReplayNodeTruncationEntryCeiling, wantErr: "singleton snapshot holds replay node",
		},
		{
			name: "no truncation", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: []CreatedCoreContract{nttNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationNone, wantErr: "truncation none does not end the full read early",
		},
		{
			name: "replay node limit truncation", replayNodeLimit: replayNodeCountLimit(t, 1), replayNodes: []CreatedCoreContract{nttNode},
			singletonSnapshot: decodedSingletonSnapshot(t), truncation: ReplayNodeTruncationReplayNodeLimit, wantErr: "truncation replay_node_limit does not end the full read early",
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			snapshot, err := joinTruncatedSnapshot(guardianGovernance, tc.replayNodeLimit, tc.replayNodes, tc.singletonSnapshot, tc.truncation, false)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Equal(t, ActiveCoreContracts{}, snapshot)
				return
			}
			require.NoError(t, err)
			assert.True(t, snapshot.ReplayNodesTruncated())
			assert.Equal(t, tc.truncation, snapshot.ReplayNodeTruncation())
			contractIDs := []string{}
			for _, contract := range snapshot.Contracts() {
				contractIDs = append(contractIDs, contract.ContractID().String())
			}
			assert.Equal(t, tc.wantContractIDs, contractIDs)
		})
	}
}

func TestReplayNodeTruncation(t *testing.T) {
	cases := []struct {
		truncation          ReplayNodeTruncation
		wantText            string
		wantEndsTheFullRead bool
	}{
		{truncation: ReplayNodeTruncationNone, wantText: "none"},
		{truncation: ReplayNodeTruncationReplayNodeLimit, wantText: "replay_node_limit"},
		{truncation: ReplayNodeTruncationEntryCeiling, wantText: "entry_ceiling", wantEndsTheFullRead: true},
		{truncation: ReplayNodeTruncationFullReadDeadline, wantText: "full_read_deadline", wantEndsTheFullRead: true},
		{truncation: ReplayNodeTruncation(9), wantText: "unknown_replay_node_truncation_9"},
	}
	for _, tc := range cases {
		t.Run(tc.wantText, func(t *testing.T) {
			assert.Equal(t, tc.wantText, tc.truncation.String())
			assert.Equal(t, tc.wantEndsTheFullRead, tc.truncation.EndsTheFullReadEarly())
		})
	}
}

func TestReadActiveCoreContractsSingletonReadRejects(t *testing.T) {
	overLimit := []*apiv2.GetActiveContractsResponse{
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, snapshotContractIDHex(1), nil)),
		activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, snapshotContractIDHex(2), nil)),
	}
	fourCoreStates := []*apiv2.GetActiveContractsResponse{}
	for serial := 10; serial < 14; serial++ {
		fourCoreStates = append(fourCoreStates, activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 1, snapshotContractIDHex(serial), nil)))
	}
	cases := []struct {
		name               string
		singletonResponses []*apiv2.GetActiveContractsResponse
		singletonFinalErr  error
		wantErr            string
	}{
		{name: "replay node in the singleton read", singletonResponses: overLimit[:1], wantErr: "singleton read returned replay node"},
		{name: "four instances of one singleton", singletonResponses: fourCoreStates, wantErr: "more than 3 active"},
		{name: "stream error", singletonFinalErr: errors.New("connection reset"), wantErr: "singleton read: GetActiveContracts(5): connection reset"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, overLimit...)
			reader.maxFullReadEntryCount = 1
			service.singletonStream = &scriptedCoreContractStream[apiv2.GetActiveContractsResponse]{responses: tc.singletonResponses, finalErr: tc.singletonFinalErr}
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 5, replayNodeCountLimit(t, 1), testReadTimeouts(t))
			require.ErrorContains(t, err, tc.wantErr)
			assert.Equal(t, ActiveCoreContracts{}, snapshot)
		})
	}
}

func TestActiveCoreContractCollectorEntryBound(t *testing.T) {
	guardianGovernance := testCoreContractDecoder(t).guardianGovernance
	collector, err := newActiveCoreContractCollector(guardianGovernance, replayNodeCountLimit(t, 4), 14)
	require.NoError(t, err)
	require.Equal(t, 14, collector.maxReceivedEntryCount())
	for entryIndex := 0; entryIndex < collector.maxReceivedEntryCount(); entryIndex++ {
		entryCeilingReached, admitErr := collector.admitReceivedEntry()
		require.NoError(t, admitErr)
		require.False(t, entryCeilingReached)
	}
	entryCeilingReached, err := collector.admitReceivedEntry()
	require.NoError(t, err)
	require.True(t, entryCeilingReached)

	singletonCollector := newSingletonContractCollector(guardianGovernance)
	require.Equal(t, 9, singletonCollector.maxReceivedEntryCount())
	for entryIndex := 0; entryIndex < singletonCollector.maxReceivedEntryCount(); entryIndex++ {
		_, singletonAdmitErr := singletonCollector.admitReceivedEntry()
		require.NoError(t, singletonAdmitErr)
	}
	_, err = singletonCollector.admitReceivedEntry()
	require.ErrorContains(t, err, "more than 9 entries")

	cases := []struct {
		name                  string
		maxFullReadEntryCount int
		wantErr               string
	}{
		{name: "largest", maxFullReadEntryCount: maxReceivedEntriesPerFullRead},
		{name: "smallest", maxFullReadEntryCount: 1},
		{name: "zero", maxFullReadEntryCount: 0, wantErr: "full read entry count 0 is outside"},
		{name: "above the largest", maxFullReadEntryCount: maxReceivedEntriesPerFullRead + 1, wantErr: "is outside [1, 33554432]"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			_, err := newActiveCoreContractCollector(guardianGovernance, replayNodeCountLimit(t, 1), tc.maxFullReadEntryCount)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				return
			}
			require.NoError(t, err)
		})
	}
}

func TestCollectActiveCoreContracts(t *testing.T) {
	cases := []struct {
		name               string
		templates          []CoreContractTemplate
		maxReplayNodes     int
		wantTemplates      []CoreContractTemplate
		wantReplayTruncate bool
		wantErr            string
	}{
		{
			name:           "singletons after the truncation are kept",
			templates:      []CoreContractTemplate{CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateEmitterRegistry, CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateCoreState},
			maxReplayNodes: 2, wantTemplates: []CoreContractTemplate{CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateEmitterRegistry, CoreContractTemplateCoreState}, wantReplayTruncate: true,
		},
		{
			name:           "three instances of one singleton",
			templates:      []CoreContractTemplate{CoreContractTemplateCoreState, CoreContractTemplateCoreState, CoreContractTemplateCoreState},
			maxReplayNodes: 1, wantTemplates: []CoreContractTemplate{CoreContractTemplateCoreState, CoreContractTemplateCoreState, CoreContractTemplateCoreState},
		},
		{
			name:           "four instances of one singleton",
			templates:      []CoreContractTemplate{CoreContractTemplateCoreState, CoreContractTemplateCoreState, CoreContractTemplateCoreState, CoreContractTemplateCoreState},
			maxReplayNodes: 1, wantErr: "more than 3 active Wormhole.Core.State:CoreState",
		},
		{
			name:           "four singleton instances after the truncation",
			templates:      []CoreContractTemplate{CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateGuardianGovernanceReplayNode, CoreContractTemplateReplayRootRegistry, CoreContractTemplateReplayRootRegistry, CoreContractTemplateReplayRootRegistry, CoreContractTemplateReplayRootRegistry},
			maxReplayNodes: 1, wantErr: "more than 3 active Wormhole.Core.State:ReplayRootRegistry",
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			contracts := make([]CreatedCoreContract, 0, len(tc.templates))
			for serial, template := range tc.templates {
				contracts = append(contracts, decodedSnapshotContract(t, template, serial+1))
			}
			snapshot, err := CollectActiveCoreContractsForTest(contracts, testCoreContractDecoder(t).guardianGovernance, replayNodeCountLimit(t, tc.maxReplayNodes))
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Equal(t, ActiveCoreContracts{}, snapshot)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.wantReplayTruncate, snapshot.ReplayNodesTruncated())
			gotTemplates := []CoreContractTemplate{}
			for _, contract := range snapshot.Contracts() {
				gotTemplates = append(gotTemplates, contract.TemplateID().Template())
			}
			assert.Equal(t, tc.wantTemplates, gotTemplates)
		})
	}
}

func TestCollectActiveCoreContractsRejectsARepeatedKeptContractID(t *testing.T) {
	coreState := decodedSnapshotContract(t, CoreContractTemplateCoreState, 1)
	_, err := CollectActiveCoreContractsForTest([]CreatedCoreContract{coreState, coreState}, testCoreContractDecoder(t).guardianGovernance, replayNodeCountLimit(t, 1))
	require.ErrorContains(t, err, "repeats contract id")
}

func TestReadActiveCoreContractsRejects(t *testing.T) {
	incompleteUnassigned := &apiv2.GetActiveContractsResponse{ContractEntry: &apiv2.GetActiveContractsResponse_IncompleteUnassigned{
		IncompleteUnassigned: &apiv2.IncompleteUnassigned{CreatedEvent: createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil)},
	}}
	unapproved := createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil)
	unapproved.TemplateId = coreTemplateIdentifier(testUnapprovedPackageID, CoreContractTemplateCoreState)
	cases := []struct {
		name           string
		activeAtOffset int64
		responses      []*apiv2.GetActiveContractsResponse
		finalErr       error
		wantErr        string
	}{
		{name: "negative offset", activeAtOffset: -1, wantErr: "negative offset"},
		{name: "empty entry", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{{}}, wantErr: "is not an active contract"},
		{name: "incomplete reassignment", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{incompleteUnassigned}, wantErr: "is not an active contract"},
		{name: "created after the snapshot offset", activeAtOffset: 2, responses: []*apiv2.GetActiveContractsResponse{activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil))}, wantErr: "outside [1, 2]"},
		{name: "created at offset zero", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 0, testCoreContractIDHex, nil))}, wantErr: "outside [1, 5]"},
		{name: "unapproved package id", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{activeContractResponse(unapproved)}, wantErr: "not in the approved list"},
		{name: "contract active on two synchronizers", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{
			activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil)),
			activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil)),
		}, wantErr: "repeats contract id"},
		{name: "stream error after an entry", activeAtOffset: 5, responses: []*apiv2.GetActiveContractsResponse{activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 3, testCoreContractIDHex, nil))}, finalErr: errors.New("connection reset"), wantErr: "connection reset"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.responses...)
			service.stream.finalErr = tc.finalErr
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), tc.activeAtOffset, replayNodeCountLimit(t, 10), testReadTimeouts(t))
			require.ErrorContains(t, err, tc.wantErr)
			assert.Equal(t, ActiveCoreContracts{}, snapshot)
		})
	}
}

func coreTransaction(offset int64, events ...*apiv2.Event) *apiv2.GetUpdatesResponse {
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_Transaction{Transaction: &apiv2.Transaction{
		Offset:         offset,
		SynchronizerId: testSynchronizerID,
		Events:         events,
	}}}
}

func coreReassignment(offset int64, events ...*apiv2.ReassignmentEvent) *apiv2.GetUpdatesResponse {
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_Reassignment{Reassignment: &apiv2.Reassignment{
		Offset:         offset,
		SynchronizerId: testSynchronizerID,
		Events:         events,
	}}}
}

func createdLedgerEvent(event *apiv2.CreatedEvent) *apiv2.Event {
	return &apiv2.Event{Event: &apiv2.Event_Created{Created: event}}
}

func archivedLedgerEvent(event *apiv2.ArchivedEvent) *apiv2.Event {
	return &apiv2.Event{Event: &apiv2.Event_Archived{Archived: event}}
}

func offsetCheckpointResponse(offset int64) *apiv2.GetUpdatesResponse {
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_OffsetCheckpoint{OffsetCheckpoint: &apiv2.OffsetCheckpoint{Offset: offset}}}
}

// subscribeAndCollectCoreUpdates runs the stream to its end and returns the delivered advances, the request and the terminal error.
func subscribeAndCollectCoreUpdates(t *testing.T, beginExclusive int64, responses ...*apiv2.GetUpdatesResponse) ([]CoreContractLedgerAdvance, *apiv2.GetUpdatesRequest, error) {
	t.Helper()
	service := &fakeCoreUpdatesService{stream: &scriptedCoreContractStream[apiv2.GetUpdatesResponse]{responses: responses}}
	reader := &grpcCoreContractReader{update: service, decoder: testCoreContractDecoder(t)}
	out := make(chan CoreContractLedgerAdvance, 4)
	subscription, err := reader.SubscribeCoreContractUpdates(context.Background(), beginExclusive, out)
	require.NoError(t, err)
	defer subscription.Unsubscribe()
	updates := []CoreContractLedgerAdvance{}
	deadline := time.After(2 * time.Second)
	for {
		select {
		case update := <-out:
			updates = append(updates, update)
		case streamErr := <-subscription.Err():
			for drained := false; !drained; {
				select {
				case update := <-out:
					updates = append(updates, update)
				default:
					drained = true
				}
			}
			return updates, service.request, streamErr
		case <-deadline:
			t.Fatal("stream did not end")
		}
	}
}

func TestSubscribeCoreContractUpdatesDeliversOneAdvancePerTransaction(t *testing.T) {
	advances, request, streamErr := subscribeAndCollectCoreUpdates(t, 4,
		coreTransaction(5,
			createdLedgerEvent(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 5, testCoreContractIDHex, nil)),
		),
		offsetCheckpointResponse(6),
		coreTransaction(8,
			archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 8, testCoreContractIDHex)),
			createdLedgerEvent(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 8, testOtherContractIDHex, map[string]*apiv2.Value{"prefix": digestNibblePrefixValue(pinnedPackageID, "a70")})),
		),
		offsetCheckpointResponse(8),
		offsetCheckpointResponse(11),
	)
	require.ErrorContains(t, streamErr, "GetUpdates stream ended")
	require.ErrorIs(t, streamErr, io.EOF)
	require.NotErrorIs(t, streamErr, ErrCoreContractStreamDecode)

	assert.Equal(t, int64(4), request.GetBeginExclusive())
	assert.Nil(t, request.EndInclusive)
	transactionFormat := request.GetUpdateFormat().GetIncludeTransactions()
	assert.Equal(t, apiv2.TransactionShape_TRANSACTION_SHAPE_ACS_DELTA, transactionFormat.GetTransactionShape())
	checkFiltersTheDisclosedCoreTemplates(t, transactionFormat.GetEventFormat())
	checkFiltersTheDisclosedCoreTemplates(t, request.GetUpdateFormat().GetIncludeReassignments())

	require.Len(t, advances, 4)
	assert.Equal(t, []int64{5, 6, 8, 11}, []int64{advances[0].Offset(), advances[1].Offset(), advances[2].Offset(), advances[3].Offset()})
	assert.Equal(t, []bool{false, true, false, true}, []bool{advances[0].IsOffsetCheckpoint(), advances[1].IsOffsetCheckpoint(), advances[2].IsOffsetCheckpoint(), advances[3].IsOffsetCheckpoint()})
	assert.Empty(t, advances[1].Updates())
	assert.Empty(t, advances[3].Updates())

	firstUpdates := advances[0].Updates()
	require.Len(t, firstUpdates, 1)
	created, isCreated := firstUpdates[0].Created()
	require.True(t, isCreated)
	assert.Equal(t, int64(5), firstUpdates[0].Offset())
	assert.Equal(t, CoreContractUpdateKindCreated, firstUpdates[0].Kind())
	assert.Equal(t, testCoreContractIDHex, created.ContractID().String())
	_, isArchived := firstUpdates[0].Archived()
	assert.False(t, isArchived)

	splitUpdates := advances[2].Updates()
	require.Len(t, splitUpdates, 2)
	assert.Equal(t, []int64{8, 8}, []int64{splitUpdates[0].Offset(), splitUpdates[1].Offset()})
	archived, isArchived := splitUpdates[0].Archived()
	require.True(t, isArchived)
	assert.Equal(t, CoreContractUpdateKindArchived, splitUpdates[0].Kind())
	assert.Equal(t, testCoreContractIDHex, archived.ContractID().String())
	assert.Equal(t, CoreContractTemplateGuardianGovernanceReplayNode, archived.TemplateID().Template())
	_, isCreated = splitUpdates[0].Created()
	assert.False(t, isCreated)

	created, isCreated = splitUpdates[1].Created()
	require.True(t, isCreated)
	replayNodeKey, isReplayNode := created.GuardianGovernanceReplayNodeKey()
	require.True(t, isReplayNode)
	assert.Equal(t, "a70", replayNodeKey.Prefix().String())
	assert.Equal(t, testSynchronizerID, created.SynchronizerID().String())
}

func TestCoreContractLedgerAdvanceUpdatesIsACopy(t *testing.T) {
	advances, _, _ := subscribeAndCollectCoreUpdates(t, 4,
		coreTransaction(5, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 5, testCoreContractIDHex, nil))),
	)
	require.Len(t, advances, 1)
	updates := advances[0].Updates()
	updates[0] = CoreContractUpdate{}
	require.Equal(t, CoreContractUpdateKindCreated, advances[0].Updates()[0].Kind())
}

func TestSubscribeCoreContractUpdatesOffsetCheckpointOrder(t *testing.T) {
	cases := []struct {
		name             string
		beginExclusive   int64
		responses        []*apiv2.GetUpdatesResponse
		expectedOffsets  []int64
		expectedErrorMsg string
	}{
		{name: "checkpoint after the begin offset", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{offsetCheckpointResponse(5)}, expectedOffsets: []int64{5}},
		{name: "checkpoint at the begin offset is skipped", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{offsetCheckpointResponse(4), offsetCheckpointResponse(7)}, expectedOffsets: []int64{7}},
		{name: "repeated checkpoint is skipped", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{offsetCheckpointResponse(7), offsetCheckpointResponse(7)}, expectedOffsets: []int64{7}},
		{name: "checkpoint below the begin offset", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{offsetCheckpointResponse(3)}, expectedErrorMsg: "offset checkpoint 3 is below offset 4"},
		{name: "checkpoint below the previous transaction", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{
			coreTransaction(9, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 9, testCoreContractIDHex, nil))),
			offsetCheckpointResponse(8),
		}, expectedOffsets: []int64{9}, expectedErrorMsg: "offset checkpoint 8 is below offset 9"},
		{name: "transaction at the previous checkpoint", beginExclusive: 4, responses: []*apiv2.GetUpdatesResponse{
			offsetCheckpointResponse(9),
			coreTransaction(9, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 9, testCoreContractIDHex, nil))),
		}, expectedOffsets: []int64{9}, expectedErrorMsg: "does not follow offset 9"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			advances, _, streamErr := subscribeAndCollectCoreUpdates(t, tc.beginExclusive, tc.responses...)
			offsets := []int64{}
			for _, advance := range advances {
				offsets = append(offsets, advance.Offset())
			}
			if len(tc.expectedOffsets) == 0 {
				assert.Empty(t, offsets)
			} else {
				assert.Equal(t, tc.expectedOffsets, offsets)
			}
			if tc.expectedErrorMsg == "" {
				require.ErrorIs(t, streamErr, io.EOF)
				return
			}
			require.ErrorContains(t, streamErr, tc.expectedErrorMsg)
		})
	}
}

func TestIsPrunedOffsetError(t *testing.T) {
	cases := []struct {
		name     string
		err      error
		isPruned bool
	}{
		{name: "pruned data accessed", err: status.Error(codes.FailedPrecondition, "PARTICIPANT_PRUNED_DATA_ACCESSED(9,0): Command completions request from 3 is beyond pruned offset 10"), isPruned: true},
		{name: "wrapped pruned data accessed", err: fmt.Errorf("GetUpdates stream ended: %w", status.Error(codes.FailedPrecondition, "PARTICIPANT_PRUNED_DATA_ACCESSED(9,0): pruned")), isPruned: true},
		{name: "other failed precondition", err: status.Error(codes.FailedPrecondition, "OFFSET_OUT_OF_RANGE"), isPruned: false},
		{name: "pruned id under another code", err: status.Error(codes.Unavailable, "PARTICIPANT_PRUNED_DATA_ACCESSED"), isPruned: false},
		{name: "unavailable", err: status.Error(codes.Unavailable, "connection refused"), isPruned: false},
		{name: "plain error", err: errors.New("PARTICIPANT_PRUNED_DATA_ACCESSED"), isPruned: false},
		{name: "nil", err: nil, isPruned: false},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			assert.Equal(t, tc.isPruned, IsPrunedOffsetError(tc.err))
		})
	}
}

func TestSubscribeCoreContractUpdatesRejects(t *testing.T) {
	unapprovedArchive := archivedCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 6, testCoreContractIDHex)
	unapprovedArchive.TemplateId = coreTemplateIdentifier(testUnapprovedPackageID, CoreContractTemplateGuardianGovernanceReplayNode)
	unknownCreate := createdCoreEvent(CoreContractTemplateCoreState, 6, testCoreContractIDHex, nil)
	unknownCreate.TemplateId = &apiv2.Identifier{PackageId: pinnedPackageID, ModuleName: coreStateModuleName, EntityName: "Emitter"}
	validFirst := coreTransaction(5, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 5, testCoreContractIDHex, nil)))
	cases := []struct {
		name    string
		second  *apiv2.GetUpdatesResponse
		wantErr string
	}{
		{name: "offset equal to the previous one", second: coreTransaction(5, archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateCoreState, 5, testCoreContractIDHex))), wantErr: "does not follow offset 5"},
		{name: "offset below the previous one", second: coreTransaction(4, archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateCoreState, 4, testCoreContractIDHex))), wantErr: "does not follow offset 5"},
		{name: "transaction without events", second: coreTransaction(6), wantErr: "has no events"},
		{name: "event offset other than the transaction", second: coreTransaction(6, archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateCoreState, 7, testCoreContractIDHex))), wantErr: "event 0 has offset 7"},
		{name: "exercised event", second: coreTransaction(6, &apiv2.Event{Event: &apiv2.Event_Exercised{Exercised: &apiv2.ExercisedEvent{Offset: 6}}}), wantErr: "expected a created or archived event"},
		{name: "empty event", second: coreTransaction(6, &apiv2.Event{}), wantErr: "expected a created or archived event"},
		{name: "archive of an unapproved package id", second: coreTransaction(6, archivedLedgerEvent(unapprovedArchive)), wantErr: "not in the approved list"},
		{name: "create of an unknown template", second: coreTransaction(6, createdLedgerEvent(unknownCreate)), wantErr: "not a disclosed core template"},
		{name: "create of an integrator ReplayNode", second: coreTransaction(6, createdLedgerEvent(integratorReplayNodeEvent(6, 1))), wantErr: "ReplayNode is not a disclosed core template"},
		{name: "unassignment of a core contract", second: coreReassignment(6, &apiv2.ReassignmentEvent{Event: &apiv2.ReassignmentEvent_Unassigned{Unassigned: &apiv2.UnassignedEvent{
			Offset: 6, ContractId: testCoreContractIDHex, TemplateId: coreTemplateIdentifier(pinnedPackageID, CoreContractTemplateGuardianGovernanceReplayNode), PackageName: CorePackageName,
			Source: testSynchronizerID, Target: "other-synchronizer::" + testLocalNetFingerprint,
		}}}), wantErr: "unexpected update"},
		{name: "assignment of a core contract", second: coreReassignment(6, &apiv2.ReassignmentEvent{Event: &apiv2.ReassignmentEvent_Assigned{Assigned: &apiv2.AssignedEvent{
			Source: "other-synchronizer::" + testLocalNetFingerprint, Target: testSynchronizerID,
			CreatedEvent: createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 6, testCoreContractIDHex, nil),
		}}}), wantErr: "unexpected update"},
		{name: "empty update", second: &apiv2.GetUpdatesResponse{}, wantErr: "unexpected update"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			advances, _, streamErr := subscribeAndCollectCoreUpdates(t, 4, validFirst, tc.second)
			require.ErrorContains(t, streamErr, tc.wantErr)
			require.ErrorIs(t, streamErr, ErrCoreContractStreamDecode)
			require.Len(t, advances, 1)
			assert.Equal(t, int64(5), advances[0].Offset())
		})
	}
}

func TestSubscribeCoreContractUpdatesRejectsFirstTransactionAtBegin(t *testing.T) {
	updates, _, streamErr := subscribeAndCollectCoreUpdates(t, 5,
		coreTransaction(5, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 5, testCoreContractIDHex, nil))),
	)
	require.ErrorContains(t, streamErr, "does not follow offset 5")
	assert.Empty(t, updates)
}

func TestSubscribeCoreContractUpdatesRejectsNegativeBegin(t *testing.T) {
	reader := &grpcCoreContractReader{update: &fakeCoreUpdatesService{}, decoder: testCoreContractDecoder(t)}
	_, err := reader.SubscribeCoreContractUpdates(context.Background(), -1, make(chan CoreContractLedgerAdvance, 1))
	require.ErrorContains(t, err, "negative begin offset")
}

func TestSubscribeCoreContractUpdatesCancellationIsSilent(t *testing.T) {
	release := make(chan struct{})
	stream := &fakeStream{recv: func() (*apiv2.GetUpdatesResponse, error) {
		<-release
		return nil, context.Canceled
	}}
	reader := &grpcCoreContractReader{update: &fakeCoreUpdatesService{stream: stream}, decoder: testCoreContractDecoder(t)}
	ctx, cancel := context.WithCancel(context.Background())
	subscription, err := reader.SubscribeCoreContractUpdates(ctx, 0, make(chan CoreContractLedgerAdvance, 1))
	require.NoError(t, err)
	cancel()
	close(release)
	select {
	case <-subscription.Done():
		select {
		case streamErr := <-subscription.Err():
			t.Fatalf("cancellation must not fail the subscription: %v", streamErr)
		default:
		}
	case <-time.After(2 * time.Second):
		t.Fatal("subscription did not finish on cancellation")
	}
}

// A full channel blocks delivery until cancellation ends the subscription.
func TestSubscribeCoreContractUpdatesStopsOnCancellationWhileBlocked(t *testing.T) {
	service := &fakeCoreUpdatesService{stream: &scriptedCoreContractStream[apiv2.GetUpdatesResponse]{responses: []*apiv2.GetUpdatesResponse{
		coreTransaction(5,
			createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 5, testCoreContractIDHex, nil)),
			archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateEmitterRegistry, 5, testOtherContractIDHex)),
		),
		coreTransaction(6, createdLedgerEvent(createdCoreEvent(CoreContractTemplateCoreState, 6, testThirdContractIDHex, nil))),
	}}}
	reader := &grpcCoreContractReader{update: service, decoder: testCoreContractDecoder(t)}
	out := make(chan CoreContractLedgerAdvance, 1)
	subscription, err := reader.SubscribeCoreContractUpdates(context.Background(), 0, out)
	require.NoError(t, err)
	require.Eventually(t, func() bool { return len(out) == 1 }, 2*time.Second, time.Millisecond)
	subscription.Unsubscribe()
	select {
	case <-subscription.Done():
	case <-time.After(2 * time.Second):
		t.Fatal("subscription did not finish on cancellation")
	}
	select {
	case streamErr := <-subscription.Err():
		t.Fatalf("cancellation must not fail the subscription: %v", streamErr)
	default:
	}
	first := <-out
	assert.Equal(t, int64(5), first.Offset())
	assert.Len(t, first.Updates(), 2)
	assert.Empty(t, out)
}

func TestSubscribeCoreContractUpdatesBoundsTheUpdatesOfOneTransaction(t *testing.T) {
	cases := []struct {
		name          string
		eventCount    int
		expectRefused bool
	}{
		{name: "maximum", eventCount: maxCoreContractUpdatesPerTransaction},
		{name: "maximum plus one", eventCount: maxCoreContractUpdatesPerTransaction + 1, expectRefused: true},
	}
	require.Equal(t, 65536, maxCoreContractUpdatesPerTransaction)
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			events := make([]*apiv2.Event, 0, tc.eventCount)
			for eventIndex := 0; eventIndex < tc.eventCount; eventIndex++ {
				events = append(events, archivedLedgerEvent(archivedCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 5, testCoreContractIDHex)))
			}
			advance, movesTheOffset, err := testCoreContractDecoder(t).decodeUpdatesResponse(coreTransaction(5, events...), 4)
			if tc.expectRefused {
				require.ErrorContains(t, err, "65537 core contract updates")
				require.False(t, movesTheOffset)
				return
			}
			require.NoError(t, err)
			require.True(t, movesTheOffset)
			require.Len(t, advance.Updates(), tc.eventCount)
		})
	}
}

func guardianGovernanceReplayNodeResponse(serial int) *apiv2.GetActiveContractsResponse {
	return activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, snapshotContractIDHex(serial), nil))
}

// integratorReplayNodeEvent is a created event of the integrator Wormhole.Core.Replay:ReplayNode template.
func integratorReplayNodeEvent(offset int64, serial int) *apiv2.CreatedEvent {
	return &apiv2.CreatedEvent{
		Offset:     offset,
		ContractId: snapshotContractIDHex(serial),
		TemplateId: &apiv2.Identifier{PackageId: pinnedPackageID, ModuleName: coreReplayModuleName, EntityName: "ReplayNode"},
		CreateArguments: recordOf(map[string]*apiv2.Value{
			"consumer":           partyValue(testConsumerPartyID),
			"guardianGovernance": partyValue(governanceParty),
			"namespace":          textValue("app"),
			"prefix":             digestNibblePrefixValue(pinnedPackageID, ""),
		}),
		PackageName:      CorePackageName,
		CreatedEventBlob: testCreatedEventBlob,
	}
}

// The filter leaves out the integrator ReplayNode template; a participant that still sends one fails the read.
func TestReadActiveCoreContractsRefusesAnIntegratorReplayNode(t *testing.T) {
	coreState := activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 1, snapshotContractIDHex(100), nil))
	cases := []struct {
		name      string
		responses []*apiv2.GetActiveContractsResponse
		wantErr   string
	}{
		{name: "integrator node first", responses: []*apiv2.GetActiveContractsResponse{activeContractResponse(integratorReplayNodeEvent(1, 1)), coreState}, wantErr: "ReplayNode is not a disclosed core template"},
		{name: "integrator node after a guardianGovernance node", responses: []*apiv2.GetActiveContractsResponse{guardianGovernanceReplayNodeResponse(2), activeContractResponse(integratorReplayNodeEvent(1, 1)), coreState}, wantErr: "ReplayNode is not a disclosed core template"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			reader, service := testCoreContractReaderWithSnapshot(t, tc.responses...)
			snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, 1), testReadTimeouts(t))
			require.ErrorContains(t, err, tc.wantErr)
			assert.Equal(t, ActiveCoreContracts{}, snapshot)
			checkFiltersTheDisclosedCoreTemplates(t, service.request.GetEventFormat())
		})
	}
	reader, _ := testCoreContractReaderWithSnapshot(t, guardianGovernanceReplayNodeResponse(2), coreState)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, 1), testReadTimeouts(t))
	require.NoError(t, err)
	assert.Len(t, snapshot.Contracts(), 2)
}

func coreGovernanceReplayNodeResponse(serial int) *apiv2.GetActiveContractsResponse {
	return activeContractResponse(createdCoreEvent(CoreContractTemplateGuardianGovernanceReplayNode, 1, snapshotContractIDHex(serial),
		map[string]*apiv2.Value{"namespace": textValue(CoreGovernanceReplayNamespace)}))
}

func TestReadActiveCoreContractsKeepsTheCoreGovernanceTrieAboveTheReplayNodeLimit(t *testing.T) {
	coreState := activeContractResponse(createdCoreEvent(CoreContractTemplateCoreState, 1, snapshotContractIDHex(100), nil))
	responses := []*apiv2.GetActiveContractsResponse{
		guardianGovernanceReplayNodeResponse(1), guardianGovernanceReplayNodeResponse(2),
		coreGovernanceReplayNodeResponse(3), coreGovernanceReplayNodeResponse(4), coreState,
	}
	reader, _ := testCoreContractReaderWithSnapshot(t, responses...)
	snapshot, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, 1), testReadTimeouts(t))
	require.NoError(t, err)
	assert.True(t, snapshot.ReplayNodesTruncated())
	contractIDs := []string{}
	for _, contract := range snapshot.Contracts() {
		contractIDs = append(contractIDs, contract.ContractID().String())
	}
	assert.Equal(t, []string{snapshotContractIDHex(1), snapshotContractIDHex(3), snapshotContractIDHex(4), snapshotContractIDHex(100)}, contractIDs)
}

func TestReadActiveCoreContractsRejectsACoreGovernanceTrieAboveItsBound(t *testing.T) {
	responses := make([]*apiv2.GetActiveContractsResponse, 0, MaxCoreGovernanceReplayNodesPerSnapshot+1)
	for serial := range MaxCoreGovernanceReplayNodesPerSnapshot + 1 {
		responses = append(responses, coreGovernanceReplayNodeResponse(serial+1))
	}
	reader, _ := testCoreContractReaderWithSnapshot(t, responses...)
	_, err := reader.ReadActiveCoreContracts(context.Background(), 3, replayNodeCountLimit(t, 1), testReadTimeouts(t))
	require.ErrorContains(t, err, "core governance replay nodes")
}

// CoreContractIndex.ApplyTransaction applies archives before creates; that needs the disjoint create and archive sets of ACS_DELTA.
func TestSubscribeCoreContractUpdatesRequestsTheAcsDeltaShapeThatTheIndexReorderingNeeds(t *testing.T) {
	_, request, _ := subscribeAndCollectCoreUpdates(t, 4, offsetCheckpointResponse(5))
	transactionFormat := request.GetUpdateFormat().GetIncludeTransactions()
	require.NotNil(t, transactionFormat)
	require.Equal(t, apiv2.TransactionShape_TRANSACTION_SHAPE_ACS_DELTA, transactionFormat.GetTransactionShape())
	require.NotEqual(t, apiv2.TransactionShape_TRANSACTION_SHAPE_LEDGER_EFFECTS, transactionFormat.GetTransactionShape())
}

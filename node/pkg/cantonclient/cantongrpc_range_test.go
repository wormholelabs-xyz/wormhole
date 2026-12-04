package cantonclient

import (
	"context"
	"errors"
	"io"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"google.golang.org/grpc"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

// fakeRangeUpdateService records the GetUpdates request and serves a finite stream.
type fakeRangeUpdateService struct {
	apiv2.UpdateServiceClient
	responses     []*apiv2.GetUpdatesResponse
	streamErr     error
	lastRequest   *apiv2.GetUpdatesRequest
	streamContext context.Context
	recvCount     int
}

func (f *fakeRangeUpdateService) GetUpdates(ctx context.Context, request *apiv2.GetUpdatesRequest, _ ...grpc.CallOption) (apiv2.UpdateService_GetUpdatesClient, error) {
	f.lastRequest = request
	f.streamContext = ctx
	next := 0
	return &fakeStream{recv: func() (*apiv2.GetUpdatesResponse, error) {
		f.recvCount++
		if next < len(f.responses) {
			next++
			return f.responses[next-1], nil
		}
		if f.streamErr != nil {
			return nil, f.streamErr
		}
		return nil, io.EOF
	}}, nil
}

// publishesAtConsecutiveOffsets returns publishCount transactions of one publish each, at offsets 1..publishCount.
func publishesAtConsecutiveOffsets(publishCount int64) []*apiv2.GetUpdatesResponse {
	responses := make([]*apiv2.GetUpdatesResponse, 0, publishCount)
	for offset := int64(1); offset <= publishCount; offset++ {
		responses = append(responses, streamedTransaction(sampleUpdateIDHex, offset, publishMessageEvent(pinnedPackageID, offset)))
	}
	return responses
}

func TestVisitPublishesInRange(t *testing.T) {
	recordTime := testRetiringDeadline.Add(-time.Second)
	twoPublishes := []*apiv2.GetUpdatesResponse{
		streamedTransaction(sampleUpdateIDHex, 11, publishMessageEvent(pinnedPackageID, 5), publishMessageEvent(lookalikePackageID, 6)),
		streamedTransaction(otherUpdateIDHex, 12, publishMessageEvent(pinnedPackageID, 7)),
	}
	for _, response := range twoPublishes {
		withLedgerTimes(response.GetTransaction(), sampleEffectiveAt, recordTime)
	}
	const publishCountAboveFormerCap = 100_001
	manyPublishSequences := make([]uint64, 0, publishCountAboveFormerCap)
	for sequence := uint64(1); sequence <= publishCountAboveFormerCap; sequence++ {
		manyPublishSequences = append(manyPublishSequences, sequence)
	}
	cases := []struct {
		name           string
		beginExclusive int64
		endInclusive   int64
		service        *fakeRangeUpdateService
		wantSequences  []uint64
		wantRequest    bool
		wantErr        string
	}{
		{name: "two transactions", beginExclusive: 10, endInclusive: 12, service: &fakeRangeUpdateService{responses: twoPublishes}, wantSequences: []uint64{5, 7}, wantRequest: true},
		{name: "more publishes than the former cap", beginExclusive: 0, endInclusive: publishCountAboveFormerCap, service: &fakeRangeUpdateService{responses: publishesAtConsecutiveOffsets(publishCountAboveFormerCap)}, wantSequences: manyPublishSequences, wantRequest: true},
		{name: "empty range", beginExclusive: 12, endInclusive: 12, service: &fakeRangeUpdateService{}, wantSequences: []uint64{}},
		{name: "begin after end", beginExclusive: 13, endInclusive: 12, service: &fakeRangeUpdateService{}, wantSequences: []uint64{}, wantErr: "after"},
		{name: "negative begin", beginExclusive: -1, endInclusive: 12, service: &fakeRangeUpdateService{}, wantSequences: []uint64{}, wantErr: "negative"},
		{name: "stream error", beginExclusive: 10, endInclusive: 12, service: &fakeRangeUpdateService{responses: twoPublishes, streamErr: errors.New("reset")}, wantSequences: []uint64{5, 7}, wantRequest: true, wantErr: "reset"},
		{name: "offset beyond the requested end", beginExclusive: 10, endInclusive: 11, service: &fakeRangeUpdateService{responses: twoPublishes}, wantSequences: []uint64{5}, wantRequest: true, wantErr: "beyond"},
		{name: "offset at the exclusive begin", beginExclusive: 11, endInclusive: 12, service: &fakeRangeUpdateService{responses: twoPublishes}, wantSequences: []uint64{}, wantRequest: true, wantErr: "beyond"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			client := &grpcClient{update: tc.service, readScope: governanceReadScope, logger: zap.NewNop()}
			visitedSequences := []uint64{}

			err := client.VisitPublishesInRange(context.Background(), tc.beginExclusive, tc.endInclusive, pinnedTemplate, "PublishMessage", func(event CantonTransactionEvent) error {
				require.NotEmpty(t, event.Messages)
				visitedSequences = append(visitedSequences, sequencesOf(event.Messages)...)
				return nil
			})

			if tc.wantRequest {
				require.NotNil(t, tc.service.lastRequest)
				assert.Equal(t, tc.beginExclusive, tc.service.lastRequest.GetBeginExclusive())
				assert.Equal(t, tc.endInclusive, tc.service.lastRequest.GetEndInclusive())
				assert.Contains(t, tc.service.lastRequest.GetUpdateFormat().GetIncludeTransactions().GetEventFormat().GetFiltersByParty(), governanceParty)
			} else {
				assert.Nil(t, tc.service.lastRequest)
			}
			assert.Equal(t, tc.wantSequences, visitedSequences)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				return
			}
			require.NoError(t, err)
		})
	}
}

func TestVisitPublishesInRangeVisitsRecordTimes(t *testing.T) {
	recordTime := testRetiringDeadline.Add(-time.Second)
	response := streamedTransaction(sampleUpdateIDHex, 11, publishMessageEvent(pinnedPackageID, 5))
	withLedgerTimes(response.GetTransaction(), sampleEffectiveAt, recordTime)
	client := &grpcClient{update: &fakeRangeUpdateService{responses: []*apiv2.GetUpdatesResponse{response}}, readScope: governanceReadScope, logger: zap.NewNop()}
	visitedRecordTimes := []time.Time{}

	err := client.VisitPublishesInRange(context.Background(), 10, 11, pinnedTemplate, "PublishMessage", func(event CantonTransactionEvent) error {
		visitedRecordTimes = append(visitedRecordTimes, event.RecordTime)
		return nil
	})

	require.NoError(t, err)
	require.Len(t, visitedRecordTimes, 1)
	assert.True(t, recordTime.Equal(visitedRecordTimes[0]))
}

func TestVisitPublishesInRangeSkipsTransactionsWithoutMessages(t *testing.T) {
	service := &fakeRangeUpdateService{responses: []*apiv2.GetUpdatesResponse{
		streamedTransaction(otherUpdateIDHex, 11),
		streamedTransaction(sampleUpdateIDHex, 12, publishMessageEvent(pinnedPackageID, 5), publishMessageEvent(pinnedPackageID, 6)),
	}}
	client := &grpcClient{update: service, readScope: governanceReadScope}
	visitedTransactions := []CantonTransactionEvent{}

	err := client.VisitPublishesInRange(context.Background(), 10, 12, pinnedTemplate, "PublishMessage", func(event CantonTransactionEvent) error {
		visitedTransactions = append(visitedTransactions, event)
		return nil
	})

	require.NoError(t, err)
	require.Len(t, visitedTransactions, 1)
	assert.Equal(t, int64(12), visitedTransactions[0].ParticipantOffset)
	assert.Equal(t, []uint64{5, 6}, sequencesOf(visitedTransactions[0].Messages))
}

func TestVisitPublishesInRangeStopsAtTheVisitorError(t *testing.T) {
	errVisitorStop := errors.New("visitor stop")
	cases := []struct {
		name               string
		failingVisitNumber int
		wantVisitCount     int
		wantRecvCount      int
		wantErr            error
	}{
		{name: "visitor error at transaction 2", failingVisitNumber: 2, wantVisitCount: 2, wantRecvCount: 2, wantErr: errVisitorStop},
		{name: "visitor error at transaction 1", failingVisitNumber: 1, wantVisitCount: 1, wantRecvCount: 1, wantErr: errVisitorStop},
		{name: "no visitor error", failingVisitNumber: 0, wantVisitCount: 4, wantRecvCount: 5},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			service := &fakeRangeUpdateService{responses: publishesAtConsecutiveOffsets(4)}
			client := &grpcClient{update: service, readScope: governanceReadScope, logger: zap.NewNop()}
			visitCount := 0

			err := client.VisitPublishesInRange(context.Background(), 0, 4, pinnedTemplate, "PublishMessage", func(CantonTransactionEvent) error {
				visitCount++
				if visitCount == tc.failingVisitNumber {
					return errVisitorStop
				}
				return nil
			})

			assert.Equal(t, tc.wantVisitCount, visitCount)
			assert.Equal(t, tc.wantRecvCount, service.recvCount)
			require.NotNil(t, service.streamContext)
			assert.ErrorIs(t, service.streamContext.Err(), context.Canceled, "the stream context is cancelled when the read returns")
			if tc.wantErr != nil {
				require.ErrorIs(t, err, tc.wantErr)
				return
			}
			require.NoError(t, err)
		})
	}
}

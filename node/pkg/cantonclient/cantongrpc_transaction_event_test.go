package cantonclient

import (
	"context"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

func streamedOffsetCheckpoint(offset int64) *apiv2.GetUpdatesResponse {
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_OffsetCheckpoint{OffsetCheckpoint: &apiv2.OffsetCheckpoint{Offset: offset}}}
}

func streamedReassignment(offset int64) *apiv2.GetUpdatesResponse {
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_Reassignment{Reassignment: &apiv2.Reassignment{Offset: offset}}}
}

// One event per transaction and per checkpoint, so the watcher commits its cursor per transaction (F-20).
func TestSubscribeUpdatesEmitsOneEventPerStreamPosition(t *testing.T) {
	threeMessages := streamedTransaction(sampleUpdateIDHex, 11,
		publishMessageEvent(pinnedPackageID, 5),
		publishMessageEvent(pinnedPackageID, 6),
		publishMessageEvent(pinnedPackageID, 7))
	withLedgerTimes(threeMessages.GetTransaction(), sampleEffectiveAt, sampleRecordTime)
	oneMessageAfterCheckpoints := streamedTransaction(sampleUpdateIDHex, 14, publishMessageEvent(pinnedPackageID, 5))
	withLedgerTimes(oneMessageAfterCheckpoints.GetTransaction(), sampleEffectiveAt, sampleRecordTime)
	cases := []struct {
		name          string
		responses     []*apiv2.GetUpdatesResponse
		wantOffsets   []int64
		wantSequences [][]uint64
	}{
		{name: "transaction with three messages", responses: []*apiv2.GetUpdatesResponse{threeMessages}, wantOffsets: []int64{11}, wantSequences: [][]uint64{{5, 6, 7}}},
		{name: "transaction without a message", responses: []*apiv2.GetUpdatesResponse{streamedTransaction(otherUpdateIDHex, 12)}, wantOffsets: []int64{12}, wantSequences: [][]uint64{nil}},
		{name: "offset checkpoint", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(13)}, wantOffsets: []int64{13}, wantSequences: [][]uint64{nil}},
		{name: "checkpoint at the offset of the previous transaction is skipped", responses: []*apiv2.GetUpdatesResponse{threeMessages, streamedOffsetCheckpoint(11), streamedOffsetCheckpoint(12)}, wantOffsets: []int64{11, 12}, wantSequences: [][]uint64{{5, 6, 7}, nil}},
		{name: "checkpoint below the begin offset is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(9), streamedOffsetCheckpoint(13)}, wantOffsets: []int64{13}, wantSequences: [][]uint64{nil}},
		{name: "checkpoint at the begin offset is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(10), streamedOffsetCheckpoint(13)}, wantOffsets: []int64{13}, wantSequences: [][]uint64{nil}},
		{name: "checkpoint below the previous checkpoint is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(13), streamedOffsetCheckpoint(12), oneMessageAfterCheckpoints}, wantOffsets: []int64{13, 14}, wantSequences: [][]uint64{nil, {5}}},
		{name: "reassignment is not a stream position", responses: []*apiv2.GetUpdatesResponse{streamedReassignment(14), streamedOffsetCheckpoint(15)}, wantOffsets: []int64{15}, wantSequences: [][]uint64{nil}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			release := make(chan struct{})
			defer close(release)
			client := newTestGrpcClient(scriptedStream(release, tc.responses...))
			events := make(chan CantonTransactionEvent, len(tc.responses))
			subscription, err := client.SubscribeUpdates(context.Background(), 10, pinnedTemplate, "PublishMessage", events)
			require.NoError(t, err)
			defer subscription.Unsubscribe()

			for index, wantOffset := range tc.wantOffsets {
				event := receiveTransactionEvent(t, events)
				assert.Equal(t, wantOffset, event.ParticipantOffset)
				assert.Equal(t, tc.wantSequences[index], sequencesOf(event.Messages))
				assert.Equal(t, len(tc.wantSequences[index]) == 0, event.IsOffsetOnly())
				if event.IsOffsetOnly() {
					assert.Equal(t, CantonTransactionEvent{ParticipantOffset: wantOffset}, event)
					continue
				}
				assert.Equal(t, sampleUpdateIDHex, event.UpdateID.String())
				assert.True(t, sampleEffectiveAt.Equal(event.EffectiveAt))
				assert.True(t, sampleRecordTime.Equal(event.RecordTime))
			}
			assert.Never(t, func() bool { return len(events) > 0 }, 100*time.Millisecond, 10*time.Millisecond)
		})
	}
}

func TestSubscribeUpdatesFailsOnOutOfOrderOffset(t *testing.T) {
	cases := []struct {
		name      string
		responses []*apiv2.GetUpdatesResponse
		wantErr   string
	}{
		{name: "zero checkpoint offset", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(0)}, wantErr: "not positive"},
		{name: "transaction below the previous offset", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(12), streamedTransaction(sampleUpdateIDHex, 11, publishMessageEvent(pinnedPackageID, 5))}, wantErr: "precedes"},
		{name: "transaction with messages at the previous offset", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(12), streamedTransaction(sampleUpdateIDHex, 12, publishMessageEvent(pinnedPackageID, 5))}, wantErr: "repeats"},
		{name: "transaction without a message at the previous offset", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(12), streamedTransaction(otherUpdateIDHex, 12)}, wantErr: "repeats"},
		{name: "transaction without a message at the begin offset", responses: []*apiv2.GetUpdatesResponse{streamedTransaction(otherUpdateIDHex, 10)}, wantErr: "repeats"},
		{name: "transaction without a message below the begin offset", responses: []*apiv2.GetUpdatesResponse{streamedTransaction(otherUpdateIDHex, 9)}, wantErr: "precedes"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			release := make(chan struct{})
			defer close(release)
			client := newTestGrpcClient(scriptedStream(release, tc.responses...))
			events := make(chan CantonTransactionEvent, len(tc.responses))
			subscription, err := client.SubscribeUpdates(context.Background(), 10, pinnedTemplate, "PublishMessage", events)
			require.NoError(t, err)
			defer subscription.Unsubscribe()

			select {
			case streamErr := <-subscription.Err():
				assert.ErrorContains(t, streamErr, tc.wantErr)
			case <-time.After(2 * time.Second):
				t.Fatal("an out-of-order offset did not fail the subscription")
			}
			assert.Len(t, events, len(tc.responses)-1, "the out-of-order position must not reach the sink")
		})
	}
}

func TestSubscribeUpdatesRejectsNegativeBeginOffset(t *testing.T) {
	client := newTestGrpcClient(scriptedStream(make(chan struct{})))
	subscription, err := client.SubscribeUpdates(context.Background(), -1, pinnedTemplate, "PublishMessage", make(chan CantonTransactionEvent))
	require.ErrorContains(t, err, "negative begin offset")
	assert.Nil(t, subscription)
}

func TestReadPublishesInRangeSkipsTransactionsWithoutMessages(t *testing.T) {
	service := &fakeRangeUpdateService{responses: []*apiv2.GetUpdatesResponse{
		streamedTransaction(otherUpdateIDHex, 11),
		streamedTransaction(sampleUpdateIDHex, 12, publishMessageEvent(pinnedPackageID, 5), publishMessageEvent(pinnedPackageID, 6)),
	}}
	client := &grpcClient{update: service, readScope: governanceReadScope}

	transactions, err := client.ReadPublishesInRange(context.Background(), 10, 12, pinnedTemplate, "PublishMessage")

	require.NoError(t, err)
	require.Len(t, transactions, 1)
	assert.Equal(t, int64(12), transactions[0].ParticipantOffset)
	assert.Equal(t, []uint64{5, 6}, sequencesOf(transactions[0].Messages))
}

func TestCantonTransactionEventMessageEventsKeepLedgerOrder(t *testing.T) {
	updateID, err := ParseUpdateID(sampleUpdateIDHex)
	require.NoError(t, err)
	event := CantonTransactionEvent{
		ParticipantOffset: 40,
		UpdateID:          updateID,
		EffectiveAt:       sampleEffectiveAt,
		RecordTime:        sampleRecordTime,
		Messages:          []CantonMessage{{Sequence: 3}, {Sequence: 1}, {Sequence: 2}},
	}

	messageEvents := event.MessageEvents()

	require.Len(t, messageEvents, 3)
	for index, messageEvent := range messageEvents {
		assert.Equal(t, event.Messages[index], messageEvent.Message)
		assert.Equal(t, event.ParticipantOffset, messageEvent.ParticipantOffset)
		assert.Equal(t, event.UpdateID, messageEvent.UpdateID)
		assert.Equal(t, event.EffectiveAt, messageEvent.EffectiveAt)
		assert.Equal(t, event.RecordTime, messageEvent.RecordTime)
	}
	assert.Empty(t, CantonTransactionEvent{ParticipantOffset: 41}.MessageEvents())
}

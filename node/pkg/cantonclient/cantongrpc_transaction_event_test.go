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

// sequencesOnlyTransaction is a CantonTransaction expectation: the offset and the message sequences.
func sequencesOnlyTransaction(participantOffset int64, sequences ...uint64) CantonTransaction {
	messages := make([]CantonMessage, 0, len(sequences))
	for _, sequence := range sequences {
		messages = append(messages, CantonMessage{Sequence: sequence})
	}
	return CantonTransaction{ParticipantOffset: participantOffset, Messages: messages}
}

// One position per transaction and per checkpoint, so the watcher commits its cursor per transaction (F-20).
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
		wantPositions []UpdateStreamPosition
	}{
		{name: "transaction with three messages", responses: []*apiv2.GetUpdatesResponse{threeMessages}, wantPositions: []UpdateStreamPosition{sequencesOnlyTransaction(11, 5, 6, 7)}},
		{name: "transaction without a message", responses: []*apiv2.GetUpdatesResponse{streamedTransaction(otherUpdateIDHex, 12)}, wantPositions: []UpdateStreamPosition{TransactionWithoutMessages{ParticipantOffset: 12}}},
		{name: "offset checkpoint", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(13)}, wantPositions: []UpdateStreamPosition{OffsetCheckpoint{ParticipantOffset: 13}}},
		{name: "checkpoint at the offset of the previous transaction is skipped", responses: []*apiv2.GetUpdatesResponse{threeMessages, streamedOffsetCheckpoint(11), streamedOffsetCheckpoint(12)}, wantPositions: []UpdateStreamPosition{sequencesOnlyTransaction(11, 5, 6, 7), OffsetCheckpoint{ParticipantOffset: 12}}},
		{name: "checkpoint below the begin offset is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(9), streamedOffsetCheckpoint(13)}, wantPositions: []UpdateStreamPosition{OffsetCheckpoint{ParticipantOffset: 13}}},
		{name: "checkpoint at the begin offset is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(10), streamedOffsetCheckpoint(13)}, wantPositions: []UpdateStreamPosition{OffsetCheckpoint{ParticipantOffset: 13}}},
		{name: "checkpoint below the previous checkpoint is skipped", responses: []*apiv2.GetUpdatesResponse{streamedOffsetCheckpoint(13), streamedOffsetCheckpoint(12), oneMessageAfterCheckpoints}, wantPositions: []UpdateStreamPosition{OffsetCheckpoint{ParticipantOffset: 13}, sequencesOnlyTransaction(14, 5)}},
		{name: "reassignment is not a stream position", responses: []*apiv2.GetUpdatesResponse{streamedReassignment(14), streamedOffsetCheckpoint(15)}, wantPositions: []UpdateStreamPosition{OffsetCheckpoint{ParticipantOffset: 15}}},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			release := make(chan struct{})
			defer close(release)
			client := newTestGrpcClient(scriptedStream(release, tc.responses...))
			positions := make(chan UpdateStreamPosition, len(tc.responses))
			subscription, err := client.SubscribeUpdates(context.Background(), 10, pinnedTemplate, "PublishMessage", positions)
			require.NoError(t, err)
			defer subscription.Unsubscribe()

			for _, wantPosition := range tc.wantPositions {
				position := receiveStreamPosition(t, positions)
				wantTransaction, isTransactionExpected := wantPosition.(CantonTransaction)
				if !isTransactionExpected {
					assert.Equal(t, wantPosition, position)
					continue
				}
				transaction, isCantonTransaction := position.(CantonTransaction)
				require.True(t, isCantonTransaction, "position %T is not a CantonTransaction", position)
				assert.Equal(t, wantTransaction.ParticipantOffset, transaction.ParticipantOffset)
				assert.Equal(t, sequencesOf(wantTransaction.Messages), sequencesOf(transaction.Messages))
				assert.Equal(t, sampleUpdateIDHex, transaction.UpdateID.String())
				assert.True(t, sampleEffectiveAt.Equal(transaction.EffectiveAt))
				assert.True(t, sampleRecordTime.Equal(transaction.RecordTime))
			}
			assert.Never(t, func() bool { return len(positions) > 0 }, 100*time.Millisecond, 10*time.Millisecond)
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
			positions := make(chan UpdateStreamPosition, len(tc.responses))
			subscription, err := client.SubscribeUpdates(context.Background(), 10, pinnedTemplate, "PublishMessage", positions)
			require.NoError(t, err)
			defer subscription.Unsubscribe()

			select {
			case streamErr := <-subscription.Err():
				assert.ErrorContains(t, streamErr, tc.wantErr)
			case <-time.After(2 * time.Second):
				t.Fatal("an out-of-order offset did not fail the subscription")
			}
			assert.Len(t, positions, len(tc.responses)-1, "the out-of-order position must not reach the sink")
		})
	}
}

func TestSubscribeUpdatesRejectsNegativeBeginOffset(t *testing.T) {
	client := newTestGrpcClient(scriptedStream(make(chan struct{})))
	subscription, err := client.SubscribeUpdates(context.Background(), -1, pinnedTemplate, "PublishMessage", make(chan UpdateStreamPosition))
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

func TestCantonTransactionMessageEventsKeepLedgerOrder(t *testing.T) {
	updateID, err := ParseUpdateID(sampleUpdateIDHex)
	require.NoError(t, err)
	transaction := CantonTransaction{
		ParticipantOffset: 40,
		UpdateID:          updateID,
		EffectiveAt:       sampleEffectiveAt,
		RecordTime:        sampleRecordTime,
		Messages:          []CantonMessage{{Sequence: 3}, {Sequence: 1}, {Sequence: 2}},
	}

	messageEvents := transaction.MessageEvents()

	require.Len(t, messageEvents, 3)
	for index, messageEvent := range messageEvents {
		assert.Equal(t, transaction.Messages[index], messageEvent.Message)
		assert.Equal(t, transaction.ParticipantOffset, messageEvent.ParticipantOffset)
		assert.Equal(t, transaction.UpdateID, messageEvent.UpdateID)
		assert.Equal(t, transaction.EffectiveAt, messageEvent.EffectiveAt)
		assert.Equal(t, transaction.RecordTime, messageEvent.RecordTime)
	}
	assert.Empty(t, CantonTransaction{ParticipantOffset: 41}.MessageEvents())
}

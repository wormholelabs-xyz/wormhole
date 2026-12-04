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

// fakeUpdateService returns a scripted stream from GetUpdates.
type fakeUpdateService struct {
	apiv2.UpdateServiceClient
	stream apiv2.UpdateService_GetUpdatesClient
}

func (f *fakeUpdateService) GetUpdates(_ context.Context, _ *apiv2.GetUpdatesRequest, _ ...grpc.CallOption) (apiv2.UpdateService_GetUpdatesClient, error) {
	return f.stream, nil
}

// fakeStream implements Recv through a hook.
type fakeStream struct {
	grpc.ClientStream
	recv func() (*apiv2.GetUpdatesResponse, error)
}

func (s *fakeStream) Recv() (*apiv2.GetUpdatesResponse, error) { return s.recv() }

func newTestGrpcClient(stream apiv2.UpdateService_GetUpdatesClient) *grpcClient {
	return &grpcClient{
		update:    &fakeUpdateService{stream: stream},
		readScope: anyPartyReadScope,
		logger:    zap.NewNop(),
	}
}

var testTemplate = TemplateID{AcceptedPackageIDs: AcceptAnyPackageID(), ModuleName: "Wormhole.Core.State", EntityName: "Emitter"}

// A terminal Recv error, including a clean io.EOF, must surface on Err().
func TestSubscribeUpdatesTerminalErrorFailsSubscription(t *testing.T) {
	for name, recvErr := range map[string]error{
		"clean EOF":    io.EOF,
		"stream error": errors.New("connection reset by peer"),
	} {
		t.Run(name, func(t *testing.T) {
			client := newTestGrpcClient(&fakeStream{recv: func() (*apiv2.GetUpdatesResponse, error) {
				return nil, recvErr
			}})
			positionSink := make(chan UpdateStreamPosition, 1)
			subscription, err := client.SubscribeUpdates(context.Background(), 0, testTemplate, "PublishMessage", positionSink)
			require.NoError(t, err)
			defer subscription.Unsubscribe()

			select {
			case streamError := <-subscription.Err():
				require.Error(t, streamError)
				assert.Contains(t, streamError.Error(), "GetUpdates stream ended")
			case <-time.After(2 * time.Second):
				t.Fatal("terminal Recv error did not surface on Err()")
			}
		})
	}
}

// A Recv error from cancellation closes Done and leaves Err() empty.
func TestSubscribeUpdatesCancellationIsSilent(t *testing.T) {
	release := make(chan struct{})
	client := newTestGrpcClient(&fakeStream{recv: func() (*apiv2.GetUpdatesResponse, error) {
		<-release
		return nil, context.Canceled
	}})
	ctx, cancel := context.WithCancel(context.Background())
	positionSink := make(chan UpdateStreamPosition, 1)
	subscription, err := client.SubscribeUpdates(ctx, 0, testTemplate, "PublishMessage", positionSink)
	require.NoError(t, err)

	cancel()
	close(release)

	select {
	case <-subscription.Done():
		select {
		case streamError := <-subscription.Err():
			t.Fatalf("cancellation must not fail the subscription: %v", streamError)
		default:
		}
	case <-time.After(2 * time.Second):
		t.Fatal("subscription did not finish on cancellation")
	}
}

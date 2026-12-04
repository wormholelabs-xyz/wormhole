package cantonclient

import (
	"context"
	"errors"
	"testing"

	"github.com/stretchr/testify/require"
	"google.golang.org/grpc"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

type fakeLatestPrunedOffsetsService struct {
	apiv2.StateServiceClient
	response *apiv2.GetLatestPrunedOffsetsResponse
	err      error
}

func (service *fakeLatestPrunedOffsetsService) GetLatestPrunedOffsets(context.Context, *apiv2.GetLatestPrunedOffsetsRequest, ...grpc.CallOption) (*apiv2.GetLatestPrunedOffsetsResponse, error) {
	return service.response, service.err
}

func TestGetParticipantPrunedUpToInclusive(t *testing.T) {
	testCases := []struct {
		name                    string
		response                *apiv2.GetLatestPrunedOffsetsResponse
		rpcErr                  error
		wantPrunedUpToInclusive int64
		wantErr                 string
	}{
		{name: "nothing pruned", response: &apiv2.GetLatestPrunedOffsetsResponse{}, wantPrunedUpToInclusive: 0},
		{name: "pruned up to 300", response: &apiv2.GetLatestPrunedOffsetsResponse{ParticipantPrunedUpToInclusive: 300, AllDivulgedContractsPrunedUpToInclusive: 200}, wantPrunedUpToInclusive: 300},
		{name: "negative offset", response: &apiv2.GetLatestPrunedOffsetsResponse{ParticipantPrunedUpToInclusive: -1}, wantErr: "negative"},
		{name: "rpc error", rpcErr: errors.New("unavailable"), wantErr: "unavailable"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			client := &grpcClient{state: &fakeLatestPrunedOffsetsService{response: testCase.response, err: testCase.rpcErr}}
			prunedUpToInclusive, err := client.GetParticipantPrunedUpToInclusive(context.Background())
			if testCase.wantErr != "" {
				require.ErrorContains(t, err, testCase.wantErr)
				return
			}
			require.NoError(t, err)
			require.Equal(t, testCase.wantPrunedUpToInclusive, prunedUpToInclusive)
		})
	}
}

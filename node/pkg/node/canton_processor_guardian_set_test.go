package node

import (
	"bytes"
	"context"
	"net"
	"runtime"
	"sync"
	"testing"
	"time"

	eth_common "github.com/ethereum/go-ethereum/common"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
	"google.golang.org/grpc"
	"google.golang.org/protobuf/proto"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
	"github.com/certusone/wormhole/node/pkg/common"
	guardianDB "github.com/certusone/wormhole/node/pkg/db"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/certusone/wormhole/node/pkg/supervisor"
	"github.com/certusone/wormhole/node/pkg/watchers"
	"github.com/certusone/wormhole/node/pkg/watchers/canton"
	"github.com/certusone/wormhole/node/pkg/watchers/mock"
)

// fakeLedgerAPI serves GetLedgerEnd and a GetUpdates stream that stays open. It records each call.
type fakeLedgerAPI struct {
	apiv2.UnimplementedStateServiceServer
	apiv2.UnimplementedUpdateServiceServer

	mu                       sync.Mutex
	ledgerEnd                int64
	ledgerEndCallCount       int
	updatesBeginExclusiveLog []int64
}

func (ledger *fakeLedgerAPI) GetLedgerEnd(context.Context, *apiv2.GetLedgerEndRequest) (*apiv2.GetLedgerEndResponse, error) {
	ledger.mu.Lock()
	defer ledger.mu.Unlock()
	ledger.ledgerEndCallCount++
	return &apiv2.GetLedgerEndResponse{Offset: ledger.ledgerEnd}, nil
}

func (ledger *fakeLedgerAPI) GetUpdates(request *apiv2.GetUpdatesRequest, stream apiv2.UpdateService_GetUpdatesServer) error {
	ledger.mu.Lock()
	ledger.updatesBeginExclusiveLog = append(ledger.updatesBeginExclusiveLog, request.GetBeginExclusive())
	ledger.mu.Unlock()
	<-stream.Context().Done()
	return stream.Context().Err()
}

func (ledger *fakeLedgerAPI) setLedgerEnd(ledgerEnd int64) {
	ledger.mu.Lock()
	defer ledger.mu.Unlock()
	ledger.ledgerEnd = ledgerEnd
}

func (ledger *fakeLedgerAPI) recordedCalls() (ledgerEndCallCount int, updatesBeginExclusiveLog []int64) {
	ledger.mu.Lock()
	defer ledger.mu.Unlock()
	return ledger.ledgerEndCallCount, append([]int64(nil), ledger.updatesBeginExclusiveLog...)
}

func startFakeLedgerAPI(t *testing.T) (*fakeLedgerAPI, string) {
	t.Helper()
	listener, err := (&net.ListenConfig{}).Listen(t.Context(), "tcp", "127.0.0.1:0")
	require.NoError(t, err)
	ledger := &fakeLedgerAPI{}
	server := grpc.NewServer()
	apiv2.RegisterStateServiceServer(server, ledger)
	apiv2.RegisterUpdateServiceServer(server, ledger)
	go func() { _ = server.Serve(listener) }()
	t.Cleanup(server.Stop)
	return ledger, listener.Addr().String()
}

func cantonPublicationWithSequence(sequence uint8) *common.MessagePublication {
	return &common.MessagePublication{
		TxID:             []byte{0x01, sequence},
		Timestamp:        time.Unix(1_700_000_000, 0),
		Nonce:            42,
		Sequence:         uint64(sequence),
		ConsistencyLevel: 1,
		EmitterChain:     vaa.ChainIDCanton,
		EmitterAddress:   vaa.Address{0x0a},
		Payload:          []byte{0x11, 0x22},
	}
}

func gossipedObservationMessageIDs(t *testing.T, gossipBytes []byte) []string {
	t.Helper()
	var gossipMessage gossipv1.GossipMessage
	require.NoError(t, proto.Unmarshal(gossipBytes, &gossipMessage))
	batch := gossipMessage.GetSignedObservationBatch()
	require.NotNil(t, batch)
	messageIDs := make([]string, 0, len(batch.Observations))
	for _, observation := range batch.Observations {
		messageIDs = append(messageIDs, observation.MessageId)
	}
	return messageIDs
}

// waitForProcessorGoroutinesToExit polls the goroutine stacks until no processor goroutine runs. The supervisor has no
// join. The poll covers pkg/processor goroutines only: today the processor is the only database user of the test
// guardian. Extend the poll when another option of the test guardian uses the database.
func waitForProcessorGoroutinesToExit(t *testing.T) {
	t.Helper()
	processorFrame := []byte("pkg/processor.(*Processor)")
	stackBuffer := make([]byte, 1<<24)
	require.Eventually(t, func() bool {
		stackLength := runtime.Stack(stackBuffer, true)
		return !bytes.Contains(stackBuffer[:stackLength], processorFrame)
	}, 10*time.Second, 10*time.Millisecond, "the processor goroutines did not exit after the cancel")
}

// Regression through the guardiand wiring: the GuardianOptionWatchers per-chain forwarder, the options.go
// processor guardian set wiring of the Canton watcher, and the processor from GuardianOptionProcessor.
// A mock watcher on the Canton chain shares the forwarder with the Canton watcher and delivers the guardian set.
// The Canton watcher reads a fake Ledger API with an empty update stream; the mock watcher carries the publications.
func TestCantonWatcherReadsTheLedgerOnlyAfterTheProcessorAcceptsObservations(t *testing.T) {
	const (
		ledgerEndAfterGuardianSet = int64(88)
		waitTimeout               = 15 * time.Second
	)
	ledger, ledgerAddress := startFakeLedgerAPI(t)
	guardianSigner, err := guardiansigner.GenerateSignerWithPrivatekeyUnsafe(nil)
	require.NoError(t, err)
	mockObservationC := make(chan *common.MessagePublication)
	mockSetC := make(chan *common.GuardianSet)
	db := guardianDB.OpenDb(nil, nil)
	// Runs after cancel (t.Cleanup is last in, first out).
	t.Cleanup(func() {
		waitForProcessorGoroutinesToExit(t)
		require.NoError(t, db.Close())
	})

	watcherConfigs := []watchers.WatcherConfig{
		&canton.WatcherConfig{NetworkID: "canton", ChainID: vaa.ChainIDCanton, RPC: ledgerAddress},
		&mock.WatcherConfig{NetworkID: "mock-canton", ChainID: vaa.ChainIDCanton, MockObservationC: mockObservationC, MockSetC: mockSetC},
	}
	guardianOptions := []*GuardianOption{
		GuardianOptionDatabase(db),
		GuardianOptionWatchers(watcherConfigs, nil),
		GuardianOptionNoAccountant(),
		GuardianOptionGovernor(false, false, ""),
		GuardianOptionNotary(false),
		GuardianOptionGatewayRelayer("", nil),
		GuardianOptionManagerService(false, nil, ""),
		GuardianOptionAlternatePublisher([]byte{}, []string{}),
		GuardianOptionProcessor("/wormhole/test", false),
	}
	// Unsafe dev mode: the Canton watcher dials the fake Ledger API in plaintext.
	guardianNode := NewGuardianNode(common.UnsafeDevNet, guardianSigner)
	observedCore, observedLogs := observer.New(zapcore.DebugLevel)
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	supervisor.New(ctx, zap.New(observedCore), guardianNode.Run(cancel, guardianOptions...), supervisor.WithPropagatePanic)

	require.Eventually(t, func() bool {
		return observedLogs.FilterMessage("GuardianNode initialization done.").Len() == 1
	}, waitTimeout, time.Millisecond)
	// Read after the log above: the observer lock orders it after initializeBasic.
	gossipAttestationSendC := guardianNode.gossipAttestationSendC

	publicationBeforeGuardianSet := cantonPublicationWithSequence(1)
	mockObservationC <- publicationBeforeGuardianSet
	require.Eventually(t, func() bool {
		return observedLogs.FilterMessage("dropping observation since we haven't initialized our guardian set yet").
			FilterField(zap.String("message_id", publicationBeforeGuardianSet.MessageIDString())).Len() == 1
	}, waitTimeout, time.Millisecond, "the processor must drop a publication while it has no guardian set")
	require.Eventually(t, func() bool {
		return observedLogs.FilterMessage("waiting for the processor guardian set before the update stream starts").Len() >= 1
	}, waitTimeout, time.Millisecond, "the Canton watcher must wait for the processor guardian set")
	ledgerEndCallCount, updatesBeginExclusiveLog := ledger.recordedCalls()
	assert.Zero(t, ledgerEndCallCount, "no ledger read while the processor has no guardian set")
	assert.Empty(t, updatesBeginExclusiveLog, "no update stream while the processor has no guardian set")

	ledger.setLedgerEnd(ledgerEndAfterGuardianSet)
	guardianSet := common.NewGuardianSet([]eth_common.Address{eth_common.HexToAddress("0x01"), eth_common.HexToAddress("0x02")}, 0)
	mockSetC <- guardianSet

	require.Eventually(t, func() bool {
		_, streamedBeginExclusiveLog := ledger.recordedCalls()
		return len(streamedBeginExclusiveLog) >= 1
	}, waitTimeout, time.Millisecond, "the Canton watcher must stream after the processor guardian set")
	ledgerEndCallCount, updatesBeginExclusiveLog = ledger.recordedCalls()
	assert.GreaterOrEqual(t, ledgerEndCallCount, 1)
	assert.Equal(t, ledgerEndAfterGuardianSet, updatesBeginExclusiveLog[0], "the stream starts at the ledger end read after the guardian set")

	publicationAfterGuardianSet := cantonPublicationWithSequence(2)
	mockObservationC <- publicationAfterGuardianSet
	select {
	case gossipBytes := <-gossipAttestationSendC:
		assert.Equal(t, []string{publicationAfterGuardianSet.MessageIDString()}, gossipedObservationMessageIDs(t, gossipBytes))
	case <-time.After(waitTimeout):
		t.Fatal("the processor did not sign the publication after its guardian set")
	}
}

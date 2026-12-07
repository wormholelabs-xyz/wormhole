package processor

import (
	"context"
	"testing"
	"time"

	ethcommon "github.com/ethereum/go-ethereum/common"
	ethcrypto "github.com/ethereum/go-ethereum/crypto"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"go.uber.org/zap/zaptest/observer"
	"google.golang.org/protobuf/proto"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/certusone/wormhole/node/pkg/supervisor"
)

const droppedWithoutGuardianSetLogMessage = "dropping observation since we haven't initialized our guardian set yet"

// runningProcessor is a processor from NewProcessor that runs under a supervisor until the test ends.
type runningProcessor struct {
	setC                   chan<- *common.GuardianSet
	msgC                   chan<- *common.MessagePublication
	gossipAttestationSendC <-chan []byte
	guardianSetState       *common.GuardianSetState
	observedLogs           *observer.ObservedLogs
	guardianAddress        ethcommon.Address
}

func startProcessorUnderSupervisor(t *testing.T) runningProcessor {
	t.Helper()
	guardianSigner, err := guardiansigner.GenerateSignerWithPrivatekeyUnsafe(nil)
	require.NoError(t, err)
	setC := make(chan *common.GuardianSet)
	msgC := make(chan *common.MessagePublication)
	gossipAttestationSendC := make(chan []byte, 16)
	guardianSetState := common.NewGuardianSetState(nil)
	observedCore, observedLogs := observer.New(zap.InfoLevel)

	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	supervisor.New(ctx, zap.New(observedCore), func(ctx context.Context) error {
		processor := NewProcessor(ctx,
			nil, // db: one signature is below quorum
			msgC,
			setC,
			make(chan *DelegatedGuardianConfig),
			gossipAttestationSendC,
			make(chan []byte, 16),
			make(chan []byte, 16),
			make(chan *common.MsgWithTimeStamp[gossipv1.SignedObservationBatch]),
			make(chan *gossipv1.SignedDelegateObservation),
			make(chan *gossipv1.ObservationRequest, 16),
			make(chan *gossipv1.SignedVAAWithQuorum),
			guardianSigner,
			guardianSetState,
			NewDelegatedGuardianConfig(),
			nil, // governor
			nil, // accountant
			nil,
			nil, // notary
			nil, // gateway relayer
			"/wormhole/test",
			nil, // alternate publisher
			false,
			nil,
		)
		if err := supervisor.Run(ctx, "processor", processor.Run); err != nil {
			return err
		}
		<-ctx.Done()
		return nil
	}, supervisor.WithPropagatePanic)

	return runningProcessor{
		setC:                   setC,
		msgC:                   msgC,
		gossipAttestationSendC: gossipAttestationSendC,
		guardianSetState:       guardianSetState,
		observedLogs:           observedLogs,
		guardianAddress:        ethcrypto.PubkeyToAddress(guardianSigner.PublicKey(context.Background())),
	}
}

// guardianSetOfTwo holds this guardian and one other; quorum is two signatures.
func (running runningProcessor) guardianSetOfTwo() *common.GuardianSet {
	return common.NewGuardianSet([]ethcommon.Address{running.guardianAddress, ethcommon.HexToAddress("0x02")}, 0)
}

func testMessagePublication() *common.MessagePublication {
	return &common.MessagePublication{
		TxID:             []byte{0x01, 0x02},
		Timestamp:        time.Unix(1_700_000_000, 0),
		Nonce:            42,
		Sequence:         7,
		ConsistencyLevel: 1,
		EmitterChain:     vaa.ChainIDCanton,
		EmitterAddress:   vaa.Address{0x0a},
		Payload:          []byte{0x11, 0x22},
	}
}

// attestedMessageIDs returns the message ids of the observation batches gossiped within waitDuration.
func attestedMessageIDs(t *testing.T, gossipAttestationSendC <-chan []byte, waitDuration time.Duration) []string {
	t.Helper()
	messageIDs := []string{}
	deadline := time.After(waitDuration)
	for {
		select {
		case <-deadline:
			return messageIDs
		case gossipBytes := <-gossipAttestationSendC:
			var gossipMessage gossipv1.GossipMessage
			require.NoError(t, proto.Unmarshal(gossipBytes, &gossipMessage))
			batch := gossipMessage.GetSignedObservationBatch()
			require.NotNil(t, batch)
			for _, observation := range batch.Observations {
				messageIDs = append(messageIDs, observation.MessageId)
			}
		}
	}
}

// The canton watcher gate (F-33) requires that p.gs stays set after the first guardian set.
func TestProcessorKeepsItsGuardianSetWhenSetCCarriesNil(t *testing.T) {
	const updateWithGuardianSet, updateWithNil = "guardian set", "nil"
	testCases := []struct {
		name                 string
		guardianSetUpdates   []string
		expectMessageSigned  bool
		expectGuardianSetSet bool
	}{
		{name: "guardian set then nil keeps the guardian set", guardianSetUpdates: []string{updateWithGuardianSet, updateWithNil}, expectMessageSigned: true, expectGuardianSetSet: true},
		{name: "guardian set signs", guardianSetUpdates: []string{updateWithGuardianSet}, expectMessageSigned: true, expectGuardianSetSet: true},
		{name: "nil alone leaves no guardian set", guardianSetUpdates: []string{updateWithNil}},
		{name: "no update leaves no guardian set", guardianSetUpdates: []string{}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			running := startProcessorUnderSupervisor(t)
			guardianSet := running.guardianSetOfTwo()
			for _, update := range testCase.guardianSetUpdates {
				switch update {
				case updateWithGuardianSet:
					running.setC <- guardianSet
				case updateWithNil:
					running.setC <- nil
				default:
					t.Fatalf("unknown guardian set update %q", update)
				}
			}
			message := testMessagePublication()
			running.msgC <- message

			messageIDs := attestedMessageIDs(t, running.gossipAttestationSendC, 3*p2p.MaxObservationBatchDelay)
			droppedLogCount := running.observedLogs.FilterMessage(droppedWithoutGuardianSetLogMessage).Len()
			if testCase.expectMessageSigned {
				assert.Equal(t, []string{message.MessageIDString()}, messageIDs)
				assert.Zero(t, droppedLogCount)
			} else {
				assert.Empty(t, messageIDs)
				assert.Equal(t, 1, droppedLogCount)
			}
			if testCase.expectGuardianSetSet {
				assert.Equal(t, guardianSet, running.guardianSetState.Get())
			} else {
				assert.Nil(t, running.guardianSetState.Get())
			}
		})
	}
}

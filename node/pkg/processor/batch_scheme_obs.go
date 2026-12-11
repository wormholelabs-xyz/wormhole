package processor

// Batching of our post-quantum observation signatures (whitepaper 0018), which are published on the post-quantum topic
// separately from the observation batches with our secp256k1 signatures.

import (
	"context"
	"errors"
	"fmt"

	"google.golang.org/protobuf/proto"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
)

// postSchemeObservationToBatch posts a scheme observation to the scheme batch processor.
func (p *Processor) postSchemeObservationToBatch(obs *gossipv1.SchemeObservation) {
	select {
	case p.schemeObsvPubC <- obs:
	default:
		batchObservationChannelOverflow.WithLabelValues("schemeObsvPub").Inc()
	}
}

// schemeBatchProcessor publishes our scheme observations in batches, like batchProcessor.
func (p *Processor) schemeBatchProcessor(ctx context.Context) error {
	for {
		select {
		case <-ctx.Done():
			return nil
		default:
			if err := p.handleSchemeBatch(ctx); err != nil {
				return err
			}
		}
	}
}

// handleSchemeBatch reads scheme observations from the channel, either until a timeout occurs or the batch is full,
// and publishes them.
func (p *Processor) handleSchemeBatch(ctx context.Context) error {
	ctx, cancel := context.WithTimeout(ctx, p2p.MaxObservationBatchDelay)
	defer cancel()

	observations, err := common.ReadFromChannelWithTimeout(ctx, p.schemeObsvPubC, p2p.MaxObservationBatchSize)
	if err != nil && !errors.Is(err, context.DeadlineExceeded) {
		return fmt.Errorf("failed to read observations from the internal scheme observation batch channel: %w", err)
	}

	if len(observations) != 0 {
		p.publishSchemeBatch(observations)
	}

	return nil
}

// publishSchemeBatch publishes a set of scheme observations in one SignedSchemeObservationBatch gossip message, or,
// if it would be larger than p2p.MaxSchemeObservationBatchBytes, in several.
func (p *Processor) publishSchemeBatch(observations []*gossipv1.SchemeObservation) {
	gossipMsg := gossipv1.GossipMessage{Message: &gossipv1.GossipMessage_SignedSchemeObservationBatch{
		SignedSchemeObservationBatch: &gossipv1.SignedSchemeObservationBatch{
			Addr:         p.ourAddr.Bytes(),
			Observations: observations,
		},
	}}
	if len(observations) > 1 && proto.Size(&gossipMsg) > p2p.MaxSchemeObservationBatchBytes {
		mid := len(observations) / 2 //nolint:mnd // Split the batch in halves.
		p.publishSchemeBatch(observations[:mid])
		p.publishSchemeBatch(observations[mid:])
		return
	}

	msg, err := proto.Marshal(&gossipMsg)
	if err != nil {
		panic(err)
	}

	select {
	case p.gossipPostQuantumSendC <- msg:
	default:
		batchObservationChannelOverflow.WithLabelValues("gossipPostQuantumSend").Inc()
	}
}

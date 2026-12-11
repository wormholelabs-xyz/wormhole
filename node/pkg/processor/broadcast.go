package processor

import (
	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"

	ethCommon "github.com/ethereum/go-ethereum/common"
	"google.golang.org/protobuf/proto"

	"github.com/certusone/wormhole/node/pkg/common"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

var (
	observationsBroadcast = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_observations_queued_for_broadcast",
			Help: "Total number of signed observations queued for broadcast",
		})

	batchObservationsBroadcast = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_batch_observations_queued_for_broadcast",
			Help: "Total number of signed batched observations queued for broadcast",
		})

	schemeObservationsBroadcast = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_scheme_observations_queued_for_broadcast",
			Help: "Total number of post-quantum observation signatures queued for broadcast",
		})

	signedVAAsBroadcast = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_signed_vaas_queued_for_broadcast",
			Help: "Total number of signed vaas queued for broadcast",
		})
)

// broadcastSignature broadcasts the observation for something we observed locally.
func (p *Processor) broadcastSignature(
	messageID string,
	k *common.MessagePublication,
	digest ethCommon.Hash,
	signature []byte,
	shouldPublishImmediately bool,
) (ourObs *gossipv1.Observation, msg []byte) {
	// Create the observation to either be submitted to the batch processor or published immediately.
	ourObs = &gossipv1.Observation{
		Hash:      digest.Bytes(),
		Signature: signature,
		TxHash:    k.TxID,
		MessageId: messageID,
	}

	if shouldPublishImmediately {
		msg = p.publishImmediately(ourObs)
		observationsBroadcast.Inc()
	} else {
		p.postObservationToBatch(ourObs)
		batchObservationsBroadcast.Inc()
	}

	if p.alternatePublisher != nil {
		p.alternatePublisher.PublishObservation(k.EmitterChain, ourObs)
	}

	return ourObs, msg
}

// broadcastSchemeSignatures broadcasts our post-quantum signatures of something we observed locally on the
// post-quantum topic, separately from the observation with our secp256k1 signature. It returns the scheme observation,
// or nil if there are no signatures.
func (p *Processor) broadcastSchemeSignatures(messageID string, digest ethCommon.Hash, schemeSigs []*gossipv1.SchemeSignature) *gossipv1.SchemeObservation {
	if len(schemeSigs) == 0 || !p.postQuantumGossipEnabled() {
		return nil
	}
	obs := &gossipv1.SchemeObservation{
		Hash:             digest.Bytes(),
		MessageId:        messageID,
		SchemeSignatures: schemeSigs,
	}
	p.postSchemeObservationToBatch(obs)
	schemeObservationsBroadcast.Inc()
	return obs
}

// broadcastSignedVAA broadcasts a VAA to the gossip network: a VAA v1 on the VAA topic, and a VAA v2 on the
// post-quantum topic, if post-quantum gossip is enabled. A VAA v2 is only broadcast once it has a post-quantum block:
// its secp256k1 block is already broadcast as the VAA v1.
func (p *Processor) broadcastSignedVAA(v *vaa.VAA) {
	sendC := p.gossipVaaSendC
	if v.Version == vaa.VAAVersion2 {
		if !p.postQuantumGossipEnabled() {
			return
		}
		sendC = p.gossipPostQuantumSendC
	}

	b, err := v.Marshal()
	if err != nil {
		panic(err)
	}

	w := gossipv1.GossipMessage{Message: &gossipv1.GossipMessage_SignedVaaWithQuorum{
		SignedVaaWithQuorum: &gossipv1.SignedVAAWithQuorum{Vaa: b},
	}}

	msg, err := proto.Marshal(&w)
	if err != nil {
		panic(err)
	}

	// Broadcast the signed VAA. The channel is buffered. If it overflows, just drop it and rely on a reobservation if necessary.
	select {
	case sendC <- msg:
		signedVAAsBroadcast.Inc()
	default:
		vaaPublishChannelOverflow.Inc()
	}

	// The gateway relayer submits VAA v1 to Wormchain.
	if p.gatewayRelayer != nil && v.Version == vaa.VAAVersion1 {
		p.gatewayRelayer.SubmitVAA(v)
	}
}

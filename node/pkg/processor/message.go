package processor

import (
	"context"
	"encoding/hex"
	"fmt"
	"time"

	"github.com/mr-tron/base58"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"

	ethcommon "github.com/ethereum/go-ethereum/common"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

var (
	// SECURITY: source_chain/target_chain are untrusted uint8 values. An attacker could cause a maximum of 255**2 label
	// pairs to be created, which is acceptable.

	messagesObservedTotal = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_message_observations_total",
			Help: "Total number of messages observed",
		},
		[]string{"emitter_chain"})
)

// handleMessage processes a message received from a chain and instantiates our deterministic copy of the VAA. An
// event may be received multiple times and must be handled in an idempotent fashion.
func (p *Processor) handleMessage(ctx context.Context, k *common.MessagePublication) {
	if p.gs == nil {
		p.logger.Warn("dropping observation since we haven't initialized our guardian set yet",
			zap.String("message_id", k.MessageIDString()),
			zap.Uint32("nonce", k.Nonce),
			zap.String("txID", k.TxIDString()),
			zap.Time("timestamp", k.Timestamp),
		)
		return
	}

	messagesObservedTotal.WithLabelValues(k.EmitterChain.String()).Inc()

	// All nodes will create the exact same VAA and sign its digest.
	// Consensus is established on this digest.

	v := &VAA{
		VAA: vaa.VAA{
			Version:          vaa.SupportedVAAVersion,
			GuardianSetIndex: p.gs.Index,
			Signatures:       nil,
			Timestamp:        k.Timestamp,
			Nonce:            k.Nonce,
			EmitterChain:     k.EmitterChain,
			EmitterAddress:   k.EmitterAddress,
			Payload:          k.Payload,
			Sequence:         k.Sequence,
			ConsistencyLevel: k.ConsistencyLevel,
		},
		Unreliable:    k.Unreliable,
		Reobservation: k.IsReobservation,
	}

	// Generate digest of the unsigned VAA.
	digest := v.SigningDigest()
	hash := hex.EncodeToString(digest.Bytes())

	// Sign the digest using the node's GuardianSigner
	signature, err := p.guardianSigner.Sign(ctx, digest.Bytes())
	if err != nil {
		panic(err)
	}

	// Sign the digest with each post-quantum scheme of the guardian set (whitepaper 0018), unless post-quantum gossip
	// is disabled.
	var schemeSigs []*gossipv1.SchemeSignature
	if p.postQuantumGossipEnabled() {
		schemeSigs, err = p.signWithSchemes(ctx, p.gs, digest)
		if err != nil {
			panic(err)
		}
	}

	shouldPublishImmediately := p.shouldPublishImmediately(&v.VAA)

	if p.logger.Core().Enabled(zapcore.DebugLevel) {
		p.logger.Debug("observed and signed confirmed message publication",
			zap.String("message_id", k.MessageIDString()),
			zap.String("txID", k.TxIDString()),
			zap.String("txID_b58", base58.Encode(k.TxID)),
			zap.String("hash", hash),
			zap.Uint32("nonce", k.Nonce),
			zap.Time("timestamp", k.Timestamp),
			zap.Uint8("consistency_level", k.ConsistencyLevel),
			zap.String("signature", hex.EncodeToString(signature)),
			zap.Bool("shouldPublishImmediately", shouldPublishImmediately),
			zap.Bool("isReobservation", k.IsReobservation),
		)
	}

	// Broadcast the signature.
	ourObs, msg := p.broadcastSignature(v.MessageID(), k, digest, signature, shouldPublishImmediately)
	ourSchemeObs := p.broadcastSchemeSignatures(v.MessageID(), digest, schemeSigs)

	// Indicate that we observed this one.
	observationsReceivedTotal.Inc()
	observationsReceivedByGuardianAddressTotal.WithLabelValues(p.ourAddr.Hex()).Inc()

	// Update the last VAA timestamp for this chain in the registry.
	p.pegLastObservationSignedAtTime(k.EmitterChain)

	// Get / create our state entry.
	s := p.state.signatures[hash]
	if s == nil {
		s = &state{
			firstObserved:  time.Now(),
			nextRetry:      time.Now().Add(nextRetryDuration(0)),
			retryCtr:       0,
			ourObservation: nil,
			signatures:     map[ethcommon.Address][]byte{},
			submitted:      false,
			settled:        false,
			source:         "loopback",
			ourObs:         nil,
			ourMsg:         nil,
			txHash:         nil,
			gs:             nil,
		}

		p.state.signatures[hash] = s
	}

	// Update our state.
	s.ourObservation = v
	s.txHash = k.TxID
	s.source = v.GetEmitterChain().String()
	s.gs = p.gs // guaranteed to match ourObservation - there's no concurrent access to p.gs
	s.signatures[p.ourAddr] = signature
	for _, sig := range schemeSigs {
		s.addSchemeSignature(s.gs.Index, vaa.SchemeID(sig.SchemeId), p.ourAddr, sig.Signature) // #nosec G115 -- our own scheme IDs
	}
	s.ourObs = ourObs
	s.ourSchemeObs = ourSchemeObs
	s.ourMsg = msg

	// Fast path for our own signature.
	start := time.Now()
	if !s.submitted {
		p.checkForQuorum(ourObs, s, s.gs, hash)
	}
	p.checkForSchemeQuorums(s, s.gs, hash)
	timeToHandleObservation.Observe(float64(time.Since(start).Microseconds()))
}

// signWithSchemes signs a VAA digest with each of our scheme signers whose scheme is in the guardian set and whose
// key matches our commitment in the set. Each scheme signs its signing digest of the VAA digest.
func (p *Processor) signWithSchemes(ctx context.Context, gs *common.GuardianSet, digest ethcommon.Hash) ([]*gossipv1.SchemeSignature, error) {
	if gs == nil {
		return nil, nil
	}
	ourIndex, ok := gs.KeyIndex(p.ourAddr)
	if !ok {
		return nil, nil
	}
	var sigs []*gossipv1.SchemeSignature
	for _, signer := range guardiansigner.SchemeSignersOf(p.guardianSigner) {
		scheme := signer.Scheme()
		keys := gs.SchemeKeys(scheme)
		if keys == nil {
			continue
		}
		if keys.Commitments[ourIndex] != signer.Commitment() {
			p.schemeKeyMismatchOnce.Do(func() {
				p.logger.Error("our key does not match our commitment in the guardian set, not signing with it",
					zap.Stringer("scheme", scheme),
					zap.Uint32("guardianSetIndex", gs.Index),
				)
			})
			continue
		}
		sig, err := signer.Sign(ctx, vaa.SchemeSigningDigest(scheme, digest).Bytes())
		if err != nil {
			return nil, fmt.Errorf("failed to sign with %s: %w", scheme, err)
		}
		sigs = append(sigs, &gossipv1.SchemeSignature{SchemeId: uint32(scheme), Signature: sig})
	}
	return sigs, nil
}

// pegLastObservationSignedAtTime updates the registry with the current wall clock timestamp of the last signed observation for a chain.
func (p *Processor) pegLastObservationSignedAtTime(chain vaa.ChainID) {
	// Get current time as Unix nanoseconds.
	timestamp := time.Now()
	p2p.DefaultRegistry.SetLastObservationSignedAtTimestamp(chain, timestamp.UnixNano())
}

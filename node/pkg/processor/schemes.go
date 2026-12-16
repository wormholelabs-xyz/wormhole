package processor

// Post-quantum signature schemes (whitepaper 0018): per-scheme aggregation of observations, and assembly, verification
// and storage of VAA v2.

import (
	"encoding/hex"
	"errors"
	"fmt"
	"math"
	"time"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"

	ethcommon "github.com/ethereum/go-ethereum/common"

	node_common "github.com/certusone/wormhole/node/pkg/common"
	guardianDB "github.com/certusone/wormhole/node/pkg/db"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

var (
	schemeObservationsTotal = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_scheme_observations_total",
			Help: "Total number of verified post-quantum observation signatures, by scheme",
		}, []string{"scheme"})
	schemeObservationsFailedTotal = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_scheme_observations_verification_failures_total",
			Help: "Total number of post-quantum observation signatures that failed verification, by scheme and reason",
		}, []string{"scheme", "cause"})
	schemeQuorumsTotal = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_scheme_quorums_total",
			Help: "Total number of post-quantum signature blocks that reached quorum, by scheme",
		}, []string{"scheme"})
)

// guardianSetFor returns the guardian set to aggregate a state's signatures with: the set valid when we observed the
// message, or, if it has the same index, the latest set, which may have since learned the set's post-quantum keys.
func (p *Processor) guardianSetFor(s *state) *node_common.GuardianSet {
	if s == nil || s.gs == nil {
		return p.gs
	}
	if p.gs != nil && p.gs.Index == s.gs.Index {
		return p.gs
	}
	return s.gs
}

// handleSchemeObservationBatch handles a batch of scheme observations from the post-quantum topic. p2p has checked
// that it comes from a peer of the guardian with address m.Msg.Addr, but its signatures are unverified.
func (p *Processor) handleSchemeObservationBatch(m *node_common.MsgWithTimeStamp[gossipv1.SignedSchemeObservationBatch]) {
	if m == nil || m.Msg == nil {
		p.logger.Warn("nil scheme observation batch")
		return
	}
	addr := ethcommon.BytesToAddress(m.Msg.Addr)
	for _, obs := range m.Msg.Observations {
		p.handleSchemeObservation(addr, obs)
	}
}

// handleSchemeObservation verifies the post-quantum signatures of an observation by the guardian with address addr,
// records the valid ones and checks for scheme quorums. Each signature is verified against the guardian's key for its
// scheme, independently of its secp256k1 signature, which is sent in a separate observation. Only schemes for which
// the guardian set's keys are all known are verified; signatures of other schemes are ignored.
func (p *Processor) handleSchemeObservation(addr ethcommon.Address, m *gossipv1.SchemeObservation) {
	// SECURITY: at this point, scheme observations received from the p2p network are fully untrusted (all fields!)
	if m == nil || len(m.SchemeSignatures) == 0 {
		return
	}
	if len(m.Hash) != ethcommon.HashLength {
		schemeObservationsFailedTotal.WithLabelValues("", "invalid_hash").Inc()
		return
	}
	hash := hex.EncodeToString(m.Hash)
	s := p.state.signatures[hash]

	// As for observations, use the guardian set we observed the message with, or the latest set if we haven't.
	gs := p.guardianSetFor(s)
	if gs == nil {
		schemeObservationsFailedTotal.WithLabelValues("", "uninitialized_guardian_set").Inc()
		return
	}
	if s != nil && s.done(gs) {
		return
	}
	verified := gs.VerifiedPostQuantumSchemes()
	if len(verified) == 0 {
		return
	}
	index, ok := gs.KeyIndex(addr)
	if !ok {
		schemeObservationsFailedTotal.WithLabelValues("", "unknown_guardian").Inc()
		return
	}

	digest := ethcommon.BytesToHash(m.Hash)
	valid := map[vaa.SchemeID][]byte{}
	for _, sig := range m.SchemeSignatures {
		if sig.SchemeId > math.MaxUint8 {
			continue
		}
		scheme := vaa.SchemeID(sig.SchemeId)
		if _, seen := valid[scheme]; seen || !containsScheme(verified, scheme) {
			continue
		}
		if s != nil && s.schemeSubmitted(scheme) {
			continue
		}
		if !gs.VerifySchemeSignature(scheme, index, vaa.SchemeSigningDigest(scheme, digest).Bytes(), sig.Signature) {
			p.logger.Info("invalid post-quantum signature on observation",
				zap.Stringer("scheme", scheme),
				zap.String("messageId", m.MessageId),
				zap.String("digest", hash),
				zap.String("addr", addr.Hex()),
			)
			schemeObservationsFailedTotal.WithLabelValues(scheme.String(), "invalid_signature").Inc()
			continue
		}
		schemeObservationsTotal.WithLabelValues(scheme.String()).Inc()
		valid[scheme] = sig.Signature
	}
	if len(valid) == 0 {
		return
	}

	if s == nil {
		// We haven't yet seen this message ourselves, nor the guardian's secp256k1 signature of it. As in
		// handleSingleObservation, start aggregating signatures for it.
		s = &state{
			firstObserved:           time.Now(),
			nextRetry:               time.Now().Add(nextRetryDuration(0)),
			retryCtr:                0,
			ourObservation:          nil,
			signatures:              map[ethcommon.Address][]byte{},
			schemeSignatures:        nil,
			schemeSignaturesGsIndex: 0,
			submitted:               false,
			schemesSubmitted:        nil,
			settled:                 false,
			source:                  "unknown",
			ourObs:                  nil,
			ourSchemeObs:            nil,
			ourMsg:                  nil,
			txHash:                  nil,
			gs:                      nil,
		}
		p.state.signatures[hash] = s
	}
	for scheme, sig := range valid {
		s.addSchemeSignature(gs.Index, scheme, addr, sig)
	}

	if s.ourObservation != nil {
		p.checkForSchemeQuorums(s, gs, hash)
	}
}

func containsScheme(schemes []vaa.SchemeID, scheme vaa.SchemeID) bool {
	for _, s := range schemes {
		if s == scheme {
			return true
		}
	}
	return false
}

// checkForSchemeQuorums adds a signature block to the message's VAA v2 for each post-quantum scheme of the guardian
// set that has newly reached quorum. It assumes we have made the observation ourselves.
func (p *Processor) checkForSchemeQuorums(s *state, gs *node_common.GuardianSet, hash string) {
	if s == nil || gs == nil || s.ourObservation == nil || len(gs.Keys) == 0 {
		return
	}
	if s.schemeSignaturesGsIndex != gs.Index {
		return
	}
	for _, scheme := range gs.VerifiedPostQuantumSchemes() {
		if s.schemeSubmitted(scheme) || len(s.schemeSignatures[scheme]) < gs.Quorum() {
			continue
		}
		block := schemeSignaturesToBlock(scheme, s.schemeSignatures[scheme], gs.Keys)
		if len(block.Signatures) < gs.Quorum() {
			continue
		}
		if s.schemesSubmitted == nil {
			s.schemesSubmitted = map[vaa.SchemeID]bool{}
		}
		s.schemesSubmitted[scheme] = true
		schemeQuorumsTotal.WithLabelValues(scheme.String()).Inc()
		s.ourObservation.HandleSchemeQuorum(block, gs.Index, hash, p)
	}
}

// schemeSignaturesToBlock converts a scheme's signatures by guardian address into a signature block for the guardian
// set with the given keys, in guardian index order. Signatures of guardians not in the set are omitted.
func schemeSignaturesToBlock(scheme vaa.SchemeID, signatures map[ethcommon.Address][]byte, gsKeys []ethcommon.Address) *vaa.SignatureBlock {
	if len(gsKeys) > math.MaxUint8 {
		panic(fmt.Sprintf("guardian set too large: %d", len(gsKeys)))
	}
	block := &vaa.SignatureBlock{SchemeID: scheme}
	for i, a := range gsKeys {
		if sig, ok := signatures[a]; ok {
			block.Signatures = append(block.Signatures, &vaa.BlockSignature{
				Index:     uint8(i), // #nosec G115 -- This is validated above
				Signature: sig,
			})
		}
	}
	return block
}

// verifySignatureBlocks returns the blocks of a VAA v2 that reach quorum with valid signatures of the guardian set:
// the secp256k1 block, and the blocks of post-quantum schemes for which the set's keys are all known. Other blocks are
// omitted, since they cannot be verified.
func verifySignatureBlocks(v *vaa.VAA, gs *node_common.GuardianSet) []*vaa.SignatureBlock {
	var verified []*vaa.SignatureBlock
	digest := v.SigningDigest()
	pq := gs.VerifiedPostQuantumSchemes()
	for _, block := range v.SignatureBlocks {
		if len(block.Signatures) < gs.Quorum() {
			continue
		}
		switch {
		case block.SchemeID == vaa.SchemeSecp256k1:
			v1, err := v.ToV1()
			if err != nil || v1.Verify(gs.Keys) != nil {
				continue
			}
		case containsScheme(pq, block.SchemeID):
			if !verifySchemeBlock(block, gs, digest) {
				continue
			}
		default:
			continue
		}
		verified = append(verified, block)
	}
	return verified
}

// verifySchemeBlock reports whether every signature in a post-quantum block is valid for the guardian set. Indices
// are already strictly ascending, as the VAA parser checks.
func verifySchemeBlock(block *vaa.SignatureBlock, gs *node_common.GuardianSet, digest ethcommon.Hash) bool {
	msg := vaa.SchemeSigningDigest(block.SchemeID, digest).Bytes()
	for _, sig := range block.Signatures {
		if !gs.VerifySchemeSignature(block.SchemeID, int(sig.Index), msg, sig.Signature) {
			return false
		}
	}
	return true
}

// handleInboundSignedVAAv2 stores the verified blocks of a VAA v2 received from the network. A valid secp256k1 block
// is also stored as the VAA v1, if we do not have it yet.
func (p *Processor) handleInboundSignedVAAv2(v *vaa.VAA) {
	if p.gs == nil || len(p.gs.Keys) == 0 {
		p.logger.Warn("dropping SignedVAAWithQuorum v2 message since we haven't initialized our guardian set yet",
			zap.String("message_id", v.MessageID()),
		)
		return
	}

	verified := verifySignatureBlocks(v, p.gs)
	if len(verified) == 0 {
		p.logger.Warn("dropping SignedVAAWithQuorum v2 message because no signature block could be verified",
			zap.String("message_id", v.MessageID()),
			zap.Uint32("guardianSetIndex", v.GuardianSetIndex),
		)
		return
	}

	if v.GuardianSetIndex != p.gs.Index {
		v = v.ToV2(v.SignatureBlocks)
		v.GuardianSetIndex = p.gs.Index
	}
	verifiedVAA := v.ToV2(verified)

	if verifiedVAA.SignatureBlock(vaa.SchemeSecp256k1) != nil && !p.haveSignedVAA(*guardianDB.VaaIDFromVAA(v)) {
		v1, err := verifiedVAA.ToV1()
		if err == nil {
			p.storeSignedVAA(v1)
		}
	}

	if p.logger.Level().Enabled(zapcore.DebugLevel) {
		p.logger.Debug("storing inbound signed VAA v2",
			zap.String("message_id", v.MessageID()),
			zap.Any("schemes", verifiedVAA.SchemeIDs()),
		)
	}
	p.mergeSignedVAAv2(verifiedVAA)
}

// mergeSignedVAAv2 merges the blocks of a VAA v2 with the blocks we already have for the message, including the
// secp256k1 block of a stored VAA v1, queues the result for storage and returns it. Blocks we already have are kept.
func (p *Processor) mergeSignedVAAv2(v *vaa.VAA) *vaa.VAA {
	id := guardianDB.VaaIDFromVAA(v)
	blocks := map[vaa.SchemeID]*vaa.SignatureBlock{}
	if existing := p.getSignedVAAv2(*id); existing != nil && existing.GuardianSetIndex == v.GuardianSetIndex {
		for _, b := range existing.SignatureBlocks {
			blocks[b.SchemeID] = b
		}
	}
	if _, ok := blocks[vaa.SchemeSecp256k1]; !ok {
		if v1 := p.getSignedVAAv1(*id); v1 != nil && v1.GuardianSetIndex == v.GuardianSetIndex {
			blocks[vaa.SchemeSecp256k1] = v1.SignatureBlock(vaa.SchemeSecp256k1)
		}
	}
	for _, b := range v.SignatureBlocks {
		if _, ok := blocks[b.SchemeID]; !ok {
			blocks[b.SchemeID] = b
		}
	}
	merged := make([]*vaa.SignatureBlock, 0, len(blocks))
	for _, b := range blocks {
		merged = append(merged, b)
	}
	result := v.ToV2(merged)

	if v.EmitterChain == vaa.ChainIDPythNet {
		// PythNet VAAs are only kept in memory as VAA v1.
		return result
	}
	key := fmt.Sprintf("%d/%v/%v", v.EmitterChain, v.EmitterAddress, v.Sequence)
	p.updateVAALock.Lock()
	p.updatedVAAv2s[key] = &updateVaaEntry{v: result, dirty: true}
	p.updateVAALock.Unlock()
	return result
}

// getSignedVAAv2 returns the stored VAA v2 of a message, or nil.
func (p *Processor) getSignedVAAv2(id guardianDB.VAAID) *vaa.VAA {
	key := fmt.Sprintf("%d/%v/%v", id.EmitterChain, id.EmitterAddress, id.Sequence)
	p.updateVAALock.Lock()
	entry, exists := p.updatedVAAv2s[key]
	p.updateVAALock.Unlock()
	if exists {
		return entry.v
	}
	if p.db == nil {
		return nil
	}
	b, err := p.db.GetSignedVAAv2Bytes(id)
	if err != nil {
		if !errors.Is(err, guardianDB.ErrVAANotFound) {
			p.logger.Error("failed to look up VAA v2 in database", zap.String("vaaID", string(id.Bytes())), zap.Error(err))
		}
		return nil
	}
	v, err := vaa.Unmarshal(b)
	if err != nil {
		p.logger.Error("failed to unmarshal stored VAA v2", zap.String("vaaID", string(id.Bytes())), zap.Error(err))
		return nil
	}
	return v
}

// getSignedVAAv1 returns the stored VAA v1 of a message, or nil.
func (p *Processor) getSignedVAAv1(id guardianDB.VAAID) *vaa.VAA {
	key := fmt.Sprintf("%d/%v/%v", id.EmitterChain, id.EmitterAddress, id.Sequence)
	if v := p.getVaaFromUpdateMap(key); v != nil {
		return v
	}
	if p.db == nil {
		return nil
	}
	b, err := p.db.GetSignedVAABytes(id)
	if err != nil {
		return nil
	}
	v, err := vaa.Unmarshal(b)
	if err != nil {
		p.logger.Error("failed to unmarshal stored VAA", zap.String("vaaID", string(id.Bytes())), zap.String("bytes", hex.EncodeToString(b)), zap.Error(err))
		return nil
	}
	return v
}

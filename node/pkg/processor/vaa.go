package processor

import (
	"github.com/certusone/wormhole/node/pkg/db"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
)

type VAA struct {
	vaa.VAA
	Unreliable    bool
	Reobservation bool
}

// HandleQuorum is called when a VAA reaches quorum. It publishes the VAA to the gossip network and stores it in the database.
func (v *VAA) HandleQuorum(sigs []*vaa.Signature, hash string, p *Processor) {
	// Deep copy the observation and add signatures
	signed := &vaa.VAA{
		Version:          v.Version,
		GuardianSetIndex: v.GuardianSetIndex,
		Signatures:       sigs,
		Timestamp:        v.Timestamp,
		Nonce:            v.Nonce,
		Sequence:         v.Sequence,
		EmitterChain:     v.EmitterChain,
		EmitterAddress:   v.EmitterAddress,
		Payload:          v.Payload,
		ConsistencyLevel: v.ConsistencyLevel,
	}

	p.logger.Info("signed VAA with quorum",
		zap.String("message_id", signed.MessageID()),
		zap.String("digest", hash),
	)

	// Broadcast the VAA and store it in the database.
	p.broadcastSignedVAA(signed)
	p.storeSignedVAA(signed)

	// If a post-quantum block reached quorum first, add the secp256k1 block to the VAA v2 as well. The lookup is skipped
	// unless the guardian set has post-quantum schemes, so it costs nothing until then.
	if p.gs != nil && len(p.gs.VerifiedPostQuantumSchemes()) > 0 && p.getSignedVAAv2(*db.VaaIDFromVAA(signed)) != nil {
		v2 := p.mergeSignedVAAv2(signed.ToV2([]*vaa.SignatureBlock{signed.SignatureBlock(vaa.SchemeSecp256k1)}))
		p.broadcastSignedVAA(v2)
	}
}

// HandleSchemeQuorum is called when a post-quantum scheme reaches quorum. It adds the scheme's signature block to the
// VAA v2, which it publishes to the gossip network and stores in the database.
func (v *VAA) HandleSchemeQuorum(block *vaa.SignatureBlock, gsIndex uint32, hash string, p *Processor) {
	unsigned := v.VAA
	unsigned.GuardianSetIndex = gsIndex
	unsigned.Signatures = nil
	signed := p.mergeSignedVAAv2(unsigned.ToV2([]*vaa.SignatureBlock{block}))

	p.logger.Info("signed VAA v2 with quorum",
		zap.String("message_id", signed.MessageID()),
		zap.String("digest", hash),
		zap.Stringer("scheme", block.SchemeID),
		zap.Any("schemes", signed.SchemeIDs()),
	)

	p.broadcastSignedVAA(signed)
}

func (v *VAA) IsReliable() bool {
	return !v.Unreliable
}

func (v *VAA) IsReobservation() bool {
	return v.Reobservation
}

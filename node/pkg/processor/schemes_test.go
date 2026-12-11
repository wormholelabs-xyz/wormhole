package processor

import (
	"context"
	"encoding/hex"
	"testing"
	"time"

	"github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"google.golang.org/protobuf/proto"

	node_common "github.com/certusone/wormhole/node/pkg/common"
	guardianDB "github.com/certusone/wormhole/node/pkg/db"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
)

type schemeTestGuardians struct {
	secp  []guardiansigner.GuardianSigner
	mldsa []*guardiansigner.MLDSA44Signer
	gs    *node_common.GuardianSet
}

func newSchemeTestGuardians(t *testing.T, n int) *schemeTestGuardians {
	t.Helper()
	g := &schemeTestGuardians{}
	addrs := make([]common.Address, n)
	commitments := make([][32]byte, n)
	pks := make([][]byte, n)
	for i := 0; i < n; i++ {
		secp, err := guardiansigner.GenerateSignerWithPrivatekeyUnsafe(nil)
		require.NoError(t, err)
		mldsa, err := guardiansigner.GenerateMLDSA44Signer()
		require.NoError(t, err)
		g.secp = append(g.secp, secp)
		g.mldsa = append(g.mldsa, mldsa)
		addrs[i] = crypto.PubkeyToAddress(secp.PublicKey(context.Background()))
		commitments[i] = mldsa.Commitment()
		pks[i] = mldsa.PublicKey()
	}
	keys, err := node_common.NewSchemeKeys(vaa.SchemeMLDSA44, commitments, pks)
	require.NoError(t, err)
	g.gs, err = node_common.NewGuardianSetWithSchemes(addrs, 3, map[vaa.SchemeID]*node_common.SchemeKeys{vaa.SchemeMLDSA44: keys})
	require.NoError(t, err)
	return g
}

func schemeTestVAA() *vaa.VAA {
	return &vaa.VAA{
		Version:          vaa.VAAVersion1,
		GuardianSetIndex: 3,
		Timestamp:        time.Unix(1700000000, 0),
		Nonce:            1,
		Sequence:         7,
		ConsistencyLevel: 1,
		EmitterChain:     vaa.ChainIDEthereum,
		EmitterAddress:   vaa.Address{1},
		Payload:          []byte("payload"),
	}
}

func (g *schemeTestGuardians) blocks(t *testing.T, v *vaa.VAA, signers int) (*vaa.SignatureBlock, *vaa.SignatureBlock) {
	t.Helper()
	ctx := context.Background()
	digest := v.SigningDigest()
	secpSigs := map[common.Address][]byte{}
	mldsaSigs := map[common.Address][]byte{}
	for i := 0; i < signers; i++ {
		sig, err := g.secp[i].Sign(ctx, digest.Bytes())
		require.NoError(t, err)
		secpSigs[g.gs.Keys[i]] = sig
		pq, err := g.mldsa[i].Sign(ctx, vaa.SchemeSigningDigest(vaa.SchemeMLDSA44, digest).Bytes())
		require.NoError(t, err)
		mldsaSigs[g.gs.Keys[i]] = pq
	}
	return schemeSignaturesToBlock(vaa.SchemeSecp256k1, secpSigs, g.gs.Keys), schemeSignaturesToBlock(vaa.SchemeMLDSA44, mldsaSigs, g.gs.Keys)
}

func newSchemeTestProcessor(gs *node_common.GuardianSet) *Processor {
	return &Processor{
		logger:        zap.NewNop(),
		gs:            gs,
		updatedVAAs:   map[string]*updateVaaEntry{},
		updatedVAAv2s: map[string]*updateVaaEntry{},
		pythnetVaas:   map[string]PythNetVaaEntry{},
	}
}

func TestVerifySignatureBlocks(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	v := schemeTestVAA()

	secp, mldsa := g.blocks(t, v, 3)
	verified := verifySignatureBlocks(v.ToV2([]*vaa.SignatureBlock{secp, mldsa}), g.gs)
	require.Len(t, verified, 2)

	// Below quorum.
	secpLow, mldsaLow := g.blocks(t, v, 2)
	require.Empty(t, verifySignatureBlocks(v.ToV2([]*vaa.SignatureBlock{secpLow, mldsaLow}), g.gs))

	// An invalid ML-DSA-44 signature drops only that block.
	bad := &vaa.SignatureBlock{SchemeID: vaa.SchemeMLDSA44}
	for _, s := range mldsa.Signatures {
		bad.Signatures = append(bad.Signatures, &vaa.BlockSignature{Index: s.Index, Signature: append([]byte{}, s.Signature...)})
	}
	bad.Signatures[1].Signature[0] ^= 1
	verified = verifySignatureBlocks(v.ToV2([]*vaa.SignatureBlock{secp, bad}), g.gs)
	require.Len(t, verified, 1)
	require.Equal(t, vaa.SchemeSecp256k1, verified[0].SchemeID)

	// Signatures for a different body.
	other := schemeTestVAA()
	other.Sequence++
	require.Empty(t, verifySignatureBlocks(other.ToV2([]*vaa.SignatureBlock{secp, mldsa}), g.gs))
}

func TestMergeSignedVAAv2(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	p := newSchemeTestProcessor(g.gs)
	v := schemeTestVAA()
	secp, mldsa := g.blocks(t, v, 3)

	// The ML-DSA-44 block reaches quorum before the secp256k1 block.
	merged := p.mergeSignedVAAv2(v.ToV2([]*vaa.SignatureBlock{mldsa}))
	require.Equal(t, []vaa.SchemeID{vaa.SchemeMLDSA44}, merged.SchemeIDs())

	// The VAA v1 is stored, then its secp256k1 block is merged in.
	v1 := v.ToV2([]*vaa.SignatureBlock{secp})
	v1, err := v1.ToV1()
	require.NoError(t, err)
	p.storeSignedVAA(v1)
	merged = p.mergeSignedVAAv2(v.ToV2(nil))
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1, vaa.SchemeMLDSA44}, merged.SchemeIDs())
	require.Len(t, verifySignatureBlocks(merged, g.gs), 2)

	// A later block of a scheme we already have does not replace it.
	_, other := g.blocks(t, v, 4)
	merged = p.mergeSignedVAAv2(v.ToV2([]*vaa.SignatureBlock{other}))
	require.Len(t, merged.SignatureBlock(vaa.SchemeMLDSA44).Signatures, 3)

	// The result is queued for storage and is what getSignedVAAv2 returns.
	stored := p.getSignedVAAv2(*vaaIDOf(v))
	require.NotNil(t, stored)
	b1, err := stored.Marshal()
	require.NoError(t, err)
	b2, err := merged.Marshal()
	require.NoError(t, err)
	require.Equal(t, b1, b2)
}

func TestHandleInboundSignedVAAv2(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	p := newSchemeTestProcessor(g.gs)
	v := schemeTestVAA()
	secp, mldsa := g.blocks(t, v, 3)

	p.handleInboundSignedVAAv2(v.ToV2([]*vaa.SignatureBlock{secp, mldsa}))
	require.True(t, p.haveSignedVAA(*vaaIDOf(v)), "the VAA v1 is stored from the secp256k1 block")
	stored := p.getSignedVAAv2(*vaaIDOf(v))
	require.NotNil(t, stored)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1, vaa.SchemeMLDSA44}, stored.SchemeIDs())

	// A VAA v2 without any verifiable block is dropped.
	other := schemeTestVAA()
	other.Sequence++
	p.handleInboundSignedVAAv2(other.ToV2([]*vaa.SignatureBlock{secp, mldsa}))
	require.Nil(t, p.getSignedVAAv2(*vaaIDOf(other)))
}

func vaaIDOf(v *vaa.VAA) *guardianDB.VAAID { return guardianDB.VaaIDFromVAA(v) }

// schemeObservation returns guardian i's scheme observation of v.
func (g *schemeTestGuardians) schemeObservation(t *testing.T, v *vaa.VAA, i int) *gossipv1.SchemeObservation {
	t.Helper()
	digest := v.SigningDigest()
	sig, err := g.mldsa[i].Sign(context.Background(), vaa.SchemeSigningDigest(vaa.SchemeMLDSA44, digest).Bytes())
	require.NoError(t, err)
	return &gossipv1.SchemeObservation{
		Hash:             digest.Bytes(),
		MessageId:        v.MessageID(),
		SchemeSignatures: []*gossipv1.SchemeSignature{{SchemeId: uint32(vaa.SchemeMLDSA44), Signature: sig}},
	}
}

func newPostQuantumTestProcessor(gs *node_common.GuardianSet) (*Processor, chan []byte, chan []byte) {
	p := newSchemeTestProcessor(gs)
	p.state = &aggregationState{observationMap{}}
	vaaC := make(chan []byte, 10)
	pqC := make(chan []byte, 10)
	p.gossipVaaSendC = vaaC
	p.EnablePostQuantumGossip(pqC, nil)
	return p, vaaC, pqC
}

func TestHandleSchemeObservation(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	p, vaaC, pqC := newPostQuantumTestProcessor(g.gs)
	v := schemeTestVAA()
	hash := hex.EncodeToString(v.SigningDigest().Bytes())

	// A scheme observation of a message we haven't observed starts aggregating its signatures.
	p.handleSchemeObservation(g.gs.Keys[0], g.schemeObservation(t, v, 0))
	s := p.state.signatures[hash]
	require.NotNil(t, s)
	require.Len(t, s.schemeSignatures[vaa.SchemeMLDSA44], 1)
	require.Empty(t, s.signatures, "a scheme observation carries no secp256k1 signature")

	// A signature attributed to another guardian, an unknown guardian or an unverified scheme is dropped.
	p.handleSchemeObservation(g.gs.Keys[1], g.schemeObservation(t, v, 2))
	p.handleSchemeObservation(common.Address{0xff}, g.schemeObservation(t, v, 1))
	unknown := g.schemeObservation(t, v, 1)
	unknown.SchemeSignatures[0].SchemeId = 7
	p.handleSchemeObservation(g.gs.Keys[1], unknown)
	require.Len(t, s.schemeSignatures[vaa.SchemeMLDSA44], 1)

	// Once we observe the message, quorum is reached and the VAA v2 is broadcast on the post-quantum topic only.
	s.ourObservation = &VAA{VAA: *v}
	s.gs = g.gs
	p.handleSchemeObservation(g.gs.Keys[1], g.schemeObservation(t, v, 1))
	require.Empty(t, pqC)
	p.handleSchemeObservation(g.gs.Keys[2], g.schemeObservation(t, v, 2))
	require.True(t, s.schemeSubmitted(vaa.SchemeMLDSA44))
	require.Len(t, pqC, 1)
	require.Empty(t, vaaC)

	var msg gossipv1.GossipMessage
	require.NoError(t, proto.Unmarshal(<-pqC, &msg))
	signed, err := vaa.Unmarshal(msg.GetSignedVaaWithQuorum().Vaa)
	require.NoError(t, err)
	require.Equal(t, vaa.VAAVersion2, signed.Version)
	require.Len(t, verifySignatureBlocks(signed, g.gs), 1)

	// Later signatures are ignored.
	p.handleSchemeObservation(g.gs.Keys[3], g.schemeObservation(t, v, 3))
	require.Len(t, s.schemeSignatures[vaa.SchemeMLDSA44], 3)
}

func TestBroadcastSignedVAATopics(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	v := schemeTestVAA()
	secp, mldsa := g.blocks(t, v, 3)
	v1, err := v.ToV2([]*vaa.SignatureBlock{secp}).ToV1()
	require.NoError(t, err)
	v2 := v.ToV2([]*vaa.SignatureBlock{secp, mldsa})

	p, vaaC, pqC := newPostQuantumTestProcessor(g.gs)
	p.broadcastSignedVAA(v1)
	p.broadcastSignedVAA(v2)
	require.Len(t, vaaC, 1)
	require.Len(t, pqC, 1)

	// With post-quantum gossip disabled, a VAA v2 is not broadcast.
	p = newSchemeTestProcessor(g.gs)
	vaaC = make(chan []byte, 10)
	p.gossipVaaSendC = vaaC
	p.broadcastSignedVAA(v2)
	p.broadcastSignedVAA(v1)
	require.Len(t, vaaC, 1)
	require.Nil(t, p.broadcastSchemeSignatures(v.MessageID(), v.SigningDigest(), []*gossipv1.SchemeSignature{{SchemeId: 2}}))
}

func TestPublishSchemeBatchSplitsLargeBatches(t *testing.T) {
	g := newSchemeTestGuardians(t, 4)
	p, _, pqC := newPostQuantumTestProcessor(g.gs)
	pqC2 := make(chan []byte, 100)
	p.gossipPostQuantumSendC = pqC2

	// Each scheme observation is about 2.5 KB, so 1000 of them don't fit in one message.
	obs := g.schemeObservation(t, schemeTestVAA(), 0)
	observations := make([]*gossipv1.SchemeObservation, 1000)
	for i := range observations {
		observations[i] = obs
	}
	p.publishSchemeBatch(observations)
	require.Empty(t, pqC)
	require.Greater(t, len(pqC2), 1)

	total := 0
	for len(pqC2) > 0 {
		b := <-pqC2
		require.LessOrEqual(t, len(b), p2p.MaxSchemeObservationBatchBytes)
		var msg gossipv1.GossipMessage
		require.NoError(t, proto.Unmarshal(b, &msg))
		batch := msg.GetSignedSchemeObservationBatch()
		require.Equal(t, p.ourAddr.Bytes(), batch.Addr)
		total += len(batch.Observations)
	}
	require.Equal(t, len(observations), total)
}

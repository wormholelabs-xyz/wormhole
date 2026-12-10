package p2p

import (
	"context"
	"testing"
	"time"

	"github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
	"github.com/libp2p/go-libp2p/core/peer"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	node_common "github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
)

// schemeGuardian returns a guardian signer with an ML-DSA-44 signer, and a one-guardian set with its keys. The set has
// the ML-DSA-44 public key only if withPublicKey is true.
func schemeGuardian(t *testing.T, withPublicKey bool) (guardiansigner.GuardianSigner, guardiansigner.GuardianSigner, *node_common.GuardianSet) {
	t.Helper()
	secp, err := guardiansigner.GenerateSignerWithPrivatekeyUnsafe(nil)
	require.NoError(t, err)
	mldsa, err := guardiansigner.GenerateMLDSA44Signer()
	require.NoError(t, err)
	both, err := guardiansigner.WithSchemeSigners(secp, mldsa)
	require.NoError(t, err)

	var pks [][]byte
	if withPublicKey {
		pks = [][]byte{mldsa.PublicKey()}
	}
	keys, err := node_common.NewSchemeKeys(vaa.SchemeMLDSA44, [][32]byte{mldsa.Commitment()}, pks)
	require.NoError(t, err)
	addr := crypto.PubkeyToAddress(secp.PublicKey(context.Background()))
	gs, err := node_common.NewGuardianSetWithSchemes([]common.Address{addr}, 1, map[vaa.SchemeID]*node_common.SchemeKeys{vaa.SchemeMLDSA44: keys})
	require.NoError(t, err)
	return secp, both, gs
}

func schemeTestHeartbeat(t *testing.T, signer guardiansigner.GuardianSigner) (peer.ID, *gossipv1.Heartbeat) {
	t.Helper()
	from, err := peer.Decode("12D3KooWSgMXkhzTbKTeupHYmyG7sFJ5LpVreQcwVnX8RD7LBpy9")
	require.NoError(t, err)
	nodeID, err := from.Marshal()
	require.NoError(t, err)
	return from, &gossipv1.Heartbeat{
		NodeName:     "someNode",
		Counter:      1,
		Timestamp:    time.Now().UnixNano(),
		GuardianAddr: crypto.PubkeyToAddress(signer.PublicKey(context.Background())).Hex(),
		P2PNodeId:    nodeID,
	}
}

func TestHeartbeatSchemeSignatures(t *testing.T) {
	ctx := context.Background()

	t.Run("signed with complete keys", func(t *testing.T) {
		_, both, gs := schemeGuardian(t, true)
		from, hb := schemeTestHeartbeat(t, both)
		s := createSignedHeartbeat(ctx, both, hb)
		require.Len(t, s.SchemeSignatures, 1)
		_, err := processSignedHeartbeat(from, s, gs, node_common.NewGuardianSetState(nil), false)
		require.NoError(t, err)
	})

	t.Run("unsigned with complete keys", func(t *testing.T) {
		secp, _, gs := schemeGuardian(t, true)
		from, hb := schemeTestHeartbeat(t, secp)
		s := createSignedHeartbeat(ctx, secp, hb)
		require.Empty(t, s.SchemeSignatures)
		_, err := processSignedHeartbeat(from, s, gs, node_common.NewGuardianSetState(nil), false)
		require.Error(t, err)
	})

	t.Run("tampered signature", func(t *testing.T) {
		_, both, gs := schemeGuardian(t, true)
		from, hb := schemeTestHeartbeat(t, both)
		s := createSignedHeartbeat(ctx, both, hb)
		s.SchemeSignatures[0].Signature[0] ^= 1
		_, err := processSignedHeartbeat(from, s, gs, node_common.NewGuardianSetState(nil), false)
		require.Error(t, err)
	})

	t.Run("unsigned with incomplete keys", func(t *testing.T) {
		secp, _, gs := schemeGuardian(t, false)
		from, hb := schemeTestHeartbeat(t, secp)
		s := createSignedHeartbeat(ctx, secp, hb)
		_, err := processSignedHeartbeat(from, s, gs, node_common.NewGuardianSetState(nil), false)
		require.NoError(t, err)
	})
}

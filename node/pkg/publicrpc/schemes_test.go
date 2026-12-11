package publicrpc

import (
	"context"
	"encoding/hex"
	"testing"
	"time"

	"github.com/ethereum/go-ethereum/common"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	node_common "github.com/certusone/wormhole/node/pkg/common"
	guardianDB "github.com/certusone/wormhole/node/pkg/db"
	publicrpcv1 "github.com/certusone/wormhole/node/pkg/proto/publicrpc/v1"
)

func TestParseSchemes(t *testing.T) {
	schemes, err := parseSchemes("")
	require.NoError(t, err)
	require.Nil(t, schemes)

	schemes, err = parseSchemes("2,1,2")
	require.NoError(t, err)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1, vaa.SchemeMLDSA44}, schemes)

	for _, bad := range []string{"0", "256", "1,", "a", " 1", "-1"} {
		_, err := parseSchemes(bad)
		require.Equal(t, codes.InvalidArgument, status.Code(err), bad)
	}
}

func TestGetSignedVAAV2(t *testing.T) {
	dbPath := t.TempDir()
	db := guardianDB.OpenDb(zap.NewNop(), &dbPath)
	defer db.Close()
	server := &PublicrpcServer{logger: zap.NewNop(), db: db}
	ctx := context.Background()

	v1 := &vaa.VAA{
		Version:          vaa.VAAVersion1,
		GuardianSetIndex: 1,
		Signatures:       []*vaa.Signature{{Index: 0, Signature: [65]byte{1}}},
		Timestamp:        time.Unix(1700000000, 0),
		Sequence:         5,
		EmitterChain:     vaa.ChainIDEthereum,
		EmitterAddress:   vaa.Address{2},
		Payload:          []byte("payload"),
	}
	req := func(schemes string) *publicrpcv1.GetSignedVAAV2Request {
		return &publicrpcv1.GetSignedVAAV2Request{
			MessageId: &publicrpcv1.MessageID{
				EmitterChain:   publicrpcv1.ChainID(v1.EmitterChain),
				EmitterAddress: hex.EncodeToString(v1.EmitterAddress[:]),
				Sequence:       v1.Sequence,
			},
			Schemes: schemes,
		}
	}
	get := func(schemes string) (*vaa.VAA, error) {
		resp, err := server.GetSignedVAAV2(ctx, req(schemes))
		if err != nil {
			return nil, err
		}
		return vaa.Unmarshal(resp.VaaBytes)
	}

	_, err := get("")
	require.Equal(t, codes.NotFound, status.Code(err))

	// A message with only a VAA v1 is returned as a VAA v2 with its secp256k1 block.
	require.NoError(t, db.StoreSignedVAABatch([]*vaa.VAA{v1}))
	v, err := get("")
	require.NoError(t, err)
	require.Equal(t, vaa.VAAVersion2, v.Version)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1}, v.SchemeIDs())
	_, err = get("2")
	require.Equal(t, codes.NotFound, status.Code(err))

	// Once a VAA v2 is stored, it is returned and can be filtered by scheme.
	v2 := v1.ToV2([]*vaa.SignatureBlock{
		v1.SignatureBlock(vaa.SchemeSecp256k1),
		{SchemeID: vaa.SchemeMLDSA44, Signatures: []*vaa.BlockSignature{{Index: 0, Signature: make([]byte, vaa.MLDSA44SignatureSize)}}},
	})
	require.NoError(t, db.StoreSignedVAAv2Batch([]*vaa.VAA{v2}))
	v, err = get("")
	require.NoError(t, err)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1, vaa.SchemeMLDSA44}, v.SchemeIDs())
	v, err = get("2")
	require.NoError(t, err)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeMLDSA44}, v.SchemeIDs())

	_, err = get("x")
	require.Equal(t, codes.InvalidArgument, status.Code(err))
	_, err = server.GetSignedVAAV2(ctx, &publicrpcv1.GetSignedVAAV2Request{})
	require.Equal(t, codes.InvalidArgument, status.Code(err))
}

func TestGetGuardianSet(t *testing.T) {
	gst := node_common.NewGuardianSetState(nil)
	server := &PublicrpcServer{logger: zap.NewNop(), gst: gst}
	ctx := context.Background()

	addrs := []common.Address{{1}, {2}}
	commitments := [][32]byte{{3}, {4}}
	keys, err := node_common.NewSchemeKeys(vaa.SchemeMLDSA44, commitments, nil)
	require.NoError(t, err)
	gs, err := node_common.NewGuardianSetWithSchemes(addrs, 4, map[vaa.SchemeID]*node_common.SchemeKeys{vaa.SchemeMLDSA44: keys})
	require.NoError(t, err)
	gst.Set(node_common.NewGuardianSet(addrs, 3))
	gst.Set(gs)

	resp, err := server.GetGuardianSet(ctx, &publicrpcv1.GetGuardianSetRequest{Index: 3})
	require.NoError(t, err)
	require.Equal(t, uint32(3), resp.GuardianSet.Index)
	require.Empty(t, resp.GuardianSet.Schemes)

	resp, err = server.GetGuardianSet(ctx, &publicrpcv1.GetGuardianSetRequest{Index: 4})
	require.NoError(t, err)
	require.Len(t, resp.GuardianSet.Schemes, 1)
	scheme := resp.GuardianSet.Schemes[0]
	require.Equal(t, uint32(vaa.SchemeMLDSA44), scheme.SchemeId)
	require.Equal(t, "0x03"+"00000000000000000000000000000000000000000000000000000000000000", scheme.Commitments[0])
	require.Equal(t, []string{"", ""}, scheme.PublicKeys)

	_, err = server.GetGuardianSet(ctx, &publicrpcv1.GetGuardianSetRequest{Index: 5})
	require.Equal(t, codes.NotFound, status.Code(err))
	_, err = server.GetGuardianSet(ctx, &publicrpcv1.GetGuardianSetRequest{Index: 3, Schemes: "2"})
	require.Equal(t, codes.NotFound, status.Code(err))

	current, err := server.GetCurrentGuardianSet(ctx, &publicrpcv1.GetCurrentGuardianSetRequest{Schemes: "2"})
	require.NoError(t, err)
	require.Equal(t, uint32(4), current.GuardianSet.Index)
	require.Len(t, current.GuardianSet.Schemes, 1)
}

package db

import (
	"os"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
)

func TestSignedVAAv2StoreAndPurge(t *testing.T) {
	dbPath := t.TempDir()
	db := OpenDb(zap.NewNop(), &dbPath)
	defer db.Close()
	defer os.Remove(dbPath)

	v1 := getVAA(t)
	v1.Signatures = []*vaa.Signature{{Index: 0, Signature: [65]byte{1}}}
	v2 := v1.ToV2([]*vaa.SignatureBlock{
		v1.SignatureBlock(vaa.SchemeSecp256k1),
		{SchemeID: vaa.SchemeMLDSA44, Signatures: []*vaa.BlockSignature{{Index: 0, Signature: make([]byte, vaa.MLDSA44SignatureSize)}}},
	})
	id := *VaaIDFromVAA(&v1)

	_, err := db.GetSignedVAAv2Bytes(id)
	require.ErrorIs(t, err, ErrVAANotFound)

	require.NoError(t, db.StoreSignedVAABatch([]*vaa.VAA{&v1}))
	require.NoError(t, db.StoreSignedVAAv2Batch([]*vaa.VAA{v2}))

	b, err := db.GetSignedVAAv2Bytes(id)
	require.NoError(t, err)
	want, err := v2.Marshal()
	require.NoError(t, err)
	require.Equal(t, want, b)

	// The VAA v1 is unchanged.
	b, err = db.GetSignedVAABytes(id)
	require.NoError(t, err)
	want, err = v1.Marshal()
	require.NoError(t, err)
	require.Equal(t, want, b)

	// Purging the VAA v1 also purges its VAA v2.
	_, err = db.PurgeVaas(VAAID{EmitterChain: v1.EmitterChain}, time.Now(), false)
	require.NoError(t, err)
	_, err = db.GetSignedVAAv2Bytes(id)
	require.ErrorIs(t, err, ErrVAANotFound)

	require.Panics(t, func() { _ = db.StoreSignedVAAv2Batch([]*vaa.VAA{&v1}) })
}

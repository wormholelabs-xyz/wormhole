package guardiansigner

import (
	"bytes"
	"context"
	"crypto/mldsa"
	"path/filepath"
	"testing"

	"github.com/ethereum/go-ethereum/crypto"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"github.com/certusone/wormhole/node/pkg/common"
)

func TestMLDSA44SignerSignsDigests(t *testing.T) {
	s, err := GenerateMLDSA44Signer()
	require.NoError(t, err)
	assert.Equal(t, vaa.SchemeMLDSA44, s.Scheme())
	assert.Len(t, s.PublicKey(), vaa.MLDSA44PublicKeySize)
	assert.Equal(t, [32]byte(crypto.Keccak256Hash(s.PublicKey())), s.Commitment())

	digest := crypto.Keccak256([]byte("digest"))
	sig, err := s.Sign(context.Background(), digest)
	require.NoError(t, err)
	assert.Len(t, sig, vaa.MLDSA44SignatureSize)

	pk, err := mldsa.NewPublicKey(mldsa.MLDSA44(), s.PublicKey())
	require.NoError(t, err)
	assert.NoError(t, mldsa.Verify(pk, digest, sig, nil), "pure mode with the empty context")
	assert.Error(t, mldsa.Verify(pk, digest, sig, &mldsa.Options{Context: "wormhole"}))

	// Hedged signing: signatures of the same digest differ.
	sig2, err := s.Sign(context.Background(), digest)
	require.NoError(t, err)
	assert.NotEqual(t, sig, sig2)

	_, err = s.Sign(context.Background(), digest[:31])
	assert.Error(t, err, "only 32-byte digests are signed")
	_, err = s.Sign(context.Background(), append(digest, 0))
	assert.Error(t, err, "only 32-byte digests are signed")
}

func TestMLDSA44FileSigner(t *testing.T) {
	seed := bytes.Repeat([]byte{7}, mldsa.PrivateKeySize)
	path := filepath.Join(t.TempDir(), "mldsa44.key")
	require.NoError(t, WriteMLDSA44Key(seed, "test key", path, false))
	assert.Error(t, WriteMLDSA44Key(seed, "test key", path, false), "existing keys are not overwritten")

	fromFile, err := NewSchemeSignerFromUri(vaa.SchemeMLDSA44, "file://"+path, false)
	require.NoError(t, err)
	fromSeed, err := NewMLDSA44SignerFromSeed(seed)
	require.NoError(t, err)
	assert.Equal(t, fromSeed.PublicKey(), fromFile.PublicKey())
	assert.Equal(t, fromSeed.Commitment(), fromFile.Commitment())
	assert.Equal(t, "file", fromFile.TypeAsString())

	_, err = NewSchemeSignerFromUri(vaa.SchemeMLDSA44, "amazonkms://arn", false)
	assert.Error(t, err, "KMS is not supported for ML-DSA-44 yet")
	_, err = NewSchemeSignerFromUri(vaa.SchemeSecp256k1, "file://"+path, false)
	assert.Error(t, err)
}

func TestMLDSA44FileSignerRefusesDeterministicKeys(t *testing.T) {
	path := filepath.Join(t.TempDir(), "mldsa44.key")
	require.NoError(t, WriteMLDSA44Key(make([]byte, mldsa.PrivateKeySize), "", path, true))

	_, err := NewMLDSA44FileSigner(false, path)
	assert.ErrorContains(t, err, "deterministic")
	_, err = NewMLDSA44FileSigner(true, path)
	assert.NoError(t, err)
}

func TestMLDSA44FileSignerRejectsSecp256k1KeyFile(t *testing.T) {
	path := filepath.Join(t.TempDir(), "guardian.key")
	key, err := crypto.GenerateKey()
	require.NoError(t, err)
	require.NoError(t, common.WriteArmoredKey(key, "", path, common.GuardianKeyArmoredBlock, true))

	_, err = NewMLDSA44FileSigner(true, path)
	assert.ErrorContains(t, err, "invalid block type")
}

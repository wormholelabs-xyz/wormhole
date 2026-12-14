package guardiand

import (
	"bytes"
	"encoding/hex"
	"fmt"
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"github.com/certusone/wormhole/node/pkg/guardiansigner"
)

func TestParseGuardianKeyScheme(t *testing.T) {
	scheme, err := parseGuardianKeyScheme("secp256k1")
	require.NoError(t, err)
	assert.Equal(t, vaa.SchemeSecp256k1, scheme)

	scheme, err = parseGuardianKeyScheme("mldsa44")
	require.NoError(t, err)
	assert.Equal(t, vaa.SchemeMLDSA44, scheme)

	for _, unsupported := range []string{"", "MLDSA44", "ml-dsa-44", "fndsa512", "2"} {
		_, err = parseGuardianKeyScheme(unsupported)
		assert.Error(t, err, "scheme %q", unsupported)
	}
}

func TestWriteNewMLDSA44GuardianKeyPrintsOnlyPublicData(t *testing.T) {
	keyPath := filepath.Join(t.TempDir(), "mldsa44.key")
	var printed bytes.Buffer
	require.NoError(t, writeNewMLDSA44GuardianKey(keyPath, "pqc guardian 01", &printed))

	signer, err := guardiansigner.NewMLDSA44FileSigner(false, keyPath)
	require.NoError(t, err, "a production guardian loads the key")
	commitment := signer.Commitment()
	expected := fmt.Sprintf("PublicKey: 0x%s\nCommitment: 0x%s\n", hex.EncodeToString(signer.PublicKey()), hex.EncodeToString(commitment[:]))
	assert.Equal(t, expected, printed.String(), "output is exactly the public key and the commitment")

	info, err := os.Stat(keyPath)
	require.NoError(t, err)
	assert.Equal(t, os.FileMode(0600), info.Mode().Perm())
}

func TestWriteNewMLDSA44GuardianKeyRefusesToOverwrite(t *testing.T) {
	keyPath := filepath.Join(t.TempDir(), "mldsa44.key")
	require.NoError(t, writeNewMLDSA44GuardianKey(keyPath, "", &bytes.Buffer{}))
	original, err := os.ReadFile(keyPath)
	require.NoError(t, err)

	var printed bytes.Buffer
	assert.Error(t, writeNewMLDSA44GuardianKey(keyPath, "", &printed))
	assert.Empty(t, printed.String())
	unchanged, err := os.ReadFile(keyPath)
	require.NoError(t, err)
	assert.Equal(t, original, unchanged)
}

func TestWriteNewMLDSA44GuardianKeyMakesDistinctKeys(t *testing.T) {
	keyDir := t.TempDir()
	firstPath := filepath.Join(keyDir, "first.key")
	secondPath := filepath.Join(keyDir, "second.key")
	require.NoError(t, writeNewMLDSA44GuardianKey(firstPath, "", &bytes.Buffer{}))
	require.NoError(t, writeNewMLDSA44GuardianKey(secondPath, "", &bytes.Buffer{}))

	first, err := guardiansigner.NewMLDSA44FileSigner(false, firstPath)
	require.NoError(t, err)
	second, err := guardiansigner.NewMLDSA44FileSigner(false, secondPath)
	require.NoError(t, err)
	assert.NotEqual(t, first.Commitment(), second.Commitment())
}

func TestCheckKeygenFlagsForScheme(t *testing.T) {
	require.NoError(t, checkKeygenFlagsForScheme(vaa.SchemeSecp256k1, true))
	require.NoError(t, checkKeygenFlagsForScheme(vaa.SchemeSecp256k1, false))
	require.NoError(t, checkKeygenFlagsForScheme(vaa.SchemeMLDSA44, false))
	require.Error(t, checkKeygenFlagsForScheme(vaa.SchemeMLDSA44, true))
}

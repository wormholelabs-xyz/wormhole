package vaa

import (
	"encoding/hex"
	"math"
	"strings"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// The vectors are pinned in the NTT repository: Test.TestNtt (canton/test/daml/Test/TestNtt.daml) and
// canton/testing/go/nttgov_vectors_test.go for actions 1 to 4 and the registration binding, and
// node/hack/canton_localnet_vaa/ntt_test.go here for actions 5 and 6. They use chain 72 (0x0048) or 75 (0x004b).

const cantonNttModuleHex = "00000000000000000000000000000000000000000000000000000000004e7474"

func bytes32Tail(t *testing.T, tailHex string) [32]byte {
	t.Helper()
	tail, err := hex.DecodeString(tailHex)
	require.NoError(t, err)
	var out [32]byte
	copy(out[32-len(tail):], tail)
	return out
}

func TestCantonNttGovernanceModule(t *testing.T) {
	assert.Equal(t, cantonNttModuleHex, hex.EncodeToString(CantonNttGovernanceModule[:]))
}

func TestBodyCantonNttManagerActionsMatchPinnedVectors(t *testing.T) {
	target := CantonNttManagerTarget{ManagerAddress: bytes32Tail(t, "aa"), ConfigEpoch: 0}
	managerAA := strings.Repeat("00", 31) + "aa"

	accept, err := BodyCantonNttAcceptAdminToGovernance{ChainID: 72, Target: target}.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"01"+"0048"+managerAA+"0000000000000000", hex.EncodeToString(accept))
	assert.Len(t, accept, 75)

	rotate, err := BodyCantonNttRotateToCanonicalFactory{ChainID: 72, Target: target}.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"03"+"0048"+managerAA+"0000000000000000", hex.EncodeToString(rotate))
	assert.Len(t, rotate, 75)

	// setPeerHappyVAA: peer chain 3, peer manager 0x00..dd, peer transceiver 0x00..ee, 9 decimals.
	setPeer, err := BodyCantonNttSetPeerByGovernance{
		ChainID:                72,
		Target:                 target,
		PeerChain:              3,
		PeerManagerAddress:     bytes32Tail(t, "dd"),
		PeerTransceiverAddress: bytes32Tail(t, "ee"),
		PeerDecimals:           9,
	}.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"04"+"0048"+managerAA+"0000000000000000"+"0003"+
		strings.Repeat("00", 31)+"dd"+strings.Repeat("00", 31)+"ee"+"09", hex.EncodeToString(setPeer))
	assert.Len(t, setPeer, 142)
}

func TestBodyCantonNttRegisterBurnMintManagerMatchesPinnedVectors(t *testing.T) {
	body := BodyCantonNttRegisterBurnMintManager{ChainID: 72, RegistrationBinding: bytes32Tail(t, "aa"), TokenDecimals: 8}
	registeringAdmin, err := body.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"02"+"0048"+strings.Repeat("00", 31)+"aa"+"08"+"00", hex.EncodeToString(registeringAdmin))
	assert.Len(t, registeringAdmin, 69)

	body.GuardianGovernanceIsInitialAdmin = true
	ggAdmin, err := body.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"02"+"0048"+strings.Repeat("00", 31)+"aa"+"08"+"01", hex.EncodeToString(ggAdmin))

	body.TokenDecimals = CantonNttMaxTokenDecimals + 1
	_, err = body.Serialize()
	require.ErrorContains(t, err, "token decimals 11 is above 10")
}

func TestBodyCantonNttSetPausedMatchesPinnedVectors(t *testing.T) {
	manager5d := strings.Repeat("5d", 32)
	tests := []struct {
		configEpoch uint64
		paused      bool
		tail        string
	}{
		{3, true, "0000000000000003" + "01"},
		{4, false, "0000000000000004" + "00"},
		{math.MaxUint64, true, "ffffffffffffffff" + "01"},
	}
	managerAddress := bytes32Tail(t, manager5d)
	for _, tc := range tests {
		got, err := BodyCantonNttSetPausedByGovernance{
			ChainID: ChainIDCanton,
			Target:  CantonNttManagerTarget{ManagerAddress: managerAddress, ConfigEpoch: tc.configEpoch},
			Paused:  tc.paused,
		}.Serialize()
		require.NoError(t, err)
		assert.Equal(t, cantonNttModuleHex+"05"+"004b"+manager5d+tc.tail, hex.EncodeToString(got))
		assert.Len(t, got, 76)
	}
}

func TestBodyCantonNttProposeAdminTransfer(t *testing.T) {
	target := CantonNttManagerTarget{ManagerAddress: bytes32Tail(t, "aa"), ConfigEpoch: 7}
	got, err := BodyCantonNttProposeAdminTransferByGovernance{ChainID: ChainIDCanton, Target: target, NewAdmin: "Alice::1220ab"}.Serialize()
	require.NoError(t, err)
	assert.Equal(t, cantonNttModuleHex+"06"+"004b"+strings.Repeat("00", 31)+"aa"+"0000000000000007"+"000d"+
		hex.EncodeToString([]byte("Alice::1220ab")), hex.EncodeToString(got))
	assert.Len(t, got, 77+13)

	longest := strings.Repeat("a", CantonNttMaxPartyIDBytes)
	got, err = BodyCantonNttProposeAdminTransferByGovernance{ChainID: ChainIDCanton, Target: target, NewAdmin: longest}.Serialize()
	require.NoError(t, err)
	assert.Len(t, got, 77+CantonNttMaxPartyIDBytes)

	for _, bad := range []struct{ party, err string }{
		{"", "is 0 bytes, not 1 to 255"},
		{longest + "a", "is 256 bytes, not 1 to 255"},
		{"Ålice::1220ab", "byte 0 of the new admin party id is not ASCII"},
	} {
		_, err := BodyCantonNttProposeAdminTransferByGovernance{ChainID: ChainIDCanton, Target: target, NewAdmin: bad.party}.Serialize()
		require.ErrorContains(t, err, bad.err)
	}
}

func TestCantonNttRegistrationBindingMatchesPinnedVector(t *testing.T) {
	// testNttRegistrationBindingFromTextVector in Test.TestNtt: root identity 0x00..11.
	rootIdentity := bytes32Tail(t, "11")
	a0 := CantonNttRegistrationBinding(rootIdentity, "vector-guardian-governance::1220deadbeef", "vector-admin::1220cafebabe", 0)
	assert.Equal(t, "307a467bf6f8a75781619463d8621dc56f5577d7dd8769dc017977ec171faa7d", hex.EncodeToString(a0[:]))

	assert.NotEqual(t, a0, CantonNttRegistrationBinding(rootIdentity, "vector-guardian-governance::1220deadbeef", "vector-admin::1220cafebabe", 1))
	assert.NotEqual(t, a0, CantonNttRegistrationBinding(rootIdentity, "vector-guardian-governance::1220aaaaaaaa", "vector-admin::1220cafebabe", 0))
	assert.NotEqual(t, a0, CantonNttRegistrationBinding(rootIdentity, "vector-guardian-governance::1220deadbeef", "vector-admin::1220babababa", 0))
	assert.NotEqual(t, a0, CantonNttRegistrationBinding(bytes32Tail(t, "22"), "vector-guardian-governance::1220deadbeef", "vector-admin::1220cafebabe", 0))
}

package main

import (
	"strings"
	"testing"

	"github.com/stretchr/testify/require"
)

// Golden value of Test.TestClaimedReplayRoots.goldenClaimedRootDigest (wormhole-core-bridge 0.12.5).
func TestClaimedRootDigestMatchesCoreGoldenValue(t *testing.T) {
	require.Equal(t, "58d4dc29f0852dca5f0f626ac31c93ace1028ca0a41ba3ef972c0d681a841b4b",
		claimedRootDigestHex("GoldenConsumer", "golden-namespace"))
}

func TestClaimedRootDigestIsInjectiveOnPairs(t *testing.T) {
	require.NotEqual(t, claimedRootDigestHex("ab", "c"), claimedRootDigestHex("a", "bc"))
}

func TestParseVAARequestClaimedRootDigest(t *testing.T) {
	request, err := parseVAARequest(strings.Fields("-kind claimed-root-digest -consumer-party consumer::1220ab -namespace ntt-a"))
	require.NoError(t, err)
	require.Equal(t, vaaKindClaimedRootDigest, request.kind)
	require.Equal(t, "consumer::1220ab", request.claimedRootConsumerParty)
	require.Equal(t, "ntt-a", request.claimedRootNamespace)

	testCases := []struct {
		name                 string
		commandLine          string
		expectedErrorMessage string
	}{
		{"without consumer party", "-kind claimed-root-digest -namespace a", "-kind claimed-root-digest requires -consumer-party"},
		{"without namespace", "-kind claimed-root-digest -consumer-party c", "-kind claimed-root-digest requires -namespace"},
		{"empty consumer party", "-kind claimed-root-digest -consumer-party= -namespace a", "-consumer-party must not be empty"},
		{"empty namespace", "-kind claimed-root-digest -consumer-party c -namespace=", "-namespace has 0 characters, expected 1 to 128"},
		{"namespace of 129 characters", "-kind claimed-root-digest -consumer-party c -namespace " + strings.Repeat("n", 129),
			"-namespace has 129 characters, expected 1 to 128"},
		{"reserved namespace", "-kind claimed-root-digest -consumer-party c -namespace wormhole-core:replay-roots",
			"-namespace is reserved for the core"},
		{"namespace flag on message", "-kind message -namespace a", "flag -namespace applies only to -kind claimed-root-digest"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			_, parseErr := parseVAARequest(strings.Fields(testCase.commandLine))
			require.ErrorContains(t, parseErr, testCase.expectedErrorMessage)
		})
	}

	request, err = parseVAARequest(strings.Fields("-kind claimed-root-digest -consumer-party c -namespace " + strings.Repeat("n", 128)))
	require.NoError(t, err)
	require.Len(t, request.claimedRootNamespace, 128)
}

// Vector of Test.TestNtt.testNamespaceVector (ntt 0.6.2); lock/unlock keeps this derivation in ntt 0.13.0.
func TestNttLockUnlockNamespaceMatchesNttVector(t *testing.T) {
	require.Equal(t, "ntt:ab792801446bfcbef62e6559bd83cae570df69488931273fd99820325a7b8af0",
		nttLockUnlockNamespaceForTexts("vector-instrument-admin::1220deadbeef", "VECTOR", "vector-admin::1220cafebabe", 0))
	require.NotEqual(t, nttLockUnlockNamespaceForTexts("vector-instrument-admin::1220deadbeef", "VECTOR", "vector-admin::1220cafebabe", 0),
		nttLockUnlockNamespaceForTexts("vector-instrument-admin::1220deadbeef", "VECTOR", "vector-admin::1220cafebabe", 1))
}

// Vectors of Test.TestNtt.testNamespaceVector (ntt 0.13.0, Wormhole.Ntt.Manager.nttBurnMintNamespaceFromText).
func TestNttBurnMintNamespaceMatchesNttVectors(t *testing.T) {
	testCases := []struct {
		name              string
		instrumentAdmin   string
		instrumentID      string
		expectedNamespace string
	}{
		{"ASCII instrument id", "vector-instrument-admin::1220deadbeef", "VECTOR",
			"ntt:0ae4be045abee9b02a9656705d750cf215007ad46d63787cf515cefe5b8eb6d0"},
		{"multi-byte instrument id", "Issuer::1220aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", "é€😀",
			"ntt:c07137a9809f04bbc99fe6dc6bb892fd4ecc80fc3a5debe8406f0ec16f5b3258"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			require.Equal(t, testCase.expectedNamespace, nttBurnMintNamespaceForTexts(testCase.instrumentAdmin, testCase.instrumentID))
		})
	}
	require.NotEqual(t, nttBurnMintNamespaceForTexts("vector-instrument-admin::1220deadbeef", "VECTOR"),
		nttLockUnlockNamespaceForTexts("vector-instrument-admin::1220deadbeef", "VECTOR", "vector-admin::1220cafebabe", 0))
}

func TestNttNamespaceOfRequest(t *testing.T) {
	burnMint, err := parseVAARequest(strings.Fields(
		"-kind ntt-namespace -namespace-token-config BurnMint -namespace-instrument-admin vector-instrument-admin::1220deadbeef -namespace-instrument-id VECTOR"))
	require.NoError(t, err)
	require.Equal(t, "ntt:0ae4be045abee9b02a9656705d750cf215007ad46d63787cf515cefe5b8eb6d0", nttNamespaceOfRequest(burnMint))
	lockUnlock, err := parseVAARequest(strings.Fields(
		"-kind ntt-namespace -namespace-token-config LockUnlock -namespace-instrument-admin vector-instrument-admin::1220deadbeef" +
			" -namespace-instrument-id VECTOR -namespace-admin-party vector-admin::1220cafebabe -namespace-manager-id 0"))
	require.NoError(t, err)
	require.Equal(t, "ntt:ab792801446bfcbef62e6559bd83cae570df69488931273fd99820325a7b8af0", nttNamespaceOfRequest(lockUnlock))
}

func TestParseVAARequestNttNamespace(t *testing.T) {
	request, err := parseVAARequest(strings.Fields(
		"-kind ntt-namespace -namespace-token-config LockUnlock -namespace-instrument-admin dso::1220ab -namespace-instrument-id Amulet" +
			" -namespace-admin-party admin::1220cd -namespace-manager-id 2"))
	require.NoError(t, err)
	require.Equal(t, vaaKindNttNamespace, request.kind)
	require.Equal(t, nttTokenConfigLockUnlock, request.nttNamespaceTokenConfig)
	require.Equal(t, "dso::1220ab", request.nttNamespaceInstrumentAdmin)
	require.Equal(t, "Amulet", request.nttNamespaceInstrumentID)
	require.Equal(t, "admin::1220cd", request.nttNamespaceAdminParty)
	require.Equal(t, uint64(2), request.nttNamespaceManagerID)

	request, err = parseVAARequest(strings.Fields(
		"-kind ntt-namespace -namespace-token-config BurnMint -namespace-instrument-admin gg::1220ab -namespace-instrument-id ntt:x"))
	require.NoError(t, err)
	require.Equal(t, nttTokenConfigBurnMint, request.nttNamespaceTokenConfig)
	require.Equal(t, "", request.nttNamespaceAdminParty)

	complete := "-kind ntt-namespace -namespace-token-config LockUnlock -namespace-instrument-admin i -namespace-instrument-id d" +
		" -namespace-admin-party a -namespace-manager-id 0"
	burnMintComplete := "-kind ntt-namespace -namespace-token-config BurnMint -namespace-instrument-admin i -namespace-instrument-id d"
	testCases := []struct {
		name                 string
		commandLine          string
		expectedErrorMessage string
	}{
		{"without token config", strings.Replace(complete, "-namespace-token-config LockUnlock ", "", 1),
			"-kind ntt-namespace requires -namespace-token-config"},
		{"unknown token config", strings.Replace(complete, "LockUnlock", "Lock", 1),
			"-namespace-token-config is \"Lock\", expected BurnMint or LockUnlock"},
		{"lowercase token config", strings.Replace(complete, "LockUnlock", "lockunlock", 1),
			"-namespace-token-config is \"lockunlock\", expected BurnMint or LockUnlock"},
		{"lock/unlock without manager id", strings.Replace(complete, " -namespace-manager-id 0", "", 1),
			"-namespace-token-config LockUnlock requires -namespace-manager-id"},
		{"lock/unlock without admin party", strings.Replace(complete, " -namespace-admin-party a", "", 1),
			"-namespace-token-config LockUnlock requires -namespace-admin-party"},
		{"burn/mint with admin party", burnMintComplete + " -namespace-admin-party a",
			"-namespace-token-config BurnMint does not take -namespace-admin-party"},
		{"burn/mint with manager id", burnMintComplete + " -namespace-manager-id 0",
			"-namespace-token-config BurnMint does not take -namespace-manager-id"},
		{"empty instrument admin", strings.Replace(complete, "-namespace-instrument-admin i", "-namespace-instrument-admin=", 1),
			"-namespace-instrument-admin must not be empty"},
		{"empty instrument id", strings.Replace(complete, "-namespace-instrument-id d", "-namespace-instrument-id=", 1),
			"-namespace-instrument-id must not be empty"},
		{"burn/mint empty instrument id", strings.Replace(burnMintComplete, "-namespace-instrument-id d", "-namespace-instrument-id=", 1),
			"-namespace-instrument-id must not be empty"},
		{"empty admin party", strings.Replace(complete, "-namespace-admin-party a", "-namespace-admin-party=", 1),
			"-namespace-admin-party must not be empty"},
		{"manager id above 2^53 - 1", strings.Replace(complete, "-namespace-manager-id 0", "-namespace-manager-id 9007199254740992", 1),
			"-namespace-manager-id exceeds 9007199254740991"},
		{"namespace flag on claimed-root-digest", "-kind claimed-root-digest -consumer-party c -namespace n -namespace-manager-id 0",
			"flag -namespace-manager-id applies only to -kind ntt-namespace"},
		{"token config flag on claimed-root-digest", "-kind claimed-root-digest -consumer-party c -namespace n -namespace-token-config BurnMint",
			"flag -namespace-token-config applies only to -kind ntt-namespace"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			_, parseErr := parseVAARequest(strings.Fields(testCase.commandLine))
			require.ErrorContains(t, parseErr, testCase.expectedErrorMessage)
		})
	}
}

package main

import (
	"encoding/hex"
	"math"
	"strings"
	"testing"

	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

func mustHex32(t *testing.T, hexText string) [32]byte {
	t.Helper()
	address, err := parseBytes32Hex(hexText)
	require.NoError(t, err)
	return address
}

// Vectors pinned by canton/ntt Test.TestNttVectors and Test.TestNtt in the NTT repository.
func TestNttVectors(t *testing.T) {
	transfer := nttTransfer{
		SourceManager:    mustHex32(t, "042942fafabe0000000000000000000000000000000000000000000000000000"),
		RecipientManager: mustHex32(t, "042942fababe0000000000000000000000000000000000000000000000000000"),
		MessageID:        mustHex32(t, "128434bafe23430000000000000000000000000000000000ce00aa0000000000"),
		Sender:           mustHex32(t, "4667921341234300000000000000000000000000000000000000000000000000"),
		TrimmedDecimals:  7,
		TrimmedAmount:    1234567,
		SourceToken:      mustHex32(t, "beefface00000000000000000000000000000000000000000000000000000000"),
		RecipientAddress: mustHex32(t, "feebcafe00000000000000000000000000000000000000000000000000000000"),
		RecipientChain:   2,
	}
	const transceiverMessage1 = "9945ff10042942fafabe0000000000000000000000000000000000000000000000000000042942fababe00000000000000000000000000000000000000000000000000000091128434bafe23430000000000000000000000000000000000ce00aa00000000004667921341234300000000000000000000000000000000000000000000000000004f994e545407000000000012d687beefface00000000000000000000000000000000000000000000000000000000feebcafe0000000000000000000000000000000000000000000000000000000000020000"

	tests := []struct {
		name     string
		actual   string
		expected string
	}{
		{"transceiver message 1", hex.EncodeToString(encodeWormholeTransceiverMessage(transfer)), transceiverMessage1},
		{"recipient address", hex.EncodeToString(nttRecipientAddressForPartyText("vector-recipient::1220deadbeef")), "4c3feac3d35c3b4bcd02a9b3faa309c8ed0b33163e2161908f691980319f7947"},
		{"instrument id", nttInstrumentIDForAdminText("vector-admin::1220deadbeef", 0), "wormhole-ntt:a18ac0519eb929c6247f1924492c28a752101aa9c542eda3bd8fee8a296f7133"},
	}
	for _, testCase := range tests {
		t.Run(testCase.name, func(t *testing.T) {
			require.Equal(t, testCase.expected, testCase.actual)
		})
	}
}

func TestParseBytes32HexRejectsMalformedInput(t *testing.T) {
	tests := []struct {
		name    string
		hexText string
	}{
		{"empty", ""},
		{"31 bytes", "00000000000000000000000000000000000000000000000000000000000000"},
		{"33 bytes", "000000000000000000000000000000000000000000000000000000000000000000"},
		{"uppercase", "ABCDEF0000000000000000000000000000000000000000000000000000000000"},
		{"not hex", "zz00000000000000000000000000000000000000000000000000000000000000"},
	}
	for _, testCase := range tests {
		t.Run(testCase.name, func(t *testing.T) {
			_, err := parseBytes32Hex(testCase.hexText)
			require.Error(t, err)
		})
	}
}

func validNttTransferFlags() nttTransferFlags {
	address := strings.Repeat("22", 32)
	emitterChain, recipientChain, trimmedDecimals := uint(2), uint(75), uint(8)
	messageID, trimmedAmount := uint64(7), uint64(250000000)
	sender, recipientParty := strings.Repeat("11", 32), "recipient::1220deadbeef"
	emitterAddress, sourceManager, recipientManager, sourceToken := address, address, address, address
	return nttTransferFlags{
		emitterChain: &emitterChain, emitterAddress: &emitterAddress, sourceManager: &sourceManager,
		recipientManager: &recipientManager, sender: &sender, messageID: &messageID,
		trimmedDecimals: &trimmedDecimals, trimmedAmount: &trimmedAmount, sourceToken: &sourceToken,
		recipientParty: &recipientParty, recipientChain: &recipientChain,
	}
}

func TestNttTransferFromFlags(t *testing.T) {
	emitterChain, _, transfer, err := nttTransferFromFlags(validNttTransferFlags())
	require.NoError(t, err)
	require.Equal(t, uint16(2), uint16(emitterChain))
	require.Equal(t, uint16(75), transfer.RecipientChain)
	require.Equal(t, byte(7), transfer.MessageID[31])
	require.Equal(t, nttRecipientAddressForPartyText("recipient::1220deadbeef"), transfer.RecipientAddress[:])

	tests := []struct {
		name   string
		mutate func(flags nttTransferFlags)
	}{
		{"zero emitter chain", func(flags nttTransferFlags) { *flags.emitterChain = 0 }},
		{"emitter chain above uint16", func(flags nttTransferFlags) { *flags.emitterChain = 65536 }},
		{"zero recipient chain", func(flags nttTransferFlags) { *flags.recipientChain = 0 }},
		{"recipient chain above uint16", func(flags nttTransferFlags) { *flags.recipientChain = 65536 }},
		{"trimmed decimals above 8", func(flags nttTransferFlags) { *flags.trimmedDecimals = 9 }},
		{"zero trimmed amount", func(flags nttTransferFlags) { *flags.trimmedAmount = 0 }},
		{"missing recipient party", func(flags nttTransferFlags) { *flags.recipientParty = "" }},
		{"short emitter address", func(flags nttTransferFlags) { *flags.emitterAddress = "22" }},
		{"uppercase source manager", func(flags nttTransferFlags) { *flags.sourceManager = strings.Repeat("AA", 32) }},
	}
	for _, testCase := range tests {
		t.Run(testCase.name, func(t *testing.T) {
			flags := validNttTransferFlags()
			testCase.mutate(flags)
			_, _, _, err := nttTransferFromFlags(flags)
			require.Error(t, err)
		})
	}
}

func TestParseVAARequestNttKinds(t *testing.T) {
	address := strings.Repeat("22", 32)
	transferFlags := "-kind ntt-transfer -signing-set-index 1 -signing-key-indices 1 -sequence 7 -emitter-address " + address +
		" -source-manager " + address + " -recipient-manager " + address + " -source-token " + address +
		" -recipient-party recipient::1220deadbeef -trimmed-amount 250000000"
	request, err := parseVAARequest(strings.Fields(transferFlags))
	require.NoError(t, err)
	require.Equal(t, vaaKindNttTransfer, request.kind)
	require.Equal(t, vaa.ChainIDEthereum, request.nttEmitterChain)
	require.Equal(t, uint64(250000000), request.nttTransfer.TrimmedAmount)
	require.Equal(t, uint8(maxTrimmedDecimals), request.nttTransfer.TrimmedDecimals)
	require.Equal(t, uint16(vaa.ChainIDCanton), request.nttTransfer.RecipientChain)

	request, err = parseVAARequest(strings.Fields("-kind ntt-instrument-id -admin-party admin::1220ab -instrument-nonce 3"))
	require.NoError(t, err)
	require.Equal(t, "admin::1220ab", request.nttAdminParty)
	require.Equal(t, uint64(3), request.nttInstrumentNonce)

	testCases := []struct {
		name                 string
		commandLine          string
		expectedErrorMessage string
	}{
		{"ntt-transfer without a trimmed amount", strings.Replace(transferFlags, " -trimmed-amount 250000000", "", 1),
			"-kind ntt-transfer requires -trimmed-amount"},
		{"ntt-transfer without a recipient party", strings.Replace(transferFlags, " -recipient-party recipient::1220deadbeef", "", 1),
			"-kind ntt-transfer requires -recipient-party"},
		{"ntt-transfer with a bad emitter address", strings.Replace(transferFlags, "-emitter-address "+address, "-emitter-address 22", 1),
			"emitter-address"},
		{"ntt flag on message", "-kind message -trimmed-amount 1", "flag -trimmed-amount applies only to -kind ntt-transfer"},
		{"instrument flag on ntt-transfer", transferFlags + " -admin-party a", "flag -admin-party applies only to -kind ntt-instrument-id"},
		{"ntt-instrument-id without admin party", "-kind ntt-instrument-id -instrument-nonce 0", "-kind ntt-instrument-id requires -admin-party"},
		{"ntt-instrument-id without nonce", "-kind ntt-instrument-id -admin-party a", "-kind ntt-instrument-id requires -instrument-nonce"},
		{"ntt-instrument-id with an empty admin party", "-kind ntt-instrument-id -admin-party= -instrument-nonce 0", "-admin-party must not be empty"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			_, err := parseVAARequest(strings.Fields(testCase.commandLine))
			require.ErrorContains(t, err, testCase.expectedErrorMessage)
		})
	}
}

// Payload of acceptAdminHappyVAA in canton/test/daml/Test/TestNtt.daml of the NTT repository (chain 72).
func TestEncodeNttAcceptAdminToGovernanceMatchesTheNttVector(t *testing.T) {
	const acceptAdminHappyPayload = "00000000000000000000000000000000000000000000000000000000004e7474" + "01" + "0048" +
		"00000000000000000000000000000000000000000000000000000000000000aa" + "0000000000000000"
	encoded := encodeNttAcceptAdminToGovernance(72, mustHex32(t, strings.Repeat("00", 31)+"aa"), 0)
	require.Equal(t, acceptAdminHappyPayload, hex.EncodeToString(encoded))
	require.Len(t, encoded, nttGovernanceAcceptAdminPayloadLength)
}

func TestEncodeNttAcceptAdminToGovernanceFieldOffsets(t *testing.T) {
	managerAddress := mustHex32(t, strings.Repeat("5d", 32))
	tests := []struct {
		name          string
		configEpoch   uint64
		expectedEpoch string
	}{
		{"epoch 0", 0, "0000000000000000"},
		{"epoch 1", 1, "0000000000000001"},
		{"max epoch", math.MaxUint64, "ffffffffffffffff"},
	}
	for _, testCase := range tests {
		t.Run(testCase.name, func(t *testing.T) {
			encoded := encodeNttAcceptAdminToGovernance(uint16(vaa.ChainIDCanton), managerAddress, testCase.configEpoch)
			require.Len(t, encoded, nttGovernanceAcceptAdminPayloadLength)
			require.Equal(t, nttGovernanceModule[:], encoded[:32])
			require.Equal(t, byte(nttGovernanceAcceptAdminAction), encoded[32])
			require.Equal(t, "004b", hex.EncodeToString(encoded[33:35]))
			require.Equal(t, managerAddress[:], encoded[35:67])
			require.Equal(t, testCase.expectedEpoch, hex.EncodeToString(encoded[67:75]))
		})
	}
}

func TestParseVAARequestNttAcceptAdmin(t *testing.T) {
	managerHex := strings.Repeat("5d", 32)
	complete := "-kind ntt-accept-admin -signing-set-index 1 -signing-key-indices 1 -sequence 9 -manager-address " + managerHex + " -config-epoch 3"
	request, err := parseVAARequest(strings.Fields(complete))
	require.NoError(t, err)
	require.Equal(t, vaaKindNttAcceptAdmin, request.kind)
	require.Equal(t, mustHex32(t, managerHex), request.nttAcceptAdminManagerAddress)
	require.Equal(t, uint64(3), request.nttAcceptAdminConfigEpoch)

	emitterChain, emitterAddress, payload, err := buildPayload(request)
	require.NoError(t, err)
	require.Equal(t, vaa.GovernanceChain, emitterChain)
	require.Equal(t, vaa.GovernanceEmitter, emitterAddress)
	require.Equal(t, encodeNttAcceptAdminToGovernance(uint16(vaa.ChainIDCanton), mustHex32(t, managerHex), 3), payload)

	failures := []struct {
		name                 string
		commandLine          string
		expectedErrorMessage string
	}{
		{"without manager address", strings.Replace(complete, " -manager-address "+managerHex, "", 1), "-kind ntt-accept-admin requires -manager-address"},
		{"without config epoch", strings.Replace(complete, " -config-epoch 3", "", 1), "-kind ntt-accept-admin requires -config-epoch"},
		{"31-byte manager address", strings.Replace(complete, managerHex, strings.Repeat("5d", 31), 1), "manager-address: expected 32 bytes"},
		{"uppercase manager address", strings.Replace(complete, managerHex, strings.Repeat("5D", 32), 1), "manager-address: expected 32 bytes"},
		{"negative config epoch", strings.Replace(complete, "-config-epoch 3", "-config-epoch -1", 1), "invalid value"},
		{"manager address on message", "-kind message -manager-address " + managerHex, "flag -manager-address applies only to -kind ntt-accept-admin"},
		{"config epoch on message", "-kind message -config-epoch 1", "flag -config-epoch applies only to -kind ntt-accept-admin"},
	}
	for _, testCase := range failures {
		t.Run(testCase.name, func(t *testing.T) {
			_, err := parseVAARequest(strings.Fields(testCase.commandLine))
			require.ErrorContains(t, err, testCase.expectedErrorMessage)
		})
	}
}

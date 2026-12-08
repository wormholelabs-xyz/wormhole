package vaa

// Differential vectors for the Canton Daml core parser (canton/verification/differential).
// Run: CANTON_DIFF_OUT=<canton/verification/differential> go test ./vaa -run TestCantonDifferentialVectors -count=1

import (
	"bytes"
	"encoding/binary"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"math"
	"math/big"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
	"time"

	ethcommon "github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
	"github.com/holiman/uint256"
)

type cantonExpectedSignature struct {
	GuardianIndex int    `json:"guardianIndex"`
	RHex          string `json:"r"`
	SHex          string `json:"s"`
	V             int    `json:"v"`
}

type cantonExpectedVaa struct {
	Version          int                       `json:"version"`
	GuardianSetIndex int64                     `json:"guardianSetIndex"`
	Signatures       []cantonExpectedSignature `json:"signatures"`
	Timestamp        int64                     `json:"timestamp"`
	Nonce            int64                     `json:"nonce"`
	EmitterChain     int                       `json:"emitterChain"`
	EmitterAddress   string                    `json:"emitterAddress"`
	SequenceHex      string                    `json:"sequence"`
	ConsistencyLevel int                       `json:"consistencyLevel"`
	PayloadHex       string                    `json:"payload"`
	BodyHex          string                    `json:"body"`
	HashHex          string                    `json:"hash"`
}

type cantonVaaVector struct {
	Name     string             `json:"name"`
	Hex      string             `json:"hex"`
	Source   string             `json:"source"`
	Expected *cantonExpectedVaa `json:"expected"`
}

type cantonExpectedGovernance struct {
	Action       string   `json:"action"`
	Chain        int      `json:"chain"`
	NewContract  string   `json:"newContract,omitempty"`
	NewIndex     int64    `json:"newIndex,omitempty"`
	NewKeys      []string `json:"newKeys,omitempty"`
	AmountString string   `json:"amount,omitempty"`
	Recipient    string   `json:"recipient,omitempty"`
}

type cantonGovernanceVector struct {
	Name     string                    `json:"name"`
	Hex      string                    `json:"hex"`
	Source   string                    `json:"source"`
	Expected *cantonExpectedGovernance `json:"expected"`
}

const (
	cantonSourceGoUnmarshal  = "go Unmarshal"
	cantonSourceGoSerializer = "go Serialize (payloads.go) fields; go oracle reproduces the packet"
	cantonSourceDivergence   = "documented divergence (Daml accepts, no go Serialize output): "
)

// cantonDeterministicBytes is keccak256(label ‖ counter) blocks, truncated to lengthBytes.
func cantonDeterministicBytes(label string, lengthBytes int) []byte {
	out := make([]byte, 0, lengthBytes+32)
	for counter := uint32(0); len(out) < lengthBytes; counter++ {
		counterBytes := make([]byte, 4)
		binary.BigEndian.PutUint32(counterBytes, counter)
		out = append(out, crypto.Keccak256([]byte(label), counterBytes)...)
	}
	return out[:lengthBytes]
}

func cantonVaaWith(label string, signatureCount int, payloadBytes int, sequence uint64, timestamp uint32,
	guardianSetIndex uint32, emitterChain ChainID, consistencyLevel uint8) *VAA {
	var emitter Address
	copy(emitter[:], cantonDeterministicBytes(label+"/emitter", 32))
	signatures := make([]*Signature, signatureCount)
	for position := 0; position < signatureCount; position++ {
		var signatureData SignatureData
		copy(signatureData[:], cantonDeterministicBytes(fmt.Sprintf("%s/sig/%d", label, position), 65))
		signatures[position] = &Signature{Index: uint8((position * 7) % 256), Signature: signatureData}
	}
	return &VAA{
		Version:          SupportedVAAVersion,
		GuardianSetIndex: guardianSetIndex,
		Signatures:       signatures,
		Timestamp:        time.Unix(int64(timestamp), 0),
		Nonce:            binary.BigEndian.Uint32(cantonDeterministicBytes(label+"/nonce", 4)),
		Sequence:         sequence,
		ConsistencyLevel: consistencyLevel,
		EmitterChain:     emitterChain,
		EmitterAddress:   emitter,
		Payload:          cantonDeterministicBytes(label+"/payload", payloadBytes),
	}
}

func cantonMarshal(t *testing.T, vaa *VAA) []byte {
	encoded, err := vaa.Marshal()
	if err != nil {
		t.Fatal(err)
	}
	return encoded
}

// cantonVaaVectorFromGo records Go's Unmarshal outcome for encoded.
func cantonVaaVectorFromGo(name string, encoded []byte) cantonVaaVector {
	vector := cantonVaaVector{Name: name, Hex: hex.EncodeToString(encoded), Source: cantonSourceGoUnmarshal}
	parsed, err := Unmarshal(encoded)
	if err != nil {
		return vector
	}
	bodyStart := 6 + 66*len(parsed.Signatures)
	expectedSignatures := make([]cantonExpectedSignature, 0, len(parsed.Signatures))
	for _, signature := range parsed.Signatures {
		expectedSignatures = append(expectedSignatures, cantonExpectedSignature{
			GuardianIndex: int(signature.Index),
			RHex:          hex.EncodeToString(signature.Signature[0:32]),
			SHex:          hex.EncodeToString(signature.Signature[32:64]),
			V:             int(signature.Signature[64]),
		})
	}
	sequenceBytes := make([]byte, 8)
	binary.BigEndian.PutUint64(sequenceBytes, parsed.Sequence)
	digest := parsed.SigningDigest()
	vector.Expected = &cantonExpectedVaa{
		Version:          int(parsed.Version),
		GuardianSetIndex: int64(parsed.GuardianSetIndex),
		Signatures:       expectedSignatures,
		Timestamp:        parsed.Timestamp.Unix(),
		Nonce:            int64(parsed.Nonce),
		EmitterChain:     int(parsed.EmitterChain),
		EmitterAddress:   hex.EncodeToString(parsed.EmitterAddress[:]),
		SequenceHex:      hex.EncodeToString(sequenceBytes),
		ConsistencyLevel: int(parsed.ConsistencyLevel),
		PayloadHex:       hex.EncodeToString(parsed.Payload),
		BodyHex:          hex.EncodeToString(encoded[bodyStart:]),
		HashHex:          hex.EncodeToString(digest[:]),
	}
	return vector
}

func cantonBuildVaaVectors(t *testing.T) []cantonVaaVector {
	var vectors []cantonVaaVector
	add := func(name string, encoded []byte) {
		vectors = append(vectors, cantonVaaVectorFromGo(name, encoded))
	}

	validCases := []struct {
		name             string
		signatureCount   int
		payloadBytes     int
		sequence         uint64
		timestamp        uint32
		guardianSetIndex uint32
		emitterChain     ChainID
		consistencyLevel uint8
	}{
		{"valid sigs=0 payload=0", 0, 0, 0, 0, 0, 0, 0},
		{"valid sigs=1 payload=1", 1, 1, 1, 1_700_000_000, 4, ChainIDSolana, 1},
		{"valid sigs=13 payload=100", 13, 100, 12345, 1_700_000_001, 4, ChainIDEthereum, 200},
		{"valid sigs=19 payload=1000 seq=2^63", 19, 1000, 1 << 63, 1_700_000_002, 5, ChainIDSolana, 32},
		{"valid sigs=255 payload=33", 255, 33, math.MaxUint64, math.MaxUint32, math.MaxUint32, 0xffff, 255},
		{"valid sigs=0 payload=1 max fields", 0, 1, math.MaxUint64, math.MaxUint32, math.MaxUint32, 0xffff, 255},
		{"valid sigs=19 payload=0 seq=2^63-1", 19, 0, (1 << 63) - 1, 0, 0, 1, 0},
		{"valid sigs=1 payload=4096", 1, 4096, 1<<63 + 7, 2, 3, 2, 202},
	}
	for _, validCase := range validCases {
		vaa := cantonVaaWith(validCase.name, validCase.signatureCount, validCase.payloadBytes, validCase.sequence,
			validCase.timestamp, validCase.guardianSetIndex, validCase.emitterChain, validCase.consistencyLevel)
		add(validCase.name, cantonMarshal(t, vaa))
	}

	oneSignatureVaa := cantonMarshal(t, cantonVaaWith("trunc1", 1, 2, 9, 9, 9, 9, 9))
	for length := 0; length < len(oneSignatureVaa); length++ {
		add(fmt.Sprintf("sigs=1 truncated to %d of %d bytes", length, len(oneSignatureVaa)), oneSignatureVaa[:length])
	}
	thirteenSignatureVaa := cantonMarshal(t, cantonVaaWith("trunc13", 13, 0, 9, 9, 9, 9, 9))
	boundaries := []int{0, 1, 5, 6, 7, 6 + 66, 6 + 66*12 + 65, 6 + 66*13 - 1, 6 + 66*13, 6 + 66*13 + 4, 6 + 66*13 + 8,
		6 + 66*13 + 10, 6 + 66*13 + 42, 6 + 66*13 + 50, 6 + 66*13 + 51}
	for _, length := range boundaries {
		if length > len(thirteenSignatureVaa) {
			t.Fatalf("boundary %d beyond %d", length, len(thirteenSignatureVaa))
		}
		add(fmt.Sprintf("sigs=13 truncated at boundary %d of %d bytes", length, len(thirteenSignatureVaa)),
			thirteenSignatureVaa[:length])
	}

	minimalVaa := cantonMarshal(t, cantonVaaWith("minimal", 0, 0, 1, 1, 1, 1, 1))
	add("length 57 minimal", minimalVaa)
	add("length 56", minimalVaa[:56])
	for _, version := range []byte{0, 2, 255} {
		edited := append([]byte{}, minimalVaa...)
		edited[0] = version
		add(fmt.Sprintf("version %d", version), edited)
		editedLong := append([]byte{}, oneSignatureVaa...)
		editedLong[0] = version
		add(fmt.Sprintf("version %d sigs=1", version), editedLong)
	}
	for _, claimedCount := range []byte{1, 2, 255} {
		edited := append([]byte{}, minimalVaa...)
		edited[5] = claimedCount
		add(fmt.Sprintf("sigs=0 data, count byte %d", claimedCount), edited)
	}
	edited := append([]byte{}, oneSignatureVaa...)
	edited[5] = 2
	add("sigs=1 data, count byte 2", edited)

	// Count byte reinterprets 66 payload bytes as a signature: both parsers read the shifted fields.
	shiftable := cantonMarshal(t, cantonVaaWith("shift", 0, 66, 1, 1, 1, 1, 1))
	shifted := append([]byte{}, shiftable...)
	shifted[5] = 1
	add("sigs=0 payload=66, count byte 1 (shifted parse)", shifted)

	for _, trailing := range []int{1, 66, 200} {
		add(fmt.Sprintf("sigs=1 plus %d trailing bytes", trailing),
			append(append([]byte{}, oneSignatureVaa...), cantonDeterministicBytes("trailing", trailing)...))
	}
	return vectors
}

func cantonHeader(module []byte, action byte, chain uint16) []byte {
	header := append([]byte{}, module...)
	header = append(header, action)
	chainBytes := make([]byte, 2)
	binary.BigEndian.PutUint16(chainBytes, chain)
	return append(header, chainBytes...)
}

func cantonAddress(label string) Address {
	var address Address
	copy(address[:], cantonDeterministicBytes(label, 32))
	return address
}

func cantonSerialize(t *testing.T, serialize func() ([]byte, error)) []byte {
	serialized, err := serialize()
	if err != nil {
		t.Fatal(err)
	}
	return serialized
}

// cantonGoGovernanceOracle reads the core governance fields at the payloads.go offsets, serializes them
// again with the payloads.go Serialize methods, and accepts only when the packet is reproduced exactly and
// every amount is below 2^63 (the Daml Int range). A rejection returns the reason.
func cantonGoGovernanceOracle(payload []byte) (*cantonExpectedGovernance, string) {
	if len(payload) < 35 {
		return nil, "go oracle: shorter than the 35-byte governance header"
	}
	chain := binary.BigEndian.Uint16(payload[33:35])
	reproduces := func(serialize func() ([]byte, error)) string {
		serialized, err := serialize()
		if err != nil {
			return "go oracle: Serialize error: " + err.Error()
		}
		if !bytes.Equal(serialized, payload) {
			return "go oracle: Serialize of the fields differs from the packet"
		}
		return ""
	}
	twoTo63 := new(big.Int).Lsh(big.NewInt(1), 63)
	amountFitsDamlInt := func(amount *uint256.Int) bool { return amount.ToBig().Cmp(twoTo63) < 0 }
	switch payload[32] {
	case byte(ActionContractUpgrade):
		if len(payload) < 67 {
			return nil, "go oracle: ContractUpgrade shorter than 67 bytes"
		}
		var newContract Address
		copy(newContract[:], payload[35:67])
		if reason := reproduces(BodyContractUpgrade{ChainID: ChainID(chain), NewContract: newContract}.Serialize); reason != "" {
			return nil, reason
		}
		return &cantonExpectedGovernance{Action: "ContractUpgrade", Chain: int(chain), NewContract: hex.EncodeToString(newContract[:])}, ""
	case byte(ActionGuardianSetUpdate):
		if len(payload) < 40 {
			return nil, "go oracle: GuardianSetUpdate shorter than 40 bytes"
		}
		keyCount := int(payload[39])
		if len(payload) < 40+20*keyCount {
			return nil, "go oracle: GuardianSetUpdate shorter than its key count"
		}
		keys := make([]ethcommon.Address, keyCount)
		keyHexes := make([]string, keyCount)
		for position := range keys {
			copy(keys[position][:], payload[40+20*position:60+20*position])
			keyHexes[position] = hex.EncodeToString(keys[position][:])
		}
		newIndex := binary.BigEndian.Uint32(payload[35:39])
		if reason := reproduces(BodyGuardianSetUpdate{Keys: keys, NewIndex: newIndex}.Serialize); reason != "" {
			return nil, reason
		}
		return &cantonExpectedGovernance{Action: "GuardianSetUpgrade", Chain: int(chain), NewIndex: int64(newIndex), NewKeys: keyHexes}, ""
	case byte(ActionCoreSetMessageFee):
		if len(payload) < 67 {
			return nil, "go oracle: SetMessageFee shorter than 67 bytes"
		}
		fee := new(uint256.Int).SetBytes(payload[35:67])
		if reason := reproduces(BodyCoreBridgeSetMessageFee{ChainID: ChainID(chain), MessageFee: fee}.Serialize); reason != "" {
			return nil, reason
		}
		if !amountFitsDamlInt(fee) {
			return nil, "go oracle: Serialize reproduces the packet; fee >= 2^63 (Daml Int range)"
		}
		return &cantonExpectedGovernance{Action: "SetMessageFee", Chain: int(chain), AmountString: fee.ToBig().String()}, ""
	case byte(ActionCoreTransferFees):
		if len(payload) < 99 {
			return nil, "go oracle: TransferFees shorter than 99 bytes"
		}
		amount := new(uint256.Int).SetBytes(payload[35:67])
		var recipient Address
		copy(recipient[:], payload[67:99])
		if reason := reproduces(BodyCoreBridgeTransferFees{ChainID: ChainID(chain), Amount: amount, Recipient: recipient}.Serialize); reason != "" {
			return nil, reason
		}
		if !amountFitsDamlInt(amount) {
			return nil, "go oracle: Serialize reproduces the packet; amount >= 2^63 (Daml Int range)"
		}
		return &cantonExpectedGovernance{Action: "TransferFees", Chain: int(chain), AmountString: amount.ToBig().String(),
			Recipient: hex.EncodeToString(recipient[:])}, ""
	default:
		return nil, fmt.Sprintf("go oracle: action %d has no payloads.go core serializer", payload[32])
	}
}

func cantonBuildGovernanceVectors(t *testing.T) []cantonGovernanceVector {
	var vectors []cantonGovernanceVector
	// accept: the oracle must reproduce the packet with exactly these fields.
	accept := func(name string, payload []byte, expected cantonExpectedGovernance) {
		oracleExpected, reason := cantonGoGovernanceOracle(payload)
		if oracleExpected == nil || !reflect.DeepEqual(*oracleExpected, expected) {
			t.Fatalf("%s: go oracle disagrees with the accept expectation: %+v %s", name, oracleExpected, reason)
		}
		vectors = append(vectors, cantonGovernanceVector{Name: name, Hex: hex.EncodeToString(payload),
			Source: cantonSourceGoSerializer, Expected: &expected})
	}
	// reject: a Go-serialized packet, mutated; the oracle must refuse it, and its reason is the source.
	reject := func(name string, payload []byte) {
		oracleExpected, reason := cantonGoGovernanceOracle(payload)
		if oracleExpected != nil {
			t.Fatalf("%s: go oracle accepts a reject vector: %+v", name, oracleExpected)
		}
		vectors = append(vectors, cantonGovernanceVector{Name: name, Hex: hex.EncodeToString(payload), Source: reason})
	}
	// fromOracle: the oracle decides the expected outcome.
	fromOracle := func(name string, payload []byte) {
		oracleExpected, reason := cantonGoGovernanceOracle(payload)
		if oracleExpected == nil {
			vectors = append(vectors, cantonGovernanceVector{Name: name, Hex: hex.EncodeToString(payload), Source: reason})
			return
		}
		vectors = append(vectors, cantonGovernanceVector{Name: name, Hex: hex.EncodeToString(payload),
			Source: cantonSourceGoSerializer, Expected: oracleExpected})
	}
	// divergence: Daml accepts a packet that no Go Serialize call produces (FINDINGS D-5, D-6).
	divergence := func(name string, payload []byte, finding string, expected cantonExpectedGovernance) {
		if oracleExpected, _ := cantonGoGovernanceOracle(payload); oracleExpected != nil {
			t.Fatalf("%s: go oracle accepts a documented divergence: %+v", name, oracleExpected)
		}
		vectors = append(vectors, cantonGovernanceVector{Name: name, Hex: hex.EncodeToString(payload),
			Source: cantonSourceDivergence + finding, Expected: &expected})
	}
	extend := func(payload []byte, extraBytes int) []byte {
		return append(append([]byte{}, payload...), make([]byte, extraBytes)...)
	}

	// ContractUpgrade.
	newContract := cantonAddress("newContract")
	contractUpgrade := cantonSerialize(t, BodyContractUpgrade{ChainID: 0x1234, NewContract: newContract}.Serialize)
	accept("ContractUpgrade valid", contractUpgrade, cantonExpectedGovernance{Action: "ContractUpgrade", Chain: 0x1234,
		NewContract: hex.EncodeToString(newContract[:])})
	reject("ContractUpgrade length -1", contractUpgrade[:len(contractUpgrade)-1])
	reject("ContractUpgrade length +1", extend(contractUpgrade, 1))
	wrongModule := append([]byte{}, contractUpgrade...)
	wrongModule[31] = 0x66 // "Corf"
	reject("ContractUpgrade wrong module Corf", wrongModule)
	tokenBridgeModule, err := LeftPadBytes("TokenBridge", 32)
	if err != nil {
		t.Fatal(err)
	}
	reject("ContractUpgrade TokenBridge module", append(cantonHeader(tokenBridgeModule.Bytes(), 1, 0x1234), newContract[:]...))
	unpaddedModule := append([]byte{}, contractUpgrade...)
	unpaddedModule[0] = 1
	reject("ContractUpgrade module nonzero padding", unpaddedModule)

	// Header only and short packets.
	reject("empty packet", []byte{})
	reject("34-byte packet", contractUpgrade[:34])
	reject("header only action 1", contractUpgrade[:35])
	for _, unknownAction := range []byte{0, 5, 255} {
		reject(fmt.Sprintf("unknown action %d (67 bytes)", unknownAction),
			append(cantonHeader(CoreModule, unknownAction, 0), newContract[:]...))
		reject(fmt.Sprintf("unknown action %d header only", unknownAction),
			cantonHeader(CoreModule, unknownAction, 0))
	}

	// GuardianSetUpdate.
	for _, keyCount := range []int{0, 1, 19, 255} {
		keys := make([]ethcommon.Address, keyCount)
		keyHexes := make([]string, keyCount)
		for position := range keys {
			copy(keys[position][:], cantonDeterministicBytes(fmt.Sprintf("key/%d/%d", keyCount, position), 20))
			keyHexes[position] = hex.EncodeToString(keys[position][:])
		}
		newIndex := uint32(math.MaxUint32 - keyCount)
		guardianSetUpdate := cantonSerialize(t, BodyGuardianSetUpdate{Keys: keys, NewIndex: newIndex}.Serialize)
		name := fmt.Sprintf("GuardianSetUpdate keys=%d", keyCount)
		accept(name+" valid", guardianSetUpdate, cantonExpectedGovernance{Action: "GuardianSetUpgrade", Chain: 0,
			NewIndex: int64(newIndex), NewKeys: keyHexes})
		reject(name+" length -1", guardianSetUpdate[:len(guardianSetUpdate)-1])
		reject(name+" length +1", extend(guardianSetUpdate, 1))
		reject(name+" length +20 (extra key)", extend(guardianSetUpdate, 20))
		if keyCount > 0 {
			reject(name+" length -20 (missing key)", guardianSetUpdate[:len(guardianSetUpdate)-20])
		}
		if keyCount == 1 {
			withChain := append([]byte{}, guardianSetUpdate...)
			binary.BigEndian.PutUint16(withChain[33:35], 0xbeef)
			divergence(name+" nonzero chain 0xbeef", withChain, "D-5 Go writes target chain 0",
				cantonExpectedGovernance{Action: "GuardianSetUpgrade", Chain: 0xbeef, NewIndex: int64(newIndex), NewKeys: keyHexes})
		}
		if keyCount == 19 {
			countPlusOne := append([]byte{}, guardianSetUpdate...)
			countPlusOne[39]++
			reject(name+" count byte +1", countPlusOne)
			countMinusOne := append([]byte{}, guardianSetUpdate...)
			countMinusOne[39]--
			reject(name+" count byte -1", countMinusOne)
		}
	}
	gsuNoCount := cantonHeader(CoreModule, 2, 0)
	reject("GuardianSetUpdate 39 bytes (no count)", append(gsuNoCount, 0, 0, 0, 1))
	fromOracle("ContractUpgrade action byte set to 3 (SetMessageFee layout)", func() []byte {
		mutated := append([]byte{}, contractUpgrade...)
		mutated[32] = byte(ActionCoreSetMessageFee)
		return mutated
	}())

	// SetMessageFee and TransferFees amounts.
	twoTo63 := new(big.Int).Lsh(big.NewInt(1), 63)
	amountCases := []struct {
		name     string
		amount   *big.Int
		accepted bool
	}{
		{"0", big.NewInt(0), true},
		{"1", big.NewInt(1), true},
		{"2^63-1", new(big.Int).Sub(twoTo63, big.NewInt(1)), true},
		{"2^63", twoTo63, false},
		{"2^64", new(big.Int).Lsh(big.NewInt(1), 64), false},
		{"2^255", new(big.Int).Lsh(big.NewInt(1), 255), false},
		{"2^256-1", new(big.Int).Sub(new(big.Int).Lsh(big.NewInt(1), 256), big.NewInt(1)), false},
	}
	recipient := cantonAddress("recipient")
	for _, amountCase := range amountCases {
		amount, overflow := uint256.FromBig(amountCase.amount)
		if overflow {
			t.Fatalf("amount %s overflows uint256", amountCase.name)
		}
		setMessageFee := cantonSerialize(t, BodyCoreBridgeSetMessageFee{ChainID: 0x0042, MessageFee: amount}.Serialize)
		transferFees := cantonSerialize(t, BodyCoreBridgeTransferFees{ChainID: 0, Amount: amount, Recipient: recipient}.Serialize)
		if amountCase.accepted {
			accept("SetMessageFee fee="+amountCase.name, setMessageFee, cantonExpectedGovernance{Action: "SetMessageFee",
				Chain: 0x0042, AmountString: amountCase.amount.String()})
			accept("TransferFees amount="+amountCase.name, transferFees, cantonExpectedGovernance{Action: "TransferFees",
				Chain: 0, AmountString: amountCase.amount.String(), Recipient: hex.EncodeToString(recipient[:])})
		} else {
			reject("SetMessageFee fee="+amountCase.name, setMessageFee)
			reject("TransferFees amount="+amountCase.name, transferFees)
		}
		if amountCase.name == "1" {
			reject("SetMessageFee length -1", setMessageFee[:len(setMessageFee)-1])
			reject("SetMessageFee length +1", extend(setMessageFee, 1))
			reject("TransferFees length -1", transferFees[:len(transferFees)-1])
			reject("TransferFees length +1", extend(transferFees, 1))
			wrongModuleFee := append([]byte{}, setMessageFee...)
			wrongModuleFee[28] = 0x63 // "core"
			reject("SetMessageFee wrong module core", wrongModuleFee)
		}
	}

	// TransferFees zero recipient: Go Serialize refuses; parseGovernance accepts (State.daml owns recipient rules).
	zeroRecipientPayload := append(cantonHeader(CoreModule, 4, 0), make([]byte, 64)...)
	zeroRecipientPayload[35+31] = 5
	if _, err := (BodyCoreBridgeTransferFees{ChainID: 0, Amount: uint256.NewInt(5), Recipient: Address{}}).Serialize(); err == nil {
		t.Fatal("Go TransferFees Serialize accepted a zero recipient")
	}
	divergence("TransferFees zero recipient (Go Serialize refuses)", zeroRecipientPayload,
		"D-5 Go refuses a zero recipient", cantonExpectedGovernance{Action: "TransferFees", Chain: 0, AmountString: "5",
			Recipient: strings.Repeat("00", 32)})

	// CosmWasm layout chains: Go writes recipient ‖ amount; Daml reads amount ‖ recipient.
	for _, chain := range []ChainID{ChainIDTerra2, ChainIDInjective, ChainIDSei} {
		cosmWasmRecipient := cantonAddress(fmt.Sprintf("cosmwasm/%d", chain))
		cosmWasmPayload := cantonSerialize(t, BodyCoreBridgeTransferFees{ChainID: chain, Amount: uint256.NewInt(77),
			Recipient: cosmWasmRecipient}.Serialize)
		reject(fmt.Sprintf("TransferFees CosmWasm layout chain %d (recipient read as amount)", chain), cosmWasmPayload)
	}
	smallRecipient := Address{}
	smallRecipient[31] = 9
	cosmWasmSmall := cantonSerialize(t, BodyCoreBridgeTransferFees{ChainID: ChainIDSei, Amount: uint256.NewInt(77),
		Recipient: smallRecipient}.Serialize)
	amountAsRecipient := make([]byte, 32)
	amountAsRecipient[31] = 77
	divergence("TransferFees CosmWasm layout chain 32 small recipient (fields swapped)", cosmWasmSmall,
		"D-6 spec-layout reading of Go CosmWasm-layout bytes", cantonExpectedGovernance{Action: "TransferFees",
			Chain: int(ChainIDSei), AmountString: "9", Recipient: hex.EncodeToString(amountAsRecipient)})
	return vectors
}

func cantonDamlText(text string) string {
	return "\"" + strings.ReplaceAll(strings.ReplaceAll(text, "\\", "\\\\"), "\"", "\\\"") + "\""
}

func cantonDamlOptional(present bool, body string) string {
	if !present {
		return "None"
	}
	return "Some (" + body + ")"
}

func cantonRenderDaml(vaaVectors []cantonVaaVector, governanceVectors []cantonGovernanceVector) string {
	var out bytes.Buffer
	out.WriteString("-- | GENERATED by sdk/vaa/canton_differential_vectors_test.go. Do not edit.\n")
	out.WriteString("module Differential.Vectors where\n\nimport Differential.Types\n\n")
	out.WriteString("vaaVectors : [VaaVector]\nvaaVectors =\n")
	for position, vector := range vaaVectors {
		separator := "  ,"
		if position == 0 {
			separator = "  ["
		}
		expected := ""
		if vector.Expected != nil {
			expectedVaa := vector.Expected
			signatureTexts := make([]string, len(expectedVaa.Signatures))
			for signaturePosition, signature := range expectedVaa.Signatures {
				signatureTexts[signaturePosition] = fmt.Sprintf("(ExpectedSignature with guardianIndex = %d; r = %s; s = %s; v = %d)", signature.GuardianIndex,
					cantonDamlText(signature.RHex), cantonDamlText(signature.SHex), signature.V)
			}
			expected = fmt.Sprintf("ExpectedVaa with version = %d; guardianSetIndex = %d; signatures = [%s]; timestamp = %d; "+
				"nonce = %d; emitterChain = %d; emitterAddress = %s; sequence = %s; consistencyLevel = %d; payload = %s; "+
				"body = %s; hash = %s",
				expectedVaa.Version, expectedVaa.GuardianSetIndex, strings.Join(signatureTexts, ", "), expectedVaa.Timestamp,
				expectedVaa.Nonce, expectedVaa.EmitterChain, cantonDamlText(expectedVaa.EmitterAddress),
				cantonDamlText(expectedVaa.SequenceHex), expectedVaa.ConsistencyLevel, cantonDamlText(expectedVaa.PayloadHex),
				cantonDamlText(expectedVaa.BodyHex), cantonDamlText(expectedVaa.HashHex))
		}
		fmt.Fprintf(&out, "%s VaaVector with name = %s; hexText = %s; expected = %s\n", separator, cantonDamlText(vector.Name), cantonDamlText(vector.Hex),
			cantonDamlOptional(vector.Expected != nil, expected))
	}
	out.WriteString("  ]\n\ngovernanceVectors : [GovernanceVector]\ngovernanceVectors =\n")
	for position, vector := range governanceVectors {
		separator := "  ,"
		if position == 0 {
			separator = "  ["
		}
		expected := ""
		if governance := vector.Expected; governance != nil {
			switch governance.Action {
			case "ContractUpgrade":
				expected = fmt.Sprintf("ExpectedContractUpgrade with chain = %d; newContract = %s", governance.Chain, cantonDamlText(governance.NewContract))
			case "GuardianSetUpgrade":
				keyTexts := make([]string, len(governance.NewKeys))
				for keyPosition, key := range governance.NewKeys {
					keyTexts[keyPosition] = cantonDamlText(key)
				}
				expected = fmt.Sprintf("ExpectedGuardianSetUpgrade with chain = %d; newIndex = %d; newKeys = [%s]", governance.Chain, governance.NewIndex,
					strings.Join(keyTexts, ", "))
			case "SetMessageFee":
				expected = fmt.Sprintf("ExpectedSetMessageFee with chain = %d; fee = %s", governance.Chain, governance.AmountString)
			case "TransferFees":
				expected = fmt.Sprintf("ExpectedTransferFees with chain = %d; amount = %s; recipient = %s", governance.Chain, governance.AmountString,
					cantonDamlText(governance.Recipient))
			default:
				panic("unknown governance action " + governance.Action)
			}
		}
		fmt.Fprintf(&out, "%s GovernanceVector with name = %s; hexText = %s; expected = %s\n", separator, cantonDamlText(vector.Name), cantonDamlText(vector.Hex),
			cantonDamlOptional(vector.Expected != nil, expected))
	}
	out.WriteString("  ]\n")
	return out.String()
}

func TestCantonDifferentialVectors(t *testing.T) {
	outputDirectory := os.Getenv("CANTON_DIFF_OUT")
	if outputDirectory == "" {
		t.Skip("CANTON_DIFF_OUT not set")
	}
	vaaVectors := cantonBuildVaaVectors(t)
	governanceVectors := cantonBuildGovernanceVectors(t)

	vectorsJson, err := json.MarshalIndent(struct {
		Vaa        []cantonVaaVector        `json:"vaa"`
		Governance []cantonGovernanceVector `json:"governance"`
	}{vaaVectors, governanceVectors}, "", "  ")
	if err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(outputDirectory, "vectors.json"), append(vectorsJson, '\n'), 0o644); err != nil {
		t.Fatal(err)
	}
	damlPath := filepath.Join(outputDirectory, "daml", "daml", "Differential", "Vectors.daml")
	if err := os.MkdirAll(filepath.Dir(damlPath), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(damlPath, []byte(cantonRenderDaml(vaaVectors, governanceVectors)), 0o644); err != nil {
		t.Fatal(err)
	}

	countAccepted := func(total int, isAccepted func(int) bool) int {
		accepted := 0
		for position := 0; position < total; position++ {
			if isAccepted(position) {
				accepted++
			}
		}
		return accepted
	}
	vaaAccepted := countAccepted(len(vaaVectors), func(position int) bool { return vaaVectors[position].Expected != nil })
	governanceAccepted := countAccepted(len(governanceVectors), func(position int) bool { return governanceVectors[position].Expected != nil })
	t.Logf("vaa vectors: %d (%d accept, %d reject); governance vectors: %d (%d accept, %d reject)",
		len(vaaVectors), vaaAccepted, len(vaaVectors)-vaaAccepted,
		len(governanceVectors), governanceAccepted, len(governanceVectors)-governanceAccepted)
}

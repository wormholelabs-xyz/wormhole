package main

import (
	"encoding/binary"
	"encoding/hex"
	"fmt"
	"math"
	"regexp"
	"unicode/utf8"

	ethcrypto "github.com/ethereum/go-ethereum/crypto"
)

// Wire layouts match Wormhole.Ntt.Payload in the canton/ntt package of the NTT repository.
var (
	nativeTokenTransferPrefix = []byte{0x99, 0x4e, 0x54, 0x54}
	wormholeTransceiverPrefix = []byte{0x99, 0x45, 0xff, 0x10}
)

// nttGovernanceModule is ASCII "Ntt" left-padded to 32 bytes (Wormhole.Ntt.Payload.nttGovernanceModule).
var nttGovernanceModule = [32]byte{29: 'N', 30: 't', 31: 't'}

const (
	nttGovernanceAcceptAdminAction = 1
	// module(32) ‖ action(1) ‖ chain(2) ‖ managerAddress(32) ‖ configEpoch(8).
	nttGovernanceAcceptAdminPayloadLength = 75
	nttGovernanceSetPausedAction          = 5
	// The accept-admin layout ‖ newPaused(1).
	nttGovernanceSetPausedPayloadLength     = 76
	nttGovernanceProposeAdminTransferAction = 6
	// The accept-admin layout ‖ partyLength(2), before the party id bytes.
	nttGovernanceProposeAdminTransferFixedLength = 77
	// Wormhole.Ntt.Payload.minGovernancePartyIdBytes and maxGovernancePartyIdBytes.
	minGovernancePartyIDBytes = 1
	maxGovernancePartyIDBytes = 255
)

// governancePartyID is a party id that Wormhole.Ntt.Payload.parseAsciiPartyId accepts by length and byte range.
// Construct it only with parseGovernancePartyID. Daml partyFromText can still reject an id that this parser accepts.
type governancePartyID struct {
	text string
}

func parseGovernancePartyID(partyText string) (governancePartyID, error) {
	if len(partyText) < minGovernancePartyIDBytes || len(partyText) > maxGovernancePartyIDBytes {
		return governancePartyID{}, fmt.Errorf("party id length %d is outside %d to %d", len(partyText), minGovernancePartyIDBytes, maxGovernancePartyIDBytes)
	}
	for byteOffset := 0; byteOffset < len(partyText); byteOffset++ {
		if partyText[byteOffset] >= utf8.RuneSelf {
			return governancePartyID{}, fmt.Errorf("byte %d of the party id is not ASCII", byteOffset)
		}
	}
	return governancePartyID{text: partyText}, nil
}

const (
	nttRecipientAddressTag = "wormhole:v1"
	nttInstrumentIDTag     = "wormhole:ntt-instrument:v1"
	nttInstrumentIDPrefix  = "wormhole-ntt:"
	maxTrimmedDecimals     = 8
)

var lowercaseBytes32Hex = regexp.MustCompile(`^[0-9a-f]{64}$`)

// nttTransfer is one inbound NTT transfer: the WormholeTransceiverMessage, its NttManagerMessage
// and its NativeTokenTransfer (no additional payload).
type nttTransfer struct {
	SourceManager    [32]byte
	RecipientManager [32]byte
	MessageID        [32]byte
	Sender           [32]byte
	TrimmedDecimals  uint8
	TrimmedAmount    uint64
	SourceToken      [32]byte
	RecipientAddress [32]byte
	RecipientChain   uint16
}

func parseBytes32Hex(hexText string) ([32]byte, error) {
	var address [32]byte
	if !lowercaseBytes32Hex.MatchString(hexText) {
		return address, fmt.Errorf("expected 32 bytes of lowercase hex, got %q", hexText)
	}
	decoded, err := hex.DecodeString(hexText)
	if err != nil {
		return address, err
	}
	copy(address[:], decoded)
	return address, nil
}

func appendUint16LengthPrefixed(buffer []byte, field []byte) []byte {
	if len(field) > math.MaxUint16 {
		panic("ntt: length-prefixed field exceeds uint16")
	}
	buffer = binary.BigEndian.AppendUint16(buffer, uint16(len(field))) // #nosec G115 -- checked above
	return append(buffer, field...)
}

func appendUint32LengthPrefixed(buffer []byte, field []byte) []byte {
	if len(field) > math.MaxUint32 {
		panic("ntt: length-prefixed field exceeds uint32")
	}
	buffer = binary.BigEndian.AppendUint32(buffer, uint32(len(field))) // #nosec G115 -- checked above
	return append(buffer, field...)
}

func encodeNativeTokenTransfer(transfer nttTransfer) []byte {
	if transfer.TrimmedDecimals > maxTrimmedDecimals {
		panic("ntt: trimmed decimals exceed 8")
	}
	encoded := append([]byte{}, nativeTokenTransferPrefix...)
	encoded = append(encoded, transfer.TrimmedDecimals)
	encoded = binary.BigEndian.AppendUint64(encoded, transfer.TrimmedAmount)
	encoded = append(encoded, transfer.SourceToken[:]...)
	encoded = append(encoded, transfer.RecipientAddress[:]...)
	return binary.BigEndian.AppendUint16(encoded, transfer.RecipientChain)
}

func encodeNttManagerMessage(transfer nttTransfer) []byte {
	encoded := append([]byte{}, transfer.MessageID[:]...)
	encoded = append(encoded, transfer.Sender[:]...)
	return appendUint16LengthPrefixed(encoded, encodeNativeTokenTransfer(transfer))
}

func encodeWormholeTransceiverMessage(transfer nttTransfer) []byte {
	encoded := append([]byte{}, wormholeTransceiverPrefix...)
	encoded = append(encoded, transfer.SourceManager[:]...)
	encoded = append(encoded, transfer.RecipientManager[:]...)
	encoded = appendUint16LengthPrefixed(encoded, encodeNttManagerMessage(transfer))
	return appendUint16LengthPrefixed(encoded, nil)
}

// nttRecipientAddressForPartyText is Wormhole.Ntt.Manager.recipientAddressFromText.
func nttRecipientAddressForPartyText(partyText string) []byte {
	preimage := appendUint32LengthPrefixed([]byte(nttRecipientAddressTag), []byte(partyText))
	return ethcrypto.Keccak256(preimage)
}

// nttInstrumentIDForAdminText is Wormhole.Ntt.Manager.nttInstrumentIdFromText.
func nttInstrumentIDForAdminText(adminPartyText string, instrumentNonce uint64) string {
	preimage := appendUint32LengthPrefixed([]byte(nttInstrumentIDTag), []byte(adminPartyText))
	preimage = binary.BigEndian.AppendUint64(preimage, instrumentNonce)
	return nttInstrumentIDPrefix + hex.EncodeToString(ethcrypto.Keccak256(preimage))
}

// encodeNttManagerGovernanceHeader is module ‖ action ‖ chain ‖ managerAddress ‖ configEpoch, shared by actions 1, 5 and 6.
func encodeNttManagerGovernanceHeader(action byte, chain uint16, managerAddress [32]byte, configEpoch uint64) []byte {
	encoded := append([]byte{}, nttGovernanceModule[:]...)
	encoded = append(encoded, action)
	encoded = binary.BigEndian.AppendUint16(encoded, chain)
	encoded = append(encoded, managerAddress[:]...)
	encoded = binary.BigEndian.AppendUint64(encoded, configEpoch)
	if len(encoded) != nttGovernanceAcceptAdminPayloadLength {
		panic("ntt: manager governance header is not 75 bytes")
	}
	return encoded
}

// encodeNttAcceptAdminToGovernance is the AcceptAdminToGovernance case of Wormhole.Ntt.Payload.encodeNttGovernance.
func encodeNttAcceptAdminToGovernance(chain uint16, managerAddress [32]byte, configEpoch uint64) []byte {
	return encodeNttManagerGovernanceHeader(nttGovernanceAcceptAdminAction, chain, managerAddress, configEpoch)
}

// encodeNttSetPausedByGovernance is the SetPausedByGovernance case of Wormhole.Ntt.Payload.encodeNttGovernance.
func encodeNttSetPausedByGovernance(chain uint16, managerAddress [32]byte, configEpoch uint64, newPaused bool) []byte {
	newPausedByte := byte(0)
	if newPaused {
		newPausedByte = 1
	}
	encoded := append(encodeNttManagerGovernanceHeader(nttGovernanceSetPausedAction, chain, managerAddress, configEpoch), newPausedByte)
	if len(encoded) != nttGovernanceSetPausedPayloadLength {
		panic("ntt: set-paused payload is not 76 bytes")
	}
	return encoded
}

// encodeNttProposeAdminTransferByGovernance is the ProposeAdminTransferByGovernance case of
// Wormhole.Ntt.Payload.encodeNttGovernance.
func encodeNttProposeAdminTransferByGovernance(chain uint16, managerAddress [32]byte, configEpoch uint64, newAdmin governancePartyID) []byte {
	if len(newAdmin.text) < minGovernancePartyIDBytes || len(newAdmin.text) > maxGovernancePartyIDBytes {
		panic("ntt: governance party id length outside 1 to 255")
	}
	encoded := encodeNttManagerGovernanceHeader(nttGovernanceProposeAdminTransferAction, chain, managerAddress, configEpoch)
	encoded = appendUint16LengthPrefixed(encoded, []byte(newAdmin.text))
	if len(encoded) != nttGovernanceProposeAdminTransferFixedLength+len(newAdmin.text) {
		panic("ntt: propose-admin payload length is not 77 plus the party id")
	}
	return encoded
}

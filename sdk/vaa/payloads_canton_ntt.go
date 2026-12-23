package vaa

// Canton NTT governance payloads. The Canton NTT package parses them in
// Wormhole.Ntt.Payload (NTT repository, canton/ntt/daml/Wormhole/Ntt/Payload.daml).
// Every payload is module(32) ‖ action(1) ‖ chain(2) ‖ action fields, the
// layout of serializeBridgeGovernanceVaa.

import (
	"bytes"
	"encoding/binary"
	"fmt"
	"unicode/utf8"

	"github.com/ethereum/go-ethereum/crypto"
)

// CantonNttGovernanceModule is "Ntt" left-padded to 32 bytes (nttGovernanceModule in Wormhole.Ntt.Payload).
var CantonNttGovernanceModule = [32]byte{29: 'N', 30: 't', 31: 't'}
var CantonNttGovernanceModuleStr = string(CantonNttGovernanceModule[:])

// Canton NTT governance actions (Wormhole.Ntt.Payload).
var (
	CantonNttActionAcceptAdminToGovernance          GovernanceAction = 1
	CantonNttActionRegisterBurnMintManager          GovernanceAction = 2
	CantonNttActionRotateToCanonicalFactory         GovernanceAction = 3
	CantonNttActionSetPeerByGovernance              GovernanceAction = 4
	CantonNttActionSetPausedByGovernance            GovernanceAction = 5
	CantonNttActionProposeAdminTransferByGovernance GovernanceAction = 6
)

const (
	// CantonNttMaxTokenDecimals is the largest token decimals of a Canton NTT deployment (a Daml Decimal).
	CantonNttMaxTokenDecimals = 10
	// CantonNttMaxPartyIDBytes bounds the party id of ProposeAdminTransferByGovernance.
	CantonNttMaxPartyIDBytes = 255
	// CantonNttRegistrationBindingTag is the domain tag of the registration binding (nttRegistrationBindingTag).
	CantonNttRegistrationBindingTag = "wormhole:ntt-registration:v2"
)

type (
	// CantonNttManagerTarget is the manager a governance action applies to, and the
	// manager configEpoch that the guardians vetted.
	CantonNttManagerTarget struct {
		ManagerAddress Address
		ConfigEpoch    uint64
	}

	// BodyCantonNttAcceptAdminToGovernance is action 1: the manager accepts guardianGovernance as its admin.
	BodyCantonNttAcceptAdminToGovernance struct {
		ChainID ChainID
		Target  CantonNttManagerTarget
	}

	// BodyCantonNttRegisterBurnMintManager is action 2: it registers a burn/mint deployment
	// of a guardianGovernance-minted token (NttGovernance.RegisterManagerByVaa).
	BodyCantonNttRegisterBurnMintManager struct {
		ChainID             ChainID
		RegistrationBinding [32]byte
		TokenDecimals       uint8
		// GuardianGovernanceIsInitialAdmin is the initialAdmin byte: false = 0 (the registering admin), true = 1.
		GuardianGovernanceIsInitialAdmin bool
	}

	// BodyCantonNttRotateToCanonicalFactory is action 3: the manager moves to the canonical CoinFactory.
	BodyCantonNttRotateToCanonicalFactory struct {
		ChainID ChainID
		Target  CantonNttManagerTarget
	}

	// BodyCantonNttSetPeerByGovernance is action 4: it sets a peer of a guardianGovernance-adminned manager.
	BodyCantonNttSetPeerByGovernance struct {
		ChainID                ChainID
		Target                 CantonNttManagerTarget
		PeerChain              ChainID
		PeerManagerAddress     Address
		PeerTransceiverAddress Address
		PeerDecimals           uint8
	}

	// BodyCantonNttSetPausedByGovernance is action 5: it pauses or unpauses a guardianGovernance-adminned manager.
	BodyCantonNttSetPausedByGovernance struct {
		ChainID ChainID
		Target  CantonNttManagerTarget
		Paused  bool
	}

	// BodyCantonNttProposeAdminTransferByGovernance is action 6: it proposes a new admin
	// for a guardianGovernance-adminned manager.
	BodyCantonNttProposeAdminTransferByGovernance struct {
		ChainID  ChainID
		Target   CantonNttManagerTarget
		NewAdmin string
	}
)

func (t CantonNttManagerTarget) bytes() []byte {
	buf := &bytes.Buffer{}
	buf.Write(t.ManagerAddress[:])
	MustWrite(buf, binary.BigEndian, t.ConfigEpoch)
	return buf.Bytes()
}

func boolByte(b bool) byte {
	if b {
		return 1
	}
	return 0
}

func (b BodyCantonNttAcceptAdminToGovernance) Serialize() ([]byte, error) {
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionAcceptAdminToGovernance, b.ChainID, b.Target.bytes())
}

func (b BodyCantonNttRegisterBurnMintManager) Serialize() ([]byte, error) {
	if b.TokenDecimals > CantonNttMaxTokenDecimals {
		return nil, fmt.Errorf("token decimals %d is above %d", b.TokenDecimals, CantonNttMaxTokenDecimals)
	}
	payload := &bytes.Buffer{}
	payload.Write(b.RegistrationBinding[:])
	payload.WriteByte(b.TokenDecimals)
	payload.WriteByte(boolByte(b.GuardianGovernanceIsInitialAdmin))
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionRegisterBurnMintManager, b.ChainID, payload.Bytes())
}

func (b BodyCantonNttRotateToCanonicalFactory) Serialize() ([]byte, error) {
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionRotateToCanonicalFactory, b.ChainID, b.Target.bytes())
}

func (b BodyCantonNttSetPeerByGovernance) Serialize() ([]byte, error) {
	payload := &bytes.Buffer{}
	payload.Write(b.Target.bytes())
	MustWrite(payload, binary.BigEndian, b.PeerChain)
	payload.Write(b.PeerManagerAddress[:])
	payload.Write(b.PeerTransceiverAddress[:])
	payload.WriteByte(b.PeerDecimals)
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionSetPeerByGovernance, b.ChainID, payload.Bytes())
}

func (b BodyCantonNttSetPausedByGovernance) Serialize() ([]byte, error) {
	payload := &bytes.Buffer{}
	payload.Write(b.Target.bytes())
	payload.WriteByte(boolByte(b.Paused))
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionSetPausedByGovernance, b.ChainID, payload.Bytes())
}

func (b BodyCantonNttProposeAdminTransferByGovernance) Serialize() ([]byte, error) {
	if len(b.NewAdmin) < 1 || len(b.NewAdmin) > CantonNttMaxPartyIDBytes {
		return nil, fmt.Errorf("new admin party id is %d bytes, not 1 to %d", len(b.NewAdmin), CantonNttMaxPartyIDBytes)
	}
	for i := 0; i < len(b.NewAdmin); i++ {
		if b.NewAdmin[i] >= utf8.RuneSelf {
			return nil, fmt.Errorf("byte %d of the new admin party id is not ASCII", i)
		}
	}
	payload := &bytes.Buffer{}
	payload.Write(b.Target.bytes())
	MustWrite(payload, binary.BigEndian, uint16(len(b.NewAdmin))) // #nosec G115 -- bounded to 255 above
	payload.WriteString(b.NewAdmin)
	return serializeBridgeGovernanceVaa(CantonNttGovernanceModuleStr, CantonNttActionProposeAdminTransferByGovernance, b.ChainID, payload.Bytes())
}

// CantonNttRegistrationBinding is nttRegistrationBindingFromText of Wormhole.Ntt.Manager:
// keccak256(tag ‖ rootIdentity ‖ lp(utf8 guardianGovernance) ‖ lp(utf8 admin) ‖ uint64 nonce),
// lp being a 4-byte big-endian length prefix.
func CantonNttRegistrationBinding(rootIdentity [32]byte, guardianGovernance string, admin string, instrumentNonce uint64) [32]byte {
	preimage := &bytes.Buffer{}
	preimage.WriteString(CantonNttRegistrationBindingTag)
	preimage.Write(rootIdentity[:])
	for _, party := range []string{guardianGovernance, admin} {
		MustWrite(preimage, binary.BigEndian, uint32(len(party))) // #nosec G115 -- a party id is far below 2^32 bytes
		preimage.WriteString(party)
	}
	MustWrite(preimage, binary.BigEndian, instrumentNonce)
	var binding [32]byte
	copy(binding[:], crypto.Keccak256(preimage.Bytes()))
	return binding
}

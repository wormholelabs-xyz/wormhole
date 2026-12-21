package adminrpc

// Governance VAAs of the Canton NTT governance module ("Ntt", Wormhole.Ntt.Payload in the
// NTT repository). Every action targets chain 75. The checks here are the ones the Daml
// code makes on the payload, so that guardians never sign a VAA that the ledger rejects.

import (
	"encoding/hex"
	"errors"
	"fmt"
	"math"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

// parseCantonNttBytes32 decodes a 32-byte hex field. A zero value is refused: no field of
// these actions takes it.
func parseCantonNttBytes32(field string, value string) ([32]byte, error) {
	var out [32]byte
	decoded, err := hex.DecodeString(value)
	if err != nil {
		return out, fmt.Errorf("%s: invalid hex: %w", field, err)
	}
	if len(decoded) != len(out) {
		return out, fmt.Errorf("%s: %d bytes, expected %d", field, len(decoded), len(out))
	}
	copy(out[:], decoded)
	if out == ([32]byte{}) {
		return out, fmt.Errorf("%s: must be non-zero", field)
	}
	return out, nil
}

func parseCantonNttTarget(target *nodev1.CantonNttManagerTarget) (vaa.CantonNttManagerTarget, error) {
	if target == nil {
		return vaa.CantonNttManagerTarget{}, errors.New("target is required")
	}
	managerAddress, err := parseCantonNttBytes32("target.manager_address", target.ManagerAddress)
	if err != nil {
		return vaa.CantonNttManagerTarget{}, err
	}
	return vaa.CantonNttManagerTarget{ManagerAddress: managerAddress, ConfigEpoch: target.ConfigEpoch}, nil
}

func cantonNttGovernanceVaa(body []byte, err error, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	if err != nil {
		return nil, fmt.Errorf("failed to serialize governance body: %w", err)
	}
	return vaa.CreateGovernanceVAA(timestamp, nonce, sequence, guardianSetIndex, body), nil
}

func cantonNttAcceptAdminToGovernanceToVaa(req *nodev1.CantonNttAcceptAdminToGovernance, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	target, err := parseCantonNttTarget(req.Target)
	if err != nil {
		return nil, err
	}
	body, err := vaa.BodyCantonNttAcceptAdminToGovernance{ChainID: vaa.ChainIDCanton, Target: target}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

func cantonNttRegisterBurnMintManagerToVaa(req *nodev1.CantonNttRegisterBurnMintManager, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	rootIdentity, err := parseCantonNttBytes32("root_identity", req.RootIdentity)
	if err != nil {
		return nil, err
	}
	guardianGovernance, err := cantonclient.ParsePartyID(req.GuardianGovernance)
	if err != nil {
		return nil, fmt.Errorf("guardian_governance: %w", err)
	}
	admin, err := cantonclient.ParsePartyID(req.Admin)
	if err != nil {
		return nil, fmt.Errorf("admin: %w", err)
	}
	// guardianGovernance cannot pay the two core fees of a registration, so it is never the registering admin.
	if guardianGovernance.String() == admin.String() {
		return nil, errors.New("admin must not be guardian_governance")
	}
	statedBinding, err := parseCantonNttBytes32("registration_binding", req.RegistrationBinding)
	if err != nil {
		return nil, err
	}
	binding := vaa.CantonNttRegistrationBinding(rootIdentity, guardianGovernance.String(), admin.String(), req.InstrumentNonce)
	if binding != statedBinding {
		return nil, fmt.Errorf("registration_binding %s does not match %s, calculated from root_identity, guardian_governance, admin and instrument_nonce",
			req.RegistrationBinding, hex.EncodeToString(binding[:]))
	}
	if req.TokenDecimals > vaa.CantonNttMaxTokenDecimals {
		return nil, fmt.Errorf("token_decimals %d is above %d", req.TokenDecimals, vaa.CantonNttMaxTokenDecimals)
	}
	body, err := vaa.BodyCantonNttRegisterBurnMintManager{
		ChainID:                          vaa.ChainIDCanton,
		RegistrationBinding:              binding,
		TokenDecimals:                    uint8(req.TokenDecimals), // #nosec G115 -- bounded to 10 above
		GuardianGovernanceIsInitialAdmin: req.GuardianGovernanceIsInitialAdmin,
	}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

func cantonNttRotateToCanonicalFactoryToVaa(req *nodev1.CantonNttRotateToCanonicalFactory, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	target, err := parseCantonNttTarget(req.Target)
	if err != nil {
		return nil, err
	}
	body, err := vaa.BodyCantonNttRotateToCanonicalFactory{ChainID: vaa.ChainIDCanton, Target: target}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

func cantonNttSetPeerToVaa(req *nodev1.CantonNttSetPeer, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	target, err := parseCantonNttTarget(req.Target)
	if err != nil {
		return nil, err
	}
	if req.PeerChainId == 0 || req.PeerChainId > math.MaxUint16 {
		return nil, fmt.Errorf("peer_chain_id %d is not a positive uint16", req.PeerChainId)
	}
	if vaa.ChainID(req.PeerChainId) == vaa.ChainIDCanton {
		return nil, errors.New("peer_chain_id must not be Canton")
	}
	peerManagerAddress, err := parseCantonNttBytes32("peer_manager_address", req.PeerManagerAddress)
	if err != nil {
		return nil, err
	}
	peerTransceiverAddress, err := parseCantonNttBytes32("peer_transceiver_address", req.PeerTransceiverAddress)
	if err != nil {
		return nil, err
	}
	if req.PeerDecimals == 0 || req.PeerDecimals > math.MaxUint8 {
		return nil, fmt.Errorf("peer_decimals %d is not 1 to 255", req.PeerDecimals)
	}
	body, err := vaa.BodyCantonNttSetPeerByGovernance{
		ChainID:                vaa.ChainIDCanton,
		Target:                 target,
		PeerChain:              vaa.ChainID(req.PeerChainId), // #nosec G115 -- bounded to uint16 above
		PeerManagerAddress:     peerManagerAddress,
		PeerTransceiverAddress: peerTransceiverAddress,
		PeerDecimals:           uint8(req.PeerDecimals), // #nosec G115 -- bounded to uint8 above
	}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

func cantonNttSetPausedToVaa(req *nodev1.CantonNttSetPaused, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	target, err := parseCantonNttTarget(req.Target)
	if err != nil {
		return nil, err
	}
	body, err := vaa.BodyCantonNttSetPausedByGovernance{ChainID: vaa.ChainIDCanton, Target: target, Paused: req.Paused}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

func cantonNttProposeAdminTransferToVaa(req *nodev1.CantonNttProposeAdminTransfer, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	target, err := parseCantonNttTarget(req.Target)
	if err != nil {
		return nil, err
	}
	newAdmin, err := cantonclient.ParsePartyID(req.NewAdmin)
	if err != nil {
		return nil, fmt.Errorf("new_admin: %w", err)
	}
	body, err := vaa.BodyCantonNttProposeAdminTransferByGovernance{ChainID: vaa.ChainIDCanton, Target: target, NewAdmin: newAdmin.String()}.Serialize()
	return cantonNttGovernanceVaa(body, err, timestamp, guardianSetIndex, nonce, sequence)
}

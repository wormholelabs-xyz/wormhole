package adminrpc

// Governance messages for post-quantum signature schemes (whitepaper 0018).

import (
	"encoding/hex"
	"errors"
	"fmt"
	"math"
	"sort"
	"strings"
	"time"

	"github.com/certusone/wormhole/node/pkg/common"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

// schemeIDFromUint32 checks that a scheme ID from a governance message is a valid SchemeID.
func schemeIDFromUint32(id uint32) (vaa.SchemeID, error) {
	if id == 0 || id > math.MaxUint8 {
		return vaa.SchemeInvalid, fmt.Errorf("invalid scheme ID %d: must be in 1-255", id)
	}
	return vaa.SchemeID(id), nil // #nosec G115 -- checked above
}

// schemeKeyCommitment returns the commitment of a hex encoded public key of the given scheme.
func schemeKeyCommitment(scheme vaa.SchemeID, publicKey string) ([32]byte, error) {
	pk, err := hex.DecodeString(strings.TrimPrefix(publicKey, "0x"))
	if err != nil {
		return [32]byte{}, fmt.Errorf("invalid hex: %w", err)
	}
	switch scheme {
	case vaa.SchemeSecp256k1:
		c, err := vaa.Secp256k1Commitment(pk)
		if err != nil {
			return [32]byte{}, err
		}
		return c, nil
	case vaa.SchemeMLDSA44:
		if _, err := common.ParseMLDSA44PublicKey(pk, common.MLDSA44Commitment(pk)); err != nil {
			return [32]byte{}, err
		}
		return common.MLDSA44Commitment(pk), nil
	case vaa.SchemeInvalid:
	default:
	}
	return [32]byte{}, fmt.Errorf("unsupported scheme %s", scheme)
}

// adminGuardianSetUpgradeV2ToVAA converts a nodev1.GuardianSetUpgradeV2 message to its canonical VAA representation.
// Every guardian must have one key of each scheme in the upgrade, including secp256k1, which identifies guardians.
func adminGuardianSetUpgradeV2ToVAA(req *nodev1.GuardianSetUpgradeV2, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	if len(req.Guardians) == 0 {
		return nil, errors.New("empty guardian set specified")
	}
	if len(req.Guardians) > common.MaxGuardianCount {
		return nil, fmt.Errorf("too many guardians - %d, maximum is %d", len(req.Guardians), common.MaxGuardianCount)
	}

	commitments := map[vaa.SchemeID][][32]byte{}
	for i, g := range req.Guardians {
		seen := map[vaa.SchemeID]bool{}
		for _, k := range g.Keys {
			scheme, err := schemeIDFromUint32(k.SchemeId)
			if err != nil {
				return nil, fmt.Errorf("guardian %d (%s): %w", i, g.Name, err)
			}
			if seen[scheme] {
				return nil, fmt.Errorf("guardian %d (%s) has more than one %s key", i, g.Name, scheme)
			}
			seen[scheme] = true
			c, err := schemeKeyCommitment(scheme, k.PublicKey)
			if err != nil {
				return nil, fmt.Errorf("guardian %d (%s): invalid %s key: %w", i, g.Name, scheme, err)
			}
			for j, other := range commitments[scheme] {
				if other == c {
					return nil, fmt.Errorf("duplicate %s key at index %d (duplicate of %d): %s", scheme, i, j, g.Name)
				}
			}
			if len(commitments[scheme]) != i {
				return nil, fmt.Errorf("guardian %d (%s) has a %s key but an earlier guardian does not", i, g.Name, scheme)
			}
			commitments[scheme] = append(commitments[scheme], c)
		}
	}

	if len(commitments[vaa.SchemeSecp256k1]) == 0 {
		return nil, errors.New("every guardian must have a secp256k1 key")
	}
	schemes := make([]vaa.SchemeKeys, 0, len(commitments))
	for scheme, cs := range commitments {
		if len(cs) != len(req.Guardians) {
			return nil, fmt.Errorf("%d of %d guardians have a %s key", len(cs), len(req.Guardians), scheme)
		}
		schemes = append(schemes, vaa.SchemeKeys{SchemeID: scheme, Commitments: cs})
	}
	sort.Slice(schemes, func(i, j int) bool { return schemes[i].SchemeID < schemes[j].SchemeID })

	body, err := vaa.BodyGuardianSetUpgradeV2{
		NewIndex:     guardianSetIndex + 1,
		NumGuardians: uint8(len(req.Guardians)), // #nosec G115 -- checked against MaxGuardianCount
		Schemes:      schemes,
	}.Serialize()
	if err != nil {
		return nil, fmt.Errorf("failed to serialize governance body: %w", err)
	}
	return vaa.CreateGovernanceVAA(timestamp, nonce, sequence, guardianSetIndex, body), nil
}

// adminCoreBridgeSetVerificationPolicyToVAA converts a nodev1.CoreBridgeSetVerificationPolicy message to its
// canonical VAA representation.
func adminCoreBridgeSetVerificationPolicyToVAA(req *nodev1.CoreBridgeSetVerificationPolicy, timestamp time.Time, guardianSetIndex uint32, nonce uint32, sequence uint64) (*vaa.VAA, error) {
	if req.ChainId == 0 || req.ChainId > math.MaxUint16 {
		return nil, fmt.Errorf("invalid chain ID %d", req.ChainId)
	}
	accepted, err := schemesFromUint32s(req.AcceptedSchemes)
	if err != nil {
		return nil, fmt.Errorf("accepted schemes: %w", err)
	}
	required, err := schemesFromUint32s(req.RequiredSchemes)
	if err != nil {
		return nil, fmt.Errorf("required schemes: %w", err)
	}
	governanceRequired, err := schemesFromUint32s(req.GovernanceRequiredSchemes)
	if err != nil {
		return nil, fmt.Errorf("governance-required schemes: %w", err)
	}

	verifiers := make([]vaa.SchemeVerifier, 0, len(req.Verifiers))
	for _, v := range req.Verifiers {
		scheme, schemeErr := schemeIDFromUint32(v.SchemeId)
		if schemeErr != nil {
			return nil, fmt.Errorf("verifier: %w", schemeErr)
		}
		addr, addrErr := vaa.StringToAddress(strings.TrimPrefix(v.Address, "0x"))
		if addrErr != nil {
			return nil, fmt.Errorf("invalid %s verifier address: %w", scheme, addrErr)
		}
		verifiers = append(verifiers, vaa.SchemeVerifier{SchemeID: scheme, Verifier: addr})
	}
	sort.SliceStable(verifiers, func(i, j int) bool { return verifiers[i].SchemeID < verifiers[j].SchemeID })

	body, err := vaa.BodyCoreSetVerificationPolicy{
		ChainID:     vaa.ChainID(req.ChainId), // #nosec G115 -- checked above
		PolicyIndex: req.PolicyIndex,
		Accepted:           vaa.SchemeBitmap(accepted...),
		Required:           vaa.SchemeBitmap(required...),
		GovernanceRequired: vaa.SchemeBitmap(governanceRequired...),
		Verifiers:          verifiers,
	}.Serialize()
	if err != nil {
		return nil, fmt.Errorf("failed to serialize governance body: %w", err)
	}
	return vaa.CreateGovernanceVAA(timestamp, nonce, sequence, guardianSetIndex, body), nil
}

func schemesFromUint32s(ids []uint32) ([]vaa.SchemeID, error) {
	schemes := make([]vaa.SchemeID, 0, len(ids))
	for _, id := range ids {
		scheme, err := schemeIDFromUint32(id)
		if err != nil {
			return nil, err
		}
		schemes = append(schemes, scheme)
	}
	return schemes, nil
}

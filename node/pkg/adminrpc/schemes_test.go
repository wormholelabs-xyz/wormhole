package adminrpc

import (
	"encoding/hex"
	"testing"
	"time"

	"github.com/ethereum/go-ethereum/crypto"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
)

func TestGuardianSetUpgradeV2ToVAA(t *testing.T) {
	type guardian struct {
		secp  string
		mldsa string
		addr  [20]byte
		pq    [32]byte
	}
	guardians := make([]guardian, 2)
	for i := range guardians {
		k, err := crypto.GenerateKey()
		require.NoError(t, err)
		m, err := guardiansigner.GenerateMLDSA44Signer()
		require.NoError(t, err)
		guardians[i] = guardian{
			secp:  hex.EncodeToString(crypto.FromECDSAPub(&k.PublicKey)),
			mldsa: hex.EncodeToString(m.PublicKey()),
			addr:  crypto.PubkeyToAddress(k.PublicKey),
			pq:    m.Commitment(),
		}
	}
	msg := func(f func(i int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key) *nodev1.GovernanceMessage {
		req := &nodev1.GuardianSetUpgradeV2{}
		for i, g := range guardians {
			req.Guardians = append(req.Guardians, &nodev1.GuardianSetUpgradeV2_Guardian{Name: "g", Keys: f(i, g)})
		}
		return &nodev1.GovernanceMessage{Sequence: 1, Nonce: 1, Payload: &nodev1.GovernanceMessage_GuardianSetV2{GuardianSetV2: req}}
	}
	both := func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
		// Keys in descending scheme order are sorted.
		return []*nodev1.GuardianSetUpgradeV2_Key{{SchemeId: 2, PublicKey: g.mldsa}, {SchemeId: 1, PublicKey: "0x" + g.secp}}
	}

	v, err := GovMsgToVaa(msg(both), 4, time.Unix(1700000000, 0))
	require.NoError(t, err)
	body, err := vaa.DeserializeGuardianSetUpgradeV2(v.Payload)
	require.NoError(t, err)
	require.Equal(t, uint32(5), body.NewIndex)
	require.Equal(t, uint8(2), body.NumGuardians)
	require.Len(t, body.Schemes, 2)
	for i, g := range guardians {
		require.Equal(t, g.addr, [20]byte(vaa.AddressFromSecp256k1Commitment(body.Commitments(vaa.SchemeSecp256k1)[i])))
		require.Equal(t, g.pq, body.Commitments(vaa.SchemeMLDSA44)[i])
	}

	bad := map[string]func(i int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key{
		"no secp256k1": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return []*nodev1.GuardianSetUpgradeV2_Key{{SchemeId: 2, PublicKey: g.mldsa}}
		},
		"missing key": func(i int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			if i == 1 {
				return []*nodev1.GuardianSetUpgradeV2_Key{{SchemeId: 1, PublicKey: g.secp}}
			}
			return both(i, g)
		},
		"duplicate key": func(_ int, _ guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return both(0, guardians[0])
		},
		"two keys of one scheme": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return append(both(0, g), &nodev1.GuardianSetUpgradeV2_Key{SchemeId: 1, PublicKey: g.secp})
		},
		"invalid scheme": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return append(both(0, g), &nodev1.GuardianSetUpgradeV2_Key{SchemeId: 256, PublicKey: g.secp})
		},
		"unsupported scheme": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return append(both(0, g), &nodev1.GuardianSetUpgradeV2_Key{SchemeId: 3, PublicKey: g.secp})
		},
		"short ML-DSA-44 key": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return []*nodev1.GuardianSetUpgradeV2_Key{{SchemeId: 1, PublicKey: g.secp}, {SchemeId: 2, PublicKey: g.mldsa[:100]}}
		},
		"compressed secp256k1 key": func(_ int, g guardian) []*nodev1.GuardianSetUpgradeV2_Key {
			return []*nodev1.GuardianSetUpgradeV2_Key{{SchemeId: 1, PublicKey: g.secp[:66]}}
		},
	}
	for name, f := range bad {
		_, badErr := GovMsgToVaa(msg(f), 4, time.Unix(1700000000, 0))
		require.Error(t, badErr, name)
	}
	_, err = GovMsgToVaa(&nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_GuardianSetV2{GuardianSetV2: &nodev1.GuardianSetUpgradeV2{}}}, 4, time.Now())
	require.Error(t, err)
}

func TestCoreBridgeSetVerificationPolicyToVAA(t *testing.T) {
	verifier := "0x00000000000000000000000000000000000000000000000000000000000000ab"
	msg := func(p *nodev1.CoreBridgeSetVerificationPolicy) *nodev1.GovernanceMessage {
		return &nodev1.GovernanceMessage{Sequence: 1, Nonce: 1, Payload: &nodev1.GovernanceMessage_CoreBridgeSetVerificationPolicy{CoreBridgeSetVerificationPolicy: p}}
	}

	v, err := GovMsgToVaa(msg(&nodev1.CoreBridgeSetVerificationPolicy{
		ChainId:                   uint32(vaa.ChainIDSolana),
		PolicyIndex:               2,
		AcceptedSchemes:           []uint32{1, 2},
		RequiredSchemes:           []uint32{2},
		GovernanceRequiredSchemes: []uint32{1},
		Verifiers:                 []*nodev1.CoreBridgeSetVerificationPolicy_Verifier{{SchemeId: 2, Address: verifier}},
	}), 4, time.Unix(1700000000, 0))
	require.NoError(t, err)
	body, err := vaa.DeserializeCoreSetVerificationPolicy(v.Payload)
	require.NoError(t, err)
	require.Equal(t, vaa.ChainIDSolana, body.ChainID)
	require.Equal(t, uint64(2), body.PolicyIndex)
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1, vaa.SchemeMLDSA44}, vaa.SchemesFromBitmap(body.Accepted))
	require.Equal(t, []vaa.SchemeID{vaa.SchemeMLDSA44}, vaa.SchemesFromBitmap(body.Required))
	require.Equal(t, []vaa.SchemeID{vaa.SchemeSecp256k1}, vaa.SchemesFromBitmap(body.GovernanceRequired))
	require.Len(t, body.Verifiers, 1)
	require.Equal(t, byte(0xab), body.Verifiers[0].Verifier[31])

	for name, p := range map[string]*nodev1.CoreBridgeSetVerificationPolicy{
		"no chain":                       {AcceptedSchemes: []uint32{1}},
		"chain too large":                {ChainId: 1 << 16, AcceptedSchemes: []uint32{1}},
		"nothing accepted":               {ChainId: 1},
		"required unaccepted":            {ChainId: 1, AcceptedSchemes: []uint32{1}, RequiredSchemes: []uint32{2}},
		"governance-required unaccepted": {ChainId: 1, AcceptedSchemes: []uint32{1}, GovernanceRequiredSchemes: []uint32{2}},
		"invalid governance-required":    {ChainId: 1, AcceptedSchemes: []uint32{1}, GovernanceRequiredSchemes: []uint32{256}},
		"invalid scheme":                 {ChainId: 1, AcceptedSchemes: []uint32{0}},
		"bad verifier":                   {ChainId: 1, AcceptedSchemes: []uint32{2}, Verifiers: []*nodev1.CoreBridgeSetVerificationPolicy_Verifier{{SchemeId: 2, Address: "zz"}}},
		"duplicate verifier": {ChainId: 1, AcceptedSchemes: []uint32{2}, Verifiers: []*nodev1.CoreBridgeSetVerificationPolicy_Verifier{
			{SchemeId: 2, Address: verifier}, {SchemeId: 2, Address: verifier},
		}},
	} {
		_, err := GovMsgToVaa(msg(p), 4, time.Now())
		require.Error(t, err, name)
	}
}

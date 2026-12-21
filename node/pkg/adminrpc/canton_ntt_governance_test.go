package adminrpc

import (
	"encoding/hex"
	"fmt"
	"strings"
	"testing"

	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"google.golang.org/protobuf/encoding/prototext"
)

const (
	cantonNttTestModuleHex = "00000000000000000000000000000000000000000000000000000000004e7474"
	cantonNttTestGG        = "guardianGovernance::1220abababababababababababababababababababababababababababababababab"
	cantonNttTestAdmin     = "nttAdmin::1220cdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd"
	cantonNttTestManager   = "5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d"
	cantonNttTestRoot      = "0000000000000000000000000000000000000000000000000000000000000011"
)

func cantonNttTestBinding(t *testing.T) string {
	t.Helper()
	root, err := hex.DecodeString(cantonNttTestRoot)
	require.NoError(t, err)
	binding := vaa.CantonNttRegistrationBinding([32]byte(root), cantonNttTestGG, cantonNttTestAdmin, 3)
	return hex.EncodeToString(binding[:])
}

func cantonNttRequest(payload string) string {
	return fmt.Sprintf(`
		current_set_index: 4
		messages: {
			sequence: 4513077582118919631
			nonce: 2809988562
			%s
		}`, payload)
}

func cantonNttTarget(epoch uint64) string {
	return fmt.Sprintf(`target: { manager_address: %q config_epoch: %d }`, cantonNttTestManager, epoch)
}

func cantonNttRegister(binding string, decimals uint32, overrides string) string {
	fields := map[string]string{
		"root_identity":        fmt.Sprintf("root_identity: %q", cantonNttTestRoot),
		"guardian_governance":  fmt.Sprintf("guardian_governance: %q", cantonNttTestGG),
		"admin":                fmt.Sprintf("admin: %q", cantonNttTestAdmin),
		"registration_binding": fmt.Sprintf("registration_binding: %q", binding),
	}
	if overrides != "" {
		name := strings.SplitN(overrides, ":", 2)[0]
		fields[name] = overrides
	}
	return fmt.Sprintf(`canton_ntt_register_burn_mint_manager: { %s %s %s instrument_nonce: 3 %s token_decimals: %d guardian_governance_is_initial_admin: true }`,
		fields["root_identity"], fields["guardian_governance"], fields["admin"], fields["registration_binding"], decimals)
}

func TestCantonNttGovernanceMessages(t *testing.T) {
	binding := cantonNttTestBinding(t)
	head := func(action string) string { return cantonNttTestModuleHex + action + "004b" }

	tests := []struct {
		label      string
		payload    string
		errText    string
		payloadHex string
	}{
		{
			label:      "accept admin",
			payload:    `canton_ntt_accept_admin_to_governance: { ` + cantonNttTarget(7) + ` }`,
			payloadHex: head("01") + cantonNttTestManager + "0000000000000007",
		},
		{
			label:      "register burn/mint manager",
			payload:    cantonNttRegister(binding, 8, ""),
			payloadHex: head("02") + binding + "08" + "01",
		},
		{
			label:      "rotate to canonical factory",
			payload:    `canton_ntt_rotate_to_canonical_factory: { ` + cantonNttTarget(2) + ` }`,
			payloadHex: head("03") + cantonNttTestManager + "0000000000000002",
		},
		{
			label: "set peer",
			payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 2 peer_manager_address: "` + strings.Repeat("dd", 32) +
				`" peer_transceiver_address: "` + strings.Repeat("ee", 32) + `" peer_decimals: 18 }`,
			payloadHex: head("04") + cantonNttTestManager + "0000000000000001" + "0002" + strings.Repeat("dd", 32) + strings.Repeat("ee", 32) + "12",
		},
		{
			label:      "set paused",
			payload:    `canton_ntt_set_paused: { ` + cantonNttTarget(4) + ` paused: true }`,
			payloadHex: head("05") + cantonNttTestManager + "0000000000000004" + "01",
		},
		{
			label:      "propose admin transfer",
			payload:    `canton_ntt_propose_admin_transfer: { ` + cantonNttTarget(5) + ` new_admin: "` + cantonNttTestAdmin + `" }`,
			payloadHex: head("06") + cantonNttTestManager + "0000000000000005" + fmt.Sprintf("%04x", len(cantonNttTestAdmin)) + hex.EncodeToString([]byte(cantonNttTestAdmin)),
		},
		{label: "missing target", payload: `canton_ntt_set_paused: { paused: true }`, errText: "target is required"},
		{label: "zero manager", payload: `canton_ntt_accept_admin_to_governance: { target: { manager_address: "` + strings.Repeat("00", 32) + `" } }`, errText: "target.manager_address: must be non-zero"},
		{label: "short manager", payload: `canton_ntt_accept_admin_to_governance: { target: { manager_address: "5d5d" } }`, errText: "target.manager_address: 2 bytes, expected 32"},
		{label: "manager not hex", payload: `canton_ntt_rotate_to_canonical_factory: { target: { manager_address: "0x5d" } }`, errText: "target.manager_address: invalid hex"},
		{label: "binding mismatch", payload: cantonNttRegister(strings.Repeat("aa", 32), 8, ""), errText: "does not match " + binding},
		{label: "binding of another admin", payload: cantonNttRegister(binding, 8, `admin: "otherAdmin::1220`+strings.Repeat("ef", 32)+`"`), errText: "does not match"},
		{label: "decimals above 10", payload: cantonNttRegister(binding, 11, ""), errText: "token_decimals 11 is above 10"},
		{label: "gg as admin", payload: cantonNttRegister(binding, 8, fmt.Sprintf("admin: %q", cantonNttTestGG)), errText: "admin must not be guardian_governance"},
		{label: "malformed gg", payload: cantonNttRegister(binding, 8, `guardian_governance: "gg"`), errText: "guardian_governance: cantonclient: party id \"gg\" has no '::'"},
		{label: "zero root identity", payload: cantonNttRegister(binding, 8, fmt.Sprintf("root_identity: %q", strings.Repeat("00", 32))), errText: "root_identity: must be non-zero"},
		{label: "peer chain 0", payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 0 }`, errText: "peer_chain_id 0 is not a positive uint16"},
		{label: "peer chain above uint16", payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 65536 }`, errText: "peer_chain_id 65536 is not a positive uint16"},
		{label: "peer chain Canton", payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 75 }`, errText: "peer_chain_id must not be Canton"},
		{
			label: "peer decimals 0",
			payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 2 peer_manager_address: "` + strings.Repeat("dd", 32) +
				`" peer_transceiver_address: "` + strings.Repeat("ee", 32) + `" peer_decimals: 0 }`,
			errText: "peer_decimals 0 is not 1 to 255",
		},
		{
			label:   "zero peer transceiver",
			payload: `canton_ntt_set_peer: { ` + cantonNttTarget(1) + ` peer_chain_id: 2 peer_manager_address: "` + strings.Repeat("dd", 32) + `" peer_transceiver_address: "` + strings.Repeat("00", 32) + `" peer_decimals: 8 }`,
			errText: "peer_transceiver_address: must be non-zero",
		},
		{label: "malformed new admin", payload: `canton_ntt_propose_admin_transfer: { ` + cantonNttTarget(5) + ` new_admin: "Alice::1220ab" }`, errText: "new_admin: cantonclient: party id"},
	}

	for _, tst := range tests {
		t.Run(tst.label, func(t *testing.T) {
			var msg nodev1.InjectGovernanceVAARequest
			require.NoError(t, prototext.Unmarshal([]byte(cantonNttRequest(tst.payload)), &msg))
			require.Len(t, msg.Messages, 1)
			govMsg := msg.Messages[0]
			govVAA, err := GovMsgToVaa(govMsg, govGuardianSetIndex, govTimestamp)
			if tst.errText != "" {
				require.ErrorContains(t, err, tst.errText)
				return
			}
			require.NoError(t, err)
			verifyGovernanceVAA(t, govVAA, govMsg.Sequence, govMsg.Nonce)
			assert.Equal(t, tst.payloadHex, hex.EncodeToString(govVAA.Payload))
		})
	}
}

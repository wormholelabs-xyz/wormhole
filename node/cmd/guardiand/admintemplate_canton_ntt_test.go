package guardiand

import (
	"encoding/hex"
	"fmt"
	"strings"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/adminrpc"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"google.golang.org/protobuf/encoding/prototext"
)

const (
	cantonNttTemplateModuleHex = "00000000000000000000000000000000000000000000000000000000004e7474"
	cantonNttTemplateManager   = "5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d5d"
	cantonNttTemplateGG        = "guardianGovernance::1220abababababababababababababababababababababababababababababababab"
	cantonNttTemplateAdmin     = "nttAdmin::1220cdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd"
)

// setCantonNttFlag sets one template flag for the test and restores it afterwards.
func setCantonNttFlag[T any](t *testing.T, flag *T, value T) {
	t.Helper()
	original := *flag
	t.Cleanup(func() { *flag = original })
	*flag = value
}

// cantonNttTemplatePayload runs the template through its prototext output and GovMsgToVaa, as an operator would.
func cantonNttTemplatePayload(t *testing.T, build func() (*nodev1.GovernanceMessage, error)) string {
	t.Helper()
	request, err := cantonNttTemplateRequest(build)
	require.NoError(t, err)
	text, err := prototext.MarshalOptions{Multiline: true}.Marshal(request)
	require.NoError(t, err)

	var parsed nodev1.InjectGovernanceVAARequest
	require.NoError(t, prototext.Unmarshal(text, &parsed))
	require.Len(t, parsed.Messages, 1)
	governanceVAA, err := adminrpc.GovMsgToVaa(parsed.Messages[0], parsed.CurrentSetIndex, time.Now())
	require.NoError(t, err)
	return hex.EncodeToString(governanceVAA.Payload)
}

func TestCantonNttTemplates(t *testing.T) {
	setCantonNttFlag(t, cantonNttManagerAddress, "0x"+strings.ToUpper(cantonNttTemplateManager))
	setCantonNttFlag(t, cantonNttConfigEpoch, uint64(9))
	head := func(action string) string {
		return cantonNttTemplateModuleHex + action + "004b" + cantonNttTemplateManager + "0000000000000009"
	}

	require.Equal(t, head("01"), cantonNttTemplatePayload(t, cantonNttAcceptAdminToGovernanceMessage))
	require.Equal(t, head("03"), cantonNttTemplatePayload(t, cantonNttRotateToCanonicalFactoryMessage))

	setCantonNttFlag(t, cantonNttPaused, true)
	require.Equal(t, head("05")+"01", cantonNttTemplatePayload(t, cantonNttSetPausedMessage))

	setCantonNttFlag(t, cantonNttNewAdmin, cantonNttTemplateAdmin)
	require.Equal(t, head("06")+fmt.Sprintf("%04x", len(cantonNttTemplateAdmin))+hex.EncodeToString([]byte(cantonNttTemplateAdmin)),
		cantonNttTemplatePayload(t, cantonNttProposeAdminTransferMessage))

	setCantonNttFlag(t, cantonNttPeerChainID, "ethereum")
	setCantonNttFlag(t, cantonNttPeerManagerAddress, strings.Repeat("dd", 32))
	setCantonNttFlag(t, cantonNttPeerTransceiverAddress, strings.Repeat("ee", 32))
	setCantonNttFlag(t, cantonNttPeerDecimals, uint32(18))
	require.Equal(t, head("04")+"0002"+strings.Repeat("dd", 32)+strings.Repeat("ee", 32)+"12",
		cantonNttTemplatePayload(t, cantonNttSetPeerMessage))
}

func TestCantonNttRegisterTemplateCalculatesTheBinding(t *testing.T) {
	rootIdentity := strings.Repeat("00", 31) + "11"
	setCantonNttFlag(t, cantonNttRootIdentity, rootIdentity)
	setCantonNttFlag(t, cantonNttGuardianGovernance, cantonNttTemplateGG)
	setCantonNttFlag(t, cantonNttAdmin, cantonNttTemplateAdmin)
	setCantonNttFlag(t, cantonNttInstrumentNonce, uint64(3))
	setCantonNttFlag(t, cantonNttTokenDecimals, uint32(8))
	setCantonNttFlag(t, cantonNttGuardianGovernanceIsInitialAdmin, false)

	root, err := hex.DecodeString(rootIdentity)
	require.NoError(t, err)
	binding := vaa.CantonNttRegistrationBinding([32]byte(root), cantonNttTemplateGG, cantonNttTemplateAdmin, 3)
	require.Equal(t, cantonNttTemplateModuleHex+"02"+"004b"+hex.EncodeToString(binding[:])+"08"+"00",
		cantonNttTemplatePayload(t, cantonNttRegisterBurnMintManagerMessage))
}

func TestCantonNttTemplatesRefuseWhatGuardiandRefuses(t *testing.T) {
	setCantonNttFlag(t, cantonNttManagerAddress, strings.Repeat("00", 32))
	_, err := cantonNttTemplateRequest(cantonNttSetPausedMessage)
	require.ErrorContains(t, err, "target.manager_address: must be non-zero")

	setCantonNttFlag(t, cantonNttRootIdentity, "11")
	_, err = cantonNttTemplateRequest(cantonNttRegisterBurnMintManagerMessage)
	require.ErrorContains(t, err, "--root-identity must be 32 bytes of hex")

	setCantonNttFlag(t, cantonNttRootIdentity, strings.Repeat("11", 32))
	setCantonNttFlag(t, cantonNttGuardianGovernance, cantonNttTemplateGG)
	setCantonNttFlag(t, cantonNttAdmin, "admin")
	_, err = cantonNttTemplateRequest(cantonNttRegisterBurnMintManagerMessage)
	require.ErrorContains(t, err, "--admin: cantonclient: party id \"admin\" has no '::'")
}

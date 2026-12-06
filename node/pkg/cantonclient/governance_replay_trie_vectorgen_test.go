package cantonclient

// Governance VAAs for canton/test/daml/Test/TestGovernanceReplayTrie.daml.

import (
	"encoding/hex"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

const (
	damlGovernanceReplayTriePath = "../../../canton/test/daml/Test/TestGovernanceReplayTrie.daml"

	// Body fields of govContractUpgradeVAA in TestCore.daml.
	govContractUpgradeTimestampUnixSeconds = int64(1795094644)
	govContractUpgradeSequence             = uint64(5)
	govContractUpgradeNewContractByte      = byte(0xc1)
)

func govContractUpgradePayload(t *testing.T) []byte {
	payload, err := vaa.BodyContractUpgrade{
		ChainID:     vaa.ChainIDCanton,
		NewContract: recipientOfRepeatedByte(govContractUpgradeNewContractByte),
	}.Serialize()
	require.NoError(t, err)
	return payload
}

// The body of govContractUpgradeVAA, signed by a quorum of the red-team set 1 (devnet keys 0..3).
func encodeContractUpgradeResignedBySet1Hex(t *testing.T) string {
	governanceVAA := &vaa.VAA{
		Version:          vaa.SupportedVAAVersion,
		GuardianSetIndex: 1,
		Timestamp:        time.Unix(govContractUpgradeTimestampUnixSeconds, 0),
		Nonce:            fixtureNonce,
		Sequence:         govContractUpgradeSequence,
		ConsistencyLevel: fixtureConsistencyLevel,
		EmitterChain:     vaa.GovernanceChain,
		EmitterAddress:   vaa.GovernanceEmitter,
		Payload:          govContractUpgradePayload(t),
	}
	for _, signer := range redTeamSignersInOrder(0, 1, 2) {
		governanceVAA.AddSignature(redTeamGuardianKey(signer.keyIndex), signer.guardianIndex)
	}
	require.Len(t, governanceVAA.Signatures, 3)
	encodedVAA, err := governanceVAA.Marshal()
	require.NoError(t, err)
	return hex.EncodeToString(encodedVAA)
}

func governanceReplayTrieDamlHexFixtures() []damlHexFixture {
	return []damlHexFixture{
		{
			name:               "grtContractUpgradeResignedBySet1",
			damlLiteralPattern: damlTopLevelHexPattern("grtContractUpgradeResignedBySet1"),
			generateHex:        encodeContractUpgradeResignedBySet1Hex,
		},
	}
}

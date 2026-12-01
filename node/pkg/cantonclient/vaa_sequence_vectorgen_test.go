package cantonclient

// Signed VAAs for canton/test/daml/Test/TestVaaSequence.daml: uint64 sequences
// with the top bit set, and SetMessageFee VAAs ordered by timestamp.

import (
	"encoding/binary"
	"encoding/hex"
	"math"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/devnet"
	"github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
	"github.com/holiman/uint256"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

const (
	damlVaaSequencePath = "../../../canton/test/daml/Test/TestVaaSequence.daml"

	// Header bytes before the signatures, bytes per signature, and the body offset of the uint64 sequence (sdk/vaa/structs.go).
	vaaHeaderBytes        = 6
	vaaSignatureBytes     = 66
	vaaBodySequenceOffset = 42

	highBitSequence                = uint64(1) << 63
	highBitSetMessageFeeSequence   = uint64(math.MaxUint64)
	highBitTransferFeesSequence    = highBitSequence + 1
	highBitContractUpgradeSequence = uint64(0xc000000000000000)
	highBitAppMessageSequence      = highBitSequence + 5

	appMessageEmitterChain      = vaa.ChainIDEthereum
	appMessageEmitterByte       = byte(0xaa)
	contractUpgradeContractByte = byte(0xcc)
	transferFeesRecipientByte   = byte(0xd6)
	transferFeesAmount          = uint64(13)

	// Above the governance fixtures of TestCore.daml; below transferFeesVectorBaseTimestampUnixSeconds.
	feeOrderBaseTimestampUnixSeconds = int64(1700000100)
	feeOrderLaterFee                 = uint64(2000)
	feeOrderEarlierFee               = uint64(3000)
	feeOrderSameTimestampFee         = uint64(4000)
	feeOrderNewestFee                = uint64(5000)
	feeOrderLowSequence              = uint64(3)
)

var appMessagePayload = []byte("canton high-bit sequence")

type sequenceVAASpec struct {
	timestampUnixSeconds int64
	sequence             uint64
	emitterChain         vaa.ChainID
	emitterAddress       vaa.Address
	payload              func(t *testing.T) []byte
}

func governanceSequenceSpec(timestampUnixSeconds int64, sequence uint64, payload func(t *testing.T) []byte) sequenceVAASpec {
	return sequenceVAASpec{
		timestampUnixSeconds: timestampUnixSeconds,
		sequence:             sequence,
		emitterChain:         vaa.GovernanceChain,
		emitterAddress:       vaa.GovernanceEmitter,
		payload:              payload,
	}
}

// One signature by devnet key 0 under set 0. The body sequence is asserted against spec.sequence.
func encodeSequenceVAAHex(t *testing.T, spec sequenceVAASpec) string {
	signedVAA := &vaa.VAA{
		Version:          vaa.SupportedVAAVersion,
		GuardianSetIndex: fixtureGuardianSetIndex,
		Timestamp:        time.Unix(spec.timestampUnixSeconds, 0),
		Nonce:            fixtureNonce,
		Sequence:         spec.sequence,
		ConsistencyLevel: fixtureConsistencyLevel,
		EmitterChain:     spec.emitterChain,
		EmitterAddress:   spec.emitterAddress,
		Payload:          spec.payload(t),
	}
	signedVAA.AddSignature(devnet.InsecureDeterministicEcdsaKeyByIndex(0), 0)
	require.NoError(t, signedVAA.Verify([]common.Address{common.HexToAddress(devnetGuardianAddressHex)}))

	encodedVAA, err := signedVAA.Marshal()
	require.NoError(t, err)
	body := encodedVAA[vaaHeaderBytes+vaaSignatureBytes*len(signedVAA.Signatures):]
	require.Equal(t, spec.sequence, binary.BigEndian.Uint64(body[vaaBodySequenceOffset:vaaBodySequenceOffset+8]))
	return hex.EncodeToString(encodedVAA)
}

func sequenceVAAFixture(name string, spec sequenceVAASpec) damlHexFixture {
	return damlHexFixture{
		name:               name,
		damlLiteralPattern: damlTopLevelHexPattern(name),
		generateHex:        func(t *testing.T) string { return encodeSequenceVAAHex(t, spec) },
	}
}

func setMessageFeePayloadOf(fee uint64) func(t *testing.T) []byte {
	return func(t *testing.T) []byte {
		payload, err := vaa.BodyCoreBridgeSetMessageFee{ChainID: vaa.ChainIDCanton, MessageFee: uint256.NewInt(fee)}.Serialize()
		require.NoError(t, err)
		return payload
	}
}

// GuardianSetUpgrade(chain 0, new index 1, [devnet key 1]).
func guardianSetUpgradeTo1Payload(t *testing.T) []byte {
	payload, err := vaa.BodyGuardianSetUpdate{
		Keys:     []common.Address{crypto.PubkeyToAddress(devnet.InsecureDeterministicEcdsaKeyByIndex(1).PublicKey)},
		NewIndex: fixtureGuardianSetIndex + 1,
	}.Serialize()
	require.NoError(t, err)
	return payload
}

func contractUpgradePayload(t *testing.T) []byte {
	payload, err := vaa.BodyContractUpgrade{
		ChainID:     vaa.ChainIDCanton,
		NewContract: recipientOfRepeatedByte(contractUpgradeContractByte),
	}.Serialize()
	require.NoError(t, err)
	return payload
}

func vaaSequenceDamlHexFixtures() []damlHexFixture {
	transferFeesPayload := func(t *testing.T) []byte {
		return transferFeesPayloadBySDK(t, vaa.ChainIDCanton, uint256.NewInt(transferFeesAmount), recipientOfRepeatedByte(transferFeesRecipientByte))
	}
	appMessageSpec := sequenceVAASpec{
		timestampUnixSeconds: fixtureTimestampUnixSeconds,
		sequence:             highBitAppMessageSequence,
		emitterChain:         appMessageEmitterChain,
		emitterAddress:       recipientOfRepeatedByte(appMessageEmitterByte),
		payload:              func(*testing.T) []byte { return appMessagePayload },
	}
	return []damlHexFixture{
		sequenceVAAFixture("highBitGuardianSetUpgradeVAA",
			governanceSequenceSpec(fixtureTimestampUnixSeconds, highBitSequence, guardianSetUpgradeTo1Payload)),
		sequenceVAAFixture("maxSequenceSetMessageFeeVAA",
			governanceSequenceSpec(fixtureTimestampUnixSeconds, highBitSetMessageFeeSequence, setMessageFeePayloadOf(fixtureSetMessageFeeAmount))),
		sequenceVAAFixture("highBitTransferFeesVAA",
			governanceSequenceSpec(fixtureTimestampUnixSeconds, highBitTransferFeesSequence, transferFeesPayload)),
		sequenceVAAFixture("highBitContractUpgradeVAA",
			governanceSequenceSpec(fixtureTimestampUnixSeconds, highBitContractUpgradeSequence, contractUpgradePayload)),
		sequenceVAAFixture("highBitAppMessageVAA", appMessageSpec),
		sequenceVAAFixture("feeOrderLaterTimestampVAA",
			governanceSequenceSpec(feeOrderBaseTimestampUnixSeconds+10, highBitSequence+10, setMessageFeePayloadOf(feeOrderLaterFee))),
		sequenceVAAFixture("feeOrderEarlierTimestampVAA",
			governanceSequenceSpec(feeOrderBaseTimestampUnixSeconds, highBitSequence+11, setMessageFeePayloadOf(feeOrderEarlierFee))),
		sequenceVAAFixture("feeOrderSameTimestampVAA",
			governanceSequenceSpec(feeOrderBaseTimestampUnixSeconds+10, highBitSequence+12, setMessageFeePayloadOf(feeOrderSameTimestampFee))),
		sequenceVAAFixture("feeOrderNewerTimestampLowerSequenceVAA",
			governanceSequenceSpec(feeOrderBaseTimestampUnixSeconds+20, feeOrderLowSequence, setMessageFeePayloadOf(feeOrderNewestFee))),
	}
}

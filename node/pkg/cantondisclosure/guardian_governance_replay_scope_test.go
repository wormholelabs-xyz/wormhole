package cantondisclosure

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

const (
	testScopeByteCapBytes = int64(20_000)
	// testHeldDigestHexText starts with "a"; testSkippedDigestHexText starts with "b".
	testHeldDigestHexText    = testCoveredDigestHexText
	testSkippedDigestHexText = "b7c4e1f0b2d3958667788990aabbccddeeff00112233445566778899aabbccdd"
)

// integratorReplayNodeCreateResponse is a transaction that creates an integrator Wormhole.Core.Replay:ReplayNode.
// guardianGovernance signs the node, but the template is outside the core contract filter.
func integratorReplayNodeCreateResponse(offset int64) *apiv2.GetUpdatesResponse {
	ledger := testDecodingLedger()
	created := ledger.CreatedEvent(offset, decodedReplayNodeEvent(900, ""))
	created.TemplateId.EntityName = "ReplayNode"
	created.CreateArguments.Fields = append(created.CreateArguments.Fields, &apiv2.RecordField{
		Label: "consumer", Value: &apiv2.Value{Sum: &apiv2.Value_Party{Party: testConsumer}},
	})
	return &apiv2.GetUpdatesResponse{Update: &apiv2.GetUpdatesResponse_Transaction{Transaction: &apiv2.Transaction{
		Offset:         offset,
		SynchronizerId: testSynchronizer,
		Events:         []*apiv2.Event{{Event: &apiv2.Event_Created{Created: created}}},
	}}}
}

// An integrator ReplayNode create fails the decoder before the index; the index stays unchanged.
func TestIntegratorReplayNodeCreateNeverReachesTheIndex(t *testing.T) {
	heldNode := newTestReplayNodeContract(t, 1, testNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testScopeByteCapBytes, heldNode)
	statusBefore := index.Status()
	ledger := testDecodingLedger()
	readScope, err := cantonclient.ParseReadScope(ledger.GuardianGovernanceText, false)
	require.NoError(t, err)
	approved, err := cantonclient.ParseApprovedCorePackages([]byte(`[{"packageId":"` + ledger.PackageIDHex + `","version":"0.15.0"}]`))
	require.NoError(t, err)

	advance, movesTheOffset, err := cantonclient.DecodeCoreContractUpdatesResponseForTest(readScope, approved, integratorReplayNodeCreateResponse(testBootstrapOffset+1), testBootstrapOffset)
	require.ErrorContains(t, err, "Wormhole.Core.Replay:ReplayNode is not a disclosed core template")
	require.False(t, movesTheOffset)
	require.Equal(t, cantonclient.CoreContractLedgerAdvance{}, advance)
	require.Equal(t, statusBefore, index.Status())

	guardianGovernanceNode := ledger.DecodeTransaction(t, testBootstrapOffset, testBootstrapOffset+1, cantonclienttest.Created(decodedReplayNodeEvent(2, "b")))
	require.NoError(t, index.ApplyTransaction(guardianGovernanceNode.Offset(), guardianGovernanceNode.Updates()))
	require.Equal(t, 2, index.Status().LiveReplayNodeCount)
}

// The service serves only guardianGovernance tries; a lookup for another consumer is refused before the index.
func TestThirdPartyReplayConsumerLookupIsNotServed(t *testing.T) {
	heldNode := newTestReplayNodeContract(t, 1, testNamespace, "", testReplayNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testLargeIndexByteCap, heldNode)

	testCases := []struct {
		name               string
		consumerText       string
		expectedContractID cantonclient.ContractID
		expectedError      error
	}{
		{name: "guardianGovernance consumer", consumerText: testServedReplayConsumer, expectedContractID: heldNode.ContractID()},
		{name: "third-party consumer", consumerText: testConsumer, expectedError: ErrReplayConsumerNotServed},
		{name: "another third-party consumer", consumerText: testOtherConsumer, expectedError: ErrReplayConsumerNotServed},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			result, err := index.LookupCoveringReplayNode(testPartyID(t, testCase.consumerText), testReplayNamespace(t, testNamespace), testReplayDigest(t, testHeldDigestHexText))
			if testCase.expectedError != nil {
				require.ErrorIs(t, err, testCase.expectedError)
				require.NotErrorIs(t, err, ErrNoCoveringReplayNode)
				require.Equal(t, CoreContractLookupResult{}, result)
				return
			}
			require.NoError(t, err)
			require.Equal(t, testCase.expectedContractID, result.Contract().ContractID())
		})
	}
}

func TestSingletonGrowsIntoTheReserveAboveTheReplayNodeBudget(t *testing.T) {
	const replayNodeByteBudgetBytes = int64(90_000)
	require.Equal(t, replayNodeByteBudgetBytes, replayNodeByteBudgetBytesOf(testParityByteCapBytes))
	heldNodeBlobBytes := int(replayNodeByteBudgetBytes - indexEntryOverheadBytes)
	heldNode := newTestReplayNodeContract(t, 1, testNamespace, "a", heldNodeBlobBytes)
	index := newBootstrappedTestIndex(t, testParityByteCapBytes, heldNode)
	require.Equal(t, genesisUsedBytes+replayNodeByteBudgetBytes, index.Status().UsedBytes)

	nodeAboveTheBudget := newTestReplayNodeContract(t, 2, testNamespace, "b", 1)
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1, []coreContractIndexUpdate{createdIndexUpdate(nodeAboveTheBudget)}))
	require.Equal(t, IndexReadinessByteCapReached, index.Status().Readiness)
	require.Equal(t, 1, index.Status().LiveReplayNodeCount)

	current, err := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
	require.NoError(t, err)
	freeReserveBytes := int(testParityByteCapBytes - genesisUsedBytes - replayNodeByteBudgetBytes)
	grownCoreState := newTestSingletonContract(t, 900, cantonclient.CoreContractTemplateCoreState, testSingletonBlobBytes+freeReserveBytes)
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+2, []coreContractIndexUpdate{archivedIndexUpdate(current.Contract()), createdIndexUpdate(grownCoreState)}))

	status := index.Status()
	require.Equal(t, testParityByteCapBytes, status.UsedBytes)
	require.Equal(t, 1, status.LiveReplayNodeCount)
	coreState, err := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
	require.NoError(t, err)
	require.Equal(t, grownCoreState.ContractID(), coreState.Contract().ContractID())
	result, err := index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer), testReplayNamespace(t, testNamespace), testReplayDigest(t, testHeldDigestHexText))
	require.NoError(t, err)
	require.Equal(t, heldNode.ContractID(), result.Contract().ContractID())

	// A singleton above the cap still makes the index terminal.
	current, err = index.LookupSingleton(cantonclient.CoreContractTemplateEmitterRegistry)
	require.NoError(t, err)
	oversizedRegistry := newTestSingletonContract(t, 901, cantonclient.CoreContractTemplateEmitterRegistry, testSingletonBlobBytes+1)
	err = index.applyTransactionUpdates(testBootstrapOffset+3, []coreContractIndexUpdate{archivedIndexUpdate(current.Contract()), createdIndexUpdate(oversizedRegistry)})
	require.ErrorIs(t, err, ErrByteCapExceeded)
	require.Equal(t, IndexReadinessInconsistent, index.Status().Readiness)
}

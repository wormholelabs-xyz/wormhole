package cantondisclosure

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

// testGovernanceReserveByteCapBytes reserves 40_000 bytes: a governance root and its 16 split children fit.
const testGovernanceReserveByteCapBytes = int64(400_000)

// The replay node byte budget is full: the held node "a" fills it.
func newIndexWithAFullReplayNodeBudget(t *testing.T, byteCapBytes int64, extraContracts ...IndexedCoreContract) (*CoreContractIndex, IndexedCoreContract) {
	t.Helper()
	heldNodeBlobBytes := int(replayNodeByteBudgetBytesOf(byteCapBytes) - genesisUsedBytes - indexEntryOverheadBytes)
	heldNode := newTestReplayNodeContract(t, 1, testServedReplayConsumer, testNamespace, "a", heldNodeBlobBytes)
	index := newBootstrappedTestIndex(t, byteCapBytes, append([]IndexedCoreContract{heldNode}, extraContracts...)...)
	return index, heldNode
}

func lookupCoreGovernanceNode(t *testing.T, index *CoreContractIndex, digestHexText string) (CoreContractLookupResult, error) {
	t.Helper()
	return index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer),
		testReplayNamespace(t, cantonclient.CoreGovernanceReplayNamespace), testReplayDigest(t, digestHexText))
}

func TestCoreGovernanceReplayNodeCreateIsHeldAboveTheReplayNodeBudget(t *testing.T) {
	index, _ := newIndexWithAFullReplayNodeBudget(t, testGovernanceReserveByteCapBytes)
	appNode := newTestReplayNodeContract(t, 2, testServedReplayConsumer, testOtherNamespace, "", testReplayNodeBlobBytes)
	governanceRoot := newTestReplayNodeContract(t, 3, testServedReplayConsumer, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1,
		[]coreContractIndexUpdate{createdIndexUpdate(appNode), createdIndexUpdate(governanceRoot)}))

	status := index.Status()
	require.Equal(t, 2, status.LiveReplayNodeCount)
	require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
	result, err := lookupCoreGovernanceNode(t, index, testHeldDigestHexText)
	require.NoError(t, err)
	require.Equal(t, governanceRoot.ContractID(), result.Contract().ContractID())

	// A split of the governance root: the archive and the 16 child creates fit the reserve.
	splitUpdates := []coreContractIndexUpdate{archivedIndexUpdate(governanceRoot)}
	childrenByNibble := map[string]IndexedCoreContract{}
	for nibbleIndex, nibble := range "0123456789abcdef" {
		child := newTestReplayNodeContract(t, 10+nibbleIndex, testServedReplayConsumer, cantonclient.CoreGovernanceReplayNamespace, string(nibble), 10)
		childrenByNibble[string(nibble)] = child
		splitUpdates = append(splitUpdates, createdIndexUpdate(child))
	}
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+2, splitUpdates))
	result, err = lookupCoreGovernanceNode(t, index, testSkippedDigestHexText)
	require.NoError(t, err)
	require.Equal(t, childrenByNibble["b"].ContractID(), result.Contract().ContractID())
}

func TestCoreGovernanceReplayNodeIsAdmittedBeforeAppNodesAtBootstrap(t *testing.T) {
	appNodeAtTheBudget := newTestReplayNodeContract(t, 2, testServedReplayConsumer, testOtherNamespace, "", testReplayNodeBlobBytes)
	governanceRoot := newTestReplayNodeContract(t, 3, testServedReplayConsumer, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
	index, _ := newIndexWithAFullReplayNodeBudget(t, testScopeByteCapBytes, appNodeAtTheBudget, governanceRoot)

	status := index.Status()
	require.Equal(t, 2, status.LiveReplayNodeCount)
	require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
	result, err := lookupCoreGovernanceNode(t, index, testHeldDigestHexText)
	require.NoError(t, err)
	require.Equal(t, governanceRoot.ContractID(), result.Contract().ContractID())
}

func TestCoreGovernanceReplayNodeAboveTheByteCapIsSkipped(t *testing.T) {
	index, _ := newIndexWithAFullReplayNodeBudget(t, testScopeByteCapBytes)
	reserveBytes := int(testScopeByteCapBytes - replayNodeByteBudgetBytesOf(testScopeByteCapBytes))
	oversizedRoot := newTestReplayNodeContract(t, 3, testServedReplayConsumer, cantonclient.CoreGovernanceReplayNamespace, "", reserveBytes)
	require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1, []coreContractIndexUpdate{createdIndexUpdate(oversizedRoot)}))
	require.Equal(t, 1, index.Status().LiveReplayNodeCount)
	_, err := lookupCoreGovernanceNode(t, index, testHeldDigestHexText)
	require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip)
}

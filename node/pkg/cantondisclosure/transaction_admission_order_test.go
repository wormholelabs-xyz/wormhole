package cantondisclosure

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

// The genesis singletons use genesisUsedBytes = 4908, above the 2000-byte reserve of testSmallByteCapBytes, so the
// byte cap binds before the replay node byte budget. The app node leaves 2000 bytes free below the cap.
const testAppNodeLeavingReserveSizeFreeBlobBytes = int(18_000 - genesisUsedBytes - indexEntryOverheadBytes)

type transactionUpdateRole int

const (
	appReplayNodeCreate transactionUpdateRole = iota + 1
	coreStateArchive
	coreStateReplacementCreate
	coreGovernanceReplayNodeCreate
)

func TestSingletonCreatesApplyBeforeReplayNodeCreatesInOneTransaction(t *testing.T) {
	require.Equal(t, int64(18_000), replayNodeByteBudgetBytesOf(testSmallByteCapBytes))
	testCases := []struct {
		name                       string
		updateOrder                []transactionUpdateRole
		replacementBlobBytes       int
		expectedReadiness          IndexReadiness
		expectedUsedBytes          int64
		expectedLiveReplayNodes    int
		expectedSkippedNodeCreates uint64
	}{
		{
			name:                       "app node, archive, replacement",
			updateOrder:                []transactionUpdateRole{appReplayNodeCreate, coreStateArchive, coreStateReplacementCreate},
			replacementBlobBytes:       3000,
			expectedReadiness:          IndexReadinessByteCapReached,
			expectedUsedBytes:          genesisUsedBytes - (testSingletonBlobBytes + indexEntryOverheadBytes) + 3000 + indexEntryOverheadBytes,
			expectedSkippedNodeCreates: 1,
		},
		{
			name:                       "archive, app node, replacement",
			updateOrder:                []transactionUpdateRole{coreStateArchive, appReplayNodeCreate, coreStateReplacementCreate},
			replacementBlobBytes:       3000,
			expectedReadiness:          IndexReadinessByteCapReached,
			expectedUsedBytes:          genesisUsedBytes - (testSingletonBlobBytes + indexEntryOverheadBytes) + 3000 + indexEntryOverheadBytes,
			expectedSkippedNodeCreates: 1,
		},
		{
			name:                       "replacement, app node, archive",
			updateOrder:                []transactionUpdateRole{coreStateReplacementCreate, appReplayNodeCreate, coreStateArchive},
			replacementBlobBytes:       3000,
			expectedReadiness:          IndexReadinessByteCapReached,
			expectedUsedBytes:          genesisUsedBytes - (testSingletonBlobBytes + indexEntryOverheadBytes) + 3000 + indexEntryOverheadBytes,
			expectedSkippedNodeCreates: 1,
		},
		{
			name:                    "small replacement, app node fits",
			updateOrder:             []transactionUpdateRole{appReplayNodeCreate, coreStateArchive, coreStateReplacementCreate},
			replacementBlobBytes:    testSingletonBlobBytes,
			expectedReadiness:       IndexReadinessReadyNearByteCap,
			expectedUsedBytes:       18_000,
			expectedLiveReplayNodes: 1,
		},
		{
			name:                 "replacement above the byte cap",
			updateOrder:          []transactionUpdateRole{appReplayNodeCreate, coreStateArchive, coreStateReplacementCreate},
			replacementBlobBytes: int(testSmallByteCapBytes),
			expectedReadiness:    IndexReadinessInconsistent,
		},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newBootstrappedTestIndex(t, testSmallByteCapBytes)
			current, err := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
			require.NoError(t, err)
			replacement := newTestSingletonContract(t, 800, cantonclient.CoreContractTemplateCoreState, testCase.replacementBlobBytes)
			appNode := newTestReplayNodeContract(t, 801, testNamespace, "", testAppNodeLeavingReserveSizeFreeBlobBytes)
			governanceRoot := newTestReplayNodeContract(t, 802, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)
			updatesByRole := map[transactionUpdateRole]coreContractIndexUpdate{
				appReplayNodeCreate:            createdIndexUpdate(appNode),
				coreStateArchive:               archivedIndexUpdate(current.Contract()),
				coreStateReplacementCreate:     createdIndexUpdate(replacement),
				coreGovernanceReplayNodeCreate: createdIndexUpdate(governanceRoot),
			}
			updates := make([]coreContractIndexUpdate, 0, len(testCase.updateOrder))
			for _, role := range testCase.updateOrder {
				updates = append(updates, updatesByRole[role])
			}

			applyErr := index.applyTransactionUpdates(testBootstrapOffset+1, updates)
			status := index.Status()
			require.Equal(t, testCase.expectedReadiness, status.Readiness)
			if testCase.expectedReadiness == IndexReadinessInconsistent {
				require.ErrorIs(t, applyErr, ErrByteCapExceeded)
				_, lookupErr := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
				requireIndexNotReady(t, lookupErr, IndexReadinessInconsistent)
				return
			}
			require.NoError(t, applyErr)
			require.Equal(t, testBootstrapOffset+1, status.Offset)
			require.Equal(t, testCase.expectedUsedBytes, status.UsedBytes)
			require.Equal(t, testCase.expectedLiveReplayNodes, status.LiveReplayNodeCount)
			require.Equal(t, testCase.expectedSkippedNodeCreates, status.SkippedReplayNodeCreateCount)
			result, lookupErr := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
			require.NoError(t, lookupErr)
			require.Equal(t, replacement.ContractID(), result.Contract().ContractID())
		})
	}
}

func TestCoreGovernanceReplayNodeCreatesApplyBeforeAppNodeCreatesInOneTransaction(t *testing.T) {
	reserveBytes := testSmallByteCapBytes - replayNodeByteBudgetBytesOf(testSmallByteCapBytes)
	governanceRootBlobBytes := int(reserveBytes)
	testCases := []struct {
		name        string
		updateOrder []transactionUpdateRole
	}{
		{name: "app node first", updateOrder: []transactionUpdateRole{appReplayNodeCreate, coreGovernanceReplayNodeCreate}},
		{name: "governance node first", updateOrder: []transactionUpdateRole{coreGovernanceReplayNodeCreate, appReplayNodeCreate}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newBootstrappedTestIndex(t, testSmallByteCapBytes)
			current, err := index.LookupSingleton(cantonclient.CoreContractTemplateCoreState)
			require.NoError(t, err)
			replacement := newTestSingletonContract(t, 800, cantonclient.CoreContractTemplateCoreState, testSingletonBlobBytes)
			appNode := newTestReplayNodeContract(t, 801, testNamespace, "", testAppNodeLeavingReserveSizeFreeBlobBytes)
			governanceRoot := newTestReplayNodeContract(t, 802, cantonclient.CoreGovernanceReplayNamespace, "", governanceRootBlobBytes)
			updatesByRole := map[transactionUpdateRole]coreContractIndexUpdate{
				appReplayNodeCreate:            createdIndexUpdate(appNode),
				coreStateArchive:               archivedIndexUpdate(current.Contract()),
				coreStateReplacementCreate:     createdIndexUpdate(replacement),
				coreGovernanceReplayNodeCreate: createdIndexUpdate(governanceRoot),
			}
			updates := make([]coreContractIndexUpdate, 0, len(testCase.updateOrder))
			for _, role := range testCase.updateOrder {
				updates = append(updates, updatesByRole[role])
			}

			require.NoError(t, index.applyTransactionUpdates(testBootstrapOffset+1, updates))
			status := index.Status()
			require.Equal(t, 1, status.LiveReplayNodeCount)
			require.Equal(t, uint64(1), status.SkippedReplayNodeCreateCount)
			result, err := lookupCoreGovernanceNode(t, index, testCoveredDigestHexText)
			require.NoError(t, err)
			require.Equal(t, governanceRoot.ContractID(), result.Contract().ContractID())
			_, err = index.LookupCoveringReplayNode(testPartyID(t, testServedReplayConsumer),
				testReplayNamespace(t, testNamespace), testReplayDigest(t, testCoveredDigestHexText))
			require.ErrorIs(t, err, ErrReplayNodeMissAfterByteCapSkip)
		})
	}
}

func TestCreateAndArchiveOfOneContractInOneTransactionMakesIndexInconsistent(t *testing.T) {
	node := newTestReplayNodeContract(t, 801, testNamespace, "", testReplayNodeBlobBytes)
	testCases := []struct {
		name    string
		updates []coreContractIndexUpdate
	}{
		{name: "create, then archive", updates: []coreContractIndexUpdate{createdIndexUpdate(node), archivedIndexUpdate(node)}},
		{name: "archive, then create", updates: []coreContractIndexUpdate{archivedIndexUpdate(node), createdIndexUpdate(node)}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
			err := index.applyTransactionUpdates(testBootstrapOffset+1, testCase.updates)
			require.ErrorIs(t, err, ErrIndexInconsistent)
			status := index.Status()
			require.Equal(t, IndexReadinessInconsistent, status.Readiness)
			require.Equal(t, testBootstrapOffset, status.Offset)
			require.Equal(t, 0, status.LiveReplayNodeCount)
		})
	}
}

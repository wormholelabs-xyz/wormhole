package cantondisclosure

import (
	"context"
	"testing"

	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonclient/cantonclienttest"
)

// testSmallByteCapBytes reserves 2000 bytes for the singletons and the core governance trie nodes; the genesis
// singletons use genesisUsedBytes = 4908.
const testSmallByteCapBytes = int64(20_000)

func TestReserveWarningAtEachBuild(t *testing.T) {
	testCases := []struct {
		name                  string
		byteCapBytes          int64
		coreGovernanceNodes   []cantonclienttest.CoreContractEvent
		expectReserveExceeded bool
	}{
		{name: "singletons above the reserve", byteCapBytes: testSmallByteCapBytes, expectReserveExceeded: true},
		{name: "singletons within the reserve", byteCapBytes: testLargeIndexByteCap, expectReserveExceeded: false},
		{name: "singletons and core governance nodes above the reserve", byteCapBytes: testParityByteCapBytes, expectReserveExceeded: true,
			coreGovernanceNodes: []cantonclienttest.CoreContractEvent{decodedReplayNodeEventIn(1, cantonclient.CoreGovernanceReplayNamespace, "", 6_000)}},
		{name: "singletons and core governance nodes within the reserve", byteCapBytes: testParityByteCapBytes, expectReserveExceeded: false,
			coreGovernanceNodes: []cantonclienttest.CoreContractEvent{decodedReplayNodeEventIn(1, cantonclient.CoreGovernanceReplayNamespace, "", testReplayNodeBlobBytes)}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			ledger := testDecodingLedger()
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger, testCase.coreGovernanceNodes...)}},
			}
			observedCore, observedLogs := observer.New(zapcore.WarnLevel)
			served, _ := newTestServedIndex(t)
			writer, err := NewCoreContractIndexWriter(reader, served, testPartyID(t, testGuardianGovernance), testCase.byteCapBytes, testWriterTiming(), zap.New(observedCore))
			require.NoError(t, err)

			for buildCount := 1; buildCount <= 2; buildCount++ {
				built, err := writer.readBootstrappedIndex(context.Background(), earlyFullReadEndAccepted)
				require.NoError(t, err)
				status := built.index.Status()
				expectedReserveUsedBytes := genesisUsedBytes
				for _, coreGovernanceNode := range testCase.coreGovernanceNodes {
					expectedReserveUsedBytes += int64(len(coreGovernanceNode.CreatedEventBlob)) + indexEntryOverheadBytes
				}
				require.Equal(t, expectedReserveUsedBytes, status.ReserveUsedBytes)
				require.Equal(t, testCase.byteCapBytes-replayNodeByteBudgetBytesOf(testCase.byteCapBytes), status.ReserveBytes)
				require.Equal(t, testCase.expectReserveExceeded, status.ReserveExceeded())
				expectedWarningCount := 0
				if testCase.expectReserveExceeded {
					expectedWarningCount = buildCount
				}
				require.Equal(t, expectedWarningCount, observedLogs.FilterMessage(logMessageReserveExceeded).Len(), "build %d", buildCount)
			}
		})
	}
}

func TestReserveExceededGaugeIsSetAndCleared(t *testing.T) {
	const gaugeName = "wormhole_canton_disclosure_index_reserve_exceeded"
	served, clock := newTestServedIndex(t)
	registry := newTestMetricsRegistry(t, served)
	require.Equal(t, 0.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))

	swapTestIndex(served, newBootstrappedTestIndex(t, testSmallByteCapBytes), clock)
	require.Equal(t, 1.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))

	swapTestIndex(served, newBootstrappedTestIndex(t, testLargeIndexByteCap), clock)
	require.Equal(t, 0.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))
}

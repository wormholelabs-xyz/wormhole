package cantondisclosure

import (
	"context"
	"testing"

	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
)

// testSmallByteCapBytes reserves 2000 bytes for the singletons; the genesis singletons use genesisUsedBytes = 4908.
const testSmallByteCapBytes = int64(20_000)

func TestSingletonReserveWarningAtEachBuild(t *testing.T) {
	testCases := []struct {
		name                       string
		byteCapBytes               int64
		expectSingletonsAboveShare bool
	}{
		{name: "singletons above the reserve", byteCapBytes: testSmallByteCapBytes, expectSingletonsAboveShare: true},
		{name: "singletons within the reserve", byteCapBytes: testLargeIndexByteCap, expectSingletonsAboveShare: false},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			ledger := testDecodingLedger()
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{{contracts: decodedGenesisSnapshot(t, ledger)}},
			}
			observedCore, observedLogs := observer.New(zapcore.WarnLevel)
			served, _ := newTestServedIndex(t)
			writer, err := NewCoreContractIndexWriter(reader, served, testPartyID(t, testGuardianGovernance), testCase.byteCapBytes, testWriterTiming(), zap.New(observedCore))
			require.NoError(t, err)

			for buildCount := 1; buildCount <= 2; buildCount++ {
				built, err := writer.readBootstrappedIndex(context.Background(), earlyFullReadEndAccepted)
				require.NoError(t, err)
				status := built.index.Status()
				require.Equal(t, genesisUsedBytes, status.SingletonUsedBytes)
				require.Equal(t, testCase.byteCapBytes-replayNodeByteBudgetBytesOf(testCase.byteCapBytes), status.SingletonReserveBytes)
				require.Equal(t, testCase.expectSingletonsAboveShare, status.SingletonsExceedReserve())
				expectedWarningCount := 0
				if testCase.expectSingletonsAboveShare {
					expectedWarningCount = buildCount
				}
				require.Equal(t, expectedWarningCount, observedLogs.FilterMessage(logMessageSingletonsExceedReserve).Len(), "build %d", buildCount)
			}
		})
	}
}

func TestSingletonsAboveReserveGaugeIsSetAndCleared(t *testing.T) {
	const gaugeName = "wormhole_canton_disclosure_index_singletons_above_reserve"
	served, clock := newTestServedIndex(t)
	registry := newTestMetricsRegistry(t, served)
	require.Equal(t, 0.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))

	swapTestIndex(served, newBootstrappedTestIndex(t, testSmallByteCapBytes), clock)
	require.Equal(t, 1.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))

	swapTestIndex(served, newBootstrappedTestIndex(t, testLargeIndexByteCap), clock)
	require.Equal(t, 0.0, gatheredGaugeValue(t, registry, gaugeName, "", ""))
}

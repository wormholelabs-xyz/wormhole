package cantondisclosure

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
)

func TestFinishedResnapshotComparisonCancelsItsContext(t *testing.T) {
	testCases := []struct {
		name              string
		snapshotResponse  func(t *testing.T) fakeSnapshotResponse
		supersedeByCancel bool
	}{
		{name: "snapshot matches the index", snapshotResponse: func(t *testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, testDecodingLedger())}
		}},
		{name: "snapshot read fails", snapshotResponse: func(*testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{err: errors.New("scripted snapshot read failure")}
		}},
		{name: "superseded comparison", supersedeByCancel: true, snapshotResponse: func(t *testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, testDecodingLedger())}
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{testCase.snapshotResponse(t)},
			}
			index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
			session := newTestLedgerFollowSession(t, reader, index)
			ctx, cancel := context.WithCancel(context.Background())
			defer cancel()

			session.handleResnapshotTick(ctx)
			require.NotNil(t, session.comparison)
			if testCase.supersedeByCancel {
				session.cancelResnapshotComparison()
			}
			select {
			case outcome := <-session.resnapshotOutcomes():
				session.applyResnapshotOutcome(ctx, outcome)
			case <-time.After(5 * time.Second):
				t.Fatal("the comparison sent no outcome")
			}
			require.Nil(t, session.comparison)
			require.Nil(t, session.replacement)

			comparisonCtx := reader.snapshotReadContextAt(0)
			require.ErrorIs(t, comparisonCtx.Err(), context.Canceled, "a finished comparison releases its context")
			require.NoError(t, ctx.Err(), "the parent context stays live")
		})
	}
}

func TestFinishedReplacementBuildCancelsItsContext(t *testing.T) {
	testCases := []struct {
		name             string
		snapshotResponse func(t *testing.T) fakeSnapshotResponse
		expectBuildErr   bool
	}{
		{name: "build succeeds", snapshotResponse: func(t *testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{contracts: decodedGenesisSnapshot(t, testDecodingLedger())}
		}},
		{name: "build fails", expectBuildErr: true, snapshotResponse: func(*testing.T) fakeSnapshotResponse {
			return fakeSnapshotResponse{err: errors.New("scripted snapshot read failure")}
		}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			reader := &fakeCoreContractLedgerReader{
				ledgerEnd:         testBootstrapOffset,
				snapshotResponses: []fakeSnapshotResponse{testCase.snapshotResponse(t)},
			}
			index := newBootstrappedTestIndex(t, testLargeIndexByteCap)
			session := newTestLedgerFollowSession(t, reader, index)
			ctx, cancel := context.WithCancel(context.Background())
			defer cancel()

			session.startReplacementBuild(ctx, IndexRebuildReasonByteCapRetry)
			require.NotNil(t, session.replacement)
			var result replacementBuildResult
			select {
			case result = <-session.replacement.result:
			case <-time.After(5 * time.Second):
				t.Fatal("the replacement build sent no result")
			}
			require.Equal(t, testCase.expectBuildErr, result.err != nil, "build error: %v", result.err)
			require.Equal(t, IndexRebuildReasonByteCapRetry, session.finishReplacementBuild())
			require.Nil(t, session.replacement)

			buildCtx := reader.snapshotReadContextAt(0)
			require.ErrorIs(t, buildCtx.Err(), context.Canceled, "a finished replacement build releases its context")
			require.NoError(t, ctx.Err(), "the parent context stays live")
		})
	}
}

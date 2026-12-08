package accountant

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/gagliardetto/solana-go"
	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNextSolanaCommitCoverage(t *testing.T) {
	covered := solanaCommitCoverage{lastVisit: 4, covering: true}
	tests := []struct {
		name                string
		coverage            solanaCommitCoverage
		previousBucketVisit uint64
		startsAtNewestEntry bool
		skippedUnreadEntry  bool
		wantCovering        bool
	}{
		{name: "first visit starts at the newest entry", startsAtNewestEntry: true, wantCovering: true},
		{name: "first visit joins mid-lap", previousBucketVisit: 4},
		{name: "continues a covered lap", coverage: covered, previousBucketVisit: 4, wantCovering: true},
		{name: "absent from the previous bucket visit", coverage: covered, previousBucketVisit: 5},
		{name: "bucket visit unknown", coverage: covered},
		{name: "continues an uncovered lap", coverage: solanaCommitCoverage{lastVisit: 4}, previousBucketVisit: 4},
		{name: "skips an unread entry", coverage: covered, previousBucketVisit: 4, skippedUnreadEntry: true},
		{name: "new lap after a skipped entry", coverage: solanaCommitCoverage{lastVisit: 4}, previousBucketVisit: 4, startsAtNewestEntry: true, wantCovering: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			next := nextSolanaCommitCoverage(tt.coverage, tt.previousBucketVisit, 6, tt.startsAtNewestEntry, tt.skippedUnreadEntry)
			assert.Equal(t, solanaCommitCoverage{lastVisit: 6, covering: tt.wantCovering}, next)
		})
	}
}

func TestClassifyUnresolvedSolanaCommit(t *testing.T) {
	earliest := time.Unix(1_700_000_000, 0)
	tests := []struct {
		name           string
		covering       bool
		lapEnded       bool
		retentionKnown bool
		retentionStart time.Time
		wantMarked     bool
		wantKept       bool
	}{
		{name: "retention starts after the earliest commit", covering: true, lapEnded: true, retentionKnown: true, retentionStart: earliest.Add(time.Second), wantMarked: true, wantKept: true},
		{name: "retention starts at the earliest commit", covering: true, lapEnded: true, retentionKnown: true, retentionStart: earliest},
		{name: "retention unknown", covering: true, lapEnded: true, retentionStart: earliest.Add(time.Hour), wantKept: true},
		{name: "lap not ended", covering: true, retentionKnown: true, retentionStart: earliest.Add(time.Hour), wantKept: true},
		{name: "lap not covered", lapEnded: true, retentionKnown: true, retentionStart: earliest.Add(time.Hour), wantKept: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			assert.Equal(t, tt.wantMarked, classifyUnresolvedSolanaCommit(tt.covering, tt.lapEnded, tt.retentionKnown, tt.retentionStart, earliest))
			assert.Equal(t, tt.wantKept, keepUnreachableSolanaCommitMark(tt.retentionKnown, tt.retentionStart, earliest))
		})
	}
}

// signatureListCalls counts the history reads of the audits that run.
func signatureListCalls(f *solanaAuditFixture, audits int) int {
	before := len(f.conn.GetSignaturesForAddressCalls)
	for range audits {
		f.acct.runSolanaAudit(context.Background(), f.acct.solana)
	}
	return len(f.conn.GetSignaturesForAddressCalls) - before
}

func TestSolanaAuditMarksAPrunedCommitUnreachable(t *testing.T) {
	ctx := context.Background()
	f := newSolanaAuditFixture(t, ctx)
	f.markAccounted(t)
	plainHistory(f.conn, f.bucket, 5)
	f.conn.RetentionStart = f.msg.Timestamp

	f.acct.runSolanaAudit(ctx, f.acct.solana)
	assert.Equal(t, 1.0, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))

	assert.Zero(t, signatureListCalls(f, 1))
	assert.Empty(t, f.msgChan)
	assert.Len(t, f.acct.pendingTransfers, 1)
	assert.Equal(t, 1.0, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))
}

func TestSolanaAuditMarksAPrunedCommitAfterAWholeLap(t *testing.T) {
	ctx := context.Background()
	f := newSolanaAuditFixture(t, ctx)
	f.markAccounted(t)
	plainHistory(f.conn, f.bucket, getSignaturesForAddressPageLength+5)
	f.conn.RetentionStart = f.msg.Timestamp

	f.acct.runSolanaAudit(ctx, f.acct.solana)
	assert.Zero(t, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))

	f.acct.runSolanaAudit(ctx, f.acct.solana)
	assert.Equal(t, 1.0, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))
	assert.Zero(t, signatureListCalls(f, 1))
}

func TestSolanaAuditKeepsSearchingForAReachableCommit(t *testing.T) {
	tests := []struct {
		name           string
		retentionStart func(f *solanaAuditFixture) time.Time
		retentionErr   error
		skipEntry      bool
	}{
		{name: "retention covers the earliest commit", retentionStart: func(f *solanaAuditFixture) time.Time {
			return f.msg.Timestamp.Add(-noreplayBucketSearchTimestampMargin)
		}},
		{name: "retention unknown", retentionErr: errors.New("rpc down")},
		{name: "lap skipped an unread entry", skipEntry: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			ctx := context.Background()
			f := newSolanaAuditFixture(t, ctx)
			f.markAccounted(t)
			sigs := plainHistory(f.conn, f.bucket, 5)
			f.conn.RetentionStart = f.msg.Timestamp
			if tt.retentionStart != nil {
				f.conn.RetentionStart = tt.retentionStart(f)
			}
			f.conn.RetentionStartErr = tt.retentionErr
			if tt.skipEntry {
				f.conn.SetSignaturesForAddress(f.bucket, append(sigs, solana.Signature{0x99}))
			}

			assert.Positive(t, signatureListCalls(f, maxSolanaTransactionFetchFailures+1))
			assert.Zero(t, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))
			assert.Positive(t, signatureListCalls(f, 1))
		})
	}
}

func TestSolanaAuditClearsTheMarkWhenRetentionCoversTheCommit(t *testing.T) {
	ctx := context.Background()
	f := newSolanaAuditFixture(t, ctx)
	f.markAccounted(t)
	plainHistory(f.conn, f.bucket, 5)
	f.conn.RetentionStart = f.msg.Timestamp
	f.acct.runSolanaAudit(ctx, f.acct.solana)
	require.Equal(t, 1.0, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))

	f.conn.RetentionStart = f.msg.Timestamp.Add(-noreplayBucketSearchTimestampMargin)
	assert.Positive(t, signatureListCalls(f, 1))
	assert.Zero(t, testutil.ToFloat64(f.acct.solana.metrics.unreachableCommits))
}

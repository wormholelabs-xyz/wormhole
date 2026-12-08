package accountant

import (
	"context"
	"time"

	"github.com/gagliardetto/solana-go"
	"go.uber.org/zap"
)

// solanaCommitCoverage is true while a transfer was in its NoReplay bucket group at each visit
// since the lap started at the newest entry, and each of these visits read every entry it passed.
type solanaCommitCoverage struct {
	// Zero before the first visit.
	lastVisit uint64
	covering  bool
}

// nextSolanaCommitCoverage is the coverage after a bucket visit with the transfer in its group.
// previousBucketVisit is the number of the bucket's previous visit, zero if unknown.
func nextSolanaCommitCoverage(coverage solanaCommitCoverage, previousBucketVisit, visitNumber uint64, startsAtNewestEntry, skippedUnreadEntry bool) solanaCommitCoverage {
	continuous := coverage.lastVisit != 0 && coverage.lastVisit == previousBucketVisit
	return solanaCommitCoverage{
		lastVisit: visitNumber,
		covering:  !skippedUnreadEntry && (startsAtNewestEntry || (continuous && coverage.covering)),
	}
}

// classifyUnresolvedSolanaCommit reports whether a commit is outside the node's history: a
// covering lap ended without it, and the node's retention starts after the earliest commit time.
func classifyUnresolvedSolanaCommit(covering, lapEnded, retentionKnown bool, retentionStart, earliestCommit time.Time) bool {
	return covering && lapEnded && retentionKnown && retentionStart.After(earliestCommit)
}

// keepUnreachableSolanaCommitMark keeps a mark until known retention reaches the earliest
// commit time.
func keepUnreachableSolanaCommitMark(retentionKnown bool, retentionStart, earliestCommit time.Time) bool {
	return !retentionKnown || retentionStart.After(earliestCommit)
}

func earliestSolanaCommitTime(transfer solanaOwnPendingTransfer) time.Time {
	return transfer.pe.msg.Timestamp.Add(-noreplayBucketSearchTimestampMargin)
}

// solanaCommitSearchTracker finds accounted transfers whose commit is older than the node's
// history. A marked transfer stays pending and skips its commit searches.
//
// SECURITY: precondition: only the audit goroutine of its backend uses it.
type solanaCommitSearchTracker struct {
	// Visit numbers increase across all buckets.
	visitCount   uint64
	bucketVisits map[solana.PublicKey]uint64
	coverage     map[string]solanaCommitCoverage
	unreachable  map[string]struct{}
}

// recordBucketVisit numbers a visit of bucket and updates the coverage of each transfer in group.
func (t *solanaCommitSearchTracker) recordBucketVisit(bucket solana.PublicKey, group map[string]solanaOwnPendingTransfer, visit solanaHistoryVisit) {
	if t.bucketVisits == nil {
		t.bucketVisits = make(map[solana.PublicKey]uint64)
		t.coverage = make(map[string]solanaCommitCoverage)
	}
	t.visitCount++
	previous := t.bucketVisits[bucket]
	t.bucketVisits[bucket] = t.visitCount
	for msgId := range group {
		t.coverage[msgId] = nextSolanaCommitCoverage(t.coverage[msgId], previous, t.visitCount, visit.startsAtNewestEntry, visit.skippedUnreadEntry)
	}
}

func (t *solanaCommitSearchTracker) isUnreachable(msgId string) bool {
	_, marked := t.unreachable[msgId]
	return marked
}

func (t *solanaCommitSearchTracker) markUnreachable(msgId string) {
	if t.unreachable == nil {
		t.unreachable = make(map[string]struct{})
	}
	t.unreachable[msgId] = struct{}{}
}

// prune keeps the transfers of own and the buckets visited after firstVisitOfAudit.
func (t *solanaCommitSearchTracker) prune(own map[solana.PublicKey]solanaOwnPendingTransfer, firstVisitOfAudit uint64) {
	pending := make(map[string]struct{}, len(own))
	for _, transfer := range own {
		pending[transfer.pe.msgId] = struct{}{}
	}
	for msgId := range t.coverage {
		if _, kept := pending[msgId]; !kept {
			delete(t.coverage, msgId)
		}
	}
	for msgId := range t.unreachable {
		if _, kept := pending[msgId]; !kept {
			delete(t.unreachable, msgId)
		}
	}
	for bucket, visit := range t.bucketVisits {
		if visit <= firstVisitOfAudit {
			delete(t.bucketVisits, bucket)
		}
	}
}

// solanaRetention is the node's retention start, read at most once per audit.
type solanaRetention struct {
	read  bool
	known bool
	start time.Time
}

func (acct *Accountant) readSolanaRetention(ctx context.Context, b *solanaBackend, retention *solanaRetention) (bool, time.Time) {
	if !retention.read {
		retention.read = true
		start, err := b.conn.FirstAvailableBlockTime(ctx)
		if err != nil {
			b.metrics.auditErrors.Inc()
			acct.logger.Error("failed to read the retention start of the solana node", zap.String("backend", b.tag), zap.Error(err))
		} else {
			retention.known = true
			retention.start = start
		}
	}
	return retention.known, retention.start
}

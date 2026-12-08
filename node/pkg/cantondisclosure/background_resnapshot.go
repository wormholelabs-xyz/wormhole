package cantondisclosure

import (
	"context"
	"fmt"
	"time"

	"go.uber.org/zap"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
)

const logMessageResnapshotFullReadEndedEarly = "resnapshot full read ended early; compared the singletons and, for an index with a complete bootstrap read, the received replay nodes"

const logMessageResnapshotComparisonFailed = "resnapshot comparison failed"

// resnapshotOutcomeKind is what the writer does after a resnapshot comparison.
type resnapshotOutcomeKind int

const (
	resnapshotOutcomeNoAction resnapshotOutcomeKind = iota + 1
	// resnapshotOutcomeRebuild: a replacement build; the index keeps serving lookups meanwhile.
	resnapshotOutcomeRebuild
	// resnapshotOutcomeSuspendAndRebuild: a missing or stale contract; lookups stop until the replacement serves.
	resnapshotOutcomeSuspendAndRebuild
)

func (kind resnapshotOutcomeKind) String() string {
	switch kind {
	case resnapshotOutcomeNoAction:
		return "no_action"
	case resnapshotOutcomeRebuild:
		return "rebuild"
	case resnapshotOutcomeSuspendAndRebuild:
		return "suspend_and_rebuild"
	default:
		return fmt.Sprintf("unknown_resnapshot_outcome_%d", int(kind))
	}
}

// resnapshotOutcome is the decision of one resnapshot comparison. rebuildReason is empty exactly for
// resnapshotOutcomeNoAction. replayNodeTruncation and comparison are the evidence for the log and the metrics.
type resnapshotOutcome struct {
	kind                 resnapshotOutcomeKind
	rebuildReason        IndexRebuildReason
	err                  error
	replayNodeTruncation cantonclient.ReplayNodeTruncation
	// comparison is nil when the decision needs no comparison.
	comparison *SnapshotComparison
}

func noActionResnapshotOutcome(replayNodeTruncation cantonclient.ReplayNodeTruncation, comparison *SnapshotComparison) resnapshotOutcome {
	return resnapshotOutcome{kind: resnapshotOutcomeNoAction, replayNodeTruncation: replayNodeTruncation, comparison: comparison}
}

func rebuildResnapshotOutcome(reason IndexRebuildReason, err error, replayNodeTruncation cantonclient.ReplayNodeTruncation) resnapshotOutcome {
	if reason == "" {
		panic("cantondisclosure: resnapshot rebuild without a reason")
	}
	return resnapshotOutcome{kind: resnapshotOutcomeRebuild, rebuildReason: reason, err: err, replayNodeTruncation: replayNodeTruncation}
}

// suspendAndRebuildResnapshotOutcome requires a complete read or one that ended early.
func suspendAndRebuildResnapshotOutcome(comparison SnapshotComparison, replayNodeTruncation cantonclient.ReplayNodeTruncation) resnapshotOutcome {
	if comparison.MissingFromIndexCount() == 0 && comparison.StaleInIndexCount() == 0 {
		panic("cantondisclosure: resnapshot suspension without a missing or stale contract")
	}
	if replayNodeTruncation != cantonclient.ReplayNodeTruncationNone && !replayNodeTruncation.EndsTheFullReadEarly() {
		panic(fmt.Sprintf("cantondisclosure: resnapshot suspension after a %s truncation", replayNodeTruncation))
	}
	return resnapshotOutcome{
		kind:                 resnapshotOutcomeSuspendAndRebuild,
		rebuildReason:        IndexRebuildReasonResnapshotDifference,
		replayNodeTruncation: replayNodeTruncation,
		comparison:           &comparison,
	}
}

// convertedResnapshotRead is a snapshot read at the frozen offset. contracts and conversionErr are set only for the
// reads that decideResnapshotOutcome compares: a comparable frozen state with a snapshot without truncation, and any
// frozen state with a snapshot whose full read ended early.
type convertedResnapshotRead struct {
	replayNodeTruncation cantonclient.ReplayNodeTruncation
	contracts            []IndexedCoreContract
	conversionErr        error
}

// convertResnapshotRead converts the snapshot contracts when decideResnapshotOutcome compares them.
func convertResnapshotRead(frozen frozenResnapshotState, snapshot cantonclient.ActiveCoreContracts) convertedResnapshotRead {
	converted := convertedResnapshotRead{replayNodeTruncation: snapshot.ReplayNodeTruncation()}
	comparesACompleteRead := frozen.variant == frozenResnapshotVariantComparableState && converted.replayNodeTruncation == cantonclient.ReplayNodeTruncationNone
	if !comparesACompleteRead && !converted.replayNodeTruncation.EndsTheFullReadEarly() {
		return converted
	}
	contracts, err := indexedContractsFromSnapshotOf(snapshot.Contracts(), frozen.guardianGovernance)
	if err != nil {
		converted.conversionErr = fmt.Errorf("cantondisclosure: snapshot at offset %d: %w", frozen.offset, err)
		return converted
	}
	converted.contracts = contracts
	return converted
}

// decideResnapshotOutcome compares a snapshot read at frozen.offset with the frozen state at that offset.
// SECURITY: a resnapshot whose full read ends early rebuilds only on a missing or stale singleton, or on a received
// node that a comparable frozen state lacks: its snapshot can lack nodes that the index learned from the update
// stream. An index whose bootstrap full read ended early rebuilds after a resnapshot full read completes, and refuses
// a replacement whose full read ends early.
func decideResnapshotOutcome(frozen frozenResnapshotState, snapshot convertedResnapshotRead) resnapshotOutcome {
	switch frozen.variant {
	case frozenResnapshotVariantFullReadProbe:
		if frozen.liveContractsByID != nil {
			panic("cantondisclosure: full read probe holds live contracts")
		}
	case frozenResnapshotVariantComparableState:
		if frozen.liveContractsByID == nil {
			panic("cantondisclosure: comparable frozen state without live contracts")
		}
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown frozen resnapshot variant %d", int(frozen.variant)))
	}
	if frozen.liveSingletonsByID == nil {
		panic("cantondisclosure: frozen state without live singletons")
	}
	truncation := snapshot.replayNodeTruncation
	if truncation.EndsTheFullReadEarly() {
		return decideEarlyEndedResnapshotOutcome(frozen, snapshot)
	}
	if frozen.variant == frozenResnapshotVariantFullReadProbe {
		return rebuildResnapshotOutcome(IndexRebuildReasonFullReadCompleted, nil, truncation)
	}
	if truncation != cantonclient.ReplayNodeTruncationNone {
		return rebuildResnapshotOutcome(IndexRebuildReasonSnapshotReplayNodeLimit, nil, truncation)
	}
	if snapshot.conversionErr != nil {
		return rebuildResnapshotOutcome(IndexRebuildReasonResnapshotDifference, snapshot.conversionErr, truncation)
	}
	comparison, err := compareSnapshotWithLiveContracts(frozen.offset, snapshot.contracts, frozen.liveContractsByID)
	if err != nil {
		return rebuildResnapshotOutcome(IndexRebuildReasonResnapshotDifference, err, truncation)
	}
	if comparison.Offset() != frozen.offset {
		panic("cantondisclosure: snapshot comparison at another offset than the frozen state")
	}
	if comparison.MissingFromIndexCount() > 0 || comparison.StaleInIndexCount() > 0 {
		return suspendAndRebuildResnapshotOutcome(comparison, truncation)
	}
	return noActionResnapshotOutcome(truncation, &comparison)
}

// decideEarlyEndedResnapshotOutcome checks a snapshot whose full read ended early for drift: the singletons exactly,
// and for a comparable frozen state each received GuardianGovernanceReplayNode.
func decideEarlyEndedResnapshotOutcome(frozen frozenResnapshotState, snapshot convertedResnapshotRead) resnapshotOutcome {
	truncation := snapshot.replayNodeTruncation
	if !truncation.EndsTheFullReadEarly() {
		panic(fmt.Sprintf("cantondisclosure: early-ended resnapshot decision for truncation %s", truncation))
	}
	if snapshot.conversionErr != nil {
		return rebuildResnapshotOutcome(IndexRebuildReasonResnapshotDifference, snapshot.conversionErr, truncation)
	}
	comparison, err := compareEarlyEndedSnapshotSingletons(frozen.offset, snapshot.contracts, frozen.liveSingletonsByID)
	if err != nil {
		return rebuildResnapshotOutcome(IndexRebuildReasonResnapshotDifference, err, truncation)
	}
	if frozen.variant == frozenResnapshotVariantComparableState {
		comparison.recordReceivedReplayNodeDifferences(snapshot.contracts, frozen.liveContractsByID)
	}
	if comparison.Offset() != frozen.offset {
		panic("cantondisclosure: snapshot comparison at another offset than the frozen state")
	}
	if comparison.MissingFromIndexCount() > 0 || comparison.StaleInIndexCount() > 0 {
		return suspendAndRebuildResnapshotOutcome(comparison, truncation)
	}
	return noActionResnapshotOutcome(truncation, &comparison)
}

// resnapshotComparison is a background read and comparison at frozenOffset of frozenIndex.
type resnapshotComparison struct {
	frozenIndex  *CoreContractIndex
	frozenOffset int64
	startedAt    time.Time
	cancel       context.CancelFunc
	// canceled: a replacement superseded the comparison; the loop drops its outcome.
	canceled bool
	// outcome receives exactly one value; done closes after it.
	outcome chan resnapshotOutcome
	done    chan struct{}
}

// handleResnapshotTick runs the byte cap check on every tick, then starts a comparison when none, no replacement and
// no swap is pending.
func (session *ledgerFollowSession) handleResnapshotTick(ctx context.Context) {
	if session.replacement != nil || session.followed.swapPending {
		return
	}
	// The left-out flag can turn on after the freeze of a running comparison.
	indexStatus := session.followed.index.Status()
	if indexStatus.ReplayNodesLeftOutAtByteBudget && !indexStatus.BootstrapFullReadEndedEarly {
		session.writer.logger.Warn("building a replacement core disclosure index", zap.String("reason", string(IndexRebuildReasonByteCapRetry)))
		session.startReplacementBuild(ctx, IndexRebuildReasonByteCapRetry)
		return
	}
	if session.comparison != nil {
		return
	}
	session.startResnapshotComparison(ctx, session.followed.index.freezeForResnapshot())
}

// startResnapshotComparison reads at frozen.offset and decides in a background goroutine that reads only frozen.
// The writer goroutine acts on the outcome.
func (session *ledgerFollowSession) startResnapshotComparison(ctx context.Context, frozen frozenResnapshotState) {
	if session.comparison != nil {
		panic("cantondisclosure: second resnapshot comparison")
	}
	if session.replacement != nil {
		panic("cantondisclosure: resnapshot comparison during a replacement build")
	}
	comparisonCtx, cancel := context.WithCancel(ctx)
	comparison := &resnapshotComparison{
		frozenIndex:  session.followed.index,
		frozenOffset: frozen.offset,
		startedAt:    time.Now(),
		cancel:       cancel,
		outcome:      make(chan resnapshotOutcome, 1),
		done:         make(chan struct{}),
	}
	writer := session.writer
	go func() {
		defer close(comparison.done)
		comparison.outcome <- writer.readAndDecideResnapshotOutcome(comparisonCtx, frozen) //nolint:channelcheck // capacity 1, one send per comparison
	}()
	session.comparison = comparison
	resnapshotComparisonRunningGauge.Set(1)
}

// readAndDecideResnapshotOutcome is the body of the comparison goroutine. A read failure retries at the next tick:
// a pruned offset included, since the stream reports its own pruning.
func (writer *CoreContractIndexWriter) readAndDecideResnapshotOutcome(ctx context.Context, frozen frozenResnapshotState) resnapshotOutcome {
	snapshot, err := writer.reader.ReadActiveCoreContracts(ctx, frozen.offset, writer.snapshotReplayNodeLimit, writer.snapshotReadTimeouts)
	if ctx.Err() != nil {
		return noActionResnapshotOutcome(cantonclient.ReplayNodeTruncationNone, nil)
	}
	if err != nil {
		resnapshotFailuresCounter.Inc()
		writer.logger.Warn("resnapshot read failed", zap.Int64("frozenOffset", frozen.offset), zap.Bool("prunedOffset", cantonclient.IsPrunedOffsetError(err)), zap.Error(err))
		return noActionResnapshotOutcome(cantonclient.ReplayNodeTruncationNone, nil)
	}
	converted := convertResnapshotRead(frozen, snapshot)
	if ctx.Err() != nil {
		return noActionResnapshotOutcome(cantonclient.ReplayNodeTruncationNone, nil)
	}
	outcome := decideResnapshotOutcome(frozen, converted)
	if ctx.Err() != nil {
		return noActionResnapshotOutcome(cantonclient.ReplayNodeTruncationNone, nil)
	}
	writer.recordResnapshotOutcome(frozen.offset, outcome, snapshot.ReplayNodeTruncationCauses())
	return outcome
}

// recordResnapshotOutcome logs the outcome and counts each truncation cause, the failure and the differences.
// truncationCauses starts with outcome.replayNodeTruncation.
func (writer *CoreContractIndexWriter) recordResnapshotOutcome(frozenOffset int64, outcome resnapshotOutcome, truncationCauses []cantonclient.ReplayNodeTruncation) {
	truncation := outcome.replayNodeTruncation
	if truncation == cantonclient.ReplayNodeTruncationNone && len(truncationCauses) != 0 {
		panic("cantondisclosure: resnapshot truncation causes without a truncation")
	}
	if truncation != cantonclient.ReplayNodeTruncationNone && (len(truncationCauses) == 0 || truncationCauses[0] != truncation) {
		panic("cantondisclosure: resnapshot truncation causes do not start with the truncation")
	}
	if truncation.EndsTheFullReadEarly() {
		recordSnapshotReplayNodeTruncationCauses(truncationCauses)
		writer.logger.Warn(logMessageResnapshotFullReadEndedEarly, zap.Int64("frozenOffset", frozenOffset), zap.Strings("causes", replayNodeTruncationCauseTexts(truncationCauses)))
	}
	if outcome.rebuildReason == IndexRebuildReasonSnapshotReplayNodeLimit {
		recordSnapshotReplayNodeTruncationCauses(truncationCauses)
	}
	if outcome.rebuildReason == IndexRebuildReasonResnapshotDifference && outcome.err != nil {
		resnapshotFailuresCounter.Inc()
		writer.logger.Error(logMessageResnapshotComparisonFailed, zap.Int64("frozenOffset", frozenOffset), zap.String("truncation", truncation.String()), zap.Error(outcome.err))
	}
	if outcome.comparison == nil {
		return
	}
	comparison := *outcome.comparison
	recordSnapshotComparisonMetrics(comparison)
	if comparison.MatchesIndex() {
		writer.logger.Info("resnapshot matches the index", zap.Int64("frozenOffset", frozenOffset))
		return
	}
	writer.logger.Warn("resnapshot differs from the index",
		zap.Int64("frozenOffset", frozenOffset),
		zap.Int("missingFromIndex", comparison.MissingFromIndexCount()),
		zap.Int("staleInIndex", comparison.StaleInIndexCount()),
		zap.Int("contentMismatch", comparison.ContentMismatchCount()),
		zap.Any("firstDifferences", firstSnapshotDifferencesForLog(comparison)),
	)
}

// resnapshotOutcomes is the outcome channel of the running comparison; nil blocks forever in a select.
func (session *ledgerFollowSession) resnapshotOutcomes() <-chan resnapshotOutcome {
	if session.comparison == nil {
		return nil
	}
	return session.comparison.outcome
}

// applyResnapshotOutcome clears the comparison, then acts on outcome unless a replacement superseded it.
// An outcome is conservative: a missing contract archived after the freeze still marks an update the index lost.
func (session *ledgerFollowSession) applyResnapshotOutcome(ctx context.Context, outcome resnapshotOutcome) {
	comparison := session.comparison
	if comparison == nil {
		panic("cantondisclosure: resnapshot outcome without a comparison")
	}
	// The goroutine closes done right after its one send.
	<-comparison.done
	session.finishResnapshotComparison()
	if comparison.canceled {
		session.writer.logger.Info("dropped the outcome of a superseded resnapshot comparison", zap.Int64("frozenOffset", comparison.frozenOffset), zap.String("outcome", outcome.kind.String()))
		return
	}
	if session.followed.index != comparison.frozenIndex {
		panic("cantondisclosure: resnapshot outcome for another index than the followed index")
	}
	if session.followed.index.Status().Offset < comparison.frozenOffset {
		panic("cantondisclosure: followed index offset is below the frozen offset")
	}
	if session.replacement != nil {
		panic("cantondisclosure: resnapshot outcome during a replacement build")
	}
	switch outcome.kind {
	case resnapshotOutcomeNoAction:
		if outcome.rebuildReason != "" {
			panic("cantondisclosure: resnapshot no-action outcome with a rebuild reason")
		}
	case resnapshotOutcomeRebuild:
		session.writer.logger.Warn("building a replacement core disclosure index", zap.String("reason", string(outcome.rebuildReason)), zap.Error(outcome.err))
		session.startReplacementBuild(ctx, outcome.rebuildReason)
	case resnapshotOutcomeSuspendAndRebuild:
		session.followed.index.SuspendLookupsUntilReplaced()
		session.writer.logger.Warn("building a replacement core disclosure index", zap.String("reason", string(outcome.rebuildReason)))
		session.startReplacementBuild(ctx, outcome.rebuildReason)
	default:
		panic(fmt.Sprintf("cantondisclosure: unknown resnapshot outcome %d", int(outcome.kind)))
	}
}

// applyReadyResnapshotOutcome polls the outcome channel once and applies an arrived outcome.
func (session *ledgerFollowSession) applyReadyResnapshotOutcome(ctx context.Context) {
	select {
	case outcome := <-session.resnapshotOutcomes():
		session.applyResnapshotOutcome(ctx, outcome)
	default:
	}
}

// cancelResnapshotComparison cancels a running comparison and returns at once. The handle stays until done closes,
// which keeps the comparison reads to one at a time.
func (session *ledgerFollowSession) cancelResnapshotComparison() {
	if session.comparison == nil {
		return
	}
	session.comparison.cancel()
	session.comparison.canceled = true
}

// stopResnapshotComparison cancels a running comparison and waits up to backgroundStopTimeout. Call it only at the
// end of a session.
func (session *ledgerFollowSession) stopResnapshotComparison() {
	if session.comparison == nil {
		return
	}
	session.cancelResnapshotComparison()
	session.writer.waitForBackgroundStop(session.comparison.done, "resnapshot comparison")
	session.finishResnapshotComparison()
}

// finishResnapshotComparison releases the comparison context and clears the handle. Call it after done closed or
// after the stop wait ended.
func (session *ledgerFollowSession) finishResnapshotComparison() {
	session.comparison.cancel()
	resnapshotComparisonDurationHistogram.Observe(time.Since(session.comparison.startedAt).Seconds())
	resnapshotComparisonRunningGauge.Set(0)
	session.comparison = nil
}

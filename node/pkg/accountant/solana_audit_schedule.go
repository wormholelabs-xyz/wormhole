package accountant

import "time"

const (
	minSolanaAuditSpacing = time.Minute
	// guardianSetNotLoadedAuditRetry must be at most minSolanaAuditSpacing.
	guardianSetNotLoadedAuditRetry = 10 * time.Second

	minSolanaAuditSpacingNs          = uint64(minSolanaAuditSpacing)
	guardianSetNotLoadedAuditRetryNs = uint64(guardianSetNotLoadedAuditRetry)
)

type solanaAuditTrigger uint8

const (
	solanaAuditTriggerTick solanaAuditTrigger = iota + 1
	solanaAuditTriggerRequest
	solanaAuditTriggerWake
)

type solanaAuditDecision uint8

const (
	solanaAuditDecisionWait solanaAuditDecision = iota + 1
	solanaAuditDecisionStart
)

type solanaAuditOutcome uint8

const (
	solanaAuditFinished solanaAuditOutcome = iota + 1
	solanaAuditAwaitsGuardianSet
)

// solanaAuditSchedule is the scheduler state of one audit loop. Times are nanoseconds since
// the loop started. wakeAtNs is zero when wakeArmed is false.
type solanaAuditSchedule struct {
	hasStartedAudit      bool
	lastAuditStartedAtNs uint64
	wakeArmed            bool
	wakeAtNs             uint64
}

// nextSolanaAuditDecision decides whether trigger at nowNs starts an audit. An armed wake
// absorbs ticks and requests. A tick or request inside the spacing arms the wake at the
// spacing.
//
// SECURITY: precondition: nowNs is at least lastAuditStartedAtNs and at most math.MaxInt64.
func nextSolanaAuditDecision(schedule solanaAuditSchedule, trigger solanaAuditTrigger, nowNs uint64) (solanaAuditSchedule, solanaAuditDecision) {
	if trigger == solanaAuditTriggerWake {
		if !schedule.wakeArmed {
			return schedule, solanaAuditDecisionWait
		}
		schedule.wakeArmed = false
		schedule.wakeAtNs = 0
		return schedule, solanaAuditDecisionStart
	}
	if schedule.wakeArmed {
		return schedule, solanaAuditDecisionWait
	}
	if schedule.hasStartedAudit && nowNs-schedule.lastAuditStartedAtNs < minSolanaAuditSpacingNs {
		schedule.wakeArmed = true
		schedule.wakeAtNs = schedule.lastAuditStartedAtNs + minSolanaAuditSpacingNs
		return schedule, solanaAuditDecisionWait
	}
	return schedule, solanaAuditDecisionStart
}

// recordSolanaAuditOutcome records an attempt that started at startedAtNs. An attempt that
// awaits the guardian set keeps the last start and arms the retry.
//
// SECURITY: precondition: startedAtNs <= finishedAtNs <= math.MaxInt64 - guardianSetNotLoadedAuditRetryNs.
func recordSolanaAuditOutcome(schedule solanaAuditSchedule, outcome solanaAuditOutcome, startedAtNs uint64, finishedAtNs uint64) solanaAuditSchedule {
	if outcome == solanaAuditAwaitsGuardianSet {
		schedule.wakeArmed = true
		schedule.wakeAtNs = finishedAtNs + guardianSetNotLoadedAuditRetryNs
		return schedule
	}
	return solanaAuditSchedule{hasStartedAudit: true, lastAuditStartedAtNs: startedAtNs}
}

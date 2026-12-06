package canton

import (
	"fmt"
	"sync"
)

// resumePosition is where the next subscription starts: resumeAtLedgerEnd until the first claim, then
// resumeAfterOffset.
type resumePosition interface {
	isResumePosition()
}

// resumeAtLedgerEnd: no Run claimed the cursor; the first claim stores its ledger end.
type resumeAtLedgerEnd struct{}

// resumeAfterOffset: the next subscription starts after beginExclusive; offset 0 is the ledger begin.
type resumeAfterOffset struct {
	beginExclusive int64
}

func (resumeAtLedgerEnd) isResumePosition() {}

func (resumeAfterOffset) isResumePosition() {}

// streamResumeCursor holds the resume position. It is in memory only and outlives supervisor restarts of Run, because
// the Watcher does. Only the data pump of the newest Run moves it.
type streamResumeCursor struct {
	mu sync.Mutex
	// position nil is resumeAtLedgerEnd, so the zero cursor is valid.
	position    resumePosition
	newestRunID uint64
}

func (cursor *streamResumeCursor) positionLocked() resumePosition {
	if cursor.position == nil {
		return resumeAtLedgerEnd{}
	}
	return cursor.position
}

// claimForRun gives the newest Run sole ownership. It returns the stored offset, or stores and returns
// ledgerEnd when none is set, so a Run that fails before its first transaction cannot skip ahead (F-19).
func (cursor *streamResumeCursor) claimForRun(ledgerEnd int64) (runID uint64, beginExclusive int64, isResumed bool) {
	if ledgerEnd < 0 {
		panic(fmt.Sprintf("canton: negative ledger end %d", ledgerEnd))
	}
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	cursor.newestRunID++
	switch position := cursor.positionLocked().(type) {
	case resumeAfterOffset:
		if position.beginExclusive < 0 {
			panic("canton: negative resume offset")
		}
		return cursor.newestRunID, position.beginExclusive, true
	case resumeAtLedgerEnd:
		cursor.position = resumeAfterOffset{beginExclusive: ledgerEnd}
		return cursor.newestRunID, ledgerEnd, false
	default:
		panic(fmt.Sprintf("canton: unknown resume position %T", position))
	}
}

// advanceForRun stores offset if runID is the newest Run. It returns false for an older Run, whose pump must stop.
func (cursor *streamResumeCursor) advanceForRun(runID uint64, offset int64) bool {
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	if runID != cursor.newestRunID {
		return false
	}
	switch position := cursor.positionLocked().(type) {
	case resumeAfterOffset:
		if offset < position.beginExclusive {
			panic(fmt.Sprintf("canton: resume offset %d moves back from %d", offset, position.beginExclusive))
		}
		cursor.position = resumeAfterOffset{beginExclusive: offset}
		return true
	case resumeAtLedgerEnd:
		panic("canton: advance of a resume cursor that is not set")
	default:
		panic(fmt.Sprintf("canton: unknown resume position %T", position))
	}
}

// storedOffset returns the offset and whether a Run claimed the cursor.
func (cursor *streamResumeCursor) storedOffset() (int64, bool) {
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	switch position := cursor.positionLocked().(type) {
	case resumeAfterOffset:
		return position.beginExclusive, true
	case resumeAtLedgerEnd:
		return 0, false
	default:
		panic(fmt.Sprintf("canton: unknown resume position %T", position))
	}
}

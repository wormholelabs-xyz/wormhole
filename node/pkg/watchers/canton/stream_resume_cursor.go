package canton

import (
	"fmt"
	"sync"
)

// streamResumeCursor is the exclusive offset the next subscription starts after. It is in memory only and outlives
// supervisor restarts of Run, because the Watcher does. Only the data pump of the newest Run moves it.
type streamResumeCursor struct {
	mu sync.Mutex
	// offset is valid only when isSet; offset 0 is the ledger begin.
	offset      int64
	isSet       bool
	newestRunID uint64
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
	if cursor.isSet {
		if cursor.offset < 0 {
			panic("canton: negative resume offset")
		}
		return cursor.newestRunID, cursor.offset, true
	}
	cursor.offset = ledgerEnd
	cursor.isSet = true
	return cursor.newestRunID, ledgerEnd, false
}

// advanceForRun stores offset if runID is the newest Run. It returns false for an older Run, whose pump must stop.
func (cursor *streamResumeCursor) advanceForRun(runID uint64, offset int64) bool {
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	if runID != cursor.newestRunID {
		return false
	}
	if !cursor.isSet {
		panic("canton: advance of a resume cursor that is not set")
	}
	if offset < cursor.offset {
		panic(fmt.Sprintf("canton: resume offset %d moves back from %d", offset, cursor.offset))
	}
	cursor.offset = offset
	return true
}

// resetForRun clears the cursor if runID is the newest Run, so the next Run starts at its ledger end.
func (cursor *streamResumeCursor) resetForRun(runID uint64) bool {
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	if runID != cursor.newestRunID {
		return false
	}
	cursor.offset = 0
	cursor.isSet = false
	return true
}

// storedOffset returns the offset and whether it is set.
func (cursor *streamResumeCursor) storedOffset() (int64, bool) {
	cursor.mu.Lock()
	defer cursor.mu.Unlock()
	return cursor.offset, cursor.isSet
}

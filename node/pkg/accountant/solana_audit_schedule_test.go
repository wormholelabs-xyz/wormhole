package accountant

import (
	"context"
	"sync"
	"testing"
	"testing/synctest"
	"time"

	"github.com/certusone/wormhole/node/pkg/common"
	ethCommon "github.com/ethereum/go-ethereum/common"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// runSolanaAuditLoop runs the audit loop of the WTT backend in the bubble and returns a stop
// function that waits for the loop to end.
func runSolanaAuditLoop(t *testing.T, acct *Accountant) (stop func()) {
	t.Helper()
	ctx, cancel := context.WithCancel(context.Background())
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		_ = acct.solanaAudit(ctx, acct.solana)
	}()
	return func() {
		cancel()
		wg.Wait()
	}
}

// advanceTo sleeps the bubble clock to start+offset and waits for the loop to block.
func advanceTo(start time.Time, offset time.Duration) {
	time.Sleep(time.Until(start.Add(offset)))
	synctest.Wait()
}

func TestSolanaAuditDefersRequestInsideSpacing(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()
		acct, conn, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{enforce: true})
		start := time.Now()
		stop := runSolanaAuditLoop(t, acct)
		defer stop()

		acct.solana.requestAudit()
		advanceTo(start, time.Second)
		require.Equal(t, 1, conn.BalanceCallCount())

		advanceTo(start, 10*time.Second)
		acct.solana.requestAudit()
		advanceTo(start, minSolanaAuditSpacing-time.Second)
		assert.Equal(t, 1, conn.BalanceCallCount(), "a request inside the spacing waits")
		advanceTo(start, minSolanaAuditSpacing+time.Second)
		assert.Equal(t, 2, conn.BalanceCallCount(), "the deferred request runs at the spacing")
	})
}

func TestSolanaAuditTickObeysSpacing(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()
		acct, conn, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{enforce: true})
		start := time.Now()
		stop := runSolanaAuditLoop(t, acct)
		defer stop()

		advanceTo(start, auditInterval-30*time.Second)
		acct.solana.requestAudit()
		synctest.Wait()
		require.Equal(t, 1, conn.BalanceCallCount())

		advanceTo(start, auditInterval+10*time.Second)
		assert.Equal(t, 1, conn.BalanceCallCount(), "the tick waits for the spacing")
		advanceTo(start, auditInterval+31*time.Second)
		assert.Equal(t, 2, conn.BalanceCallCount())
	})
}

func TestSolanaAuditRetriesWhenGuardianSetNotLoaded(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()
		acct, conn, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{enforce: true})
		guardianSet := acct.gst.Get()
		acct.gst = common.NewGuardianSetState(nil)
		start := time.Now()
		stop := runSolanaAuditLoop(t, acct)
		defer stop()

		acct.solana.requestAudit()
		advanceTo(start, time.Second)
		require.Equal(t, 0, conn.BalanceCallCount())
		acct.gst.Set(guardianSet)
		acct.solana.requestAudit()

		advanceTo(start, guardianSetNotLoadedAuditRetry-time.Second)
		assert.Equal(t, 0, conn.BalanceCallCount(), "a request while the retry is armed waits for it")
		advanceTo(start, guardianSetNotLoadedAuditRetry+time.Second)
		assert.Equal(t, 1, conn.BalanceCallCount(), "the retry runs once the guardian set loads")
		advanceTo(start, guardianSetNotLoadedAuditRetry+minSolanaAuditSpacing-time.Second)
		assert.Equal(t, 1, conn.BalanceCallCount(), "one audit for the retry and the absorbed request")
	})
}

func TestSolanaAuditDoesNotRetryWhenGuardianNotInSet(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		ctx, cancel := context.WithCancel(context.Background())
		defer cancel()
		acct, conn, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{enforce: true})
		guardianSet := acct.gst.Get()
		acct.gst = common.NewGuardianSetState(nil)
		acct.gst.Set(&common.GuardianSet{Index: 0, Keys: []ethCommon.Address{{0x01}}})
		start := time.Now()
		stop := runSolanaAuditLoop(t, acct)
		defer stop()

		acct.solana.requestAudit()
		advanceTo(start, time.Second)
		acct.gst.Set(guardianSet)
		advanceTo(start, auditInterval-time.Second)
		assert.Equal(t, 0, conn.BalanceCallCount(), "an attempt by a guardian outside the set waits for the next trigger")
	})
}

func TestSolanaAuditOutcome(t *testing.T) {
	ctx := context.Background()
	acct, _, _ := newSolanaTestAccountant(t, ctx, solanaTestOpts{enforce: true})
	guardianSet := acct.gst.Get()

	acct.gst = common.NewGuardianSetState(nil)
	assert.Equal(t, solanaAuditAwaitsGuardianSet, acct.runSolanaAudit(ctx, acct.solana))
	acct.gst.Set(&common.GuardianSet{Index: 0, Keys: []ethCommon.Address{{0x01}}})
	assert.Equal(t, solanaAuditFinished, acct.runSolanaAudit(ctx, acct.solana))
	acct.gst.Set(guardianSet)
	assert.Equal(t, solanaAuditFinished, acct.runSolanaAudit(ctx, acct.solana))
}

func TestGuardianSetRetryIsAtMostAuditSpacing(t *testing.T) {
	assert.LessOrEqual(t, guardianSetNotLoadedAuditRetry, minSolanaAuditSpacing)
}

func TestSolanaAlreadyAccountedRequestsAuditAfterGrace(t *testing.T) {
	tests := []struct {
		name            string
		code            uint32
		settleBeforeEnd bool
		wantRequests    int
	}{
		{name: "already accounted, still pending", code: solanaErrAlreadyAccounted, wantRequests: 1},
		{name: "already accounted, settled by the live event", code: solanaErrAlreadyAccounted, settleBeforeEnd: true},
		{name: "already signed", code: solanaErrAlreadySigned},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			synctest.Test(t, func(t *testing.T) {
				f := activeLedgerFamilies()[0]
				ctx, cancel := context.WithCancel(context.Background())
				defer cancel()
				acct, _, _ := newSolanaTestAccountant(t, ctx, f.opts)
				pe := submitTestPendingTransfer(t, acct, f.transfer(t, 91))
				start := time.Now()

				disposition := acct.handleSolanaTxError(acct.solana, &solanaSubmission{msgId: pe.msgId, msg: pe.msg}, customTxError(tt.code), "preflight")
				assert.NotEqual(t, solanaTxRetryNextRound, disposition)
				advanceTo(start, solanaCommitFinalityGrace-time.Second)
				assert.Empty(t, acct.solana.auditRequests, "the live event gets the grace period")
				if tt.settleBeforeEnd {
					require.True(t, reportSolanaDigest(acct, f, pe, pe.vaaDigest))
				}
				advanceTo(start, solanaCommitFinalityGrace+time.Second)
				assert.Len(t, acct.solana.auditRequests, tt.wantRequests)
			})
		})
	}
}

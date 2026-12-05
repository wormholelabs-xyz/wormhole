package canton

import (
	"context"
	"errors"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/certusone/wormhole/node/pkg/supervisor"
	ethcommon "github.com/ethereum/go-ethereum/common"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
)

// startWatcher runs Run under a supervisor with an injected fake client; the
// supervisor restarts Run on error as in guardiand.
func startWatcher(t *testing.T, fake *fakeClient) (<-chan *common.MessagePublication, chan<- *gossipv1.ObservationRequest) {
	t.Helper()
	return startWatcherWith(t, fake, testUpgradeWindowPackageIDs(t))
}

func startWatcherWith(t *testing.T, fake *fakeClient, acceptedPackageIDs cantonclient.AcceptedPackageIDs) (<-chan *common.MessagePublication, chan<- *gossipv1.ObservationRequest) {
	t.Helper()
	return startWatcherWithMode(t, fake, acceptedPackageIDs, true, defaultPackageMetadataRecheckInterval)
}

// startWatcherWithMode uses the test approved list, so test package ids pass outside unsafe dev mode.
func startWatcherWithMode(t *testing.T, fake *fakeClient, acceptedPackageIDs cantonclient.AcceptedPackageIDs, unsafeDevMode bool, packageMetadataRecheckInterval time.Duration) (<-chan *common.MessagePublication, chan<- *gossipv1.ObservationRequest) {
	t.Helper()
	msgC := make(chan *common.MessagePublication, 16)
	obsvReqC := make(chan *gossipv1.ObservationRequest, 4)

	w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", acceptedPackageIDs, guardianGovernanceReadScope(t), AuthConfig{}, unsafeDevMode, msgC, obsvReqC)
	require.NoError(t, err)
	w.packageMetadataRecheckInterval = packageMetadataRecheckInterval
	runWatcherUnderSupervisor(t, w, fake)
	return msgC, obsvReqC
}

// runWatcherUnderSupervisor injects the fake client and runs w until the test ends. A nil processor guardian set
// becomes one that holds a set.
func runWatcherUnderSupervisor(t *testing.T, w *Watcher, fake *fakeClient) {
	t.Helper()
	w.cantonClient = fake // inject the fake via the DI seam
	if w.processorGuardianSet == nil {
		w.processorGuardianSet = processorGuardianSetStateWithSet()
	}

	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	supervisor.New(ctx, zap.NewNop(), func(sctx context.Context) error {
		if err := supervisor.Run(sctx, "canton", w.Run); err != nil {
			return err
		}
		<-sctx.Done()
		return nil
	})
}

func testUpgradeWindowPackageIDs(t *testing.T) cantonclient.AcceptedPackageIDs {
	t.Helper()
	accepted, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{PackageIDHex: testRetiringPackageID, AcceptedUntilUTC: retiringDeadlineFromNow(24 * time.Hour)}, time.Now())
	require.NoError(t, err)
	return accepted
}

func sampleEvent(participantOffset int64) cantonclient.CantonMessageEvent {
	return cantonclient.CantonMessageEvent{
		ParticipantOffset: participantOffset,
		UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
		EffectiveAt:       time.Unix(1_700_000_000, 0).UTC(),
		Message: cantonclient.CantonMessage{
			AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent,
			Registrar:           readAsGovernanceParty,
			Owner:               sampleOwner,
			EmitterID:           sampleEmitterID,
			Sequence:            5,
			Nonce:               42,
			Payload:             []byte{0x11, 0x22},
		},
	}
}

// TestRunEmitsObservation proves the data-pump goroutine turns a streamed event
// into a MessagePublication on msgC.
func TestRunEmitsObservation(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 77 // the offset the data pump must stream from
	msgC, _ := startWatcher(t, fake)
	fake.waitSubscribed(t)

	// The watcher must subscribe from the captured ledger end, filtering on the
	// core-bridge template (with its configured package id) and PublishMessage.
	begin, tmpl, choice := fake.subscribeArgs()
	assert.Equal(t, int64(77), begin)
	assert.Equal(t, "PublishMessage", choice)
	assert.Equal(t, cantonclient.TemplateID{AcceptedPackageIDs: testUpgradeWindowPackageIDs(t), ModuleName: "Wormhole.Core.State", EntityName: "Emitter"}, tmpl)

	fake.pushEvent(sampleEvent(100))

	select {
	case mp := <-msgC:
		assert.False(t, mp.IsReobservation)
		assert.Equal(t, vaa.ChainIDCanton, mp.EmitterChain)
		assert.Equal(t, uint64(5), mp.Sequence)
		assert.Equal(t, uint32(42), mp.Nonce)
		assert.Equal(t, []byte{0x11, 0x22}, mp.Payload)
		assert.Equal(t, DeriveEmitterAddress(readAsGovernanceParty, sampleOwner, sampleEmitterID), mp.EmitterAddress)
		assert.Equal(t, mustParseUpdateID(sampleUpdateIDHex).TxID(), mp.TxID)
	case <-time.After(5 * time.Second):
		t.Fatal("no observation emitted")
	}
}

// TestRunReobservation proves an ObservationRequest on obsvReqC drives
// GetTransactionByUpdateID and re-emits with IsReobservation=true.
func TestRunReobservation(t *testing.T) {
	fake := newFakeClient()
	reobsUpdateID := mustParseUpdateID(reobsUpdateIDHex)
	fake.byUpdateID[reobsUpdateID] = cantonclient.CantonTransaction{
		ParticipantOffset: 555,
		UpdateID:          reobsUpdateID,
		EffectiveAt:       time.Unix(1_700_000_001, 0).UTC(),
		Messages: []cantonclient.CantonMessage{{
			AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent,
			Registrar:           readAsGovernanceParty,
			Owner:               sampleOwner,
			EmitterID:           sampleEmitterID,
			Sequence:            9,
			Payload:             []byte{0xAB},
		}},
	}
	msgC, obsvReqC := startWatcher(t, fake)
	fake.waitSubscribed(t)

	obsvReqC <- &gossipv1.ObservationRequest{
		ChainId: uint32(vaa.ChainIDCanton),
		TxHash:  reobsUpdateID.TxID(),
	}

	select {
	case mp := <-msgC:
		assert.True(t, mp.IsReobservation)
		assert.Equal(t, uint64(9), mp.Sequence)
		assert.Equal(t, reobsUpdateID.TxID(), mp.TxID)
	case <-time.After(5 * time.Second):
		t.Fatal("no reobservation emitted")
	}
	_, streamTmpl, _ := fake.subscribeArgs()
	assert.Equal(t, streamTmpl, fake.latestGetTransactionTmpl(), "reobservation must use the stream's accepted package ids")
}

// TestRunResubscribesOnStreamError proves a terminal subscription error (which
// is how the client surfaces a stream fault or a clean io.EOF end) makes Run
// return so the supervisor restarts it and re-subscribes.
func TestRunResubscribesOnStreamError(t *testing.T) {
	fake := newFakeClient()
	_, _ = startWatcher(t, fake)
	fake.waitSubscribed(t)
	require.Equal(t, 1, fake.subscribeCount())

	fake.failSubscription(errors.New("boom"))

	require.Eventually(t, func() bool {
		return fake.subscribeCount() >= 2
	}, 15*time.Second, 100*time.Millisecond, "watcher did not re-subscribe after a stream error")
}

// TestRunReobservationErrorDoesNotEmit proves a GetTransactionByUpdateID failure emits nothing.
func TestRunReobservationErrorDoesNotEmit(t *testing.T) {
	fake := newFakeClient()
	fake.getTransactionErr = errors.New("not found")
	msgC, obsvReqC := startWatcher(t, fake)
	fake.waitSubscribed(t)

	obsvReqC <- &gossipv1.ObservationRequest{
		ChainId: uint32(vaa.ChainIDCanton),
		TxHash:  mustParseUpdateID(sampleUpdateIDHex).TxID(),
	}

	select {
	case mp := <-msgC:
		t.Fatalf("expected no publication on reobservation error, got %+v", mp)
	case <-time.After(750 * time.Millisecond):
	}
}

// TestRunFailsFastOnStartupError proves a GetLedgerEnd failure returns before
// the watcher subscribes, so it never reports healthy while blind.
func TestRunFailsFastOnStartupError(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEndErr = errors.New("participant unreachable")
	_, _ = startWatcher(t, fake)

	require.Eventually(t, func() bool {
		fake.mu.Lock()
		defer fake.mu.Unlock()
		return fake.ledgerEndCalls >= 2 // Run keeps failing at startup and being restarted
	}, 15*time.Second, 100*time.Millisecond, "startup error did not cause repeated Run restarts")

	assert.Equal(t, 0, fake.subscribeCount(), "must not subscribe when GetLedgerEnd fails")
}

// TestProcessMessageDropsZeroTimestamp covers the zero-effective-time guard.
func TestProcessMessageDropsZeroTimestamp(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 1)
	w := testWatcher(t, msgC)
	processMessageForTest(t, w, cantonclient.CantonMessageEvent{
		ParticipantOffset: 1,
		UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
		EffectiveAt:       time.Time{},
		Message:           cantonclient.CantonMessage{AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: sampleRegistrar, Owner: sampleOwner},
	}, false)

	select {
	case <-msgC:
		t.Fatal("expected no observation for a zero effective time")
	default:
	}
}

// TestRunResumesFromLastOffset proves a restarted Run resubscribes from the last
// processed offset, not the ledger end, which would drop messages published during the reconnect.
func TestRunResumesFromLastOffset(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 77
	msgC, _ := startWatcher(t, fake)
	fake.waitSubscribed(t)

	fake.pushEvent(sampleEvent(100))
	select {
	case <-msgC:
	case <-time.After(5 * time.Second):
		t.Fatal("no observation emitted")
	}

	fake.failSubscription(errors.New("stream ended: token expired"))
	fake.waitSubscribed(t) // supervisor restarts Run, which resubscribes

	begin, _, _ := fake.subscribeArgs()
	assert.Equal(t, int64(100), begin, "resume must start from the last processed offset, not ledger end")
	require.GreaterOrEqual(t, fake.subscribeCount(), 2)
}

func testVersionedWindowPackageIDs(t *testing.T) cantonclient.AcceptedPackageIDs {
	t.Helper()
	accepted, err := cantonclient.ParseAcceptedPackageIDs(
		cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID, Version: testCurrentPackageVersion},
		cantonclient.RetiringPackageConfig{PackageIDHex: testRetiringPackageID, AcceptedUntilUTC: retiringDeadlineFromNow(24 * time.Hour), Version: testRetiringPackageVersion},
		time.Now())
	require.NoError(t, err)
	return accepted
}

func eventWithRole(participantOffset int64, role cantonclient.AcceptedPackageRole) cantonclient.CantonMessageEvent {
	event := sampleEvent(participantOffset)
	event.Message.AcceptedPackageRole = role
	return event
}

func requireEmittedSequence(t *testing.T, msgC <-chan *common.MessagePublication, wantSequence uint64, wantReobservation bool) {
	t.Helper()
	select {
	case mp := <-msgC:
		assert.Equal(t, wantSequence, mp.Sequence)
		assert.Equal(t, wantReobservation, mp.IsReobservation)
	case <-time.After(5 * time.Second):
		t.Fatalf("no observation with sequence %d emitted", wantSequence)
	}
}

func requireNothingEmitted(t *testing.T, msgC <-chan *common.MessagePublication) {
	t.Helper()
	select {
	case mp := <-msgC:
		t.Fatalf("emitted a publish the metadata gate must drop: %+v", mp)
	case <-time.After(300 * time.Millisecond):
	}
}

var (
	testCurrentVerifiedMetadata    = cantonclient.VettedPackageMetadata{PackageID: testCurrentPackageID, PackageName: cantonclient.CorePackageName, PackageVersion: testCurrentPackageVersion}
	testRetiringVerifiedMetadata   = cantonclient.VettedPackageMetadata{PackageID: testRetiringPackageID, PackageName: cantonclient.CorePackageName, PackageVersion: testRetiringPackageVersion}
	testCurrentMismatchedMetadata  = cantonclient.VettedPackageMetadata{PackageID: testCurrentPackageID, PackageName: "wormhole-core-lookalike", PackageVersion: testCurrentPackageVersion}
	testRetiringMismatchedMetadata = cantonclient.VettedPackageMetadata{PackageID: testRetiringPackageID, PackageName: cantonclient.CorePackageName, PackageVersion: "9.9.9"}
)

// Only a name or version mismatch blocks. "Not vetted" blocks only an unsafe
// dev mode role that never verified, and then drops the event without a rewind.
func TestRunGatesPublishOnPackageMetadata(t *testing.T) {
	bothVerified := []cantonclient.VettedPackageMetadata{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata}
	cases := []struct {
		name          string
		unsafeDevMode bool
		responses     [][]cantonclient.VettedPackageMetadata
		metadataErr   error
		event         cantonclient.CantonMessageEvent
		wantSubscribe bool
		wantEmitted   bool
	}{
		{name: "verified current emits", responses: [][]cantonclient.VettedPackageMetadata{bothVerified}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent), wantSubscribe: true, wantEmitted: true},
		{name: "verified retiring emits", responses: [][]cantonclient.VettedPackageMetadata{bothVerified}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring), wantSubscribe: true, wantEmitted: true},
		{name: "dev mode verified retiring emits", unsafeDevMode: true, responses: [][]cantonclient.VettedPackageMetadata{bothVerified}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring), wantSubscribe: true, wantEmitted: true},
		{name: "mismatched current stops before subscribe", responses: [][]cantonclient.VettedPackageMetadata{{testCurrentMismatchedMetadata, testRetiringVerifiedMetadata}}},
		{name: "mismatched retiring stops before subscribe", responses: [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata, testRetiringMismatchedMetadata}}},
		{name: "dev mode mismatched current stops before subscribe", unsafeDevMode: true, responses: [][]cantonclient.VettedPackageMetadata{{testCurrentMismatchedMetadata, testRetiringVerifiedMetadata}}},
		{name: "metadata rpc error stops before subscribe", metadataErr: errors.New("unavailable")},
		{name: "dev mode metadata rpc error stops before subscribe", unsafeDevMode: true, metadataErr: errors.New("unavailable")},
		{name: "not vetted current emits", responses: [][]cantonclient.VettedPackageMetadata{{}}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent), wantSubscribe: true, wantEmitted: true},
		{name: "not vetted retiring with verified current emits", responses: [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata}}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring), wantSubscribe: true, wantEmitted: true},
		{name: "dev mode not vetted then verified on demand emits", unsafeDevMode: true, responses: [][]cantonclient.VettedPackageMetadata{{}, {testCurrentVerifiedMetadata}}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent), wantSubscribe: true, wantEmitted: true},
		{name: "dev mode never verified retiring drops without a pump restart", unsafeDevMode: true, responses: [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata}}, event: eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring), wantSubscribe: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 50
			fake.vettedPackageMetadataResponses = tc.responses
			fake.vettedPackageMetadataErr = tc.metadataErr
			msgC, _ := startWatcherWithMode(t, fake, testVersionedWindowPackageIDs(t), tc.unsafeDevMode, defaultPackageMetadataRecheckInterval)

			if !tc.wantSubscribe {
				require.Eventually(t, func() bool { return fake.vettedPackageMetadataCallCount() >= 2 }, 15*time.Second, 50*time.Millisecond, "Run must retry the startup check")
				assert.Zero(t, fake.subscribeCount())
				return
			}
			fake.waitSubscribed(t)
			fake.pushEvent(tc.event)
			if tc.wantEmitted {
				requireEmittedSequence(t, msgC, 5, false)
				return
			}
			requireNothingEmitted(t, msgC)
			assert.Equal(t, 1, fake.subscribeCount(), "a dropped event must not restart the pump")
			// The pump stays live for the verified role.
			fake.pushEvent(eventWithRole(101, cantonclient.AcceptedPackageRoleCurrent))
			requireEmittedSequence(t, msgC, 5, false)
			assert.Equal(t, 1, fake.subscribeCount())
		})
	}
}

// After the unvet of a role that verified once, the recheck reports "not
// vetted". Stream and reobservation still emit, and the stream does not rewind.
func TestRunAdmitsPublishesAfterUnvet(t *testing.T) {
	const packageMetadataRecheckIntervalForTest = 10 * time.Millisecond
	for _, unsafeDevMode := range []bool{false, true} {
		t.Run(map[bool]string{false: "production mode", true: "unsafe dev mode"}[unsafeDevMode], func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 50
			fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{
				{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata},
				{testCurrentVerifiedMetadata},
			}
			retiringUpdateID := mustParseUpdateID(reobsUpdateIDHex)
			retiringTransaction := cantonclient.CantonTransaction{
				ParticipantOffset: 40,
				UpdateID:          retiringUpdateID,
				EffectiveAt:       time.Unix(1_700_000_001, 0).UTC(),
				Messages:          []cantonclient.CantonMessage{eventWithRole(40, cantonclient.AcceptedPackageRoleRetiring).Message},
			}
			retiringTransaction.Messages[0].Sequence = 9
			fake.byUpdateID[retiringUpdateID] = retiringTransaction
			msgC, obsvReqC := startWatcherWithMode(t, fake, testVersionedWindowPackageIDs(t), unsafeDevMode, packageMetadataRecheckIntervalForTest)
			fake.waitSubscribed(t)
			require.Eventually(t, func() bool { return fake.vettedPackageMetadataCallCount() >= 3 }, 5*time.Second, 10*time.Millisecond, "the recheck must run after the unvet")

			fake.pushEvent(eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring))
			requireEmittedSequence(t, msgC, 5, false)

			obsvReqC <- &gossipv1.ObservationRequest{ChainId: uint32(vaa.ChainIDCanton), TxHash: retiringUpdateID.TxID()}
			requireEmittedSequence(t, msgC, 9, true)

			// No rewind: a stream restart resumes after the emitted event.
			assert.Equal(t, 1, fake.subscribeCount())
			fake.failSubscription(errors.New("stream ended: token expired"))
			fake.waitSubscribed(t)
			begin, _, _ := fake.subscribeArgs()
			assert.Equal(t, int64(100), begin)
			fake.pushEvent(eventWithRole(101, cantonclient.AcceptedPackageRoleRetiring))
			requireEmittedSequence(t, msgC, 5, false)
			assert.Equal(t, 2, fake.subscribeCount())
		})
	}
}

// A mismatch found by the recheck stops the watcher; restarts fail at the startup check.
func TestRunStopsOnMismatchAtRecheck(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 50
	fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{
		{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata},
		{testCurrentVerifiedMetadata, testRetiringMismatchedMetadata},
	}
	_, _ = startWatcherWithMode(t, fake, testVersionedWindowPackageIDs(t), false, 10*time.Millisecond)
	fake.waitSubscribed(t)
	require.Eventually(t, func() bool { return fake.vettedPackageMetadataCallCount() >= 3 }, 15*time.Second, 10*time.Millisecond, "Run must restart and recheck at startup")
	assert.Equal(t, 1, fake.subscribeCount(), "the watcher must not subscribe again after a mismatch")
}

// Offset 0 is a valid resume point (ledger begin), distinct from "no resume point" (ledger end).
func TestRunResumesBeforeOffsetOne(t *testing.T) {
	fake := newFakeClient()
	fake.ledgerEnd = 77
	w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testUpgradeWindowPackageIDs(t), anyPartyReadScope(t), AuthConfig{}, true, make(chan *common.MessagePublication, 1), nil)
	require.NoError(t, err)
	w.resumeCursor.claimForRun(0)
	runWatcherUnderSupervisor(t, w, fake)
	fake.waitSubscribed(t)

	begin, _, _ := fake.subscribeArgs()
	assert.Equal(t, int64(0), begin)
}

// A refusal in the pump publishes no message of the transaction and keeps the cursor, so the restart reads it again.
func TestRunRereadsRefusedTransactionAfterRestart(t *testing.T) {
	bothVerified := []cantonclient.VettedPackageMetadata{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata}
	cases := []struct {
		name               string
		responses          [][]cantonclient.VettedPackageMetadata
		errByCall          map[int]error
		refusedTransaction cantonclient.CantonTransaction
	}{
		{
			name:               "mismatch found on demand",
			responses:          [][]cantonclient.VettedPackageMetadata{{}, {testCurrentMismatchedMetadata}, bothVerified},
			refusedTransaction: transactionOf(eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent)),
		},
		{
			name:               "metadata rpc error on demand",
			responses:          [][]cantonclient.VettedPackageMetadata{{}, {}, bothVerified},
			errByCall:          map[int]error{2: errors.New("unavailable")},
			refusedTransaction: transactionOf(eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent)),
		},
		{
			name:      "second message of one transaction mismatched after the first admitted",
			responses: [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata}, {testCurrentVerifiedMetadata, testRetiringMismatchedMetadata}, bothVerified},
			refusedTransaction: transactionOf(
				eventWithRole(100, cantonclient.AcceptedPackageRoleCurrent),
				eventWithRole(100, cantonclient.AcceptedPackageRoleRetiring)),
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 50
			fake.vettedPackageMetadataResponses = tc.responses
			fake.vettedPackageMetadataErrByCall = tc.errByCall
			msgC, _ := startWatcherWithMode(t, fake, testVersionedWindowPackageIDs(t), true, defaultPackageMetadataRecheckInterval)
			fake.waitSubscribed(t)
			begin, _, _ := fake.subscribeArgs()
			require.Equal(t, int64(50), begin)

			fake.pushTransaction(tc.refusedTransaction)
			fake.waitSubscribed(t)
			requireNothingEmitted(t, msgC)

			begin, _, _ = fake.subscribeArgs()
			assert.Equal(t, int64(50), begin, "the restart must resubscribe before the refused transaction")
			assert.Equal(t, 2, fake.subscribeCount())
			assert.Equal(t, 3, fake.vettedPackageMetadataCallCount())
			fake.pushTransaction(tc.refusedTransaction)
			for range tc.refusedTransaction.Messages {
				requireEmittedSequence(t, msgC, 5, false)
			}
			requireNothingEmitted(t, msgC)
		})
	}
}

// Reobservation drops the messages of a mismatched role and emits the other role of the same transaction.
func TestHandleReobservationDropsMismatchedRole(t *testing.T) {
	for _, unsafeDevMode := range []bool{false, true} {
		t.Run(map[bool]string{false: "production mode", true: "unsafe dev mode"}[unsafeDevMode], func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 4)
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, unsafeDevMode, msgC, nil)
			require.NoError(t, err)
			client := newFakeClient()
			client.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata, testRetiringMismatchedMetadata}}
			require.ErrorIs(t, w.refreshPackageMetadata(context.Background(), zap.NewNop(), client), errPackageMetadataMismatched)

			reobsUpdateID := mustParseUpdateID(reobsUpdateIDHex)
			retiringMessage := eventWithRole(40, cantonclient.AcceptedPackageRoleRetiring).Message
			retiringMessage.Sequence = 8
			currentMessage := eventWithRole(40, cantonclient.AcceptedPackageRoleCurrent).Message
			currentMessage.Sequence = 9
			client.byUpdateID[reobsUpdateID] = cantonclient.CantonTransaction{
				ParticipantOffset: 40,
				UpdateID:          reobsUpdateID,
				EffectiveAt:       time.Unix(1_700_000_001, 0).UTC(),
				Messages:          []cantonclient.CantonMessage{retiringMessage, currentMessage},
			}
			w.handleReobservation(context.Background(), zap.NewNop(), client, &gossipv1.ObservationRequest{ChainId: uint32(vaa.ChainIDCanton), TxHash: reobsUpdateID.TxID()})

			requireEmittedSequence(t, msgC, 9, true)
			requireNothingEmitted(t, msgC)
			assert.Equal(t, 1, client.vettedPackageMetadataCallCount(), "a known mismatch must refuse without a new RPC")
		})
	}
}

const processorGuardianSetPollIntervalForTest = 5 * time.Millisecond

// countingProcessorGuardianSet counts the reads of a processor guardian set state.
type countingProcessorGuardianSet struct {
	guardianSetState *common.GuardianSetState
	readCount        atomic.Int64
}

func (reader *countingProcessorGuardianSet) Get() *common.GuardianSet {
	reader.readCount.Add(1)
	return reader.guardianSetState.Get()
}

func testProcessorGuardianSet() *common.GuardianSet {
	return common.NewGuardianSet([]ethcommon.Address{ethcommon.HexToAddress("0x01")}, 0)
}

func (f *fakeClient) ledgerEndCallCount() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.ledgerEndCalls
}

// newProcessorGuardianSetTestWatcher runs outside unsafe dev mode with verified package metadata.
func newProcessorGuardianSetTestWatcher(t *testing.T, fake *fakeClient, msgC chan<- *common.MessagePublication, processorGuardianSet ProcessorGuardianSetReader) *Watcher {
	t.Helper()
	fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata}}
	w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, false, msgC, nil)
	require.NoError(t, err)
	w.processorGuardianSet = processorGuardianSet
	w.processorGuardianSetPollInterval = processorGuardianSetPollIntervalForTest
	return w
}

// F-33: Run reads the ledger end and claims the resume cursor only after the processor has a guardian set.
func TestRunWaitsForProcessorGuardianSet(t *testing.T) {
	const (
		ledgerEndAtStart     = int64(77)
		ledgerEndAfterSet    = int64(88)
		storedResumeOffset   = int64(40)
		minimumReadsWhileNil = 3
	)
	testCases := []struct {
		name                      string
		hasGuardianSetAtStart     bool
		hasStoredResumeOffset     bool
		expectedBeginExclusive    int64
		expectedStoredWhileWaited bool
	}{
		{name: "guardian set after polls starts at the ledger end read after it", expectedBeginExclusive: ledgerEndAfterSet},
		{name: "guardian set at start starts at once", hasGuardianSetAtStart: true, expectedBeginExclusive: ledgerEndAtStart},
		{name: "restart with a stored cursor and a guardian set resumes at once", hasGuardianSetAtStart: true, hasStoredResumeOffset: true, expectedBeginExclusive: storedResumeOffset},
		{name: "stored cursor without a guardian set waits, then resumes", hasStoredResumeOffset: true, expectedBeginExclusive: storedResumeOffset, expectedStoredWhileWaited: true},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = ledgerEndAtStart
			processorGuardianSet := &countingProcessorGuardianSet{guardianSetState: common.NewGuardianSetState(nil)}
			if testCase.hasGuardianSetAtStart {
				processorGuardianSet.guardianSetState.Set(testProcessorGuardianSet())
			}
			w := newProcessorGuardianSetTestWatcher(t, fake, make(chan *common.MessagePublication, 4), processorGuardianSet)
			if testCase.hasStoredResumeOffset {
				w.resumeCursor.claimForRun(storedResumeOffset)
			}
			runWatcherUnderSupervisor(t, w, fake)

			if !testCase.hasGuardianSetAtStart {
				require.Eventually(t, func() bool { return processorGuardianSet.readCount.Load() >= minimumReadsWhileNil },
					5*time.Second, time.Millisecond, "Run must poll the processor guardian set")
				assert.Zero(t, fake.ledgerEndCallCount(), "no ledger read before the processor guardian set")
				assert.Zero(t, fake.subscribeCount(), "no subscription before the processor guardian set")
				assert.Zero(t, fake.vettedPackageMetadataCallCount())
				storedOffset, isSet := w.resumeCursor.storedOffset()
				assert.Equal(t, testCase.expectedStoredWhileWaited, isSet)
				if isSet {
					assert.Equal(t, storedResumeOffset, storedOffset)
				}
				fake.setLedgerEnd(ledgerEndAfterSet)
				processorGuardianSet.guardianSetState.Set(testProcessorGuardianSet())
			}

			fake.waitSubscribed(t)
			beginExclusive, _, _ := fake.subscribeArgs()
			assert.Equal(t, testCase.expectedBeginExclusive, beginExclusive)
			assert.Equal(t, 1, fake.subscribeCount())
		})
	}
}

// startFirstWatcherRun calls w.Run in a supervisor runnable context and reports the result of the first call.
func startFirstWatcherRun(ctx context.Context, w *Watcher) <-chan error {
	firstRunResult := make(chan error, 1)
	supervisor.New(ctx, zap.NewNop(), func(runnableCtx context.Context) error {
		runErr := w.Run(runnableCtx)
		select {
		case firstRunResult <- runErr:
		default:
		}
		<-runnableCtx.Done()
		return runErr
	})
	return firstRunResult
}

// F-33: a cancel during the wait returns ctx.Err() and leaves the resume cursor unset.
func TestRunCancelledWhileWaitingForProcessorGuardianSet(t *testing.T) {
	fake := newFakeClient()
	processorGuardianSet := &countingProcessorGuardianSet{guardianSetState: common.NewGuardianSetState(nil)}
	w := newProcessorGuardianSetTestWatcher(t, fake, make(chan *common.MessagePublication, 1), processorGuardianSet)
	w.cantonClient = fake
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	runResult := startFirstWatcherRun(ctx, w)

	require.Eventually(t, func() bool { return processorGuardianSet.readCount.Load() >= 2 }, 5*time.Second, time.Millisecond)
	cancel()

	select {
	case err := <-runResult:
		require.ErrorIs(t, err, context.Canceled)
	case <-time.After(5 * time.Second):
		t.Fatal("Run did not return after the cancel")
	}
	_, isSet := w.resumeCursor.storedOffset()
	assert.False(t, isSet)
	assert.Zero(t, fake.ledgerEndCallCount())
	assert.Zero(t, fake.subscribeCount())
}

// F-33: outside unsafe dev mode Run refuses a nil processor guardian set; in unsafe dev mode nil skips the wait.
func TestRunRequiresProcessorGuardianSetOutsideDevMode(t *testing.T) {
	testCases := []struct {
		name             string
		unsafeDevMode    bool
		pollInterval     time.Duration
		expectedErrorMsg string
	}{
		{name: "nil outside dev mode", pollInterval: processorGuardianSetPollIntervalForTest, expectedErrorMsg: "processor guardian set"},
		{name: "zero poll interval", unsafeDevMode: true, expectedErrorMsg: "poll interval must be positive"},
		{name: "nil in dev mode", unsafeDevMode: true, pollInterval: processorGuardianSetPollIntervalForTest},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			fake := newFakeClient()
			fake.ledgerEnd = 77
			fake.vettedPackageMetadataResponses = [][]cantonclient.VettedPackageMetadata{{testCurrentVerifiedMetadata, testRetiringVerifiedMetadata}}
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), AuthConfig{}, testCase.unsafeDevMode, make(chan *common.MessagePublication, 1), nil)
			require.NoError(t, err)
			w.cantonClient = fake
			w.processorGuardianSetPollInterval = testCase.pollInterval
			ctx, cancel := context.WithCancel(context.Background())
			defer cancel()
			runResult := startFirstWatcherRun(ctx, w)

			if testCase.expectedErrorMsg != "" {
				select {
				case err := <-runResult:
					require.ErrorContains(t, err, testCase.expectedErrorMsg)
				case <-time.After(5 * time.Second):
					t.Fatal("Run did not refuse the configuration")
				}
				assert.Zero(t, fake.ledgerEndCallCount())
				assert.Zero(t, fake.subscribeCount())
				return
			}
			fake.waitSubscribed(t)
			beginExclusive, _, _ := fake.subscribeArgs()
			assert.Equal(t, int64(77), beginExclusive)
		})
	}
}

// guardianSetGatedProcessor copies the processor drop of an observation while it has no guardian set
// (processor/message.go). It writes guardianSetState after it stores the set, as processor.go does.
type guardianSetGatedProcessor struct {
	guardianSetState *common.GuardianSetState

	mu                        sync.Mutex
	acceptedObservations      []*common.MessagePublication
	droppedWithoutGuardianSet int
}

func (processor *guardianSetGatedProcessor) run(ctx context.Context, msgC <-chan *common.MessagePublication, setC <-chan *common.GuardianSet) {
	var guardianSet *common.GuardianSet
	for {
		select {
		case <-ctx.Done():
			return
		case guardianSet = <-setC:
			processor.guardianSetState.Set(guardianSet)
		case observation := <-msgC:
			processor.mu.Lock()
			if guardianSet == nil {
				processor.droppedWithoutGuardianSet++
			} else {
				processor.acceptedObservations = append(processor.acceptedObservations, observation)
			}
			processor.mu.Unlock()
		}
	}
}

func (processor *guardianSetGatedProcessor) observationCounts() (accepted int, droppedWithoutGuardianSet int) {
	processor.mu.Lock()
	defer processor.mu.Unlock()
	return len(processor.acceptedObservations), processor.droppedWithoutGuardianSet
}

// F-33 regression: a publication streamed before the processor has a guardian set is dropped while the cursor
// advances past it. With the gate the stream starts only after the set, so the processor accepts it.
func TestProcessorAcceptsEveryObservationTheCursorCommits(t *testing.T) {
	const (
		publicationOffset          = int64(100)
		guardianSetDelayAfterStart = 300 * time.Millisecond
	)
	fake := newFakeClient()
	fake.ledgerEnd = 77
	msgC := make(chan *common.MessagePublication)
	setC := make(chan *common.GuardianSet)
	processor := &guardianSetGatedProcessor{guardianSetState: common.NewGuardianSetState(nil)}
	ctx, cancel := context.WithCancel(context.Background())
	t.Cleanup(cancel)
	go processor.run(ctx, msgC, setC)
	w := newProcessorGuardianSetTestWatcher(t, fake, msgC, processor.guardianSetState)
	runWatcherUnderSupervisor(t, w, fake)

	// The publication lands as soon as the watcher subscribes.
	go func() {
		select {
		case <-ctx.Done():
			return
		case <-fake.subscribed:
		}
		fake.pushEvent(sampleEvent(publicationOffset))
	}()
	time.Sleep(guardianSetDelayAfterStart)
	setC <- testProcessorGuardianSet()

	require.Eventually(t, func() bool {
		accepted, dropped := processor.observationCounts()
		return accepted+dropped >= 1
	}, 5*time.Second, time.Millisecond, "the publication never reached the processor")
	requireStoredResumeOffset(t, w, publicationOffset)
	accepted, dropped := processor.observationCounts()
	assert.Zero(t, dropped, "the processor dropped an observation the resume cursor committed")
	assert.Equal(t, 1, accepted)
}

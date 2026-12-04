package canton

import (
	"context"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
	"google.golang.org/grpc"
)

// Emitter key components and the address they derive to: the shared vector of
// node/pkg/cantonclient/vectorgen_test.go and Test.TestCore:testAddressVector.
// Regenerate and update both sides together.
const (
	sampleRegistrar             = "vector-registrar::1220deadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeefdeadbeef"
	sampleOwner                 = "vector-owner::1220cafebabe"
	sampleEmitterID             = uint64(7)
	sampleWantEmitterAddressHex = "37311031ac421fbccc74c1df19ad5635cbefd1a82db60d613eb62a158f504d35"
)

// Update ids reported by LocalNet participants.
const (
	sampleUpdateIDHex = "1220ac5126912ade361264f7d40c4711a72dc9b3d12e9ec044a07d5df586b2fe397b"
	reobsUpdateIDHex  = "122053276773593cd4d44463b8a459f24fa089e5abd4a4b0b0103153e5898d59f072"
)

func mustParseUpdateID(updateIDHex string) cantonclient.UpdateID {
	updateID, err := cantonclient.ParseUpdateID(updateIDHex)
	if err != nil {
		panic(err)
	}
	return updateID
}

// wantEmitterAddress is the emitter address the watcher must derive from the sample key.
func wantEmitterAddress(t *testing.T) vaa.Address {
	t.Helper()
	addressBytes, err := hex.DecodeString(sampleWantEmitterAddressHex)
	require.NoError(t, err)
	var emitterAddress vaa.Address
	copy(emitterAddress[:], addressBytes)
	return emitterAddress
}

// fakeClient is a programmable CantonClient: a test pushes events or fails the subscription.
type fakeClient struct {
	mu sync.Mutex

	ledgerEnd      int64
	ledgerEndErr   error
	ledgerEndCalls int

	byUpdateID             map[cantonclient.UpdateID]cantonclient.CantonTransaction
	getTransactionErr      error
	getTransactionRequests []cantonclient.UpdateID
	getTransactionTmpl     cantonclient.TemplateID // template filter of the latest GetTransactionByUpdateID

	vettedPackageMetadataResponses [][]cantonclient.VettedPackageMetadata // consumed in order; the last repeats
	vettedPackageMetadataErr       error
	vettedPackageMetadataErrByCall map[int]error // keyed by 1-based call number
	vettedPackageMetadataCalls     int
	// onListVettedPackageMetadata runs on each ListVettedPackageMetadata call, outside the lock.
	onListVettedPackageMetadata func()

	participantPrunedUpToInclusive    int64
	participantPrunedUpToInclusiveErr error

	subCalls   int
	subBegin   int64                   // beginExclusive of the latest SubscribeUpdates
	subTmpl    cantonclient.TemplateID // template filter of the latest SubscribeUpdates
	subChoice  string                  // choice name of the latest SubscribeUpdates
	out        chan<- cantonclient.CantonTransactionEvent
	sub        *cantonclient.Subscription
	subscribed chan struct{} // signaled on each SubscribeUpdates
}

func newFakeClient() *fakeClient {
	return &fakeClient{
		byUpdateID: map[cantonclient.UpdateID]cantonclient.CantonTransaction{},
		subscribed: make(chan struct{}, 16),
	}
}

func (f *fakeClient) GetLedgerEnd(_ context.Context) (int64, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.ledgerEndCalls++
	if f.ledgerEndErr != nil {
		return 0, f.ledgerEndErr
	}
	return f.ledgerEnd, nil
}

func (f *fakeClient) SubscribeUpdates(_ context.Context, begin int64, tmpl cantonclient.TemplateID, choice string, out chan<- cantonclient.CantonTransactionEvent) (*cantonclient.Subscription, error) {
	f.mu.Lock()
	f.subCalls++
	f.subBegin = begin
	f.subTmpl = tmpl
	f.subChoice = choice
	f.out = out
	sub := cantonclient.NewSubscription(func() {})
	f.sub = sub
	subscribed := f.subscribed
	f.mu.Unlock()
	if subscribed != nil {
		select {
		case subscribed <- struct{}{}:
		default:
		}
	}
	return sub, nil
}

func (f *fakeClient) GetTransactionByUpdateID(_ context.Context, updateID cantonclient.UpdateID, tmpl cantonclient.TemplateID, _ string) (cantonclient.CantonTransaction, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.getTransactionRequests = append(f.getTransactionRequests, updateID)
	f.getTransactionTmpl = tmpl
	if f.getTransactionErr != nil {
		return cantonclient.CantonTransaction{}, f.getTransactionErr
	}
	transaction, found := f.byUpdateID[updateID]
	if !found {
		return cantonclient.CantonTransaction{}, fmt.Errorf("GetUpdateById(%s): UPDATE_NOT_FOUND", updateID)
	}
	return transaction, nil
}

func (f *fakeClient) ListVettedPackageMetadata(_ context.Context, packageIDs []cantonclient.PackageID) ([]cantonclient.VettedPackageMetadata, error) {
	f.mu.Lock()
	onListVettedPackageMetadata := f.onListVettedPackageMetadata
	f.mu.Unlock()
	if onListVettedPackageMetadata != nil {
		onListVettedPackageMetadata()
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	if len(packageIDs) == 0 {
		return nil, fmt.Errorf("ListVettedPackageMetadata: no package ids")
	}
	f.vettedPackageMetadataCalls++
	if f.vettedPackageMetadataErr != nil {
		return nil, f.vettedPackageMetadataErr
	}
	if callErr := f.vettedPackageMetadataErrByCall[f.vettedPackageMetadataCalls]; callErr != nil {
		return nil, callErr
	}
	if len(f.vettedPackageMetadataResponses) == 0 {
		return nil, nil
	}
	responseIndex := min(f.vettedPackageMetadataCalls, len(f.vettedPackageMetadataResponses)) - 1
	return f.vettedPackageMetadataResponses[responseIndex], nil
}

func (f *fakeClient) GetParticipantPrunedUpToInclusive(_ context.Context) (int64, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.participantPrunedUpToInclusiveErr != nil {
		return 0, f.participantPrunedUpToInclusiveErr
	}
	return f.participantPrunedUpToInclusive, nil
}

func (f *fakeClient) ReadPublishesInRange(context.Context, int64, int64, cantonclient.TemplateID, string) ([]cantonclient.CantonTransactionEvent, error) {
	return nil, fmt.Errorf("ReadPublishesInRange: not used by the watcher")
}

func (f *fakeClient) vettedPackageMetadataCallCount() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.vettedPackageMetadataCalls
}

func (f *fakeClient) latestGetTransactionTmpl() cantonclient.TemplateID {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.getTransactionTmpl
}

func (f *fakeClient) getTransactionRequestCount() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return len(f.getTransactionRequests)
}

func (f *fakeClient) Close() error { return nil }

// waitSubscribed blocks until the data pump has (re)subscribed.
func (f *fakeClient) waitSubscribed(t *testing.T) {
	t.Helper()
	select {
	case <-f.subscribed:
	case <-time.After(5 * time.Second):
		t.Fatal("watcher never subscribed")
	}
}

// pushEvent streams a transaction that holds only ev.
func (f *fakeClient) pushEvent(ev cantonclient.CantonMessageEvent) {
	f.pushTransaction(transactionOf(ev))
}

func (f *fakeClient) pushTransaction(transactionEvent cantonclient.CantonTransactionEvent) {
	f.mu.Lock()
	out := f.out
	f.mu.Unlock()
	out <- transactionEvent
}

// transactionOf is one transaction of messageEvents, which must share the offset, update id and times of the first.
func transactionOf(messageEvents ...cantonclient.CantonMessageEvent) cantonclient.CantonTransactionEvent {
	first := messageEvents[0]
	transactionEvent := cantonclient.CantonTransactionEvent{
		ParticipantOffset: first.ParticipantOffset,
		UpdateID:          first.UpdateID,
		EffectiveAt:       first.EffectiveAt,
		RecordTime:        first.RecordTime,
	}
	for _, messageEvent := range messageEvents {
		if messageEvent.ParticipantOffset != first.ParticipantOffset || messageEvent.UpdateID != first.UpdateID {
			panic("transactionOf: messages of different transactions")
		}
		transactionEvent.Messages = append(transactionEvent.Messages, messageEvent.Message)
	}
	return transactionEvent
}

// processMessageForTest publishes ev with a live context.
func processMessageForTest(t *testing.T, w *Watcher, ev cantonclient.CantonMessageEvent, isReobservation bool) {
	t.Helper()
	require.NoError(t, w.processMessage(context.Background(), zap.NewNop(), ev, isReobservation))
}

func (f *fakeClient) failSubscription(err error) {
	f.mu.Lock()
	sub := f.sub
	f.mu.Unlock()
	sub.Fail(err)
}

func (f *fakeClient) subscribeCount() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.subCalls
}

// subscribeArgs returns the (beginExclusive, template, choice) of the latest SubscribeUpdates call.
func (f *fakeClient) subscribeArgs() (int64, cantonclient.TemplateID, string) {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.subBegin, f.subTmpl, f.subChoice
}

// testWatcher reads as any party, so the sample address vector messages pass the registrar check.
func testWatcher(t *testing.T, msgC chan<- *common.MessagePublication) *Watcher {
	t.Helper()
	return testWatcherReadingAs(t, msgC, anyPartyReadScope(t))
}

func testWatcherReadingAs(t *testing.T, msgC chan<- *common.MessagePublication, readScope cantonclient.ReadScope) *Watcher {
	t.Helper()
	w, err := NewWatcher("canton:5011", cantonclient.AcceptAnyPackageID(), readScope, AuthConfig{}, true, msgC, make(chan *gossipv1.ObservationRequest))
	require.NoError(t, err)
	return w
}

func TestProcessMessageBuildsObservation(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 1)
	w := testWatcher(t, msgC)

	ts := time.Unix(1_700_000_000, 0).UTC()
	processMessageForTest(t, w, cantonclient.CantonMessageEvent{
		ParticipantOffset: 42,
		UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
		EffectiveAt:       ts,
		Message: cantonclient.CantonMessage{
			AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent,
			Registrar:           sampleRegistrar,
			Owner:               sampleOwner,
			EmitterID:           sampleEmitterID,
			Sequence:            7,
			Nonce:               99,
			ConsistencyLevel:    0,
			Payload:             []byte{0xde, 0xad},
		},
	}, false)

	got := <-msgC
	assert.Equal(t, vaa.ChainIDCanton, got.EmitterChain)
	assert.Equal(t, uint64(7), got.Sequence)
	assert.Equal(t, uint32(99), got.Nonce)
	assert.Equal(t, ts, got.Timestamp)
	assert.Equal(t, []byte{0xde, 0xad}, got.Payload)
	assert.False(t, got.IsReobservation)
	assert.Equal(t, mustParseUpdateID(sampleUpdateIDHex).TxID(), got.TxID)
	assert.Equal(t, wantEmitterAddress(t), got.EmitterAddress)
}

func TestProcessMessageDropsMissingKeyParty(t *testing.T) {
	for name, msg := range map[string]cantonclient.CantonMessage{
		"empty registrar": {AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: "", Owner: sampleOwner, EmitterID: 0},
		"empty owner":     {AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: sampleRegistrar, Owner: "", EmitterID: 0},
	} {
		t.Run(name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 1)
			w := testWatcher(t, msgC)

			processMessageForTest(t, w, cantonclient.CantonMessageEvent{
				ParticipantOffset: 1,
				UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
				EffectiveAt:       time.Unix(1, 0),
				Message:           msg,
			}, false)

			select {
			case <-msgC:
				t.Fatal("expected no observation for a message missing an emitter key party")
			default:
			}
		})
	}
}

func TestProcessMessageRequiresRegistrarToBeReadAsParty(t *testing.T) {
	const participantOffset = 7
	cases := []struct {
		name                         string
		readScope                    cantonclient.ReadScope
		registrar                    string
		owner                        string
		isReobservation              bool
		wantEmitted                  bool
		wantForeignRegistrarIncrease float64
		wantErrorCountIncrease       uint64
	}{
		{name: "registrar is the read-as party", readScope: guardianGovernanceReadScope(t), registrar: readAsGovernanceParty, owner: sampleOwner, wantEmitted: true},
		{name: "registrar is the read-as party on reobservation", readScope: guardianGovernanceReadScope(t), registrar: readAsGovernanceParty, owner: sampleOwner, isReobservation: true, wantEmitted: true},
		{name: "registrar is another party", readScope: guardianGovernanceReadScope(t), registrar: foreignRegistrarParty, owner: sampleOwner, wantForeignRegistrarIncrease: 1, wantErrorCountIncrease: 1},
		{name: "registrar is another party on reobservation", readScope: guardianGovernanceReadScope(t), registrar: foreignRegistrarParty, owner: sampleOwner, isReobservation: true, wantForeignRegistrarIncrease: 1, wantErrorCountIncrease: 1},
		{name: "owner is the read-as party, registrar is another party", readScope: guardianGovernanceReadScope(t), registrar: foreignRegistrarParty, owner: readAsGovernanceParty, wantForeignRegistrarIncrease: 1, wantErrorCountIncrease: 1},
		{name: "owner is the read-as party, registrar is another party, on reobservation", readScope: guardianGovernanceReadScope(t), registrar: foreignRegistrarParty, owner: readAsGovernanceParty, isReobservation: true, wantForeignRegistrarIncrease: 1, wantErrorCountIncrease: 1},
		{name: "registrar is empty", readScope: guardianGovernanceReadScope(t), registrar: "", owner: sampleOwner, wantErrorCountIncrease: 1},
		{name: "any-party read scope admits any registrar", readScope: anyPartyReadScope(t), registrar: foreignRegistrarParty, owner: sampleOwner, wantEmitted: true},
		{name: "registrar differs only in case", readScope: guardianGovernanceReadScope(t), registrar: strings.ToUpper(readAsGovernanceParty), owner: sampleOwner, wantForeignRegistrarIncrease: 1, wantErrorCountIncrease: 1},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 1)
			w := testWatcherReadingAs(t, msgC, tc.readScope)
			foreignRegistrarBefore := testutil.ToFloat64(cantonForeignRegistrarMessagesDropped)
			errorCountBefore := p2p.DefaultRegistry.GetErrorCount(vaa.ChainIDCanton)

			processMessageForTest(t, w, cantonclient.CantonMessageEvent{
				ParticipantOffset: participantOffset,
				UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
				EffectiveAt:       time.Unix(1_700_000_000, 0).UTC(),
				Message:           cantonclient.CantonMessage{AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: tc.registrar, Owner: tc.owner, EmitterID: sampleEmitterID},
			}, tc.isReobservation)

			require.Equal(t, tc.wantEmitted, len(msgC) == 1)
			if tc.wantEmitted {
				observation := <-msgC
				assert.Equal(t, tc.isReobservation, observation.IsReobservation)
				assert.Equal(t, DeriveEmitterAddress(tc.registrar, tc.owner, sampleEmitterID), observation.EmitterAddress)
			}
			assert.Equal(t, tc.wantForeignRegistrarIncrease, testutil.ToFloat64(cantonForeignRegistrarMessagesDropped)-foreignRegistrarBefore)
			assert.Equal(t, tc.wantErrorCountIncrease, p2p.DefaultRegistry.GetErrorCount(vaa.ChainIDCanton)-errorCountBefore)
			_, isResumeOffsetSet := w.resumeCursor.storedOffset()
			assert.False(t, isResumeOffsetSet, "only the data pump moves the resume cursor")
		})
	}
}

// TestDeriveEmitterAddressMatchesVector pins the Go encoder against the shared
// cross-language vector and checks that each key component affects the address,
// including that the length prefixes disambiguate the two variable-length parts.
func TestDeriveEmitterAddressMatchesVector(t *testing.T) {
	assert.Equal(t, wantEmitterAddress(t), DeriveEmitterAddress(sampleRegistrar, sampleOwner, sampleEmitterID))

	base := DeriveEmitterAddress(sampleRegistrar, sampleOwner, sampleEmitterID)
	assert.NotEqual(t, base, DeriveEmitterAddress(sampleRegistrar, sampleOwner, sampleEmitterID+1), "id must matter")
	assert.NotEqual(t, base, DeriveEmitterAddress(sampleOwner, sampleRegistrar, sampleEmitterID), "swapping parties must matter")

	// Without length prefixes, ("a","bc") and ("ab","c") would collide.
	assert.NotEqual(t,
		DeriveEmitterAddress("a", "bc", 0),
		DeriveEmitterAddress("ab", "c", 0),
		"length prefixes must disambiguate the party boundary")
}

// Participants assign different offsets to one update; guardians must agree on its TxID.
func TestProcessMessageTxIDIsIndependentOfParticipantOffset(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 3)
	w := testWatcher(t, msgC)
	for _, participantOffset := range []int64{590, 762, 1381} {
		processMessageForTest(t, w, cantonclient.CantonMessageEvent{
			ParticipantOffset: participantOffset,
			UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
			EffectiveAt:       time.Unix(1_700_000_000, 0).UTC(),
			Message:           cantonclient.CantonMessage{AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: sampleRegistrar, Owner: sampleOwner, EmitterID: sampleEmitterID},
		}, false)
	}
	wantTxID, err := hex.DecodeString(sampleUpdateIDHex)
	require.NoError(t, err)
	for range 3 {
		assert.Equal(t, wantTxID, (<-msgC).TxID)
	}
}

func TestProcessMessageDropsZeroUpdateID(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 1)
	w := testWatcher(t, msgC)
	processMessageForTest(t, w, cantonclient.CantonMessageEvent{
		ParticipantOffset: 1,
		EffectiveAt:       time.Unix(1, 0),
		Message:           cantonclient.CantonMessage{AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: sampleRegistrar, Owner: sampleOwner},
	}, false)

	select {
	case <-msgC:
		t.Fatal("expected no observation for a zero update id")
	default:
	}
}

func TestHandleReobservation(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 1)
	w := testWatcher(t, msgC)

	reobsUpdateID := mustParseUpdateID(reobsUpdateIDHex)
	client := newFakeClient()
	client.byUpdateID[reobsUpdateID] = cantonclient.CantonTransaction{
		ParticipantOffset: 1234,
		UpdateID:          reobsUpdateID,
		EffectiveAt:       time.Unix(1_700_000_001, 0).UTC(),
		Messages: []cantonclient.CantonMessage{{
			AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent,
			Registrar:           sampleRegistrar,
			Owner:               sampleOwner,
			EmitterID:           sampleEmitterID,
			Sequence:            3,
			Payload:             []byte{0x01},
		}},
	}

	w.handleReobservation(context.Background(), zap.NewNop(), client, &gossipv1.ObservationRequest{
		ChainId: uint32(vaa.ChainIDCanton),
		TxHash:  reobsUpdateID.TxID(),
	})

	got := <-msgC
	assert.True(t, got.IsReobservation)
	assert.Equal(t, uint64(3), got.Sequence)
	assert.Equal(t, reobsUpdateID.TxID(), got.TxID)
	assert.Equal(t, wantEmitterAddress(t), got.EmitterAddress)
	assert.Equal(t, []cantonclient.UpdateID{reobsUpdateID}, client.getTransactionRequests)
}

func TestHandleReobservationRejectsMalformedTxHash(t *testing.T) {
	legacyOffsetTxID := make([]byte, 32)
	legacyOffsetTxID[31] = 0x01
	cases := []struct {
		name   string
		txHash []byte
	}{
		{name: "empty", txHash: nil},
		{name: "legacy 32-byte offset", txHash: legacyOffsetTxID},
		{name: "update id one byte short", txHash: mustParseUpdateID(sampleUpdateIDHex).TxID()[:cantonclient.UpdateIDTxIDLen-1]},
		{name: "wrong multihash prefix", txHash: append([]byte{0x13, 0x20}, mustParseUpdateID(sampleUpdateIDHex).TxID()[2:]...)},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 1)
			w := testWatcher(t, msgC)
			client := newFakeClient()
			w.handleReobservation(context.Background(), zap.NewNop(), client, &gossipv1.ObservationRequest{
				ChainId: uint32(vaa.ChainIDCanton),
				TxHash:  tc.txHash,
			})
			assert.Zero(t, client.getTransactionRequestCount(), "a malformed tx_hash must not reach the participant")
			assert.Empty(t, msgC)
		})
	}
}

func TestHandleReobservationRejectsMismatchedUpdateID(t *testing.T) {
	msgC := make(chan *common.MessagePublication, 1)
	w := testWatcher(t, msgC)
	requestedUpdateID := mustParseUpdateID(reobsUpdateIDHex)
	client := newFakeClient()
	client.byUpdateID[requestedUpdateID] = cantonclient.CantonTransaction{
		UpdateID:    mustParseUpdateID(sampleUpdateIDHex),
		EffectiveAt: time.Unix(1_700_000_001, 0).UTC(),
		Messages:    []cantonclient.CantonMessage{{AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent, Registrar: sampleRegistrar, Owner: sampleOwner, EmitterID: sampleEmitterID}},
	}

	w.handleReobservation(context.Background(), zap.NewNop(), client, &gossipv1.ObservationRequest{
		ChainId: uint32(vaa.ChainIDCanton),
		TxHash:  requestedUpdateID.TxID(),
	})
	assert.Empty(t, msgC)
}

func TestHandleReobservationWrongChainPanics(t *testing.T) {
	w := testWatcher(t, make(chan *common.MessagePublication, 1))
	require.Panics(t, func() {
		w.handleReobservation(context.Background(), zap.NewNop(), newFakeClient(), &gossipv1.ObservationRequest{
			ChainId: uint32(vaa.ChainIDEthereum),
			TxHash:  mustParseUpdateID(sampleUpdateIDHex).TxID(),
		})
	})
}

func TestCantonDialOptsAppendsExtraLedgerDialOpts(t *testing.T) {
	extraLedgerDialOpt := grpc.WithUserAgent("canton-watcher-test")
	completeAuth := AuthConfig{TokenURL: "https://idp.example/token", ClientID: "watcher", ClientSecret: "secret"}
	cases := []struct {
		name              string
		unsafeDevMode     bool
		auth              AuthConfig
		extraDialOpts     []grpc.DialOption
		wantDialOptsCount int
	}{
		{name: "dev mode without extras", unsafeDevMode: true, wantDialOptsCount: 0},
		{name: "dev mode with one extra", unsafeDevMode: true, extraDialOpts: []grpc.DialOption{extraLedgerDialOpt}, wantDialOptsCount: 1},
		{name: "oauth without extras", auth: completeAuth, wantDialOptsCount: 1},
		{name: "oauth with one extra", auth: completeAuth, extraDialOpts: []grpc.DialOption{extraLedgerDialOpt}, wantDialOptsCount: 2},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "localhost:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), tc.auth, tc.unsafeDevMode, nil, nil)
			require.NoError(t, err)
			w.extraLedgerDialOpts = tc.extraDialOpts
			dialOpts := w.cantonDialOpts(context.Background())
			require.Len(t, dialOpts, tc.wantDialOptsCount)
			if len(tc.extraDialOpts) == 1 {
				assert.Same(t, extraLedgerDialOpt, dialOpts[0])
			}
			assert.Len(t, w.extraLedgerDialOpts, len(tc.extraDialOpts), "cantonDialOpts must not grow the watcher's extras")
		})
	}
}

func TestNewWatcherBuildsOAuthClientCredentials(t *testing.T) {
	completeAuth := AuthConfig{TokenURL: "https://idp.example/token", ClientID: "watcher", ClientSecret: "secret"}
	withAudience := func(audience string) AuthConfig {
		auth := completeAuth
		auth.Audience = audience
		return auth
	}
	testCases := []struct {
		name                 string
		auth                 AuthConfig
		expectedOAuth        bool
		expectedAudience     string
		expectedErrorMessage string
	}{
		{name: "no OAuth", auth: AuthConfig{}},
		{name: "OAuth without audience", auth: completeAuth, expectedOAuth: true},
		{name: "OAuth with audience", auth: withAudience("https://canton.network.global"), expectedOAuth: true, expectedAudience: "https://canton.network.global"},
		{name: "audience without OAuth", auth: AuthConfig{Audience: "https://canton.network.global"}, expectedErrorMessage: "audience requires"},
		{name: "partial OAuth", auth: AuthConfig{TokenURL: completeAuth.TokenURL, ClientID: completeAuth.ClientID}, expectedErrorMessage: "all be set together"},
		{name: "lone client secret", auth: AuthConfig{ClientSecret: completeAuth.ClientSecret}, expectedErrorMessage: "all be set together"},
		{name: "whitespace-only audience", auth: withAudience("\t"), expectedErrorMessage: "whitespace"},
		{name: "audience with a trailing space", auth: withAudience("https://canton.network.global "), expectedErrorMessage: "whitespace"},
		{name: "audience with a control character", auth: withAudience("https://canton.network\x00.global"), expectedErrorMessage: "control character"},
		{name: "http token URL", auth: AuthConfig{TokenURL: "http://idp.example/token", ClientID: completeAuth.ClientID, ClientSecret: completeAuth.ClientSecret}, expectedErrorMessage: "auth token URL"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "localhost:0", testVersionedWindowPackageIDs(t), guardianGovernanceReadScope(t), testCase.auth, false, nil, nil)
			if testCase.expectedErrorMessage != "" {
				require.ErrorContains(t, err, testCase.expectedErrorMessage)
				require.Nil(t, w)
				return
			}
			require.NoError(t, err)
			if !testCase.expectedOAuth {
				require.Nil(t, w.oauthClientCredentials)
				require.Empty(t, w.cantonDialOpts(context.Background()))
				return
			}
			expectedAudience, err := cantonclient.ParseOAuthAudience(testCase.expectedAudience)
			require.NoError(t, err)
			expectedTokenURL, err := cantonclient.ParseOAuthTokenURL(completeAuth.TokenURL)
			require.NoError(t, err)
			require.Equal(t, &cantonclient.OAuthClientCredentials{
				TokenURL:     expectedTokenURL,
				ClientID:     completeAuth.ClientID,
				ClientSecret: completeAuth.ClientSecret,
				Audience:     expectedAudience,
			}, w.oauthClientCredentials)
			require.Len(t, w.cantonDialOpts(context.Background()), 1)
		})
	}
}

func TestNewWatcherRefusesWildcardOutsideDevMode(t *testing.T) {
	currentOnlyPackageIDs, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID, Version: testCurrentPackageVersion}, cantonclient.RetiringPackageConfig{}, time.Now())
	require.NoError(t, err)
	currentOnlyWithoutVersion, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{}, time.Now())
	require.NoError(t, err)
	retiringOnlyApproved, err := cantonclient.ParseApprovedCorePackages([]byte(`[{"packageId":"` + testRetiringPackageID + `","version":"` + testRetiringPackageVersion + `"}]`))
	require.NoError(t, err)
	currentApprovedAtOtherVersion, err := cantonclient.ParseApprovedCorePackages([]byte(`[{"packageId":"` + testCurrentPackageID + `","version":"9.9.9"},{"packageId":"` + testRetiringPackageID + `","version":"` + testRetiringPackageVersion + `"}]`))
	require.NoError(t, err)
	cases := []struct {
		name                 string
		acceptedPackageIDs   cantonclient.AcceptedPackageIDs
		approvedCorePackages *cantonclient.ApprovedCorePackages
		unsafeDevMode        bool
		wantErr              string
	}{
		{name: "current id outside the approved list outside dev mode", acceptedPackageIDs: currentOnlyPackageIDs, approvedCorePackages: &retiringOnlyApproved, wantErr: "not in the approved list"},
		{name: "current id approved at another version outside dev mode", acceptedPackageIDs: currentOnlyPackageIDs, approvedCorePackages: &currentApprovedAtOtherVersion, wantErr: "is approved as 9.9.9"},
		{name: "window with an unapproved current id outside dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), approvedCorePackages: &retiringOnlyApproved, wantErr: "not in the approved list"},
		{name: "current id outside the approved list in dev mode", acceptedPackageIDs: currentOnlyPackageIDs, approvedCorePackages: &retiringOnlyApproved, unsafeDevMode: true},
		{name: "wildcard in dev mode", acceptedPackageIDs: cantonclient.AcceptAnyPackageID(), unsafeDevMode: true},
		{name: "wildcard outside dev mode", acceptedPackageIDs: cantonclient.AcceptAnyPackageID(), wantErr: "unsafe dev mode only"},
		{name: "pinned outside dev mode", acceptedPackageIDs: currentOnlyPackageIDs},
		{name: "upgrade window outside dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t)},
		{name: "pinned without version outside dev mode", acceptedPackageIDs: currentOnlyWithoutVersion, wantErr: "needs an expected version"},
		{name: "upgrade window without versions outside dev mode", acceptedPackageIDs: testUpgradeWindowPackageIDs(t), wantErr: "needs an expected version"},
		{name: "pinned without version in dev mode", acceptedPackageIDs: currentOnlyWithoutVersion, unsafeDevMode: true},
		{name: "empty set outside dev mode", acceptedPackageIDs: cantonclient.AcceptedPackageIDs{}, wantErr: "no accepted"},
		{name: "empty set in dev mode", acceptedPackageIDs: cantonclient.AcceptedPackageIDs{}, unsafeDevMode: true, wantErr: "no accepted"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			approvedCorePackages := testApprovedCorePackages(t)
			if tc.approvedCorePackages != nil {
				approvedCorePackages = tc.approvedCorePackages
			}
			w, err := newWatcherWithApprovedList(*approvedCorePackages, "canton:0", tc.acceptedPackageIDs, guardianGovernanceReadScope(t), AuthConfig{}, tc.unsafeDevMode, nil, nil)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Nil(t, w)
				return
			}
			require.NoError(t, err)
			require.NotNil(t, w)
		})
	}
}

// SECURITY: the any-party read scope turns the registrar pin off and reads every party.
func TestNewWatcherRefusesAnyPartyReadScopeOutsideDevMode(t *testing.T) {
	cases := []struct {
		name          string
		readScope     cantonclient.ReadScope
		unsafeDevMode bool
		wantErr       string
	}{
		{name: "any-party read scope outside dev mode", readScope: anyPartyReadScope(t), wantErr: errAnyPartyReadScopeOutsideDevMode.Error()},
		{name: "any-party read scope in dev mode", readScope: anyPartyReadScope(t), unsafeDevMode: true},
		{name: "guardianGovernance read scope outside dev mode", readScope: guardianGovernanceReadScope(t)},
		{name: "guardianGovernance read scope in dev mode", readScope: guardianGovernanceReadScope(t), unsafeDevMode: true},
		{name: "zero read scope outside dev mode", readScope: cantonclient.ReadScope{}, wantErr: "cantonclient: read scope not constructed"},
		{name: "zero read scope in dev mode", readScope: cantonclient.ReadScope{}, unsafeDevMode: true, wantErr: "cantonclient: read scope not constructed"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			w, err := newWatcherWithApprovedList(*testApprovedCorePackages(t), "canton:0", testVersionedWindowPackageIDs(t), tc.readScope, AuthConfig{}, tc.unsafeDevMode, nil, nil)
			if tc.wantErr != "" {
				require.EqualError(t, err, tc.wantErr)
				assert.Nil(t, w)
				return
			}
			require.NoError(t, err)
			require.NotNil(t, w)
			assert.Equal(t, tc.readScope, w.readScope)
		})
	}
}

// NewWatcher checks the approved list compiled into guardiand.
func TestNewWatcherChecksCompiledApprovedList(t *testing.T) {
	approvedFileJSON, err := os.ReadFile("../../cantonclient/approved_core_packages.json")
	require.NoError(t, err)
	var approvedFileEntries []struct {
		PackageID string `json:"packageId"`
		Version   string `json:"version"`
	}
	require.NoError(t, json.Unmarshal(approvedFileJSON, &approvedFileEntries))
	require.NotEmpty(t, approvedFileEntries)
	approvedPackageIDs, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: approvedFileEntries[0].PackageID, Version: approvedFileEntries[0].Version}, cantonclient.RetiringPackageConfig{}, time.Now())
	require.NoError(t, err)

	cases := []struct {
		name               string
		acceptedPackageIDs cantonclient.AcceptedPackageIDs
		unsafeDevMode      bool
		wantErr            string
	}{
		{name: "approved id outside dev mode", acceptedPackageIDs: approvedPackageIDs},
		{name: "unapproved test ids outside dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), wantErr: "not in the approved list"},
		{name: "unapproved test ids in dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), unsafeDevMode: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			w, err := NewWatcher("canton:0", tc.acceptedPackageIDs, guardianGovernanceReadScope(t), AuthConfig{}, tc.unsafeDevMode, nil, nil)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Nil(t, w)
				return
			}
			require.NoError(t, err)
			require.NotNil(t, w)
		})
	}
}

func TestRunRefusesDisallowedPackageSets(t *testing.T) {
	currentOnlyWithoutVersion, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{}, time.Now())
	require.NoError(t, err)
	cases := []struct {
		name               string
		acceptedPackageIDs cantonclient.AcceptedPackageIDs
		readScope          cantonclient.ReadScope
		unsafeDevMode      bool
		wantErr            string
	}{
		{name: "wildcard outside dev mode", acceptedPackageIDs: cantonclient.AcceptAnyPackageID(), wantErr: "unsafe dev mode only"},
		{name: "zero value outside dev mode", acceptedPackageIDs: cantonclient.AcceptedPackageIDs{}, wantErr: "no accepted"},
		{name: "zero value in dev mode", acceptedPackageIDs: cantonclient.AcceptedPackageIDs{}, unsafeDevMode: true, wantErr: "no accepted"},
		{name: "pinned without version outside dev mode", acceptedPackageIDs: currentOnlyWithoutVersion, wantErr: "needs an expected version"},
		{name: "window without versions outside dev mode", acceptedPackageIDs: testUpgradeWindowPackageIDs(t), wantErr: "needs an expected version"},
		{name: "approved window with a zero read scope outside dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), wantErr: "read scope not constructed"},
		{name: "approved window with a zero read scope in dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), unsafeDevMode: true, wantErr: "read scope not constructed"},
		{name: "approved window with the any-party read scope outside dev mode", acceptedPackageIDs: testVersionedWindowPackageIDs(t), readScope: anyPartyReadScope(t), wantErr: errAnyPartyReadScopeOutsideDevMode.Error()},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			fake := newFakeClient()
			w := &Watcher{acceptedPackageIDs: tc.acceptedPackageIDs, readScope: tc.readScope, unsafeDevMode: tc.unsafeDevMode, cantonClient: fake, approvedCorePackages: *testApprovedCorePackages(t)}

			err := w.Run(context.Background())

			require.ErrorContains(t, err, tc.wantErr)
			assert.Zero(t, fake.subscribeCount())
			assert.Zero(t, fake.vettedPackageMetadataCallCount())
		})
	}
}

// A retiring id without a current id has no constructor; the parser rejects it.
func TestRetiringOnlyPackageSetIsUnconstructible(t *testing.T) {
	accepted, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{}, cantonclient.RetiringPackageConfig{
		PackageIDHex:     testRetiringPackageID,
		AcceptedUntilUTC: retiringDeadlineFromNow(time.Hour),
		Version:          testRetiringPackageVersion,
	}, time.Now())

	require.ErrorContains(t, err, "current core package id")
	assert.True(t, accepted.IsEmpty())
}

// acceptedPackageIDSeries returns wormhole_canton_accepted_package_ids as role -> package id for series set to 1.
func acceptedPackageIDSeries(t *testing.T) map[string]string {
	t.Helper()
	metricFamilies, err := prometheus.DefaultGatherer.Gather()
	require.NoError(t, err)
	series := map[string]string{}
	for _, metricFamily := range metricFamilies {
		if metricFamily.GetName() != "wormhole_canton_accepted_package_ids" {
			continue
		}
		for _, metric := range metricFamily.GetMetric() {
			require.Equal(t, float64(1), metric.GetGauge().GetValue())
			labels := map[string]string{}
			for _, label := range metric.GetLabel() {
				labels[label.GetName()] = label.GetValue()
			}
			series[labels["role"]] = labels["package_id"]
		}
	}
	return series
}

func windowPackageIDs(t *testing.T, acceptedUntil time.Time, startupWallClock time.Time) cantonclient.AcceptedPackageIDs {
	t.Helper()
	accepted, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{
		PackageIDHex:     testRetiringPackageID,
		AcceptedUntilUTC: acceptedUntil.Format(cantonclient.RetiringPackageDeadlineLayout),
	}, startupWallClock)
	require.NoError(t, err)
	return accepted
}

func TestReportAcceptedPackageIDs(t *testing.T) {
	reportWallClock := time.Date(2026, 11, 17, 12, 0, 0, 0, time.UTC)
	futureDeadline := reportWallClock.Add(24 * time.Hour)
	pastDeadline := reportWallClock.Add(-time.Hour)
	currentOnlyPackageIDs, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{}, reportWallClock)
	require.NoError(t, err)
	cases := []struct {
		name                string
		acceptedPackageIDs  cantonclient.AcceptedPackageIDs
		wantSeries          map[string]string
		wantDeadlineSeconds float64
		wantWarningMessages []string
	}{
		{
			name:                "upgrade window",
			acceptedPackageIDs:  windowPackageIDs(t, futureDeadline, reportWallClock),
			wantSeries:          map[string]string{"current": testCurrentPackageID, "retiring": testRetiringPackageID},
			wantDeadlineSeconds: float64(futureDeadline.Unix()),
			wantWarningMessages: []string{upgradeWindowOpenMessage},
		},
		{
			name:                "upgrade window after its deadline",
			acceptedPackageIDs:  windowPackageIDs(t, pastDeadline, reportWallClock),
			wantSeries:          map[string]string{"current": testCurrentPackageID, "retiring": testRetiringPackageID},
			wantDeadlineSeconds: float64(pastDeadline.Unix()),
			wantWarningMessages: []string{upgradeWindowOpenMessage, retiringDeadlinePassedMessage},
		},
		{
			name:               "current only replaces the window series",
			acceptedPackageIDs: currentOnlyPackageIDs,
			wantSeries:         map[string]string{"current": testCurrentPackageID},
		},
		{
			name:               "dev-mode wildcard",
			acceptedPackageIDs: cantonclient.AcceptAnyPackageID(),
			wantSeries:         map[string]string{"current": "*"},
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			core, logs := observer.New(zapcore.WarnLevel)

			reportAcceptedPackageIDs(zap.New(core), tc.acceptedPackageIDs, reportWallClock)

			assert.Equal(t, tc.wantSeries, acceptedPackageIDSeries(t))
			assert.Equal(t, tc.wantDeadlineSeconds, testutil.ToFloat64(retiringPackageAcceptedUntilGauge))
			messages := make([]string, 0, logs.Len())
			for _, entry := range logs.All() {
				messages = append(messages, entry.Message)
			}
			assert.Equal(t, len(tc.wantWarningMessages), len(messages))
			for index, wantMessage := range tc.wantWarningMessages {
				assert.Equal(t, wantMessage, messages[index])
			}
			if len(tc.wantWarningMessages) == 0 {
				return
			}
			fields := logs.All()[0].ContextMap()
			assert.Equal(t, testCurrentPackageID, fields["currentPackageId"])
			assert.Equal(t, testRetiringPackageID, fields["retiringPackageId"])
		})
	}
}

func TestHeartbeatContractAddress(t *testing.T) {
	currentOnlyPackageIDs, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: testCurrentPackageID}, cantonclient.RetiringPackageConfig{}, time.Now())
	require.NoError(t, err)
	cases := []struct {
		name               string
		acceptedPackageIDs cantonclient.AcceptedPackageIDs
		want               string
	}{
		{name: "current only", acceptedPackageIDs: currentOnlyPackageIDs, want: testCurrentPackageID},
		{name: "upgrade window", acceptedPackageIDs: windowPackageIDs(t, time.Now().Add(time.Hour), time.Now()), want: testCurrentPackageID + "," + testRetiringPackageID},
		{name: "dev-mode wildcard", acceptedPackageIDs: cantonclient.AcceptAnyPackageID(), want: "*"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			w := &Watcher{acceptedPackageIDs: tc.acceptedPackageIDs}
			contractAddress := w.heartbeatContractAddress()
			assert.Equal(t, tc.want, contractAddress)
			assert.LessOrEqual(t, len(contractAddress), maxHeartbeatContractAddressLen)
		})
	}
}

func acceptedPublishCount(t *testing.T, role string) float64 {
	t.Helper()
	return testutil.ToFloat64(acceptedPublishMessages.WithLabelValues(role))
}

func TestProcessMessageCountsAcceptedPublishByRole(t *testing.T) {
	cases := []struct {
		name                  string
		role                  cantonclient.AcceptedPackageRole
		isReobservation       bool
		wantCurrentIncrement  float64
		wantRetiringIncrement float64
		wantEmitted           bool
	}{
		{name: "current", role: cantonclient.AcceptedPackageRoleCurrent, wantCurrentIncrement: 1, wantEmitted: true},
		{name: "retiring", role: cantonclient.AcceptedPackageRoleRetiring, wantRetiringIncrement: 1, wantEmitted: true},
		{name: "reobservation is not counted", role: cantonclient.AcceptedPackageRoleRetiring, isReobservation: true, wantEmitted: true},
		{name: "unknown role is dropped", role: cantonclient.AcceptedPackageRole(0)},
		{name: "out-of-range role is dropped", role: cantonclient.AcceptedPackageRole(3)},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			msgC := make(chan *common.MessagePublication, 1)
			w := testWatcher(t, msgC)
			currentBefore := acceptedPublishCount(t, "current")
			retiringBefore := acceptedPublishCount(t, "retiring")
			event := cantonclient.CantonMessageEvent{
				ParticipantOffset: 1,
				UpdateID:          mustParseUpdateID(sampleUpdateIDHex),
				EffectiveAt:       time.Unix(1_700_000_000, 0).UTC(),
				Message:           cantonclient.CantonMessage{AcceptedPackageRole: tc.role, Registrar: sampleRegistrar, Owner: sampleOwner, EmitterID: sampleEmitterID},
			}

			processMessageForTest(t, w, event, tc.isReobservation)

			assert.Equal(t, tc.wantCurrentIncrement, acceptedPublishCount(t, "current")-currentBefore)
			assert.Equal(t, tc.wantRetiringIncrement, acceptedPublishCount(t, "retiring")-retiringBefore)
			assert.Equal(t, tc.wantEmitted, len(msgC) == 1)
		})
	}
}

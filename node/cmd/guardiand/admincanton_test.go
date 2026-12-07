package guardiand

import (
	"bytes"
	"context"
	"encoding/hex"
	"encoding/json"
	"errors"
	"strings"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/watchers/canton"
)

const (
	listedPackageIDHex = "1111111111111111111111111111111111111111111111111111111111111111"
	otherPackageIDHex  = "2222222222222222222222222222222222222222222222222222222222222222"
	listedUpdateIDHex  = "1220ac5126912ade361264f7d40c4711a72dc9b3d12e9ec044a07d5df586b2fe397b"
	listedRegistrar    = "guardianGovernance::1220a4d7463bd34b2ba3704401b48ab41d8f88cdcbe512fc1ef071aad97fef106161"
	foreignRegistrar   = "rogueGovernance::1220c27103c953779ec7a88ef5e7c556ad079a78421c836975e4b1064cf28cf0544f"
	listedOwner        = "vector-owner::1220cafebabe"
)

func listedReadScope(t *testing.T) cantonclient.ReadScope {
	t.Helper()
	readScope, err := cantonclient.ParseReadScope(listedRegistrar, false)
	require.NoError(t, err)
	return readScope
}

// rangePublish is a publish of the fake ledger with the package id that executed it.
type rangePublish struct {
	executingPackageIDHex string
	event                 cantonclient.CantonMessageEvent
}

// fakeRangeClient visits rangePublishes grouped by offset, filtered by the template like the gRPC client.
type fakeRangeClient struct {
	ledgerEnd                  int64
	ledgerEndErr               error
	rangePublishes             []rangePublish
	streamErrAfterTransactions int
	streamErr                  error
	rangeRequests              [][2]int64
}

func (f *fakeRangeClient) GetLedgerEnd(context.Context) (int64, error) {
	return f.ledgerEnd, f.ledgerEndErr
}

func (f *fakeRangeClient) Close() error { return nil }

// VisitPublishesInRange visits one transaction per offset with the accepted publishes at that offset.
// A set streamErr ends the read after streamErrAfterTransactions visits.
func (f *fakeRangeClient) VisitPublishesInRange(_ context.Context, beginExclusive int64, endInclusive int64, tmpl cantonclient.TemplateID, choiceName string, visitTransaction func(cantonclient.CantonTransaction) error) error {
	f.rangeRequests = append(f.rangeRequests, [2]int64{beginExclusive, endInclusive})
	if choiceName != "PublishMessage" || tmpl.ModuleName != "Wormhole.Core.State" || tmpl.EntityName != "Emitter" {
		return errors.New("unexpected template filter")
	}
	transactions := []cantonclient.CantonTransaction{}
	for _, publish := range f.rangePublishes {
		inRange := publish.event.ParticipantOffset > beginExclusive && publish.event.ParticipantOffset <= endInclusive
		verdict := tmpl.AcceptedPackageIDs.VerdictForPublish(publish.executingPackageIDHex, publish.event.RecordTime)
		if _, accepted := verdict.AcceptedRole(); !inRange || !accepted {
			continue
		}
		lastIndex := len(transactions) - 1
		if lastIndex >= 0 && transactions[lastIndex].ParticipantOffset == publish.event.ParticipantOffset {
			transactions[lastIndex].Messages = append(transactions[lastIndex].Messages, publish.event.Message)
			continue
		}
		transactions = append(transactions, cantonclient.CantonTransaction{
			ParticipantOffset: publish.event.ParticipantOffset,
			UpdateID:          publish.event.UpdateID,
			EffectiveAt:       publish.event.EffectiveAt,
			RecordTime:        publish.event.RecordTime,
			Messages:          []cantonclient.CantonMessage{publish.event.Message},
		})
	}
	for transactionIndex, transaction := range transactions {
		if f.streamErr != nil && transactionIndex == f.streamErrAfterTransactions {
			return f.streamErr
		}
		if err := visitTransaction(transaction); err != nil {
			return err
		}
	}
	if f.streamErr != nil && len(transactions) == f.streamErrAfterTransactions {
		return f.streamErr
	}
	return nil
}

func listedPublish(executingPackageIDHex string, participantOffset int64, sequence uint64) rangePublish {
	updateID, err := cantonclient.ParseUpdateID(listedUpdateIDHex)
	if err != nil {
		panic(err)
	}
	return rangePublish{
		executingPackageIDHex: executingPackageIDHex,
		event: cantonclient.CantonMessageEvent{
			ParticipantOffset: participantOffset,
			UpdateID:          updateID,
			EffectiveAt:       time.Date(2026, 11, 17, 9, 0, 0, 0, time.UTC),
			RecordTime:        time.Date(2026, 11, 17, 9, 0, 1, 0, time.UTC),
			Message: cantonclient.CantonMessage{
				Registrar:           listedRegistrar,
				Owner:               listedOwner,
				EmitterID:           7,
				Sequence:            sequence,
				AcceptedPackageRole: cantonclient.AcceptedPackageRoleCurrent,
			},
		},
	}
}

func foreignRegistrarPublish(participantOffset int64, sequence uint64) rangePublish {
	publish := listedPublish(listedPackageIDHex, participantOffset, sequence)
	publish.event.Message.Registrar = foreignRegistrar
	return publish
}

// parsedListingOutput is the record lines and the final summary line of one canton-list-publishes run.
type parsedListingOutput struct {
	records []cantonPublishRecord
	summary cantonPublishListingSummary
}

// parseListingOutput requires record lines followed by exactly one summary line.
func parseListingOutput(t *testing.T, output string) parsedListingOutput {
	t.Helper()
	lines := strings.Split(strings.TrimSuffix(output, "\n"), "\n")
	require.NotEmpty(t, lines)
	parsed := parsedListingOutput{records: []cantonPublishRecord{}}
	for _, line := range lines[:len(lines)-1] {
		require.False(t, strings.HasPrefix(line, `{"summary":`), "summary line before the last line")
		decoder := json.NewDecoder(strings.NewReader(line))
		decoder.DisallowUnknownFields()
		var record cantonPublishRecord
		require.NoError(t, decoder.Decode(&record))
		parsed.records = append(parsed.records, record)
	}
	summaryDecoder := json.NewDecoder(strings.NewReader(lines[len(lines)-1]))
	summaryDecoder.DisallowUnknownFields()
	var summaryLine cantonPublishListingSummaryLine
	require.NoError(t, summaryDecoder.Decode(&summaryLine))
	parsed.summary = summaryLine.Summary
	return parsed
}

func sequencesOfRecords(records []cantonPublishRecord) []uint64 {
	sequences := make([]uint64, 0, len(records))
	for _, record := range records {
		sequences = append(sequences, record.Sequence)
	}
	return sequences
}

func mustParseListingEndOffset(t *testing.T, isToOffsetFlagSet bool, toOffset int64) cantonListingEndOffset {
	t.Helper()
	listingEnd, err := parseCantonListingEndOffset(isToOffsetFlagSet, toOffset)
	require.NoError(t, err)
	return listingEnd
}

func TestListPublishesFiltersByExecutingPackage(t *testing.T) {
	ledger := []rangePublish{
		listedPublish(listedPackageIDHex, 5, 1),
		listedPublish(otherPackageIDHex, 6, 2),
		listedPublish(listedPackageIDHex, 9, 3),
		listedPublish(listedPackageIDHex, 21, 4),
	}
	updateID, err := cantonclient.ParseUpdateID(listedUpdateIDHex)
	require.NoError(t, err)
	wantEmitterAddress := canton.DeriveEmitterAddress(listedRegistrar, listedOwner, 7)
	cases := []struct {
		name               string
		executingPackageID string
		fromOffset         int64
		isToOffsetFlagSet  bool
		toOffset           int64
		ledgerEnd          int64
		ledgerEndErr       error
		wantSequences      []uint64
		wantRange          [2]int64
		wantErr            string
	}{
		{name: "matching id", executingPackageID: listedPackageIDHex, fromOffset: 0, ledgerEnd: 20, wantSequences: []uint64{1, 3}, wantRange: [2]int64{0, 20}},
		{name: "other id", executingPackageID: otherPackageIDHex, fromOffset: 0, ledgerEnd: 20, wantSequences: []uint64{2}, wantRange: [2]int64{0, 20}},
		{name: "from offset excludes earlier publishes", executingPackageID: listedPackageIDHex, fromOffset: 5, ledgerEnd: 20, wantSequences: []uint64{3}, wantRange: [2]int64{5, 20}},
		{name: "empty range", executingPackageID: listedPackageIDHex, fromOffset: 20, ledgerEnd: 20, wantSequences: []uint64{}, wantRange: [2]int64{20, 20}},
		{name: "to offset excludes later publishes", executingPackageID: listedPackageIDHex, fromOffset: 0, isToOffsetFlagSet: true, toOffset: 8, ledgerEnd: 20, wantSequences: []uint64{1}, wantRange: [2]int64{0, 8}},
		{name: "to offset at the ledger end", executingPackageID: listedPackageIDHex, fromOffset: 0, isToOffsetFlagSet: true, toOffset: 20, ledgerEnd: 20, wantSequences: []uint64{1, 3}, wantRange: [2]int64{0, 20}},
		{name: "to offset equal to from offset", executingPackageID: listedPackageIDHex, fromOffset: 9, isToOffsetFlagSet: true, toOffset: 9, ledgerEnd: 20, wantSequences: []uint64{}, wantRange: [2]int64{9, 9}},
		{name: "to offset above the ledger end", executingPackageID: listedPackageIDHex, fromOffset: 0, isToOffsetFlagSet: true, toOffset: 21, ledgerEnd: 20, wantErr: "--toOffset 21 is after the ledger end 20"},
		{name: "to offset before from offset", executingPackageID: listedPackageIDHex, fromOffset: 9, isToOffsetFlagSet: true, toOffset: 8, ledgerEnd: 20, wantErr: "--fromOffset 9 is after the listing end 8"},
		{name: "from offset after ledger end", executingPackageID: listedPackageIDHex, fromOffset: 21, ledgerEnd: 20, wantErr: "--fromOffset 21 is after the listing end 20"},
		{name: "negative from offset", executingPackageID: listedPackageIDHex, fromOffset: -1, ledgerEnd: 20, wantErr: "negative"},
		{name: "malformed package id", executingPackageID: "pkg", fromOffset: 0, ledgerEnd: 20, wantErr: "64 lowercase hex"},
		{name: "ledger end error", executingPackageID: listedPackageIDHex, fromOffset: 0, ledgerEndErr: errors.New("unavailable"), wantErr: "unavailable"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			client := &fakeRangeClient{ledgerEnd: tc.ledgerEnd, ledgerEndErr: tc.ledgerEndErr, rangePublishes: ledger}
			var output bytes.Buffer

			err := listCantonPublishes(context.Background(), client, listedReadScope(t), tc.fromOffset, mustParseListingEndOffset(t, tc.isToOffsetFlagSet, tc.toOffset), tc.executingPackageID, &output)

			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Empty(t, output.String(), "a run that fails before the read writes no line")
				assert.Empty(t, client.rangeRequests)
				return
			}
			require.NoError(t, err)
			parsed := parseListingOutput(t, output.String())
			assert.Equal(t, [][2]int64{tc.wantRange}, client.rangeRequests)
			for _, record := range parsed.records {
				assert.Equal(t, uint16(vaa.ChainIDCanton), record.EmitterChain)
				assert.Equal(t, hex.EncodeToString(wantEmitterAddress[:]), record.EmitterAddress)
				assert.Equal(t, listedUpdateIDHex, record.UpdateID)
				assert.Equal(t, hex.EncodeToString(updateID.TxID()), record.TxID)
				assert.Equal(t, "2026-11-17T09:00:01Z", record.RecordTime)
			}
			assert.Equal(t, tc.wantSequences, sequencesOfRecords(parsed.records))
			assert.Equal(t, cantonPublishListingSummary{
				ListedThroughOffset:          tc.wantRange[1],
				ListingEndOffset:             tc.wantRange[1],
				LedgerEnd:                    tc.ledgerEnd,
				IsComplete:                   true,
				RecordCount:                  len(tc.wantSequences),
				SkippedForeignRegistrarCount: 0,
			}, parsed.summary)
		})
	}
}

func TestListPublishesSkipsForeignRegistrar(t *testing.T) {
	cases := []struct {
		name                             string
		readScope                        cantonclient.ReadScope
		ledger                           []rangePublish
		wantSequences                    []uint64
		wantSkippedForeignRegistrarCount int
		wantErr                          string
	}{
		{name: "guardianGovernance read scope", readScope: listedReadScope(t), ledger: []rangePublish{listedPublish(listedPackageIDHex, 5, 1), foreignRegistrarPublish(6, 2)}, wantSequences: []uint64{1}, wantSkippedForeignRegistrarCount: 1},
		{name: "foreign publish in a listed transaction", readScope: listedReadScope(t), ledger: []rangePublish{listedPublish(listedPackageIDHex, 5, 1), foreignRegistrarPublish(5, 2)}, wantSequences: []uint64{1}, wantSkippedForeignRegistrarCount: 1},
		{name: "only foreign-registrar publishes", readScope: listedReadScope(t), ledger: []rangePublish{foreignRegistrarPublish(5, 1), foreignRegistrarPublish(6, 2)}, wantSequences: []uint64{}, wantSkippedForeignRegistrarCount: 2},
		{name: "zero read scope", readScope: cantonclient.ReadScope{}, ledger: []rangePublish{listedPublish(listedPackageIDHex, 5, 1)}, wantErr: "not constructed"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			client := &fakeRangeClient{ledgerEnd: 20, rangePublishes: tc.ledger}
			var output bytes.Buffer

			err := listCantonPublishes(context.Background(), client, tc.readScope, 0, mustParseListingEndOffset(t, false, 0), listedPackageIDHex, &output)

			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				assert.Empty(t, output.String())
				assert.Empty(t, client.rangeRequests)
				return
			}
			require.NoError(t, err)
			parsed := parseListingOutput(t, output.String())
			assert.Equal(t, tc.wantSequences, sequencesOfRecords(parsed.records))
			assert.True(t, parsed.summary.IsComplete)
			assert.Equal(t, int64(20), parsed.summary.ListedThroughOffset)
			assert.Equal(t, len(tc.wantSequences), parsed.summary.RecordCount)
			assert.Equal(t, tc.wantSkippedForeignRegistrarCount, parsed.summary.SkippedForeignRegistrarCount)
		})
	}
}

func TestListPublishesStreamsMoreThanTheFormerCap(t *testing.T) {
	const publishCount = 100_001
	ledger := make([]rangePublish, 0, publishCount)
	for offset := int64(1); offset <= publishCount; offset++ {
		ledger = append(ledger, listedPublish(listedPackageIDHex, offset, uint64(offset)))
	}
	client := &fakeRangeClient{ledgerEnd: publishCount, rangePublishes: ledger}
	var output bytes.Buffer

	err := listCantonPublishes(context.Background(), client, listedReadScope(t), 0, mustParseListingEndOffset(t, false, 0), listedPackageIDHex, &output)

	require.NoError(t, err)
	parsed := parseListingOutput(t, output.String())
	require.Len(t, parsed.records, publishCount)
	assert.Equal(t, uint64(1), parsed.records[0].Sequence)
	assert.Equal(t, uint64(publishCount), parsed.records[publishCount-1].Sequence)
	assert.Equal(t, cantonPublishListingSummary{
		ListedThroughOffset: publishCount,
		ListingEndOffset:    publishCount,
		LedgerEnd:           publishCount,
		IsComplete:          true,
		RecordCount:         publishCount,
	}, parsed.summary)
}

// failingWriter fails its failingWriteNumber-th Write and accepts every other Write.
type failingWriter struct {
	failingWriteNumber int
	writeCount         int
	written            bytes.Buffer
}

var errStdoutClosed = errors.New("stdout closed")

func (w *failingWriter) Write(line []byte) (int, error) {
	w.writeCount++
	if w.writeCount == w.failingWriteNumber {
		return 0, errStdoutClosed
	}
	return w.written.Write(line)
}

func TestListPublishesStopsWithAnIncompleteSummary(t *testing.T) {
	// Two publishes per transaction at offsets 2, 4, 6, 8, 10.
	ledger := []rangePublish{}
	for transactionNumber := int64(1); transactionNumber <= 5; transactionNumber++ {
		offset := 2 * transactionNumber
		ledger = append(ledger, listedPublish(listedPackageIDHex, offset, uint64(2*transactionNumber-1)), listedPublish(listedPackageIDHex, offset, uint64(2*transactionNumber)))
	}
	cases := []struct {
		name                       string
		streamErrAfterTransactions int
		streamErr                  error
		failingWriteNumber         int
		wantSequences              []uint64
		wantListedThroughOffset    int64
		wantErr                    error
	}{
		{name: "deadline after transaction 3", streamErrAfterTransactions: 3, streamErr: context.DeadlineExceeded, wantSequences: []uint64{1, 2, 3, 4, 5, 6}, wantListedThroughOffset: 6, wantErr: context.DeadlineExceeded},
		{name: "deadline before the first transaction", streamErrAfterTransactions: 0, streamErr: context.DeadlineExceeded, wantSequences: []uint64{}, wantListedThroughOffset: 1, wantErr: context.DeadlineExceeded},
		{name: "deadline after the last transaction", streamErrAfterTransactions: 5, streamErr: context.DeadlineExceeded, wantSequences: []uint64{1, 2, 3, 4, 5, 6, 7, 8, 9, 10}, wantListedThroughOffset: 10, wantErr: context.DeadlineExceeded},
		{name: "write error at transaction 2", failingWriteNumber: 2, wantSequences: []uint64{1, 2}, wantListedThroughOffset: 2, wantErr: errStdoutClosed},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			client := &fakeRangeClient{ledgerEnd: 12, rangePublishes: ledger, streamErrAfterTransactions: tc.streamErrAfterTransactions, streamErr: tc.streamErr}
			output := &failingWriter{failingWriteNumber: tc.failingWriteNumber}

			err := listCantonPublishes(context.Background(), client, listedReadScope(t), 1, mustParseListingEndOffset(t, false, 0), listedPackageIDHex, output)

			require.ErrorIs(t, err, tc.wantErr)
			parsed := parseListingOutput(t, output.written.String())
			assert.Equal(t, tc.wantSequences, sequencesOfRecords(parsed.records), "only whole transactions are written")
			assert.Equal(t, cantonPublishListingSummary{
				ListedThroughOffset: tc.wantListedThroughOffset,
				ListingEndOffset:    12,
				LedgerEnd:           12,
				IsComplete:          false,
				RecordCount:         len(tc.wantSequences),
			}, parsed.summary)
		})
	}
}

func TestListPublishesRerunFromTheListedThroughOffsetHasNoGapAndNoDuplicate(t *testing.T) {
	ledger := []rangePublish{}
	for transactionNumber := int64(1); transactionNumber <= 5; transactionNumber++ {
		offset := 2 * transactionNumber
		ledger = append(ledger, listedPublish(listedPackageIDHex, offset, uint64(2*transactionNumber-1)), listedPublish(listedPackageIDHex, offset, uint64(2*transactionNumber)))
	}
	interruptedClient := &fakeRangeClient{ledgerEnd: 10, rangePublishes: ledger, streamErrAfterTransactions: 2, streamErr: context.DeadlineExceeded}
	var interruptedOutput bytes.Buffer
	interruptedErr := listCantonPublishes(context.Background(), interruptedClient, listedReadScope(t), 0, mustParseListingEndOffset(t, true, 10), listedPackageIDHex, &interruptedOutput)
	require.ErrorIs(t, interruptedErr, context.DeadlineExceeded)
	interrupted := parseListingOutput(t, interruptedOutput.String())
	require.False(t, interrupted.summary.IsComplete)
	require.Equal(t, int64(4), interrupted.summary.ListedThroughOffset)

	rerunClient := &fakeRangeClient{ledgerEnd: 30, rangePublishes: ledger}
	var rerunOutput bytes.Buffer
	rerunErr := listCantonPublishes(context.Background(), rerunClient, listedReadScope(t), interrupted.summary.ListedThroughOffset, mustParseListingEndOffset(t, true, 10), listedPackageIDHex, &rerunOutput)
	require.NoError(t, rerunErr)
	rerun := parseListingOutput(t, rerunOutput.String())

	assert.True(t, rerun.summary.IsComplete)
	assert.Equal(t, int64(10), rerun.summary.ListedThroughOffset)
	assert.Equal(t, int64(30), rerun.summary.LedgerEnd)
	assert.Equal(t, []uint64{1, 2, 3, 4}, sequencesOfRecords(interrupted.records))
	assert.Equal(t, []uint64{5, 6, 7, 8, 9, 10}, sequencesOfRecords(rerun.records))
}

func TestParseCantonListingEndOffset(t *testing.T) {
	cases := []struct {
		name              string
		isToOffsetFlagSet bool
		toOffset          int64
		ledgerEnd         int64
		wantListingEnd    cantonListingEndOffset
		wantEndOffset     int64
		wantParseErr      string
		wantEndErr        string
	}{
		{name: "unset lists to the ledger end", ledgerEnd: 20, wantListingEnd: cantonListingEndAtLedgerEnd{}, wantEndOffset: 20},
		{name: "unset ignores the flag default", toOffset: -1, ledgerEnd: 20, wantListingEnd: cantonListingEndAtLedgerEnd{}, wantEndOffset: 20},
		{name: "zero to offset", isToOffsetFlagSet: true, toOffset: 0, ledgerEnd: 20, wantListingEnd: cantonListingEndAtToOffset{toOffset: 0}, wantEndOffset: 0},
		{name: "to offset below the ledger end", isToOffsetFlagSet: true, toOffset: 7, ledgerEnd: 20, wantListingEnd: cantonListingEndAtToOffset{toOffset: 7}, wantEndOffset: 7},
		{name: "to offset at the ledger end", isToOffsetFlagSet: true, toOffset: 20, ledgerEnd: 20, wantListingEnd: cantonListingEndAtToOffset{toOffset: 20}, wantEndOffset: 20},
		{name: "to offset above the ledger end", isToOffsetFlagSet: true, toOffset: 21, ledgerEnd: 20, wantListingEnd: cantonListingEndAtToOffset{toOffset: 21}, wantEndErr: "after the ledger end"},
		{name: "negative to offset", isToOffsetFlagSet: true, toOffset: -1, wantParseErr: "--toOffset -1 is negative"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			listingEnd, err := parseCantonListingEndOffset(tc.isToOffsetFlagSet, tc.toOffset)
			if tc.wantParseErr != "" {
				require.ErrorContains(t, err, tc.wantParseErr)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.wantListingEnd, listingEnd)

			endOffset, err := listingEnd.resolveAgainstLedgerEnd(tc.ledgerEnd)

			if tc.wantEndErr != "" {
				require.ErrorContains(t, err, tc.wantEndErr)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.wantEndOffset, endOffset)
		})
	}
}

func TestListPublishesRefusesAMissingListingEnd(t *testing.T) {
	client := &fakeRangeClient{ledgerEnd: 20}
	var output bytes.Buffer

	err := listCantonPublishes(context.Background(), client, listedReadScope(t), 0, nil, listedPackageIDHex, &output)

	require.ErrorContains(t, err, "the listing end is not set")
	assert.Zero(t, output.Len())
	assert.Empty(t, client.rangeRequests)
}

func TestParseListPublishesReadScope(t *testing.T) {
	cases := []struct {
		name        string
		readAsParty string
		wantErr     string
	}{
		{name: "guardianGovernance party", readAsParty: listedRegistrar},
		{name: "empty party", readAsParty: "", wantErr: "unsafe dev mode"},
		{name: "truncated party", readAsParty: "guardianGovernance::1220abcd", wantErr: "fingerprint length 8"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			readScope, err := parseListPublishesReadScope(tc.readAsParty)

			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				return
			}
			require.NoError(t, err)
			party, isGuardianGovernance := readScope.GuardianGovernanceParty()
			assert.True(t, isGuardianGovernance)
			assert.Equal(t, tc.readAsParty, party.String())
		})
	}
}

func TestCantonListPublishesOAuthCredentials(t *testing.T) {
	const spliceAudience = "https://canton.network.global"
	fullOAuth := cantonOAuthFlags{tokenURL: "https://idp.example/token", clientID: "cid", clientSecret: "sec"}
	withAudience := func(audience string) cantonOAuthFlags {
		oauthFlags := fullOAuth
		oauthFlags.audience = audience
		return oauthFlags
	}
	testCases := []struct {
		name                 string
		oauthFlags           cantonOAuthFlags
		unsafePlaintext      bool
		expectedOAuth        bool
		expectedAudience     string
		expectedErrorMessage string
	}{
		{name: "no OAuth"},
		{name: "no OAuth over plaintext", unsafePlaintext: true},
		{name: "full OAuth", oauthFlags: fullOAuth, expectedOAuth: true},
		{name: "full OAuth with audience", oauthFlags: withAudience(spliceAudience), expectedOAuth: true, expectedAudience: spliceAudience},
		{name: "audience without OAuth", oauthFlags: cantonOAuthFlags{audience: spliceAudience}, expectedErrorMessage: "--cantonAuthAudience requires"},
		{name: "whitespace-only audience", oauthFlags: withAudience(" "), expectedErrorMessage: "whitespace"},
		{name: "audience with a control character", oauthFlags: withAudience("https://canton.network\x00.global"), expectedErrorMessage: "control character"},
		{name: "token URL without secret", oauthFlags: cantonOAuthFlags{tokenURL: fullOAuth.tokenURL, clientID: fullOAuth.clientID}, expectedErrorMessage: "must all be set together"},
		{name: "lone client secret", oauthFlags: cantonOAuthFlags{clientSecret: fullOAuth.clientSecret}, expectedErrorMessage: "must all be set together"},
		{name: "full OAuth over plaintext", oauthFlags: fullOAuth, unsafePlaintext: true, expectedErrorMessage: "OAuth requires TLS"},
		{name: "http token URL", oauthFlags: cantonOAuthFlags{tokenURL: "http://idp.example/token", clientID: fullOAuth.clientID, clientSecret: fullOAuth.clientSecret}, expectedErrorMessage: "--cantonAuthTokenURL: OAuth token URL"},
		{name: "token URL with user information", oauthFlags: cantonOAuthFlags{tokenURL: "https://cid:sec@idp.example/token", clientID: fullOAuth.clientID, clientSecret: fullOAuth.clientSecret}, expectedErrorMessage: "user information"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			oauthClientCredentials, err := parseCantonOAuthClientCredentials(testCase.oauthFlags, testCase.unsafePlaintext)
			if testCase.expectedErrorMessage != "" {
				require.ErrorContains(t, err, testCase.expectedErrorMessage)
				require.Nil(t, oauthClientCredentials)
				return
			}
			require.NoError(t, err)
			if !testCase.expectedOAuth {
				require.Nil(t, oauthClientCredentials)
				return
			}
			expectedAudience, err := cantonclient.ParseOAuthAudience(testCase.expectedAudience)
			require.NoError(t, err)
			expectedTokenURL, err := cantonclient.ParseOAuthTokenURL(fullOAuth.tokenURL)
			require.NoError(t, err)
			require.Equal(t, &cantonclient.OAuthClientCredentials{
				TokenURL:     expectedTokenURL,
				ClientID:     fullOAuth.clientID,
				ClientSecret: fullOAuth.clientSecret,
				Audience:     expectedAudience,
			}, oauthClientCredentials)
		})
	}
}

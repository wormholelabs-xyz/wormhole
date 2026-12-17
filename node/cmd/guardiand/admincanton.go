package guardiand

import (
	"bytes"
	"context"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"time"

	"github.com/spf13/cobra"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/credentials/insecure"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/watchers/canton"
)

// cantonListPublishesTimeout bounds one canton-list-publishes run.
const cantonListPublishesTimeout = 10 * time.Minute

var (
	cantonListPublishesRPC                *string
	cantonListPublishesReadAsParty        *string
	cantonListPublishesFromOffset         *int64
	cantonListPublishesToOffset           *int64
	cantonListPublishesExecutingPackageID *string
	cantonListPublishesAuthTokenURL       *string
	cantonListPublishesAuthClientID       *string
	cantonListPublishesAuthAudience       *string
	cantonListPublishesPlaintext          *bool
)

// AdminClientCantonListPublishesCmd lists the PublishMessage exercises of one
// core package id in (fromOffset, toOffset or ledger end] for old-core message recovery
// (canton/README.md section 7.5).
var AdminClientCantonListPublishesCmd = &cobra.Command{
	Use:   "canton-list-publishes",
	Short: "List PublishMessage exercises of one wormhole-core-bridge package id after an offset, as JSON lines",
	RunE:  runCantonListPublishes,
	Args:  cobra.NoArgs,
}

func init() {
	flags := AdminClientCantonListPublishesCmd.Flags()
	cantonListPublishesRPC = flags.String("cantonRPC", "", "Canton Ledger API v2 gRPC endpoint (host:port)")
	cantonListPublishesReadAsParty = flags.String("cantonReadAsParty", "", "guardianGovernance party id to read as (<hint>::1220<64 lowercase hex>)")
	cantonListPublishesFromOffset = flags.Int64("fromOffset", -1, "Exclusive participant offset to start after (the offset recorded at step 1 of the upgrade)")
	cantonListPublishesToOffset = flags.Int64("toOffset", 0, "Optional inclusive participant offset to end at, at most the ledger end (default: the ledger end at the start)")
	cantonListPublishesExecutingPackageID = flags.String("executingPackageID", "", "wormhole-core-bridge package id (64 lowercase hex) whose publishes to list")
	cantonListPublishesAuthTokenURL = flags.String("cantonAuthTokenURL", "", "OAuth2 token endpoint (https only); the client secret is read from GUARDIAND_CANTONAUTHCLIENTSECRET")
	cantonListPublishesAuthClientID = flags.String("cantonAuthClientID", "", "OAuth2 client id")
	cantonListPublishesAuthAudience = flags.String("cantonAuthAudience", "", "Optional OAuth2 audience: the Ledger API target audience of the participant")
	cantonListPublishesPlaintext = flags.Bool("unsafePlaintext", false, "Dial without TLS (local sandbox only)")
	for _, requiredFlag := range []string{"cantonRPC", "cantonReadAsParty", "fromOffset", "executingPackageID"} {
		if err := AdminClientCantonListPublishesCmd.MarkFlagRequired(requiredFlag); err != nil {
			panic(err)
		}
	}
	AdminCmd.AddCommand(AdminClientCantonListPublishesCmd)
}

// cantonPublishRecord is one output line: what an operator needs to find the VAA and request reobservation.
type cantonPublishRecord struct {
	ParticipantOffset int64  `json:"participantOffset"`
	UpdateID          string `json:"updateId"`
	RecordTime        string `json:"recordTime"`
	EmitterChain      uint16 `json:"emitterChain"`
	EmitterAddress    string `json:"emitterAddress"`
	Sequence          uint64 `json:"sequence"`
	TxID              string `json:"txId"`
}

// cantonPublishListingSummary is the last output line of a run.
// On an incomplete run, ListedThroughOffset is the offset of the last whole transaction written: the next --fromOffset.
type cantonPublishListingSummary struct {
	ListedThroughOffset          int64 `json:"listedThroughOffset"`
	ListingEndOffset             int64 `json:"listingEndOffset"`
	LedgerEnd                    int64 `json:"ledgerEnd"`
	IsComplete                   bool  `json:"isComplete"`
	RecordCount                  int   `json:"recordCount"`
	SkippedForeignRegistrarCount int   `json:"skippedForeignRegistrarCount"`
}

type cantonPublishListingSummaryLine struct {
	Summary cantonPublishListingSummary `json:"summary"`
}

// cantonListingEndOffset is the inclusive end of a listing.
type cantonListingEndOffset interface {
	// resolveAgainstLedgerEnd returns the inclusive end offset, at most ledgerEnd.
	resolveAgainstLedgerEnd(ledgerEnd int64) (int64, error)
}

// cantonListingEndAtLedgerEnd lists to the ledger end read at the start.
type cantonListingEndAtLedgerEnd struct{}

// cantonListingEndAtToOffset lists to the --toOffset value.
type cantonListingEndAtToOffset struct {
	toOffset int64
}

var (
	_ cantonListingEndOffset = cantonListingEndAtLedgerEnd{}
	_ cantonListingEndOffset = cantonListingEndAtToOffset{}
)

func parseCantonListingEndOffset(isToOffsetFlagSet bool, toOffset int64) (cantonListingEndOffset, error) {
	if !isToOffsetFlagSet {
		return cantonListingEndAtLedgerEnd{}, nil
	}
	if toOffset < 0 {
		return nil, fmt.Errorf("--toOffset %d is negative", toOffset)
	}
	return cantonListingEndAtToOffset{toOffset: toOffset}, nil
}

func (cantonListingEndAtLedgerEnd) resolveAgainstLedgerEnd(ledgerEnd int64) (int64, error) {
	return ledgerEnd, nil
}

func (listingEnd cantonListingEndAtToOffset) resolveAgainstLedgerEnd(ledgerEnd int64) (int64, error) {
	if listingEnd.toOffset > ledgerEnd {
		return 0, fmt.Errorf("--toOffset %d is after the ledger end %d", listingEnd.toOffset, ledgerEnd)
	}
	return listingEnd.toOffset, nil
}

// parseListPublishesReadScope requires a guardianGovernance party.
func parseListPublishesReadScope(readAsParty string) (cantonclient.ReadScope, error) {
	return cantonclient.ParseReadScope(readAsParty, false)
}

// listCantonPublishes streams (fromOffset, listing end] with the watcher's message filter pinned to
// executingPackageIDHex only. It writes the record lines of each transaction in one Write, then one summary line.
// The summary is written once the read starts; a failed read writes an incomplete summary.
// SECURITY: canton.CheckRegistrarIsReadAsParty is the watcher's registrar check; a skipped record has no reobservation.
func listCantonPublishes(ctx context.Context, client cantonclient.CantonPublishRangeReader, readScope cantonclient.ReadScope, fromOffset int64, listingEnd cantonListingEndOffset, executingPackageIDHex string, output io.Writer) error {
	if err := readScope.CheckWasConstructed(); err != nil {
		return err
	}
	if listingEnd == nil {
		return errors.New("the listing end is not set")
	}
	if fromOffset < 0 {
		return fmt.Errorf("--fromOffset %d is negative", fromOffset)
	}
	executingPackageIDs, err := cantonclient.ParseAcceptedPackageIDs(cantonclient.CurrentPackageConfig{PackageIDHex: executingPackageIDHex}, cantonclient.RetiringPackageConfig{}, time.Now())
	if err != nil {
		return err
	}
	ledgerEnd, err := client.GetLedgerEnd(ctx)
	if err != nil {
		return err
	}
	listingEndOffset, err := listingEnd.resolveAgainstLedgerEnd(ledgerEnd)
	if err != nil {
		return err
	}
	if fromOffset > listingEndOffset {
		return fmt.Errorf("--fromOffset %d is after the listing end %d", fromOffset, listingEndOffset)
	}
	summary := cantonPublishListingSummary{
		ListedThroughOffset: fromOffset,
		ListingEndOffset:    listingEndOffset,
		LedgerEnd:           ledgerEnd,
	}
	readErr := client.VisitPublishesInRange(ctx, fromOffset, listingEndOffset, canton.PublishMessageTemplateID(executingPackageIDs), canton.PublishMessageChoice, func(transaction cantonclient.CantonTransaction) error {
		return writeTransactionPublishRecords(transaction, readScope, listingEndOffset, &summary, output)
	})
	if readErr == nil {
		summary.ListedThroughOffset = listingEndOffset
		summary.IsComplete = true
	}
	if err := json.NewEncoder(output).Encode(cantonPublishListingSummaryLine{Summary: summary}); err != nil {
		return errors.Join(readErr, fmt.Errorf("write summary: %w", err))
	}
	return readErr
}

// writeTransactionPublishRecords writes the record lines of one transaction in one Write, then advances summary.
func writeTransactionPublishRecords(transaction cantonclient.CantonTransaction, readScope cantonclient.ReadScope, listingEndOffset int64, summary *cantonPublishListingSummary, output io.Writer) error {
	if transaction.ParticipantOffset <= summary.ListedThroughOffset {
		return fmt.Errorf("transaction offset %d is not after the listed offset %d", transaction.ParticipantOffset, summary.ListedThroughOffset)
	}
	if transaction.ParticipantOffset > listingEndOffset {
		return fmt.Errorf("transaction offset %d is after the listing end %d", transaction.ParticipantOffset, listingEndOffset)
	}
	var transactionLines bytes.Buffer
	encoder := json.NewEncoder(&transactionLines)
	events := transaction.MessageEvents()
	recordCount := 0
	skippedForeignRegistrarCount := 0
	for _, event := range events {
		if canton.CheckRegistrarIsReadAsParty(event.Message.Registrar, readScope) != nil {
			skippedForeignRegistrarCount++
			continue
		}
		emitterAddress := canton.DeriveEmitterAddress(event.Message.Registrar, event.Message.Owner, event.Message.EmitterID)
		if err := encoder.Encode(cantonPublishRecord{
			ParticipantOffset: event.ParticipantOffset,
			UpdateID:          event.UpdateID.String(),
			RecordTime:        event.RecordTime.UTC().Format(time.RFC3339Nano),
			EmitterChain:      uint16(vaa.ChainIDCanton),
			EmitterAddress:    hex.EncodeToString(emitterAddress[:]),
			Sequence:          event.Message.Sequence,
			TxID:              hex.EncodeToString(event.UpdateID.TxID()),
		}); err != nil {
			return err
		}
		recordCount++
	}
	if recordCount+skippedForeignRegistrarCount != len(events) {
		panic("canton-list-publishes: listed and skipped records do not add up to the read publishes")
	}
	if transactionLines.Len() > 0 {
		if _, err := output.Write(transactionLines.Bytes()); err != nil {
			return fmt.Errorf("write records: %w", err)
		}
	}
	summary.ListedThroughOffset = transaction.ParticipantOffset
	summary.RecordCount += recordCount
	summary.SkippedForeignRegistrarCount += skippedForeignRegistrarCount
	return nil
}

// cantonOAuthFlags are the raw OAuth inputs of canton-list-publishes and canton-disclosure-service.
type cantonOAuthFlags struct {
	tokenURL     string
	clientID     string
	clientSecret string
	audience     string
}

// parseCantonOAuthClientCredentials returns nil when every OAuth input is empty.
func parseCantonOAuthClientCredentials(oauthFlags cantonOAuthFlags, unsafePlaintext bool) (*cantonclient.OAuthClientCredentials, error) {
	audience, err := cantonclient.ParseOAuthAudience(oauthFlags.audience)
	if err != nil {
		return nil, fmt.Errorf("--cantonAuthAudience: %w", err)
	}
	oauthEnabled := oauthFlags.tokenURL != "" || oauthFlags.clientID != "" || oauthFlags.clientSecret != ""
	if !oauthEnabled {
		if audience.IsSet() {
			return nil, fmt.Errorf("--cantonAuthAudience requires --cantonAuthTokenURL, --cantonAuthClientID, and GUARDIAND_CANTONAUTHCLIENTSECRET")
		}
		return nil, nil
	}
	if oauthFlags.tokenURL == "" || oauthFlags.clientID == "" || oauthFlags.clientSecret == "" {
		return nil, fmt.Errorf("--cantonAuthTokenURL, --cantonAuthClientID, and GUARDIAND_CANTONAUTHCLIENTSECRET must all be set together")
	}
	if unsafePlaintext {
		return nil, fmt.Errorf("OAuth requires TLS; remove --unsafePlaintext")
	}
	tokenURL, err := cantonclient.ParseOAuthTokenURL(oauthFlags.tokenURL)
	if err != nil {
		return nil, fmt.Errorf("--cantonAuthTokenURL: %w", err)
	}
	return &cantonclient.OAuthClientCredentials{
		TokenURL:     tokenURL,
		ClientID:     oauthFlags.clientID,
		ClientSecret: oauthFlags.clientSecret,
		Audience:     audience,
	}, nil
}

func runCantonListPublishes(cmd *cobra.Command, _ []string) error {
	readScope, err := parseListPublishesReadScope(*cantonListPublishesReadAsParty)
	if err != nil {
		return fmt.Errorf("--cantonReadAsParty: %w", err)
	}
	listingEnd, err := parseCantonListingEndOffset(cmd.Flags().Changed("toOffset"), *cantonListPublishesToOffset)
	if err != nil {
		return err
	}
	ctx, cancel := context.WithTimeout(cmd.Context(), cantonListPublishesTimeout)
	defer cancel()

	var transportCreds credentials.TransportCredentials
	if *cantonListPublishesPlaintext {
		transportCreds = insecure.NewCredentials()
	}
	oauthClientCredentials, err := parseCantonOAuthClientCredentials(cantonOAuthFlags{
		tokenURL:     *cantonListPublishesAuthTokenURL,
		clientID:     *cantonListPublishesAuthClientID,
		clientSecret: os.Getenv("GUARDIAND_CANTONAUTHCLIENTSECRET"),
		audience:     *cantonListPublishesAuthAudience,
	}, *cantonListPublishesPlaintext)
	if err != nil {
		return err
	}
	var dialOpts []grpc.DialOption
	if oauthClientCredentials != nil {
		dialOpts = append(dialOpts, cantonclient.NewOAuthDialOption(ctx, *oauthClientCredentials))
	}
	client, err := cantonclient.NewCantonPublishRangeReader(*cantonListPublishesRPC, readScope, zap.NewNop(), transportCreds, dialOpts...)
	if err != nil {
		return err
	}
	defer client.Close()

	return listCantonPublishes(ctx, client, readScope, *cantonListPublishesFromOffset, listingEnd, *cantonListPublishesExecutingPackageID, cmd.OutOrStdout())
}

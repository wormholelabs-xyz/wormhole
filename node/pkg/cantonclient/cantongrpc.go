package cantonclient

import (
	"context"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"math"
	"time"

	"go.uber.org/zap"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials"
	"google.golang.org/protobuf/types/known/timestamppb"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

type grpcClient struct {
	conn      *grpc.ClientConn
	state     apiv2.StateServiceClient
	update    apiv2.UpdateServiceClient
	packages  apiv2.PackageServiceClient
	version   apiv2.VersionServiceClient
	readScope ReadScope
	logger    *zap.Logger
}

// maxLedgerUpdateBytes bounds one received Ledger API message; a larger update stops the watcher at its offset.
const maxLedgerUpdateBytes = 64 << 20

// NewCantonGrpcClient dials the Ledger API at rpc; readScope selects the party filter of the update stream.
// transportCreds nil selects TLS; pass insecure credentials only for a plaintext dev-mode participant.
// SECURITY: transport is explicit because dial options cannot be inspected; inferring it from opts could dial without TLS.
func NewCantonGrpcClient(rpc string, readScope ReadScope, logger *zap.Logger, transportCreds credentials.TransportCredentials, opts ...grpc.DialOption) (CantonClient, error) {
	return newGrpcClient(rpc, readScope, logger, transportCreds, opts...)
}

// NewCantonPublishRangeReader dials the Ledger API like NewCantonGrpcClient.
func NewCantonPublishRangeReader(rpc string, readScope ReadScope, logger *zap.Logger, transportCreds credentials.TransportCredentials, opts ...grpc.DialOption) (CantonPublishRangeReader, error) {
	return newGrpcClient(rpc, readScope, logger, transportCreds, opts...)
}

var (
	_ CantonClient             = (*grpcClient)(nil)
	_ CantonPublishRangeReader = (*grpcClient)(nil)
)

func newGrpcClient(rpc string, readScope ReadScope, logger *zap.Logger, transportCreds credentials.TransportCredentials, opts ...grpc.DialOption) (*grpcClient, error) {
	if err := readScope.CheckWasConstructed(); err != nil {
		return nil, err
	}
	conn, err := dialLedgerAPI(rpc, transportCreds, opts...)
	if err != nil {
		return nil, err
	}
	return &grpcClient{
		conn:      conn,
		state:     apiv2.NewStateServiceClient(conn),
		update:    apiv2.NewUpdateServiceClient(conn),
		packages:  apiv2.NewPackageServiceClient(conn),
		version:   apiv2.NewVersionServiceClient(conn),
		readScope: readScope,
		logger:    logger,
	}, nil
}

// dialLedgerAPI dials rpc with TLS when transportCreds is nil.
func dialLedgerAPI(rpc string, transportCreds credentials.TransportCredentials, opts ...grpc.DialOption) (*grpc.ClientConn, error) {
	if transportCreds == nil {
		transportCreds = credentials.NewTLS(nil)
	}
	opts = append(opts,
		grpc.WithTransportCredentials(transportCreds),
		grpc.WithDefaultCallOptions(grpc.MaxCallRecvMsgSize(maxLedgerUpdateBytes)),
	)
	conn, err := grpc.NewClient(rpc, opts...)
	if err != nil {
		return nil, fmt.Errorf("cantonclient: failed to dial %s: %w", rpc, err)
	}
	return conn, nil
}

func (client *grpcClient) Close() error {
	return client.conn.Close()
}

// unaryRPCTimeout bounds the non-streaming calls; GetUpdates streams are cancelled through the context.
const unaryRPCTimeout = 30 * time.Second

func (client *grpcClient) GetLedgerEnd(ctx context.Context) (int64, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := client.state.GetLedgerEnd(ctx, &apiv2.GetLedgerEndRequest{})
	if err != nil {
		return 0, fmt.Errorf("GetLedgerEnd: %w", err)
	}
	return response.GetOffset(), nil
}

// GetParticipantPrunedUpToInclusive returns the participant's pruned-up-to offset (StateService.GetLatestPrunedOffsets);
// 0 when nothing is pruned.
func (client *grpcClient) GetParticipantPrunedUpToInclusive(ctx context.Context) (int64, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := client.state.GetLatestPrunedOffsets(ctx, &apiv2.GetLatestPrunedOffsetsRequest{})
	if err != nil {
		return 0, fmt.Errorf("GetLatestPrunedOffsets: %w", err)
	}
	prunedUpToInclusive := response.GetParticipantPrunedUpToInclusive()
	if prunedUpToInclusive < 0 {
		return 0, fmt.Errorf("GetLatestPrunedOffsets: negative participant pruned offset %d", prunedUpToInclusive)
	}
	return prunedUpToInclusive, nil
}

// maxScannedVettedPackagesEntries bounds the (participant, synchronizer) entries of one ListVettedPackageMetadata call.
// The server filters after it selects a page, so a page can be empty and still carry a next-page token.
// No participant filter: it needs GetParticipantId, which requires ParticipantAdmin.
const maxScannedVettedPackagesEntries = 1 << 16

// maxVettedPackagesPageSizeUpperBound caps the accepted server page size.
const maxVettedPackagesPageSizeUpperBound = 1 << 20

// maxVettedPackagePagesForPageSize is the page cap of one call: every scanned entry plus one final page.
func maxVettedPackagePagesForPageSize(pageSize int) int {
	if pageSize <= 0 {
		panic(fmt.Sprintf("maxVettedPackagePagesForPageSize: page size %d", pageSize))
	}
	return (maxScannedVettedPackagesEntries+pageSize-1)/pageSize + 1
}

// serverMaxVettedPackagesPageSize reads PackageFeature.max_vetted_packages_page_size.
func (client *grpcClient) serverMaxVettedPackagesPageSize(ctx context.Context) (int, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := client.version.GetLedgerApiVersion(ctx, &apiv2.GetLedgerApiVersionRequest{})
	if err != nil {
		return 0, fmt.Errorf("GetLedgerApiVersion: %w", err)
	}
	pageSize := response.GetFeatures().GetPackageFeature().GetMaxVettedPackagesPageSize()
	if pageSize <= 0 {
		return 0, fmt.Errorf("GetLedgerApiVersion: ListVettedPackages maximum page size %d, expected a positive value", pageSize)
	}
	if pageSize > maxVettedPackagesPageSizeUpperBound {
		return 0, fmt.Errorf("GetLedgerApiVersion: ListVettedPackages maximum page size %d, expected at most %d", pageSize, maxVettedPackagesPageSizeUpperBound)
	}
	return int(pageSize), nil
}

func (client *grpcClient) ListVettedPackageMetadata(ctx context.Context, packageIDs []PackageID) ([]VettedPackageMetadata, error) {
	// An empty filter matches every package.
	if len(packageIDs) == 0 {
		return nil, fmt.Errorf("ListVettedPackages: at least one package id is required")
	}
	packageIDHexes := make([]string, 0, len(packageIDs))
	for _, packageID := range packageIDs {
		if packageID.isZero() {
			return nil, fmt.Errorf("ListVettedPackages: empty package id")
		}
		packageIDHexes = append(packageIDHexes, packageID.hexID)
	}
	pageSize, err := client.serverMaxVettedPackagesPageSize(ctx)
	if err != nil {
		return nil, err
	}
	maxPages := maxVettedPackagePagesForPageSize(pageSize)
	var entries []VettedPackageMetadata
	pageToken := ""
	for pageIndex := 0; pageIndex < maxPages; pageIndex++ {
		response, err := client.listVettedPackagesPage(ctx, packageIDHexes, pageToken, pageSize)
		if err != nil {
			return nil, err
		}
		for _, vettedPackages := range response.GetVettedPackages() {
			for _, vettedPackage := range vettedPackages.GetPackages() {
				entries = append(entries, VettedPackageMetadata{
					PackageID:      vettedPackage.GetPackageId(),
					PackageName:    vettedPackage.GetPackageName(),
					PackageVersion: vettedPackage.GetPackageVersion(),
				})
			}
		}
		pageToken = response.GetNextPageToken()
		if pageToken == "" {
			return entries, nil
		}
	}
	return nil, fmt.Errorf("ListVettedPackages: more than %d pages of %d entries (%d packages read); the reply lists every participant and synchronizer that vets the requested ids", maxPages, pageSize, len(entries))
}

func (client *grpcClient) listVettedPackagesPage(ctx context.Context, packageIDHexes []string, pageToken string, pageSize int) (*apiv2.ListVettedPackagesResponse, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := client.packages.ListVettedPackages(ctx, &apiv2.ListVettedPackagesRequest{
		PackageMetadataFilter: &apiv2.PackageMetadataFilter{PackageIds: packageIDHexes},
		PageToken:             pageToken,
		PageSize:              uint32(pageSize), //nolint:gosec // serverMaxVettedPackagesPageSize bounds it to (0, 1<<20]
	})
	if err != nil {
		return nil, fmt.Errorf("ListVettedPackages: %w", err)
	}
	return response, nil
}

// updateFormat selects LEDGER_EFFECTS transactions with a wildcard template filter; messagesFromTx narrows them.
// SECURITY: LEDGER_EFFECTS also carries the CreatedEvent of a contract the same transaction archives;
// readPartySignsExercisedEmitter relies on it. GetUpdates and GetUpdateById share this format.
func (client *grpcClient) updateFormat() *apiv2.UpdateFormat {
	wildcard := &apiv2.Filters{
		Cumulative: []*apiv2.CumulativeFilter{{
			IdentifierFilter: &apiv2.CumulativeFilter_WildcardFilter{
				WildcardFilter: &apiv2.WildcardFilter{},
			},
		}},
	}
	eventFormat := &apiv2.EventFormat{Verbose: true}
	if party, isGuardianGovernance := client.readScope.GuardianGovernanceParty(); isGuardianGovernance {
		eventFormat.FiltersByParty = map[string]*apiv2.Filters{party.String(): wildcard}
	} else if client.readScope.IsAnyPartyUnsafeDevMode() {
		eventFormat.FiltersForAnyParty = wildcard
	} else {
		panic("cantonclient: update format with a read scope that was not constructed")
	}
	return &apiv2.UpdateFormat{
		IncludeTransactions: &apiv2.TransactionFormat{
			TransactionShape: apiv2.TransactionShape_TRANSACTION_SHAPE_LEDGER_EFFECTS,
			EventFormat:      eventFormat,
		},
	}
}

func (client *grpcClient) SubscribeUpdates(ctx context.Context, beginExclusive int64, template TemplateID, choiceName string, positionSink chan<- UpdateStreamPosition) (*Subscription, error) {
	if beginExclusive < 0 {
		return nil, fmt.Errorf("GetUpdates: negative begin offset %d", beginExclusive)
	}
	streamCtx, cancel := context.WithCancel(ctx)
	stream, err := client.update.GetUpdates(streamCtx, &apiv2.GetUpdatesRequest{
		BeginExclusive: beginExclusive,
		UpdateFormat:   client.updateFormat(),
	})
	if err != nil {
		cancel()
		return nil, fmt.Errorf("GetUpdates: %w", err)
	}

	subscription := NewSubscription(cancel)
	go func() {
		defer subscription.Close()
		previousOffset := beginExclusive
		for {
			response, err := stream.Recv()
			if err != nil {
				if streamCtx.Err() != nil {
					return
				}
				// A clean io.EOF is terminal too: the supervisor restarts the subscription.
				subscription.Fail(fmt.Errorf("GetUpdates stream ended: %w", err))
				return
			}
			position, isStreamPosition, err := client.streamPositionFromUpdate(response, template, choiceName)
			if err != nil {
				subscription.Fail(err)
				return
			}
			if !isStreamPosition {
				continue
			}
			isFresh, err := checkStreamOffsetFollows(previousOffset, position)
			if err != nil {
				subscription.Fail(err)
				return
			}
			if !isFresh {
				continue
			}
			previousOffset = position.StreamOffset()
			select {
			case <-streamCtx.Done():
				return
			case positionSink <- position: //nolint:channelcheck // A slow consumer blocks the stream; a dropped position would skip a transaction.
			}
		}
	}()
	return subscription, nil
}

// streamPositionFromUpdate maps a transaction or an offset checkpoint to a position; other updates are not stream
// positions. It parses the update id only of a transaction with a Wormhole message.
func (client *grpcClient) streamPositionFromUpdate(response *apiv2.GetUpdatesResponse, template TemplateID, choiceName string) (position UpdateStreamPosition, isStreamPosition bool, err error) {
	if checkpoint := response.GetOffsetCheckpoint(); checkpoint != nil {
		return OffsetCheckpoint{ParticipantOffset: checkpoint.GetOffset()}, true, nil
	}
	transaction := response.GetTransaction()
	if transaction == nil {
		return nil, false, nil
	}
	messages := messagesFromTx(transaction, template, choiceName, client.readScope, client.logger)
	if len(messages) == 0 {
		return TransactionWithoutMessages{ParticipantOffset: transaction.GetOffset()}, true, nil
	}
	updateID, err := ParseUpdateID(transaction.GetUpdateId())
	if err != nil {
		return nil, false, fmt.Errorf("GetUpdates: transaction at offset %d: %w", transaction.GetOffset(), err)
	}
	return CantonTransaction{
		ParticipantOffset: transaction.GetOffset(),
		UpdateID:          updateID,
		EffectiveAt:       protoTime(transaction.GetEffectiveAt()),
		RecordTime:        protoTime(transaction.GetRecordTime()),
		Messages:          messages,
	}, true, nil
}

// checkStreamOffsetFollows requires a positive offset. A transaction must be above previousOffset. A checkpoint at or
// below previousOffset is stale: isFresh is false and the stream skips it.
func checkStreamOffsetFollows(previousOffset int64, position UpdateStreamPosition) (isFresh bool, err error) {
	offset := position.StreamOffset()
	if offset <= 0 {
		return false, fmt.Errorf("GetUpdates: stream offset %d is not positive", offset)
	}
	switch position.(type) {
	case OffsetCheckpoint:
		return offset > previousOffset, nil
	case TransactionWithoutMessages, CantonTransaction:
	default:
		panic(fmt.Sprintf("cantonclient: offset check of stream position %T", position))
	}
	if offset < previousOffset {
		return false, fmt.Errorf("GetUpdates: stream offset %d precedes the previous offset %d", offset, previousOffset)
	}
	if offset == previousOffset {
		return false, fmt.Errorf("GetUpdates: transaction repeats the previous offset %d", previousOffset)
	}
	return true, nil
}

// VisitPublishesInRange holds one received update at a time, at most maxLedgerUpdateBytes.
func (client *grpcClient) VisitPublishesInRange(ctx context.Context, beginExclusive int64, endInclusive int64, template TemplateID, choiceName string, visitTransaction func(CantonTransaction) error) error {
	if beginExclusive < 0 {
		return fmt.Errorf("GetUpdates: negative begin offset %d", beginExclusive)
	}
	if beginExclusive > endInclusive {
		return fmt.Errorf("GetUpdates: begin offset %d is after end offset %d", beginExclusive, endInclusive)
	}
	if beginExclusive == endInclusive {
		return nil
	}
	streamCtx, cancel := context.WithCancel(ctx)
	defer cancel()
	stream, err := client.update.GetUpdates(streamCtx, &apiv2.GetUpdatesRequest{
		BeginExclusive: beginExclusive,
		EndInclusive:   &endInclusive,
		UpdateFormat:   client.updateFormat(),
	})
	if err != nil {
		return fmt.Errorf("GetUpdates: %w", err)
	}
	// The participant ends the stream after endInclusive.
	for {
		response, err := stream.Recv()
		if errors.Is(err, io.EOF) {
			return nil
		}
		if err != nil {
			return fmt.Errorf("GetUpdates(%d, %d]: %w", beginExclusive, endInclusive, err)
		}
		transaction := response.GetTransaction()
		if transaction == nil {
			continue
		}
		if transaction.GetOffset() <= beginExclusive || transaction.GetOffset() > endInclusive {
			return fmt.Errorf("GetUpdates(%d, %d]: transaction at offset %d is beyond the requested range", beginExclusive, endInclusive, transaction.GetOffset())
		}
		position, _, err := client.streamPositionFromUpdate(response, template, choiceName)
		if err != nil {
			return err
		}
		switch typedPosition := position.(type) {
		case TransactionWithoutMessages:
			continue
		case CantonTransaction:
			if typedPosition.ParticipantOffset != transaction.GetOffset() {
				panic("VisitPublishesInRange: position offset differs from the transaction offset")
			}
			if err := visitTransaction(typedPosition); err != nil {
				return fmt.Errorf("GetUpdates(%d, %d]: visit of offset %d: %w", beginExclusive, endInclusive, typedPosition.ParticipantOffset, err)
			}
		default:
			panic(fmt.Sprintf("VisitPublishesInRange: transaction mapped to stream position %T", position))
		}
	}
}

func (client *grpcClient) GetTransactionByUpdateID(ctx context.Context, updateID UpdateID, template TemplateID, choiceName string) (CantonTransaction, error) {
	ctx, cancel := context.WithTimeout(ctx, unaryRPCTimeout)
	defer cancel()
	response, err := client.update.GetUpdateById(ctx, &apiv2.GetUpdateByIdRequest{
		UpdateId:     updateID.String(),
		UpdateFormat: client.updateFormat(),
	})
	if err != nil {
		return CantonTransaction{}, fmt.Errorf("GetUpdateById(%s): %w", updateID, err)
	}
	transaction := response.GetTransaction()
	if transaction == nil {
		return CantonTransaction{}, fmt.Errorf("GetUpdateById(%s): not a transaction", updateID)
	}
	returnedUpdateID, err := ParseUpdateID(transaction.GetUpdateId())
	if err != nil {
		return CantonTransaction{}, fmt.Errorf("GetUpdateById(%s): %w", updateID, err)
	}
	if returnedUpdateID != updateID {
		return CantonTransaction{}, fmt.Errorf("GetUpdateById(%s): participant returned update %s", updateID, returnedUpdateID)
	}
	return CantonTransaction{
		ParticipantOffset: transaction.GetOffset(),
		UpdateID:          returnedUpdateID,
		EffectiveAt:       protoTime(transaction.GetEffectiveAt()),
		RecordTime:        protoTime(transaction.GetRecordTime()),
		Messages:          messagesFromTx(transaction, template, choiceName, client.readScope, client.logger),
	}, nil
}

// messagesFromTx returns each ExercisedEvent of choiceName on template that the accepted package ids admit at the
// record time, that readPartySignsExercisedEmitter accepts, and whose exercise_result decodes to a WormholeMessage.
func messagesFromTx(transaction *apiv2.Transaction, template TemplateID, choiceName string, readScope ReadScope, logger *zap.Logger) []CantonMessage {
	createdEvents := createdEventsByContractID(transaction)
	var messages []CantonMessage
	for _, event := range transaction.GetEvents() {
		exercisedEvent := event.GetExercised()
		if exercisedEvent == nil {
			continue
		}
		if exercisedEvent.GetChoice() != choiceName {
			continue
		}
		if !templateNameMatches(exercisedEvent.GetTemplateId(), template) {
			continue
		}
		executingPackageID := exercisedEvent.GetTemplateId().GetPackageId()
		verdict := template.AcceptedPackageIDs.VerdictForPublish(executingPackageID, protoTime(transaction.GetRecordTime()))
		switch verdict {
		case PublishPackageVerdictAcceptedCurrent, PublishPackageVerdictAcceptedRetiring:
		case PublishPackageVerdictRejectedRetiringAfterDeadline:
			recordRetiringPackagePublishAfterDeadline(transaction.GetUpdateId(), executingPackageID, protoTime(transaction.GetRecordTime()), logger)
			continue
		case PublishPackageVerdictRejectedMissingRecordTime:
			recordPublishWithoutRecordTime(transaction.GetUpdateId(), executingPackageID, logger)
			continue
		case PublishPackageVerdictRejectedUnpinned:
			recordUnpinnedPublish(transaction.GetUpdateId(), executingPackageID, template.AcceptedPackageIDs, logger)
			continue
		default:
			recordUnpinnedPublish(transaction.GetUpdateId(), executingPackageID, template.AcceptedPackageIDs, logger)
			continue
		}
		// SECURITY: guardianGovernance signs every real Emitter; an unsigned Emitter belongs to another registry.
		if !readPartySignsExercisedEmitter(exercisedEvent, createdEvents, template, protoTime(transaction.GetRecordTime()), readScope) {
			recordPublishWithoutReadPartyStakeholder(transaction.GetUpdateId(), logger)
			continue
		}
		message, err := decodeWormholeMessage(exercisedEvent.GetExerciseResult(), executingPackageID)
		if err != nil {
			if logger != nil {
				logger.Error("canton: failed to decode WormholeMessage",
					zap.String("updateId", transaction.GetUpdateId()), zap.Error(err))
			}
			continue
		}
		acceptedPackageRole, isAccepted := verdict.AcceptedRole()
		if !isAccepted {
			panic("canton: rejected publish verdict reached decoding")
		}
		message.AcceptedPackageRole = acceptedPackageRole
		messages = append(messages, message)
	}
	return messages
}

// templateNameMatches compares module and entity, not the package id.
func templateNameMatches(id *apiv2.Identifier, template TemplateID) bool {
	if id == nil {
		return false
	}
	return id.GetModuleName() == template.ModuleName && id.GetEntityName() == template.EntityName
}

// tupleMessageField is the WormholeMessage element of the (ContractId Emitter, WormholeMessage) tuple;
// Daml tuples carry positional labels _1 and _2.
const tupleMessageField = "_2"

// decodeWormholeMessage maps the PublishMessage exercise result tuple to a CantonMessage.
// Fields: Wormhole.Core.State.WormholeMessage; party fields are Value.party, Int fields Value.int64.
func decodeWormholeMessage(exerciseResult *apiv2.Value, executingPackageID string) (CantonMessage, error) {
	record := exerciseResult.GetRecord()
	if record == nil {
		return CantonMessage{}, fmt.Errorf("exercise result is not a record")
	}
	resultFields := map[string]*apiv2.Value{}
	for _, field := range record.GetFields() {
		resultFields[field.GetLabel()] = field.GetValue()
	}
	messageRecord := resultFields[tupleMessageField].GetRecord()
	if messageRecord == nil {
		return CantonMessage{}, fmt.Errorf("exercise result has no %s (WormholeMessage) record", tupleMessageField)
	}
	fields := map[string]*apiv2.Value{}
	for _, field := range messageRecord.GetFields() {
		fields[field.GetLabel()] = field.GetValue()
	}
	registrar, err := partyField(fields, "registrar")
	if err != nil {
		return CantonMessage{}, err
	}
	owner, err := partyField(fields, "owner")
	if err != nil {
		return CantonMessage{}, err
	}
	emitterID, err := intField(fields, "emitterId")
	if err != nil {
		return CantonMessage{}, err
	}
	payload, err := messagePayloadField(fields, "payload", executingPackageID)
	if err != nil {
		return CantonMessage{}, err
	}
	sequence, err := intField(fields, "sequence")
	if err != nil {
		return CantonMessage{}, err
	}
	nonce, err := intField(fields, "nonce")
	if err != nil {
		return CantonMessage{}, err
	}
	consistencyLevel, err := intField(fields, "consistencyLevel")
	if err != nil {
		return CantonMessage{}, err
	}
	if emitterID < 0 || sequence < 0 || nonce < 0 || nonce > math.MaxUint32 || consistencyLevel < 0 || consistencyLevel > math.MaxUint8 {
		return CantonMessage{}, fmt.Errorf("field out of range (emitterId=%d seq=%d nonce=%d cl=%d)", emitterID, sequence, nonce, consistencyLevel)
	}
	if emitterID > MaxEmitterID {
		return CantonMessage{}, fmt.Errorf("emitterId exceeds MaxEmitterID (emitterId=%d)", emitterID)
	}
	return CantonMessage{
		Registrar:        registrar,
		Owner:            owner,
		EmitterID:        uint64(emitterID),
		Sequence:         uint64(sequence),
		Nonce:            uint32(nonce),
		ConsistencyLevel: uint8(consistencyLevel),
		Payload:          payload,
	}, nil
}

// partyField reads a non-empty Value.party field.
func partyField(fields map[string]*apiv2.Value, label string) (string, error) {
	fieldValue, found := fields[label]
	if !found {
		return "", fmt.Errorf("missing field %q", label)
	}
	party := fieldValue.GetParty()
	if party == "" {
		return "", fmt.Errorf("field %q is not a party", label)
	}
	return party, nil
}

// Identity of Wormhole.Core.Bytes.MessagePayload: module, type and its single constructor.
const (
	messagePayloadModule      = "Wormhole.Core.Bytes"
	messagePayloadEntity      = "MessagePayload"
	messagePayloadConstructor = "MessagePayload"
)

var messagePayloadVariant = singleConstructorVariant{
	moduleName:  messagePayloadModule,
	entityName:  messagePayloadEntity,
	constructor: messagePayloadConstructor,
}

// messagePayloadField reads a messagePayloadVariant of the executing package holding lowercase even-length hex without 0x.
func messagePayloadField(fields map[string]*apiv2.Value, label string, executingPackageID string) ([]byte, error) {
	payloadHex, err := singleConstructorVariantTextField(fields, label, messagePayloadVariant, func(variantPackageID string) error {
		if variantPackageID != executingPackageID {
			return fmt.Errorf("expected the executing package %q", executingPackageID)
		}
		return nil
	})
	if err != nil {
		return nil, err
	}
	if !IsLowercaseHex(payloadHex) {
		return nil, fmt.Errorf("field %q is not lowercase hex", label)
	}
	if len(payloadHex)%2 != 0 {
		return nil, fmt.Errorf("field %q has an odd hex length %d", label, len(payloadHex))
	}
	payload, err := hex.DecodeString(payloadHex)
	if err != nil {
		return nil, fmt.Errorf("field %q is not valid hex: %w", label, err)
	}
	return payload, nil
}

// singleConstructorVariant identifies a positional single-constructor Daml data type.
type singleConstructorVariant struct {
	moduleName  string
	entityName  string
	constructor string
}

// singleConstructorVariantTextField reads a Text Value.variant of expectedVariant in a package that
// checkVariantPackageID accepts. variant_id is set because reads request verbose values.
func singleConstructorVariantTextField(fields map[string]*apiv2.Value, label string, expectedVariant singleConstructorVariant, checkVariantPackageID func(variantPackageID string) error) (string, error) {
	fieldValue, found := fields[label]
	if !found {
		return "", fmt.Errorf("missing field %q", label)
	}
	variant := fieldValue.GetVariant()
	if variant == nil {
		return "", fmt.Errorf("field %q is not a variant", label)
	}
	variantID := variant.GetVariantId()
	if variantID == nil {
		return "", fmt.Errorf("field %q has no variant id", label)
	}
	if variantID.GetModuleName() != expectedVariant.moduleName || variantID.GetEntityName() != expectedVariant.entityName {
		return "", fmt.Errorf("field %q is variant %s:%s, expected %s:%s", label,
			variantID.GetModuleName(), variantID.GetEntityName(), expectedVariant.moduleName, expectedVariant.entityName)
	}
	if err := checkVariantPackageID(variantID.GetPackageId()); err != nil {
		return "", fmt.Errorf("field %q is a variant of package %q: %w", label, variantID.GetPackageId(), err)
	}
	if variant.GetConstructor() != expectedVariant.constructor {
		return "", fmt.Errorf("field %q has constructor %q, expected %q", label, variant.GetConstructor(), expectedVariant.constructor)
	}
	textValue, isText := variant.GetValue().GetSum().(*apiv2.Value_Text)
	if !isText {
		return "", fmt.Errorf("field %q does not hold text", label)
	}
	return textValue.Text, nil
}

// IsLowercaseHex reports whether every byte is 0-9 or a-f; true for empty text.
func IsLowercaseHex(text string) bool {
	for _, character := range []byte(text) {
		if (character < '0' || character > '9') && (character < 'a' || character > 'f') {
			return false
		}
	}
	return true
}

func intField(fields map[string]*apiv2.Value, label string) (int64, error) {
	fieldValue, found := fields[label]
	if !found {
		return 0, fmt.Errorf("missing field %q", label)
	}
	return fieldValue.GetInt64(), nil
}

// protoTime returns the zero time for a missing, epoch-zero or out-of-range timestamp,
// so the callers' missing-time checks reject it.
func protoTime(timestamp *timestamppb.Timestamp) time.Time {
	if timestamp == nil || !timestamp.IsValid() {
		return time.Time{}
	}
	if timestamp.GetSeconds() == 0 && timestamp.GetNanos() == 0 {
		return time.Time{}
	}
	return timestamp.AsTime()
}

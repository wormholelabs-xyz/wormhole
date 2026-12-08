// Package cantonclient is the watcher-facing client for the Canton Ledger API v2 (gRPC).
// The gRPC implementation is in cantongrpc.go; stubs under ./proto regenerate with
// `make generate-canton-proto`. See the package README.
package cantonclient

import (
	"context"
	"time"
)

// TemplateID is a Daml template on the Ledger API: module and entity, served by one of AcceptedPackageIDs.
type TemplateID struct {
	AcceptedPackageIDs AcceptedPackageIDs
	ModuleName         string
	EntityName         string
}

// MaxEmitterID is Wormhole.Core.State.maxEmitterId (2^53 - 1), pinned by TestMaxEmitterIDMatchesDaml.
const MaxEmitterID = 1<<53 - 1

// CantonMessage is the decoded Wormhole.Core.State.WormholeMessage record of the PublishMessage choice.
type CantonMessage struct {
	// Registrar (the guardianGovernance party), Owner and EmitterID determine the emitter address:
	//
	//	keccak256("wormhole:emitter:v1" ‖ lp(Registrar) ‖ lp(Owner) ‖ uint64be(EmitterID))
	//
	// lp is a uint32 big-endian byte-length prefix. Owner is in the preimage so
	// guardianGovernance alone cannot impersonate an existing emitter address.
	Registrar string
	Owner     string
	EmitterID uint64
	// Sequence is the per-emitter message sequence.
	Sequence uint64
	// Nonce is the integrator-provided nonce.
	Nonce uint32
	// ConsistencyLevel is passed through from the integrator.
	ConsistencyLevel uint8
	Payload          []byte
	// AcceptedPackageRole is the role of the package id that executed the publish.
	AcceptedPackageRole AcceptedPackageRole
}

// CantonMessageEvent pairs a decoded message with the metadata of its transaction.
type CantonMessageEvent struct {
	// ParticipantOffset is local to the reading participant.
	ParticipantOffset int64
	// UpdateID is identical on every participant: the source of the TxID.
	UpdateID UpdateID
	// EffectiveAt is the ledger effective time, used as the VAA timestamp.
	EffectiveAt time.Time
	// RecordTime is the sequencer-assigned record time; zero if the participant omitted it.
	RecordTime time.Time
	Message    CantonMessage
}

// CantonTransaction holds every Wormhole message of one transaction; a transaction can carry several PublishMessage choices.
type CantonTransaction struct {
	ParticipantOffset int64
	UpdateID          UpdateID
	EffectiveAt       time.Time
	RecordTime        time.Time
	Messages          []CantonMessage
}

// MessageEvents pairs each message with the transaction metadata, in ledger order.
func (transaction CantonTransaction) MessageEvents() []CantonMessageEvent {
	messageEvents := make([]CantonMessageEvent, 0, len(transaction.Messages))
	for _, message := range transaction.Messages {
		messageEvents = append(messageEvents, CantonMessageEvent{
			ParticipantOffset: transaction.ParticipantOffset,
			UpdateID:          transaction.UpdateID,
			EffectiveAt:       transaction.EffectiveAt,
			RecordTime:        transaction.RecordTime,
			Message:           message,
		})
	}
	return messageEvents
}

// UpdateStreamPosition is one position of the update stream: an OffsetCheckpoint, a TransactionWithoutMessages, or a
// CantonTransaction with at least one Wormhole message in ledger order.
type UpdateStreamPosition interface {
	// StreamOffset is local to the reading participant: the stream resume point.
	StreamOffset() int64
	isUpdateStreamPosition()
}

// OffsetCheckpoint is an offset checkpoint of the update stream.
type OffsetCheckpoint struct {
	ParticipantOffset int64
}

// TransactionWithoutMessages is a transaction that carries no Wormhole message.
type TransactionWithoutMessages struct {
	ParticipantOffset int64
}

func (checkpoint OffsetCheckpoint) StreamOffset() int64 { return checkpoint.ParticipantOffset }

func (OffsetCheckpoint) isUpdateStreamPosition() {}

func (transaction TransactionWithoutMessages) StreamOffset() int64 {
	return transaction.ParticipantOffset
}

func (TransactionWithoutMessages) isUpdateStreamPosition() {}

func (transaction CantonTransaction) StreamOffset() int64 { return transaction.ParticipantOffset }

func (CantonTransaction) isUpdateStreamPosition() {}

// Subscription is the handle returned by SubscribeUpdates.
type Subscription struct {
	err    chan error
	done   chan struct{}
	cancel context.CancelFunc
}

// NewSubscription returns a Subscription that calls cancel on Unsubscribe.
func NewSubscription(cancel context.CancelFunc) *Subscription {
	return &Subscription{
		err:    make(chan error, 1),
		done:   make(chan struct{}),
		cancel: cancel,
	}
}

// Err receives the terminal streaming error.
func (subscription *Subscription) Err() <-chan error { return subscription.err }

// Done is closed when the background goroutine exits.
func (subscription *Subscription) Done() <-chan struct{} { return subscription.done }

// Unsubscribe cancels the subscription.
func (subscription *Subscription) Unsubscribe() { subscription.cancel() }

// Fail records a terminal error without blocking and closes the subscription.
func (subscription *Subscription) Fail(err error) {
	select {
	case subscription.err <- err: //nolint:channelcheck // the channel keeps the first terminal error
	default:
	}
	subscription.Close()
}

// Close marks the goroutine as exited; idempotent.
func (subscription *Subscription) Close() {
	select {
	case <-subscription.done:
	default:
		close(subscription.done)
	}
}

// CantonClient is the watcher-facing surface of the Canton Ledger API.
type CantonClient interface {
	// GetLedgerEnd returns the current participant offset (StateService.GetLedgerEnd).
	GetLedgerEnd(ctx context.Context) (int64, error)

	// SubscribeUpdates streams one position per transaction and per offset checkpoint with offset greater than
	// beginExclusive (UpdateService.GetUpdates). Messages are the named choice's, filtered like GetTransactionByUpdateID.
	SubscribeUpdates(ctx context.Context, beginExclusive int64, template TemplateID, choiceName string, positionSink chan<- UpdateStreamPosition) (*Subscription, error)

	// GetParticipantPrunedUpToInclusive returns the offset up to which the participant pruned its updates
	// (StateService.GetLatestPrunedOffsets); 0 when nothing is pruned.
	GetParticipantPrunedUpToInclusive(ctx context.Context) (int64, error)

	// GetTransactionByUpdateID returns every message of one transaction, filtered like
	// SubscribeUpdates (UpdateService.GetUpdateById).
	GetTransactionByUpdateID(ctx context.Context, updateID UpdateID, template TemplateID, choiceName string) (CantonTransaction, error)

	// ListVettedPackageMetadata returns the vetting entries of packageIDs on every synchronizer
	// of the participant (PackageService.ListVettedPackages).
	ListVettedPackageMetadata(ctx context.Context, packageIDs []PackageID) ([]VettedPackageMetadata, error)

	// Close releases the underlying gRPC connection.
	Close() error
}

// CantonPublishRangeReader is the admin-side range read of the Canton Ledger API.
type CantonPublishRangeReader interface {
	// GetLedgerEnd returns the current participant offset (StateService.GetLedgerEnd).
	GetLedgerEnd(ctx context.Context) (int64, error)

	// VisitPublishesInRange calls visitTransaction for each transaction with a message in (beginExclusive, endInclusive],
	// in offset order, filtered like CantonClient.SubscribeUpdates (UpdateService.GetUpdates).
	// A visitTransaction error stops the read, cancels the stream, and is returned wrapped.
	VisitPublishesInRange(ctx context.Context, beginExclusive int64, endInclusive int64, template TemplateID, choiceName string, visitTransaction func(CantonTransaction) error) error

	// Close releases the underlying gRPC connection.
	Close() error
}

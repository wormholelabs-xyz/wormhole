// Package canton implements the Wormhole guardian watcher for the Canton
// Network. It observes the Canton Ledger API v2 (via node/pkg/cantonclient) for
// the result of the Daml `PublishMessage` choice on the core bridge's `Emitter`
// template and turns each into a common.MessagePublication.
//
// See canton/README.md for the design.
package canton

import (
	"context"
	"encoding/binary"
	"errors"
	"fmt"
	"math"
	"slices"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/p2p"
	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/certusone/wormhole/node/pkg/readiness"
	"github.com/certusone/wormhole/node/pkg/supervisor"
	"github.com/certusone/wormhole/node/pkg/watchers"

	ethcrypto "github.com/ethereum/go-ethereum/crypto"
	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"go.uber.org/zap"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/credentials/insecure"
)

// Daml template and choice the watcher observes; the choice result is the WormholeMessage.
const (
	publishMessageModule = "Wormhole.Core.State"
	publishMessageEntity = "Emitter"
	publishMessageChoice = "PublishMessage"
)

// The Canton TxID must fit MessagePublication's TxID bounds (common.TxIDLenMin..255).
const (
	_ uint  = cantonclient.UpdateIDTxIDLen - common.TxIDLenMin
	_ uint8 = cantonclient.UpdateIDTxIDLen
)

// emitterAddressTag is the domain-separation tag for emitter addresses. It MUST
// match Wormhole.Core.State.emitterAddressTag. The shared vector in
// node/pkg/cantonclient/vectorgen_test.go pins the encoding in Go and Daml.
const emitterAddressTag = "wormhole:emitter:v1"

const (
	emitterAddressLengthPrefixBytes = 4
	emitterAddressEmitterIDBytes    = 8
)

// DeriveEmitterAddress computes the canonical 32-byte Wormhole emitter address
// from an emitter's contract-key components:
//
//	keccak256( utf8(tag) ‖ lp(registrar) ‖ lp(owner) ‖ uint64be(emitterId) )
//
// where lp is a uint32 big-endian byte-length prefix; the prefixes make the
// preimage injective across the two party ids. The owner is in the preimage so
// guardianGovernance (the registrar) alone cannot forge an existing emitter's address.
func DeriveEmitterAddress(registrar string, owner string, emitterID uint64) vaa.Address {
	preimage := make([]byte, 0, len(emitterAddressTag)+emitterAddressLengthPrefixBytes+len(registrar)+emitterAddressLengthPrefixBytes+len(owner)+emitterAddressEmitterIDBytes)
	preimage = append(preimage, emitterAddressTag...)
	var lengthPrefix [emitterAddressLengthPrefixBytes]byte
	binary.BigEndian.PutUint32(lengthPrefix[:], uint32(len(registrar))) //nolint:gosec // party ids are short
	preimage = append(preimage, lengthPrefix[:]...)
	preimage = append(preimage, registrar...)
	binary.BigEndian.PutUint32(lengthPrefix[:], uint32(len(owner))) //nolint:gosec // party ids are short
	preimage = append(preimage, lengthPrefix[:]...)
	preimage = append(preimage, owner...)
	var emitterIDBytes [emitterAddressEmitterIDBytes]byte
	binary.BigEndian.PutUint64(emitterIDBytes[:], emitterID)
	preimage = append(preimage, emitterIDBytes[:]...)
	var emitterAddress vaa.Address
	copy(emitterAddress[:], ethcrypto.Keccak256(preimage))
	return emitterAddress
}

// AuthConfig carries OAuth2 client-credentials parameters for a
// Keycloak-fronted Ledger API. All credential fields set enables per-RPC bearer
// tokens; all empty disables authentication. Partial configs are rejected by
// WatcherConfig.Create.
type AuthConfig struct {
	// TokenURL is the full OAuth2 token endpoint
	// (…/realms/<realm>/protocol/openid-connect/token for Keycloak).
	TokenURL     string
	ClientID     string
	ClientSecret string
	// Audience is the optional `audience` token request parameter: the
	// participant's Ledger API target audience. Requires the credential fields.
	Audience string
}

func (a AuthConfig) enabled() bool {
	return a.TokenURL != "" || a.ClientID != "" || a.ClientSecret != ""
}

func (a AuthConfig) complete() bool {
	return a.TokenURL != "" && a.ClientID != "" && a.ClientSecret != ""
}

// parseOAuthClientCredentials returns nil when every auth field is empty. It rejects partial credentials, an
// audience without credentials, and a token URL or audience that its parser rejects.
func (a AuthConfig) parseOAuthClientCredentials() (*cantonclient.OAuthClientCredentials, error) {
	audience, err := cantonclient.ParseOAuthAudience(a.Audience)
	if err != nil {
		return nil, fmt.Errorf("canton: %w", err)
	}
	if !a.enabled() {
		if audience.IsSet() {
			return nil, fmt.Errorf("canton: OAuth audience requires the auth token URL, client id, and client secret")
		}
		return nil, nil
	}
	if !a.complete() {
		return nil, fmt.Errorf("canton: auth token URL, client id, and client secret must all be set together (or all empty)")
	}
	tokenURL, err := cantonclient.ParseOAuthTokenURL(a.TokenURL)
	if err != nil {
		return nil, fmt.Errorf("canton: auth token URL: %w", err)
	}
	return &cantonclient.OAuthClientCredentials{
		TokenURL:     tokenURL,
		ClientID:     a.ClientID,
		ClientSecret: a.ClientSecret,
		Audience:     audience,
	}, nil
}

// cantonTransportCreds selects the gRPC transport. The unsafe dev-mode
// participant serves plaintext; everything else is TLS (nil defers to
// cantonclient's TLS default).
func (e *Watcher) cantonTransportCreds() credentials.TransportCredentials {
	if e.unsafeDevMode {
		return insecure.NewCredentials()
	}
	return nil
}

// cantonDialOpts returns the non-transport dial options: extraLedgerDialOpts,
// then OAuth per-RPC credentials when the Ledger API is behind an identity
// provider. Bearer tokens require transport security, so OAuth is omitted in
// dev mode (plaintext). The ctx bounds token fetches and must outlive the
// connection (Run's ctx).
func (e *Watcher) cantonDialOpts(ctx context.Context) []grpc.DialOption {
	dialOpts := slices.Clone(e.extraLedgerDialOpts)
	if !e.unsafeDevMode && e.oauthClientCredentials != nil {
		dialOpts = append(dialOpts, cantonclient.NewOAuthDialOption(ctx, *e.oauthClientCredentials))
	}
	return dialOpts
}

type Watcher struct {
	cantonRPC          string
	acceptedPackageIDs cantonclient.AcceptedPackageIDs
	readScope          cantonclient.ReadScope
	// oauthClientCredentials is nil without OAuth.
	oauthClientCredentials *cantonclient.OAuthClientCredentials

	unsafeDevMode bool

	msgChan       chan<- *common.MessagePublication
	obsvReqC      <-chan *gossipv1.ObservationRequest
	readinessSync readiness.Component

	// resumeCursor survives supervisor restarts of Run. Canton ends streams whose access token expired,
	// so Run resubscribes from here, not from the current ledger end.
	resumeCursor streamResumeCursor

	// packageMetadata holds which pinned roles passed the vetting metadata check.
	packageMetadata packageMetadataVerification

	// packageMetadataRecheckInterval is the period of the vetting metadata recheck.
	packageMetadataRecheckInterval time.Duration

	// approvedCorePackages is the reviewed (id, version) list that outside
	// unsafe dev mode every pinned core package must match.
	approvedCorePackages cantonclient.ApprovedCorePackages

	// cantonClient nil means not injected; Run then creates a gRPC client.
	cantonClient cantonclient.CantonClient

	// processorGuardianSet nil skips the wait for the processor guardian set; Run allows nil in unsafe dev mode only.
	processorGuardianSet ProcessorGuardianSetReader

	// processorGuardianSetPollInterval is the poll period of the wait for the processor guardian set.
	processorGuardianSetPollInterval time.Duration

	// extraLedgerDialOpts are passed to the gRPC client Run creates. Integration
	// tests set a stream interceptor here to observe the production client.
	extraLedgerDialOpts []grpc.DialOption
}

var (
	cantonMessagesConfirmed = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_canton_observations_confirmed_total",
			Help: "Total number of verified Canton observations found",
		})
	cantonForeignRegistrarMessagesDropped = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_canton_foreign_registrar_messages_dropped_total",
			Help: "Canton messages dropped because their registrar is not the read-as party",
		})
	currentCantonHeight = promauto.NewGauge(
		prometheus.GaugeOpts{
			Name: "wormhole_canton_current_height",
			Help: "Current Canton ledger offset",
		})
	// At most two series: role current and, during an upgrade window, role retiring.
	acceptedPackageIDsGauge = promauto.NewGaugeVec(
		prometheus.GaugeOpts{
			Name: "wormhole_canton_accepted_package_ids",
			Help: "Accepted wormhole-core-bridge package ids (value 1). A role=retiring series means the upgrade window is open",
		}, []string{"role", "package_id"})
	// Two series: role current and role retiring.
	acceptedPublishMessages = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_canton_accepted_publish_messages_total",
			Help: "PublishMessage exercises the watcher emitted from the stream, by the role of the executing core package id",
		}, []string{"role"})
	cantonPrunedResumeOffsetSkips = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_canton_pruned_resume_offset_skips_total",
			Help: "Update stream restarts at the participant pruned-up-to offset because the participant pruned the resume offset",
		})
	cantonPrunedResumeSkippedOffsets = promauto.NewCounter(
		prometheus.CounterOpts{
			Name: "wormhole_canton_pruned_resume_skipped_offsets_total",
			Help: "Participant offsets that pruned resume offsets skipped; reobservation must cover them",
		})
	cantonPrunedResumeOffsetKept = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "wormhole_canton_pruned_resume_offset_kept_total",
			Help: "Update stream restarts at a pruned resume offset, by reason: the participant pruned-up-to offset is at or below it, or its read failed",
		}, []string{"reason"})
	retiringPackageAcceptedUntilGauge = promauto.NewGauge(
		prometheus.GaugeOpts{
			Name: "wormhole_canton_retiring_package_accepted_until_seconds",
			Help: "Exclusive record-time deadline of the retiring wormhole-core-bridge package id (Unix seconds); 0 outside an upgrade window",
		})
)

// Reasons of wormhole_canton_pruned_resume_offset_kept_total.
const (
	prunedResumeOffsetKeptReasonNotAboveCursor = "pruned_offset_not_above_cursor"
	prunedResumeOffsetKeptReasonReadFailed     = "pruned_offset_read_failed"
)

const (
	prunedOffsetNotAboveResumeCursorMessage = "canton resume offset is pruned, but the participant pruned offset is not above it: the next run starts at the resume offset"
	prunedOffsetReadFailedMessage           = "canton resume offset is pruned, and the pruned offset read failed: the next run starts at the resume offset"
)

const prunedResumeRangeSkippedMessage = "canton resume offset is pruned: the next run starts at the participant pruned-up-to offset; request reobservation of the skipped range"

// Warnings for an open upgrade window and a retiring id past its deadline.
const (
	upgradeWindowOpenMessage      = "canton core upgrade window is open: the retiring core package id is accepted before its record-time deadline; remove it at a later restart"
	retiringDeadlinePassedMessage = "canton retiring core package deadline has passed: only pre-deadline messages of the retiring id are accepted; remove it at a later restart"
)

// maxHeartbeatContractAddressLen is "current,retiring": two package ids and a comma.
const maxHeartbeatContractAddressLen = 2*cantonclient.PackageIDHexLen + 1

// reportAcceptedPackageIDs replaces the accepted-package-id gauge series and
// warns when an upgrade window is open, so a window left open stays visible.
// wallClock only selects the past-deadline warning.
func reportAcceptedPackageIDs(logger *zap.Logger, acceptedPackageIDs cantonclient.AcceptedPackageIDs, wallClock time.Time) {
	acceptedPackageIDsGauge.Reset()
	retiringPackageAcceptedUntilGauge.Set(0)
	if acceptedPackageIDs.MatchesAnyPackage() {
		acceptedPackageIDsGauge.WithLabelValues("current", "*").Set(1)
		return
	}
	currentPackageID, _ := acceptedPackageIDs.CurrentPackageID()
	acceptedPackageIDsGauge.WithLabelValues("current", currentPackageID.String()).Set(1)
	retiringPackageID, hasRetiring := acceptedPackageIDs.RetiringPackageID()
	if !hasRetiring {
		return
	}
	acceptedBeforeRecordTime := retiringPackageID.AcceptedBeforeRecordTime()
	acceptedPackageIDsGauge.WithLabelValues("retiring", retiringPackageID.PackageID().String()).Set(1)
	retiringPackageAcceptedUntilGauge.Set(float64(acceptedBeforeRecordTime.Unix()))
	windowFields := []zap.Field{
		zap.Stringer("currentPackageId", currentPackageID),
		zap.Stringer("retiringPackageId", retiringPackageID.PackageID()),
		zap.Time("retiringPackageAcceptedBeforeRecordTime", acceptedBeforeRecordTime),
	}
	logger.Warn(upgradeWindowOpenMessage, windowFields...)
	if !wallClock.Before(acceptedBeforeRecordTime) {
		logger.Warn(retiringDeadlinePassedMessage, windowFields...)
	}
}

// checkAcceptedPackageIDsAllowed rejects an empty set, the any-package
// wildcard outside unsafe dev mode (a look-alike package could forge
// messages), and outside unsafe dev mode a pinned (id, version) that is not in
// approvedCorePackages.
func checkAcceptedPackageIDsAllowed(acceptedPackageIDs cantonclient.AcceptedPackageIDs, unsafeDevMode bool, approvedCorePackages cantonclient.ApprovedCorePackages) error {
	if acceptedPackageIDs.MatchesAnyPackage() {
		if !unsafeDevMode {
			return fmt.Errorf("canton: the any-package wildcard is unsafe dev mode only")
		}
		return nil
	}
	if acceptedPackageIDs.IsEmpty() {
		return fmt.Errorf("canton: no accepted core package ids")
	}
	if unsafeDevMode {
		return nil
	}
	for _, pinned := range acceptedPackageIDs.PinnedCorePackages() {
		if pinned.ExpectedVersion.IsZero() {
			return fmt.Errorf("canton: the %s core package id needs an expected version outside unsafe dev mode", pinned.Role)
		}
	}
	// SECURITY: only reviewed core releases can be pinned.
	if err := approvedCorePackages.CheckAcceptedPackageIDsApproved(acceptedPackageIDs); err != nil {
		return fmt.Errorf("canton: %w", err)
	}
	return nil
}

// heartbeatContractAddress is "current", "current,retiring", or "*" for the wildcard.
func (e *Watcher) heartbeatContractAddress() string {
	contractAddress := e.acceptedPackageIDs.String()
	if len(contractAddress) > maxHeartbeatContractAddressLen {
		panic("canton heartbeat contract address exceeds two package ids")
	}
	return contractAddress
}

// errAnyPartyReadScopeOutsideDevMode: the any-party scope turns the registrar pin off.
var errAnyPartyReadScopeOutsideDevMode = errors.New("canton: the any-party read scope is unsafe dev mode only")

// SECURITY: checked in the constructor and again in Run, which also covers a Watcher literal.
func checkReadScopeAllowed(readScope cantonclient.ReadScope, unsafeDevMode bool) error {
	if err := readScope.CheckWasConstructed(); err != nil {
		return err
	}
	if readScope.IsAnyPartyUnsafeDevMode() && !unsafeDevMode {
		return errAnyPartyReadScopeOutsideDevMode
	}
	return nil
}

// defaultPackageMetadataRecheckInterval is the vetting metadata recheck period in production.
const defaultPackageMetadataRecheckInterval = 60 * time.Second

const defaultProcessorGuardianSetPollInterval = time.Second

const ledgerEndPollInterval = 5 * time.Second

// updateStreamPositionBufferCapacity is the capacity of the channel between the update stream and the publisher.
const updateStreamPositionBufferCapacity = 64

// NewWatcher creates a new Canton watcher. Outside unsafe dev mode every
// pinned core package must be in the approved list compiled into guardiand.
func NewWatcher(
	cantonRPC string,
	acceptedPackageIDs cantonclient.AcceptedPackageIDs,
	readScope cantonclient.ReadScope,
	auth AuthConfig,
	unsafeDevMode bool,
	msgC chan<- *common.MessagePublication,
	obsvReqC <-chan *gossipv1.ObservationRequest,
) (*Watcher, error) {
	return newWatcherWithApprovedList(cantonclient.DefaultApprovedCorePackages(), cantonRPC, acceptedPackageIDs, readScope, auth, unsafeDevMode, msgC, obsvReqC)
}

func newWatcherWithApprovedList(
	approvedCorePackages cantonclient.ApprovedCorePackages,
	cantonRPC string,
	acceptedPackageIDs cantonclient.AcceptedPackageIDs,
	readScope cantonclient.ReadScope,
	auth AuthConfig,
	unsafeDevMode bool,
	msgC chan<- *common.MessagePublication,
	obsvReqC <-chan *gossipv1.ObservationRequest,
) (*Watcher, error) {
	if err := checkAcceptedPackageIDsAllowed(acceptedPackageIDs, unsafeDevMode, approvedCorePackages); err != nil {
		return nil, err
	}
	if err := checkReadScopeAllowed(readScope, unsafeDevMode); err != nil {
		return nil, err
	}
	oauthClientCredentials, err := auth.parseOAuthClientCredentials()
	if err != nil {
		return nil, err
	}
	return &Watcher{
		cantonRPC:                        cantonRPC,
		acceptedPackageIDs:               acceptedPackageIDs,
		readScope:                        readScope,
		oauthClientCredentials:           oauthClientCredentials,
		unsafeDevMode:                    unsafeDevMode,
		msgChan:                          msgC,
		obsvReqC:                         obsvReqC,
		readinessSync:                    common.MustConvertChainIdToReadinessSyncing(vaa.ChainIDCanton),
		packageMetadataRecheckInterval:   defaultPackageMetadataRecheckInterval,
		processorGuardianSetPollInterval: defaultProcessorGuardianSetPollInterval,
		approvedCorePackages:             approvedCorePackages,
	}, nil
}

// PublishMessageChoice is the Emitter choice whose result the watcher observes.
const PublishMessageChoice = publishMessageChoice

// PublishMessageTemplateID is the filter for the core bridge's Emitter template.
func PublishMessageTemplateID(acceptedPackageIDs cantonclient.AcceptedPackageIDs) cantonclient.TemplateID {
	return cantonclient.TemplateID{
		AcceptedPackageIDs: acceptedPackageIDs,
		ModuleName:         publishMessageModule,
		EntityName:         publishMessageEntity,
	}
}

// templateID is the filter shared by the stream and reobservation.
func (e *Watcher) templateID() cantonclient.TemplateID {
	return PublishMessageTemplateID(e.acceptedPackageIDs)
}

// processMessage turns a decoded Canton message event into a
// common.MessagePublication and publishes it to the message channel.
// It returns ctx.Err() only when ctx ends before the processor takes the observation.
//
// The emitter address is derived by DeriveEmitterAddress (canton/README.md §4.2).
// Timestamp is the ledger effective time (block-derived, so identical across
// guardians). TxID is the update id, identical on every participant, so guardians
// agree on it and reobservation can query any participant.
func (e *Watcher) processMessage(ctx context.Context, logger *zap.Logger, ev cantonclient.CantonMessageEvent, isReobservation bool) error {
	if !ev.Message.AcceptedPackageRole.IsKnown() {
		logger.Error("dropping Canton message with an unknown accepted package role",
			zap.Stringer("updateId", ev.UpdateID))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return nil
	}

	// Both key parties are needed to derive the address.
	if ev.Message.Registrar == "" || ev.Message.Owner == "" {
		logger.Error("dropping Canton message with missing emitter key party",
			zap.String("registrar", ev.Message.Registrar),
			zap.String("owner", ev.Message.Owner),
			zap.Stringer("updateId", ev.UpdateID))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return nil
	}

	if err := CheckRegistrarIsReadAsParty(ev.Message.Registrar, e.readScope); err != nil {
		logger.Error("dropping Canton message whose registrar is not the read-as party",
			zap.String("registrar", ev.Message.Registrar),
			zap.Stringer("readScope", e.readScope),
			zap.Stringer("updateId", ev.UpdateID),
			zap.Error(err))
		cantonForeignRegistrarMessagesDropped.Inc()
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return nil
	}

	emitter := DeriveEmitterAddress(ev.Message.Registrar, ev.Message.Owner, ev.Message.EmitterID)

	timestamp := ev.EffectiveAt
	if timestamp.IsZero() {
		// Defensive: a committed transaction always has an effective time.
		logger.Error("dropping Canton message with zero effective time",
			zap.Stringer("updateId", ev.UpdateID))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return nil
	}

	if ev.UpdateID.IsZero() {
		logger.Error("dropping Canton message with zero update id",
			zap.Int64("participantOffset", ev.ParticipantOffset))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return nil
	}
	txID := ev.UpdateID.TxID()
	if len(txID) != cantonclient.UpdateIDTxIDLen {
		panic("canton TxID length differs from UpdateIDTxIDLen")
	}

	observation := &common.MessagePublication{
		TxID:             txID,
		Timestamp:        timestamp,
		Nonce:            ev.Message.Nonce,
		Sequence:         ev.Message.Sequence,
		EmitterChain:     vaa.ChainIDCanton,
		EmitterAddress:   emitter,
		Payload:          ev.Message.Payload,
		ConsistencyLevel: ev.Message.ConsistencyLevel,
		IsReobservation:  isReobservation,
		Unreliable:       false,
	}

	select {
	case <-ctx.Done():
		return ctx.Err()
	case e.msgChan <- observation:
	}

	cantonMessagesConfirmed.Inc()
	if isReobservation {
		watchers.ReobservationsByChain.WithLabelValues("canton", "std").Inc()
	} else {
		acceptedPublishMessages.WithLabelValues(ev.Message.AcceptedPackageRole.String()).Inc()
	}

	logger.Info("message observed", observation.ZapFields(
		zap.Stringer("updateId", ev.UpdateID),
		zap.Int64("participantOffset", ev.ParticipantOffset),
		zap.Stringer("acceptedPackageRole", ev.Message.AcceptedPackageRole))...)
	return nil
}

// handleReobservation fetches the transaction whose update id the
// reobservation request's TxID encodes and reprocesses each message it produced.
func (e *Watcher) handleReobservation(ctx context.Context, logger *zap.Logger, client cantonclient.CantonClient, request *gossipv1.ObservationRequest) {
	// node/pkg/node/reobserve.go enforces a valid uint16 chain id and routes only
	// this chain's requests here; anything else is a programming error.
	if request.ChainId > math.MaxUint16 || vaa.ChainID(request.ChainId) != vaa.ChainIDCanton {
		panic("invalid chain ID")
	}

	updateID, err := cantonclient.UpdateIDFromTxID(request.TxHash)
	if err != nil {
		logger.Error("canton_fetch_obvs_req invalid txID", zap.Error(err))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return
	}

	txn, err := client.GetTransactionByUpdateID(ctx, updateID, e.templateID(), publishMessageChoice)
	if err != nil {
		logger.Error("canton_fetch_obvs_req failed", zap.Stringer("updateId", updateID), zap.Error(err))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return
	}
	if txn.UpdateID != updateID {
		logger.Error("canton_fetch_obvs_req returned a different update",
			zap.Stringer("requestedUpdateId", updateID), zap.Stringer("returnedUpdateId", txn.UpdateID))
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		return
	}

	for _, msg := range txn.Messages {
		if err := e.checkPublishPackageAdmitted(ctx, logger, client, msg.AcceptedPackageRole); err != nil {
			logger.Error("canton_fetch_obvs_req dropped a message that the package metadata gate refused",
				zap.Stringer("updateId", updateID), zap.Error(err))
			p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
			continue
		}
		err := e.processMessage(ctx, logger, cantonclient.CantonMessageEvent{
			ParticipantOffset: txn.ParticipantOffset,
			UpdateID:          txn.UpdateID,
			EffectiveAt:       txn.EffectiveAt,
			RecordTime:        txn.RecordTime,
			Message:           msg,
		}, true)
		if err != nil {
			return
		}
	}
}

func (e *Watcher) Run(ctx context.Context) error {
	// Redundant with NewWatcher; covers a Watcher literal.
	if err := checkAcceptedPackageIDsAllowed(e.acceptedPackageIDs, e.unsafeDevMode, e.approvedCorePackages); err != nil {
		return err
	}
	if err := checkReadScopeAllowed(e.readScope, e.unsafeDevMode); err != nil {
		return err
	}
	if e.packageMetadataRecheckInterval <= 0 {
		return fmt.Errorf("canton: the package metadata recheck interval must be positive")
	}
	// Redundant with Create; covers a Watcher literal.
	if e.processorGuardianSet == nil && !e.unsafeDevMode {
		return fmt.Errorf("canton: the processor guardian set must be set outside unsafe dev mode")
	}
	if e.processorGuardianSetPollInterval <= 0 {
		return fmt.Errorf("canton: the processor guardian set poll interval must be positive")
	}

	p2p.DefaultRegistry.SetNetworkStats(vaa.ChainIDCanton, &gossipv1.Heartbeat_Network{
		ContractAddress: e.heartbeatContractAddress(),
	})

	logger := supervisor.Logger(ctx)

	logger.Info("Starting watcher",
		zap.String("watcher_name", "canton"),
		zap.String("cantonRPC", e.cantonRPC),
		zap.Stringer("acceptedPackageIDs", e.acceptedPackageIDs),
		zap.Stringer("readScope", e.readScope),
		zap.Bool("unsafeDevMode", e.unsafeDevMode),
	)
	reportAcceptedPackageIDs(logger, e.acceptedPackageIDs, time.Now())

	// SECURITY: the processor drops observations until it has a guardian set, and the cursor would pass them.
	// The processor keeps its set once it has one: it refuses a nil set from setC.
	if err := e.waitForProcessorGuardianSet(ctx, logger); err != nil {
		return err
	}

	// Local client: each supervisor restart dials a fresh connection and the
	// goroutines below cannot see a closed client at shutdown.
	client := e.cantonClient
	if client == nil {
		grpcClient, err := cantonclient.NewCantonGrpcClient(e.cantonRPC, e.readScope, logger, e.cantonTransportCreds(), e.cantonDialOpts(ctx)...)
		if err != nil {
			return fmt.Errorf("failed to create Canton gRPC client: %w", err)
		}
		client = grpcClient
		defer func() {
			if cerr := client.Close(); cerr != nil {
				logger.Error("failed to close Canton gRPC client", zap.Error(cerr))
			}
		}()
	}

	// Confirms connectivity and fixes the stream start offset before reporting healthy.
	ledgerEnd, err := client.GetLedgerEnd(ctx)
	if err != nil {
		return fmt.Errorf("failed to get ledger end: %w", err)
	}
	if ledgerEnd < 0 {
		return fmt.Errorf("canton: negative ledger end %d", ledgerEnd)
	}
	currentCantonHeight.Set(float64(ledgerEnd))

	// Claimed before any later step can fail, so a restart resumes at this ledger end at the latest.
	runID, beginExclusive, isResumed := e.resumeCursor.claimForRun(ledgerEnd)
	if isResumed {
		logger.Info("resuming update stream from the stored resume offset",
			zap.Int64("resumeOffset", beginExclusive), zap.Int64("ledgerEnd", ledgerEnd))
	}

	if err := e.refreshPackageMetadata(ctx, logger, client); err != nil {
		return err
	}

	ledgerEndPollTicker := time.NewTicker(ledgerEndPollInterval)
	defer ledgerEndPollTicker.Stop()
	packageMetadataRecheckTicker := time.NewTicker(e.packageMetadataRecheckInterval)
	defer packageMetadataRecheckTicker.Stop()

	errC := make(chan error)

	supervisor.Signal(ctx, supervisor.SignalHealthy)
	readiness.SetReady(e.readinessSync)

	common.RunWithScissors(ctx, errC, "canton_data_pump", func(ctx context.Context) error {
		return e.pumpStreamTransactions(ctx, logger, client, runID, beginExclusive)
	})

	// Ledger-offset poll: report height + readiness every 5s; recheck vetting metadata.
	common.RunWithScissors(ctx, errC, "canton_block_height", func(ctx context.Context) error {
		for {
			select {
			case <-ctx.Done():
				logger.Error("canton_block_height context done")
				return ctx.Err()
			case <-ledgerEndPollTicker.C:
				offset, err := client.GetLedgerEnd(ctx)
				if err != nil {
					logger.Error("Failed to get ledger end", zap.Error(err))
				} else {
					currentCantonHeight.Set(float64(offset))
					logger.Debug("canton_getLedgerEnd", zap.Int64("result", offset))
					p2p.DefaultRegistry.SetNetworkStats(vaa.ChainIDCanton, &gossipv1.Heartbeat_Network{
						Height:          offset,
						ContractAddress: e.heartbeatContractAddress(),
					})
				}
				readiness.SetReady(e.readinessSync)
			case <-packageMetadataRecheckTicker.C:
				if err := e.refreshPackageMetadata(ctx, logger, client); err != nil {
					if errors.Is(err, errPackageMetadataMismatched) {
						return err
					}
					logger.Error("canton package metadata recheck failed", zap.Error(err))
				}
			}
		}
	})

	// Reobservation handler.
	common.RunWithScissors(ctx, errC, "canton_fetch_obvs_req", func(ctx context.Context) error {
		for {
			select {
			case <-ctx.Done():
				logger.Error("canton_fetch_obvs_req context done")
				return ctx.Err()
			case request := <-e.obsvReqC:
				e.handleReobservation(ctx, logger, client, request)
			}
		}
	})

	select {
	case <-ctx.Done():
		return ctx.Err()
	case err := <-errC:
		return err
	}
}

const processorGuardianSetWaitLogInterval = 30 * time.Second

// waitForProcessorGuardianSet returns nil once the processor has a guardian set, or ctx.Err().
// Unbounded by design: the watcher must not stream before the processor accepts observations.
func (e *Watcher) waitForProcessorGuardianSet(ctx context.Context, logger *zap.Logger) error {
	if e.processorGuardianSet == nil {
		if !e.unsafeDevMode {
			panic("canton: nil processor guardian set outside unsafe dev mode")
		}
		return nil
	}
	if e.processorGuardianSet.Get() != nil {
		return nil
	}
	logger.Info("waiting for the processor guardian set before the update stream starts")
	pollTicker := time.NewTicker(e.processorGuardianSetPollInterval)
	defer pollTicker.Stop()
	logTicker := time.NewTicker(processorGuardianSetWaitLogInterval)
	defer logTicker.Stop()
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-logTicker.C:
			logger.Info("still waiting for the processor guardian set before the update stream starts")
		case <-pollTicker.C:
			if e.processorGuardianSet.Get() != nil {
				return nil
			}
		}
	}
}

// pumpStreamTransactions publishes each streamed position, then stores its offset as the resume cursor.
// A transaction that is not fully handed to the processor is read again by the next Run. After a dev-mode drop, the
// cursor stays before the transaction of the dropped message until the next Run.
func (e *Watcher) pumpStreamTransactions(ctx context.Context, logger *zap.Logger, client cantonclient.CantonClient, runID uint64, beginExclusive int64) error {
	positionChan := make(chan cantonclient.UpdateStreamPosition, updateStreamPositionBufferCapacity)
	subscription, err := client.SubscribeUpdates(ctx, beginExclusive, e.templateID(), publishMessageChoice, positionChan)
	if err != nil {
		e.moveResumeCursorPastPrunedRange(ctx, logger, client, runID, err)
		return fmt.Errorf("canton_data_pump failed to subscribe to updates: %w", err)
	}
	defer subscription.Unsubscribe()

	streamOffset := beginExclusive
	resumeOffset := beginExclusive
	isResumeOffsetHeldByDrop := false
	for {
		select {
		case <-ctx.Done():
			logger.Error("canton_data_pump context done")
			return ctx.Err()
		case subErr := <-subscription.Err():
			e.moveResumeCursorPastPrunedRange(ctx, logger, client, runID, subErr)
			return fmt.Errorf("canton_data_pump subscription error: %w", subErr)
		case position := <-positionChan:
			droppedMessageCount, err := e.publishStreamPosition(ctx, logger, client, streamOffset, position)
			if err != nil {
				return err
			}
			// SECURITY: a cancel can end a send after the last message; never commit after it.
			if err := ctx.Err(); err != nil {
				return err
			}
			streamOffset = position.StreamOffset()
			if droppedMessageCount > 0 && !isResumeOffsetHeldByDrop {
				isResumeOffsetHeldByDrop = true
				logger.Error("canton_data_pump holds the resume cursor before a dropped message until the next run",
					zap.Int64("resumeOffset", resumeOffset), zap.Int64("droppedAtOffset", streamOffset))
			}
			if !isResumeOffsetHeldByDrop {
				resumeOffset = streamOffset
			}
			if !e.resumeCursor.advanceForRun(runID, resumeOffset) {
				return fmt.Errorf("canton_data_pump: a newer run owns the resume cursor")
			}
		}
	}
}

// publishStreamPosition checks the stream order and publishes the messages of a CantonTransaction. It returns the
// count of messages that the dev-mode gate dropped.
func (e *Watcher) publishStreamPosition(ctx context.Context, logger *zap.Logger, client cantonclient.CantonClient, streamOffset int64, position cantonclient.UpdateStreamPosition) (droppedMessageCount int, err error) {
	positionOffset := position.StreamOffset()
	if positionOffset <= 0 {
		return 0, fmt.Errorf("canton_data_pump: stream offset %d is not positive", positionOffset)
	}
	// Matches the client's checkStreamOffsetFollows: the client forwards only positions above the previous one.
	if positionOffset < streamOffset {
		return 0, fmt.Errorf("canton_data_pump: stream offset %d precedes the committed offset %d", positionOffset, streamOffset)
	}
	if positionOffset == streamOffset {
		return 0, fmt.Errorf("canton_data_pump: stream position repeats the committed offset %d", streamOffset)
	}
	switch streamPosition := position.(type) {
	case cantonclient.OffsetCheckpoint, cantonclient.TransactionWithoutMessages:
		return 0, nil
	case cantonclient.CantonTransaction:
		if len(streamPosition.Messages) == 0 {
			return 0, fmt.Errorf("canton_data_pump: transaction at offset %d has no message", positionOffset)
		}
		return e.publishTransactionMessages(ctx, logger, client, streamOffset, streamPosition)
	default:
		panic(fmt.Sprintf("canton: unknown update stream position %T", position))
	}
}

// publishTransactionMessages admits every message, then hands each admitted message to the processor. It returns the
// count of messages that the dev-mode gate dropped.
// SECURITY: a refused message stops the pump before any message of the transaction is published.
func (e *Watcher) publishTransactionMessages(ctx context.Context, logger *zap.Logger, client cantonclient.CantonClient, streamOffset int64, transaction cantonclient.CantonTransaction) (droppedMessageCount int, err error) {
	messageEvents := transaction.MessageEvents()
	admittedMessageEvents := make([]cantonclient.CantonMessageEvent, 0, len(messageEvents))
	for _, messageEvent := range messageEvents {
		admitErr := e.checkPublishPackageAdmitted(ctx, logger, client, messageEvent.Message.AcceptedPackageRole)
		if errors.Is(admitErr, errPackageMetadataNeverVerifiedInDevMode) {
			// Drop this message only; reobservation or the next Run recovers it after a match.
			logger.Error("canton_data_pump dropped a message that the package metadata gate refused",
				zap.Int64("participantOffset", messageEvent.ParticipantOffset),
				zap.Stringer("updateId", messageEvent.UpdateID),
				zap.Error(admitErr))
			p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
			droppedMessageCount++
			continue
		}
		if admitErr != nil {
			// SECURITY: fail closed on a mismatch or an RPC failure; the next Run reads the whole transaction again.
			if streamOffset >= transaction.ParticipantOffset {
				panic("canton: committed offset is at or after a refused transaction")
			}
			return 0, fmt.Errorf("canton_data_pump stopped at offset %d: %w", transaction.ParticipantOffset, admitErr)
		}
		admittedMessageEvents = append(admittedMessageEvents, messageEvent)
	}
	if len(admittedMessageEvents)+droppedMessageCount != len(messageEvents) {
		panic("canton: admitted and dropped messages differ from the transaction messages")
	}
	for _, messageEvent := range admittedMessageEvents {
		if err := e.processMessage(ctx, logger, messageEvent, false); err != nil {
			return 0, err
		}
	}
	return droppedMessageCount, nil
}

// moveResumeCursorPastPrunedRange moves the cursor of runID to the participant pruned-up-to offset when the participant
// pruned the resume offset. It keeps the cursor when that offset is unknown or not above the cursor.
func (e *Watcher) moveResumeCursorPastPrunedRange(ctx context.Context, logger *zap.Logger, client cantonclient.CantonClient, runID uint64, streamErr error) {
	if !cantonclient.IsPrunedOffsetError(streamErr) {
		return
	}
	resumeOffset, isSet := e.resumeCursor.storedOffset()
	if !isSet {
		panic("canton: pruned resume offset without a resume cursor")
	}
	prunedUpToInclusive, err := client.GetParticipantPrunedUpToInclusive(ctx)
	if err != nil {
		cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonReadFailed).Inc()
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		logger.Error(prunedOffsetReadFailedMessage,
			zap.Int64("resumeOffset", resumeOffset), zap.NamedError("streamError", streamErr), zap.Error(err))
		return
	}
	if prunedUpToInclusive <= resumeOffset {
		cantonPrunedResumeOffsetKept.WithLabelValues(prunedResumeOffsetKeptReasonNotAboveCursor).Inc()
		p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
		logger.Error(prunedOffsetNotAboveResumeCursorMessage,
			zap.Int64("resumeOffset", resumeOffset), zap.Int64("participantPrunedUpToInclusive", prunedUpToInclusive), zap.Error(streamErr))
		return
	}
	if !e.resumeCursor.advanceForRun(runID, prunedUpToInclusive) {
		return
	}
	skippedOffsetCount := prunedUpToInclusive - resumeOffset
	cantonPrunedResumeOffsetSkips.Inc()
	cantonPrunedResumeSkippedOffsets.Add(float64(skippedOffsetCount))
	p2p.DefaultRegistry.AddErrorCount(vaa.ChainIDCanton, 1)
	logger.Error(prunedResumeRangeSkippedMessage,
		zap.Int64("skippedAfterOffset", resumeOffset),
		zap.Int64("skippedThroughOffset", prunedUpToInclusive),
		zap.Int64("skippedOffsetCount", skippedOffsetCount),
		zap.Error(streamErr))
}

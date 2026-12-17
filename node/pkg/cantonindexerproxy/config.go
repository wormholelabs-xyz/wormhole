package cantonindexerproxy

import (
	"errors"
	"fmt"
	"time"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
)

// wormholeTemplateIDs are the only templates whose events the proxy reads, as package-name references.
// SECURITY: guardianGovernance also witnesses events that are not Wormhole events (for example Amulet transfers and
// transfer preapprovals). The template filter keeps them from the indexer. The participant still returns the nested
// Wormhole exercises (for example Emitter.PublishMessage below NttManager.Transfer), with their node ids.
// The JSON Ledger API of Canton 3.5 and later refuses a package-id reference in a filter.
// The package names are those of canton/core/daml.yaml and of canton/ntt/daml.yaml in the NTT repository.
var wormholeTemplateIDs = []string{
	"#wormhole-core-bridge:Wormhole.Core.State:Emitter",
	"#wormhole-core-bridge:Wormhole.Core.State:CoreState",
	"#wormhole-ntt-manager:Wormhole.Ntt.Manager:NttManager",
}

// Defaults of Limits.
const (
	// DefaultMaxPageLimit is the default and the largest `limit` of one POST /v2/updates.
	DefaultMaxPageLimit = 200
	// DefaultRateLimitPerMinute is the request rate of one client.
	DefaultRateLimitPerMinute = 120
	// DefaultMaxResponseBytes is the largest upstream response that the proxy returns. A ledger-effects page of 200
	// updates can be several MiB.
	DefaultMaxResponseBytes = 16 << 20
	// DefaultMaxConcurrentRequests bounds the upstream requests in progress, and thus the buffered response bytes.
	DefaultMaxConcurrentRequests = 8
	// DefaultUpstreamTimeout bounds one upstream request, including the response body. Wormholescan gives up after 10 s.
	DefaultUpstreamTimeout = 10 * time.Second
)

// Bounds of Limits.
const (
	maxPageLimitBound          = 1000
	maxRateLimitPerMinuteBound = 6000
	minMaxResponseBytes        = 1 << 20
	// maxMaxResponseBytes is the largest read of common.SafeReadN.
	maxMaxResponseBytes        = common.MaxSafeInputSize
	maxConcurrentRequestsBound = 64
	minUpstreamTimeout         = time.Second
	maxUpstreamTimeout         = time.Minute
)

// Limits bound the work of the proxy for its clients.
type Limits struct {
	MaxPageLimit          int
	RateLimitPerMinute    int
	MaxResponseBytes      int64
	MaxConcurrentRequests int
	UpstreamTimeout       time.Duration
}

// DefaultLimits returns the default of each limit.
func DefaultLimits() Limits {
	return Limits{
		MaxPageLimit:          DefaultMaxPageLimit,
		RateLimitPerMinute:    DefaultRateLimitPerMinute,
		MaxResponseBytes:      DefaultMaxResponseBytes,
		MaxConcurrentRequests: DefaultMaxConcurrentRequests,
		UpstreamTimeout:       DefaultUpstreamTimeout,
	}
}

// Check refuses each limit outside its bounds.
func (limits Limits) Check() error {
	if limits.MaxPageLimit < 1 || limits.MaxPageLimit > maxPageLimitBound {
		return fmt.Errorf("max page limit %d is outside [1, %d]", limits.MaxPageLimit, maxPageLimitBound)
	}
	if limits.RateLimitPerMinute < 1 || limits.RateLimitPerMinute > maxRateLimitPerMinuteBound {
		return fmt.Errorf("rate limit %d per minute is outside [1, %d]", limits.RateLimitPerMinute, maxRateLimitPerMinuteBound)
	}
	if limits.MaxResponseBytes < minMaxResponseBytes || limits.MaxResponseBytes > maxMaxResponseBytes {
		return fmt.Errorf("max response bytes %d is outside [%d, %d]", limits.MaxResponseBytes, minMaxResponseBytes, maxMaxResponseBytes)
	}
	if limits.MaxConcurrentRequests < 1 || limits.MaxConcurrentRequests > maxConcurrentRequestsBound {
		return fmt.Errorf("max concurrent requests %d is outside [1, %d]", limits.MaxConcurrentRequests, maxConcurrentRequestsBound)
	}
	if limits.UpstreamTimeout < minUpstreamTimeout || limits.UpstreamTimeout > maxUpstreamTimeout {
		return fmt.Errorf("upstream timeout %s is outside [%s, %s]", limits.UpstreamTimeout, minUpstreamTimeout, maxUpstreamTimeout)
	}
	return nil
}

// Config is the request policy of the proxy.
type Config struct {
	// ReadAsParty is the only party of each upstream read: the guardianGovernance party.
	ReadAsParty     cantonclient.PartyID
	Limits          Limits
	ClientAddresses ClientAddressPolicy
}

// Check refuses an incomplete or invalid configuration.
func (config Config) Check() error {
	if config.ReadAsParty.String() == "" {
		return errors.New("no read-as party")
	}
	if err := config.Limits.Check(); err != nil {
		return err
	}
	return config.ClientAddresses.Check()
}

// streamIdleTimeoutShare is the share of UpstreamTimeout that a client can ask the participant to wait idle.
const streamIdleTimeoutShare = 2

// maxStreamIdleTimeout is the largest stream_idle_timeout_ms of a client: half of UpstreamTimeout.
// The participant answers an idle read only after this wait. A wait near UpstreamTimeout would thus always end in the
// upstream timeout; the other half is for the read itself.
func (limits Limits) maxStreamIdleTimeout() time.Duration {
	return limits.UpstreamTimeout / streamIdleTimeoutShare
}

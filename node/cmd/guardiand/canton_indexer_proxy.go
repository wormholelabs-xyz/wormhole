package guardiand

import (
	"context"
	"crypto/tls"
	"errors"
	"fmt"
	"net"
	"net/http"
	"net/netip"
	"net/url"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/prometheus/client_golang/prometheus/promhttp"
	"github.com/spf13/cobra"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"golang.org/x/oauth2"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/cantonindexerproxy"
)

// Shutdown bounds of canton-indexer-proxy.
const (
	cantonIndexerProxyShutdownTimeout     = 10 * time.Second
	cantonIndexerProxyStatusServerTimeout = 5 * time.Second
)

var (
	cantonIndexerProxyJSONAPI               *string
	cantonIndexerProxyJSONAPICAFile         *string
	cantonIndexerProxyJSONAPIClientCertFile *string
	cantonIndexerProxyJSONAPIClientKeyFile  *string
	cantonIndexerProxyReadAsParty           *string
	cantonIndexerProxyAuthTokenURL          *string
	cantonIndexerProxyAuthClientID          *string
	cantonIndexerProxyAuthAudience          *string
	cantonIndexerProxyListenAddress         *string
	cantonIndexerProxyBehindEdgeProxy       *bool
	cantonIndexerProxyStatusAddress         *string
	cantonIndexerProxyClientAllowlist       *string
	cantonIndexerProxyTrustedProxies        *string
	cantonIndexerProxyMaxPageLimit          *int
	cantonIndexerProxyRateLimitPerMinute    *int
	cantonIndexerProxyMaxResponseBytes      *int64
	cantonIndexerProxyMaxConcurrentRequests *int
	cantonIndexerProxyMaxRangeOffsets       *int64
	cantonIndexerProxyMaxConnections        *int
	cantonIndexerProxyUpstreamTimeout       *time.Duration
	cantonIndexerProxyLogLevel              *string
)

// CantonIndexerProxyCmd serves four read endpoints of the JSON Ledger API of a guardian participant to an indexer, as
// the guardianGovernance party (docs/canton_guardian_operations.md section 7.13).
var CantonIndexerProxyCmd = &cobra.Command{
	Use:   "canton-indexer-proxy",
	Short: "Serve a read-only subset of the Canton JSON Ledger API, as guardianGovernance, to an indexer",
	RunE:  runCantonIndexerProxy,
	Args:  cobra.NoArgs,
}

func init() {
	limits := cantonindexerproxy.DefaultLimits()
	flags := CantonIndexerProxyCmd.Flags()
	cantonIndexerProxyJSONAPI = flags.String("cantonJSONAPI", "", "Base URL of the JSON Ledger API v2 of your participant (https; http only to a loopback IP address)")
	cantonIndexerProxyJSONAPICAFile = flags.String("cantonJSONAPICAFile", "", "Optional PEM CA bundle of the participant server certificate. It replaces the system roots")
	cantonIndexerProxyJSONAPIClientCertFile = flags.String("cantonJSONAPIClientCertFile", "", "Optional PEM client certificate for mutual TLS to the participant")
	cantonIndexerProxyJSONAPIClientKeyFile = flags.String("cantonJSONAPIClientKeyFile", "", "PEM private key of --cantonJSONAPIClientCertFile")
	cantonIndexerProxyReadAsParty = flags.String("cantonReadAsParty", "", "guardianGovernance party id to read as (<hint>::1220<64 lowercase hex>)")
	cantonIndexerProxyAuthTokenURL = flags.String("cantonAuthTokenURL", "", "OAuth2 token endpoint (https only); the client secret is read from GUARDIAND_CANTONAUTHCLIENTSECRET")
	cantonIndexerProxyAuthClientID = flags.String("cantonAuthClientID", "", "OAuth2 client id of the proxy ledger user. The user must have only CanReadAs for guardianGovernance")
	cantonIndexerProxyAuthAudience = flags.String("cantonAuthAudience", "", "Optional OAuth2 audience: the Ledger API target audience of the participant")
	cantonIndexerProxyListenAddress = flags.String("listenAddress", "127.0.0.1:7601", "HTTP listen address of the proxy (host:port). A non-loopback address needs --behindEdgeProxy")
	cantonIndexerProxyBehindEdgeProxy = flags.Bool("behindEdgeProxy", false, "Admit a non-loopback --listenAddress. Set it only behind an edge proxy that ends TLS")
	cantonIndexerProxyStatusAddress = flags.String("statusAddr", "127.0.0.1:6062", "Listen address of /metrics (host:port); empty disables it. Do not expose it through the edge proxy")
	cantonIndexerProxyClientAllowlist = flags.String("clientAllowlist", "", "Comma-separated CIDR prefixes or addresses of the indexer clients")
	cantonIndexerProxyTrustedProxies = flags.String("trustedProxies", "", "Comma-separated CIDR prefixes or addresses of the edge proxies whose X-Forwarded-For the proxy reads")
	cantonIndexerProxyMaxPageLimit = flags.Int("maxPageLimit", limits.MaxPageLimit, "Largest limit of one POST /v2/updates; also the limit of a request without one")
	cantonIndexerProxyRateLimitPerMinute = flags.Int("rateLimitPerMinute", limits.RateLimitPerMinute, "Requests per minute of each client address")
	cantonIndexerProxyMaxResponseBytes = flags.Int64("maxResponseBytes", limits.MaxResponseBytes, "Largest participant answer that the proxy returns")
	cantonIndexerProxyMaxConcurrentRequests = flags.Int("maxConcurrentRequests", limits.MaxConcurrentRequests, "Largest number of upstream requests in progress")
	cantonIndexerProxyMaxRangeOffsets = flags.Int64("maxRangeOffsets", limits.MaxRangeOffsets, "Largest endInclusive - beginExclusive of one POST /v2/updates")
	cantonIndexerProxyMaxConnections = flags.Int("maxConnections", limits.MaxConnections, "Largest number of open client connections; above it, a new connection is closed")
	cantonIndexerProxyUpstreamTimeout = flags.Duration("upstreamTimeout", limits.UpstreamTimeout, "Time limit of one upstream request")
	cantonIndexerProxyLogLevel = flags.String("logLevel", "info", "Log level of zap: debug, info, warn, error, dpanic, panic or fatal")
	for _, requiredFlag := range []string{"cantonJSONAPI", "cantonReadAsParty", "clientAllowlist"} {
		if err := CantonIndexerProxyCmd.MarkFlagRequired(requiredFlag); err != nil {
			panic(err)
		}
	}
}

// cantonIndexerProxyFlags are the raw inputs of canton-indexer-proxy.
type cantonIndexerProxyFlags struct {
	jsonAPI               string
	jsonAPICAFile         string
	jsonAPIClientCertFile string
	jsonAPIClientKeyFile  string
	readAsParty           string
	oauth                 cantonOAuthFlags
	listenAddress         string
	behindEdgeProxy       bool
	statusAddress         string
	clientAllowlist       string
	trustedProxies        string
	limits                cantonindexerproxy.Limits
	logLevel              string
}

// cantonIndexerProxyConfig is the checked configuration. statusAddress is empty when /metrics is off.
type cantonIndexerProxyConfig struct {
	upstreamBaseURL        *url.URL
	upstreamTLS            *tls.Config
	oauthClientCredentials *cantonclient.OAuthClientCredentials
	proxy                  cantonindexerproxy.Config
	listenAddress          string
	statusAddress          string
	logLevel               zapcore.Level
}

// parseCantonIndexerProxyFlags fails closed on each invalid or inconsistent input.
func parseCantonIndexerProxyFlags(flags cantonIndexerProxyFlags) (cantonIndexerProxyConfig, error) {
	upstreamBaseURL, err := cantonindexerproxy.ParseUpstreamBaseURL(flags.jsonAPI)
	if err != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--cantonJSONAPI: %w", err)
	}
	upstreamIsHTTPS := upstreamBaseURL.Scheme == "https"
	var upstreamTLS *tls.Config
	if upstreamIsHTTPS {
		upstreamTLS, err = cantonindexerproxy.NewUpstreamTLSConfig(flags.jsonAPICAFile, flags.jsonAPIClientCertFile, flags.jsonAPIClientKeyFile)
		if err != nil {
			return cantonIndexerProxyConfig{}, fmt.Errorf("--cantonJSONAPI TLS: %w", err)
		}
	} else if flags.jsonAPICAFile != "" || flags.jsonAPIClientCertFile != "" || flags.jsonAPIClientKeyFile != "" {
		return cantonIndexerProxyConfig{}, errors.New("the --cantonJSONAPI TLS files need an https --cantonJSONAPI")
	}
	readAsParty, err := cantonclient.ParsePartyID(flags.readAsParty)
	if err != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--cantonReadAsParty: %w", err)
	}
	oauthSet := flags.oauth.tokenURL != "" || flags.oauth.clientID != "" || flags.oauth.clientSecret != "" || flags.oauth.audience != ""
	if oauthSet && !upstreamIsHTTPS {
		return cantonIndexerProxyConfig{}, errors.New("OAuth needs an https --cantonJSONAPI")
	}
	oauthClientCredentials, err := parseCantonOAuthClientCredentials(flags.oauth, false)
	if err != nil {
		return cantonIndexerProxyConfig{}, err
	}
	if listenErr := checkCantonIndexerProxyListenAddress(flags.listenAddress, flags.behindEdgeProxy); listenErr != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--listenAddress %q: %w", flags.listenAddress, listenErr)
	}
	if flags.statusAddress != "" {
		if statusAddressErr := checkHostPortAddress(flags.statusAddress); statusAddressErr != nil {
			return cantonIndexerProxyConfig{}, fmt.Errorf("--statusAddr %q: %w", flags.statusAddress, statusAddressErr)
		}
		if flags.statusAddress == flags.listenAddress {
			return cantonIndexerProxyConfig{}, errors.New("--statusAddr must differ from --listenAddress")
		}
	}
	allowlist, err := cantonindexerproxy.ParsePrefixList(flags.clientAllowlist)
	if err != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--clientAllowlist: %w", err)
	}
	trustedProxies, err := cantonindexerproxy.ParsePrefixList(flags.trustedProxies)
	if err != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--trustedProxies: %w", err)
	}
	proxyConfig := cantonindexerproxy.Config{
		ReadAsParty:     readAsParty,
		Limits:          flags.limits,
		ClientAddresses: cantonindexerproxy.ClientAddressPolicy{Allowlist: allowlist, TrustedProxies: trustedProxies},
	}
	if checkErr := proxyConfig.Check(); checkErr != nil {
		return cantonIndexerProxyConfig{}, checkErr
	}
	logLevel, err := zapcore.ParseLevel(flags.logLevel)
	if err != nil {
		return cantonIndexerProxyConfig{}, fmt.Errorf("--logLevel: %w", err)
	}
	return cantonIndexerProxyConfig{
		upstreamBaseURL:        upstreamBaseURL,
		upstreamTLS:            upstreamTLS,
		oauthClientCredentials: oauthClientCredentials,
		proxy:                  proxyConfig,
		listenAddress:          flags.listenAddress,
		statusAddress:          flags.statusAddress,
		logLevel:               logLevel,
	}, nil
}

// checkCantonIndexerProxyListenAddress admits a loopback IP address, or any address behind an edge proxy.
// SECURITY: the proxy serves plain HTTP. An edge proxy ends TLS and applies its own limits in front of it.
func checkCantonIndexerProxyListenAddress(listenAddress string, behindEdgeProxy bool) error {
	if err := checkHostPortAddress(listenAddress); err != nil {
		return err
	}
	if behindEdgeProxy {
		return nil
	}
	host, _, err := net.SplitHostPort(listenAddress)
	if err != nil {
		return err
	}
	address, err := netip.ParseAddr(host)
	if err != nil || !address.IsLoopback() {
		return errors.New("not a loopback IP address; set --behindEdgeProxy behind an edge proxy that ends TLS")
	}
	return nil
}

// newCantonIndexerProxyLoggerConfig is the production configuration of zap without sampling.
// Each request line has the same message, so the sampler of the production configuration would drop all but the first
// 100 lines of each second and each 100th line after them. The operations guide promises one line for each request.
func newCantonIndexerProxyLoggerConfig(logLevel zapcore.Level) zap.Config {
	loggerConfig := zap.NewProductionConfig()
	loggerConfig.Level = zap.NewAtomicLevelAt(logLevel)
	loggerConfig.Sampling = nil
	return loggerConfig
}

func runCantonIndexerProxy(cmd *cobra.Command, _ []string) error {
	config, err := parseCantonIndexerProxyFlags(cantonIndexerProxyFlags{
		jsonAPI:               *cantonIndexerProxyJSONAPI,
		jsonAPICAFile:         *cantonIndexerProxyJSONAPICAFile,
		jsonAPIClientCertFile: *cantonIndexerProxyJSONAPIClientCertFile,
		jsonAPIClientKeyFile:  *cantonIndexerProxyJSONAPIClientKeyFile,
		readAsParty:           *cantonIndexerProxyReadAsParty,
		oauth: cantonOAuthFlags{
			tokenURL:     *cantonIndexerProxyAuthTokenURL,
			clientID:     *cantonIndexerProxyAuthClientID,
			clientSecret: os.Getenv("GUARDIAND_CANTONAUTHCLIENTSECRET"),
			audience:     *cantonIndexerProxyAuthAudience,
		},
		listenAddress:   *cantonIndexerProxyListenAddress,
		behindEdgeProxy: *cantonIndexerProxyBehindEdgeProxy,
		statusAddress:   *cantonIndexerProxyStatusAddress,
		clientAllowlist: *cantonIndexerProxyClientAllowlist,
		trustedProxies:  *cantonIndexerProxyTrustedProxies,
		limits: cantonindexerproxy.Limits{
			MaxPageLimit:          *cantonIndexerProxyMaxPageLimit,
			RateLimitPerMinute:    *cantonIndexerProxyRateLimitPerMinute,
			MaxResponseBytes:      *cantonIndexerProxyMaxResponseBytes,
			MaxConcurrentRequests: *cantonIndexerProxyMaxConcurrentRequests,
			MaxRangeOffsets:       *cantonIndexerProxyMaxRangeOffsets,
			MaxConnections:        *cantonIndexerProxyMaxConnections,
			UpstreamTimeout:       *cantonIndexerProxyUpstreamTimeout,
		},
		logLevel: *cantonIndexerProxyLogLevel,
	})
	if err != nil {
		return err
	}
	logger, err := newCantonIndexerProxyLoggerConfig(config.logLevel).Build()
	if err != nil {
		return err
	}
	defer func() { _ = logger.Sync() }()

	ctx, stopOnSignal := signal.NotifyContext(cmd.Context(), syscall.SIGINT, syscall.SIGTERM)
	defer stopOnSignal()

	upstreamConfig := cantonindexerproxy.UpstreamConfig{BaseURL: config.upstreamBaseURL, TLSConfig: config.upstreamTLS}
	if config.oauthClientCredentials != nil {
		credentials := *config.oauthClientCredentials
		upstreamConfig.Tokens = cantonindexerproxy.NewOAuthBearerTokenSource(func() oauth2.TokenSource {
			return cantonclient.NewOAuthTokenSource(ctx, credentials)
		})
	}
	handler, err := cantonindexerproxy.NewHandler(config.proxy, upstreamConfig, logger)
	if err != nil {
		return err
	}

	listener, err := (&net.ListenConfig{}).Listen(ctx, "tcp", config.listenAddress)
	if err != nil {
		return fmt.Errorf("--listenAddress: %w", err)
	}
	var statusListener net.Listener
	if config.statusAddress != "" {
		statusListener, err = (&net.ListenConfig{}).Listen(ctx, "tcp", config.statusAddress)
		if err != nil {
			_ = listener.Close()
			return fmt.Errorf("--statusAddr: %w", err)
		}
	}
	logger.Info("canton indexer proxy starting",
		zap.String("cantonJSONAPI", config.upstreamBaseURL.String()),
		zap.String("readAsParty", config.proxy.ReadAsParty.String()),
		zap.String("listenAddress", listener.Addr().String()),
		zap.Int("maxPageLimit", config.proxy.Limits.MaxPageLimit),
		zap.Int("rateLimitPerMinute", config.proxy.Limits.RateLimitPerMinute),
		zap.Int("maxConcurrentRequests", config.proxy.Limits.MaxConcurrentRequests),
		zap.Int64("maxRangeOffsets", config.proxy.Limits.MaxRangeOffsets),
		zap.Int("maxConnections", config.proxy.Limits.MaxConnections),
		zap.Bool("upstreamOAuth", config.oauthClientCredentials != nil),
	)
	return serveCantonIndexerProxy(ctx, handler, listener, statusListener, logger)
}

// serveCantonIndexerProxy runs the proxy server and the status server until ctx ends or one of them fails, then shuts
// them down within cantonIndexerProxyShutdownTimeout. statusListener is nil when /metrics is off.
func serveCantonIndexerProxy(ctx context.Context, handler *cantonindexerproxy.Handler, listener net.Listener, statusListener net.Listener, logger *zap.Logger) error {
	proxyServer := cantonindexerproxy.NewHTTPServer(handler)
	var statusServer *http.Server
	if statusListener != nil {
		statusRouter := http.NewServeMux()
		statusRouter.Handle("/metrics", promhttp.HandlerFor(handler.MetricsRegistry(), promhttp.HandlerOpts{}))
		statusServer = &http.Server{
			Handler:           statusRouter,
			ReadHeaderTimeout: cantonIndexerProxyStatusServerTimeout,
			ReadTimeout:       cantonIndexerProxyStatusServerTimeout,
			WriteTimeout:      cantonIndexerProxyStatusServerTimeout,
		}
	}
	const componentCount = 2
	componentFailures := make(chan error, componentCount)
	go func() {
		if serveErr := proxyServer.Serve(handler.LimitConnections(listener)); !errors.Is(serveErr, http.ErrServerClosed) {
			componentFailures <- fmt.Errorf("proxy server: %w", serveErr) //nolint:channelcheck // capacity componentCount, one send per component
		}
	}()
	if statusServer != nil {
		go func() {
			if serveErr := statusServer.Serve(statusListener); !errors.Is(serveErr, http.ErrServerClosed) {
				componentFailures <- fmt.Errorf("status server: %w", serveErr) //nolint:channelcheck // capacity componentCount, one send per component
			}
		}()
	}

	var componentErr error
	select {
	case <-ctx.Done():
		logger.Info("canton indexer proxy shutting down")
	case componentErr = <-componentFailures:
		logger.Error("canton indexer proxy component failed", zap.Error(componentErr))
	}
	shutdownCtx, cancelShutdown := context.WithTimeout(context.WithoutCancel(ctx), cantonIndexerProxyShutdownTimeout)
	defer cancelShutdown()
	if err := proxyServer.Shutdown(shutdownCtx); err != nil {
		logger.Warn("proxy server shutdown", zap.Error(err))
	}
	if statusServer != nil {
		if err := statusServer.Shutdown(shutdownCtx); err != nil {
			logger.Warn("status server shutdown", zap.Error(err))
		}
	}
	return componentErr
}

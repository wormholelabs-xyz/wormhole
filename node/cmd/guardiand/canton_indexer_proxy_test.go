package guardiand

import (
	"context"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"

	"github.com/certusone/wormhole/node/pkg/cantonindexerproxy"
	"github.com/certusone/wormhole/node/pkg/common"
)

func validCantonIndexerProxyFlags() cantonIndexerProxyFlags {
	return cantonIndexerProxyFlags{
		jsonAPI:         "https://participant.internal:7575",
		readAsParty:     listedRegistrar,
		listenAddress:   "127.0.0.1:7601",
		statusAddress:   "127.0.0.1:6062",
		clientAllowlist: "203.0.113.0/28",
		limits:          cantonindexerproxy.DefaultLimits(),
		logLevel:        "info",
	}
}

func TestParseCantonIndexerProxyFlags(t *testing.T) {
	fullOAuth := cantonOAuthFlags{tokenURL: "https://idp.example/token", clientID: "cid", clientSecret: "sec"}
	testCases := []struct {
		name                 string
		mutate               func(flags *cantonIndexerProxyFlags)
		expectedErrorMessage string
		expectOAuth          bool
	}{
		{name: "defaults", mutate: func(*cantonIndexerProxyFlags) {}},
		{name: "OAuth", mutate: func(flags *cantonIndexerProxyFlags) { flags.oauth = fullOAuth }, expectOAuth: true},
		{name: "loopback http upstream", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPI = "http://127.0.0.1:7575" }},
		{name: "upstream path prefix", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPI = "https://participant.internal/ledger" }},
		{name: "behind an edge proxy", mutate: func(flags *cantonIndexerProxyFlags) {
			flags.listenAddress = "0.0.0.0:7601"
			flags.behindEdgeProxy = true
			flags.trustedProxies = "10.1.0.0/16"
		}},
		{name: "status server off", mutate: func(flags *cantonIndexerProxyFlags) { flags.statusAddress = "" }},

		{name: "no upstream", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPI = "" }, expectedErrorMessage: "--cantonJSONAPI"},
		{name: "remote http upstream", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPI = "http://participant.internal:7575" }, expectedErrorMessage: "loopback"},
		{name: "TLS files for http", mutate: func(flags *cantonIndexerProxyFlags) {
			flags.jsonAPI = "http://127.0.0.1:7575"
			flags.jsonAPICAFile = "/ca.pem"
		}, expectedErrorMessage: "need an https"},
		{name: "missing CA file", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPICAFile = "/missing/ca.pem" }, expectedErrorMessage: "CA file"},
		{name: "certificate without key", mutate: func(flags *cantonIndexerProxyFlags) { flags.jsonAPIClientCertFile = "/cert.pem" }, expectedErrorMessage: "together"},
		{name: "OAuth to http", mutate: func(flags *cantonIndexerProxyFlags) {
			flags.jsonAPI = "http://127.0.0.1:7575"
			flags.oauth = fullOAuth
		}, expectedErrorMessage: "OAuth needs an https"},
		{name: "partial OAuth", mutate: func(flags *cantonIndexerProxyFlags) {
			flags.oauth = cantonOAuthFlags{tokenURL: "https://idp.example/token"}
		}, expectedErrorMessage: "must all be set together"},
		{name: "empty read party", mutate: func(flags *cantonIndexerProxyFlags) { flags.readAsParty = "" }, expectedErrorMessage: "--cantonReadAsParty"},
		{name: "public listen address", mutate: func(flags *cantonIndexerProxyFlags) { flags.listenAddress = "0.0.0.0:7601" }, expectedErrorMessage: "--behindEdgeProxy"},
		{name: "listen host name", mutate: func(flags *cantonIndexerProxyFlags) { flags.listenAddress = "localhost:7601" }, expectedErrorMessage: "not a loopback IP address"},
		{name: "listen without port", mutate: func(flags *cantonIndexerProxyFlags) { flags.listenAddress = "127.0.0.1" }, expectedErrorMessage: "--listenAddress"},
		{name: "status equals listen", mutate: func(flags *cantonIndexerProxyFlags) { flags.statusAddress = flags.listenAddress }, expectedErrorMessage: "must differ"},
		{name: "empty allowlist", mutate: func(flags *cantonIndexerProxyFlags) { flags.clientAllowlist = "" }, expectedErrorMessage: "allowlist is empty"},
		{name: "allowlist with host bits", mutate: func(flags *cantonIndexerProxyFlags) { flags.clientAllowlist = "203.0.113.1/28" }, expectedErrorMessage: "--clientAllowlist"},
		{name: "trusted proxy name", mutate: func(flags *cantonIndexerProxyFlags) { flags.trustedProxies = "edge.example" }, expectedErrorMessage: "--trustedProxies"},
		{name: "page limit too high", mutate: func(flags *cantonIndexerProxyFlags) { flags.limits.MaxPageLimit = 100000 }, expectedErrorMessage: "max page limit"},
		{name: "range cap too high", mutate: func(flags *cantonIndexerProxyFlags) { flags.limits.MaxRangeOffsets = 10_000_000 }, expectedErrorMessage: "max range offsets"},
		{name: "connections below requests", mutate: func(flags *cantonIndexerProxyFlags) { flags.limits.MaxConnections = 1 }, expectedErrorMessage: "max connections"},
		{name: "bad log level", mutate: func(flags *cantonIndexerProxyFlags) { flags.logLevel = "verbose" }, expectedErrorMessage: "--logLevel"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			flags := validCantonIndexerProxyFlags()
			testCase.mutate(&flags)
			config, err := parseCantonIndexerProxyFlags(flags)
			if testCase.expectedErrorMessage != "" {
				require.ErrorContains(t, err, testCase.expectedErrorMessage)
				return
			}
			require.NoError(t, err)
			require.Equal(t, testCase.expectOAuth, config.oauthClientCredentials != nil)
			require.Equal(t, listedRegistrar, config.proxy.ReadAsParty.String())
			require.Equal(t, config.upstreamBaseURL.Scheme == "https", config.upstreamTLS != nil)
		})
	}
}

// Each request line has the same message, so a sampler would drop request lines above 100 per second.
func TestCantonIndexerProxyLoggerWritesEachRequestLine(t *testing.T) {
	loggerConfig := newCantonIndexerProxyLoggerConfig(zapcore.WarnLevel)
	require.Nil(t, loggerConfig.Sampling)
	require.Equal(t, zapcore.WarnLevel, loggerConfig.Level.Level())
	require.Equal(t, "json", loggerConfig.Encoding)
	_, err := loggerConfig.Build()
	require.NoError(t, err)
}

func TestServeCantonIndexerProxy(t *testing.T) {
	participant := httptest.NewServer(http.HandlerFunc(func(writer http.ResponseWriter, request *http.Request) {
		if request.URL.Path != cantonindexerproxy.RoutePathLedgerEnd {
			writer.WriteHeader(http.StatusNotFound)
			return
		}
		writer.Header().Set("Content-Type", "application/json")
		_, _ = io.WriteString(writer, `{"offset":42}`)
	}))
	t.Cleanup(participant.Close)
	flags := validCantonIndexerProxyFlags()
	flags.jsonAPI = participant.URL
	flags.clientAllowlist = "127.0.0.1"
	config, err := parseCantonIndexerProxyFlags(flags)
	require.NoError(t, err)
	handler, err := cantonindexerproxy.NewHandler(config.proxy, cantonindexerproxy.UpstreamConfig{BaseURL: config.upstreamBaseURL}, zap.NewNop())
	require.NoError(t, err)

	listener, err := (&net.ListenConfig{}).Listen(t.Context(), "tcp", "127.0.0.1:0")
	require.NoError(t, err)
	statusListener, err := (&net.ListenConfig{}).Listen(t.Context(), "tcp", "127.0.0.1:0")
	require.NoError(t, err)
	ctx, cancel := context.WithCancel(t.Context())
	served := make(chan error, 1)
	go func() {
		served <- serveCantonIndexerProxy(ctx, handler, listener, statusListener, zap.NewNop()) //nolint:channelcheck // capacity 1, one send
	}()

	client := &http.Client{Timeout: 5 * time.Second}
	get := func(url string) (int, string) {
		request, requestErr := http.NewRequestWithContext(t.Context(), http.MethodGet, url, nil)
		require.NoError(t, requestErr)
		response, getErr := client.Do(request)
		require.NoError(t, getErr)
		defer response.Body.Close()
		body, readErr := common.SafeRead(response.Body)
		require.NoError(t, readErr)
		return response.StatusCode, string(body)
	}
	status, body := get("http://" + listener.Addr().String() + cantonindexerproxy.RoutePathLedgerEnd)
	require.Equal(t, http.StatusOK, status)
	require.Equal(t, `{"offset":42}`, body)
	status, _ = get("http://" + listener.Addr().String() + "/v2/users")
	require.Equal(t, http.StatusNotFound, status)
	status, body = get("http://" + statusListener.Addr().String() + "/metrics")
	require.Equal(t, http.StatusOK, status)
	require.True(t, strings.Contains(body, `wormhole_canton_indexer_proxy_requests_total{route="ledger_end",status="200"} 1`), body)
	// The proxy server serves through the connection cap.
	require.True(t, strings.Contains(body, "wormhole_canton_indexer_proxy_open_connections 1"), body)
	require.True(t, strings.Contains(body, "wormhole_canton_indexer_proxy_refused_connections_total 0"), body)

	cancel()
	select {
	case err := <-served:
		require.NoError(t, err)
	case <-time.After(cantonIndexerProxyShutdownTimeout + time.Second):
		t.Fatal("the proxy did not stop")
	}
}

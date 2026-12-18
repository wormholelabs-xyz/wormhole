package cantonindexerproxy

import (
	"context"
	"crypto/tls"
	"encoding/json"
	"fmt"
	"io"
	"math"
	"net/http"
	"net/http/httptest"
	"net/netip"
	"net/url"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
	"go.uber.org/zap/zaptest/observer"
	"golang.org/x/oauth2"

	"github.com/certusone/wormhole/node/pkg/cantonclient"
	"github.com/certusone/wormhole/node/pkg/common"
)

const (
	testReadAsParty   = "guardianGovernance::1220a4d7463bd34b2ba3704401b48ab41d8f88cdcbe512fc1ef071aad97fef106161"
	testOtherParty    = "intruder::1220b4d7463bd34b2ba3704401b48ab41d8f88cdcbe512fc1ef071aad97fef106161"
	testUpdateID      = "1220195c11b38d65f1d1428cf803ab525f70bd93cb78a794577f66057d562ae0c553"
	testClientAddress = "10.0.0.5:41000"
	testProxyToken    = "proxy-token-1"
	testClientToken   = "client-token-must-not-reach-upstream"
	testLedgerEndBody = `{"offset":1500}`
	testParticipantID = `{"participantId":"PAR::participant1::1220aa"}`
	testUpdatesBody   = `[{"update":{"OffsetCheckpoint":{"value":{"offset":1500,"synchronizerTimes":[]}}}}]`
	testUpdateBody    = `{"update":{"Transaction":{"value":{"updateId":"1220195c11b38d65f1d1428cf803ab525f70bd93cb78a794577f66057d562ae0c553"}}}}`
)

// recordedRequest is one request that the fake participant received.
type recordedRequest struct {
	method        string
	path          string
	query         url.Values
	authorization string
	contentType   string
	body          string
}

// fakeParticipant is a JSON Ledger API that records each request and answers with respond.
type fakeParticipant struct {
	server   *httptest.Server
	mutex    sync.Mutex
	requests []recordedRequest
	respond  func(writer http.ResponseWriter, request *http.Request)
}

func newFakeParticipant(t *testing.T, respond func(writer http.ResponseWriter, request *http.Request)) *fakeParticipant {
	t.Helper()
	participant := &fakeParticipant{respond: respond}
	if participant.respond == nil {
		participant.respond = answerLikeAParticipant
	}
	participant.server = httptest.NewServer(http.HandlerFunc(func(writer http.ResponseWriter, request *http.Request) {
		body, err := common.SafeRead(request.Body)
		if err != nil {
			panic(err)
		}
		participant.mutex.Lock()
		participant.requests = append(participant.requests, recordedRequest{
			method:        request.Method,
			path:          request.URL.Path,
			query:         request.URL.Query(),
			authorization: request.Header.Get("Authorization"),
			contentType:   request.Header.Get("Content-Type"),
			body:          string(body),
		})
		participant.mutex.Unlock()
		participant.respond(writer, request)
	}))
	t.Cleanup(participant.server.Close)
	return participant
}

func (participant *fakeParticipant) recorded() []recordedRequest {
	participant.mutex.Lock()
	defer participant.mutex.Unlock()
	return append([]recordedRequest(nil), participant.requests...)
}

func answerLikeAParticipant(writer http.ResponseWriter, request *http.Request) {
	writer.Header().Set("Content-Type", "application/json")
	switch request.URL.Path {
	case RoutePathLedgerEnd:
		_, _ = io.WriteString(writer, testLedgerEndBody)
	case RoutePathParticipantID:
		_, _ = io.WriteString(writer, testParticipantID)
	case RoutePathUpdates:
		_, _ = io.WriteString(writer, testUpdatesBody)
	case RoutePathUpdateByID:
		_, _ = io.WriteString(writer, testUpdateBody)
	default:
		writer.WriteHeader(http.StatusNotFound)
	}
}

// fakeTokens returns tokens in order; a discard of the current token moves to the next one.
// With keepToken, a discard keeps the current token, as a source inside tokenReplaceMinInterval does.
type fakeTokens struct {
	mutex     sync.Mutex
	tokens    []string
	index     int
	discarded []string
	keepToken bool
}

func (tokens *fakeTokens) BearerToken(context.Context) (string, error) {
	tokens.mutex.Lock()
	defer tokens.mutex.Unlock()
	if tokens.index >= len(tokens.tokens) {
		return "", fmt.Errorf("no token left")
	}
	return tokens.tokens[tokens.index], nil
}

func (tokens *fakeTokens) DiscardToken(token string) bool {
	tokens.mutex.Lock()
	defer tokens.mutex.Unlock()
	tokens.discarded = append(tokens.discarded, token)
	if tokens.keepToken {
		return false
	}
	if tokens.index < len(tokens.tokens) && tokens.tokens[tokens.index] == token {
		tokens.index++
	}
	return true
}

func testConfig(t *testing.T) Config {
	t.Helper()
	readAsParty, err := cantonclient.ParsePartyID(testReadAsParty)
	require.NoError(t, err)
	return Config{
		ReadAsParty: readAsParty,
		Limits:      DefaultLimits(),
		ClientAddresses: ClientAddressPolicy{
			Allowlist:      []netip.Prefix{netip.MustParsePrefix("10.0.0.0/24")},
			TrustedProxies: []netip.Prefix{netip.MustParsePrefix("127.0.0.1/32")},
		},
	}
}

type testProxy struct {
	handler     *Handler
	participant *fakeParticipant
	tokens      *fakeTokens
	logs        *observer.ObservedLogs
}

func newTestProxy(t *testing.T, mutate func(config *Config), respond func(http.ResponseWriter, *http.Request)) testProxy {
	t.Helper()
	config := testConfig(t)
	if mutate != nil {
		mutate(&config)
	}
	participant := newFakeParticipant(t, respond)
	baseURL, err := ParseUpstreamBaseURL(participant.server.URL)
	require.NoError(t, err)
	tokens := &fakeTokens{tokens: []string{testProxyToken, "proxy-token-2", "proxy-token-3"}}
	core, logs := observer.New(zapcore.DebugLevel)
	handler, err := NewHandler(config, UpstreamConfig{BaseURL: baseURL, Tokens: tokens}, zap.New(core))
	require.NoError(t, err)
	return testProxy{handler: handler, participant: participant, tokens: tokens, logs: logs}
}

// call sends one client request with a client token, from testClientAddress.
func (proxy testProxy) call(method string, target string, body string) *httptest.ResponseRecorder {
	return proxy.callFrom(testClientAddress, method, target, body, nil)
}

func (proxy testProxy) callFrom(remoteAddress string, method string, target string, body string, header http.Header) *httptest.ResponseRecorder {
	var bodyReader io.Reader
	if body != "" {
		bodyReader = strings.NewReader(body)
	}
	request := httptest.NewRequestWithContext(context.Background(), method, target, bodyReader)
	request.RemoteAddr = remoteAddress
	request.Header.Set("Authorization", "Bearer "+testClientToken)
	if body != "" {
		request.Header.Set("Content-Type", "application/json")
	}
	for name, values := range header {
		request.Header[name] = values
	}
	recorder := httptest.NewRecorder()
	proxy.handler.ServeHTTP(recorder, request)
	return recorder
}

// clientUpdateFormat is the update format that the Wormholescan clients send.
func clientUpdateFormatJSON(parties ...string) string {
	filters := make([]string, 0, len(parties))
	for _, party := range parties {
		filters = append(filters, fmt.Sprintf(`%q: {"cumulative": [{"identifierFilter": {"WildcardFilter": {"value": {"includeCreatedEventBlob": false}}}}]}`, party))
	}
	return `{"includeTransactions": {"eventFormat": {"filtersByParty": {` + strings.Join(filters, ",") +
		`}, "verbose": true}, "transactionShape": "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}`
}

func clientUpdatesBody(beginExclusive int64, endInclusive int64) string {
	return fmt.Sprintf(`{"beginExclusive": %d, "endInclusive": %d, "updateFormat": %s}`, beginExclusive, endInclusive, clientUpdateFormatJSON(testReadAsParty))
}

func clientUpdateByIDBody(updateID string) string {
	return fmt.Sprintf(`{"updateId": %q, "updateFormat": %s}`, updateID, clientUpdateFormatJSON(testReadAsParty))
}

// expectedUpdateFormat is the update format of each upstream read. The client sends a wildcard filter (see
// clientUpdateFormatJSON); the proxy always sends the Wormhole template filter instead.
const expectedUpdateFormat = `{"includeTransactions":{"eventFormat":{"filtersByParty":{"` + testReadAsParty +
	`":{"cumulative":[` +
	`{"identifierFilter":{"TemplateFilter":{"value":{"templateId":"#wormhole-core-bridge:Wormhole.Core.State:Emitter","includeCreatedEventBlob":false}}}},` +
	`{"identifierFilter":{"TemplateFilter":{"value":{"templateId":"#wormhole-core-bridge:Wormhole.Core.State:CoreState","includeCreatedEventBlob":false}}}},` +
	`{"identifierFilter":{"TemplateFilter":{"value":{"templateId":"#wormhole-ntt-manager:Wormhole.Ntt.Manager:NttManager","includeCreatedEventBlob":false}}}}` +
	`]}},"verbose":true},"transactionShape":"TRANSACTION_SHAPE_LEDGER_EFFECTS"}}`

func decodeProxyError(t *testing.T, recorder *httptest.ResponseRecorder) proxyErrorBody {
	t.Helper()
	var body proxyErrorBody
	require.NoError(t, json.Unmarshal(recorder.Body.Bytes(), &body), recorder.Body.String())
	require.Equal(t, recorder.Header().Get(requestIDHeaderName), body.CorrelationID)
	return body
}

func TestGetRoutesReturnTheParticipantAnswerUnchanged(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	for path, expectedBody := range map[string]string{RoutePathLedgerEnd: testLedgerEndBody, RoutePathParticipantID: testParticipantID} {
		recorder := proxy.call(http.MethodGet, path, "")
		require.Equal(t, http.StatusOK, recorder.Code, path)
		require.Equal(t, expectedBody, recorder.Body.String(), path)
		require.Equal(t, "application/json", recorder.Header().Get("Content-Type"))
		require.Equal(t, "no-store", recorder.Header().Get("Cache-Control"))
	}
	requests := proxy.participant.recorded()
	require.Len(t, requests, 2)
	for _, request := range requests {
		require.Equal(t, http.MethodGet, request.method)
		require.Empty(t, request.query)
		require.Empty(t, request.body)
		require.Equal(t, "Bearer "+testProxyToken, request.authorization, "the proxy sends its own token, never the client token")
	}
}

func TestUpdatesRequestIsWrittenByTheProxy(t *testing.T) {
	testCases := []struct {
		name          string
		target        string
		expectedQuery url.Values
	}{
		{name: "default limit", target: RoutePathUpdates, expectedQuery: url.Values{"limit": {"200"}}},
		{name: "client limit and idle timeout", target: RoutePathUpdates + "?limit=50&stream_idle_timeout_ms=2000",
			expectedQuery: url.Values{"limit": {"50"}, "stream_idle_timeout_ms": {"2000"}}},
		{name: "largest limit", target: RoutePathUpdates + "?limit=200", expectedQuery: url.Values{"limit": {"200"}}},
		{name: "largest idle timeout", target: RoutePathUpdates + "?stream_idle_timeout_ms=5000",
			expectedQuery: url.Values{"limit": {"200"}, "stream_idle_timeout_ms": {"5000"}}},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			proxy := newTestProxy(t, nil, nil)
			// The client asks for created event blobs; the proxy sends its own filter.
			clientBody := strings.Replace(clientUpdatesBody(1000, 1500), `"includeCreatedEventBlob": false`, `"includeCreatedEventBlob": true`, 1)
			recorder := proxy.call(http.MethodPost, testCase.target, clientBody)
			require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
			require.Equal(t, testUpdatesBody, recorder.Body.String())
			requests := proxy.participant.recorded()
			require.Len(t, requests, 1)
			require.Equal(t, http.MethodPost, requests[0].method)
			require.Equal(t, RoutePathUpdates, requests[0].path)
			require.Equal(t, testCase.expectedQuery, requests[0].query)
			require.Equal(t, "application/json", requests[0].contentType)
			require.Equal(t, "Bearer "+testProxyToken, requests[0].authorization)
			require.JSONEq(t, `{"beginExclusive":1000,"endInclusive":1500,"updateFormat":`+expectedUpdateFormat+`}`, requests[0].body)
		})
	}
}

// The participant answers an empty range with [] (LocalNet, 2026-12-17). An indexer at the ledger end sends this range.
func TestAnEmptyRangeReachesTheParticipant(t *testing.T) {
	proxy := newTestProxy(t, nil, func(writer http.ResponseWriter, _ *http.Request) {
		writer.Header().Set("Content-Type", "application/json")
		_, _ = io.WriteString(writer, "[]")
	})
	recorder := proxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1500, 1500))
	require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
	require.Equal(t, "[]", recorder.Body.String())
	requests := proxy.participant.recorded()
	require.Len(t, requests, 1)
	require.JSONEq(t, `{"beginExclusive":1500,"endInclusive":1500,"updateFormat":`+expectedUpdateFormat+`}`, requests[0].body)
}

// A range wider than MaxRangeOffsets is refused, not shortened, and never reaches the participant.
func TestARangeWiderThanTheCapIsRefused(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	recorder := proxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1500, 1500+DefaultMaxRangeOffsets))
	require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
	recorder = proxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1500, 1500+DefaultMaxRangeOffsets+1))
	require.Equal(t, http.StatusBadRequest, recorder.Code, recorder.Body.String())
	require.Equal(t, "endInclusive - beginExclusive must be at most 10000", decodeProxyError(t, recorder).Cause)
	require.Len(t, proxy.participant.recorded(), 1)

	narrowProxy := newTestProxy(t, func(config *Config) { config.Limits.MaxRangeOffsets = 1 }, nil)
	require.Equal(t, http.StatusOK, narrowProxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1500, 1501)).Code)
	require.Equal(t, http.StatusBadRequest, narrowProxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1500, 1502)).Code)
	require.Equal(t, http.StatusBadRequest, narrowProxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(0, math.MaxInt64)).Code)
	require.Len(t, narrowProxy.participant.recorded(), 1)
}

// A wait of the participant at the largest idle timeout must end before the upstream timeout.
func TestTheLargestIdleTimeoutIsBelowTheUpstreamTimeout(t *testing.T) {
	for _, upstreamTimeout := range []time.Duration{minUpstreamTimeout, DefaultUpstreamTimeout, maxUpstreamTimeout} {
		limits := DefaultLimits()
		limits.UpstreamTimeout = upstreamTimeout
		require.NoError(t, limits.Check())
		require.Equal(t, upstreamTimeout/2, limits.maxStreamIdleTimeout())
		require.Positive(t, limits.maxStreamIdleTimeout().Milliseconds())
	}
	// The participant answers only after the idle wait that the client asked for.
	proxy := newTestProxy(t, func(config *Config) { config.Limits.UpstreamTimeout = minUpstreamTimeout }, func(writer http.ResponseWriter, request *http.Request) {
		idleWait, err := time.ParseDuration(request.URL.Query().Get("stream_idle_timeout_ms") + "ms")
		if err != nil {
			writer.WriteHeader(http.StatusInternalServerError)
			return
		}
		select {
		case <-request.Context().Done():
			return
		case <-time.After(idleWait):
		}
		writer.Header().Set("Content-Type", "application/json")
		_, _ = io.WriteString(writer, "[]")
	})
	recorder := proxy.call(http.MethodPost, RoutePathUpdates+"?stream_idle_timeout_ms=500", clientUpdatesBody(1500, 1600))
	require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
	require.Equal(t, http.StatusBadRequest, proxy.call(http.MethodPost, RoutePathUpdates+"?stream_idle_timeout_ms=501", clientUpdatesBody(1500, 1600)).Code)
}

func TestUpdateByIDRequestIsWrittenByTheProxy(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	recorder := proxy.call(http.MethodPost, RoutePathUpdateByID, clientUpdateByIDBody(testUpdateID))
	require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
	require.Equal(t, testUpdateBody, recorder.Body.String())
	requests := proxy.participant.recorded()
	require.Len(t, requests, 1)
	require.Equal(t, RoutePathUpdateByID, requests[0].path)
	require.Empty(t, requests[0].query)
	require.JSONEq(t, `{"updateId":"`+testUpdateID+`","updateFormat":`+expectedUpdateFormat+`}`, requests[0].body)
}

func TestRequestsThatReadAsAnotherPartyAreForbidden(t *testing.T) {
	anyPartyFormat := `{"includeTransactions": {"eventFormat": {"filtersByParty": {"` + testReadAsParty + `": {}}, "filtersForAnyParty": {"cumulative": []}, "verbose": true}, "transactionShape": "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}`
	noPartyFormat := `{"includeTransactions": {"eventFormat": {"filtersByParty": {}, "verbose": true}, "transactionShape": "TRANSACTION_SHAPE_LEDGER_EFFECTS"}}`
	updateFormats := map[string]string{
		"another party":       clientUpdateFormatJSON(testOtherParty),
		"two parties":         clientUpdateFormatJSON(testReadAsParty, testOtherParty),
		"any party":           anyPartyFormat,
		"no party":            noPartyFormat,
		"party with a suffix": clientUpdateFormatJSON(testReadAsParty + "0"),
	}
	for name, updateFormat := range updateFormats {
		t.Run(name, func(t *testing.T) {
			proxy := newTestProxy(t, nil, nil)
			for path, body := range map[string]string{
				RoutePathUpdates:    `{"beginExclusive": 0, "endInclusive": 10, "updateFormat": ` + updateFormat + `}`,
				RoutePathUpdateByID: `{"updateId": "` + testUpdateID + `", "updateFormat": ` + updateFormat + `}`,
			} {
				recorder := proxy.call(http.MethodPost, path, body)
				require.Equal(t, http.StatusForbidden, recorder.Code, path)
				require.Equal(t, errorCodeForbidden, decodeProxyError(t, recorder).Code)
			}
			require.Empty(t, proxy.participant.recorded())
		})
	}
}

func TestMalformedRequestsAreRefused(t *testing.T) {
	validFormat := clientUpdateFormatJSON(testReadAsParty)
	acsDeltaFormat := strings.Replace(validFormat, "TRANSACTION_SHAPE_LEDGER_EFFECTS", "TRANSACTION_SHAPE_ACS_DELTA", 1)
	notVerboseFormat := strings.Replace(validFormat, `"verbose": true`, `"verbose": false`, 1)
	testCases := []struct {
		name           string
		method         string
		target         string
		body           string
		contentType    string
		expectedStatus int
	}{
		{name: "unknown body field", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10, "descendingOrder": true, "updateFormat": ` + validFormat + `}`},
		{name: "reassignments", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10, "updateFormat": {"includeReassignments": {}}}`},
		{name: "trailing data", method: http.MethodPost, target: RoutePathUpdates, body: clientUpdatesBody(0, 10) + `{}`},
		{name: "no end offset", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "updateFormat": ` + validFormat + `}`},
		{name: "end before begin", method: http.MethodPost, target: RoutePathUpdates, body: clientUpdatesBody(10, 9)},
		{name: "negative begin", method: http.MethodPost, target: RoutePathUpdates, body: clientUpdatesBody(-1, 10)},
		{name: "offset above int64", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 9223372036854775808, "updateFormat": ` + validFormat + `}`},
		{name: "ACS delta shape", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10, "updateFormat": ` + acsDeltaFormat + `}`},
		{name: "not verbose", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10, "updateFormat": ` + notVerboseFormat + `}`},
		{name: "no update format", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10}`},
		{name: "limit zero", method: http.MethodPost, target: RoutePathUpdates + "?limit=0", body: clientUpdatesBody(0, 10)},
		{name: "limit above the maximum", method: http.MethodPost, target: RoutePathUpdates + "?limit=201", body: clientUpdatesBody(0, 10)},
		{name: "limit not a number", method: http.MethodPost, target: RoutePathUpdates + "?limit=ten", body: clientUpdatesBody(0, 10)},
		{name: "repeated limit", method: http.MethodPost, target: RoutePathUpdates + "?limit=10&limit=20", body: clientUpdatesBody(0, 10)},
		{name: "unknown query parameter", method: http.MethodPost, target: RoutePathUpdates + "?verbose=true", body: clientUpdatesBody(0, 10)},
		{name: "idle timeout above half of the upstream timeout", method: http.MethodPost, target: RoutePathUpdates + "?stream_idle_timeout_ms=5001", body: clientUpdatesBody(0, 10)},
		{name: "idle timeout zero", method: http.MethodPost, target: RoutePathUpdates + "?stream_idle_timeout_ms=0", body: clientUpdatesBody(0, 10)},
		{name: "empty body", method: http.MethodPost, target: RoutePathUpdates, body: ""},
		{name: "body above 64 KiB", method: http.MethodPost, target: RoutePathUpdates, body: `{"beginExclusive": 0, "endInclusive": 10, "pad": "` + strings.Repeat("a", maxRequestBodyBytes) + `"}`},
		{name: "not JSON content", method: http.MethodPost, target: RoutePathUpdates, body: clientUpdatesBody(0, 10), contentType: "text/plain", expectedStatus: http.StatusUnsupportedMediaType},
		{name: "uppercase update id", method: http.MethodPost, target: RoutePathUpdateByID, body: clientUpdateByIDBody(strings.ToUpper(testUpdateID))},
		{name: "short update id", method: http.MethodPost, target: RoutePathUpdateByID, body: clientUpdateByIDBody(testUpdateID[:66])},
		{name: "no update id", method: http.MethodPost, target: RoutePathUpdateByID, body: `{"updateFormat": ` + validFormat + `}`},
		{name: "update-by-id query", method: http.MethodPost, target: RoutePathUpdateByID + "?limit=1", body: clientUpdateByIDBody(testUpdateID)},
		{name: "ledger-end query", method: http.MethodGet, target: RoutePathLedgerEnd + "?x=1"},
		{name: "ledger-end body", method: http.MethodGet, target: RoutePathLedgerEnd, body: `{}`},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			proxy := newTestProxy(t, nil, nil)
			header := http.Header{}
			if testCase.contentType != "" {
				header.Set("Content-Type", testCase.contentType)
			}
			recorder := proxy.callFrom(testClientAddress, testCase.method, testCase.target, testCase.body, header)
			expectedStatus := testCase.expectedStatus
			if expectedStatus == 0 {
				expectedStatus = http.StatusBadRequest
			}
			require.Equal(t, expectedStatus, recorder.Code, recorder.Body.String())
			decodeProxyError(t, recorder)
			require.Empty(t, proxy.participant.recorded())
		})
	}
}

func TestOnlyTheAllowlistedRoutesAreServed(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	notServed := []struct{ method, target string }{
		{http.MethodPost, "/v2/commands/submit-and-wait"},
		{http.MethodPost, "/v2/interactive-submission/prepare"},
		{http.MethodGet, "/v2/users"},
		{http.MethodPost, "/v2/parties"},
		{http.MethodGet, "/v2/packages"},
		{http.MethodPost, "/v2/state/active-contracts"},
		{http.MethodPost, "/v2/updates/flats"},
		{http.MethodPost, "/v2/updates/trees"},
		{http.MethodGet, "/v2/state/ledger-end/"},
		{http.MethodGet, "/v2/state/../users"},
		{http.MethodGet, "/v2//state/ledger-end"},
		{http.MethodGet, "/metrics"},
		{http.MethodGet, "/"},
	}
	for _, request := range notServed {
		recorder := proxy.call(request.method, request.target, "")
		require.Equal(t, http.StatusNotFound, recorder.Code, request.target)
		require.Equal(t, errorCodeNotFound, decodeProxyError(t, recorder).Code)
	}
	wrongMethod := []struct{ method, target, allow string }{
		{http.MethodPost, RoutePathLedgerEnd, http.MethodGet},
		{http.MethodDelete, RoutePathParticipantID, http.MethodGet},
		{http.MethodGet, RoutePathUpdates, http.MethodPost},
		{http.MethodPut, RoutePathUpdateByID, http.MethodPost},
		{http.MethodPost, RoutePathHealthz, http.MethodGet},
	}
	for _, request := range wrongMethod {
		recorder := proxy.call(request.method, request.target, "")
		require.Equal(t, http.StatusMethodNotAllowed, recorder.Code, request.target)
		require.Equal(t, request.allow, recorder.Header().Get("Allow"))
	}
	require.Empty(t, proxy.participant.recorded(), "no refused request reaches the participant")
}

func TestClientsOutsideTheAllowlistAreForbidden(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	recorder := proxy.callFrom("192.0.2.1:5000", http.MethodGet, RoutePathLedgerEnd, "", nil)
	require.Equal(t, http.StatusForbidden, recorder.Code)
	require.Equal(t, errorCodeForbidden, decodeProxyError(t, recorder).Code)

	// A client that writes X-Forwarded-For itself is not a trusted proxy.
	spoofed := proxy.callFrom("192.0.2.1:5000", http.MethodGet, RoutePathLedgerEnd, "", http.Header{forwardedForHeaderName: {"10.0.0.5"}})
	require.Equal(t, http.StatusForbidden, spoofed.Code)

	// Through the trusted edge proxy, the forwarded address counts.
	viaEdge := proxy.callFrom("127.0.0.1:5000", http.MethodGet, RoutePathLedgerEnd, "", http.Header{forwardedForHeaderName: {"10.0.0.5"}})
	require.Equal(t, http.StatusOK, viaEdge.Code)
	malformed := proxy.callFrom("127.0.0.1:5000", http.MethodGet, RoutePathLedgerEnd, "", http.Header{forwardedForHeaderName: {"not-an-address"}})
	require.Equal(t, http.StatusBadRequest, malformed.Code)
	require.Len(t, proxy.participant.recorded(), 1)
}

func TestClientsAboveTheirRateGet429(t *testing.T) {
	// 6 per minute gives a burst of one request and one new request each 10 s.
	proxy := newTestProxy(t, func(config *Config) { config.Limits.RateLimitPerMinute = 6 }, nil)
	require.Equal(t, http.StatusOK, proxy.call(http.MethodGet, RoutePathLedgerEnd, "").Code)
	recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
	require.Equal(t, http.StatusTooManyRequests, recorder.Code)
	require.Equal(t, errorCodeRateLimited, decodeProxyError(t, recorder).Code)
	require.Equal(t, "10", recorder.Header().Get("Retry-After"))
	// Another client has its own rate.
	require.Equal(t, http.StatusOK, proxy.callFrom("10.0.0.6:1", http.MethodGet, RoutePathLedgerEnd, "", nil).Code)
}

func TestABusyProxyGets503(t *testing.T) {
	release := make(chan struct{})
	entered := make(chan struct{}, 1)
	proxy := newTestProxy(t, func(config *Config) { config.Limits.MaxConcurrentRequests = 1 }, func(writer http.ResponseWriter, request *http.Request) {
		entered <- struct{}{} //nolint:channelcheck // capacity 1, one blocked request
		<-release
		answerLikeAParticipant(writer, request)
	})
	firstDone := make(chan int, 1)
	go func() {
		firstDone <- proxy.call(http.MethodGet, RoutePathLedgerEnd, "").Code //nolint:channelcheck // capacity 1, one send
	}()
	<-entered
	recorder := proxy.callFrom("10.0.0.6:1", http.MethodGet, RoutePathLedgerEnd, "", nil)
	require.Equal(t, http.StatusServiceUnavailable, recorder.Code)
	require.Equal(t, errorCodeBusy, decodeProxyError(t, recorder).Code)
	require.Equal(t, "1", recorder.Header().Get("Retry-After"))
	close(release)
	require.Equal(t, http.StatusOK, <-firstDone)
}

func TestParticipantAnswersPassThrough(t *testing.T) {
	testCases := []struct {
		name        string
		status      int
		contentType string
		body        string
	}{
		{name: "update not found", status: http.StatusNotFound, contentType: "application/json", body: `{"code":"UPDATE_NOT_FOUND","cause":"Update not found"}`},
		{name: "list limit", status: http.StatusRequestEntityTooLarge, contentType: "application/json", body: `{"code":"JSON_API_MAXIMUM_LIST_ELEMENTS_NUMBER_REACHED","cause":"limit"}`},
		{name: "pruned offset", status: http.StatusBadRequest, contentType: "text/plain; charset=UTF-8", body: `Invalid value for: body`},
		{name: "unavailable", status: http.StatusServiceUnavailable, contentType: "application/json", body: `{"code":"SERVICE_NOT_RUNNING","cause":"starting"}`},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			proxy := newTestProxy(t, nil, func(writer http.ResponseWriter, _ *http.Request) {
				writer.Header().Set("Content-Type", testCase.contentType)
				writer.Header().Set("X-Internal", "secret")
				writer.WriteHeader(testCase.status)
				_, _ = io.WriteString(writer, testCase.body)
			})
			recorder := proxy.call(http.MethodPost, RoutePathUpdateByID, clientUpdateByIDBody(testUpdateID))
			require.Equal(t, testCase.status, recorder.Code)
			require.Equal(t, testCase.body, recorder.Body.String())
			require.Equal(t, testCase.contentType, recorder.Header().Get("Content-Type"))
			require.Empty(t, recorder.Header().Get("X-Internal"), "participant headers do not pass")
		})
	}
}

func TestParticipantFaultsOfTheProxyBecome502(t *testing.T) {
	testCases := []struct {
		name            string
		respond         func(http.ResponseWriter, *http.Request)
		expectedStatus  int
		expectedCode    string
		expectedReason  upstreamFailureReason
		expectedAttempt int
	}{
		{name: "token refused twice", respond: func(writer http.ResponseWriter, _ *http.Request) {
			writer.WriteHeader(http.StatusUnauthorized)
		}, expectedStatus: http.StatusBadGateway, expectedCode: errorCodeUpstreamUnavailable, expectedReason: upstreamFailureUnauthorized, expectedAttempt: 2},
		{name: "right missing", respond: func(writer http.ResponseWriter, _ *http.Request) {
			writer.WriteHeader(http.StatusForbidden)
		}, expectedStatus: http.StatusBadGateway, expectedCode: errorCodeUpstreamUnavailable, expectedReason: upstreamFailureForbidden, expectedAttempt: 1},
		{name: "redirect", respond: func(writer http.ResponseWriter, request *http.Request) {
			http.Redirect(writer, request, "https://elsewhere.example/v2/state/ledger-end", http.StatusTemporaryRedirect)
		}, expectedStatus: http.StatusBadGateway, expectedCode: errorCodeUpstreamUnavailable, expectedReason: upstreamFailureRedirect, expectedAttempt: 1},
		{name: "response too large", respond: func(writer http.ResponseWriter, _ *http.Request) {
			_, _ = io.WriteString(writer, strings.Repeat("x", minMaxResponseBytes+1))
		}, expectedStatus: http.StatusBadGateway, expectedCode: errorCodeResponseTooLarge, expectedReason: upstreamFailureResponseTooLarge, expectedAttempt: 1},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			proxy := newTestProxy(t, func(config *Config) { config.Limits.MaxResponseBytes = minMaxResponseBytes }, testCase.respond)
			recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
			require.Equal(t, testCase.expectedStatus, recorder.Code)
			require.Equal(t, testCase.expectedCode, decodeProxyError(t, recorder).Code)
			require.Len(t, proxy.participant.recorded(), testCase.expectedAttempt)
			require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.upstreamFailures.WithLabelValues(string(routeLedgerEnd), string(testCase.expectedReason))), 0)
		})
	}
}

func TestARefusedTokenIsReplacedOnce(t *testing.T) {
	proxy := newTestProxy(t, nil, func(writer http.ResponseWriter, request *http.Request) {
		if request.Header.Get("Authorization") == "Bearer "+testProxyToken {
			writer.WriteHeader(http.StatusUnauthorized)
			return
		}
		answerLikeAParticipant(writer, request)
	})
	recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
	require.Equal(t, http.StatusOK, recorder.Code)
	require.Equal(t, testLedgerEndBody, recorder.Body.String())
	requests := proxy.participant.recorded()
	require.Len(t, requests, 2)
	require.Equal(t, "Bearer proxy-token-2", requests[1].authorization)
	require.Equal(t, []string{testProxyToken}, proxy.tokens.discarded)
}

// A token source that keeps a refused token gives the same 401 again, so the proxy does not send the request twice.
func TestARefusedTokenThatIsNotReplacedIsNotSentAgain(t *testing.T) {
	proxy := newTestProxy(t, nil, func(writer http.ResponseWriter, _ *http.Request) {
		writer.WriteHeader(http.StatusUnauthorized)
	})
	proxy.tokens.keepToken = true
	recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
	require.Equal(t, http.StatusBadGateway, recorder.Code)
	require.Equal(t, errorCodeUpstreamUnavailable, decodeProxyError(t, recorder).Code)
	require.Len(t, proxy.participant.recorded(), 1)
	require.Equal(t, []string{testProxyToken}, proxy.tokens.discarded)
	require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.upstreamFailures.WithLabelValues(string(routeLedgerEnd), string(upstreamFailureUnauthorized))), 0)
}

// blockingTokenSource is a token endpoint that answers only after release closes.
type blockingTokenSource struct {
	release  chan struct{}
	requests atomic.Int32
}

func (source *blockingTokenSource) Token() (*oauth2.Token, error) {
	source.requests.Add(1)
	<-source.release
	return &oauth2.Token{AccessToken: testProxyToken, Expiry: time.Now().Add(time.Hour)}, nil
}

// A token endpoint that does not answer holds a request for the upstream timeout only, and the health check for
// healthCheckTimeout only. The token request of oauth2 has its own, longer timeout (30 s).
func TestASlowTokenEndpointGets504WithinTheUpstreamTimeout(t *testing.T) {
	participant := newFakeParticipant(t, nil)
	baseURL, err := ParseUpstreamBaseURL(participant.server.URL)
	require.NoError(t, err)
	tokenEndpoint := &blockingTokenSource{release: make(chan struct{})}
	tokens := NewOAuthBearerTokenSource(func() oauth2.TokenSource { return tokenEndpoint })
	config := testConfig(t)
	config.Limits.UpstreamTimeout = minUpstreamTimeout
	handler, err := NewHandler(config, UpstreamConfig{BaseURL: baseURL, Tokens: tokens}, zap.NewNop())
	require.NoError(t, err)
	proxy := testProxy{handler: handler, participant: participant}

	startedAt := time.Now()
	recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
	require.Equal(t, http.StatusGatewayTimeout, recorder.Code)
	require.Equal(t, errorCodeUpstreamTimeout, decodeProxyError(t, recorder).Code)
	require.Less(t, time.Since(startedAt), 5*minUpstreamTimeout)

	startedAt = time.Now()
	require.Equal(t, http.StatusServiceUnavailable, proxy.call(http.MethodGet, RoutePathHealthz, "").Code)
	require.Less(t, time.Since(startedAt), 3*healthCheckTimeout)
	require.Empty(t, participant.recorded(), "no request leaves without a token")
	require.Equal(t, int32(1), tokenEndpoint.requests.Load(), "the waiting requests share one token request")

	// The token request goes on after its callers left. Its token serves the next request.
	close(tokenEndpoint.release)
	require.Eventually(t, func() bool {
		return proxy.callFrom("10.0.0.6:1", http.MethodGet, RoutePathLedgerEnd, "", nil).Code == http.StatusOK
	}, 5*time.Second, 10*time.Millisecond)
	require.Equal(t, int32(1), tokenEndpoint.requests.Load())
}

func TestASlowParticipantGets504(t *testing.T) {
	proxy := newTestProxy(t, func(config *Config) { config.Limits.UpstreamTimeout = minUpstreamTimeout }, func(_ http.ResponseWriter, request *http.Request) {
		select {
		case <-request.Context().Done():
		case <-time.After(10 * time.Second):
		}
	})
	recorder := proxy.call(http.MethodGet, RoutePathLedgerEnd, "")
	require.Equal(t, http.StatusGatewayTimeout, recorder.Code)
	require.Equal(t, errorCodeUpstreamTimeout, decodeProxyError(t, recorder).Code)
}

func TestHealthzNeedsNoClientPolicyAndIsCached(t *testing.T) {
	healthy := true
	var healthyMutex sync.Mutex
	proxy := newTestProxy(t, nil, func(writer http.ResponseWriter, request *http.Request) {
		healthyMutex.Lock()
		defer healthyMutex.Unlock()
		if !healthy {
			writer.WriteHeader(http.StatusServiceUnavailable)
			return
		}
		answerLikeAParticipant(writer, request)
	})
	now := time.Unix(1_000_000, 0)
	proxy.handler.health.now = func() time.Time { return now }
	for range 3 {
		recorder := proxy.callFrom("192.0.2.1:5000", http.MethodGet, RoutePathHealthz, "", nil)
		require.Equal(t, http.StatusOK, recorder.Code)
		require.JSONEq(t, `{"status":"ok"}`, recorder.Body.String())
	}
	require.Len(t, proxy.participant.recorded(), 1, "the result is cached for healthCheckInterval")

	healthyMutex.Lock()
	healthy = false
	healthyMutex.Unlock()
	now = now.Add(healthCheckInterval)
	recorder := proxy.callFrom("192.0.2.1:5000", http.MethodGet, RoutePathHealthz, "", nil)
	require.Equal(t, http.StatusServiceUnavailable, recorder.Code)
	require.JSONEq(t, `{"status":"upstream_unavailable"}`, recorder.Body.String())
	require.Equal(t, http.StatusBadRequest, proxy.call(http.MethodGet, RoutePathHealthz+"?verbose=1", "").Code)
}

func TestLogsHoldNoTokenOrBody(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	require.Equal(t, http.StatusOK, proxy.call(http.MethodPost, RoutePathUpdates, clientUpdatesBody(1, 2)).Code)
	require.Equal(t, http.StatusForbidden, proxy.call(http.MethodPost, RoutePathUpdates, `{"beginExclusive": 1, "endInclusive": 2, "updateFormat": `+clientUpdateFormatJSON(testOtherParty)+`}`).Code)
	entries := proxy.logs.All()
	require.Len(t, entries, 2)
	for _, entry := range entries {
		encoded, err := json.Marshal(entry.ContextMap())
		require.NoError(t, err)
		for _, secret := range []string{testClientToken, testProxyToken, "OffsetCheckpoint", "filtersByParty", testOtherParty} {
			require.NotContains(t, string(encoded), secret)
		}
		require.Equal(t, "10.0.0.5", entry.ContextMap()["client"])
		require.NotEmpty(t, entry.ContextMap()["requestId"])
	}
	require.Equal(t, int64(http.StatusOK), entries[0].ContextMap()["status"])
	require.Equal(t, int64(http.StatusOK), entries[0].ContextMap()["upstreamStatus"])
	require.Equal(t, string(rejectionParty), entries[1].ContextMap()["rejection"])
	require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.requests.WithLabelValues(string(routeUpdates), "200")), 0)
	require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.rejections.WithLabelValues(string(rejectionParty))), 0)
}

// The log line of a request that the proxy refuses before the client policy also holds the client address.
func TestEachLogLineHoldsTheClientAddress(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	viaEdge := http.Header{forwardedForHeaderName: {"192.0.2.44"}}
	testCases := []struct {
		name           string
		remoteAddress  string
		method         string
		target         string
		header         http.Header
		expectedStatus int
		expectedClient string
	}{
		{name: "unknown path", remoteAddress: "192.0.2.1:5000", method: http.MethodGet, target: "/v2/users", expectedStatus: http.StatusNotFound, expectedClient: "192.0.2.1"},
		{name: "unknown path through the edge", remoteAddress: "127.0.0.1:5000", method: http.MethodPost, target: "/v2/commands/submit-and-wait", header: viaEdge, expectedStatus: http.StatusNotFound, expectedClient: "192.0.2.44"},
		{name: "wrong method", remoteAddress: "192.0.2.1:5000", method: http.MethodDelete, target: RoutePathUpdates, expectedStatus: http.StatusMethodNotAllowed, expectedClient: "192.0.2.1"},
		{name: "long request URI", remoteAddress: "192.0.2.1:5000", method: http.MethodGet, target: "/" + strings.Repeat("a", maxRequestURIBytes), expectedStatus: http.StatusRequestURITooLong, expectedClient: "192.0.2.1"},
		{name: "health check of the edge", remoteAddress: "127.0.0.1:5000", method: http.MethodGet, target: RoutePathHealthz, expectedStatus: http.StatusOK, expectedClient: "127.0.0.1"},
		{name: "client outside the allowlist", remoteAddress: "192.0.2.1:5000", method: http.MethodGet, target: RoutePathLedgerEnd, expectedStatus: http.StatusForbidden, expectedClient: "192.0.2.1"},
		// The client address cannot be found, so the line holds the peer: the edge that sent the header.
		{name: "malformed forwarded address", remoteAddress: "127.0.0.1:5000", method: http.MethodGet, target: RoutePathLedgerEnd, header: http.Header{forwardedForHeaderName: {"not-an-address"}}, expectedStatus: http.StatusBadRequest, expectedClient: "127.0.0.1"},
		{name: "malformed forwarded address on an unknown path", remoteAddress: "127.0.0.1:5000", method: http.MethodGet, target: "/v2/users", header: http.Header{forwardedForHeaderName: {"not-an-address"}}, expectedStatus: http.StatusNotFound, expectedClient: "127.0.0.1"},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			proxy.logs.TakeAll()
			recorder := proxy.callFrom(testCase.remoteAddress, testCase.method, testCase.target, "", testCase.header)
			require.Equal(t, testCase.expectedStatus, recorder.Code)
			entries := proxy.logs.TakeAll()
			require.Len(t, entries, 1)
			require.Equal(t, testCase.expectedClient, entries[0].ContextMap()["client"])
			require.Equal(t, int64(testCase.expectedStatus), entries[0].ContextMap()["status"])
		})
	}
}

func TestNewHandlerRefusesAnInvalidConfiguration(t *testing.T) {
	participant := newFakeParticipant(t, nil)
	baseURL, err := ParseUpstreamBaseURL(participant.server.URL)
	require.NoError(t, err)
	logger := zap.NewNop()
	testCases := map[string]func(config *Config){
		"no party":            func(config *Config) { config.ReadAsParty = cantonclient.PartyID{} },
		"no allowlist":        func(config *Config) { config.ClientAddresses.Allowlist = nil },
		"page limit too high": func(config *Config) { config.Limits.MaxPageLimit = maxPageLimitBound + 1 },
		"no rate":             func(config *Config) { config.Limits.RateLimitPerMinute = 0 },
		"tiny response cap":   func(config *Config) { config.Limits.MaxResponseBytes = minMaxResponseBytes - 1 },
		"no request slot":     func(config *Config) { config.Limits.MaxConcurrentRequests = 0 },
		"no range":            func(config *Config) { config.Limits.MaxRangeOffsets = 0 },
		"range too wide":      func(config *Config) { config.Limits.MaxRangeOffsets = maxRangeOffsetsBound + 1 },
		"connections at requests": func(config *Config) {
			config.Limits.MaxConcurrentRequests = 4
			config.Limits.MaxConnections = 4
		},
		"too many connections": func(config *Config) { config.Limits.MaxConnections = maxConnectionsBound + 1 },
		"short timeout":       func(config *Config) { config.Limits.UpstreamTimeout = minUpstreamTimeout - time.Millisecond },
	}
	for name, mutate := range testCases {
		config := testConfig(t)
		mutate(&config)
		_, configErr := NewHandler(config, UpstreamConfig{BaseURL: baseURL}, logger)
		require.Error(t, configErr, name)
	}
	_, err = NewHandler(testConfig(t), UpstreamConfig{}, logger)
	require.Error(t, err, "no upstream")
	_, err = NewHandler(testConfig(t), UpstreamConfig{BaseURL: baseURL}, nil)
	require.Error(t, err, "no logger")
	handler, err := NewHandler(testConfig(t), UpstreamConfig{BaseURL: baseURL}, logger)
	require.NoError(t, err)
	server := NewHTTPServer(handler)
	require.Equal(t, 2*DefaultUpstreamTimeout+httpWriteTimeoutMargin, server.WriteTimeout)
}

func TestAClientThatLeavesIsLoggedAtDebug(t *testing.T) {
	proxy := newTestProxy(t, nil, func(_ http.ResponseWriter, request *http.Request) {
		<-request.Context().Done()
	})
	requestCtx, cancel := context.WithCancel(t.Context())
	request := httptest.NewRequestWithContext(requestCtx, http.MethodGet, RoutePathLedgerEnd, nil)
	request.RemoteAddr = testClientAddress
	time.AfterFunc(50*time.Millisecond, cancel)
	recorder := httptest.NewRecorder()
	proxy.handler.ServeHTTP(recorder, request)
	require.Equal(t, statusClientClosedRequest, recorder.Code)
	entries := proxy.logs.All()
	require.Len(t, entries, 1)
	require.Equal(t, zapcore.DebugLevel, entries[0].Level)
	require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.upstreamFailures.WithLabelValues(string(routeLedgerEnd), string(upstreamFailureCanceled))), 0)
}

func TestAnUnreachableParticipantGets502(t *testing.T) {
	proxy := newTestProxy(t, nil, nil)
	proxy.participant.server.Close()
	recorder := proxy.call(http.MethodGet, RoutePathParticipantID, "")
	require.Equal(t, http.StatusBadGateway, recorder.Code)
	require.Equal(t, errorCodeUpstreamUnavailable, decodeProxyError(t, recorder).Code)
	entries := proxy.logs.All()
	require.Len(t, entries, 1)
	require.Equal(t, zapcore.WarnLevel, entries[0].Level)
	require.InDelta(t, 1, testutil.ToFloat64(proxy.handler.metrics.upstreamFailures.WithLabelValues(string(routeParticipantID), string(upstreamFailureTransport))), 0)
}

func TestMutualTLSUpstream(t *testing.T) {
	directory := t.TempDir()
	certificatePath, keyPath := writeSelfSignedCertificate(t, directory)
	clientTLSConfig, err := NewUpstreamTLSConfig(certificatePath, certificatePath, keyPath)
	require.NoError(t, err)
	serverCertificate, err := tls.LoadX509KeyPair(certificatePath, keyPath)
	require.NoError(t, err)

	participant := httptest.NewUnstartedServer(http.HandlerFunc(answerLikeAParticipant))
	participant.TLS = &tls.Config{
		MinVersion:   tls.VersionTLS12,
		Certificates: []tls.Certificate{serverCertificate},
		ClientAuth:   tls.RequireAndVerifyClientCert,
		ClientCAs:    clientTLSConfig.RootCAs,
	}
	participant.StartTLS()
	t.Cleanup(participant.Close)
	// The certificate names participant.internal; the proxy dials the loopback address and checks that name.
	clientTLSConfig.ServerName = "participant.internal"
	baseURL, err := ParseUpstreamBaseURL(participant.URL)
	require.NoError(t, err)

	handler, err := NewHandler(testConfig(t), UpstreamConfig{BaseURL: baseURL, TLSConfig: clientTLSConfig}, zap.NewNop())
	require.NoError(t, err)
	request := httptest.NewRequestWithContext(t.Context(), http.MethodGet, RoutePathLedgerEnd, nil)
	request.RemoteAddr = testClientAddress
	recorder := httptest.NewRecorder()
	handler.ServeHTTP(recorder, request)
	require.Equal(t, http.StatusOK, recorder.Code, recorder.Body.String())
	require.Equal(t, testLedgerEndBody, recorder.Body.String())

	withoutClientCertificate, err := NewUpstreamTLSConfig(certificatePath, "", "")
	require.NoError(t, err)
	withoutClientCertificate.ServerName = "participant.internal"
	handler, err = NewHandler(testConfig(t), UpstreamConfig{BaseURL: baseURL, TLSConfig: withoutClientCertificate}, zap.NewNop())
	require.NoError(t, err)
	recorder = httptest.NewRecorder()
	handler.ServeHTTP(recorder, request)
	require.Equal(t, http.StatusBadGateway, recorder.Code, "the participant refuses a client without a certificate")
}

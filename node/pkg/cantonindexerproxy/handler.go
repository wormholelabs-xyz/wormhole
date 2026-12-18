package cantonindexerproxy

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"mime"
	"net/http"
	"net/netip"
	"net/url"
	"strconv"
	"sync"
	"time"

	"github.com/prometheus/client_golang/prometheus"
	"go.uber.org/zap"
	"go.uber.org/zap/zapcore"
)

// Routes of the proxy. Each JSON Ledger API route has the same path upstream.
const (
	RoutePathLedgerEnd     = "/v2/state/ledger-end"
	RoutePathParticipantID = "/v2/parties/participant-id"
	RoutePathUpdates       = "/v2/updates"
	RoutePathUpdateByID    = "/v2/updates/update-by-id"
	RoutePathHealthz       = "/healthz"
)

// routeID is the metric and log label of a route.
type routeID string

const (
	routeLedgerEnd     routeID = "ledger_end"
	routeParticipantID routeID = "participant_id"
	routeUpdates       routeID = "updates"
	routeUpdateByID    routeID = "update_by_id"
	routeHealthz       routeID = "healthz"
	routeOther         routeID = "other"
)

type proxyRoute struct {
	id     routeID
	method string
	serve  func(handler *Handler, exchange *requestExchange)
}

// proxyRoutes is the complete allowlist. Each other path is 404, and each other method on these paths is 405.
var proxyRoutes = map[string]proxyRoute{
	RoutePathLedgerEnd:     {id: routeLedgerEnd, method: http.MethodGet, serve: (*Handler).serveLedgerEnd},
	RoutePathParticipantID: {id: routeParticipantID, method: http.MethodGet, serve: (*Handler).serveParticipantID},
	RoutePathUpdates:       {id: routeUpdates, method: http.MethodPost, serve: (*Handler).serveUpdates},
	RoutePathUpdateByID:    {id: routeUpdateByID, method: http.MethodPost, serve: (*Handler).serveUpdateByID},
	RoutePathHealthz:       {id: routeHealthz, method: http.MethodGet},
}

// Codes of the error bodies that the proxy writes itself. The body has the code, cause and correlationId fields of
// the JSON Ledger API error, so a client that logs these fields logs a proxy error too.
const (
	errorCodeNotFound             = "PROXY_NOT_FOUND"
	errorCodeMethodNotAllowed     = "PROXY_METHOD_NOT_ALLOWED"
	errorCodeRequestURITooLong    = "PROXY_REQUEST_URI_TOO_LONG"
	errorCodeBadRequest           = "PROXY_BAD_REQUEST"
	errorCodeUnsupportedMediaType = "PROXY_UNSUPPORTED_MEDIA_TYPE"
	errorCodeForbidden            = "PROXY_FORBIDDEN"
	errorCodeRateLimited          = "PROXY_RATE_LIMITED"
	errorCodeBusy                 = "PROXY_BUSY"
	errorCodeUpstreamUnavailable  = "PROXY_UPSTREAM_UNAVAILABLE"
	errorCodeUpstreamTimeout      = "PROXY_UPSTREAM_TIMEOUT"
	errorCodeResponseTooLarge     = "PROXY_RESPONSE_TOO_LARGE"
)

// Other fixed values of the answers.
const (
	requestIDHeaderName      = "X-Request-Id"
	requestIDRandomByteCount = 16
	busyRetryAfterSeconds    = 1
	// statusClientClosedRequest labels a request whose client left before the answer. The client never sees it.
	statusClientClosedRequest = 499
	healthzStatusOK           = "ok"
	healthzStatusUnavailable  = "upstream_unavailable"
	// Health checks read the ledger end at most once per healthCheckInterval, each within healthCheckTimeout.
	healthCheckInterval = 2 * time.Second
	healthCheckTimeout  = 3 * time.Second
	// Bounds of the client values that a log line repeats.
	maxLoggedMethodBytes = 16
	maxLoggedPathBytes   = 128
)

type proxyErrorBody struct {
	Code          string `json:"code"`
	Cause         string `json:"cause"`
	CorrelationID string `json:"correlationId"`
}

type healthzBody struct {
	Status string `json:"status"`
}

// Handler is the HTTP handler of the proxy.
//
// SECURITY: the handler never forwards a client header, query or body upstream. It writes each upstream request from
// the checked client values and its own configuration, and sends the token of its own ledger user.
type Handler struct {
	config       Config
	upstream     *upstreamClient
	updateFormat upstreamUpdateFormat
	requestSlots chan struct{}
	rateLimiter  *clientRateLimiter
	health       *healthProbe
	metrics      *proxyMetrics
	logger       *zap.Logger
	now          func() time.Time
}

// NewHandler checks config and upstreamConfig and returns the handler.
func NewHandler(config Config, upstreamConfig UpstreamConfig, logger *zap.Logger) (*Handler, error) {
	if logger == nil {
		return nil, errors.New("cantonindexerproxy: handler without a logger")
	}
	if err := config.Check(); err != nil {
		return nil, fmt.Errorf("cantonindexerproxy: %w", err)
	}
	upstream, err := newUpstreamClient(upstreamConfig, config.Limits)
	if err != nil {
		return nil, fmt.Errorf("cantonindexerproxy: %w", err)
	}
	metrics, err := newProxyMetrics()
	if err != nil {
		return nil, fmt.Errorf("cantonindexerproxy: %w", err)
	}
	handler := &Handler{
		config:       config,
		upstream:     upstream,
		updateFormat: newUpstreamUpdateFormat(config.ReadAsParty),
		requestSlots: make(chan struct{}, config.Limits.MaxConcurrentRequests),
		rateLimiter:  newClientRateLimiter(config.Limits.RateLimitPerMinute, time.Now),
		metrics:      metrics,
		logger:       logger,
		now:          time.Now,
	}
	handler.health = newHealthProbe(handler.checkUpstreamLedgerEnd, time.Now)
	return handler, nil
}

// MetricsRegistry holds the proxy metrics, the Go runtime metrics and the process metrics.
func (handler *Handler) MetricsRegistry() *prometheus.Registry {
	return handler.metrics.registry
}

// requestExchange is the state of one request.
type requestExchange struct {
	writer    *statusRecordingWriter
	request   *http.Request
	requestID string
	route     routeID
	// client is the client address of the log line: clientAddress, or the peer address if clientAddressErr is set.
	client           string
	clientAddress    netip.Addr
	clientAddressErr error
	rejection        rejectionReason
	upstreamStatus   int
	internalErr      error
}

// statusRecordingWriter records the status of the answer for the metrics and the log.
type statusRecordingWriter struct {
	http.ResponseWriter
	statusCode int
}

func (writer *statusRecordingWriter) WriteHeader(statusCode int) {
	if writer.statusCode == 0 {
		writer.statusCode = statusCode
	}
	writer.ResponseWriter.WriteHeader(statusCode)
}

func (writer *statusRecordingWriter) Write(body []byte) (int, error) {
	if writer.statusCode == 0 {
		writer.statusCode = http.StatusOK
	}
	return writer.ResponseWriter.Write(body)
}

func (handler *Handler) ServeHTTP(rawWriter http.ResponseWriter, request *http.Request) {
	startedAt := handler.now()
	exchange := &requestExchange{
		writer:    &statusRecordingWriter{ResponseWriter: rawWriter},
		request:   request,
		requestID: newRequestID(),
		route:     routeOther,
	}
	defer handler.finish(exchange, startedAt)
	handler.findClient(exchange)
	header := exchange.writer.Header()
	header.Set("Cache-Control", "no-store")
	header.Set("X-Content-Type-Options", "nosniff")
	header.Set(requestIDHeaderName, exchange.requestID)
	if len(request.RequestURI) > maxRequestURIBytes {
		handler.reject(exchange, rejectionRequestURI, &requestRejection{statusCode: http.StatusRequestURITooLong, code: errorCodeRequestURITooLong, cause: "the request URI is too long"})
		return
	}
	route, isRoute := proxyRoutes[request.URL.Path]
	if !isRoute {
		handler.reject(exchange, rejectionNotFound, &requestRejection{statusCode: http.StatusNotFound, code: errorCodeNotFound, cause: "the proxy does not serve this path"})
		return
	}
	exchange.route = route.id
	if request.Method != route.method {
		header.Set("Allow", route.method)
		handler.reject(exchange, rejectionMethod, &requestRejection{statusCode: http.StatusMethodNotAllowed, code: errorCodeMethodNotAllowed, cause: "the path admits " + route.method + " only"})
		return
	}
	// The health check has no client policy: it serves no ledger data, and the edge proxy calls it.
	if route.id == routeHealthz {
		handler.serveHealthz(request.Context(), exchange)
		return
	}
	if !handler.admitClient(exchange) {
		return
	}
	select {
	case handler.requestSlots <- struct{}{}:
	default:
		header.Set("Retry-After", strconv.Itoa(busyRetryAfterSeconds))
		handler.reject(exchange, rejectionBusy, &requestRejection{statusCode: http.StatusServiceUnavailable, code: errorCodeBusy, cause: "the proxy is busy, retry"})
		return
	}
	defer func() { <-handler.requestSlots }()
	route.serve(handler, exchange)
}

// findClient finds the client address before each refusal, so that the log line of a request outside the routes also
// holds it. If the X-Forwarded-For of a trusted peer is malformed, the log line holds the peer; admitClient refuses
// that request.
func (handler *Handler) findClient(exchange *requestExchange) {
	exchange.clientAddress, exchange.clientAddressErr = handler.config.ClientAddresses.clientAddress(exchange.request)
	if exchange.clientAddressErr == nil {
		exchange.client = exchange.clientAddress.String()
		return
	}
	if peer, err := peerAddress(exchange.request); err == nil {
		exchange.client = peer.String()
	}
}

// admitClient applies the client address policy and the rate limit. It writes the answer of a refused client.
func (handler *Handler) admitClient(exchange *requestExchange) bool {
	if exchange.clientAddressErr != nil {
		exchange.internalErr = exchange.clientAddressErr
		handler.reject(exchange, rejectionClientAddress, badRequest("the client address could not be found"))
		return false
	}
	if !handler.config.ClientAddresses.admits(exchange.clientAddress) {
		handler.reject(exchange, rejectionAllowlist, &requestRejection{statusCode: http.StatusForbidden, code: errorCodeForbidden, cause: "the client address is not allowed"})
		return false
	}
	if admitted, retryAfter := handler.rateLimiter.admit(exchange.client); !admitted {
		exchange.writer.Header().Set("Retry-After", strconv.Itoa(retryAfterSeconds(retryAfter)))
		handler.reject(exchange, rejectionRateLimit, &requestRejection{statusCode: http.StatusTooManyRequests, code: errorCodeRateLimited, cause: "the client exceeded its request rate, retry later"})
		return false
	}
	return true
}

func retryAfterSeconds(wait time.Duration) int {
	return max(1, int(math.Ceil(wait.Seconds())))
}

func (handler *Handler) serveLedgerEnd(exchange *requestExchange) {
	if !handler.checkGetRequest(exchange) {
		return
	}
	handler.forward(exchange, http.MethodGet, RoutePathLedgerEnd, nil, nil)
}

func (handler *Handler) serveParticipantID(exchange *requestExchange) {
	if !handler.checkGetRequest(exchange) {
		return
	}
	handler.forward(exchange, http.MethodGet, RoutePathParticipantID, nil, nil)
}

func (handler *Handler) serveUpdates(exchange *requestExchange) {
	query, rejection := parseUpdatesQuery(exchange.request.URL.RawQuery, handler.config.Limits.MaxPageLimit, handler.config.Limits.maxStreamIdleTimeout().Milliseconds())
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	body, rejection := readRequestBody(exchange.request)
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	offsets, rejection := parseUpdatesRequest(body, handler.config.ReadAsParty, handler.config.Limits.MaxRangeOffsets)
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	upstreamBody := mustMarshalJSON(upstreamUpdatesRequest{
		BeginExclusive: offsets.beginExclusive,
		EndInclusive:   offsets.endInclusive,
		UpdateFormat:   handler.updateFormat,
	})
	handler.forward(exchange, http.MethodPost, RoutePathUpdates, query.upstreamQuery(), upstreamBody)
}

func (handler *Handler) serveUpdateByID(exchange *requestExchange) {
	if rejection := requireNoQuery(exchange.request); rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	body, rejection := readRequestBody(exchange.request)
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	updateID, rejection := parseUpdateByIDRequest(body, handler.config.ReadAsParty)
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return
	}
	upstreamBody := mustMarshalJSON(upstreamUpdateByIDRequest{
		UpdateID:     updateID.String(),
		UpdateFormat: handler.updateFormat,
	})
	handler.forward(exchange, http.MethodPost, RoutePathUpdateByID, nil, upstreamBody)
}

func (handler *Handler) serveHealthz(ctx context.Context, exchange *requestExchange) {
	if !handler.checkGetRequest(exchange) {
		return
	}
	if err := handler.health.result(ctx); err != nil {
		exchange.internalErr = err
		writeJSONBody(exchange.writer, http.StatusServiceUnavailable, healthzBody{Status: healthzStatusUnavailable})
		return
	}
	writeJSONBody(exchange.writer, http.StatusOK, healthzBody{Status: healthzStatusOK})
}

// checkGetRequest refuses a query or a body on a GET route.
func (handler *Handler) checkGetRequest(exchange *requestExchange) bool {
	rejection := requireNoQuery(exchange.request)
	if rejection == nil {
		rejection = requireNoBody(exchange.request)
	}
	if rejection != nil {
		handler.rejectRequest(exchange, rejection)
		return false
	}
	return true
}

// forward sends one upstream request and returns its answer unchanged: the status, the JSON or text content type and
// the body.
func (handler *Handler) forward(exchange *requestExchange, method string, path string, query url.Values, body []byte) {
	startedAt := handler.now()
	response, err := handler.upstream.do(exchange.request.Context(), method, path, query, body)
	handler.metrics.upstreamRequestDuration.WithLabelValues(string(exchange.route)).Observe(handler.now().Sub(startedAt).Seconds())
	if err != nil {
		handler.writeUpstreamFailure(exchange, err)
		return
	}
	exchange.upstreamStatus = response.statusCode
	header := exchange.writer.Header()
	if contentType := passThroughContentType(response.contentType); contentType != "" {
		header.Set("Content-Type", contentType)
	}
	header.Set("Content-Length", strconv.Itoa(len(response.body)))
	exchange.writer.WriteHeader(response.statusCode)
	_, _ = exchange.writer.Write(response.body)
}

// passThroughContentType keeps a JSON or plain-text content type of the participant and drops each other one.
func passThroughContentType(contentType string) string {
	mediaType, _, err := mime.ParseMediaType(contentType)
	if err != nil {
		return ""
	}
	switch mediaType {
	case contentTypeJSON, "text/plain":
		return contentType
	default:
		return ""
	}
}

func (handler *Handler) writeUpstreamFailure(exchange *requestExchange, err error) {
	reason := upstreamFailureTransport
	var failure *upstreamFailure
	if errors.As(err, &failure) {
		reason = failure.reason
	}
	exchange.internalErr = err
	handler.metrics.upstreamFailures.WithLabelValues(string(exchange.route), string(reason)).Inc()
	switch reason {
	case upstreamFailureCanceled:
		// The client left. Nobody reads this answer; the status labels the metric and the log.
		exchange.writer.WriteHeader(statusClientClosedRequest)
	case upstreamFailureTimeout:
		writeProxyError(exchange, http.StatusGatewayTimeout, errorCodeUpstreamTimeout, "the participant did not answer in time")
	case upstreamFailureResponseTooLarge:
		writeProxyError(exchange, http.StatusBadGateway, errorCodeResponseTooLarge, "the participant answer is larger than the proxy admits; request a lower limit")
	case upstreamFailureTransport, upstreamFailureToken, upstreamFailureUnauthorized, upstreamFailureForbidden, upstreamFailureRedirect:
		writeProxyError(exchange, http.StatusBadGateway, errorCodeUpstreamUnavailable, "the participant is unavailable")
	default:
		panic(fmt.Sprintf("cantonindexerproxy: unknown upstream failure reason %q", reason))
	}
}

// rejectRequest refuses a request whose query or body the policy refused.
func (handler *Handler) rejectRequest(exchange *requestExchange, rejection *requestRejection) {
	reason := rejectionBadRequest
	switch rejection.statusCode {
	case http.StatusForbidden:
		reason = rejectionParty
	case http.StatusUnsupportedMediaType:
		reason = rejectionUnsupportedMedia
	}
	handler.reject(exchange, reason, rejection)
}

func (handler *Handler) reject(exchange *requestExchange, reason rejectionReason, rejection *requestRejection) {
	exchange.rejection = reason
	handler.metrics.rejections.WithLabelValues(string(reason)).Inc()
	writeProxyError(exchange, rejection.statusCode, rejection.code, rejection.cause)
}

func writeProxyError(exchange *requestExchange, statusCode int, code string, cause string) {
	writeJSONBody(exchange.writer, statusCode, proxyErrorBody{Code: code, Cause: cause, CorrelationID: exchange.requestID})
}

// finish counts the request and writes its log line. The line never holds a token, a request body or a response body.
func (handler *Handler) finish(exchange *requestExchange, startedAt time.Time) {
	statusCode := exchange.writer.statusCode
	if statusCode == 0 {
		statusCode = http.StatusOK
	}
	handler.metrics.countRequest(exchange.route, statusCode)
	path := exchange.request.URL.Path
	if exchange.route == routeOther {
		path = truncateForLog(path, maxLoggedPathBytes)
	}
	fields := []zap.Field{
		zap.String("requestId", exchange.requestID),
		zap.String("method", truncateForLog(exchange.request.Method, maxLoggedMethodBytes)),
		zap.String("path", path),
		zap.Int("status", statusCode),
		zap.Int64("durationMs", handler.now().Sub(startedAt).Milliseconds()),
		zap.String("client", exchange.client),
	}
	if exchange.upstreamStatus != 0 {
		fields = append(fields, zap.Int("upstreamStatus", exchange.upstreamStatus))
	}
	if exchange.rejection != "" {
		fields = append(fields, zap.String("rejection", string(exchange.rejection)))
	}
	if exchange.internalErr != nil {
		fields = append(fields, zap.Error(exchange.internalErr))
	}
	level := zapcore.InfoLevel
	switch {
	case statusCode == statusClientClosedRequest:
		level = zapcore.DebugLevel
	case statusCode >= http.StatusInternalServerError && exchange.upstreamStatus == 0:
		level = zapcore.WarnLevel
	}
	handler.logger.Log(level, "canton indexer proxy request", fields...)
}

func truncateForLog(clientValue string, maxBytes int) string {
	if len(clientValue) <= maxBytes {
		return clientValue
	}
	return clientValue[:maxBytes] + "..."
}

func writeJSONBody(writer http.ResponseWriter, statusCode int, body any) {
	encodedBody := mustMarshalJSON(body)
	writer.Header().Set("Content-Type", contentTypeJSON)
	writer.Header().Set("Content-Length", strconv.Itoa(len(encodedBody)))
	writer.WriteHeader(statusCode)
	_, _ = writer.Write(encodedBody)
}

// mustMarshalJSON encodes a value of a type of this package; such a value always encodes.
func mustMarshalJSON(value any) []byte {
	encoded, err := json.Marshal(value)
	if err != nil {
		panic(fmt.Sprintf("cantonindexerproxy: encode %T: %v", value, err))
	}
	return encoded
}

func newRequestID() string {
	var randomBytes [requestIDRandomByteCount]byte
	if _, err := rand.Read(randomBytes[:]); err != nil {
		panic(fmt.Sprintf("cantonindexerproxy: crypto/rand failed: %v", err))
	}
	return hex.EncodeToString(randomBytes[:])
}

// checkUpstreamLedgerEnd is the health check: the participant answers GET /v2/state/ledger-end with 200.
func (handler *Handler) checkUpstreamLedgerEnd(ctx context.Context) error {
	response, err := handler.upstream.do(ctx, http.MethodGet, RoutePathLedgerEnd, nil, nil)
	if err != nil {
		return err
	}
	if response.statusCode != http.StatusOK {
		return fmt.Errorf("the participant answered the ledger end read with %d", response.statusCode)
	}
	return nil
}

// healthProbe caches the health check result for healthCheckInterval, so the health route costs at most one upstream
// request per interval.
type healthProbe struct {
	check     func(context.Context) error
	now       func() time.Time
	mutex     sync.Mutex
	checked   bool
	checkedAt time.Time
	lastErr   error
}

func newHealthProbe(check func(context.Context) error, now func() time.Time) *healthProbe {
	return &healthProbe{check: check, now: now}
}

// result runs the check if the cached result is older than healthCheckInterval. Concurrent callers wait for one check.
func (probe *healthProbe) result(ctx context.Context) error {
	probe.mutex.Lock()
	defer probe.mutex.Unlock()
	if probe.checked && probe.now().Sub(probe.checkedAt) < healthCheckInterval {
		return probe.lastErr
	}
	checkCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), healthCheckTimeout)
	defer cancel()
	probe.lastErr = probe.check(checkCtx)
	probe.checkedAt = probe.now()
	probe.checked = true
	return probe.lastErr
}

package cantonindexerproxy

import (
	"bytes"
	"context"
	"crypto/tls"
	"crypto/x509"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/netip"
	"net/url"
	"os"
	"strings"
	"sync"
	"time"

	"golang.org/x/oauth2"

	"github.com/certusone/wormhole/node/pkg/common"
)

// maxUpstreamFileBytes bounds each CA, certificate and key file.
const maxUpstreamFileBytes = 1 << 20

// BearerTokenSource supplies the bearer token of the proxy's own Ledger API user.
type BearerTokenSource interface {
	// BearerToken returns a token that is valid now. It returns the error of ctx when ctx ends before a token is
	// available.
	BearerToken(ctx context.Context) (string, error)
	// DiscardToken is called after the participant refused token. It reports whether the next BearerToken can return
	// another token; if not, a second request with a token of this source gets the same refusal.
	DiscardToken(token string) bool
}

// UpstreamConfig is the connection to the JSON Ledger API of the participant.
type UpstreamConfig struct {
	// BaseURL is the JSON Ledger API base URL from ParseUpstreamBaseURL. The proxy appends /v2/... to its path.
	BaseURL *url.URL
	// TLSConfig is nil for an http BaseURL.
	TLSConfig *tls.Config
	// Tokens is nil when the participant needs no token (a local development participant).
	Tokens BearerTokenSource
}

// ParseUpstreamBaseURL accepts an absolute https URL, or an http URL whose host is a loopback IP address.
// A path is kept: the JSON Ledger API can serve under a path prefix.
// SECURITY: the proxy sends its bearer token on each request, so plaintext is admitted only on the same host.
func ParseUpstreamBaseURL(rawURL string) (*url.URL, error) {
	baseURL, err := url.Parse(rawURL)
	if err != nil {
		return nil, errors.New("the JSON Ledger API URL does not parse")
	}
	if baseURL.Opaque != "" || baseURL.Host == "" {
		return nil, errors.New("the JSON Ledger API URL must be absolute, with //host")
	}
	if baseURL.User != nil {
		return nil, errors.New("the JSON Ledger API URL must not contain user information")
	}
	if baseURL.RawQuery != "" || baseURL.ForceQuery || baseURL.Fragment != "" || strings.ContainsRune(rawURL, '#') {
		return nil, errors.New("the JSON Ledger API URL must not have a query or a fragment")
	}
	switch baseURL.Scheme {
	case "https":
	case "http":
		host, parseErr := netip.ParseAddr(baseURL.Hostname())
		if parseErr != nil || !host.IsLoopback() {
			return nil, errors.New("the JSON Ledger API URL must use https; http is admitted only to a loopback IP address")
		}
	default:
		return nil, errors.New("the JSON Ledger API URL must use https")
	}
	baseURL.Path = strings.TrimRight(baseURL.Path, "/")
	baseURL.RawPath = ""
	return baseURL, nil
}

// NewUpstreamTLSConfig returns the TLS configuration of the upstream connection: TLS 1.2 or later, the CA bundle of
// caFile instead of the system roots when caFile is set, and the client certificate for mutual TLS when certFile and
// keyFile are set.
func NewUpstreamTLSConfig(caFile string, certFile string, keyFile string) (*tls.Config, error) {
	tlsConfig := &tls.Config{MinVersion: tls.VersionTLS12}
	if caFile != "" {
		caBundle, err := readFileAtMost(caFile, maxUpstreamFileBytes)
		if err != nil {
			return nil, fmt.Errorf("CA file: %w", err)
		}
		rootCAs := x509.NewCertPool()
		if !rootCAs.AppendCertsFromPEM(caBundle) {
			return nil, errors.New("CA file holds no PEM certificate")
		}
		tlsConfig.RootCAs = rootCAs
	}
	if (certFile == "") != (keyFile == "") {
		return nil, errors.New("give the client certificate file and the client key file together")
	}
	if certFile != "" {
		certificatePEM, err := readFileAtMost(certFile, maxUpstreamFileBytes)
		if err != nil {
			return nil, fmt.Errorf("client certificate file: %w", err)
		}
		keyPEM, err := readFileAtMost(keyFile, maxUpstreamFileBytes)
		if err != nil {
			return nil, fmt.Errorf("client key file: %w", err)
		}
		clientCertificate, err := tls.X509KeyPair(certificatePEM, keyPEM)
		if err != nil {
			return nil, errors.New("the client certificate and key do not form a key pair")
		}
		tlsConfig.Certificates = []tls.Certificate{clientCertificate}
	}
	return tlsConfig, nil
}

func readFileAtMost(path string, maxBytes int64) ([]byte, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	return readAtMost(file, maxBytes)
}

// errResponseTooLarge is the error of a body above its byte bound.
var errResponseTooLarge = errors.New("body is larger than its byte bound")

// readAtMost reads source to its end, or fails with errResponseTooLarge above maxBytes.
// maxBytes is at most common.MaxSafeInputSize (Limits.Check, maxUpstreamFileBytes).
func readAtMost(source io.Reader, maxBytes int64) ([]byte, error) {
	body, err := common.SafeReadN(source, int(maxBytes))
	if errors.Is(err, common.ErrInputTooLarge) {
		return nil, errResponseTooLarge
	}
	return body, err
}

// upstreamFailureReason is the metric label of a failed upstream request.
type upstreamFailureReason string

const (
	upstreamFailureTransport        upstreamFailureReason = "transport"
	upstreamFailureTimeout          upstreamFailureReason = "timeout"
	upstreamFailureCanceled         upstreamFailureReason = "canceled"
	upstreamFailureResponseTooLarge upstreamFailureReason = "response_too_large"
	upstreamFailureToken            upstreamFailureReason = "token"
	upstreamFailureUnauthorized     upstreamFailureReason = "unauthorized"
	upstreamFailureForbidden        upstreamFailureReason = "forbidden"
	upstreamFailureRedirect         upstreamFailureReason = "redirect"
)

// upstreamFailure is an upstream request without an answer that the proxy can return.
type upstreamFailure struct {
	reason upstreamFailureReason
	err    error
}

func (failure *upstreamFailure) Error() string {
	return fmt.Sprintf("upstream %s: %v", failure.reason, failure.err)
}

func (failure *upstreamFailure) Unwrap() error { return failure.err }

// upstreamResponse is one complete upstream answer.
type upstreamResponse struct {
	statusCode  int
	contentType string
	body        []byte
}

// upstreamClient sends the requests of the proxy to the participant.
type upstreamClient struct {
	baseURL    *url.URL
	httpClient *http.Client
	tokens     BearerTokenSource
	limits     Limits
}

func newUpstreamClient(config UpstreamConfig, limits Limits) (*upstreamClient, error) {
	if config.BaseURL == nil {
		return nil, errors.New("no upstream base URL")
	}
	if _, err := ParseUpstreamBaseURL(config.BaseURL.String()); err != nil {
		return nil, err
	}
	if config.BaseURL.Scheme == "http" && config.TLSConfig != nil {
		return nil, errors.New("TLS configuration for an http upstream")
	}
	transport := &http.Transport{
		// SECURITY: no proxy from the environment. The participant is on a private link.
		Proxy:               nil,
		TLSClientConfig:     config.TLSConfig,
		ForceAttemptHTTP2:   true,
		MaxIdleConns:        limits.MaxConcurrentRequests,
		MaxIdleConnsPerHost: limits.MaxConcurrentRequests,
		IdleConnTimeout:     httpIdleTimeout,
	}
	return &upstreamClient{
		baseURL: config.BaseURL,
		httpClient: &http.Client{
			Transport: transport,
			// A redirect reaches the proxy as a 3xx answer, which it refuses. Following it would send the token on.
			CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse },
		},
		tokens: config.Tokens,
		limits: limits,
	}, nil
}

// do sends one request. After a 401, it discards the token and, if the token source can give another token, sends the
// request once more.
// A 401, a 403 or a 3xx answer is a fault of the proxy configuration, not an answer for the client.
func (client *upstreamClient) do(ctx context.Context, method string, path string, query url.Values, body []byte) (upstreamResponse, error) {
	response, sentToken, err := client.doOnce(ctx, method, path, query, body)
	if err == nil && response.statusCode == http.StatusUnauthorized && client.tokens != nil && client.tokens.DiscardToken(sentToken) {
		response, _, err = client.doOnce(ctx, method, path, query, body)
	}
	if err != nil {
		return upstreamResponse{}, err
	}
	switch {
	case response.statusCode == http.StatusUnauthorized:
		return upstreamResponse{}, &upstreamFailure{reason: upstreamFailureUnauthorized, err: errors.New("the participant refused the token of the proxy")}
	case response.statusCode == http.StatusForbidden:
		return upstreamResponse{}, &upstreamFailure{reason: upstreamFailureForbidden, err: errors.New("the ledger user of the proxy lacks a right")}
	case response.statusCode >= 300 && response.statusCode <= 399:
		return upstreamResponse{}, &upstreamFailure{reason: upstreamFailureRedirect, err: fmt.Errorf("the participant answered %d", response.statusCode)}
	}
	return response, nil
}

func (client *upstreamClient) doOnce(ctx context.Context, method string, path string, query url.Values, body []byte) (upstreamResponse, string, error) {
	requestCtx, cancel := context.WithTimeout(ctx, client.limits.UpstreamTimeout)
	defer cancel()
	target := *client.baseURL
	target.Path = client.baseURL.Path + path
	target.RawQuery = query.Encode()
	var bodyReader io.Reader
	if body != nil {
		bodyReader = bytes.NewReader(body)
	}
	request, err := http.NewRequestWithContext(requestCtx, method, target.String(), bodyReader)
	if err != nil {
		return upstreamResponse{}, "", &upstreamFailure{reason: upstreamFailureTransport, err: err}
	}
	request.Header.Set("Accept", contentTypeJSON)
	if body != nil {
		request.Header.Set("Content-Type", contentTypeJSON)
	}
	token := ""
	if client.tokens != nil {
		token, err = client.tokens.BearerToken(requestCtx)
		if err != nil {
			return upstreamResponse{}, "", client.failureOf(ctx, requestCtx, upstreamFailureToken, err)
		}
		request.Header.Set("Authorization", "Bearer "+token)
	}
	response, err := client.httpClient.Do(request)
	if err != nil {
		return upstreamResponse{}, token, client.failureOf(ctx, requestCtx, upstreamFailureTransport, err)
	}
	defer response.Body.Close()
	responseBody, err := readAtMost(response.Body, client.limits.MaxResponseBytes)
	if errors.Is(err, errResponseTooLarge) {
		return upstreamResponse{}, token, &upstreamFailure{reason: upstreamFailureResponseTooLarge, err: fmt.Errorf("the response is larger than %d bytes", client.limits.MaxResponseBytes)}
	}
	if err != nil {
		return upstreamResponse{}, token, client.failureOf(ctx, requestCtx, upstreamFailureTransport, err)
	}
	return upstreamResponse{statusCode: response.StatusCode, contentType: response.Header.Get("Content-Type"), body: responseBody}, token, nil
}

// failureOf tells a client cancel and an upstream timeout apart from other failures.
func (client *upstreamClient) failureOf(clientCtx context.Context, requestCtx context.Context, reason upstreamFailureReason, err error) error {
	switch {
	case clientCtx.Err() != nil:
		return &upstreamFailure{reason: upstreamFailureCanceled, err: err}
	case errors.Is(requestCtx.Err(), context.DeadlineExceeded):
		return &upstreamFailure{reason: upstreamFailureTimeout, err: err}
	default:
		return &upstreamFailure{reason: reason, err: err}
	}
}

// tokenReplaceMinInterval is the shortest time between two replacements of a refused token. A participant that refuses
// each token (for example with a wrong audience) thus costs the token endpoint one request per interval, not one
// request per client request and per health check.
const tokenReplaceMinInterval = time.Minute

// OAuthBearerTokenSource returns the tokens of a client-credentials token source.
//
// It keeps the token until the token expires or the participant refuses it. At most one token request is in progress:
// the callers that need a token wait for that request, each within its own context. After the participant refuses a
// token, it replaces the source, so that the next request fetches a new token instead of the cached one, but at most
// once per tokenReplaceMinInterval.
type OAuthBearerTokenSource struct {
	newSource func() oauth2.TokenSource
	now       func() time.Time
	mutex     sync.Mutex
	source    oauth2.TokenSource
	// cached is the last token of source; nil before the first token and after a replacement.
	cached *oauth2.Token
	// fetch is the token request in progress, or nil.
	fetch *oauthTokenFetch
	// replacedAt is the time of the last replacement; the zero time before the first one.
	replacedAt time.Time
}

// oauthTokenFetch is one token request. token and err are set before done closes.
type oauthTokenFetch struct {
	done  chan struct{}
	token *oauth2.Token
	err   error
}

// NewOAuthBearerTokenSource calls newSource now and after each replaced token.
func NewOAuthBearerTokenSource(newSource func() oauth2.TokenSource) *OAuthBearerTokenSource {
	if newSource == nil {
		panic("cantonindexerproxy: OAuth bearer token source without a token source")
	}
	return &OAuthBearerTokenSource{newSource: newSource, now: time.Now, source: newSource()}
}

// BearerToken returns the cached token, or waits for a token request until ctx ends.
//
// The token request itself does not end with ctx: the timeout of the token client bounds it (30 s for
// cantonclient.NewOAuthTokenSource), and a later caller gets its token. Thus a slow token endpoint holds a caller only
// for the time of its own context.
func (tokens *OAuthBearerTokenSource) BearerToken(ctx context.Context) (string, error) {
	tokens.mutex.Lock()
	if tokens.cached.Valid() {
		accessToken := tokens.cached.AccessToken
		tokens.mutex.Unlock()
		return accessToken, nil
	}
	fetch := tokens.fetch
	if fetch == nil {
		fetch = &oauthTokenFetch{done: make(chan struct{})}
		tokens.fetch = fetch
		go tokens.runFetch(fetch, tokens.source)
	}
	tokens.mutex.Unlock()
	select {
	case <-fetch.done:
	case <-ctx.Done():
		return "", fmt.Errorf("no answer of the token endpoint yet: %w", ctx.Err())
	}
	if fetch.err != nil {
		return "", fetch.err
	}
	return fetch.token.AccessToken, nil
}

// runFetch requests one token from source and gives the result to each caller that waits for fetch.
func (tokens *OAuthBearerTokenSource) runFetch(fetch *oauthTokenFetch, source oauth2.TokenSource) {
	token, err := source.Token()
	if err == nil && !token.Valid() {
		err = errors.New("the token endpoint returned no valid access token")
	}
	tokens.mutex.Lock()
	fetch.token, fetch.err = token, err
	if err == nil {
		tokens.cached = token
	}
	tokens.fetch = nil
	tokens.mutex.Unlock()
	close(fetch.done)
}

// DiscardToken replaces the token source if token is the cached token and the last replacement is at least
// tokenReplaceMinInterval ago. It reports whether the next BearerToken can return another token than token.
func (tokens *OAuthBearerTokenSource) DiscardToken(token string) bool {
	tokens.mutex.Lock()
	defer tokens.mutex.Unlock()
	if token == "" {
		return false
	}
	if tokens.cached == nil || tokens.cached.AccessToken != token {
		// Another request already replaced this token.
		return true
	}
	now := tokens.now()
	if !tokens.replacedAt.IsZero() && now.Sub(tokens.replacedAt) < tokenReplaceMinInterval {
		return false
	}
	tokens.source = tokens.newSource()
	tokens.cached = nil
	tokens.replacedAt = now
	return true
}

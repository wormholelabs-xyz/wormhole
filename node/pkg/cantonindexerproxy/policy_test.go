package cantonindexerproxy

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"errors"
	"fmt"
	"math/big"
	"net/http"
	"net/http/httptest"
	"net/netip"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/stretchr/testify/require"
	"golang.org/x/oauth2"
)

func TestParsePrefixList(t *testing.T) {
	prefixes, err := ParsePrefixList(" 10.0.0.0/24, 192.0.2.7 ,2001:db8::/32,::ffff:198.51.100.1")
	require.NoError(t, err)
	require.Equal(t, []netip.Prefix{
		netip.MustParsePrefix("10.0.0.0/24"),
		netip.MustParsePrefix("192.0.2.7/32"),
		netip.MustParsePrefix("2001:db8::/32"),
		netip.MustParsePrefix("198.51.100.1/32"),
	}, prefixes)

	prefixes, err = ParsePrefixList("  ")
	require.NoError(t, err)
	require.Empty(t, prefixes)

	// An IPv4-mapped prefix becomes its IPv4 form. As an IPv6 prefix, it would contain no client address, because
	// clientAddress gives an IPv4 client in its IPv4 form.
	prefixes, err = ParsePrefixList("::ffff:203.0.113.0/124,::ffff:10.0.0.0/104,::ffff:192.0.2.7/128,::ffff:0.0.0.0/96")
	require.NoError(t, err)
	require.Equal(t, []netip.Prefix{
		netip.MustParsePrefix("203.0.113.0/28"),
		netip.MustParsePrefix("10.0.0.0/8"),
		netip.MustParsePrefix("192.0.2.7/32"),
		netip.MustParsePrefix("0.0.0.0/0"),
	}, prefixes)
	mappedPolicy := ClientAddressPolicy{Allowlist: prefixes[:1], TrustedProxies: prefixes[1:2]}
	viaMappedEdge := httptest.NewRequestWithContext(t.Context(), http.MethodGet, "/", nil)
	viaMappedEdge.RemoteAddr = "[::ffff:10.1.2.3]:1"
	viaMappedEdge.Header.Set(forwardedForHeaderName, "::ffff:203.0.113.9")
	client, err := mappedPolicy.clientAddress(viaMappedEdge)
	require.NoError(t, err)
	require.Equal(t, netip.MustParseAddr("203.0.113.9"), client)
	require.True(t, mappedPolicy.admits(client))
	require.False(t, mappedPolicy.admits(netip.MustParseAddr("203.0.113.16")))

	for _, invalid := range []string{"10.0.0.1/8", "10.0.0.0/33", "host.example", "10.0.0.0/24,,10.0.1.0/24", "fe80::1%eth0", "10.0.0.0/24,", "::ffff:203.0.113.1/124", "::ffff:0.0.0.0/95"} {
		_, err := ParsePrefixList(invalid)
		require.Error(t, err, invalid)
	}
}

func TestClientAddress(t *testing.T) {
	policy := ClientAddressPolicy{
		Allowlist:      []netip.Prefix{netip.MustParsePrefix("10.0.0.0/24")},
		TrustedProxies: []netip.Prefix{netip.MustParsePrefix("127.0.0.1/32"), netip.MustParsePrefix("172.16.0.0/12")},
	}
	testCases := []struct {
		name            string
		remoteAddress   string
		forwardedFor    []string
		expectedAddress string
		expectError     bool
	}{
		{name: "direct client", remoteAddress: "10.0.0.5:1", expectedAddress: "10.0.0.5"},
		{name: "direct client with a forged header", remoteAddress: "192.0.2.1:1", forwardedFor: []string{"10.0.0.5"}, expectedAddress: "192.0.2.1"},
		{name: "IPv4-mapped peer", remoteAddress: "[::ffff:10.0.0.5]:1", expectedAddress: "10.0.0.5"},
		{name: "trusted peer without the header", remoteAddress: "127.0.0.1:1", expectedAddress: "127.0.0.1"},
		{name: "one edge", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.5"}, expectedAddress: "10.0.0.5"},
		{name: "client prepends a forged entry", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.9, 192.0.2.1"}, expectedAddress: "192.0.2.1"},
		{name: "two trusted hops", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.5, 172.16.0.3"}, expectedAddress: "10.0.0.5"},
		{name: "two header lines", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.5", "172.16.0.3"}, expectedAddress: "10.0.0.5"},
		{name: "garbage left of the client is not read", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"garbage, 10.0.0.5"}, expectedAddress: "10.0.0.5"},
		{name: "only trusted hops", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"172.16.0.4, 172.16.0.3"}, expectedAddress: "172.16.0.4"},
		{name: "malformed entry", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.5:443"}, expectError: true},
		{name: "empty entry", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.5, "}, expectError: true},
		{name: "too many entries", remoteAddress: "127.0.0.1:1", forwardedFor: []string{"10.0.0.1" + repeatString(",10.0.0.1", maxForwardedForEntries)}, expectError: true},
		{name: "malformed peer", remoteAddress: "pipe", expectError: true},
	}
	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			request := httptest.NewRequestWithContext(t.Context(), http.MethodGet, "/", nil)
			request.RemoteAddr = testCase.remoteAddress
			for _, value := range testCase.forwardedFor {
				request.Header.Add(forwardedForHeaderName, value)
			}
			address, err := policy.clientAddress(request)
			if testCase.expectError {
				require.ErrorIs(t, err, errMalformedClientAddress)
				return
			}
			require.NoError(t, err)
			require.Equal(t, netip.MustParseAddr(testCase.expectedAddress), address)
		})
	}
}

func repeatString(text string, count int) string {
	repeated := ""
	for range count {
		repeated += text
	}
	return repeated
}

func TestParseUpstreamBaseURL(t *testing.T) {
	for raw, expected := range map[string]string{
		"https://participant.internal:7575":         "https://participant.internal:7575",
		"https://participant.internal:7575/prefix/": "https://participant.internal:7575/prefix",
		"http://127.0.0.1:7575":                     "http://127.0.0.1:7575",
		"http://[::1]:7575":                         "http://[::1]:7575",
	} {
		baseURL, err := ParseUpstreamBaseURL(raw)
		require.NoError(t, err, raw)
		require.Equal(t, expected, baseURL.String())
	}
	for _, raw := range []string{
		"http://participant.internal:7575",
		"http://localhost:7575",
		"ftp://participant.internal",
		"https://user:secret@participant.internal",
		"https://participant.internal?x=1",
		"https://participant.internal#fragment",
		"participant.internal:7575",
		"https:///path",
	} {
		_, err := ParseUpstreamBaseURL(raw)
		require.Error(t, err, raw)
	}
}

func TestClientRateLimiter(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	limiter := newClientRateLimiter(120, func() time.Time { return now })
	require.Equal(t, 20, limiter.burst, "ten seconds of 2 per second")
	for range 20 {
		admitted, _ := limiter.admit("10.0.0.5")
		require.True(t, admitted)
	}
	admitted, retryAfter := limiter.admit("10.0.0.5")
	require.False(t, admitted)
	require.Equal(t, 500*time.Millisecond, retryAfter)
	require.Equal(t, 1, retryAfterSeconds(retryAfter))
	now = now.Add(time.Second)
	admitted, _ = limiter.admit("10.0.0.5")
	require.True(t, admitted, "two new requests per second")
}

func TestClientRateLimiterBoundsItsClients(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	limiter := newClientRateLimiter(60, func() time.Time { return now })
	for index := range maxTrackedClients {
		admitted, _ := limiter.admit(netip.AddrFrom4([4]byte{10, byte(index >> 16), byte(index >> 8), byte(index)}).String())
		require.True(t, admitted)
	}
	// The table is full of active clients: new clients share the overflow limiter.
	for range limiter.burst {
		admitted, _ := limiter.admit("192.0.2.1")
		require.True(t, admitted)
	}
	admitted, _ := limiter.admit("192.0.2.2")
	require.False(t, admitted, "the overflow limiter is shared")
	require.Len(t, limiter.limiters, maxTrackedClients+1)

	// Idle clients are removed first.
	now = now.Add(idleClientLimiterAge + time.Second)
	admitted, _ = limiter.admit("192.0.2.3")
	require.True(t, admitted)
	require.LessOrEqual(t, len(limiter.limiters), 3)
}

type countingTokenSource struct {
	token string
	err   error
}

func (source *countingTokenSource) Token() (*oauth2.Token, error) {
	if source.err != nil {
		return nil, source.err
	}
	return &oauth2.Token{AccessToken: source.token, Expiry: time.Now().Add(time.Hour)}, nil
}

func TestOAuthBearerTokenSourceReplacesARefusedToken(t *testing.T) {
	issued := 0
	tokens := NewOAuthBearerTokenSource(func() oauth2.TokenSource {
		issued++
		return &countingTokenSource{token: fmt.Sprintf("token-%d", issued)}
	})
	token, err := tokens.BearerToken(t.Context())
	require.NoError(t, err)
	require.Equal(t, "token-1", token)
	require.True(t, tokens.DiscardToken("another-token"), "the cached token is another token already")
	token, err = tokens.BearerToken(t.Context())
	require.NoError(t, err)
	require.Equal(t, "token-1", token, "a stale discard does not replace the source")
	require.False(t, tokens.DiscardToken(""))
	require.True(t, tokens.DiscardToken("token-1"))
	token, err = tokens.BearerToken(t.Context())
	require.NoError(t, err)
	require.Equal(t, "token-2", token)
	require.Equal(t, 2, issued)

	failing := NewOAuthBearerTokenSource(func() oauth2.TokenSource { return &countingTokenSource{err: errors.New("idp down")} })
	_, err = failing.BearerToken(t.Context())
	require.Error(t, err)
	empty := NewOAuthBearerTokenSource(func() oauth2.TokenSource { return &countingTokenSource{} })
	_, err = empty.BearerToken(t.Context())
	require.Error(t, err)
}

// A participant that refuses each token costs the token endpoint one request per tokenReplaceMinInterval.
func TestOAuthBearerTokenSourceReplacesARefusedTokenOncePerInterval(t *testing.T) {
	issued := 0
	tokens := NewOAuthBearerTokenSource(func() oauth2.TokenSource {
		issued++
		return &countingTokenSource{token: fmt.Sprintf("token-%d", issued)}
	})
	now := time.Unix(1_000_000, 0)
	tokens.now = func() time.Time { return now }
	nextToken := func() string {
		token, err := tokens.BearerToken(t.Context())
		require.NoError(t, err)
		return token
	}
	require.Equal(t, "token-1", nextToken())
	require.True(t, tokens.DiscardToken("token-1"), "the first refusal replaces the token")
	require.Equal(t, "token-2", nextToken())
	// Each later request and health check in the interval gets the same refusal.
	for range 100 {
		require.False(t, tokens.DiscardToken("token-2"))
		require.Equal(t, "token-2", nextToken())
		now = now.Add(tokenReplaceMinInterval / 200)
	}
	// A request that still holds the replaced token can send again with the newer one.
	require.True(t, tokens.DiscardToken("token-1"))
	require.Equal(t, 2, issued)

	now = now.Add(tokenReplaceMinInterval)
	require.True(t, tokens.DiscardToken("token-2"))
	require.Equal(t, "token-3", nextToken())
	require.False(t, tokens.DiscardToken("token-3"))
	require.Equal(t, 3, issued)
}

// gatedTokenSource is a token endpoint that answers after release closes.
type gatedTokenSource struct {
	release  chan struct{}
	requests chan struct{}
}

func (source *gatedTokenSource) Token() (*oauth2.Token, error) {
	source.requests <- struct{}{}
	<-source.release
	return &oauth2.Token{AccessToken: "slow-token", Expiry: time.Now().Add(time.Hour)}, nil
}

func TestOAuthBearerTokenSourceWaitsOnlyForTheContextOfTheCaller(t *testing.T) {
	const callerCount = 4
	source := &gatedTokenSource{release: make(chan struct{}), requests: make(chan struct{}, callerCount+1)}
	tokens := NewOAuthBearerTokenSource(func() oauth2.TokenSource { return source })

	callerCtx, cancelCaller := context.WithCancel(t.Context())
	callerErrors := make(chan error, callerCount)
	for range callerCount {
		go func() {
			_, err := tokens.BearerToken(callerCtx)
			callerErrors <- err
		}()
	}
	<-source.requests
	cancelCaller()
	for range callerCount {
		require.ErrorIs(t, <-callerErrors, context.Canceled)
	}
	require.Empty(t, source.requests, "the callers shared one token request")

	// The token request goes on. A later caller waits for it and gets its token.
	later := make(chan string, 1)
	go func() {
		token, err := tokens.BearerToken(t.Context())
		if err != nil {
			token = err.Error()
		}
		later <- token
	}()
	close(source.release)
	require.Equal(t, "slow-token", <-later)
	token, err := tokens.BearerToken(t.Context())
	require.NoError(t, err)
	require.Equal(t, "slow-token", token)
	require.Empty(t, source.requests, "the token is cached")
}

func TestNewUpstreamTLSConfig(t *testing.T) {
	directory := t.TempDir()
	certificatePath, keyPath := writeSelfSignedCertificate(t, directory)

	tlsConfig, err := NewUpstreamTLSConfig("", "", "")
	require.NoError(t, err)
	require.Nil(t, tlsConfig.RootCAs, "the system roots")
	require.Empty(t, tlsConfig.Certificates)

	tlsConfig, err = NewUpstreamTLSConfig(certificatePath, certificatePath, keyPath)
	require.NoError(t, err)
	require.NotNil(t, tlsConfig.RootCAs)
	require.Len(t, tlsConfig.Certificates, 1)

	notPEM := filepath.Join(directory, "not.pem")
	require.NoError(t, os.WriteFile(notPEM, []byte("not a certificate"), 0o600))
	for name, files := range map[string][3]string{
		"CA file without PEM":     {notPEM, "", ""},
		"missing CA file":         {filepath.Join(directory, "missing.pem"), "", ""},
		"certificate without key": {"", certificatePath, ""},
		"key without certificate": {"", "", keyPath},
		"key that does not match": {"", certificatePath, notPEM},
	} {
		_, err := NewUpstreamTLSConfig(files[0], files[1], files[2])
		require.Error(t, err, name)
	}
}

func writeSelfSignedCertificate(t *testing.T, directory string) (string, string) {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	require.NoError(t, err)
	template := &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: "participant.internal"},
		DNSNames:              []string{"participant.internal"},
		KeyUsage:              x509.KeyUsageDigitalSignature | x509.KeyUsageCertSign,
		ExtKeyUsage:           []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth, x509.ExtKeyUsageClientAuth},
		NotBefore:             time.Now().Add(-time.Hour),
		NotAfter:              time.Now().Add(time.Hour),
		IsCA:                  true,
		BasicConstraintsValid: true,
	}
	certificateDER, err := x509.CreateCertificate(rand.Reader, template, template, &key.PublicKey, key)
	require.NoError(t, err)
	keyDER, err := x509.MarshalPKCS8PrivateKey(key)
	require.NoError(t, err)
	certificatePath := filepath.Join(directory, "certificate.pem")
	keyPath := filepath.Join(directory, "key.pem")
	require.NoError(t, os.WriteFile(certificatePath, pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: certificateDER}), 0o600))
	require.NoError(t, os.WriteFile(keyPath, pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: keyDER}), 0o600))
	return certificatePath, keyPath
}

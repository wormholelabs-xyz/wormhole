package cantonclient

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"net/url"
	"strings"
	"time"
	"unicode"
	"unicode/utf8"

	"golang.org/x/oauth2"
	"golang.org/x/oauth2/clientcredentials"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials"
	"google.golang.org/grpc/credentials/oauth"
)

// OAuthAudience is the optional `audience` parameter of the token request; the zero value sends none.
type OAuthAudience struct {
	value string
}

// ParseOAuthAudience accepts an empty string or text without invalid UTF-8, whitespace or control characters.
func ParseOAuthAudience(rawAudience string) (OAuthAudience, error) {
	if rawAudience == "" {
		return OAuthAudience{}, nil
	}
	if !utf8.ValidString(rawAudience) {
		return OAuthAudience{}, fmt.Errorf("OAuth audience %q is not valid UTF-8", rawAudience)
	}
	for _, audienceRune := range rawAudience {
		if unicode.IsSpace(audienceRune) {
			return OAuthAudience{}, fmt.Errorf("OAuth audience %q contains whitespace", rawAudience)
		}
		if unicode.IsControl(audienceRune) {
			return OAuthAudience{}, fmt.Errorf("OAuth audience %q contains a control character", rawAudience)
		}
	}
	return OAuthAudience{value: rawAudience}, nil
}

func (audience OAuthAudience) IsSet() bool {
	return audience.value != ""
}

func (audience OAuthAudience) String() string {
	return audience.value
}

// OAuthTokenURL is the absolute https URL of an OAuth2 token endpoint. Each token request sends the client secret to it.
type OAuthTokenURL struct {
	value string
}

// ParseOAuthTokenURL accepts an absolute https URL with a host name and an optional port, path and query.
// SECURITY: http sends the client secret in plaintext; user information leaks into logs, so no error repeats the URL.
// RFC 6749 section 3.2 forbids a fragment.
func ParseOAuthTokenURL(rawTokenURL string) (OAuthTokenURL, error) {
	if rawTokenURL == "" {
		return OAuthTokenURL{}, errors.New("OAuth token URL is empty")
	}
	if !utf8.ValidString(rawTokenURL) {
		return OAuthTokenURL{}, errors.New("OAuth token URL is not valid UTF-8")
	}
	for _, tokenURLRune := range rawTokenURL {
		if unicode.IsSpace(tokenURLRune) {
			return OAuthTokenURL{}, errors.New("OAuth token URL contains whitespace")
		}
		if unicode.IsControl(tokenURLRune) {
			return OAuthTokenURL{}, errors.New("OAuth token URL contains a control character")
		}
	}
	parsedTokenURL, err := url.Parse(rawTokenURL)
	if err != nil {
		return OAuthTokenURL{}, errors.New("OAuth token URL does not parse as a URL")
	}
	if parsedTokenURL.Scheme != "https" {
		return OAuthTokenURL{}, errors.New("OAuth token URL must use https")
	}
	if parsedTokenURL.Opaque != "" {
		return OAuthTokenURL{}, errors.New("OAuth token URL must be an absolute URL with //host")
	}
	if parsedTokenURL.User != nil {
		return OAuthTokenURL{}, errors.New("OAuth token URL contains user information; pass the client id and secret in their own flags")
	}
	if parsedTokenURL.Hostname() == "" {
		return OAuthTokenURL{}, errors.New("OAuth token URL has no host name")
	}
	if strings.ContainsRune(rawTokenURL, '#') {
		return OAuthTokenURL{}, errors.New("OAuth token URL contains a fragment")
	}
	return OAuthTokenURL{value: rawTokenURL}, nil
}

func (tokenURL OAuthTokenURL) String() string {
	return tokenURL.value
}

// OAuthClientCredentials are the parameters of the OAuth2 client-credentials grant for the Ledger API.
type OAuthClientCredentials struct {
	TokenURL     OAuthTokenURL
	ClientID     string
	ClientSecret string
	Audience     OAuthAudience
}

// newOAuthPerRPCCredentials attaches a cached, self-refreshing bearer token to every new call.
// An open stream ends when its token expires; the watcher resubscribes from the last offset.
func newOAuthPerRPCCredentials(ctx context.Context, clientCredentials OAuthClientCredentials) credentials.PerRPCCredentials {
	return oauth.TokenSource{TokenSource: newClientCredentialsTokenSource(ctx, clientCredentials, nil)}
}

// oauthTokenRequestTimeout bounds one token request, including the TLS handshake and the response body.
const oauthTokenRequestTimeout = 30 * time.Second

// newOAuthTokenHTTPClient returns the token request client; a nil transport selects http.DefaultTransport.
func newOAuthTokenHTTPClient(transport http.RoundTripper) *http.Client {
	return &http.Client{
		Transport:     transport,
		Timeout:       oauthTokenRequestTimeout,
		CheckRedirect: refuseOAuthTokenEndpointRedirect,
	}
}

// refuseOAuthTokenEndpointRedirect fails every redirect of the token request.
// SECURITY: a 307 or 308 redirect resends the client secret to the redirect target.
func refuseOAuthTokenEndpointRedirect(_ *http.Request, _ []*http.Request) error {
	return errors.New("OAuth token endpoint answered with a redirect; token requests do not follow redirects")
}

// newClientCredentialsTokenSource returns a caching token source; tests pass the transport of an httptest TLS server.
func newClientCredentialsTokenSource(ctx context.Context, clientCredentials OAuthClientCredentials, tokenEndpointTransport http.RoundTripper) oauth2.TokenSource {
	// SECURITY: Do not pass an OAuthTokenURL that ParseOAuthTokenURL did not make.
	if _, err := ParseOAuthTokenURL(clientCredentials.TokenURL.value); err != nil {
		panic(fmt.Sprintf("cantonclient: OAuth token URL was not made by ParseOAuthTokenURL: %v", err))
	}
	clientCredentialsConfig := &clientcredentials.Config{
		TokenURL:     clientCredentials.TokenURL.String(),
		ClientID:     clientCredentials.ClientID,
		ClientSecret: clientCredentials.ClientSecret,
	}
	if clientCredentials.Audience.IsSet() {
		clientCredentialsConfig.EndpointParams = url.Values{"audience": {clientCredentials.Audience.String()}}
	}
	tokenRequestContext := context.WithValue(ctx, oauth2.HTTPClient, newOAuthTokenHTTPClient(tokenEndpointTransport))
	return clientCredentialsConfig.TokenSource(tokenRequestContext)
}

// NewOAuthTokenSource returns a caching client-credentials token source for an HTTP client of the JSON Ledger API.
// Each token request uses the token client of the gRPC path: a 30 s timeout and no redirects.
func NewOAuthTokenSource(ctx context.Context, clientCredentials OAuthClientCredentials) oauth2.TokenSource {
	return newClientCredentialsTokenSource(ctx, clientCredentials, nil)
}

// NewOAuthDialOption enables OAuth2 client-credentials authentication; dialing plaintext with it fails.
func NewOAuthDialOption(ctx context.Context, clientCredentials OAuthClientCredentials) grpc.DialOption {
	return grpc.WithPerRPCCredentials(newOAuthPerRPCCredentials(ctx, clientCredentials))
}

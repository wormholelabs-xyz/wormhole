package cantonindexerproxy

import (
	"net/http"
	"time"
)

// HTTP server bounds.
const (
	httpReadHeaderTimeout = 5 * time.Second
	httpReadTimeout       = 10 * time.Second
	httpIdleTimeout       = 60 * time.Second
	httpMaxHeaderBytes    = 16 << 10
	// httpWriteTimeoutMargin is the time to write an answer after its upstream requests.
	httpWriteTimeoutMargin = 5 * time.Second
)

// NewHTTPServer applies the server timeouts and the header byte limit. The write timeout covers two upstream requests:
// a request and its retry after a 401.
func NewHTTPServer(handler *Handler) *http.Server {
	if handler == nil {
		panic("cantonindexerproxy: HTTP server without a handler")
	}
	return &http.Server{
		Handler:           handler,
		ReadHeaderTimeout: httpReadHeaderTimeout,
		ReadTimeout:       httpReadTimeout,
		WriteTimeout:      2*handler.config.Limits.UpstreamTimeout + httpWriteTimeoutMargin,
		IdleTimeout:       httpIdleTimeout,
		MaxHeaderBytes:    httpMaxHeaderBytes,
	}
}

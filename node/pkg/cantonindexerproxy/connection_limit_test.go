package cantonindexerproxy

import (
	"bufio"
	"errors"
	"io"
	"net"
	"net/http"
	"os"
	"testing"
	"time"

	"github.com/prometheus/client_golang/prometheus/testutil"
	"github.com/stretchr/testify/require"
)

// dialProxy opens one raw connection to address.
func dialProxy(t *testing.T, address string) net.Conn {
	t.Helper()
	connection, err := (&net.Dialer{Timeout: 5 * time.Second}).DialContext(t.Context(), "tcp", address)
	require.NoError(t, err)
	t.Cleanup(func() { _ = connection.Close() })
	return connection
}

// requireClosedByTheProxy reads from connection until the proxy closes it.
func requireClosedByTheProxy(t *testing.T, connection net.Conn) {
	t.Helper()
	require.NoError(t, connection.SetReadDeadline(time.Now().Add(5*time.Second)))
	_, err := connection.Read(make([]byte, 1))
	require.Error(t, err)
	require.False(t, errors.Is(err, os.ErrDeadlineExceeded), "the proxy kept the connection open")
}

// requireServed sends one request for a path that the proxy does not serve and reads the status line.
func requireServed(t *testing.T, connection net.Conn) {
	t.Helper()
	require.NoError(t, connection.SetDeadline(time.Now().Add(5*time.Second)))
	_, err := io.WriteString(connection, "GET /v2/users HTTP/1.1\r\nHost: proxy\r\n\r\n")
	require.NoError(t, err)
	response, err := http.ReadResponse(bufio.NewReader(connection), nil)
	require.NoError(t, err)
	_ = response.Body.Close()
	require.Equal(t, http.StatusNotFound, response.StatusCode)
}

func TestTheProxyClosesConnectionsAboveItsCap(t *testing.T) {
	proxy := newTestProxy(t, func(config *Config) {
		config.Limits.MaxConcurrentRequests = 1
		config.Limits.MaxConnections = 2
	}, nil)
	listener, err := (&net.ListenConfig{}).Listen(t.Context(), "tcp", "127.0.0.1:0")
	require.NoError(t, err)
	server := NewHTTPServer(proxy.handler)
	served := make(chan error, 1)
	go func() { served <- server.Serve(proxy.handler.LimitConnections(listener)) }() //nolint:channelcheck // capacity 1, one send
	t.Cleanup(func() {
		require.NoError(t, server.Close())
		require.ErrorIs(t, <-served, http.ErrServerClosed)
	})
	address := listener.Addr().String()
	openConnections := func() float64 { return testutil.ToFloat64(proxy.handler.metrics.openConnections) }
	refusedConnections := func() float64 { return testutil.ToFloat64(proxy.handler.metrics.refusedConnections) }

	first := dialProxy(t, address)
	second := dialProxy(t, address)
	require.Eventually(t, func() bool { return openConnections() == 2 }, 5*time.Second, 10*time.Millisecond)
	requireServed(t, first)
	requireServed(t, second)

	// The cap is reached: the proxy closes the next connection without an answer, and keeps the open ones.
	third := dialProxy(t, address)
	requireClosedByTheProxy(t, third)
	require.Equal(t, float64(1), refusedConnections())
	require.Equal(t, float64(2), openConnections())
	requireServed(t, first)

	// A closed connection frees its slot.
	require.NoError(t, second.Close())
	require.Eventually(t, func() bool { return openConnections() == 1 }, 5*time.Second, 10*time.Millisecond)
	fourth := dialProxy(t, address)
	requireServed(t, fourth)
	require.Equal(t, float64(1), refusedConnections())
}

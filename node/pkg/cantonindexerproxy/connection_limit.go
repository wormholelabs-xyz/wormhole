package cantonindexerproxy

import (
	"net"
	"sync"
)

// connectionLimitListener closes each accepted connection above Limits.MaxConnections open connections.
//
// SECURITY: an allowlisted client, or a client that floods the edge proxy, can open connections faster than the server
// timeouts close them. Each open connection holds a goroutine and its buffers. The cap bounds them. The proxy sees
// only the peer of a connection, which is the edge proxy behind one, so the edge limits the connections of each client
// address (docs/canton_guardian_operations.md section 7.13.1).
//
// A refused connection is closed without an answer, and the accept loop continues. Accept does not wait for a free
// slot: a waiting Accept would leave the refused connections in the listen backlog of the kernel.
type connectionLimitListener struct {
	net.Listener
	slots   chan struct{}
	metrics *proxyMetrics
}

// LimitConnections returns listener with the connection cap of the handler. Serve the proxy server on the result.
func (handler *Handler) LimitConnections(listener net.Listener) net.Listener {
	if listener == nil {
		panic("cantonindexerproxy: connection limit without a listener")
	}
	return &connectionLimitListener{
		Listener: listener,
		slots:    make(chan struct{}, handler.config.Limits.MaxConnections),
		metrics:  handler.metrics,
	}
}

func (listener *connectionLimitListener) Accept() (net.Conn, error) {
	for {
		connection, err := listener.Listener.Accept()
		if err != nil {
			return nil, err
		}
		select {
		case listener.slots <- struct{}{}:
			listener.metrics.openConnections.Inc()
			return &limitedConnection{Conn: connection, release: listener.release}, nil
		default:
			listener.metrics.refusedConnections.Inc()
			_ = connection.Close()
		}
	}
}

func (listener *connectionLimitListener) release() {
	listener.metrics.openConnections.Dec()
	<-listener.slots
}

// limitedConnection frees its slot on the first Close. The HTTP server can close a connection more than once.
type limitedConnection struct {
	net.Conn
	release   func()
	closeOnce sync.Once
}

func (connection *limitedConnection) Close() error {
	err := connection.Conn.Close()
	connection.closeOnce.Do(connection.release)
	return err
}

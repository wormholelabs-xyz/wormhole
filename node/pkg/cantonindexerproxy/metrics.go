package cantonindexerproxy

import (
	"fmt"
	"strconv"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/collectors"
)

// rejectionReason is the metric label of a request that the proxy refused before an upstream request.
type rejectionReason string

const (
	rejectionNotFound         rejectionReason = "not_found"
	rejectionMethod           rejectionReason = "method_not_allowed"
	rejectionRequestURI       rejectionReason = "request_uri_too_long"
	rejectionClientAddress    rejectionReason = "malformed_client_address"
	rejectionAllowlist        rejectionReason = "client_not_allowed"
	rejectionRateLimit        rejectionReason = "rate_limited"
	rejectionBusy             rejectionReason = "busy"
	rejectionBadRequest       rejectionReason = "bad_request"
	rejectionParty            rejectionReason = "party"
	rejectionUnsupportedMedia rejectionReason = "unsupported_media_type"
)

// Upstream request duration buckets: 5 ms to about 41 s, above two upstream timeouts of the default.
const (
	upstreamDurationFirstBucketSeconds = 0.005
	upstreamDurationBucketFactor       = 2
	upstreamDurationBucketCount        = 14
)

// proxyMetrics are the metrics of one Handler, in their own registry.
type proxyMetrics struct {
	registry                *prometheus.Registry
	requests                *prometheus.CounterVec
	rejections              *prometheus.CounterVec
	upstreamFailures        *prometheus.CounterVec
	upstreamRequestDuration *prometheus.HistogramVec
	openConnections         prometheus.Gauge
	refusedConnections      prometheus.Counter
}

func newProxyMetrics() (*proxyMetrics, error) {
	metrics := &proxyMetrics{
		registry: prometheus.NewRegistry(),
		requests: prometheus.NewCounterVec(prometheus.CounterOpts{
			Name: "wormhole_canton_indexer_proxy_requests_total",
			Help: "Requests of the Canton indexer proxy, by route and HTTP status",
		}, []string{"route", "status"}),
		rejections: prometheus.NewCounterVec(prometheus.CounterOpts{
			Name: "wormhole_canton_indexer_proxy_rejected_requests_total",
			Help: "Requests that the Canton indexer proxy refused without an upstream request, by reason",
		}, []string{"reason"}),
		upstreamFailures: prometheus.NewCounterVec(prometheus.CounterOpts{
			Name: "wormhole_canton_indexer_proxy_upstream_failures_total",
			Help: "Upstream requests without an answer that the proxy returns, by route and reason",
		}, []string{"route", "reason"}),
		upstreamRequestDuration: prometheus.NewHistogramVec(prometheus.HistogramOpts{
			Name:    "wormhole_canton_indexer_proxy_upstream_request_duration_seconds",
			Help:    "Duration of the upstream requests of the Canton indexer proxy, by route",
			Buckets: prometheus.ExponentialBuckets(upstreamDurationFirstBucketSeconds, upstreamDurationBucketFactor, upstreamDurationBucketCount),
		}, []string{"route"}),
		openConnections: prometheus.NewGauge(prometheus.GaugeOpts{
			Name: "wormhole_canton_indexer_proxy_open_connections",
			Help: "Open client connections of the Canton indexer proxy",
		}),
		refusedConnections: prometheus.NewCounter(prometheus.CounterOpts{
			Name: "wormhole_canton_indexer_proxy_refused_connections_total",
			Help: "Client connections that the Canton indexer proxy closed at its connection cap",
		}),
	}
	for _, collector := range []prometheus.Collector{
		metrics.requests,
		metrics.rejections,
		metrics.upstreamFailures,
		metrics.upstreamRequestDuration,
		metrics.openConnections,
		metrics.refusedConnections,
		collectors.NewGoCollector(),
		collectors.NewProcessCollector(collectors.ProcessCollectorOpts{}),
	} {
		if err := metrics.registry.Register(collector); err != nil {
			return nil, fmt.Errorf("register an indexer proxy metric: %w", err)
		}
	}
	return metrics, nil
}

func (metrics *proxyMetrics) countRequest(route routeID, statusCode int) {
	metrics.requests.WithLabelValues(string(route), strconv.Itoa(statusCode)).Inc()
}

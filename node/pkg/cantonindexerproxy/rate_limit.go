package cantonindexerproxy

import (
	"sync"
	"time"

	"golang.org/x/time/rate"
)

// Bounds of the client rate limiter.
const (
	// maxTrackedClients bounds the limiters in memory. Above it, idle limiters are removed first, and then new clients
	// share one overflow limiter.
	maxTrackedClients = 4096
	// idleClientLimiterAge is the age after which a limiter is idle. It is above one minute, so that a removed limiter
	// was full again.
	idleClientLimiterAge = 10 * time.Minute
	// rateLimitBurstSeconds is the burst of each client, in seconds of its rate.
	rateLimitBurstSeconds = 10
	// overflowClientKey cannot be an address, so no client has it.
	overflowClientKey = "overflow"
)

type trackedClientLimiter struct {
	limiter  *rate.Limiter
	lastSeen time.Time
}

// clientRateLimiter admits at most perMinute requests per minute for each client, with a burst of
// rateLimitBurstSeconds of that rate.
type clientRateLimiter struct {
	ratePerSecond rate.Limit
	burst         int
	now           func() time.Time
	mutex         sync.Mutex
	limiters      map[string]*trackedClientLimiter
}

func newClientRateLimiter(perMinute int, now func() time.Time) *clientRateLimiter {
	burst := max(1, perMinute*rateLimitBurstSeconds/int(time.Minute/time.Second))
	return &clientRateLimiter{
		ratePerSecond: rate.Limit(float64(perMinute) / time.Minute.Seconds()),
		burst:         burst,
		now:           now,
		limiters:      make(map[string]*trackedClientLimiter),
	}
}

// admit takes one request of client. Without a free request, it returns the wait until the next free request.
func (limiter *clientRateLimiter) admit(client string) (admitted bool, retryAfter time.Duration) {
	limiter.mutex.Lock()
	defer limiter.mutex.Unlock()
	now := limiter.now()
	tracked := limiter.trackedLimiterLocked(client, now)
	tracked.lastSeen = now
	reservation := tracked.limiter.ReserveN(now, 1)
	if !reservation.OK() {
		return false, time.Minute
	}
	delay := reservation.DelayFrom(now)
	if delay == 0 {
		return true, 0
	}
	reservation.CancelAt(now)
	return false, delay
}

func (limiter *clientRateLimiter) trackedLimiterLocked(client string, now time.Time) *trackedClientLimiter {
	if tracked, isTracked := limiter.limiters[client]; isTracked {
		return tracked
	}
	if len(limiter.limiters) >= maxTrackedClients {
		for trackedClient, tracked := range limiter.limiters {
			if now.Sub(tracked.lastSeen) > idleClientLimiterAge {
				delete(limiter.limiters, trackedClient)
			}
		}
	}
	if len(limiter.limiters) >= maxTrackedClients {
		client = overflowClientKey
		if tracked, isTracked := limiter.limiters[client]; isTracked {
			return tracked
		}
	}
	tracked := &trackedClientLimiter{limiter: rate.NewLimiter(limiter.ratePerSecond, limiter.burst), lastSeen: now}
	limiter.limiters[client] = tracked
	if len(limiter.limiters) > maxTrackedClients+1 {
		panic("cantonindexerproxy: client limiters exceed their bound")
	}
	return tracked
}

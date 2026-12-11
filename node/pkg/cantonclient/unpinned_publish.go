package cantonclient

import (
	"sync"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"
	"go.uber.org/zap"
)

// maxDistinctUnpinnedPackageLabels bounds the executing_package_id label set; any party can upload a look-alike package.
const maxDistinctUnpinnedPackageLabels = 8

// unpinnedPackageOverflowLabel labels package ids seen after the cap; it cannot collide with a hex id.
const unpinnedPackageOverflowLabel = "other"

var unpinnedPublishMessages = promauto.NewCounterVec(
	prometheus.CounterOpts{
		Name: "wormhole_canton_unpinned_publish_messages_total",
		Help: "PublishMessage exercises on the pinned template that the watcher dropped because a package other than --cantonPackageID or --cantonRetiringPackageID executed them",
	}, []string{"executing_package_id"})

// unpinnedPackageLabels labels each executing package id until the cap, then uses the overflow label.
type unpinnedPackageLabels struct {
	mu                sync.Mutex
	labeledPackageIDs map[string]struct{}
}

func newUnpinnedPackageLabels() *unpinnedPackageLabels {
	return &unpinnedPackageLabels{labeledPackageIDs: make(map[string]struct{}, maxDistinctUnpinnedPackageLabels)}
}

func (labels *unpinnedPackageLabels) labelForPackageID(executingPackageID string) string {
	labels.mu.Lock()
	defer labels.mu.Unlock()
	if _, labeled := labels.labeledPackageIDs[executingPackageID]; labeled {
		return executingPackageID
	}
	if len(labels.labeledPackageIDs) >= maxDistinctUnpinnedPackageLabels {
		return unpinnedPackageOverflowLabel
	}
	labels.labeledPackageIDs[executingPackageID] = struct{}{}
	return executingPackageID
}

var unpinnedPublishPackageLabels = newUnpinnedPackageLabels()

// recordUnpinnedPublish logs and counts an exercise under a package id outside the accepted set.
// SECURITY: callers drop the exercise; the package pin is a security boundary.
func recordUnpinnedPublish(updateID string, executingPackageID string, acceptedPackageIDs AcceptedPackageIDs, logger *zap.Logger) {
	unpinnedPublishMessages.WithLabelValues(unpinnedPublishPackageLabels.labelForPackageID(executingPackageID)).Inc()
	if logger == nil {
		return
	}
	logger.Warn("canton: dropped PublishMessage executed by a package outside the accepted core package ids",
		zap.String("updateId", updateID),
		zap.String("executingPackageId", executingPackageID),
		zap.Stringer("acceptedPackageIds", acceptedPackageIDs))
}

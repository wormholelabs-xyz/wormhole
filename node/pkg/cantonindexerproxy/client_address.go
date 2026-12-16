package cantonindexerproxy

import (
	"errors"
	"fmt"
	"net/http"
	"net/netip"
	"strings"
)

// Bounds of the client address inputs.
const (
	maxPrefixListEntries   = 256
	maxForwardedForEntries = 32
	forwardedForHeaderName = "X-Forwarded-For"
)

// ClientAddressPolicy finds the address of a client and admits only the addresses of the allowlist.
type ClientAddressPolicy struct {
	// Allowlist holds the networks of the clients. It must not be empty.
	Allowlist []netip.Prefix
	// TrustedProxies holds the networks of the edge proxies. The proxy reads X-Forwarded-For only from these peers.
	TrustedProxies []netip.Prefix
}

// Check refuses a policy without an allowlist.
func (policy ClientAddressPolicy) Check() error {
	if len(policy.Allowlist) == 0 {
		return errors.New("the client allowlist is empty")
	}
	return nil
}

// ParsePrefixList parses a comma-separated list of CIDR prefixes or single addresses. An empty text gives no prefixes.
// A prefix with host bits set, such as 10.0.0.1/8, is refused: it is a typing error more often than an intent.
func ParsePrefixList(text string) ([]netip.Prefix, error) {
	if strings.TrimSpace(text) == "" {
		return nil, nil
	}
	entries := strings.Split(text, ",")
	if len(entries) > maxPrefixListEntries {
		return nil, fmt.Errorf("%d prefixes, more than %d", len(entries), maxPrefixListEntries)
	}
	prefixes := make([]netip.Prefix, 0, len(entries))
	for _, entry := range entries {
		entry = strings.TrimSpace(entry)
		prefix, err := parsePrefixEntry(entry)
		if err != nil {
			return nil, err
		}
		prefixes = append(prefixes, prefix)
	}
	return prefixes, nil
}

func parsePrefixEntry(entry string) (netip.Prefix, error) {
	if entry == "" {
		return netip.Prefix{}, errors.New("empty prefix in the list")
	}
	if !strings.Contains(entry, "/") {
		address, err := netip.ParseAddr(entry)
		if err != nil {
			return netip.Prefix{}, fmt.Errorf("prefix %q: %w", entry, err)
		}
		if address.Zone() != "" {
			return netip.Prefix{}, fmt.Errorf("prefix %q has a zone", entry)
		}
		address = address.Unmap()
		return netip.PrefixFrom(address, address.BitLen()), nil
	}
	prefix, err := netip.ParsePrefix(entry)
	if err != nil {
		return netip.Prefix{}, fmt.Errorf("prefix %q: %w", entry, err)
	}
	if prefix != prefix.Masked() {
		return netip.Prefix{}, fmt.Errorf("prefix %q has host bits set; use %s", entry, prefix.Masked())
	}
	return prefix, nil
}

func prefixesContain(prefixes []netip.Prefix, address netip.Addr) bool {
	for _, prefix := range prefixes {
		if prefix.Contains(address) {
			return true
		}
	}
	return false
}

// errMalformedClientAddress is the error of a request whose client address cannot be found.
var errMalformedClientAddress = errors.New("malformed client address")

// clientAddress returns the address of the client of request.
//
// A peer outside TrustedProxies is the client; its X-Forwarded-For is ignored, because a client writes that header
// freely. For a trusted peer, the proxy walks X-Forwarded-For from the right and skips each trusted address. Each
// trusted proxy appends the address of its own peer, so the first untrusted address from the right is the client.
// The entries to the left of it are not read. A trusted peer without X-Forwarded-For is the client itself.
func (policy ClientAddressPolicy) clientAddress(request *http.Request) (netip.Addr, error) {
	peerAddressPort, err := netip.ParseAddrPort(request.RemoteAddr)
	if err != nil {
		return netip.Addr{}, fmt.Errorf("%w: peer %q: %w", errMalformedClientAddress, request.RemoteAddr, err)
	}
	peer := peerAddressPort.Addr().Unmap().WithZone("")
	if !prefixesContain(policy.TrustedProxies, peer) {
		return peer, nil
	}
	headerValues := request.Header.Values(forwardedForHeaderName)
	if len(headerValues) == 0 {
		return peer, nil
	}
	entries := strings.Split(strings.Join(headerValues, ","), ",")
	if len(entries) > maxForwardedForEntries {
		return netip.Addr{}, fmt.Errorf("%w: %d %s entries, more than %d", errMalformedClientAddress, len(entries), forwardedForHeaderName, maxForwardedForEntries)
	}
	var address netip.Addr
	for index := len(entries) - 1; index >= 0; index-- {
		address, err = netip.ParseAddr(strings.TrimSpace(entries[index]))
		if err != nil || address.Zone() != "" {
			return netip.Addr{}, fmt.Errorf("%w: %s entry %d does not parse as an address", errMalformedClientAddress, forwardedForHeaderName, index)
		}
		address = address.Unmap()
		if !prefixesContain(policy.TrustedProxies, address) {
			return address, nil
		}
	}
	// Every entry is a trusted proxy. The leftmost one is the farthest from the proxy.
	return address, nil
}

// admits reports whether address is in the allowlist.
func (policy ClientAddressPolicy) admits(address netip.Addr) bool {
	return prefixesContain(policy.Allowlist, address)
}

// Package cantonindexerproxy is a read-only HTTP proxy in front of the JSON Ledger API v2 of one guardian participant.
// It lets an indexer, such as Wormholescan, read the ledger as the guardianGovernance party.
//
// The proxy serves four endpoints of the JSON Ledger API and nothing else:
//
//	GET  /v2/state/ledger-end
//	GET  /v2/parties/participant-id
//	POST /v2/updates?limit=N
//	POST /v2/updates/update-by-id
//
// It also serves GET /healthz for the edge proxy.
//
// The proxy never forwards a client request. For the two POST endpoints it reads the offsets or the update id from the
// client body, checks that the client reads as the configured party, and writes the upstream body itself. Thus the
// upstream request always reads as one party, and only the events of the Wormhole core and NTT templates (the
// Emitter, CoreState and NttManager templates and the exercises below them). The proxy returns
// each upstream answer unchanged, except an answer that shows a fault of the proxy itself: a 401, a 403 or a redirect
// from the participant becomes a 502.
//
// The proxy stores nothing. Its ledger user must have only CanReadAs for the guardianGovernance party.
//
// SECURITY: the guardian must not depend on the indexer, and a fully compromised indexer must not harm it. No proxy
// answer goes back into the guardian. Hard caps (Limits) bound the load that the indexer puts on the participant,
// which is also the participant of the guardian watcher: the upstream requests in progress, the offset range, the page,
// the answer bytes, the upstream time and the open connections.
package cantonindexerproxy

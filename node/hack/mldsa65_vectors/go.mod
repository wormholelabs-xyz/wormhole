module github.com/wormhole-foundation/wormhole/node/hack/mldsa65_vectors

// crypto/mldsa was added in Go 1.27.
go 1.27.5

require (
	github.com/decred/dcrd/dcrec/secp256k1/v4 v4.4.0
	golang.org/x/crypto v0.55.0
)

require golang.org/x/sys v0.47.0 // indirect

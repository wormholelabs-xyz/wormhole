package guardiansigner

import (
	"context"
	"fmt"

	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

// schemeGuardianSigner is a GuardianSigner that also holds the Guardian's keys for other schemes.
type schemeGuardianSigner struct {
	GuardianSigner
	schemes []SchemeSigner
}

// WithSchemeSigners returns a GuardianSigner that signs with secp256k1 as s does and also holds the given scheme
// signers, which SchemeSignersOf returns. Code that holds a GuardianSigner can therefore sign with every scheme of the
// Guardian without a separate parameter.
func WithSchemeSigners(s GuardianSigner, schemes ...SchemeSigner) (GuardianSigner, error) {
	seen := map[vaa.SchemeID]bool{}
	for _, scheme := range schemes {
		id := scheme.Scheme()
		if id == vaa.SchemeSecp256k1 || id == vaa.SchemeInvalid {
			return nil, fmt.Errorf("invalid scheme signer: %s", id)
		}
		if seen[id] {
			return nil, fmt.Errorf("duplicate scheme signer: %s", id)
		}
		seen[id] = true
	}
	if len(schemes) == 0 {
		return s, nil
	}
	return &schemeGuardianSigner{GuardianSigner: s, schemes: schemes}, nil
}

// SchemeSignersOf returns the scheme signers of a GuardianSigner created by WithSchemeSigners, or nil.
func SchemeSignersOf(s GuardianSigner) []SchemeSigner {
	if ss, ok := s.(*schemeGuardianSigner); ok {
		return ss.schemes
	}
	return nil
}

// SchemeSignerOf returns the GuardianSigner's signer for a scheme, or nil if it has none.
func SchemeSignerOf(s GuardianSigner, scheme vaa.SchemeID) SchemeSigner {
	for _, signer := range SchemeSignersOf(s) {
		if signer.Scheme() == scheme {
			return signer
		}
	}
	return nil
}

// SignWithSchemes signs a 32-byte keccak256(prefix || data) digest with every scheme signer of s. It is used for
// gossip messages, whose secp256k1 signature is over the same digest.
func SignWithSchemes(ctx context.Context, s GuardianSigner, digest []byte) ([]*gossipv1.SchemeSignature, error) {
	signers := SchemeSignersOf(s)
	if len(signers) == 0 {
		return nil, nil
	}
	sigs := make([]*gossipv1.SchemeSignature, 0, len(signers))
	for _, signer := range signers {
		sig, err := signer.Sign(ctx, digest)
		if err != nil {
			return nil, fmt.Errorf("failed to sign with %s: %w", signer.Scheme(), err)
		}
		sigs = append(sigs, &gossipv1.SchemeSignature{SchemeId: uint32(signer.Scheme()), Signature: sig})
	}
	return sigs, nil
}

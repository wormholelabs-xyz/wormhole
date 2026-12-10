package common

import (
	"crypto/mldsa"
	"errors"
	"fmt"
	"math"
	"slices"

	"github.com/ethereum/go-ethereum/crypto"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	gossipv1 "github.com/certusone/wormhole/node/pkg/proto/gossip/v1"
)

// SchemeKeys holds a Guardian Set's keys for one signature scheme (see whitepaper 0018).
type SchemeKeys struct {
	// Commitments are the key commitments from the Guardian Set upgrade, in Guardian index order.
	Commitments [][32]byte

	// PublicKeys are the full public keys, in Guardian index order, each checked against its commitment. It is nil
	// until the keys of every Guardian are known, and always nil for SchemeSecp256k1, which recovers keys from
	// signatures.
	PublicKeys [][]byte

	// mldsa44 are the parsed PublicKeys of a SchemeMLDSA44 set.
	mldsa44 []*mldsa.PublicKey
}

// NewSchemeKeys returns the keys of a scheme. publicKeys may be nil if they are not all known yet. Otherwise each is
// checked against its commitment.
func NewSchemeKeys(scheme vaa.SchemeID, commitments [][32]byte, publicKeys [][]byte) (*SchemeKeys, error) {
	k := &SchemeKeys{Commitments: commitments}
	if publicKeys == nil {
		return k, nil
	}
	if len(publicKeys) != len(commitments) {
		return nil, fmt.Errorf("%d public keys for %d commitments", len(publicKeys), len(commitments))
	}
	switch scheme {
	case vaa.SchemeMLDSA44:
		k.mldsa44 = make([]*mldsa.PublicKey, len(publicKeys))
		for i, pk := range publicKeys {
			parsed, err := ParseMLDSA44PublicKey(pk, commitments[i])
			if err != nil {
				return nil, fmt.Errorf("guardian %d: %w", i, err)
			}
			k.mldsa44[i] = parsed
		}
	case vaa.SchemeSecp256k1:
		return nil, errors.New("secp256k1 public keys are recovered from signatures")
	case vaa.SchemeInvalid:
		return nil, errors.New("invalid scheme")
	default:
		return nil, fmt.Errorf("unsupported scheme: %s", scheme)
	}
	k.PublicKeys = publicKeys
	return k, nil
}

// Complete reports whether the full public key of every Guardian is known.
func (k *SchemeKeys) Complete() bool {
	return k != nil && k.PublicKeys != nil
}

// ParseMLDSA44PublicKey parses an ML-DSA-44 public key and checks it against its key commitment, keccak256(pk).
func ParseMLDSA44PublicKey(pk []byte, commitment [32]byte) (*mldsa.PublicKey, error) {
	if len(pk) != vaa.MLDSA44PublicKeySize {
		return nil, fmt.Errorf("invalid ML-DSA-44 public key length: %d", len(pk))
	}
	if crypto.Keccak256Hash(pk) != commitment {
		return nil, errors.New("ML-DSA-44 public key does not match its commitment")
	}
	parsed, err := mldsa.NewPublicKey(mldsa.MLDSA44(), pk)
	if err != nil {
		return nil, fmt.Errorf("invalid ML-DSA-44 public key: %w", err)
	}
	return parsed, nil
}

// MLDSA44Commitment returns the SchemeMLDSA44 key commitment of a public key: keccak256(pk).
func MLDSA44Commitment(pk []byte) [32]byte {
	return crypto.Keccak256Hash(pk)
}

// SchemeKeys returns the set's keys for a scheme, or nil if the set has none.
func (gs *GuardianSet) SchemeKeys(scheme vaa.SchemeID) *SchemeKeys {
	return gs.Schemes[scheme]
}

// PostQuantumSchemes returns the schemes other than secp256k1 that the set has keys for, in ascending order.
func (gs *GuardianSet) PostQuantumSchemes() []vaa.SchemeID {
	schemes := make([]vaa.SchemeID, 0, len(gs.Schemes))
	for s := range gs.Schemes {
		if s != vaa.SchemeSecp256k1 {
			schemes = append(schemes, s)
		}
	}
	slices.Sort(schemes)
	return schemes
}

// VerifiedPostQuantumSchemes returns the schemes other than secp256k1 for which the full public key of every Guardian
// in the set is known, in ascending order. A Guardian only verifies, and aggregates, these schemes.
func (gs *GuardianSet) VerifiedPostQuantumSchemes() []vaa.SchemeID {
	var schemes []vaa.SchemeID
	for _, s := range gs.PostQuantumSchemes() {
		if gs.Schemes[s].Complete() {
			schemes = append(schemes, s)
		}
	}
	return schemes
}

// VerifySchemeSignature reports whether sig is a valid signature of the 32-byte message msg by the Guardian at index
// under a scheme other than secp256k1. It returns false if the set's keys for the scheme are not all known. msg is
// the message as the scheme signs it, e.g. vaa.SchemeSigningDigest of a VAA digest.
func (gs *GuardianSet) VerifySchemeSignature(scheme vaa.SchemeID, index int, msg []byte, sig []byte) bool {
	keys := gs.Schemes[scheme]
	if !keys.Complete() || index < 0 || index >= len(keys.PublicKeys) || len(msg) != 32 {
		return false
	}
	switch scheme {
	case vaa.SchemeMLDSA44:
		if len(sig) != vaa.MLDSA44SignatureSize {
			return false
		}
		return mldsa.Verify(keys.mldsa44[index], msg, sig, nil) == nil
	case vaa.SchemeInvalid, vaa.SchemeSecp256k1:
		return false
	default:
		return false
	}
}

// VerifyGossipSchemeSignatures checks the post-quantum signatures of a gossip message from the Guardian at index,
// whose secp256k1 signature is over the same 32-byte keccak256(prefix || data) digest (whitepaper 0018). For every
// scheme in VerifiedPostQuantumSchemes, the message must carry exactly one signature, and it must be valid.
// Signatures of other schemes are ignored: until every key of a scheme is known, the scheme is not verified.
func (gs *GuardianSet) VerifyGossipSchemeSignatures(index int, digest []byte, sigs []*gossipv1.SchemeSignature) error {
	required := gs.VerifiedPostQuantumSchemes()
	if len(required) == 0 {
		return nil
	}
	bySchemes := make(map[vaa.SchemeID][]byte, len(sigs))
	for _, sig := range sigs {
		if sig.SchemeId > math.MaxUint8 {
			return fmt.Errorf("invalid scheme: %d", sig.SchemeId)
		}
		scheme := vaa.SchemeID(sig.SchemeId)
		if _, dup := bySchemes[scheme]; dup {
			return fmt.Errorf("duplicate %s signature", scheme)
		}
		bySchemes[scheme] = sig.Signature
	}
	for _, scheme := range required {
		sig, ok := bySchemes[scheme]
		if !ok {
			return fmt.Errorf("missing %s signature", scheme)
		}
		if !gs.VerifySchemeSignature(scheme, index, digest, sig) {
			return fmt.Errorf("invalid %s signature", scheme)
		}
	}
	return nil
}

// Size returns the number of Guardians in the set.
func (gs *GuardianSet) Size() int {
	return len(gs.Keys)
}

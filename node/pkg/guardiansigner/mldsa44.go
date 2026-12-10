package guardiansigner

import (
	"context"
	"crypto/mldsa"
	"errors"
	"fmt"
	"os"

	"github.com/ethereum/go-ethereum/crypto"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"golang.org/x/crypto/openpgp/armor" //nolint:staticcheck // Package is deprecated but we need it in the codebase still.
	"google.golang.org/protobuf/proto"

	"github.com/certusone/wormhole/node/pkg/common"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
)

// SchemeSigner signs with a Guardian's key for a scheme other than secp256k1 (see whitepaper 0018). The secp256k1
// key is held by the GuardianSigner.
//
// Every message is a 32-byte digest, keccak256(prefix || data), with a prefix from the Guardian Signer whitepaper
// (0009); for a VAA, see vaa.SchemeSigningDigest. A scheme key MUST NOT sign anything else.
type SchemeSigner interface {
	// Scheme returns the signer's scheme.
	Scheme() vaa.SchemeID
	// Sign signs a 32-byte digest as the scheme defines.
	Sign(ctx context.Context, digest []byte) (sig []byte, err error)
	// PublicKey returns the encoded public key.
	PublicKey() []byte
	// Commitment returns the key commitment, as it appears in a GuardianSetUpgradeV2.
	Commitment() [32]byte
	// TypeAsString returns the type of signer.
	TypeAsString() string
}

// MLDSA44KeyArmoredBlock is the armor block type of an ML-DSA-44 Guardian key file. The key is a protobuf-encoded
// GuardianKey whose data is the 32-byte FIPS 204 seed.
const MLDSA44KeyArmoredBlock = "WORMHOLE GUARDIAN ML-DSA-44 PRIVATE KEY"

// MLDSA44Signer signs with an in-memory ML-DSA-44 key, in FIPS 204 pure mode with the empty context string.
type MLDSA44Signer struct {
	sk         *mldsa.PrivateKey
	pk         []byte
	commitment [32]byte
	signerType string
}

func newMLDSA44Signer(sk *mldsa.PrivateKey, signerType string) *MLDSA44Signer {
	pk := sk.PublicKey().Bytes()
	return &MLDSA44Signer{sk: sk, pk: pk, commitment: common.MLDSA44Commitment(pk), signerType: signerType}
}

// NewMLDSA44SignerFromSeed returns a signer for the ML-DSA-44 key with the given 32-byte seed. It is intended for
// tests and devnet.
func NewMLDSA44SignerFromSeed(seed []byte) (*MLDSA44Signer, error) {
	sk, err := mldsa.NewPrivateKey(mldsa.MLDSA44(), seed)
	if err != nil {
		return nil, err
	}
	return newMLDSA44Signer(sk, "generated"), nil
}

// GenerateMLDSA44Signer returns a signer for a new random ML-DSA-44 key. It is intended for tests.
func GenerateMLDSA44Signer() (*MLDSA44Signer, error) {
	sk, err := mldsa.GenerateKey(mldsa.MLDSA44())
	if err != nil {
		return nil, err
	}
	return newMLDSA44Signer(sk, "generated"), nil
}

// NewMLDSA44FileSigner loads an ML-DSA-44 key from an armored key file (see MLDSA44KeyArmoredBlock).
func NewMLDSA44FileSigner(unsafeDevMode bool, path string) (*MLDSA44Signer, error) {
	seed, err := loadArmoredSeed(path, MLDSA44KeyArmoredBlock, unsafeDevMode)
	if err != nil {
		return nil, err
	}
	sk, err := mldsa.NewPrivateKey(mldsa.MLDSA44(), seed)
	if err != nil {
		return nil, fmt.Errorf("invalid ML-DSA-44 seed: %w", err)
	}
	return newMLDSA44Signer(sk, "file"), nil
}

// NewSchemeSignerFromUri returns the signer for a scheme from a signer URI. Only file:// URIs are supported.
func NewSchemeSignerFromUri(scheme vaa.SchemeID, signerUri string, unsafeDevMode bool) (SchemeSigner, error) {
	if scheme != vaa.SchemeMLDSA44 {
		return nil, fmt.Errorf("unsupported scheme: %s", scheme)
	}
	signerType, keyConfig, err := ParseSignerUri(signerUri)
	if err != nil {
		return nil, err
	}
	if signerType != FileSignerType {
		return nil, fmt.Errorf("%s keys only support the file signer", scheme)
	}
	return NewMLDSA44FileSigner(unsafeDevMode, keyConfig)
}

const (
	// digestSize is the size of the digests that guardians sign.
	digestSize = 32
	// keyFileMode is the file mode of written key files.
	keyFileMode = 0600
)

func (s *MLDSA44Signer) Scheme() vaa.SchemeID { return vaa.SchemeMLDSA44 }

// Sign signs a 32-byte digest. ML-DSA signing is hedged (randomized), so signatures of a digest differ.
func (s *MLDSA44Signer) Sign(_ context.Context, digest []byte) ([]byte, error) {
	if len(digest) != digestSize {
		return nil, fmt.Errorf("digest is required to be exactly 32 bytes (%d)", len(digest))
	}
	sig, err := s.sk.Sign(nil, digest, nil)
	if err != nil {
		return nil, fmt.Errorf("failed to sign digest: %w", err)
	}
	return sig, nil
}

func (s *MLDSA44Signer) PublicKey() []byte { return s.pk }

func (s *MLDSA44Signer) Commitment() [32]byte { return s.commitment }

func (s *MLDSA44Signer) TypeAsString() string { return s.signerType }

// WriteMLDSA44Key writes an ML-DSA-44 seed to an armored key file, refusing to overwrite an existing file.
func WriteMLDSA44Key(seed []byte, description string, filename string, unsafe bool) error {
	sk, err := mldsa.NewPrivateKey(mldsa.MLDSA44(), seed)
	if err != nil {
		return fmt.Errorf("invalid ML-DSA-44 seed: %w", err)
	}
	if _, statErr := os.Stat(filename); !os.IsNotExist(statErr) {
		return errors.New("refusing to override existing key")
	}

	b, err := proto.Marshal(&nodev1.GuardianKey{Data: seed, UnsafeDeterministicKey: unsafe})
	if err != nil {
		return err
	}

	f, err := os.OpenFile(filename, os.O_RDWR|os.O_CREATE|os.O_EXCL, keyFileMode)
	if err != nil {
		return fmt.Errorf("failed to open file: %w", err)
	}
	defer f.Close()

	headers := map[string]string{
		"Commitment": crypto.Keccak256Hash(sk.PublicKey().Bytes()).Hex(),
	}
	if description != "" {
		headers["Description"] = description
	}
	a, err := armor.Encode(f, MLDSA44KeyArmoredBlock, headers)
	if err != nil {
		return err
	}
	if _, err := a.Write(b); err != nil {
		return fmt.Errorf("failed to write to file: %w", err)
	}
	return a.Close()
}

// loadArmoredSeed reads the key data of an armored GuardianKey file of the given block type.
func loadArmoredSeed(path string, blockType string, unsafeDevMode bool) ([]byte, error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, fmt.Errorf("failed to open file: %w", err)
	}
	defer f.Close()

	p, err := armor.Decode(f)
	if err != nil {
		return nil, fmt.Errorf("failed to read armored file: %w", err)
	}
	if p.Type != blockType {
		return nil, fmt.Errorf("invalid block type: %s", p.Type)
	}
	b, err := common.SafeRead(p.Body)
	if err != nil {
		return nil, fmt.Errorf("failed to read file: %w", err)
	}

	var m nodev1.GuardianKey
	if err := proto.Unmarshal(b, &m); err != nil {
		return nil, fmt.Errorf("failed to deserialize protobuf: %w", err)
	}
	if !unsafeDevMode && m.UnsafeDeterministicKey {
		return nil, errors.New("refusing to use deterministic key in production")
	}
	return m.Data, nil
}

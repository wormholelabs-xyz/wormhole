package vaa

import (
	"bytes"
	"encoding/binary"
	"errors"
	"fmt"
	"math"
	"sort"

	"github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
)

// SchemeID identifies one exact signature scheme variant (see whitepaper 0018). A change in variant (e.g. parameters,
// encoding or pre-hash mode) is assigned a new SchemeID.
type SchemeID uint8

const (
	// SchemeInvalid is reserved and invalid.
	SchemeInvalid SchemeID = 0

	// SchemeSecp256k1 is secp256k1 ECDSA, encoded exactly as a VAA v1 signature: r(32) | s(32) | v(1), where v is the
	// raw recovery byte (0 or 1). It signs the VAA signing digest itself. Its key commitment is keccak256(X || Y), and a
	// Guardian's address is commitment[12:].
	SchemeSecp256k1 SchemeID = 1

	// SchemeMLDSA44 is ML-DSA-44 per FIPS 204, pure mode, with the empty context string, over the 32-byte message
	// keccak256(VAADigestPrefix || digest). Its key commitment is keccak256(pk).
	SchemeMLDSA44 SchemeID = 2
)

const (
	// VAAVersion1 is the original VAA format, with secp256k1 signatures only.
	VAAVersion1 = uint8(0x01)
	// VAAVersion2 carries one signature block per scheme (see whitepaper 0018).
	VAAVersion2 = uint8(0x02)

	// Secp256k1SignatureSize is the size of a SchemeSecp256k1 signature.
	Secp256k1SignatureSize = 65
	// MLDSA44PublicKeySize is the size of a SchemeMLDSA44 public key (FIPS 204 pkEncode).
	MLDSA44PublicKeySize = 1312
	// MLDSA44SignatureSize is the size of a SchemeMLDSA44 signature (FIPS 204 sigEncode).
	MLDSA44SignatureSize = 2420
)

// VAADigestPrefix is the Guardian Signer (whitepaper 0009) prefix of the VAA signing digest. It is used by post-quantum
// schemes only: SchemeSecp256k1 signs the digest unprefixed, so that VAA v1 signatures remain valid in a VAA v2.
var VAADigestPrefix = []byte("vaa_digest_00000000000000000000000|")

type (
	// SignatureBlock contains the signatures of one scheme in a VAA v2.
	SignatureBlock struct {
		// SchemeID of every signature in the block.
		SchemeID SchemeID
		// Signatures in strictly ascending Guardian index order, all of the same length.
		Signatures []*BlockSignature
	}

	// BlockSignature is the signature of a single Guardian in a signature block.
	BlockSignature struct {
		// Index of the Guardian in the Guardian Set.
		Index uint8
		// Signature bytes, of the scheme's fixed length.
		Signature []byte
	}
)

// String returns a short name for the scheme.
func (s SchemeID) String() string {
	switch s {
	case SchemeInvalid:
		return "invalid"
	case SchemeSecp256k1:
		return "secp256k1"
	case SchemeMLDSA44:
		return "mldsa44"
	default:
		return fmt.Sprintf("scheme%d", uint8(s))
	}
}

// SignatureSize returns the fixed signature size of a scheme known to this package, or 0 if the scheme is unknown.
func (s SchemeID) SignatureSize() int {
	switch s {
	case SchemeSecp256k1:
		return Secp256k1SignatureSize
	case SchemeMLDSA44:
		return MLDSA44SignatureSize
	case SchemeInvalid:
		return 0
	default:
		return 0
	}
}

// SchemeSigningDigest returns the 32-byte message a Guardian signs under the given scheme for a VAA signing digest
// (see [VAA.SigningDigest]): the digest itself for SchemeSecp256k1, and keccak256(VAADigestPrefix || digest) for every
// other scheme.
func SchemeSigningDigest(scheme SchemeID, digest common.Hash) common.Hash {
	if scheme == SchemeSecp256k1 {
		return digest
	}
	return crypto.Keccak256Hash(VAADigestPrefix, digest.Bytes())
}

// Secp256k1Commitment returns the SchemeSecp256k1 key commitment of a 65-byte uncompressed public key (0x04 || X || Y):
// keccak256(X || Y).
func Secp256k1Commitment(uncompressedPubKey []byte) ([32]byte, error) {
	if len(uncompressedPubKey) != 65 || uncompressedPubKey[0] != 0x04 {
		return [32]byte{}, errors.New("expected a 65-byte uncompressed secp256k1 public key")
	}
	return crypto.Keccak256Hash(uncompressedPubKey[1:]), nil
}

// AddressFromSecp256k1Commitment returns the Guardian address of a SchemeSecp256k1 key commitment: commitment[12:].
func AddressFromSecp256k1Commitment(commitment [32]byte) common.Address {
	return common.BytesToAddress(commitment[12:])
}

// SignatureBlock returns the VAA's block for the given scheme, or nil if it has none. A VAA v1's signatures are
// returned as its SchemeSecp256k1 block.
func (v *VAA) SignatureBlock(scheme SchemeID) *SignatureBlock {
	if v.Version == VAAVersion1 {
		if scheme != SchemeSecp256k1 {
			return nil
		}
		block := &SignatureBlock{SchemeID: SchemeSecp256k1, Signatures: make([]*BlockSignature, len(v.Signatures))}
		for i, sig := range v.Signatures {
			block.Signatures[i] = &BlockSignature{Index: sig.Index, Signature: bytes.Clone(sig.Signature[:])}
		}
		return block
	}
	for _, block := range v.SignatureBlocks {
		if block.SchemeID == scheme {
			return block
		}
	}
	return nil
}

// Secp256k1Signatures returns the VAA's secp256k1 signatures: the signatures of a VAA v1, or the SchemeSecp256k1 block
// of a VAA v2. It returns an empty list if a VAA v2 has no SchemeSecp256k1 block.
func (v *VAA) Secp256k1Signatures() ([]*Signature, error) {
	if v.Version != VAAVersion2 {
		return v.Signatures, nil
	}
	block := v.SignatureBlock(SchemeSecp256k1)
	if block == nil {
		return []*Signature{}, nil
	}
	sigs := make([]*Signature, len(block.Signatures))
	for i, sig := range block.Signatures {
		if len(sig.Signature) != Secp256k1SignatureSize {
			return nil, fmt.Errorf("invalid secp256k1 signature length: %d", len(sig.Signature))
		}
		sigs[i] = &Signature{Index: sig.Index}
		copy(sigs[i].Signature[:], sig.Signature)
	}
	return sigs, nil
}

// SchemeIDs returns the schemes of the VAA's signature blocks, in ascending order.
func (v *VAA) SchemeIDs() []SchemeID {
	if v.Version == VAAVersion1 {
		return []SchemeID{SchemeSecp256k1}
	}
	ids := make([]SchemeID, len(v.SignatureBlocks))
	for i, block := range v.SignatureBlocks {
		ids[i] = block.SchemeID
	}
	return ids
}

// ToV2 returns a VAA v2 with the same body and the given signature blocks, which are sorted by SchemeID. Blocks are not
// copied.
func (v *VAA) ToV2(blocks []*SignatureBlock) *VAA {
	sorted := append([]*SignatureBlock(nil), blocks...)
	sort.Slice(sorted, func(i, j int) bool { return sorted[i].SchemeID < sorted[j].SchemeID })
	return &VAA{
		Version:          VAAVersion2,
		GuardianSetIndex: v.GuardianSetIndex,
		SignatureBlocks:  sorted,
		Timestamp:        v.Timestamp,
		Nonce:            v.Nonce,
		Sequence:         v.Sequence,
		ConsistencyLevel: v.ConsistencyLevel,
		EmitterChain:     v.EmitterChain,
		EmitterAddress:   v.EmitterAddress,
		Payload:          v.Payload,
	}
}

// ToV1 returns the VAA v1 equivalent to a VAA v2's SchemeSecp256k1 block. A VAA v1 is returned unchanged.
func (v *VAA) ToV1() (*VAA, error) {
	if v.Version != VAAVersion2 {
		return v, nil
	}
	if v.SignatureBlock(SchemeSecp256k1) == nil {
		return nil, errors.New("VAA has no secp256k1 signature block")
	}
	sigs, err := v.Secp256k1Signatures()
	if err != nil {
		return nil, err
	}
	return &VAA{
		Version:          VAAVersion1,
		GuardianSetIndex: v.GuardianSetIndex,
		Signatures:       sigs,
		Timestamp:        v.Timestamp,
		Nonce:            v.Nonce,
		Sequence:         v.Sequence,
		ConsistencyLevel: v.ConsistencyLevel,
		EmitterChain:     v.EmitterChain,
		EmitterAddress:   v.EmitterAddress,
		Payload:          v.Payload,
	}, nil
}

// WithSchemes returns a VAA v2 that contains only the signature blocks of the given schemes. It returns an error if
// the VAA lacks a block for any of them. Blocks are not copied.
func (v *VAA) WithSchemes(schemes []SchemeID) (*VAA, error) {
	blocks := make([]*SignatureBlock, 0, len(schemes))
	seen := map[SchemeID]bool{}
	for _, scheme := range schemes {
		if seen[scheme] {
			continue
		}
		seen[scheme] = true
		block := v.SignatureBlock(scheme)
		if block == nil {
			return nil, fmt.Errorf("VAA has no %s signature block", scheme)
		}
		blocks = append(blocks, block)
	}
	return v.ToV2(blocks), nil
}

// validateSignatureBlocks checks the blocks of a VAA v2 against the rules every parser applies (whitepaper 0018):
// strictly ascending, valid SchemeIDs; signatures of one length of at least one byte (65 for SchemeSecp256k1); and
// strictly ascending Guardian indices.
func validateSignatureBlocks(blocks []*SignatureBlock) error {
	if len(blocks) > math.MaxUint8 {
		return fmt.Errorf("too many signature blocks: %d", len(blocks))
	}
	last := SchemeInvalid
	for _, block := range blocks {
		if block == nil {
			return errors.New("nil signature block")
		}
		if block.SchemeID <= last {
			return errors.New("signature blocks must be in strictly ascending scheme order")
		}
		last = block.SchemeID
		if len(block.Signatures) > math.MaxUint8 {
			return fmt.Errorf("too many signatures in %s block: %d", block.SchemeID, len(block.Signatures))
		}
		sigLen := -1
		lastIndex := -1
		for _, sig := range block.Signatures {
			if sig == nil {
				return errors.New("nil signature")
			}
			if int(sig.Index) <= lastIndex {
				return errors.New("signature indices must be strictly ascending")
			}
			lastIndex = int(sig.Index)
			if sigLen == -1 {
				sigLen = len(sig.Signature)
			} else if len(sig.Signature) != sigLen {
				return fmt.Errorf("signatures in %s block differ in length", block.SchemeID)
			}
		}
		if sigLen == 0 {
			return fmt.Errorf("empty signature in %s block", block.SchemeID)
		}
		if block.SchemeID == SchemeSecp256k1 && sigLen != -1 && sigLen != Secp256k1SignatureSize {
			return fmt.Errorf("invalid secp256k1 signature length: %d", sigLen)
		}
		// BlockLen = 1 + n * (1 + sigLen) must fit in a uint32.
		if sigLen > 0 && uint64(len(block.Signatures))*uint64(1+sigLen)+1 > math.MaxUint32 {
			return fmt.Errorf("%s block too large", block.SchemeID)
		}
	}
	return nil
}

// writeSignatureBlocks writes LenSignatureBlocks and the blocks of a VAA v2.
func writeSignatureBlocks(buf *bytes.Buffer, blocks []*SignatureBlock) error {
	if err := validateSignatureBlocks(blocks); err != nil {
		return err
	}
	MustWrite(buf, binary.BigEndian, uint8(len(blocks))) // #nosec G115 -- checked by validateSignatureBlocks
	for _, block := range blocks {
		blockLen := 1
		if len(block.Signatures) > 0 {
			blockLen += len(block.Signatures) * (1 + len(block.Signatures[0].Signature))
		}
		MustWrite(buf, binary.BigEndian, uint8(block.SchemeID))
		MustWrite(buf, binary.BigEndian, uint32(blockLen))             // #nosec G115 -- checked by validateSignatureBlocks
		MustWrite(buf, binary.BigEndian, uint8(len(block.Signatures))) // #nosec G115 -- checked by validateSignatureBlocks
		for _, sig := range block.Signatures {
			MustWrite(buf, binary.BigEndian, sig.Index)
			buf.Write(sig.Signature)
		}
	}
	return nil
}

// readSignatureBlocks reads LenSignatureBlocks and the blocks of a VAA v2, applying the parsing rules of whitepaper
// 0018. Blocks of unknown schemes are kept.
func readSignatureBlocks(reader *bytes.Reader) ([]*SignatureBlock, error) {
	numBlocks, err := reader.ReadByte()
	if err != nil {
		return nil, errors.New("failed to read signature block count")
	}

	blocks := make([]*SignatureBlock, 0, numBlocks)
	last := SchemeInvalid
	for i := 0; i < int(numBlocks); i++ {
		schemeByte, err := reader.ReadByte()
		if err != nil {
			return nil, fmt.Errorf("failed to read scheme of signature block [%d]", i)
		}
		scheme := SchemeID(schemeByte)
		if scheme <= last {
			return nil, errors.New("signature blocks must be in strictly ascending scheme order")
		}
		last = scheme

		var blockLen uint32
		if err := binary.Read(reader, binary.BigEndian, &blockLen); err != nil {
			return nil, fmt.Errorf("failed to read length of signature block [%d]: %w", i, err)
		}
		if blockLen == 0 || uint64(blockLen) > uint64(reader.Len()) {
			return nil, fmt.Errorf("invalid length of signature block [%d]: %d", i, blockLen)
		}

		numSigs, err := reader.ReadByte()
		if err != nil {
			return nil, fmt.Errorf("failed to read signature count of block [%d]", i)
		}
		sigLen := 0
		if numSigs == 0 {
			if blockLen != 1 {
				return nil, fmt.Errorf("invalid signature block [%d]: no signatures but length %d", i, blockLen)
			}
		} else {
			entries := blockLen - 1
			if entries%uint32(numSigs) != 0 || entries/uint32(numSigs) < 2 {
				return nil, fmt.Errorf("invalid signature block [%d]: length %d for %d signatures", i, blockLen, numSigs)
			}
			sigLen = int(entries/uint32(numSigs)) - 1
			if scheme == SchemeSecp256k1 && sigLen != Secp256k1SignatureSize {
				return nil, fmt.Errorf("invalid secp256k1 signature length: %d", sigLen)
			}
		}

		// An empty block is parsed with nil Signatures, so that the parsed VAA equals the one that was marshaled.
		block := &SignatureBlock{SchemeID: scheme}
		if numSigs > 0 {
			block.Signatures = make([]*BlockSignature, numSigs)
		}
		lastIndex := -1
		for j := 0; j < int(numSigs); j++ {
			index, err := reader.ReadByte()
			if err != nil {
				return nil, fmt.Errorf("failed to read guardian index [%d] of block [%d]", j, i)
			}
			if int(index) <= lastIndex {
				return nil, errors.New("signature indices must be strictly ascending")
			}
			lastIndex = int(index)
			sig := make([]byte, sigLen)
			if n, err := reader.Read(sig); err != nil || n != sigLen {
				return nil, fmt.Errorf("failed to read signature [%d] of block [%d]: %w", j, i, err)
			}
			block.Signatures[j] = &BlockSignature{Index: index, Signature: sig}
		}
		blocks = append(blocks, block)
	}
	return blocks, nil
}

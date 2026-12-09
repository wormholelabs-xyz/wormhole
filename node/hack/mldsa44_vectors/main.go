// mldsa44_vectors generates ML-DSA-44 test vectors in the form Wormhole's
// SchemeMLDSA44 uses: FIPS 204 pure mode with the empty context string, over
// the 32-byte message keccak256("vaa_digest_00000000000000000000000|" || digest),
// where digest is the VAA signing digest (see
// whitepapers/0018_post_quantum_cryptography.md and 0009_guardian_signer.md).
//
// Signing and every expected result come from the Go standard library's
// crypto/mldsa, an implementation independent of the EVM verifier under test.
// Keccak-256 comes from golang.org/x/crypto/sha3, since the standard library's
// crypto/sha3 is SHA-3. The output is JSON on stdout, consumed by
// ethereum/mldsa/test/fixtures/generate.py.
//
// This is a separate module because crypto/mldsa needs Go 1.27, newer than
// the node module's toolchain. Usage:
//
//	go run . > ../../../ethereum/mldsa/test/fixtures/wormhole_vectors.json
package main

import (
	"crypto/mldsa"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"

	"golang.org/x/crypto/sha3"
)

// vaaDigestPrefix is the Guardian Signer prefix of SchemeMLDSA44 VAA signatures.
const vaaDigestPrefix = "vaa_digest_00000000000000000000000|"

const (
	// numKeys is a quorum of a 19-Guardian set.
	numKeys = 13
	// The first numDigestKeys keys each sign numDigests digests.
	numDigestKeys = 3
	numDigests    = 3
)

// vector is one signature. Msg is the ML-DSA message M, checked with the empty
// context. Digest is the VAA digest it was derived from, if any, for checking
// through the registry's ISchemeVerifier interface.
type vector struct {
	Key     int    `json:"key"`
	Digest  string `json:"digest"`
	Msg     string `json:"msg"`
	Sig     string `json:"sig"`
	Valid   bool   `json:"valid"`
	Comment string `json:"comment"`
}

type output struct {
	Keys    []string `json:"keys"`
	Vectors []vector `json:"vectors"`
}

func hexOf(b []byte) string { return "0x" + hex.EncodeToString(b) }

// deterministic derives reproducible test inputs from a label.
func deterministic(label string) [32]byte { return sha256.Sum256([]byte(label)) }

func keccak256(parts ...[]byte) []byte {
	h := sha3.NewLegacyKeccak256()
	for _, p := range parts {
		h.Write(p)
	}
	return h.Sum(nil)
}

// vaaMessage is the message SchemeMLDSA44 signs for a VAA digest.
func vaaMessage(digest []byte) []byte { return keccak256([]byte(vaaDigestPrefix), digest) }

func must[T any](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}

// sign signs deterministically so the output is reproducible. Guardians sign
// with randomness, which does not change how a signature verifies.
func sign(sk *mldsa.PrivateKey, msg []byte, ctx string) []byte {
	return must(sk.SignDeterministic(msg, &mldsa.Options{Context: ctx}))
}

func main() {
	var out output
	sks := make([]*mldsa.PrivateKey, numKeys)
	for i := range numKeys {
		seed := deterministic(fmt.Sprintf("wormhole mldsa44 test key %d", i))
		sks[i] = must(mldsa.NewPrivateKey(mldsa.MLDSA44(), seed[:]))
		out.Keys = append(out.Keys, hexOf(sks[i].PublicKey().Bytes()))
	}

	// add records a vector of a signature checked against vaaMessage(digest)
	// with the empty context, after checking that crypto/mldsa agrees with the
	// expected result.
	add := func(key int, digest, sig []byte, valid bool, comment string) {
		msg := vaaMessage(digest)
		err := mldsa.Verify(sks[key].PublicKey(), msg, sig, &mldsa.Options{})
		if (err == nil) != valid {
			panic(fmt.Sprintf("crypto/mldsa disagrees with the expected result for %q: %v", comment, err))
		}
		out.Vectors = append(out.Vectors, vector{key, hexOf(digest), hexOf(msg), hexOf(sig), valid, comment})
	}

	signVAA := func(key int, digest []byte) []byte { return sign(sks[key], vaaMessage(digest), "") }

	for k := range numDigestKeys {
		for d := range numDigests {
			digest := deterministic(fmt.Sprintf("wormhole vaa digest %d/%d", k, d))
			add(k, digest[:], signVAA(k, digest[:]), true, fmt.Sprintf("key %d digest %d: valid", k, d))
		}
	}

	// One digest signed by every key, as a quorum of Guardians would.
	quorumDigest := deterministic("wormhole vaa quorum digest")
	for k := range numKeys {
		add(k, quorumDigest[:], signVAA(k, quorumDigest[:]), true, fmt.Sprintf("quorum: key %d", k))
	}

	digest := deterministic("wormhole vaa digest 0/0")
	good := signVAA(0, digest[:])

	wrongDigest := digest
	wrongDigest[31] ^= 1
	add(0, wrongDigest[:], good, false, "different digest")
	add(1, digest[:], good, false, "signed by a different key")
	add(0, digest[:], sign(sks[0], digest[:], ""), false, "signed the digest without the prefix")
	add(0, digest[:], sign(sks[0], keccak256([]byte("heartbeat|"), digest[:]), ""), false, "signed with a different prefix")
	add(0, digest[:], sign(sks[0], vaaMessage(digest[:]), "wormhole_vaa"), false, "signed with a non-empty context")
	add(0, digest[:], sign(sks[0], digest[:], "wormhole_vaa"), false, "signed the digest with a context instead of the prefix")

	enc := json.NewEncoder(os.Stdout)
	enc.SetIndent("", "  ")
	if err := enc.Encode(out); err != nil {
		panic(err)
	}
}

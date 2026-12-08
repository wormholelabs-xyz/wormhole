// mldsa44_vectors generates ML-DSA-44 test vectors in the form Wormhole's
// SchemeMLDSA44 uses: FIPS 204 pure mode over a 32-byte VAA digest with the
// context string "wormhole_vaa" (see whitepapers/0018_post_quantum_cryptography.md).
//
// Signing and every expected result come from the Go standard library's
// crypto/mldsa, an implementation independent of the EVM verifier under test.
// The output is JSON on stdout, consumed by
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
)

// The context string of SchemeMLDSA44.
const wormholeContext = "wormhole_vaa"

const (
	// numKeys is a quorum of a 19-Guardian set.
	numKeys = 13
	// The first numDigestKeys keys each sign numDigests digests.
	numDigestKeys = 3
	numDigests    = 3
)

type vector struct {
	Key     int    `json:"key"`
	Ctx     string `json:"ctx"`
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

	// add records a vector after checking that crypto/mldsa agrees with the
	// expected result.
	add := func(key int, ctx string, msg, sig []byte, valid bool, comment string) {
		err := mldsa.Verify(sks[key].PublicKey(), msg, sig, &mldsa.Options{Context: ctx})
		if (err == nil) != valid {
			panic(fmt.Sprintf("crypto/mldsa disagrees with the expected result for %q: %v", comment, err))
		}
		out.Vectors = append(out.Vectors, vector{key, hexOf([]byte(ctx)), hexOf(msg), hexOf(sig), valid, comment})
	}

	for k := range numDigestKeys {
		for d := range numDigests {
			digest := deterministic(fmt.Sprintf("wormhole vaa digest %d/%d", k, d))
			add(k, wormholeContext, digest[:], sign(sks[k], digest[:], wormholeContext), true,
				fmt.Sprintf("key %d digest %d: valid", k, d))
		}
	}

	// One digest signed by every key, as a quorum of Guardians would.
	quorumDigest := deterministic("wormhole vaa quorum digest")
	for k := range numKeys {
		add(k, wormholeContext, quorumDigest[:], sign(sks[k], quorumDigest[:], wormholeContext), true,
			fmt.Sprintf("quorum: key %d", k))
	}

	digest := deterministic("wormhole vaa digest 0/0")
	good := sign(sks[0], digest[:], wormholeContext)

	wrongDigest := digest
	wrongDigest[31] ^= 1
	add(0, wormholeContext, wrongDigest[:], good, false, "different digest")
	add(1, wormholeContext, digest[:], good, false, "signed by a different key")
	add(0, wormholeContext, digest[:], sign(sks[0], digest[:], ""), false, "signed with the empty context")
	add(0, wormholeContext, digest[:], sign(sks[0], digest[:], "wormhole_vab"), false, "signed with a different context")
	add(0, "", digest[:], good, false, "wormhole signature checked with the empty context")
	add(0, "", digest[:], sign(sks[0], digest[:], ""), true, "empty context, checked with the empty context")

	enc := json.NewEncoder(os.Stdout)
	enc.SetIndent("", "  ")
	if err := enc.Encode(out); err != nil {
		panic(err)
	}
}

// mldsa65_vectors generates the test fixtures of the NEAR Core contract's
// SchemeMLDSA65 support (see whitepapers/0018_post_quantum_cryptography.md):
//
//   - Guardian keys for SchemeSecp256k1 and SchemeMLDSA65, and their commitments
//   - VAA bodies, mostly governance actions, each signed by every Guardian in
//     both schemes, so that tests can assemble VAA v1 and v2 from any subset
//     of Guardians and schemes (the signed digest covers only the body)
//   - ML-DSA-65 vectors in the form SchemeMLDSA65 uses: FIPS 204 pure mode with
//     the empty context string, over the 32-byte message
//     keccak256("vaa_digest_00000000000000000000000|" || digest), where digest
//     is the VAA signing digest (see whitepapers/0009_guardian_signer.md)
//
// Signing and every expected ML-DSA result come from the Go standard library's
// crypto/mldsa, an implementation independent of nearcore's ml_dsa_verify host
// function under test. Keccak-256 comes from golang.org/x/crypto/sha3, since
// the standard library's crypto/sha3 is SHA-3.
//
// This is a separate module because crypto/mldsa needs Go 1.27, newer than
// the node module's toolchain. Usage:
//
//	go run . > ../../../near/contracts/wormhole/src/tests/fixtures.json
package main

import (
	"crypto/mldsa"
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"

	"github.com/decred/dcrd/dcrec/secp256k1/v4"
	"github.com/decred/dcrd/dcrec/secp256k1/v4/ecdsa"
	"golang.org/x/crypto/sha3"
)

// vaaDigestPrefix is the Guardian Signer prefix of SchemeMLDSA65 VAA signatures.
const vaaDigestPrefix = "vaa_digest_00000000000000000000000|"

// SchemeIDs
const (
	schemeSecp256k1 = 1
	schemeMLDSA44   = 2
	schemeMLDSA65   = 3
)

const (
	// quorum(4) == 3
	numGuardians = 4

	chainSolana   = 1
	chainEthereum = 2
	chainNear     = 15

	// Governance actions of the Core module
	actionSetMessageFee         = 3
	actionGuardianSetUpgrade    = 2
	actionGuardianSetUpgradeV2  = 6
	actionSetVerificationPolicy = 7
)

type guardian struct {
	secp  *secp256k1.PrivateKey
	mldsa *mldsa.PrivateKey
}

type guardianOut struct {
	Address string `json:"address"`
	// SchemeID => commitment, as in GuardianSetUpgradeV2
	Commitments      map[int]string `json:"commitments"`
	MLDSA65PublicKey string         `json:"mldsa65PublicKey"`
}

type bodyOut struct {
	Comment string `json:"comment"`
	Body    string `json:"body"`
	// The VAA signing digest, keccak256(keccak256(body))
	Digest string `json:"digest"`
	// SchemeID => one signature per Guardian, in Guardian index order
	Signatures map[int][]string `json:"signatures"`
}

// vector is one ML-DSA-65 signature. Msg is the ML-DSA message M, checked
// with the empty context. Digest is the VAA digest it was derived from.
type vector struct {
	Key     int    `json:"key"`
	Digest  string `json:"digest"`
	Msg     string `json:"msg"`
	Sig     string `json:"sig"`
	Valid   bool   `json:"valid"`
	Comment string `json:"comment"`
}

type output struct {
	Guardians []guardianOut      `json:"guardians"`
	Bodies    map[string]bodyOut `json:"bodies"`
	Vectors   []vector           `json:"vectors"`
}

func hexOf(b []byte) string { return hex.EncodeToString(b) }

// deterministic derives reproducible test inputs from a label.
func deterministic(label string) [32]byte { return sha256.Sum256([]byte(label)) }

func keccak256(parts ...[]byte) []byte {
	h := sha3.NewLegacyKeccak256()
	for _, p := range parts {
		h.Write(p)
	}
	return h.Sum(nil)
}

// vaaMessage is the message SchemeMLDSA65 signs for a VAA digest.
func vaaMessage(digest []byte) []byte { return keccak256([]byte(vaaDigestPrefix), digest) }

func must[T any](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}

// signMLDSA signs deterministically so the output is reproducible. Guardians
// sign with randomness, which does not change how a signature verifies.
func signMLDSA(sk *mldsa.PrivateKey, msg []byte, ctx string) []byte {
	return must(sk.SignDeterministic(msg, &mldsa.Options{Context: ctx}))
}

// signSecp256k1 signs a digest as a VAA v1 signature: r(32) | s(32) | v(1),
// where v is the raw recovery byte (0 or 1).
func signSecp256k1(sk *secp256k1.PrivateKey, digest []byte) []byte {
	compact := ecdsa.SignCompact(sk, digest, false) // 27 + v | r | s
	return append(compact[1:65:65], compact[0]-27)
}

// secpCommitment is keccak256(X || Y), whose last 20 bytes are the address.
func secpCommitment(sk *secp256k1.PrivateKey) []byte {
	return keccak256(sk.PubKey().SerializeUncompressed()[1:])
}

// mldsa44Commitment stands in for an ML-DSA-44 commitment: NEAR keeps the
// commitments of schemes it does not verify, so they need not be real.
func mldsa44Commitment(i int) []byte {
	return keccak256([]byte(fmt.Sprintf("wormhole mldsa44 placeholder key %d", i)))
}

type writer []byte

func (w *writer) u8(v uint8)     { *w = append(*w, v) }
func (w *writer) u16(v uint16)   { *w = binary.BigEndian.AppendUint16(*w, v) }
func (w *writer) u32(v uint32)   { *w = binary.BigEndian.AppendUint32(*w, v) }
func (w *writer) u64(v uint64)   { *w = binary.BigEndian.AppendUint64(*w, v) }
func (w *writer) bytes(b []byte) { *w = append(*w, b...) }
func (w *writer) zeros(n int)    { *w = append(*w, make([]byte, n)...) }
func (w *writer) bitmap(ids ...int) {
	var b [32]byte
	for _, id := range ids {
		b[31-id/8] |= 1 << (id % 8)
	}
	w.bytes(b[:])
}

// coreGovernance is the header of a Core governance payload.
func coreGovernance(action uint8, chain uint16) writer {
	var w writer
	w.zeros(28)
	w.bytes([]byte("Core"))
	w.u8(action)
	w.u16(chain)
	return w
}

// body builds a VAA body. Each body gets its own sequence, so its hash is unique.
func body(emitterChain uint16, emitter [32]byte, sequence uint64, payload []byte) []byte {
	var w writer
	w.u32(1_700_000_000) // timestamp
	w.u32(0)             // nonce
	w.u16(emitterChain)
	w.bytes(emitter[:])
	w.u64(sequence)
	w.u8(32) // consistency level
	w.bytes(payload)
	return w
}

var governanceEmitter = [32]byte{31: 4}

type schemeKeys struct {
	id          int
	commitments [][]byte
}

func guardianSetUpgradeV2(chain uint16, index uint32, n int, schemes ...schemeKeys) []byte {
	w := coreGovernance(actionGuardianSetUpgradeV2, chain)
	w.u32(index)
	w.u8(uint8(n))
	w.u8(uint8(len(schemes)))
	for _, s := range schemes {
		w.u8(uint8(s.id))
		for _, c := range s.commitments {
			w.bytes(c)
		}
	}
	return w
}

func guardianSetUpgrade(index uint32, addresses [][]byte) []byte {
	w := coreGovernance(actionGuardianSetUpgrade, 0)
	w.u32(index)
	w.u8(uint8(len(addresses)))
	for _, a := range addresses {
		w.bytes(a)
	}
	return w
}

type verifier struct {
	schemeID int
	address  [32]byte
}

func setVerificationPolicy(chain uint16, index uint64, accepted, required, governanceRequired []int, verifiers ...verifier) []byte {
	w := coreGovernance(actionSetVerificationPolicy, chain)
	w.u64(index)
	w.bitmap(accepted...)
	w.bitmap(required...)
	w.bitmap(governanceRequired...)
	w.u8(uint8(len(verifiers)))
	for _, v := range verifiers {
		w.u8(uint8(v.schemeID))
		w.bytes(v.address[:])
	}
	return w
}

func setMessageFee(fee uint64) []byte {
	w := coreGovernance(actionSetMessageFee, chainNear)
	w.zeros(24)
	w.u64(fee)
	return w
}

// tokenBridgeRegisterChain is a token bridge RegisterChain (action 1) for
// every chain, registering `emitter` as the token bridge of `chain`.
func tokenBridgeRegisterChain(chain uint16, emitter [32]byte) []byte {
	var w writer
	w.zeros(21)
	w.bytes([]byte("TokenBridge"))
	w.u8(1)
	w.u16(0)
	w.u16(chain)
	w.bytes(emitter[:])
	return w
}

// tokenBridgeAssetMeta is a token bridge AssetMeta (payload 2) attesting a token.
func tokenBridgeAssetMeta(token [32]byte, chain uint16, decimals uint8, symbol, name string) []byte {
	var w writer
	w.u8(2)
	w.bytes(token[:])
	w.u16(chain)
	w.u8(decimals)
	for _, s := range []string{symbol, name} {
		var b [32]byte
		copy(b[:], s)
		w.bytes(b[:])
	}
	return w
}

func ids(v ...int) []int { return v }

func main() {
	guardians := make([]guardian, numGuardians)
	out := output{Bodies: map[string]bodyOut{}}
	var addresses, secpCommitments, mldsa65Commitments, mldsa44Commitments [][]byte
	for i := range guardians {
		secpSeed := deterministic(fmt.Sprintf("wormhole near secp256k1 test key %d", i))
		mldsaSeed := deterministic(fmt.Sprintf("wormhole near mldsa65 test key %d", i))
		guardians[i] = guardian{
			secp:  secp256k1.PrivKeyFromBytes(secpSeed[:]),
			mldsa: must(mldsa.NewPrivateKey(mldsa.MLDSA65(), mldsaSeed[:])),
		}
		pk := guardians[i].mldsa.PublicKey().Bytes()
		sc := secpCommitment(guardians[i].secp)
		addresses = append(addresses, sc[12:])
		secpCommitments = append(secpCommitments, sc)
		mldsa65Commitments = append(mldsa65Commitments, keccak256(pk))
		mldsa44Commitments = append(mldsa44Commitments, mldsa44Commitment(i))
		out.Guardians = append(out.Guardians, guardianOut{
			Address: hexOf(sc[12:]),
			Commitments: map[int]string{
				schemeSecp256k1: hexOf(sc),
				schemeMLDSA44:   hexOf(mldsa44Commitment(i)),
				schemeMLDSA65:   hexOf(keccak256(pk)),
			},
			MLDSA65PublicKey: hexOf(pk),
		})
	}

	secpKeys := schemeKeys{schemeSecp256k1, secpCommitments}
	mldsa44Keys := schemeKeys{schemeMLDSA44, mldsa44Commitments}
	mldsa65Keys := schemeKeys{schemeMLDSA65, mldsa65Commitments}

	var sequence uint64
	add := func(name, comment string, emitterChain uint16, emitter [32]byte, payload []byte) {
		if _, ok := out.Bodies[name]; ok {
			panic("duplicate body " + name)
		}
		sequence++
		b := body(emitterChain, emitter, sequence, payload)
		digest := keccak256(keccak256(b))
		sigs := map[int][]string{}
		for _, g := range guardians {
			sigs[schemeSecp256k1] = append(sigs[schemeSecp256k1], hexOf(signSecp256k1(g.secp, digest)))
			sigs[schemeMLDSA65] = append(sigs[schemeMLDSA65], hexOf(signMLDSA(g.mldsa, vaaMessage(digest), "")))
		}
		out.Bodies[name] = bodyOut{comment, hexOf(b), hexOf(digest), sigs}
	}
	governance := func(name, comment string, payload []byte) {
		add(name, comment, chainSolana, governanceEmitter, payload)
	}

	// A message, as an integrator would receive it
	add("message", "a message from Ethereum", chainEthereum, deterministic("emitter"), []byte("hello, post-quantum NEAR"))

	// GuardianSetUpgradeV2
	governance("gsu2_set1", "set 1 with secp256k1, ML-DSA-44 and ML-DSA-65 keys",
		guardianSetUpgradeV2(0, 1, numGuardians, secpKeys, mldsa44Keys, mldsa65Keys))
	governance("gsu2_set1_near", "set 1 for NEAR only, with secp256k1 and ML-DSA-65 keys",
		guardianSetUpgradeV2(chainNear, 1, numGuardians, secpKeys, mldsa65Keys))
	governance("gsu2_set1_wrong_chain", "set 1 for Ethereum only",
		guardianSetUpgradeV2(chainEthereum, 1, numGuardians, secpKeys, mldsa65Keys))
	governance("gsu2_set1_mldsa65_only", "set 1 with only ML-DSA-65 keys",
		guardianSetUpgradeV2(0, 1, numGuardians, mldsa65Keys))
	governance("gsu2_set1_empty", "set 1 with no guardians",
		guardianSetUpgradeV2(0, 1, 0, schemeKeys{schemeSecp256k1, nil}))
	governance("gsu2_set2", "set 2 with secp256k1, ML-DSA-44 and ML-DSA-65 keys",
		guardianSetUpgradeV2(0, 2, numGuardians, secpKeys, mldsa44Keys, mldsa65Keys))
	governance("gsu2_set2_secp_only", "set 2 with only secp256k1 keys",
		guardianSetUpgradeV2(0, 2, numGuardians, secpKeys))
	governance("gsu2_set2_mldsa65_only", "set 2 with only ML-DSA-65 keys",
		guardianSetUpgradeV2(0, 2, numGuardians, mldsa65Keys))

	// The original GuardianSetUpgrade (action 2)
	governance("gsu1_set1", "original upgrade to set 1", guardianSetUpgrade(1, addresses))
	governance("gsu1_set2", "original upgrade to set 2", guardianSetUpgrade(2, addresses))

	// SetVerificationPolicy
	governance("policy1_accept", "index 1: accept ML-DSA-65",
		setVerificationPolicy(chainNear, 1, ids(1, 3), ids(), ids(1)))
	governance("policy2_governance", "index 2: also require ML-DSA-65 for governance",
		setVerificationPolicy(chainNear, 2, ids(1, 3), ids(), ids(1, 3)))
	governance("policy3_require", "index 3: require ML-DSA-65",
		setVerificationPolicy(chainNear, 3, ids(1, 3), ids(3), ids(1, 3)))
	governance("policy4_retire_secp", "index 4: retire secp256k1",
		setVerificationPolicy(chainNear, 4, ids(3), ids(3), ids(3)))
	governance("policy4_disable_mldsa65", "index 4: stop accepting ML-DSA-65",
		setVerificationPolicy(chainNear, 4, ids(1), ids(), ids(1)))
	governance("policy5_accept", "index 5: accept ML-DSA-65 again",
		setVerificationPolicy(chainNear, 5, ids(1, 3), ids(), ids(1)))
	governance("policy1_governance_any", "index 1: accept ML-DSA-65, nothing governance-required",
		setVerificationPolicy(chainNear, 1, ids(1, 3), ids(), ids()))
	governance("policy1_mldsa65_only", "index 1: accept and require only ML-DSA-65",
		setVerificationPolicy(chainNear, 1, ids(3), ids(3), ids(3)))
	governance("policy7_skip", "index 7: accept ML-DSA-65, skipping indices",
		setVerificationPolicy(chainNear, 7, ids(1, 3), ids(), ids(1)))
	governance("policy1_secp_only", "index 1: the initial policy",
		setVerificationPolicy(chainNear, 1, ids(1), ids(), ids(1)))
	governance("policy_invalid_mldsa44", "index 9: accept ML-DSA-44, which NEAR does not verify",
		setVerificationPolicy(chainNear, 9, ids(1, 2), ids(), ids(1)))
	governance("policy_invalid_verifier", "index 9: a verifier for ML-DSA-65, which NEAR verifies natively",
		setVerificationPolicy(chainNear, 9, ids(1, 3), ids(), ids(1), verifier{schemeMLDSA65, deterministic("verifier")}))
	governance("policy_invalid_empty", "index 9: nothing accepted",
		setVerificationPolicy(chainNear, 9, ids(), ids(), ids()))
	governance("policy_invalid_scheme0", "index 9: SchemeID 0 accepted",
		setVerificationPolicy(chainNear, 9, ids(0, 1), ids(), ids(1)))
	governance("policy_invalid_required", "index 9: required but not accepted",
		setVerificationPolicy(chainNear, 9, ids(1), ids(3), ids(1)))
	governance("policy_invalid_governance", "index 9: governance-required but not accepted",
		setVerificationPolicy(chainNear, 9, ids(1), ids(), ids(1, 3)))
	governance("policy_invalid_chain", "index 9: for Ethereum",
		setVerificationPolicy(chainEthereum, 9, ids(1, 3), ids(), ids(1)))
	governance("policy_invalid_chain0", "index 9: for chain 0",
		setVerificationPolicy(0, 9, ids(1, 3), ids(), ids(1)))

	// Other governance
	governance("set_fee", "set the message fee to 7", setMessageFee(7))

	// The token bridge
	ethereumTokenBridge := deterministic("ethereum token bridge")
	governance("tb_register_ethereum", "token bridge: register Ethereum's token bridge",
		tokenBridgeRegisterChain(chainEthereum, ethereumTokenBridge))
	governance("tb_register_bsc", "token bridge: register BSC's token bridge",
		tokenBridgeRegisterChain(4, deterministic("bsc token bridge")))
	add("tb_attest", "token bridge: attest a token from Ethereum", chainEthereum, ethereumTokenBridge,
		tokenBridgeAssetMeta(deterministic("ethereum token"), chainEthereum, 18, "PQT", "Post-Quantum Token"))

	addVectors(&out, guardians)

	enc := json.NewEncoder(os.Stdout)
	enc.SetIndent("", "  ")
	if err := enc.Encode(out); err != nil {
		panic(err)
	}
}

// addVectors adds ML-DSA-65 vectors of SchemeMLDSA65 VAA signatures, valid and
// invalid, after checking that crypto/mldsa agrees with each expected result.
func addVectors(out *output, guardians []guardian) {
	add := func(key int, digest, sig []byte, valid bool, comment string) {
		msg := vaaMessage(digest)
		err := mldsa.Verify(guardians[key].mldsa.PublicKey(), msg, sig, &mldsa.Options{})
		if (err == nil) != valid {
			panic(fmt.Sprintf("crypto/mldsa disagrees with the expected result for %q: %v", comment, err))
		}
		out.Vectors = append(out.Vectors, vector{key, hexOf(digest), hexOf(msg), hexOf(sig), valid, comment})
	}
	signVAA := func(key int, digest []byte) []byte { return signMLDSA(guardians[key].mldsa, vaaMessage(digest), "") }

	for k := range guardians {
		for d := range 2 {
			digest := deterministic(fmt.Sprintf("wormhole vaa digest %d/%d", k, d))
			add(k, digest[:], signVAA(k, digest[:]), true, fmt.Sprintf("key %d digest %d: valid", k, d))
		}
	}

	digest := deterministic("wormhole vaa digest 0/0")
	good := signVAA(0, digest[:])

	wrongDigest := digest
	wrongDigest[31] ^= 1
	add(0, wrongDigest[:], good, false, "different digest")
	add(1, digest[:], good, false, "signed by a different key")
	add(0, digest[:], signMLDSA(guardians[0].mldsa, digest[:], ""), false, "signed the digest without the prefix")
	add(0, digest[:], signMLDSA(guardians[0].mldsa, keccak256([]byte("heartbeat|"), digest[:]), ""), false, "signed with a different prefix")
	add(0, digest[:], signMLDSA(guardians[0].mldsa, vaaMessage(digest[:]), "wormhole_vaa"), false, "signed with a non-empty context")
	add(0, digest[:], signMLDSA(guardians[0].mldsa, digest[:], "wormhole_vaa"), false, "signed the digest with a context instead of the prefix")

	flipped := append([]byte(nil), good...)
	flipped[100] ^= 1
	add(0, digest[:], flipped, false, "a flipped bit in the signature")
}

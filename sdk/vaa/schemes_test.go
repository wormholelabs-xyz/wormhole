package vaa

import (
	"bytes"
	"crypto/ecdsa"
	"encoding/binary"
	"encoding/hex"
	"testing"

	"github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/crypto"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func testGuardianKeys(t *testing.T, n int) ([]*ecdsa.PrivateKey, []common.Address) {
	t.Helper()
	keys := make([]*ecdsa.PrivateKey, n)
	addrs := make([]common.Address, n)
	for i := range keys {
		k, err := crypto.GenerateKey()
		require.NoError(t, err)
		keys[i] = k
		addrs[i] = crypto.PubkeyToAddress(k.PublicKey)
	}
	return keys, addrs
}

// testV2 returns a VAA v2 with a secp256k1 block signed by the given keys and a block of fake 2,420-byte signatures.
func testV2(t *testing.T, keys []*ecdsa.PrivateKey, pqIndices ...uint8) *VAA {
	t.Helper()
	v1 := getVaa()
	for i, k := range keys {
		v1.AddSignature(k, uint8(i)) // #nosec G115 -- test
	}
	secp := v1.SignatureBlock(SchemeSecp256k1)
	pq := &SignatureBlock{SchemeID: SchemeMLDSA44}
	for _, i := range pqIndices {
		pq.Signatures = append(pq.Signatures, &BlockSignature{Index: i, Signature: bytes.Repeat([]byte{i + 1}, MLDSA44SignatureSize)})
	}
	return v1.ToV2([]*SignatureBlock{pq, secp})
}

func TestVAAv2RoundTrip(t *testing.T) {
	keys, _ := testGuardianKeys(t, 4)
	v := testV2(t, keys[:3], 0, 2, 3)
	unknown := &SignatureBlock{SchemeID: 200, Signatures: []*BlockSignature{{Index: 1, Signature: []byte{0xaa}}}}
	v.SignatureBlocks = append(v.SignatureBlocks, unknown, &SignatureBlock{SchemeID: 201})

	data, err := v.Marshal()
	require.NoError(t, err)
	assert.Equal(t, VAAVersion2, data[0])

	got, err := Unmarshal(data)
	require.NoError(t, err)
	assert.Equal(t, v.SignatureBlocks, got.SignatureBlocks)
	assert.Empty(t, got.Signatures)
	assert.Equal(t, v.SigningDigest(), got.SigningDigest())
	assert.Equal(t, []SchemeID{SchemeSecp256k1, SchemeMLDSA44, 200, 201}, got.SchemeIDs())

	again, err := got.Marshal()
	require.NoError(t, err)
	assert.Equal(t, data, again)
}

func TestVAAv2Encoding(t *testing.T) {
	v := getVaa()
	v2 := v.ToV2([]*SignatureBlock{
		{SchemeID: 3, Signatures: []*BlockSignature{{Index: 1, Signature: []byte{0xaa, 0xbb}}, {Index: 4, Signature: []byte{0xcc, 0xdd}}}},
		{SchemeID: 5},
	})
	data, err := v2.Marshal()
	require.NoError(t, err)

	want := "02" + "00000001" + "02" +
		"03" + "00000007" + "02" + "01aabb" + "04ccdd" +
		"05" + "00000001" + "00" +
		hex.EncodeToString(v.serializeBody())
	assert.Equal(t, want, hex.EncodeToString(data))
}

func TestVAAv2BodyMatchesV1(t *testing.T) {
	keys, addrs := testGuardianKeys(t, 4)
	v2 := testV2(t, keys[:3], 1)
	v1 := getVaa()

	// The digest, and therefore replay protection, is identical across versions.
	assert.Equal(t, v1.SigningDigest(), v2.SigningDigest())
	assert.Equal(t, v1.MessageID(), v2.MessageID())

	// The secp256k1 block verifies like VAA v1 signatures.
	assert.True(t, v2.VerifySignatures(addrs))
	require.NoError(t, v2.Verify(addrs))

	back, err := v2.ToV1()
	require.NoError(t, err)
	assert.Equal(t, VAAVersion1, back.Version)
	require.NoError(t, back.Verify(addrs))
	assert.Len(t, back.Signatures, 3)

	v1Bytes, err := back.Marshal()
	require.NoError(t, err)
	expected := getVaa()
	for i, k := range keys[:3] {
		expected.AddSignature(k, uint8(i)) // #nosec G115 -- test
	}
	expectedBytes, err := expected.Marshal()
	require.NoError(t, err)
	assert.Equal(t, expectedBytes, v1Bytes)
}

func TestVAAv2WithoutSecp256k1(t *testing.T) {
	_, addrs := testGuardianKeys(t, 4)
	v := testV2(t, nil, 0, 1, 2)
	v.SignatureBlocks = v.SignatureBlocks[1:] // drop the empty secp256k1 block

	assert.False(t, v.VerifySignatures(addrs))
	assert.ErrorContains(t, v.Verify(addrs), "VAA was not signed")
	_, err := v.ToV1()
	assert.Error(t, err)
}

func TestVAAv2WithSchemes(t *testing.T) {
	keys, _ := testGuardianKeys(t, 4)
	v := testV2(t, keys[:3], 0, 1, 2)

	only, err := v.WithSchemes([]SchemeID{SchemeMLDSA44, SchemeMLDSA44})
	require.NoError(t, err)
	assert.Equal(t, []SchemeID{SchemeMLDSA44}, only.SchemeIDs())

	both, err := v.WithSchemes([]SchemeID{SchemeMLDSA44, SchemeSecp256k1})
	require.NoError(t, err)
	assert.Equal(t, []SchemeID{SchemeSecp256k1, SchemeMLDSA44}, both.SchemeIDs())

	_, err = v.WithSchemes([]SchemeID{3})
	assert.Error(t, err)

	// A VAA v1 is its SchemeSecp256k1 block.
	v1, err := v.ToV1()
	require.NoError(t, err)
	fromV1, err := v1.WithSchemes([]SchemeID{SchemeSecp256k1})
	require.NoError(t, err)
	assert.Equal(t, v.SignatureBlock(SchemeSecp256k1), fromV1.SignatureBlock(SchemeSecp256k1))
}

func TestVAAv2MarshalRejectsInvalidBlocks(t *testing.T) {
	sig := func(i uint8, n int) *BlockSignature { return &BlockSignature{Index: i, Signature: make([]byte, n)} }
	tests := map[string][]*SignatureBlock{
		"scheme 0":             {{SchemeID: SchemeInvalid}},
		"descending schemes":   {{SchemeID: 3}, {SchemeID: 2}},
		"duplicate schemes":    {{SchemeID: 3}, {SchemeID: 3}},
		"descending indices":   {{SchemeID: 3, Signatures: []*BlockSignature{sig(2, 4), sig(1, 4)}}},
		"duplicate indices":    {{SchemeID: 3, Signatures: []*BlockSignature{sig(1, 4), sig(1, 4)}}},
		"mixed lengths":        {{SchemeID: 3, Signatures: []*BlockSignature{sig(1, 4), sig(2, 5)}}},
		"empty signature":      {{SchemeID: 3, Signatures: []*BlockSignature{sig(1, 0)}}},
		"secp256k1 64 bytes":   {{SchemeID: SchemeSecp256k1, Signatures: []*BlockSignature{sig(0, 64)}}},
		"nil block":            {nil},
		"nil signature":        {{SchemeID: 3, Signatures: []*BlockSignature{nil}}},
		"secp256k1 66 bytes":   {{SchemeID: SchemeSecp256k1, Signatures: []*BlockSignature{sig(0, 66)}}},
		"unknown, then scheme": {{SchemeID: 9}, {SchemeID: SchemeMLDSA44}},
	}
	for name, blocks := range tests {
		t.Run(name, func(t *testing.T) {
			v := getVaa()
			v2 := &VAA{Version: VAAVersion2, SignatureBlocks: blocks, Payload: v.Payload}
			_, err := v2.Marshal()
			assert.Error(t, err)
		})
	}

	v := getVaa()
	v.Version = VAAVersion2
	v.Signatures = []*Signature{{Index: 0}}
	_, err := v.Marshal()
	assert.Error(t, err, "a VAA v2 must not carry v1 signatures")

	v = getVaa()
	v.SignatureBlocks = []*SignatureBlock{{SchemeID: 3}}
	_, err = v.Marshal()
	assert.Error(t, err, "a VAA v1 must not carry signature blocks")
}

// rawV2 returns a VAA v2 with the given encoded signature blocks (including LenSignatureBlocks) and a valid body.
func rawV2(blocks string) []byte {
	v := getVaa()
	b, err := hex.DecodeString("02" + "00000001" + blocks)
	if err != nil {
		panic(err)
	}
	return append(b, v.serializeBody()...)
}

func TestVAAv2UnmarshalRejectsMalformedBlocks(t *testing.T) {
	secpSig := func(i string) string { return i + hex.EncodeToString(make([]byte, 65)) }
	tests := map[string]string{
		"scheme 0":                     "01" + "00" + "00000001" + "00",
		"descending schemes":           "02" + "03" + "00000001" + "00" + "02" + "00000001" + "00",
		"duplicate schemes":            "02" + "03" + "00000001" + "00" + "03" + "00000001" + "00",
		"zero length":                  "01" + "03" + "00000000",
		"no signatures, length 2":      "01" + "03" + "00000002" + "00" + "00",
		"length not a multiple":        "01" + "03" + "00000006" + "02" + "01aa" + "02bbcc",
		"empty signatures":             "01" + "03" + "00000003" + "02" + "01" + "02",
		"descending indices":           "01" + "03" + "00000005" + "02" + "02aa" + "01bb",
		"duplicate indices":            "01" + "03" + "00000005" + "02" + "01aa" + "01bb",
		"secp256k1 64-byte signature":  "01" + "01" + "00000042" + "01" + "00" + hex.EncodeToString(make([]byte, 64)),
		"secp256k1 66-byte signature":  "01" + "01" + "00000044" + "01" + "00" + hex.EncodeToString(make([]byte, 66)),
		"length past the end":          "01" + "03" + "7fffffff" + "01" + "00",
		"secp256k1 descending indices": "01" + "01" + "00000085" + "02" + secpSig("01") + secpSig("00"),
	}
	for name, blocks := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := Unmarshal(rawV2(blocks))
			assert.Error(t, err)
		})
	}

	// A body shorter than the minimum after the blocks.
	data := rawV2("01" + "03" + "00000001" + "00")
	_, err := Unmarshal(data[:len(data)-len(getVaa().Payload)-1])
	assert.ErrorContains(t, err, "too short")
}

func TestVAAv2UnmarshalAcceptsUnknownSchemes(t *testing.T) {
	// Blocks of unknown schemes are skipped by length and kept.
	v, err := Unmarshal(rawV2("02" + "03" + "00000005" + "02" + "01aa" + "02bb" + "ff" + "00000001" + "00"))
	require.NoError(t, err)
	require.Len(t, v.SignatureBlocks, 2)
	assert.Equal(t, []*BlockSignature{{Index: 1, Signature: []byte{0xaa}}, {Index: 2, Signature: []byte{0xbb}}}, v.SignatureBlocks[0].Signatures)
	assert.Empty(t, v.SignatureBlocks[1].Signatures)
	assert.Equal(t, getVaa().Payload, v.Payload)

	// No blocks at all is well-formed, though it never verifies.
	v, err = Unmarshal(rawV2("00"))
	require.NoError(t, err)
	assert.Empty(t, v.SignatureBlocks)
	assert.False(t, v.VerifySignatures([]common.Address{{1}}))
}

func TestUnmarshalRejectsUnknownVersion(t *testing.T) {
	data := rawV2("00")
	data[0] = 3
	_, err := Unmarshal(data)
	assert.ErrorContains(t, err, "unsupported VAA version")
}

func TestSchemeSigningDigest(t *testing.T) {
	assert.Len(t, VAADigestPrefix, 35)

	digest := common.HexToHash("0x7670139f27befc48987126ad13788ecec71841a78e9108a077dfabda9fd47eb9")
	assert.Equal(t, digest, SchemeSigningDigest(SchemeSecp256k1, digest))
	// From ethereum/mldsa/test/fixtures/wormhole_vectors.json, generated by node/hack/mldsa44_vectors.
	assert.Equal(t,
		common.HexToHash("0xcb3ea9b8e8e8001d87a7c93fd9774a8c7644d29f60f48df4ec4cf828862a088c"),
		SchemeSigningDigest(SchemeMLDSA44, digest),
	)
}

func TestSecp256k1Commitment(t *testing.T) {
	keys, addrs := testGuardianKeys(t, 1)
	c, err := Secp256k1Commitment(crypto.FromECDSAPub(&keys[0].PublicKey))
	require.NoError(t, err)
	assert.Equal(t, addrs[0], AddressFromSecp256k1Commitment(c))

	_, err = Secp256k1Commitment(crypto.CompressPubkey(&keys[0].PublicKey))
	assert.Error(t, err)
}

func TestSchemeIDString(t *testing.T) {
	assert.Equal(t, "secp256k1", SchemeSecp256k1.String())
	assert.Equal(t, "mldsa44", SchemeMLDSA44.String())
	assert.Equal(t, "scheme7", SchemeID(7).String())
	assert.Equal(t, MLDSA44SignatureSize, SchemeMLDSA44.SignatureSize())
	assert.Equal(t, 0, SchemeID(7).SignatureSize())
}

func FuzzUnmarshalV2(f *testing.F) {
	v := getVaa()
	for i := uint8(0); i < 2; i++ {
		k, err := crypto.GenerateKey()
		if err != nil {
			f.Fatal(err)
		}
		v.AddSignature(k, i)
	}
	seed, err := v.ToV2([]*SignatureBlock{v.SignatureBlock(SchemeSecp256k1), {SchemeID: 9, Signatures: []*BlockSignature{{Index: 3, Signature: []byte{1, 2}}}}}).Marshal()
	if err != nil {
		f.Fatal(err)
	}
	f.Add(seed)
	f.Add(rawV2("00"))

	f.Fuzz(func(t *testing.T, data []byte) {
		v, err := Unmarshal(data)
		if err != nil {
			return
		}
		// Anything that parses re-encodes to the same bytes.
		again, err := v.Marshal()
		require.NoError(t, err)
		require.Equal(t, data, again)
	})
}

func TestGuardianSetUpgradeV2RoundTrip(t *testing.T) {
	b := BodyGuardianSetUpgradeV2{
		NewIndex:     5,
		NumGuardians: 2,
		Schemes: []SchemeKeys{
			{SchemeID: SchemeSecp256k1, Commitments: [][32]byte{{1}, {2}}},
			{SchemeID: SchemeMLDSA44, Commitments: [][32]byte{{3}, {4}}},
		},
	}
	payload, err := b.Serialize()
	require.NoError(t, err)

	want := hex.EncodeToString(CoreModule) + "06" + "0000" + "00000005" + "02" + "02" +
		"01" + hex.EncodeToString(append(pad32(1), pad32(2)...)) +
		"02" + hex.EncodeToString(append(pad32(3), pad32(4)...))
	assert.Equal(t, want, hex.EncodeToString(payload))

	got, err := DeserializeGuardianSetUpgradeV2(payload)
	require.NoError(t, err)
	assert.Equal(t, &b, got)
	assert.Equal(t, [][32]byte{{3}, {4}}, got.Commitments(SchemeMLDSA44))
	assert.Nil(t, got.Commitments(3))

	_, err = DeserializeGuardianSetUpgradeV2(append(payload, 0))
	assert.Error(t, err, "trailing bytes")
	_, err = DeserializeGuardianSetUpgradeV2(payload[:len(payload)-1])
	assert.Error(t, err, "truncated")
}

// pad32 returns a 32-byte array whose first byte is b, as a slice.
func pad32(b byte) []byte {
	var a [32]byte
	a[0] = b
	return a[:]
}

func TestGuardianSetUpgradeV2Invalid(t *testing.T) {
	tests := map[string]BodyGuardianSetUpgradeV2{
		"no guardians":      {NewIndex: 1, Schemes: []SchemeKeys{{SchemeID: SchemeSecp256k1}}},
		"no schemes":        {NewIndex: 1, NumGuardians: 1},
		"descending":        {NewIndex: 1, NumGuardians: 1, Schemes: []SchemeKeys{{SchemeID: 2, Commitments: [][32]byte{{}}}, {SchemeID: 1, Commitments: [][32]byte{{}}}}},
		"scheme 0":          {NewIndex: 1, NumGuardians: 1, Schemes: []SchemeKeys{{SchemeID: 0, Commitments: [][32]byte{{}}}}},
		"wrong commitments": {NewIndex: 1, NumGuardians: 2, Schemes: []SchemeKeys{{SchemeID: 1, Commitments: [][32]byte{{}}}}},
	}
	for name, b := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := b.Serialize()
			assert.Error(t, err)
		})
	}

	// A GuardianSetUpgradeV2 applies to every chain.
	payload, err := BodyGuardianSetUpgradeV2{NewIndex: 1, NumGuardians: 1, Schemes: []SchemeKeys{{SchemeID: 1, Commitments: [][32]byte{{}}}}}.Serialize()
	require.NoError(t, err)
	binary.BigEndian.PutUint16(payload[33:35], uint16(ChainIDEthereum))
	_, err = DeserializeGuardianSetUpgradeV2(payload)
	assert.ErrorContains(t, err, "chain 0")
}

func TestSetVerificationPolicyRoundTrip(t *testing.T) {
	verifier := Address{31: 0xee}
	b := BodyCoreSetVerificationPolicy{
		ChainID:            ChainIDEthereum,
		PolicyIndex:        3,
		Accepted:           SchemeBitmap(SchemeSecp256k1, SchemeMLDSA44),
		Required:           SchemeBitmap(SchemeMLDSA44),
		GovernanceRequired: SchemeBitmap(SchemeSecp256k1),
		Verifiers:          []SchemeVerifier{{SchemeID: SchemeMLDSA44, Verifier: verifier}},
	}
	payload, err := b.Serialize()
	require.NoError(t, err)

	want := hex.EncodeToString(CoreModule) + "07" + "0002" + "0000000000000003" +
		hex.EncodeToString(append(make([]byte, 31), 0x06)) +
		hex.EncodeToString(append(make([]byte, 31), 0x04)) +
		hex.EncodeToString(append(make([]byte, 31), 0x02)) +
		"01" + "02" + hex.EncodeToString(verifier[:])
	assert.Equal(t, want, hex.EncodeToString(payload))

	got, err := DeserializeCoreSetVerificationPolicy(payload)
	require.NoError(t, err)
	assert.Equal(t, &b, got)
}

func TestSetVerificationPolicyInvalid(t *testing.T) {
	secp := SchemeBitmap(SchemeSecp256k1)
	tests := map[string]BodyCoreSetVerificationPolicy{
		"chain 0":                      {Accepted: secp},
		"empty accepted":               {ChainID: ChainIDEthereum},
		"scheme 0 accepted":            {ChainID: ChainIDEthereum, Accepted: SchemeBitmap(SchemeInvalid, SchemeSecp256k1)},
		"scheme 0 required":            {ChainID: ChainIDEthereum, Accepted: secp, Required: SchemeBitmap(SchemeInvalid)},
		"required not accepted":        {ChainID: ChainIDEthereum, Accepted: secp, Required: SchemeBitmap(SchemeMLDSA44)},
		"scheme 0 governance-required": {ChainID: ChainIDEthereum, Accepted: secp, GovernanceRequired: SchemeBitmap(SchemeInvalid)},
		"governance-required not accepted": {
			ChainID: ChainIDEthereum, Accepted: secp, GovernanceRequired: SchemeBitmap(SchemeMLDSA44),
		},
		"verifiers descending": {ChainID: ChainIDEthereum, Accepted: SchemeBitmap(1, 2, 3), Verifiers: []SchemeVerifier{
			{SchemeID: 3}, {SchemeID: 2},
		}},
	}
	for name, b := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := b.Serialize()
			assert.Error(t, err)
		})
	}
}

func TestSchemeBitmap(t *testing.T) {
	b := SchemeBitmap(SchemeSecp256k1, SchemeMLDSA44, 8, 255)
	assert.Equal(t, byte(0x80), b[0])
	assert.Equal(t, byte(0x01), b[30])
	assert.Equal(t, byte(0x06), b[31])
	assert.Equal(t, []SchemeID{SchemeSecp256k1, SchemeMLDSA44, 8, 255}, SchemesFromBitmap(b))
	assert.Nil(t, SchemesFromBitmap([32]byte{}))
}

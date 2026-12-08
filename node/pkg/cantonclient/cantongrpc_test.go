package cantonclient

import (
	"context"
	"math"
	"net"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
	"go.uber.org/zap"
	"google.golang.org/grpc"

	apiv2 "github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2"
)

// Value builders for WormholeMessage records.
func partyValue(partyText string) *apiv2.Value {
	return &apiv2.Value{Sum: &apiv2.Value_Party{Party: partyText}}
}
func int64Value(number int64) *apiv2.Value {
	return &apiv2.Value{Sum: &apiv2.Value_Int64{Int64: number}}
}
func textValue(text string) *apiv2.Value {
	return &apiv2.Value{Sum: &apiv2.Value_Text{Text: text}}
}

// variantValue builds a single-constructor variant as the verbose Ledger API returns it.
func variantValue(variantID *apiv2.Identifier, constructor string, value *apiv2.Value) *apiv2.Value {
	return &apiv2.Value{Sum: &apiv2.Value_Variant{Variant: &apiv2.Variant{VariantId: variantID, Constructor: constructor, Value: value}}}
}

func messagePayloadVariantID(packageID string) *apiv2.Identifier {
	return &apiv2.Identifier{PackageId: packageID, ModuleName: messagePayloadModule, EntityName: messagePayloadEntity}
}

// messagePayloadValue builds a MessagePayload of the pinned package.
func messagePayloadValue(payloadHex string) *apiv2.Value {
	return variantValue(messagePayloadVariantID(pinnedPackageID), messagePayloadConstructor, textValue(payloadHex))
}

// wormholeRecord builds a WormholeMessage record Value from field overrides,
// starting from a valid baseline.
func wormholeRecord(overrides map[string]*apiv2.Value) *apiv2.Value {
	fields := map[string]*apiv2.Value{
		"registrar":        partyValue("Operator::1220abcd"),
		"owner":            partyValue("Alice::1220ef01"),
		"emitterId":        int64Value(3),
		"sequence":         int64Value(5),
		"nonce":            int64Value(42),
		"consistencyLevel": int64Value(0),
		"payload":          messagePayloadValue("deadbeef"),
	}
	for k, v := range overrides {
		if v == nil {
			delete(fields, k)
		} else {
			fields[k] = v
		}
	}
	rec := &apiv2.Record{}
	for label, v := range fields {
		rec.Fields = append(rec.Fields, &apiv2.RecordField{Label: label, Value: v})
	}
	return &apiv2.Value{Sum: &apiv2.Value_Record{Record: rec}}
}

func TestDecodeWormholeMessageHappyPath(t *testing.T) {
	message, err := decodeWormholeMessage(tupleResult(wormholeRecord(nil)), pinnedPackageID)
	require.NoError(t, err)
	assert.Equal(t, "Operator::1220abcd", message.Registrar)
	assert.Equal(t, "Alice::1220ef01", message.Owner)
	assert.Equal(t, uint64(3), message.EmitterID)
	assert.Equal(t, uint64(5), message.Sequence)
	assert.Equal(t, uint32(42), message.Nonce)
	assert.Equal(t, uint8(0), message.ConsistencyLevel)
	assert.Equal(t, []byte{0xde, 0xad, 0xbe, 0xef}, message.Payload)
}

func TestDecodeWormholeMessageErrors(t *testing.T) {
	cases := map[string]map[string]*apiv2.Value{
		"missing registrar":   {"registrar": nil},
		"missing owner":       {"owner": nil},
		"registrar not party": {"registrar": textValue("Operator::1220abcd")},
		"owner not party":     {"owner": int64Value(1)},
		"negative emitterId":  {"emitterId": int64Value(-1)},
		"negative sequence":   {"sequence": int64Value(-1)},
		"nonce too large":     {"nonce": int64Value(1 << 33)},
	}
	for name, overrides := range cases {
		t.Run(name, func(t *testing.T) {
			_, err := decodeWormholeMessage(tupleResult(wormholeRecord(overrides)), pinnedPackageID)
			assert.Error(t, err)
		})
	}
}

// lookalikePackageIDHex is a package other than the executing one that declares a look-alike MessagePayload.
const lookalikePackageIDHex = "2222222222222222222222222222222222222222222222222222222222222222"

// The payload decoder checks the variant identity and applies the MessagePayload rule of Wormhole.Core.Bytes.
func TestDecodeWormholeMessagePayloadShape(t *testing.T) {
	cases := []struct {
		name        string
		payload     *apiv2.Value
		wantPayload []byte
		wantErr     string
	}{
		{name: "valid", payload: messagePayloadValue("deadbeef"), wantPayload: []byte{0xde, 0xad, 0xbe, 0xef}},
		{name: "empty", payload: messagePayloadValue(""), wantPayload: []byte{}},
		{name: "plain text of the 0.9.0 shape", payload: textValue("deadbeef"), wantErr: "is not a variant"},
		{name: "wrong constructor", payload: variantValue(messagePayloadVariantID(pinnedPackageID), "HexBytes", textValue("deadbeef")), wantErr: "has constructor"},
		{name: "variant holding an int", payload: variantValue(messagePayloadVariantID(pinnedPackageID), messagePayloadConstructor, int64Value(1)), wantErr: "does not hold text"},
		{name: "no variant id", payload: variantValue(nil, messagePayloadConstructor, textValue("deadbeef")), wantErr: "has no variant id"},
		{name: "lookalike package variant id", payload: variantValue(messagePayloadVariantID(lookalikePackageIDHex), messagePayloadConstructor, textValue("deadbeef")), wantErr: "expected the executing package"},
		{name: "lookalike module", payload: variantValue(&apiv2.Identifier{PackageId: pinnedPackageID, ModuleName: "Lookalike.Bytes", EntityName: messagePayloadEntity}, messagePayloadConstructor, textValue("deadbeef")), wantErr: "expected Wormhole.Core.Bytes:MessagePayload"},
		{name: "other entity", payload: variantValue(&apiv2.Identifier{PackageId: pinnedPackageID, ModuleName: messagePayloadModule, EntityName: "HexBytes"}, messagePayloadConstructor, textValue("deadbeef")), wantErr: "expected Wormhole.Core.Bytes:MessagePayload"},
		{name: "uppercase", payload: messagePayloadValue("DEADBEEF"), wantErr: "not lowercase hex"},
		{name: "0x prefix", payload: messagePayloadValue("0xdeadbeef"), wantErr: "not lowercase hex"},
		{name: "odd length", payload: messagePayloadValue("deadbee"), wantErr: "odd hex length"},
		{name: "non-hex", payload: messagePayloadValue("zz"), wantErr: "not lowercase hex"},
		{name: "missing", payload: nil, wantErr: "missing field"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			message, err := decodeWormholeMessage(tupleResult(wormholeRecord(map[string]*apiv2.Value{"payload": tc.payload})), pinnedPackageID)
			if tc.wantErr != "" {
				require.ErrorContains(t, err, tc.wantErr)
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.wantPayload, message.Payload)
		})
	}
}

func TestDecodeWormholeMessageBounds(t *testing.T) {
	cases := []struct {
		name          string
		emitterID     int64
		wantEmitterID uint64
		wantErr       bool
	}{
		{name: "emitterId 0", emitterID: 0, wantEmitterID: 0},
		{name: "emitterId MaxEmitterID", emitterID: MaxEmitterID, wantEmitterID: MaxEmitterID},
		{name: "emitterId MaxEmitterID + 1", emitterID: MaxEmitterID + 1, wantErr: true},
		{name: "emitterId int64 max", emitterID: math.MaxInt64, wantErr: true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			message, err := decodeWormholeMessage(tupleResult(
				wormholeRecord(map[string]*apiv2.Value{"emitterId": int64Value(tc.emitterID)})), pinnedPackageID)
			if tc.wantErr {
				require.ErrorContains(t, err, "emitterId exceeds MaxEmitterID")
				return
			}
			require.NoError(t, err)
			assert.Equal(t, tc.wantEmitterID, message.EmitterID)
		})
	}
}

func TestDecodeWormholeMessageNotARecord(t *testing.T) {
	_, err := decodeWormholeMessage(partyValue("Operator::1220abcd"), pinnedPackageID)
	assert.Error(t, err)
}

func contractIDValue(contractIDText string) *apiv2.Value {
	return &apiv2.Value{Sum: &apiv2.Value_ContractId{ContractId: contractIDText}}
}

const tupleResultEmitterContractID = "00deadbeef"

// tupleResult builds the (ContractId Emitter, WormholeMessage) tuple: positional labels _1 and _2.
func tupleResult(message *apiv2.Value) *apiv2.Value {
	rec := &apiv2.Record{
		Fields: []*apiv2.RecordField{
			{Label: "_1", Value: contractIDValue(tupleResultEmitterContractID)},
			{Label: "_2", Value: message},
		},
	}
	return &apiv2.Value{Sum: &apiv2.Value_Record{Record: rec}}
}

// A bare WormholeMessage without the `_2` element must error, not decode to zero values.
func TestDecodeWormholeMessageRequiresTupleSecondElement(t *testing.T) {
	_, err := decodeWormholeMessage(wormholeRecord(nil), pinnedPackageID)
	assert.Error(t, err)
}

func TestDecodeWormholeMessageNeitherShape(t *testing.T) {
	rec := &apiv2.Record{
		Fields: []*apiv2.RecordField{
			{Label: "somethingElse", Value: textValue("nope")},
		},
	}
	_, err := decodeWormholeMessage(&apiv2.Value{Sum: &apiv2.Value_Record{Record: rec}}, pinnedPackageID)
	assert.Error(t, err)
}

// A non-transport dial option must not drop TLS: a plaintext listener fails the TLS handshake.
func TestNonTransportOptionsDoNotDisableTLS(t *testing.T) {
	lis, err := (&net.ListenConfig{}).Listen(context.Background(), "tcp", "127.0.0.1:0")
	require.NoError(t, err)
	defer lis.Close()       //nolint:errcheck
	srv := grpc.NewServer() // plaintext
	go func() { _ = srv.Serve(lis) }()
	defer srv.Stop()

	// Nil transport credentials select TLS.
	client, err := NewCantonGrpcClient(lis.Addr().String(), anyPartyReadScope, zap.NewNop(), nil,
		grpc.WithUserAgent("regression-test"))
	require.NoError(t, err)
	defer client.Close() //nolint:errcheck

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	_, err = client.GetLedgerEnd(ctx)
	require.Error(t, err, "TLS client must not succeed against a plaintext server")
	assert.NotContains(t, err.Error(), "no transport security set")
}

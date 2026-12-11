package evm

// Guardian Set keys for post-quantum signature schemes (whitepaper 0018): key commitments from Core's getters, and
// full ML-DSA-44 public keys from the MLDSA44KeyRegistry, each checked against its commitment.

import (
	"context"
	"fmt"
	"math/big"
	"strings"

	ethAbi "github.com/ethereum/go-ethereum/accounts/abi"
	eth_common "github.com/ethereum/go-ethereum/common"
	"github.com/ethereum/go-ethereum/common/hexutil"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/watchers/evm/connectors"
)

const schemesABIJSON = `[
	{"type":"function","name":"getGuardianSetSchemes","stateMutability":"view",
	 "inputs":[{"name":"index","type":"uint32"}],"outputs":[{"name":"schemes","type":"uint256"}]},
	{"type":"function","name":"getGuardianSetCommitments","stateMutability":"view",
	 "inputs":[{"name":"index","type":"uint32"},{"name":"schemeId","type":"uint8"}],"outputs":[{"name":"","type":"bytes32[]"}]},
	{"type":"function","name":"publicKey","stateMutability":"view",
	 "inputs":[{"name":"commitment","type":"bytes32"}],"outputs":[{"name":"pk","type":"bytes"}]}
]`

var schemesABI = func() ethAbi.ABI {
	parsed, err := ethAbi.JSON(strings.NewReader(schemesABIJSON))
	if err != nil {
		panic(err)
	}
	return parsed
}()

// ethCall calls a view function and unpacks its single return value into out.
func ethCall(ctx context.Context, ethConn connectors.Connector, to eth_common.Address, method string, out interface{}, args ...interface{}) error {
	data, err := schemesABI.Pack(method, args...)
	if err != nil {
		return err
	}
	var result hexutil.Bytes
	callArgs := map[string]interface{}{"to": to, "data": hexutil.Bytes(data)}
	if err = ethConn.RawCallContext(ctx, &result, "eth_call", callArgs, "latest"); err != nil {
		return err
	}
	values, err := schemesABI.Unpack(method, result)
	if err != nil {
		return fmt.Errorf("failed to unpack %s: %w", method, err)
	}
	if len(values) != 1 {
		return fmt.Errorf("unexpected %s result", method)
	}
	switch o := out.(type) {
	case **big.Int:
		v, ok := values[0].(*big.Int)
		if !ok {
			return fmt.Errorf("unexpected %s result type", method)
		}
		*o = v
	case *[][32]byte:
		v, ok := values[0].([][32]byte)
		if !ok {
			return fmt.Errorf("unexpected %s result type", method)
		}
		*o = v
	case *[]byte:
		v, ok := values[0].([]byte)
		if !ok {
			return fmt.Errorf("unexpected %s result type", method)
		}
		*o = v
	default:
		return fmt.Errorf("unsupported output type for %s", method)
	}
	return nil
}

// isRevert reports whether an eth_call failed because the call reverted, as it does on a Core contract that predates
// the post-quantum getters.
func isRevert(err error) bool {
	return err != nil && strings.Contains(strings.ToLower(err.Error()), "revert")
}

// fetchGuardianSetSchemes returns the keys of each scheme of the Guardian Set with the given index and addresses. It
// returns an empty map for a set from the original Guardian Set upgrade, or if Core predates GuardianSetUpgradeV2.
// ML-DSA-44 public keys are fetched from the registry, if it is set, and are only included once every Guardian's key
// has been published.
func fetchGuardianSetSchemes(
	ctx context.Context,
	ethConn connectors.Connector,
	core eth_common.Address,
	mldsa44Registry *eth_common.Address,
	index uint32,
	addrs []eth_common.Address,
) (map[vaa.SchemeID]*common.SchemeKeys, error) {
	schemes := map[vaa.SchemeID]*common.SchemeKeys{}

	var bitmap *big.Int
	if err := ethCall(ctx, ethConn, core, "getGuardianSetSchemes", &bitmap, index); err != nil {
		if isRevert(err) {
			return schemes, nil
		}
		return nil, fmt.Errorf("failed to fetch guardian set schemes: %w", err)
	}

	for id := 1; id < bitmap.BitLen(); id++ {
		if bitmap.Bit(id) == 0 {
			continue
		}
		scheme := vaa.SchemeID(id) // #nosec G115 -- a uint256 bitmap has at most 256 bits
		var commitments [][32]byte
		if err := ethCall(ctx, ethConn, core, "getGuardianSetCommitments", &commitments, index, uint8(scheme)); err != nil {
			return nil, fmt.Errorf("failed to fetch %s commitments: %w", scheme, err)
		}
		if len(commitments) == 0 && scheme == vaa.SchemeSecp256k1 {
			// A set from the original Guardian Set upgrade only stores addresses.
			continue
		}
		if len(commitments) != len(addrs) {
			return nil, fmt.Errorf("guardian set %d has %d %s commitments for %d guardians", index, len(commitments), scheme, len(addrs))
		}

		var publicKeys [][]byte
		switch scheme {
		case vaa.SchemeSecp256k1:
			for i, c := range commitments {
				if vaa.AddressFromSecp256k1Commitment(c) != addrs[i] {
					return nil, fmt.Errorf("guardian set %d: secp256k1 commitment %d does not match address %s", index, i, addrs[i].Hex())
				}
			}
		case vaa.SchemeMLDSA44:
			if mldsa44Registry != nil {
				pks, err := fetchMLDSA44PublicKeys(ctx, ethConn, *mldsa44Registry, commitments)
				if err != nil {
					return nil, err
				}
				publicKeys = pks
			}
		case vaa.SchemeInvalid:
		default:
		}

		keys, err := common.NewSchemeKeys(scheme, commitments, publicKeys)
		if err != nil {
			return nil, fmt.Errorf("guardian set %d: invalid %s keys: %w", index, scheme, err)
		}
		schemes[scheme] = keys
	}
	return schemes, nil
}

// fetchMLDSA44PublicKeys returns the published public key of every commitment, or nil if any is not published yet.
func fetchMLDSA44PublicKeys(ctx context.Context, ethConn connectors.Connector, registry eth_common.Address, commitments [][32]byte) ([][]byte, error) {
	pks := make([][]byte, len(commitments))
	for i, c := range commitments {
		var pk []byte
		if err := ethCall(ctx, ethConn, registry, "publicKey", &pk, c); err != nil {
			return nil, fmt.Errorf("failed to fetch ML-DSA-44 public key %d: %w", i, err)
		}
		if len(pk) == 0 {
			return nil, nil
		}
		pks[i] = pk
	}
	return pks, nil
}

// schemesCompleteFor reports whether the full public key of every Guardian is known for every scheme that needs one.
func schemesCompleteFor(schemes map[vaa.SchemeID]*common.SchemeKeys) bool {
	for scheme, keys := range schemes {
		if scheme != vaa.SchemeSecp256k1 && !keys.Complete() {
			return false
		}
	}
	return true
}

// schemesState summarizes which schemes a guardian set has and which of them have complete keys, so that the watcher
// sends a set again only when that changes.
func schemesState(gs *common.GuardianSet) string {
	var b strings.Builder
	for id := 1; id <= 255; id++ {
		keys := gs.Schemes[vaa.SchemeID(id)] // #nosec G115 -- id <= 255
		if keys == nil {
			continue
		}
		fmt.Fprintf(&b, "%d:%t,", id, keys.Complete())
	}
	return b.String()
}

package publicrpc

// Routes for post-quantum signature schemes (whitepaper 0018).

import (
	"context"
	"encoding/hex"
	"errors"
	"fmt"
	"math"
	"strconv"
	"strings"

	"github.com/ethereum/go-ethereum/common/hexutil"
	"go.uber.org/zap"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/status"

	"github.com/certusone/wormhole/node/pkg/common"
	guardianDB "github.com/certusone/wormhole/node/pkg/db"
	publicrpcv1 "github.com/certusone/wormhole/node/pkg/proto/publicrpc/v1"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
)

// parseSchemes parses an optional comma-separated list of decimal SchemeIDs (1-255). It returns the schemes in
// ascending order without duplicates, or nil if the list is empty.
func parseSchemes(s string) ([]vaa.SchemeID, error) {
	if s == "" {
		return nil, nil
	}
	seen := map[vaa.SchemeID]bool{}
	for _, part := range strings.Split(s, ",") {
		n, err := strconv.ParseUint(part, 10, 8)
		if err != nil || n == 0 {
			return nil, status.Error(codes.InvalidArgument, fmt.Sprintf("invalid scheme %q: schemes must be a comma-separated list of integers in 1-255", part))
		}
		seen[vaa.SchemeID(n)] = true
	}
	schemes := make([]vaa.SchemeID, 0, len(seen))
	for id := 1; id <= math.MaxUint8; id++ {
		if seen[vaa.SchemeID(id)] { // #nosec G115 -- id <= 255
			schemes = append(schemes, vaa.SchemeID(id)) // #nosec G115 -- id <= 255
		}
	}
	return schemes, nil
}

// parseMessageID checks a message ID and returns its VAA ID.
func parseMessageID(id *publicrpcv1.MessageID) (*guardianDB.VAAID, error) {
	if id == nil {
		return nil, status.Error(codes.InvalidArgument, "no message ID specified")
	}
	if id.GetEmitterChain() > math.MaxUint16 {
		return nil, status.Error(codes.InvalidArgument, "emitter chain id must be no greater than 16 bits")
	}
	chainID := vaa.ChainID(id.GetEmitterChain()) // #nosec G115 -- This conversion is checked above

	// This interface is not supported for PythNet messages because those VAAs are not stored in the database.
	if chainID == vaa.ChainIDPythNet {
		return nil, status.Error(codes.InvalidArgument, "not supported for PythNet")
	}

	address, err := hex.DecodeString(id.EmitterAddress)
	if err != nil {
		return nil, status.Error(codes.InvalidArgument, fmt.Sprintf("failed to decode address: %v", err))
	}
	addr := vaa.Address{}
	if len(address) != len(addr) {
		return nil, status.Error(codes.InvalidArgument, "address must be 32 bytes")
	}
	copy(addr[:], address)
	return &guardianDB.VAAID{EmitterChain: chainID, EmitterAddress: addr, Sequence: id.Sequence}, nil
}

// GetSignedVAAV2 returns the VAA v2 of a message with the signature blocks of the requested schemes, or of every
// scheme that has reached quorum. A message without a stored VAA v2 is returned as its VAA v1's secp256k1 block.
func (s *PublicrpcServer) GetSignedVAAV2(_ context.Context, req *publicrpcv1.GetSignedVAAV2Request) (*publicrpcv1.GetSignedVAAV2Response, error) {
	id, err := parseMessageID(req.MessageId)
	if err != nil {
		return nil, err
	}
	schemes, err := parseSchemes(req.Schemes)
	if err != nil {
		return nil, err
	}

	v, err := s.loadVAAv2(*id)
	if err != nil {
		if errors.Is(err, guardianDB.ErrVAANotFound) {
			return nil, status.Error(codes.NotFound, err.Error())
		}
		s.logger.Error("failed to fetch VAA v2", zap.Error(err), zap.Any("request", req))
		return nil, status.Error(codes.Internal, "internal server error")
	}

	if schemes != nil {
		v, err = v.WithSchemes(schemes)
		if err != nil {
			return nil, status.Error(codes.NotFound, err.Error())
		}
	}

	b, err := v.Marshal()
	if err != nil {
		s.logger.Error("failed to marshal VAA v2", zap.Error(err), zap.Any("request", req))
		return nil, status.Error(codes.Internal, "internal server error")
	}
	return &publicrpcv1.GetSignedVAAV2Response{VaaBytes: b}, nil
}

// loadVAAv2 returns the stored VAA v2 of a message, or its VAA v1 as a VAA v2 with only a secp256k1 block.
func (s *PublicrpcServer) loadVAAv2(id guardianDB.VAAID) (*vaa.VAA, error) {
	b, err := s.db.GetSignedVAAv2Bytes(id)
	if err == nil {
		return vaa.Unmarshal(b)
	}
	if !errors.Is(err, guardianDB.ErrVAANotFound) {
		return nil, err
	}
	b, err = s.db.GetSignedVAABytes(id)
	if err != nil {
		return nil, err
	}
	v1, err := vaa.Unmarshal(b)
	if err != nil {
		return nil, err
	}
	return v1.WithSchemes([]vaa.SchemeID{vaa.SchemeSecp256k1})
}

// GetGuardianSet returns a guardian set known to the node by its index.
func (s *PublicrpcServer) GetGuardianSet(_ context.Context, req *publicrpcv1.GetGuardianSetRequest) (*publicrpcv1.GetGuardianSetResponse, error) {
	schemes, err := parseSchemes(req.Schemes)
	if err != nil {
		return nil, err
	}
	gs := s.gst.GetByIndex(req.Index)
	if gs == nil {
		return nil, status.Error(codes.NotFound, fmt.Sprintf("guardian set %d is not known", req.Index))
	}
	set, err := guardianSetResponse(gs, schemes)
	if err != nil {
		return nil, err
	}
	return &publicrpcv1.GetGuardianSetResponse{GuardianSet: set}, nil
}

// guardianSetResponse returns a guardian set with its schemes, limited to the given schemes if any.
func guardianSetResponse(gs *common.GuardianSet, schemes []vaa.SchemeID) (*publicrpcv1.GuardianSet, error) {
	set := &publicrpcv1.GuardianSet{
		Index:     gs.Index,
		Addresses: make([]string, len(gs.Keys)),
		Schemes:   []*publicrpcv1.GuardianSetScheme{},
	}
	for i, k := range gs.Keys {
		set.Addresses[i] = k.Hex()
	}

	if schemes == nil {
		for id := 1; id <= math.MaxUint8; id++ {
			if gs.SchemeKeys(vaa.SchemeID(id)) != nil { // #nosec G115 -- id <= 255
				schemes = append(schemes, vaa.SchemeID(id)) // #nosec G115 -- id <= 255
			}
		}
	}
	for _, scheme := range schemes {
		keys := gs.SchemeKeys(scheme)
		if keys == nil {
			return nil, status.Error(codes.NotFound, fmt.Sprintf("guardian set %d has no %s keys", gs.Index, scheme))
		}
		entry := &publicrpcv1.GuardianSetScheme{
			SchemeId:    uint32(scheme),
			Commitments: make([]string, len(keys.Commitments)),
			PublicKeys:  make([]string, len(keys.Commitments)),
		}
		for i, c := range keys.Commitments {
			entry.Commitments[i] = hexutil.Encode(c[:])
			if keys.PublicKeys != nil {
				entry.PublicKeys[i] = hexutil.Encode(keys.PublicKeys[i])
			}
		}
		set.Schemes = append(set.Schemes, entry)
	}
	return set, nil
}

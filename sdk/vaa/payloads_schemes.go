package vaa

import (
	"bytes"
	"encoding/binary"
	"errors"
	"fmt"
	"io"
	"math"
)

type (
	// BodyGuardianSetUpgradeV2 is the GuardianSetUpgradeV2 governance message (Core action 6, whitepaper 0018). It
	// upgrades the Guardian Set on every chain, with a key commitment per Guardian for each scheme.
	BodyGuardianSetUpgradeV2 struct {
		NewIndex     uint32
		NumGuardians uint8
		// Schemes in strictly ascending SchemeID order, each with exactly NumGuardians commitments.
		Schemes []SchemeKeys
	}

	// SchemeKeys commits to one key per Guardian for a single scheme.
	SchemeKeys struct {
		SchemeID SchemeID
		// Commitments in Guardian index order (see SchemeID for each scheme's commitment).
		Commitments [][32]byte
	}

	// BodyCoreSetVerificationPolicy is the SetVerificationPolicy governance message (Core action 7, whitepaper
	// 0018). It sets one chain's complete verification policy.
	BodyCoreSetVerificationPolicy struct {
		ChainID     ChainID
		PolicyIndex uint64
		// Accepted, Required and GovernanceRequired are bitmaps in which bit n corresponds to SchemeID n.
		Accepted [32]byte
		Required [32]byte
		// GovernanceRequired are the schemes in which governance VAAs must also reach quorum.
		GovernanceRequired [32]byte
		// Verifiers in strictly ascending SchemeID order.
		Verifiers []SchemeVerifier
	}

	// SchemeVerifier names the program that verifies one scheme on the target chain.
	SchemeVerifier struct {
		SchemeID SchemeID
		Verifier Address
	}
)

// SchemeBitmap returns the bitmap of the given schemes, in which bit n corresponds to SchemeID n, as a big-endian
// uint256.
func SchemeBitmap(schemes ...SchemeID) [32]byte {
	var bitmap [32]byte
	for _, s := range schemes {
		bitmap[31-int(s)/8] |= 1 << (uint(s) % 8)
	}
	return bitmap
}

// SchemesFromBitmap returns the schemes set in a bitmap, in ascending order.
func SchemesFromBitmap(bitmap [32]byte) []SchemeID {
	var schemes []SchemeID
	for s := 0; s <= math.MaxUint8; s++ {
		if bitmap[31-s/8]&(1<<(uint(s)%8)) != 0 {
			schemes = append(schemes, SchemeID(s)) // #nosec G115 -- s <= 255
		}
	}
	return schemes
}

// Commitments returns the commitments of the given scheme, or nil if the upgrade has none.
func (b BodyGuardianSetUpgradeV2) Commitments(scheme SchemeID) [][32]byte {
	for _, s := range b.Schemes {
		if s.SchemeID == scheme {
			return s.Commitments
		}
	}
	return nil
}

func (b BodyGuardianSetUpgradeV2) validate() error {
	if b.NumGuardians == 0 {
		return errors.New("guardian set must not be empty")
	}
	if len(b.Schemes) == 0 {
		return errors.New("guardian set must have keys for at least one scheme")
	}
	if len(b.Schemes) > math.MaxUint8 {
		return fmt.Errorf("too many schemes: %d", len(b.Schemes))
	}
	last := SchemeInvalid
	for _, s := range b.Schemes {
		if s.SchemeID <= last {
			return errors.New("schemes must be in strictly ascending order")
		}
		last = s.SchemeID
		if len(s.Commitments) != int(b.NumGuardians) {
			return fmt.Errorf("%s has %d commitments for %d guardians", s.SchemeID, len(s.Commitments), b.NumGuardians)
		}
	}
	return nil
}

// Serialize returns the governance payload of the GuardianSetUpgradeV2.
func (b BodyGuardianSetUpgradeV2) Serialize() ([]byte, error) {
	if err := b.validate(); err != nil {
		return nil, err
	}
	payload := new(bytes.Buffer)
	MustWrite(payload, binary.BigEndian, b.NewIndex)
	MustWrite(payload, binary.BigEndian, b.NumGuardians)
	MustWrite(payload, binary.BigEndian, uint8(len(b.Schemes))) // #nosec G115 -- checked by validate
	for _, s := range b.Schemes {
		MustWrite(payload, binary.BigEndian, uint8(s.SchemeID))
		for _, c := range s.Commitments {
			payload.Write(c[:])
		}
	}
	// Chain 0: the upgrade applies to every chain.
	return serializeBridgeGovernanceVaa(CoreModuleStr, ActionGuardianSetUpgradeV2, ChainIDUnset, payload.Bytes())
}

// DeserializeGuardianSetUpgradeV2 parses the governance payload of a GuardianSetUpgradeV2.
func DeserializeGuardianSetUpgradeV2(data []byte) (*BodyGuardianSetUpgradeV2, error) {
	reader, err := readCoreGovernanceHeader(data, ActionGuardianSetUpgradeV2)
	if err != nil {
		return nil, err
	}
	var chain ChainID
	if err := binary.Read(reader, binary.BigEndian, &chain); err != nil {
		return nil, errors.New("failed to read chain")
	}
	if chain != ChainIDUnset {
		return nil, fmt.Errorf("guardian set upgrade must target chain 0, got %d", chain)
	}

	b := &BodyGuardianSetUpgradeV2{}
	var numSchemes uint8
	if err := binary.Read(reader, binary.BigEndian, &b.NewIndex); err != nil {
		return nil, errors.New("failed to read new guardian set index")
	}
	if err := binary.Read(reader, binary.BigEndian, &b.NumGuardians); err != nil {
		return nil, errors.New("failed to read guardian count")
	}
	if err := binary.Read(reader, binary.BigEndian, &numSchemes); err != nil {
		return nil, errors.New("failed to read scheme count")
	}
	for i := 0; i < int(numSchemes); i++ {
		var scheme uint8
		if err := binary.Read(reader, binary.BigEndian, &scheme); err != nil {
			return nil, fmt.Errorf("failed to read scheme [%d]", i)
		}
		keys := SchemeKeys{SchemeID: SchemeID(scheme), Commitments: make([][32]byte, b.NumGuardians)}
		for j := range keys.Commitments {
			if _, err := io.ReadFull(reader, keys.Commitments[j][:]); err != nil {
				return nil, fmt.Errorf("failed to read commitment [%d] of scheme %d", j, scheme)
			}
		}
		b.Schemes = append(b.Schemes, keys)
	}
	if reader.Len() != 0 {
		return nil, fmt.Errorf("%d trailing bytes", reader.Len())
	}
	if err := b.validate(); err != nil {
		return nil, err
	}
	return b, nil
}

func (b BodyCoreSetVerificationPolicy) validate() error {
	if b.ChainID == ChainIDUnset {
		return errors.New("verification policy must target a chain")
	}
	if b.Accepted[31]&1 != 0 || b.Required[31]&1 != 0 || b.GovernanceRequired[31]&1 != 0 {
		return errors.New("scheme 0 is invalid")
	}
	if b.Accepted == ([32]byte{}) {
		return errors.New("accepted schemes must not be empty")
	}
	for i := range b.Required {
		if b.Required[i]&^b.Accepted[i] != 0 {
			return errors.New("required schemes must be accepted")
		}
		if b.GovernanceRequired[i]&^b.Accepted[i] != 0 {
			return errors.New("governance-required schemes must be accepted")
		}
	}
	if len(b.Verifiers) > math.MaxUint8 {
		return fmt.Errorf("too many verifiers: %d", len(b.Verifiers))
	}
	last := SchemeInvalid
	for _, v := range b.Verifiers {
		if v.SchemeID <= last {
			return errors.New("verifiers must be in strictly ascending scheme order")
		}
		last = v.SchemeID
	}
	return nil
}

// Serialize returns the governance payload of the SetVerificationPolicy. Whether each verifier is for an accepted
// scheme that the target chain does not verify natively is checked by the target chain.
func (b BodyCoreSetVerificationPolicy) Serialize() ([]byte, error) {
	if err := b.validate(); err != nil {
		return nil, err
	}
	payload := new(bytes.Buffer)
	MustWrite(payload, binary.BigEndian, b.PolicyIndex)
	payload.Write(b.Accepted[:])
	payload.Write(b.Required[:])
	payload.Write(b.GovernanceRequired[:])
	MustWrite(payload, binary.BigEndian, uint8(len(b.Verifiers))) // #nosec G115 -- checked by validate
	for _, v := range b.Verifiers {
		MustWrite(payload, binary.BigEndian, uint8(v.SchemeID))
		payload.Write(v.Verifier[:])
	}
	return serializeBridgeGovernanceVaa(CoreModuleStr, ActionCoreSetVerificationPolicy, b.ChainID, payload.Bytes())
}

// DeserializeCoreSetVerificationPolicy parses the governance payload of a SetVerificationPolicy.
func DeserializeCoreSetVerificationPolicy(data []byte) (*BodyCoreSetVerificationPolicy, error) {
	reader, err := readCoreGovernanceHeader(data, ActionCoreSetVerificationPolicy)
	if err != nil {
		return nil, err
	}
	b := &BodyCoreSetVerificationPolicy{}
	if err := binary.Read(reader, binary.BigEndian, &b.ChainID); err != nil {
		return nil, errors.New("failed to read chain")
	}
	if err := binary.Read(reader, binary.BigEndian, &b.PolicyIndex); err != nil {
		return nil, errors.New("failed to read policy index")
	}
	if _, err := io.ReadFull(reader, b.Accepted[:]); err != nil {
		return nil, errors.New("failed to read accepted schemes")
	}
	if _, err := io.ReadFull(reader, b.Required[:]); err != nil {
		return nil, errors.New("failed to read required schemes")
	}
	if _, err := io.ReadFull(reader, b.GovernanceRequired[:]); err != nil {
		return nil, errors.New("failed to read governance-required schemes")
	}
	var numVerifiers uint8
	if err := binary.Read(reader, binary.BigEndian, &numVerifiers); err != nil {
		return nil, errors.New("failed to read verifier count")
	}
	b.Verifiers = make([]SchemeVerifier, numVerifiers)
	for i := range b.Verifiers {
		var scheme uint8
		if err := binary.Read(reader, binary.BigEndian, &scheme); err != nil {
			return nil, fmt.Errorf("failed to read scheme of verifier [%d]", i)
		}
		b.Verifiers[i].SchemeID = SchemeID(scheme)
		if _, err := io.ReadFull(reader, b.Verifiers[i].Verifier[:]); err != nil {
			return nil, fmt.Errorf("failed to read verifier [%d]", i)
		}
	}
	if reader.Len() != 0 {
		return nil, fmt.Errorf("%d trailing bytes", reader.Len())
	}
	if err := b.validate(); err != nil {
		return nil, err
	}
	return b, nil
}

// readCoreGovernanceHeader checks the module and action of a Core governance payload and returns a reader positioned
// at its chain.
func readCoreGovernanceHeader(data []byte, action GovernanceAction) (*bytes.Reader, error) {
	reader := bytes.NewReader(data)
	module := make([]byte, 32)
	if _, err := io.ReadFull(reader, module); err != nil {
		return nil, errors.New("failed to read module")
	}
	if !bytes.Equal(module, CoreModule) {
		return nil, errors.New("not a Core governance message")
	}
	var a GovernanceAction
	if err := binary.Read(reader, binary.BigEndian, &a); err != nil {
		return nil, errors.New("failed to read action")
	}
	if a != action {
		return nil, fmt.Errorf("unexpected action %d, expected %d", a, action)
	}
	return reader, nil
}

package devnet

import (
	"fmt"

	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	"github.com/ethereum/go-ethereum/crypto"
)

// InsecureDeterministicMLDSA44SeedByIndex returns the ML-DSA-44 seed of the devnet guardian with the given index.
// The seed is public: never use it outside devnet.
func InsecureDeterministicMLDSA44SeedByIndex(idx uint64) []byte {
	return crypto.Keccak256([]byte(fmt.Sprintf("wormhole devnet guardian ML-DSA-44 key %d", idx)))
}

// GenerateAndStoreDevnetMLDSA44Key writes the deterministic ML-DSA-44 key of this devnet guardian to filename.
func GenerateAndStoreDevnetMLDSA44Key(filename string) error {
	idx, err := GetDevnetIndex()
	if err != nil {
		return err
	}
	seed := InsecureDeterministicMLDSA44SeedByIndex(uint64(idx)) // #nosec G115 -- Number of guardians will never overflow here
	if err := guardiansigner.WriteMLDSA44Key(seed, "auto-generated deterministic devnet key", filename, true); err != nil {
		return fmt.Errorf("failed to store generated ML-DSA-44 key: %w", err)
	}
	return nil
}

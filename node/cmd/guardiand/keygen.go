package guardiand

import (
	"crypto/ecdsa"
	"crypto/mldsa"
	"crypto/rand"
	"encoding/hex"
	"fmt"
	"io"
	"log"
	"os"

	"github.com/certusone/wormhole/node/pkg/common"
	"github.com/certusone/wormhole/node/pkg/guardiansigner"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"

	ethcrypto "github.com/ethereum/go-ethereum/crypto"
	"github.com/spf13/cobra"
)

var keyDescription *string
var blockType *string
var keyScheme *string

func init() {
	keyDescription = KeygenCmd.Flags().String("desc", "", "Human-readable key description (optional)")
	blockType = KeygenCmd.Flags().String("block-type", common.GuardianKeyArmoredBlock, "block type of armored file (optional, secp256k1 only)")
	keyScheme = KeygenCmd.Flags().String("scheme", "secp256k1", "signature scheme of the key: secp256k1 or mldsa44")
}

var KeygenCmd = &cobra.Command{
	Use:   "keygen [KEYFILE]",
	Short: "Create guardian key at the specified path",
	Run:   runKeygen,
	Args:  cobra.ExactArgs(1),
}

// parseGuardianKeyScheme maps a --scheme flag value to its SchemeID.
func parseGuardianKeyScheme(flagValue string) (vaa.SchemeID, error) {
	switch flagValue {
	case "secp256k1":
		return vaa.SchemeSecp256k1, nil
	case "mldsa44":
		return vaa.SchemeMLDSA44, nil
	default:
		return vaa.SchemeInvalid, fmt.Errorf("unsupported key scheme %q: use secp256k1 or mldsa44", flagValue)
	}
}

// checkKeygenFlagsForScheme rejects flags that do not apply to the scheme.
func checkKeygenFlagsForScheme(scheme vaa.SchemeID, blockTypeChanged bool) error {
	if scheme == vaa.SchemeMLDSA44 && blockTypeChanged {
		return fmt.Errorf("--block-type applies to secp256k1 keys only")
	}
	return nil
}

// writeNewMLDSA44GuardianKey writes a random ML-DSA-44 key to keyPath and prints its public key and commitment.
func writeNewMLDSA44GuardianKey(keyPath string, description string, publicOutput io.Writer) error {
	seed := make([]byte, mldsa.PrivateKeySize)
	defer clear(seed)
	if _, err := rand.Read(seed); err != nil {
		return fmt.Errorf("failed to generate seed: %w", err)
	}
	if err := guardiansigner.WriteMLDSA44Key(seed, description, keyPath, false); err != nil {
		return fmt.Errorf("failed to write key: %w", err)
	}

	signer, err := guardiansigner.NewMLDSA44FileSigner(false, keyPath)
	if err != nil {
		return fmt.Errorf("failed to load written key: %w", err)
	}
	commitment := signer.Commitment()
	_, err = fmt.Fprintf(publicOutput, "PublicKey: 0x%s\nCommitment: 0x%s\n", hex.EncodeToString(signer.PublicKey()), hex.EncodeToString(commitment[:]))
	return err
}

func runKeygen(cmd *cobra.Command, args []string) {
	common.LockMemory()
	common.SetRestrictiveUmask()

	scheme, err := parseGuardianKeyScheme(*keyScheme)
	if err != nil {
		log.Fatal(err)
	}
	if err := checkKeygenFlagsForScheme(scheme, cmd.Flags().Changed("block-type")); err != nil {
		log.Fatal(err)
	}

	log.Print("Creating new ", scheme, " key at ", args[0])

	switch scheme {
	case vaa.SchemeMLDSA44:
		if err := writeNewMLDSA44GuardianKey(args[0], *keyDescription, os.Stdout); err != nil {
			log.Fatal(err)
		}
	case vaa.SchemeSecp256k1:
		gk, err := ecdsa.GenerateKey(ethcrypto.S256(), rand.Reader)
		if err != nil {
			log.Fatalf("failed to generate key: %v", err)
		}

		err = common.WriteArmoredKey(gk, *keyDescription, args[0], *blockType, false)
		if err != nil {
			log.Fatalf("failed to write key: %v", err)
		}
	case vaa.SchemeInvalid:
		log.Fatal("invalid key scheme")
	}
}

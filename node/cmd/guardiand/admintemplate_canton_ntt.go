package guardiand

// Templates of the Canton NTT governance messages (module "Ntt", Wormhole.Ntt.Payload in the
// NTT repository). Each template checks its message with adminrpc.GovMsgToVaa before it prints
// it, so a template never prints a message that guardiand would refuse.

import (
	"encoding/hex"
	"fmt"
	"log"
	"strings"
	"time"

	"github.com/certusone/wormhole/node/pkg/adminrpc"
	"github.com/certusone/wormhole/node/pkg/cantonclient"
	nodev1 "github.com/certusone/wormhole/node/pkg/proto/node/v1"
	"github.com/spf13/cobra"
	"github.com/spf13/pflag"
	"github.com/wormhole-foundation/wormhole/sdk/vaa"
	"google.golang.org/protobuf/encoding/prototext"
)

var (
	cantonNttManagerAddress *string
	cantonNttConfigEpoch    *uint64

	cantonNttRootIdentity                     *string
	cantonNttGuardianGovernance               *string
	cantonNttAdmin                            *string
	cantonNttInstrumentNonce                  *uint64
	cantonNttTokenDecimals                    *uint32
	cantonNttGuardianGovernanceIsInitialAdmin *bool

	cantonNttPeerChainID            *string
	cantonNttPeerManagerAddress     *string
	cantonNttPeerTransceiverAddress *string
	cantonNttPeerDecimals           *uint32

	cantonNttPaused   *bool
	cantonNttNewAdmin *string
)

var AdminClientCantonNttAcceptAdminToGovernanceCmd = &cobra.Command{
	Use:   "canton-ntt-accept-admin-to-governance",
	Short: "Generate a Canton NTT governance template: the manager accepts guardianGovernance as its admin",
	Run:   runCantonNttTemplate(cantonNttAcceptAdminToGovernanceMessage),
}

var AdminClientCantonNttRegisterBurnMintManagerCmd = &cobra.Command{
	Use:   "canton-ntt-register-burn-mint-manager",
	Short: "Generate a Canton NTT governance template: register a burn/mint deployment of a guardianGovernance-minted token",
	Long: `Generate a Canton NTT governance template: register a burn/mint deployment of a guardianGovernance-minted token.

The template calculates the registration binding from --root-identity, --guardian-governance, --admin and
--instrument-nonce. Read the root identity from the NttGovernance root on your own participant, never from
the request (docs/canton_guardian_operations.md, section 7.11).`,
	Run: runCantonNttTemplate(cantonNttRegisterBurnMintManagerMessage),
}

var AdminClientCantonNttRotateToCanonicalFactoryCmd = &cobra.Command{
	Use:   "canton-ntt-rotate-to-canonical-factory",
	Short: "Generate a Canton NTT governance template: the manager moves to the canonical CoinFactory",
	Run:   runCantonNttTemplate(cantonNttRotateToCanonicalFactoryMessage),
}

var AdminClientCantonNttSetPeerCmd = &cobra.Command{
	Use:   "canton-ntt-set-peer",
	Short: "Generate a Canton NTT governance template: set a peer of a guardianGovernance-adminned manager",
	Run:   runCantonNttTemplate(cantonNttSetPeerMessage),
}

var AdminClientCantonNttSetPausedCmd = &cobra.Command{
	Use:   "canton-ntt-set-paused",
	Short: "Generate a Canton NTT governance template: pause or unpause a guardianGovernance-adminned manager",
	Run:   runCantonNttTemplate(cantonNttSetPausedMessage),
}

var AdminClientCantonNttProposeAdminTransferCmd = &cobra.Command{
	Use:   "canton-ntt-propose-admin-transfer",
	Short: "Generate a Canton NTT governance template: propose a new admin for a guardianGovernance-adminned manager",
	Run:   runCantonNttTemplate(cantonNttProposeAdminTransferMessage),
}

func init() {
	targetFlagSet := pflag.NewFlagSet("canton-ntt-target", pflag.ExitOnError)
	cantonNttManagerAddress = targetFlagSet.String("manager-address", "", "Canton NTT manager address (hex, 32 bytes)")
	cantonNttConfigEpoch = targetFlagSet.Uint64("config-epoch", 0, "The manager's configEpoch that the guardians vetted")

	registerFlagSet := pflag.NewFlagSet("canton-ntt-register", pflag.ExitOnError)
	cantonNttRootIdentity = registerFlagSet.String("root-identity", "", "rootIdentity of the NttGovernance root on your own participant (hex, 32 bytes)")
	cantonNttGuardianGovernance = registerFlagSet.String("guardian-governance", "", "guardianGovernance party id")
	cantonNttAdmin = registerFlagSet.String("admin", "", "Registering admin party id")
	cantonNttInstrumentNonce = registerFlagSet.Uint64("instrument-nonce", 0, "Instrument nonce of the registration")
	cantonNttTokenDecimals = registerFlagSet.Uint32("token-decimals", 0, "Token decimals, 0 to 10")
	cantonNttGuardianGovernanceIsInitialAdmin = registerFlagSet.Bool("guardian-governance-is-initial-admin", false, "guardianGovernance, not the registering admin, is the initial admin")

	peerFlagSet := pflag.NewFlagSet("canton-ntt-peer", pflag.ExitOnError)
	cantonNttPeerChainID = peerFlagSet.String("peer-chain-id", "", "Wormhole chain id or name of the peer")
	cantonNttPeerManagerAddress = peerFlagSet.String("peer-manager-address", "", "Peer NTT manager address (hex, 32 bytes)")
	cantonNttPeerTransceiverAddress = peerFlagSet.String("peer-transceiver-address", "", "Peer transceiver address (hex, 32 bytes)")
	cantonNttPeerDecimals = peerFlagSet.Uint32("peer-decimals", 0, "Peer token decimals, 1 to 255")

	pausedFlagSet := pflag.NewFlagSet("canton-ntt-paused", pflag.ExitOnError)
	cantonNttPaused = pausedFlagSet.Bool("paused", false, "true pauses the manager, false unpauses it")

	newAdminFlagSet := pflag.NewFlagSet("canton-ntt-new-admin", pflag.ExitOnError)
	cantonNttNewAdmin = newAdminFlagSet.String("new-admin", "", "Party id of the proposed admin")

	for _, cmd := range []*cobra.Command{
		AdminClientCantonNttAcceptAdminToGovernanceCmd,
		AdminClientCantonNttRotateToCanonicalFactoryCmd,
		AdminClientCantonNttSetPeerCmd,
		AdminClientCantonNttSetPausedCmd,
		AdminClientCantonNttProposeAdminTransferCmd,
	} {
		cmd.Flags().AddFlagSet(targetFlagSet)
	}
	AdminClientCantonNttRegisterBurnMintManagerCmd.Flags().AddFlagSet(registerFlagSet)
	AdminClientCantonNttSetPeerCmd.Flags().AddFlagSet(peerFlagSet)
	AdminClientCantonNttSetPausedCmd.Flags().AddFlagSet(pausedFlagSet)
	AdminClientCantonNttProposeAdminTransferCmd.Flags().AddFlagSet(newAdminFlagSet)

	TemplateCmd.AddCommand(
		AdminClientCantonNttAcceptAdminToGovernanceCmd,
		AdminClientCantonNttRegisterBurnMintManagerCmd,
		AdminClientCantonNttRotateToCanonicalFactoryCmd,
		AdminClientCantonNttSetPeerCmd,
		AdminClientCantonNttSetPausedCmd,
		AdminClientCantonNttProposeAdminTransferCmd,
	)
}

// runCantonNttTemplate prints the request that build makes, after GovMsgToVaa has accepted it.
func runCantonNttTemplate(build func() (*nodev1.GovernanceMessage, error)) func(*cobra.Command, []string) {
	return func(cmd *cobra.Command, args []string) {
		request, err := cantonNttTemplateRequest(build)
		if err != nil {
			log.Fatal(err)
		}
		b, err := prototext.MarshalOptions{Multiline: true}.Marshal(request)
		if err != nil {
			log.Fatal("failed to marshal request: ", err)
		}
		fmt.Print(string(b))
	}
}

func cantonNttTemplateRequest(build func() (*nodev1.GovernanceMessage, error)) (*nodev1.InjectGovernanceVAARequest, error) {
	message, err := build()
	if err != nil {
		return nil, err
	}
	message.Sequence, message.Nonce = randSeqNonce()
	request := &nodev1.InjectGovernanceVAARequest{
		CurrentSetIndex: uint32(*templateGuardianIndex), // #nosec G115 -- Number of guardians will never overflow here
		Messages:        []*nodev1.GovernanceMessage{message},
	}
	if _, err := adminrpc.GovMsgToVaa(message, request.CurrentSetIndex, time.Now()); err != nil {
		return nil, err
	}
	return request, nil
}

func cantonNttHexFlag(value string) string {
	return strings.ToLower(strings.TrimPrefix(value, "0x"))
}

func cantonNttTargetFromFlags() *nodev1.CantonNttManagerTarget {
	return &nodev1.CantonNttManagerTarget{
		ManagerAddress: cantonNttHexFlag(*cantonNttManagerAddress),
		ConfigEpoch:    *cantonNttConfigEpoch,
	}
}

func cantonNttAcceptAdminToGovernanceMessage() (*nodev1.GovernanceMessage, error) {
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttAcceptAdminToGovernance{
		CantonNttAcceptAdminToGovernance: &nodev1.CantonNttAcceptAdminToGovernance{Target: cantonNttTargetFromFlags()},
	}}, nil
}

func cantonNttRegisterBurnMintManagerMessage() (*nodev1.GovernanceMessage, error) {
	rootIdentityHex := cantonNttHexFlag(*cantonNttRootIdentity)
	rootIdentity, err := hex.DecodeString(rootIdentityHex)
	if err != nil || len(rootIdentity) != 32 {
		return nil, fmt.Errorf("--root-identity must be 32 bytes of hex")
	}
	guardianGovernance, err := cantonclient.ParsePartyID(*cantonNttGuardianGovernance)
	if err != nil {
		return nil, fmt.Errorf("--guardian-governance: %w", err)
	}
	admin, err := cantonclient.ParsePartyID(*cantonNttAdmin)
	if err != nil {
		return nil, fmt.Errorf("--admin: %w", err)
	}
	binding := vaa.CantonNttRegistrationBinding([32]byte(rootIdentity), guardianGovernance.String(), admin.String(), *cantonNttInstrumentNonce)
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttRegisterBurnMintManager{
		CantonNttRegisterBurnMintManager: &nodev1.CantonNttRegisterBurnMintManager{
			RootIdentity:                     rootIdentityHex,
			GuardianGovernance:               guardianGovernance.String(),
			Admin:                            admin.String(),
			InstrumentNonce:                  *cantonNttInstrumentNonce,
			RegistrationBinding:              hex.EncodeToString(binding[:]),
			TokenDecimals:                    *cantonNttTokenDecimals,
			GuardianGovernanceIsInitialAdmin: *cantonNttGuardianGovernanceIsInitialAdmin,
		},
	}}, nil
}

func cantonNttRotateToCanonicalFactoryMessage() (*nodev1.GovernanceMessage, error) {
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttRotateToCanonicalFactory{
		CantonNttRotateToCanonicalFactory: &nodev1.CantonNttRotateToCanonicalFactory{Target: cantonNttTargetFromFlags()},
	}}, nil
}

func cantonNttSetPeerMessage() (*nodev1.GovernanceMessage, error) {
	peerChain, err := parseChainID(*cantonNttPeerChainID)
	if err != nil {
		return nil, fmt.Errorf("--peer-chain-id: %w", err)
	}
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttSetPeer{
		CantonNttSetPeer: &nodev1.CantonNttSetPeer{
			Target:                 cantonNttTargetFromFlags(),
			PeerChainId:            uint32(peerChain),
			PeerManagerAddress:     cantonNttHexFlag(*cantonNttPeerManagerAddress),
			PeerTransceiverAddress: cantonNttHexFlag(*cantonNttPeerTransceiverAddress),
			PeerDecimals:           *cantonNttPeerDecimals,
		},
	}}, nil
}

func cantonNttSetPausedMessage() (*nodev1.GovernanceMessage, error) {
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttSetPaused{
		CantonNttSetPaused: &nodev1.CantonNttSetPaused{Target: cantonNttTargetFromFlags(), Paused: *cantonNttPaused},
	}}, nil
}

func cantonNttProposeAdminTransferMessage() (*nodev1.GovernanceMessage, error) {
	return &nodev1.GovernanceMessage{Payload: &nodev1.GovernanceMessage_CantonNttProposeAdminTransfer{
		CantonNttProposeAdminTransfer: &nodev1.CantonNttProposeAdminTransfer{Target: cantonNttTargetFromFlags(), NewAdmin: *cantonNttNewAdmin},
	}}, nil
}

package cantonclient

import (
	"fmt"
	"regexp"
)

// CorePackageName is the Daml package name of the core bridge.
const CorePackageName = "wormhole-core-bridge"

// corePackageVersionPattern is MAJOR.MINOR.PATCH, each part at most 9 digits without leading zeros.
var corePackageVersionPattern = regexp.MustCompile(`^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$`)

// CorePackageVersion is a wormhole-core-bridge package version; the zero value, "not configured", is for unsafe dev mode only.
type CorePackageVersion struct {
	versionText string
}

func ParseCorePackageVersion(versionText string) (CorePackageVersion, error) {
	if !corePackageVersionPattern.MatchString(versionText) {
		return CorePackageVersion{}, fmt.Errorf("core package version %q must be MAJOR.MINOR.PATCH", versionText)
	}
	return CorePackageVersion{versionText: versionText}, nil
}

func (version CorePackageVersion) String() string { return version.versionText }

func (version CorePackageVersion) IsZero() bool { return version.versionText == "" }

// VettedPackageMetadata is one VettedPackage entry; PackageName and PackageVersion are empty when the participant lacks the package.
type VettedPackageMetadata struct {
	PackageID      string
	PackageName    string
	PackageVersion string
}

// PackageMetadataVerdict is the result of comparing vetting metadata with the expected name and version.
type PackageMetadataVerdict int

const (
	PackageMetadataVerdictVerified PackageMetadataVerdict = iota + 1
	PackageMetadataVerdictMismatched
	PackageMetadataVerdictNotYetVetted
)

// CheckVettedPackageMatchesExpected is Verified iff at least one entry for packageID carries metadata and every such
// entry names CorePackageName at exactly expectedVersion; other metadata is Mismatched.
// SECURITY: catches operator copy errors only; a look-alike package chooses its own name and version.
func CheckVettedPackageMatchesExpected(entries []VettedPackageMetadata, packageID PackageID, expectedVersion CorePackageVersion) PackageMetadataVerdict {
	if packageID.isZero() || expectedVersion.IsZero() {
		panic("cantonclient: metadata check needs a package id and an expected version")
	}
	entriesWithMetadata := 0
	for _, entry := range entries {
		if entry.PackageID != packageID.hexID {
			continue
		}
		if entry.PackageName == "" && entry.PackageVersion == "" {
			continue
		}
		if entry.PackageName != CorePackageName || entry.PackageVersion != expectedVersion.versionText {
			return PackageMetadataVerdictMismatched
		}
		entriesWithMetadata++
	}
	if entriesWithMetadata == 0 {
		return PackageMetadataVerdictNotYetVetted
	}
	return PackageMetadataVerdictVerified
}

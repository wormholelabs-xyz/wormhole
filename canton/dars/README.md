# Vendored Canton Network token-standard interface DARs

CIP-0056 (Token Standard V1) interface packages consumed by `wormhole-core`
for fee payments (see the main README §4.2). These are **interface-only**
packages — small, stable (frozen at 1.0.0), and network-vetted: the
package-ids must match what participants on the Canton Network have vetted,
so each DAR comes verbatim from an official Splice release bundle and
must never be rebuilt from source (a different compiler produces different
package-ids). All three MUST come from the same bundle (damlc dedupes
transitive DALFs by package-id; mixing bundles risks conflicting copies).

Provenance: `0.6.12_splice-node.tar.gz` from
https://github.com/digital-asset/decentralized-canton-sync/releases/tag/v0.6.12
(path `splice-node/dars/` inside the bundle).

| DAR | sha256 |
| --- | --- |
| `splice-api-token-metadata-v1-1.0.0.dar` | `455eb160cb5abd4ae9918a6fbb9dad471f721adda39f0e5c76feef08d05637fc` |
| `splice-api-token-holding-v1-1.0.0.dar` | `ef75f8eb41a65810221784fdb78bb9dfac7cb22245aba14fa7cb7f69c34e0175` |
| `splice-api-token-allocation-v1-1.0.0.dar` | `c3f3b447142577ea4fa7d912ca11cd6821de7588e324e8877425932a02fccaa1` |

Splice builds them with `--target=2.1`. Our packages target LF 2.3.
A package of LF 2.3 can data-depend on lower LF 2.x versions. Token Standard V2 (CIP-0112) ships as a
parallel `-v2` interface family — adopting it is additive, not a replacement
(see README Open Questions).

## Previous `wormhole-core` releases

This directory holds no `wormhole-core` DAR.
No participant outside LocalNet vetted a version of `wormhole-core`, so `core/daml.yaml` has no `upgrades:` line.
The 0.15.0 main package id is `1c9e2ffadec1637c8f908688643948a71527a58c00a41964fb0ca650acfb0225` (Daml SDK 3.7.3).
`node/pkg/cantonclient/approved_core_packages_test.go` lists the package ids of the earlier versions, which `guardiand` rejects.

To check the package id, run
`dpm damlc inspect-dar --json dars/<dar>` and read `main_package_id`.
The DAR file hash is not reproducible across builds; the package id is reproducible.
Before a release that is an SCU upgrade of a deployed `wormhole-core` version, vendor the DAR of the deployed version here.
Then set `upgrades:` in `core/daml.yaml` to that DAR. `damlc` then checks that the new version is a valid smart contract upgrade (SCU).

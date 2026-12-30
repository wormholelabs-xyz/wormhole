#!/usr/bin/env bash
# Vet the Wormhole packages on your participant. Runbook: docs/canton_guardian_operations.md, Section 6.
#
# The package allowlist (PACKAGES_FILE, default packages.json beside guardian.env) names each Wormhole package with
# its version and its package id. Wormhole Labs publishes it for each network. Compare it with the release notes.
#
# Usage: vet_packages.sh <step> [arguments]
#   check <dar>...     Offline. Compare each DAR that you built with the allowlist: the name, the version and the
#                      package id of its main package, and the id of each Wormhole package that it carries.
#   vet <dar>...       Run check. Upload each DAR. Vet the packages of the DARs that your participant does not vet.
#                      Then run status. Appends each change to $WORK_DIR/vetting-record.jsonl.
#   vet-upgrade <dar>...  For a package upgrade (Section 6.7, steps 5 and 6). As vet, but it skips a "genesisOnly" DAR, and
#                      it accepts that the old version of a package stays vetted. You unvet that one at the agreed time.
#   status             List the Wormhole packages that your participant vets. Fails when it vets a Wormhole package
#                      that is not on the allowlist, or does not vet a package of the allowlist.
#   unvet-genesis      After genesis: unvet each package that the allowlist marks with "genesisOnly".
#
# Build each DAR yourself from the release commit, with the pinned SDK version (Section 6.5):
#   git checkout <release commit> && cd canton && dpm build --all
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

readonly USAGE="usage: vet_packages.sh <check|vet|vet-upgrade|status|unvet-genesis> [dar...]"
step="${1:?$USAGE}"
shift
load_config
require_tools unzip

PACKAGES_FILE="${PACKAGES_FILE:-$(dirname "$GUARDIAN_ENV_FILE")/packages.json}"
[[ -f "$PACKAGES_FILE" ]] || die "$PACKAGES_FILE is missing; get the package allowlist of this network from Wormhole Labs"
jq -e '(.packages | type == "array" and length > 0 and all(.[];
    (.name | type == "string" and test("^[a-z][a-z0-9-]*$"))
    and (.version | type == "string" and test("^[0-9]+\\.[0-9]+\\.[0-9]+$"))
    and (.packageId | type == "string" and test("^[0-9a-f]{64}$"))))
  and ([.packages[].name] | length == (unique | length))
  and ([.packages[].packageId] | length == (unique | length))' "$PACKAGES_FILE" > /dev/null ||
  die "$PACKAGES_FILE is not {packages: [{name, version, packageId, genesisOnly?}]} with one entry for each name"
ALLOWLIST="$(jq -c '.packages' "$PACKAGES_FILE")"
readonly ALLOWLIST
readonly VETTING_RECORD="$WORK_DIR/vetting-record.jsonl"
readonly VETTING_EFFECTIVE_MAX_SECONDS=120

# dar_dalf_names <dar>: the DALF file names of the DAR, without the directory.
dar_dalf_names() {
  local entries
  entries="$(unzip -Z1 "$1" 2> /dev/null)" || die "cannot list $1 as a DAR"
  jq -Rr 'select(test("^[^/]+/[^/]+\\.dalf$")) | split("/")[1]' <<<"$entries"
}

# dar_main_package <dar>: {name, version, packageId} of the main package. The main DALF is the only one named after
# its directory: <name>-<version>-<package-id>/<name>-<version>-<package-id>.dalf.
dar_main_package() {
  local entries
  entries="$(unzip -Z1 "$1" 2> /dev/null)" || die "cannot list $1 as a DAR"
  jq -Rsc --arg dar "$1" '[split("\n")[] | select(test("^[^/]+/[^/]+\\.dalf$")) | split("/") | select(.[1] == .[0] + ".dalf") | .[0]
      | capture("^(?<name>.+)-(?<version>[0-9]+\\.[0-9]+\\.[0-9]+)-(?<packageId>[0-9a-f]{64})$")]
    | if length == 1 then .[0] else error("\($dar): expected one main DALF, found \(length)") end' <<<"$entries" ||
    die "$1 has no main DALF <name>-<version>-<package-id>"
}

# dar_package_ids <dar>: the package id of each DALF of the DAR, as a JSON array.
dar_package_ids() {
  dar_dalf_names "$1" | jq -Rsc '[split("\n")[] | select(length > 0) | capture("-(?<id>[0-9a-f]{64})\\.dalf$").id] | unique'
}

# check_dar <dar>: the main package is on the allowlist with this version and this id. Each DALF with the name of an
# allowlist package has the id of the allowlist.
check_dar() {
  local dar="$1" main_package dalf_names
  [[ -f "$dar" ]] || die "$dar is not a file"
  main_package="$(dar_main_package "$dar")" || exit 1
  jq -e --argjson main "$main_package" 'any(.[]; .name == $main.name and .version == $main.version and .packageId == $main.packageId)' \
    <<<"$ALLOWLIST" > /dev/null ||
    die "$dar is $(jq -r '"\(.name) \(.version) \(.packageId)"' <<<"$main_package"); the allowlist has $(jq -c --argjson main "$main_package" \
      '[.[] | select(.name == $main.name) | "\(.name) \(.version) \(.packageId)"]' <<<"$ALLOWLIST"). Do not vet it."
  dalf_names="$(dar_dalf_names "$dar")" || exit 1
  # SECURITY: a DAR that carries another build of a Wormhole package would get that build vetted.
  jq -Rs --argjson allowlist "$ALLOWLIST" '[split("\n")[] | select(length > 0)
      | (capture("^(?<name>.+)-(?<version>[0-9]+\\.[0-9]+\\.[0-9]+)-(?<packageId>[0-9a-f]{64})\\.dalf$")? // empty)
      | . as $dalf | select(any($allowlist[]; .name == $dalf.name))
      | select(any($allowlist[]; .name == $dalf.name and .version == $dalf.version and .packageId == $dalf.packageId) | not)]
    | if length == 0 then empty else error("carries \(map("\(.name) \(.version) \(.packageId)") | join(", ")), which the allowlist does not have") end' \
    <<<"$dalf_names" || die "$dar carries a Wormhole package that is not on the allowlist. Do not vet it."
  echo "PASS $(basename "$dar"): $(jq -r '"\(.name) \(.version) \(.packageId)"' <<<"$main_package")"
}

# record_vetting_change <vet|unvet> <package-ids-json> <reason>
record_vetting_change() {
  jq -cn --arg action "$1" --argjson packageIds "$2" --arg reason "$3" --arg at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --arg guardian "$GUARDIAN_NAME" '{at: $at, guardian: $guardian, action: $action, packageIds: $packageIds, reason: $reason}' >> "$VETTING_RECORD"
}

# update_vetting <Vet|Unvet> <package-ids-json>
update_vetting() {
  local synchronizer_id
  synchronizer_id="$(connected_logical_synchronizer_id)" || exit 1
  api admin POST /v2/package-vetting/update "$(jq -n --arg operation "$1" --argjson ids "$2" --arg sync "$synchronizer_id" \
    '{changes: [{operation: {($operation): {value: {packages: [$ids[] | {packageId: .}]}}}}], dryRun: false, synchronizerId: $sync}')" > /dev/null ||
    die "the vetting change failed"
}

# connected_logical_synchronizer_id: the logical id of the synchronizer SYNCHRONIZER_ALIAS of your participant.
connected_logical_synchronizer_id() {
  api admin GET /v2/state/connected-synchronizers | jq -er --arg alias "$SYNCHRONIZER_ALIAS" \
    '[.connectedSynchronizers[] | select(.synchronizerAlias == $alias) | .synchronizerId] | if length == 1 then .[0]
      else error("expected one connected synchronizer with the alias \($alias), found \(length)") end' ||
    die "your participant is not connected to the synchronizer alias $SYNCHRONIZER_ALIAS"
}

# await_vetting <package-ids-json> <true|false>: waits until each package is vetted (true) or not vetted (false).
await_vetting() {
  local package_ids="$1" expect_vetted="$2" waited_seconds vetted
  for (( waited_seconds = 0; waited_seconds < VETTING_EFFECTIVE_MAX_SECONDS; waited_seconds += 2 )); do
    vetted="$(vetted_packages)" || exit 1
    if jq -e --argjson ids "$package_ids" --argjson expect "$expect_vetted" \
        '(map(.packageId)) as $vetted | all($ids[]; . as $id | (($vetted | index($id)) != null) == $expect)' <<<"$vetted" > /dev/null; then
      return 0
    fi
    sleep 2
  done
  die "the vetting change is not effective after $VETTING_EFFECTIVE_MAX_SECONDS s"
}

# show_status: prints the vetted Wormhole packages. Returns 1 on a package that is not on the allowlist, or on a
# missing package.
show_status() {
  local vetted status=0
  vetted="$(vetted_packages)" || exit 1
  echo "Wormhole packages that $(participant_id) vets:"
  jq -r --argjson allowlist "$ALLOWLIST" '.[] | . as $package | select(any($allowlist[]; .name == $package.name))
    | "  \(.name) \(.version) \(.packageId)"' <<<"$vetted"
  # SECURITY: runbook 7.2: your participant vets no other wormhole-core package.
  if ! jq -e --argjson allowlist "$ALLOWLIST" 'all(.[]; . as $package
      | (any($allowlist[]; .name == $package.name) | not) or any($allowlist[]; .packageId == $package.packageId))' <<<"$vetted" > /dev/null; then
    echo "FAIL: your participant vets a Wormhole package that is not on the allowlist:" >&2
    jq -r --argjson allowlist "$ALLOWLIST" '.[] | . as $package | select(any($allowlist[]; .name == $package.name))
      | select(any($allowlist[]; .packageId == $package.packageId) | not) | "  \(.name) \(.version) \(.packageId)"' <<<"$vetted" >&2
    status=1
  fi
  local missing
  missing="$(jq -c --argjson vetted "$vetted" '[.[] | . as $package | select(any($vetted[]; .packageId == $package.packageId) | not)]' <<<"$ALLOWLIST")"
  if jq -e 'any(.[]; .genesisOnly != true)' <<<"$missing" > /dev/null; then
    echo "FAIL: your participant does not vet:" >&2
    jq -r '.[] | select(.genesisOnly != true) | "  \(.name) \(.version) \(.packageId)"' <<<"$missing" >&2
    status=1
  fi
  jq -r '.[] | select(.genesisOnly == true) | "  not vetted: \(.name) \(.version) (needed for genesis only)"' <<<"$missing"
  jq -r --argjson vetted "$vetted" '.[] | select(.genesisOnly == true) | . as $package | select(any($vetted[]; .packageId == $package.packageId))
    | "  \(.name) is vetted: unvet it after genesis (vet_packages.sh unvet-genesis)"' <<<"$ALLOWLIST"
  return "$status"
}

# vet_dars <dar>...: uploads each checked DAR and vets the packages that your participant does not vet.
vet_dars() {
  local dar all_package_ids="[]" vetted unvetted_package_ids
  for dar in "$@"; do
    log "upload $(basename "$dar")"
    # No automatic vetting: the script vets exactly the packages of the checked DARs.
    curl -sS --fail-with-body --connect-timeout "$CURL_CONNECT_TIMEOUT_SECONDS" --max-time "$CURL_MAX_TIME_SECONDS" \
      -X POST "$PARTICIPANT_JSON_API_URL/v2/dars?vetAllPackages=false" -H "@$(auth_header_file admin)" \
      -H 'Content-Type: application/octet-stream' --data-binary "@$dar" > /dev/null || die "the upload of $dar failed"
    all_package_ids="$(jq -c --argjson ids "$(dar_package_ids "$dar")" '. + $ids | unique' <<<"$all_package_ids")"
  done
  vetted="$(vetted_packages)" || exit 1
  unvetted_package_ids="$(jq -c --argjson vetted "$vetted" '($vetted | map(.packageId)) as $ids | [.[] | select(. as $id | $ids | index($id) | not)]' <<<"$all_package_ids")"
  if [[ "$(jq length <<<"$unvetted_package_ids")" -eq 0 ]]; then
    log "your participant vets each package of the DARs already"
  else
    log "vet $(jq length <<<"$unvetted_package_ids") packages"
    update_vetting Vet "$unvetted_package_ids"
    await_vetting "$unvetted_package_ids" true
    record_vetting_change vet "$unvetted_package_ids" "${VETTING_REASON:-Wormhole packages of $(basename "$PACKAGES_FILE"): $(printf '%s ' "${@##*/}")}"
  fi
}

# is_genesis_only <checked dar>: the allowlist marks its main package with "genesisOnly".
is_genesis_only() {
  jq -e --argjson main "$(dar_main_package "$1")" 'any(.[]; .packageId == $main.packageId and .genesisOnly == true)' <<<"$ALLOWLIST" > /dev/null
}

case "$step" in
  check)
    [[ $# -ge 1 ]] || die "$USAGE"
    for dar in "$@"; do check_dar "$dar"; done
    ;;
  vet)
    [[ $# -ge 1 ]] || die "$USAGE"
    for dar in "$@"; do check_dar "$dar"; done
    vet_dars "$@"
    show_status
    ;;
  vet-upgrade)
    [[ $# -ge 1 ]] || die "$USAGE"
    for dar in "$@"; do check_dar "$dar"; done
    upgrade_dars=()
    for dar in "$@"; do is_genesis_only "$dar" || upgrade_dars+=("$dar"); done
    [[ "${#upgrade_dars[@]}" -gt 0 ]] || die "each DAR is for genesis only"
    vet_dars "${upgrade_dars[@]}"
    vetted="$(vetted_packages)" || exit 1
    jq -r --argjson allowlist "$ALLOWLIST" '.[] | . as $package | select(any($allowlist[]; .name == $package.name))
      | if any($allowlist[]; .packageId == $package.packageId) then "  \(.name) \(.version) \(.packageId)"
        else "  \(.name) \(.version) \(.packageId) (not on the new list: unvet it at the agreed time)" end' <<<"$vetted"
    ;;
  status)
    [[ $# -eq 0 ]] || die "$USAGE"
    show_status
    ;;
  unvet-genesis)
    [[ $# -eq 0 ]] || die "$USAGE"
    genesis_package_ids="$(jq -c '[.[] | select(.genesisOnly == true) | .packageId]' <<<"$ALLOWLIST")"
    [[ "$(jq length <<<"$genesis_package_ids")" -gt 0 ]] || die "$PACKAGES_FILE marks no package with genesisOnly"
    vetted="$(vetted_packages)" || exit 1
    vetted_genesis_ids="$(jq -c --argjson ids "$genesis_package_ids" '[.[].packageId | select(. as $id | $ids | index($id))]' <<<"$vetted")"
    if [[ "$(jq length <<<"$vetted_genesis_ids")" -eq 0 ]]; then
      log "your participant vets no genesis-only package"
    else
      # No contract of the genesis package stays active after AcceptGenesis.
      load_parties
      active_offers="$(active_contracts watcher "$GG_PARTY" "#wormhole-genesis:Wormhole.Genesis:WormholeGenesisOffer")" ||
        die "cannot read the active genesis offers"
      [[ "$(jq length <<<"$active_offers")" -eq 0 ]] || die "a WormholeGenesisOffer is active; genesis is not complete"
      update_vetting Unvet "$vetted_genesis_ids"
      await_vetting "$vetted_genesis_ids" false
      record_vetting_change unvet "$vetted_genesis_ids" "${VETTING_REASON:-genesis is complete}"
      log "unvetted $(jq -c . <<<"$vetted_genesis_ids")"
    fi
    show_status
    ;;
  *) die "$USAGE" ;;
esac

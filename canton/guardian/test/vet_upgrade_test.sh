#!/usr/bin/env bash
# vet_packages.sh in a package upgrade, against a stub of the JSON Ledger API. Needs no participant.
set -euo pipefail
GUARDIAN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly GUARDIAN_DIR
TEST_DIR="$(mktemp -d)"
readonly TEST_DIR
trap 'rm -rf "$TEST_DIR"' EXIT
failures=0

package_id() { printf "$1%.0s" {1..64}; }
OLD_CORE="$(package_id a)" NEW_CORE="$(package_id b)" GENESIS="$(package_id c)" LIBRARY="$(package_id d)"
export OLD_CORE NEW_CORE GENESIS LIBRARY STUB_VETTED="$TEST_DIR/vetted.json"

# make_dar <file> <main package> <other package>...: a package is <name>-<version>-<package id>.
make_dar() {
  local file="$1" main="$2" package
  shift
  mkdir -p "$TEST_DIR/dar/$main"
  for package in "$@"; do : > "$TEST_DIR/dar/$main/$package.dalf"; done
  (cd "$TEST_DIR/dar" && zip -qr "$file" "$main")
  rm -r "$TEST_DIR/dar"
}
make_dar "$TEST_DIR/core.dar" "wormhole-core-0.16.0-$NEW_CORE" "library-1.0.0-$LIBRARY"
make_dar "$TEST_DIR/genesis.dar" "wormhole-genesis-0.16.0-$GENESIS" "wormhole-core-0.16.0-$NEW_CORE"
make_dar "$TEST_DIR/old.dar" "wormhole-core-0.15.0-$OLD_CORE"

jq -n '{packages: [{name: "wormhole-core", version: "0.16.0", packageId: env.NEW_CORE},
  {name: "wormhole-genesis", version: "0.16.0", packageId: env.GENESIS, genesisOnly: true}]}' > "$TEST_DIR/packages.json"
echo token > "$TEST_DIR/token"
cat > "$TEST_DIR/guardian.env" <<CONF
GUARDIAN_NAME=guardian-1
WORK_DIR=$TEST_DIR/work
PARTICIPANT_JSON_API_URL=http://participant.invalid
ADMIN_TOKEN_FILE=$TEST_DIR/token
CONF
export GUARDIAN_ENV_FILE="$TEST_DIR/guardian.env"

mkdir "$TEST_DIR/bin"
cat > "$TEST_DIR/bin/curl" <<'STUB'
#!/usr/bin/env bash
# The vetting state is a list of {packageId, packageName, packageVersion} in STUB_VETTED.
for argument in "$@"; do [[ "$argument" != @*api-body* ]] || body="${argument#@}"; done
case "$*" in
  */v2/parties/participant-id*) echo '{"participantId": "guardian-1::1220ab"}' ;;
  */v2/state/connected-synchronizers*) echo '{"connectedSynchronizers": [{"synchronizerAlias": "global", "synchronizerId": "global-domain::1220cd"}]}' ;;
  */v2/package-vetting/list*) jq '{vettedPackages: [{packages: .}]}' "$STUB_VETTED" ;;
  */v2/package-vetting/update*)
    jq --slurpfile request "$body" '. + [$request[0].changes[].operation.Vet.value.packages[] | . as $new
      | {packageName: ({(env.NEW_CORE): "wormhole-core", (env.GENESIS): "wormhole-genesis"}[$new.packageId] // "library"),
         packageVersion: "0.16.0", packageId: $new.packageId}]' "$STUB_VETTED" > "$STUB_VETTED.new" && mv "$STUB_VETTED.new" "$STUB_VETTED"
    echo '{}' ;;
  */v2/dars*) echo '{}' ;;
  *) echo "the stub has no answer for $*" >&2; exit 22 ;;
esac
STUB
chmod +x "$TEST_DIR/bin/curl"
export PATH="$TEST_DIR/bin:$PATH"

# expect <passes|refuses> <description> <text in the output> <arguments...>
expect() {
  local expected="$1" description="$2" text="$3" output result=passes
  shift 3
  output="$("$GUARDIAN_DIR/vet_packages.sh" "$@" 2>&1)" || result=refuses
  if [[ "$result" == "$expected" && "$output" == *"$text"* ]]; then
    echo "PASS $description"
  else
    echo "FAIL $description: $result"; echo "$output"; failures=$((failures + 1))
  fi
}
expect_vetted() {
  local ids
  ids="$(jq -r '[.[].packageId[0:1]] | sort | join(" ")' "$STUB_VETTED")"
  if [[ "$ids" == "$2" ]]; then echo "PASS $1"; else echo "FAIL $1: $ids, not $2"; failures=$((failures + 1)); fi
}

jq -n '[{packageName: "wormhole-core", packageVersion: "0.15.0", packageId: env.OLD_CORE}]' > "$STUB_VETTED"
expect refuses "a DAR that is not on the list" "Do not vet it" vet-upgrade "$TEST_DIR/core.dar" "$TEST_DIR/old.dar"
expect refuses "only a genesis DAR" "for genesis only" vet-upgrade "$TEST_DIR/genesis.dar"
expect_vetted "a refused upgrade vets nothing" "a"
expect passes "an upgrade beside the old package" "wormhole-core 0.15.0 $OLD_CORE (not on the new list" vet-upgrade "$TEST_DIR/core.dar" "$TEST_DIR/genesis.dar"
expect_vetted "the upgrade vets the new packages and not the genesis package" "a b d"
expect passes "a second run" "vets each package of the DARs already" vet-upgrade "$TEST_DIR/core.dar" "$TEST_DIR/genesis.dar"
expect_vetted "a second run changes nothing" "a b d"
expect refuses "status while the old package is vetted" "not on the allowlist" status
jq '[.[] | select(.packageId != env.OLD_CORE)]' "$STUB_VETTED" > "$TEST_DIR/after.json" && mv "$TEST_DIR/after.json" "$STUB_VETTED"
expect passes "status after the old package is unvetted" "wormhole-core 0.16.0" status

[[ "$failures" -eq 0 ]] || { echo "$failures failed"; exit 1; }
echo "all passed"

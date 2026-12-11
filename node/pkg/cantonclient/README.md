# cantonclient

This package is the client of the [Canton](https://www.canton.network/) Ledger API v2 (gRPC).
The `CantonClient` interface gives the watcher plain domain types.
The watcher in `node/pkg/watchers/canton` does not use the generated protobuf stubs directly.
The interface has the same role as `node/pkg/suiclient`.

See [`canton/README.md`](../../../canton/README.md) for the full design.

## Layout

| Path | Purpose |
| --- | --- |
| `cantonclient.go` | `CantonClient` interface and domain types |
| `updateid.go` | `UpdateID`: codec between the Ledger API update id and the 34-byte `TxID` (canton/README.md section 7.2) |
| `updateid_test.go` | Unit tests for the update id codec |
| `vectorgen_test.go` | Checks that the Daml hex fixtures match the generator. `CANTON_VECTORGEN=write` rewrites them |
| `transfer_fees_vectorgen_test.go` | Generates the signed TransferFees fixtures of `Test.TestTransferFees` |
| `cantongrpc.go` | gRPC client that uses the generated stubs |
| `cantongrpc_updateid_test.go` | Unit tests for update ids on the stream and in `GetUpdateById` |
| `core_contracts.go` | Decoded `CoreState`, `EmitterRegistry`, `ReplayRootRegistry` and `GuardianGovernanceReplayNode` contracts for the disclosure service |
| `core_contract_reader.go` | `CoreContractReader`: active-contract snapshot and ACS-delta stream of these contracts, with created event blobs |
| `proto/com/daml/ledger/api/v2/*.proto` | Vendored Ledger API v2 protos (State and Update closure) from Canton 3.7.3 |
| `proto/gen/...` | Generated Go stubs, committed to the repository |

The gRPC client has no build tag. It uses only the committed generated stubs.
The Canton watcher starts only with the flag `--cantonRPC`.

## Vendored protos and regeneration

The directory `proto/com/daml/ledger/api/v2/` holds the Ledger API v2 protos. It has these groups:

- State and Update service closure: `state_service`, `update_service`, `transaction`, `transaction_filter`, `event`,
  `value`, `reassignment`, `topology_transaction`, `offset_checkpoint` and `trace_context`.
- `package_service` and `package_reference`, for `ListVettedPackages`.
- `version_service` and `experimental_features`, for the server maximum of the `ListVettedPackages` page size.

Provenance of the fourteen files:

| Item | Value |
| --- | --- |
| Source | `lib/canton-open-source-3.7.3.jar` of the Daml SDK 3.7.3 `canton-open-source` component |
| Fetch | `dpm install 3.7.3` from `europe-docker.pkg.dev/da-images/public` |
| Component manifest digest | `sha256:c9b2511b45c55f411d602140e616f276497f407335a5657a08d5c616ead8ca8a` |
| Jar SHA-256 | `3824a19207b7be4aed3120006e0d48bbd5452196ef1d8b77b2d5ec2f086a9528` |

To extract a file, run `unzip -p <jar> com/daml/ledger/api/v2/<file>.proto`.

The 3.7.3 protos add fields and RPCs to the 3.5.6 protos. Two server behaviors changed:

- `GetActiveContracts` excludes incomplete reassignments by default. `CoreContractReader` relies on this behavior.
- A `ListVettedPackages` page can be empty and still carry a next-page token.
  The server applies the package filter after it selects the page.
  `ListVettedPackageMetadata` follows the token.

The `google/protobuf/*` files come from the buf well-known types.
The buf configuration maps `google/rpc/status` to `genproto`. This mapping prevents a duplicate proto-registration panic.
See `buf.gen.yaml`.

Managed mode sets `go_package` to
`github.com/certusone/wormhole/node/pkg/cantonclient/proto/gen/com/daml/ledger/api/v2`.
The package alias is `apiv2`. `cantongrpc.go` imports this package.

### Committed stubs and CI check

The repository contains the generated stubs under `proto/gen/`, as for `node/pkg/proto`.
The build and the integration test need no code generation step.

To regenerate the stubs after a change to the vendored protos:

1. Use the Go version of the CI `node-lint` job (1.26.10), for example `GOTOOLCHAIN=go1.26.10`.
2. From the repository root, run `make generate-canton-proto`.

The command builds `tools/bin/buf` and runs `buf generate --path com/daml/ledger/api/v2`.
You can also run `cd proto && buf generate --path com/daml/ledger/api/v2`.
`protoc-gen-go` formats its output with the `go/format` package of the Go version that builds it.
Another Go version changes the comments.
`make generate` also runs this command.

The CI job `node-lint` (`.github/workflows/build.yml`) runs `make generate-canton-proto` and fails on `git diff`.
This check is the same as the check "Generated proto matches committed proto".
The committed stubs cannot differ from the vendored protos.

## Integration test

The test `node/pkg/watchers/canton/watcher_integration_test.go` (`//go:build integration`) starts a Canton sandbox with `dpm`.
It observes a published message through this client.

To run the test:

```
go test -tags integration -run TestCantonWatcherIntegration ./pkg/watchers/canton -v
```

The test runs only when `dpm` and a Java 21 JDK are available.
The default build excludes the test.

# Canton disclosure recovery source

This document is for an operator of a participant that hosts the `guardianGovernance` party (`gg`).
It gives the problem, the design and the runbook of a recovery source for core disclosures.
The operator of the recovery source is not decided. Any operator with a participant that hosts `gg` can run it.

Status: post-audit follow-up. Not for production use before a review.

## 1. Problem

### 1.1 What a client needs

A relayer that submits an inbound NTT `Mint` or `Release` on Canton attaches a disclosed contract.
This contract is the covering `GuardianGovernanceReplayNode` of the replay trie of the NTT manager.
Only `gg` signs that node. Only a participant that hosts `gg` can read it.
An integrator, a relayer and the NTT admin cannot read it from their own participant.

Today a client gets the node from one source: the core disclosure service in `guardiand` (`node/pkg/cantondisclosure`).
The NTT flow service also uses this source. It gets the contract ID from a core disclosure service.
Then it reads the contract by ID on its own participant.

### 1.2 What the core disclosure index does when it is full

- The index is in memory. The flag `--indexByteCapBytes` sets its byte cap. The default is 4 GiB.
- Each entry uses its blob plus 1536 bytes.
- The replay nodes outside the core governance trie can use 90 % of the cap. This is the replay node budget.
- The keep priority is: the core governance trie, the NTT governance tries, the claimed-roots tree, the NTT manager tries.
- An NTT manager node create evicts no node. If the create does not fit the budget, the index skips it.
- A claimed-roots or NTT governance node create evicts NTT manager nodes, the newest node first.
- A transaction applies its archives first, then its creates.
- A consume archives the covering node. It creates a successor with one more digest suffix. With a full budget, the index skips the larger successor.
- A split archives 1 node and creates 16 nodes. The first child fits in the bytes that the archive frees. The index skips the other 15.
- The test `TestReplayNodeBudgetFullSkipsLargerSuccessorAndSplitChildrenOfAnNttManagerNode` records this behavior.
- The byte cap retry builds a new index from a snapshot. The new index admits the nodes in the same priority order.
  Thus a full budget leaves out the same nodes again.
- A lookup that needs a skipped or evicted node gets HTTP 503 (`ErrReplayNodeMissAfterByteCapSkip`).

### 1.3 Why the index fills

- Replay protection is permanent. Each consumed VAA adds its 32-byte digest to a replay trie.
- A node keeps the suffix of each digest after the node prefix, as hex text. No operation removes a digest. A split moves the suffixes into the children.
- Thus the live replay nodes grow with the total number of VAAs that the `gg` tries consumed.
  These VAAs are inbound NTT transfers, NTT governance VAAs and root claims (the claimed-roots tree).
- Normal traffic fills the budget at a rate that the volume sets.
- An attacker can fill the budget faster. Each `ClaimReplayRoot` adds a digest to the claimed-roots tree.
  This tree has a higher priority than the NTT manager tries, so its creates evict them.
- The cost of one claim is `claimFee` plus the Canton traffic fee. The `claimFee` floor is 1 unit of 10^-10 Canton Coin.
- The registration of NTT managers is a second path.

### 1.4 Impact

- The impact is on liveness only. For an affected NTT manager, these flows stop:
  - inbound `Mint` and `Release`;
  - the governance-by-VAA choices of the manager.
- Outbound `Transfer` continues.
- Safety holds. The VAA stays valid, the digest stays unconsumed, and the funds stay safe.
  The funds arrive after a source serves the node.
- All guardians read the same ledger in the same order. With the same cap, each guardian service skips the same nodes.
  Thus a second guardian URL does not help.
- Without a recovery source, the operator fix is to increase `--indexByteCapBytes`.
  Refer to `docs/canton_guardian_operations.md` Section 7.12.3 and Section 7.12.4.
  Plan for a peak memory of 8 times the cap during a rebuild and a snapshot comparison (Section 7.12.3 of the operations guide).

### 1.5 Measured size

The data comes from an isolated Daml sandbox (SDK 3.7.3) with real `ConsumeGuardianGovernanceDigest` calls.

- The created event blob of a node is about `531 + (98 - d) * n` bytes.
  In this formula, `n` is the number of digest suffixes, and `d` is the prefix depth in nibbles.
- Each digest adds 98 bytes at the root and 93 bytes at depth 5.
- A full node (128 digests) at the root has a blob of 13 081 bytes. The index charges 14 617 bytes for it.
- Each live node has a fixed cost of about 2 073 bytes.
- One trie with random digests and the real split rule uses these bytes for each digest:
  149 at 10 000 digests, 180 at 100 000 digests, 230 at 1 000 000 digests.
- The cost for each digest is highest after each wave of splits.
- The default replay node budget (0.9 x 4 GiB) holds about 18.1 million consumed digests. A cap of 16 GiB holds about 121 million.

| Inbound VAAs each day | Default budget full after | 16 GiB full after |
| ---: | ---: | ---: |
| 1 000 | 49.7 years | 330 years |
| 10 000 | 5.0 years | 33 years |
| 100 000 | 181 days | 3.3 years |
| 1 000 000 | 18 days | 121 days |

Limits of the measurement:

- The measurement uses one trie and a namespace of 24 characters.
- The claimed-roots tree and all NTT tries use the same budget.
- Each trie adds about 2 KB for each live node. NTT namespaces have 68 to 79 characters.
  Thus the real capacity is lower.
- An attacker fills the budget with fewer digests. Each root claim and each new manager adds a node.

## 2. Design

```
Operator X (a participant that hosts gg)
  participant --Ledger API, local--> PQS sidecar --> operator database (Postgres)
                                                      |
                                      read-only role, egress to the host only
                                                      |
Host (for example WormholeScan): GET /canton/disclosure/v1/... (public, read-only)

Clients: the NTT flow service and the SDK try sources in order: guardian services, then the host.
```

### 2.1 Sidecar

- The sidecar is the Participant Query Store (PQS) of Digital Asset. Its component name in dpm is `scribe`.
- PQS reads the Ledger API as `gg`. It writes the contracts of four templates to a Postgres database:
  - `Wormhole.Core.State.CoreState`
  - `Wormhole.Core.State.EmitterRegistry`
  - `Wormhole.Core.State.ReplayRootRegistry`
  - `Wormhole.Core.Replay.GuardianGovernanceReplayNode`
- PQS keeps the `createdEventBlob` of each contract in the column `metadata`. The flag `--pipeline-filter-metadata` enables this column.
- PQS has no in-memory byte cap. The database size sets the limit.
- `gg` also signs each `Emitter` and each integrator `ReplayNode`. A wrong filter copies this third-party data.
  Thus the helper `canton/recovery/pqs_sidecar.sh` fixes the filter, and a guard compares the stored types with the four names.

### 2.2 Operator database

- Each operator has its own Postgres database for each PQS instance. Two PQS instances cannot share a database.
- The PQS role owns the database. No other role can connect, except the read role of the host.
- The host gets a read-only role on the operator database. The host serves from this role only.

### 2.3 Network

- The sidecar connects to the Ledger API of the participant and to the operator database.
- The host connects to the operator database with TLS. The host is the only remote peer.
- Do not open the PQS health port to a remote network. The helper binds it to `127.0.0.1`.

### 2.4 Trust

- Safety does not depend on the recovery source. Only liveness depends on it.
- Each blob binds to its contract ID. The ledger checks each disclosed contract at submission.
- The client checks the anchors of each answer: the template, the package, `guardianGovernance`, the namespace and the prefix.
- A client tries the next source when an answer fails a check.

### 2.5 Staleness

The PQS watermark moves only on matching transactions. An idle filtered stream does not move it.
Thus the age of the watermark is not a staleness signal. Use these two signals:

- Option A, on the host: the host checks for a PQS session on the operator database.
  The session has the application name `wormhole-disclosure-recovery-pqs`. Without a session, the host gives 503.
- Option B, on the operator side: a probe calls the PQS `/readyz` endpoint. On failure, the supervisor restarts PQS.

A stale row affects liveness only. The NTT flow service reads the contract on its own participant.
A stale contract ID gives `errCoreContractNotActive`, and the flow service tries the next source.

## 3. Runbook

The steps use these names. Replace them with your values.

| Name | Meaning |
| - | - |
| `pqs_recovery_a` | The database and the database role of one PQS instance. |
| `recovery_host_reader` | The read-only database role of the host. |
| `core-disclosure-reader` | The Ledger API user of PQS. |
| `$GG_PARTY` | The `gg` party ID, `guardianGovernance::1220<64 hex>`. |
| `$SYNCHRONIZER_ID` | The ID of the synchronizer that hosts `gg` on your participant. |

### 3.1 Prerequisites

1. Make sure that your participant hosts `gg`.
2. Make sure that your participant connects to exactly one synchronizer for `gg`.
3. Get Java 21.
4. Get Postgres 16 or later. The spike used Postgres 18.
5. Get `bash`, `curl`, `jq` and `psql` on the sidecar host.
6. Get the PQS jar of Section 3.14. Write down its SHA-256.

### 3.2 Ledger API user

1. Create a Ledger API user for PQS, for example `core-disclosure-reader`.
2. Grant the user the right `CanReadAs` for `$GG_PARTY`.
3. Do not grant other rights. Do not grant `CanActAs` or `ParticipantAdmin`.
4. Get the user rights from `GET /v2/users/core-disclosure-reader/rights`. Make sure that the list has one entry.

### 3.3 Database and database role

Create one database and one role for each PQS instance. Run as a Postgres administrator:

```sql
create role pqs_recovery_a login password '<secret>'
  nosuperuser nocreatedb nocreaterole noinherit;
create database pqs_recovery_a owner pqs_recovery_a;
revoke all on database pqs_recovery_a from public;
```

PQS does not need a superuser role. The owner role can create the PQS schema.
Do not use the database for other data.

### 3.4 Read role of the host

The host needs a read-only role on the operator database. Run as a Postgres administrator:

```sql
create role recovery_host_reader login password '<secret>'
  nosuperuser nocreatedb nocreaterole noinherit;
alter role recovery_host_reader set default_transaction_read_only = on;
alter role recovery_host_reader set statement_timeout = '5s';
grant connect on database pqs_recovery_a to recovery_host_reader;
```

Then run as `pqs_recovery_a`, before you start PQS:

```sql
grant usage on schema public to recovery_host_reader;
alter default privileges for role pqs_recovery_a in schema public
  grant select on tables to recovery_host_reader;
```

PQS creates more tables when new data arrives. The default privileges give the host read access to these tables.

The host session check of option A (Section 2.5) needs no other grant.
A role that is not a superuser can read `usename` and `application_name` of all sessions in `pg_stat_activity`.
The other columns of another role's sessions show as NULL.
The host runs this query, and gives 503 when the count is 0:

```sql
select count(*) from pg_stat_activity
where datname = current_database()
  and usename = 'pqs_recovery_a'
  and application_name = 'wormhole-disclosure-recovery-pqs';
```

### 3.5 Start PQS

Use the helper `canton/recovery/pqs_sidecar.sh`. It does these checks before it starts PQS:

- It checks each input.
- It refuses to start when an environment variable can override a fixed PQS flag.
  Examples: `PQS_CONFIG`, `PQS_PIPELINE_FILTER_*`, `JAVA_TOOL_OPTIONS`.
- It compares the SHA-256 of the PQS jar with `PQS_JAR_SHA256`.
- It checks the synchronizer (Section 3.7).
- It refuses a database that holds other contract types.

Set these environment variables:

| Variable | Value |
| - | - |
| `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, `PGPASSWORD` | The connection of the PQS role. Set `PGSSLMODE` for `psql` and `PQS_TARGET_POSTGRES_TLS_MODE` for PQS. |
| `PQS_JAR_PATH`, `PQS_JAR_SHA256` | The jar path and its SHA-256 (Section 3.14). |
| `GG_PARTY`, `SYNCHRONIZER_ID` | The `gg` party ID and the synchronizer ID. |
| `LEDGER_API_HOST`, `LEDGER_API_PORT` | The gRPC Ledger API of your participant. Set `PQS_SOURCE_LEDGER_TLS_CAFILE` for TLS. |
| `JSON_LEDGER_API_URL` | The JSON Ledger API: `https://<host>[:port]`, or `http://localhost[:port]`. |
| `JSON_LEDGER_API_TOKEN_FILE` | A file with one bearer token of the PQS user. The synchronizer check uses it. |
| `PQS_PIPELINE_OAUTH_ACCESSTOKEN` | A static token of the PQS user. |
| `PQS_PIPELINE_OAUTH_CLIENTID`, `PQS_PIPELINE_OAUTH_CLIENTSECRET`, `PQS_PIPELINE_OAUTH_ENDPOINT` | Client credentials, as an alternative to the static token. |
| `PQS_HEALTH_PORT` | The local port of the PQS health endpoint. |
| `PQS_JAVA_MAX_HEAP` | Optional. The default is `1g`. The spike measured 480 MiB peak at start. |
| `READYZ_TIMEOUT_SECONDS`, `GUARD_TIMEOUT_SECONDS` | Optional. From 10 to 600 seconds. The default is 120. |

Run the helper under a supervisor that restarts it, for example systemd or Kubernetes:

```sh
canton/recovery/pqs_sidecar.sh start
```

The helper starts this PQS command. The secrets go to PQS through its environment, not its command line:

```sh
java -Xmx1g -jar pqs.jar pipeline ledger postgres-document \
  --source-ledger-host "$LEDGER_API_HOST" \
  --source-ledger-port "$LEDGER_API_PORT" \
  --source-ledger-auth OAuth \
  --target-postgres-host "$PGHOST" \
  --target-postgres-port "$PGPORT" \
  --target-postgres-database "$PGDATABASE" \
  --target-postgres-username "$PGUSER" \
  --target-postgres-schema public \
  --target-postgres-appname wormhole-disclosure-recovery-pqs \
  --pipeline-filter-parties "$GG_PARTY" \
  --pipeline-filter-contracts "$FILTER" \
  --pipeline-filter-metadata "$FILTER" \
  --pipeline-ledger-start Latest \
  --health-address 127.0.0.1 \
  --health-port "$PQS_HEALTH_PORT"
```

`$FILTER` has the four dotted template names:

```
Wormhole.Core.State.CoreState | Wormhole.Core.State.EmitterRegistry |
Wormhole.Core.State.ReplayRootRegistry | Wormhole.Core.Replay.GuardianGovernanceReplayNode
```

Rules for the PQS flags:

- Use the dotted form `Module.Path.Template`. PQS refuses the colon form at start.
- Set `--pipeline-filter-metadata` equal to `--pipeline-filter-contracts`. Without it, PQS keeps no blob.
- Use `--pipeline-ledger-start Latest` on a new database. PQS then loads the active contracts at the ledger end.
  The recovery source needs no history.
- On a database with data, PQS continues from its last checkpoint. The start flag then has no effect.

When the helper gets `SIGTERM` or `SIGINT`, it stops PQS. It waits 30 seconds, then it sends `SIGKILL`.
When PQS stops, the helper stops with a non-zero status.

### 3.6 Filter guard

A typo in a template name removes that template with no error.
The filter has no package name, so a different package with the same module path also matches.
Thus the helper compares the stored types with the four names, with strict equality:

```sql
select coalesce(string_agg(template_fqn, ','
  order by template_fqn collate "C"), '')
from public.__contract_tpe;
```

The result must be exactly:

```
wormhole-core-bridge:Wormhole.Core.Replay:GuardianGovernanceReplayNode,
wormhole-core-bridge:Wormhole.Core.State:CoreState,
wormhole-core-bridge:Wormhole.Core.State:EmitterRegistry,
wormhole-core-bridge:Wormhole.Core.State:ReplayRootRegistry
```

(The helper compares one line, with no line breaks.)

- Before PQS starts, the helper reads an existing store. Other types stop the start.
- After `/readyz` is ready, the helper reads the types again. It tries again while the table is empty.
- A different list stops PQS at once, and the helper stops with a `SECURITY` message.
- A subset (a typo) and a superset (a wildcard) both fail.

The host runs the same comparison at its start and at each readiness probe.
For each row that it serves, the host also checks these values:

- `package_name` is `wormhole-core-bridge`.
- `creation_package_id` is a pinned core package ID.
- `gg` is in `signatories`.

### 3.7 Synchronizer check

PQS keeps no synchronizer ID. The host gets the synchronizer ID from the operator configuration.
Thus the helper checks the participant before PQS starts:

```sh
curl -H @header-file \
  "$JSON_LEDGER_API_URL/v2/state/connected-synchronizers?party=$GG_PARTY"
```

The response must have exactly one entry in `connectedSynchronizers`.
Its `synchronizerId` must be equal to `SYNCHRONIZER_ID`. Otherwise the helper does not start PQS.
The user with only `CanReadAs` for `gg` can read this endpoint.

Give the same `SYNCHRONIZER_ID` to the host. After a synchronizer change, do the steps of Section 3.11.

### 3.8 Readiness probe and restart (option B)

1. Configure a liveness probe that runs `canton/recovery/pqs_sidecar.sh check` every 30 seconds.
2. Set `PG*` and `PQS_HEALTH_PORT` for the probe.
3. Configure the supervisor to restart the sidecar after 3 failed probes.

The `check` subcommand does one `/readyz` request and one filter guard query.
It stops with status 0 only when these conditions are true:

- `/readyz` gives HTTP 200.
- `grpc_up`, `jdbc_connection_pool_up` and `stream_up` are `true`.
- The filter guard gives the four names.

### 3.9 Prune

Each consume archives one node and creates one node. Thus the archived rows grow with the consumes.
Remove them on a schedule:

1. Configure a scheduled job that runs `canton/recovery/pqs_sidecar.sh prune` once each day.
2. Set `PG*` and `PRUNE_RETENTION_HOURS` for the job. Use a value from 1 to 8760. A value of 168 keeps 7 days.

The `prune` subcommand does these steps:

1. It runs the filter guard. If the guard fails, it does not prune.
2. It gets the target offset from `nearest_offset(make_interval(hours => N))`.
3. It skips the prune when no transaction is older than the retention.
4. It skips the prune when the target is not below `latest_offset()`.
5. It skips the prune when the target is not above `pruned_offset()`.
6. It runs `prune_archived_to_offset(<target>)` with a statement timeout of 10 minutes.

`prune_archived_to_offset` removes archived rows only. The active rows stay.
The pruning boundary moves to the next checkpoint after the target.

### 3.10 Credential issue and rotation

The sidecar uses three credentials: the Ledger API token, the PQS role password and the host role password.

To issue the credentials:

1. Create the Ledger API user (Section 3.2). Issue a token for this user only.
2. Create the PQS role (Section 3.3) with a random password of 32 bytes or more.
3. Create the host role (Section 3.4) with a different random password.
4. Send the host role password to the host operator through a secret channel.
5. Keep each secret in a secret store. Do not put a secret on a command line.

To rotate the Ledger API token:

1. Issue a new token for the same user.
2. Write the new token to `JSON_LEDGER_API_TOKEN_FILE` and to the PQS credential variable.
3. Restart the sidecar.
4. Revoke the old token at its expiry.

With client credentials, PQS gets new tokens itself. Rotate the client secret with steps 1 to 3.

To rotate the PQS role password:

1. Run `alter role pqs_recovery_a password '<new secret>'`.
2. Set the new password in `PGPASSWORD`.
3. Restart the sidecar.

To rotate the host role password:

1. Run `alter role recovery_host_reader password '<new secret>'`.
2. Send the new password to the host operator.
3. The host operator restarts its pool with the new password.

A rotation of the host role password stops the host reads until step 3 is complete.
For a rotation with no gap, create a second host role with the same grants. Then remove the old role.

### 3.11 Two sidecars at the same time

Use two sidecars to replace a sidecar, to move a database, or after a synchronizer change.

1. Create a second database and role (Section 3.3), for example `pqs_recovery_b`.
2. Do the grants of Section 3.4 for the same host role on `pqs_recovery_b`.
3. Start the second sidecar with a different `PQS_HEALTH_PORT` and `PGDATABASE=pqs_recovery_b`.
4. Wait until `pqs_sidecar.sh check` gives status 0 for the second sidecar.
5. Tell the host operator to add `pqs_recovery_b` as a source.
6. Make sure that the host serves from `pqs_recovery_b`.
7. Tell the host operator to remove `pqs_recovery_a`.
8. Decommission the first sidecar (Section 3.12).

Each PQS instance must have its own database. A second PQS in another schema of the same database fails at start.
Two operators can run sidecars at the same time. Each operator has its own database and its own host role.
One honest and complete operator is enough for liveness.

### 3.12 Decommission

1. Tell the host operator to remove the source.
2. Stop the sidecar.
3. Remove the probe and the prune job.
4. Revoke the token of the Ledger API user. Remove the user if no other service uses it.
5. Run `drop database pqs_recovery_a`.
6. Run `drop role pqs_recovery_a`.
7. Drop the host role if no other database uses it.

### 3.13 Monitor

| Signal | Alert condition |
| - | - |
| Exit status of the sidecar | The sidecar restarts more than 3 times in 1 hour. |
| A `SECURITY` line in the log of the sidecar | One line. Stop the sidecar and examine the filter. |
| Exit status of `pqs_sidecar.sh check` | 3 failures one after the other. |
| Exit status of `pqs_sidecar.sh prune` | One failure. |
| Size of the operator database | The size increases by more than 10 % in 1 day. |

### 3.14 PQS version pin

These PQS items are an interface between the sidecar and the host: the tables, the `active()` function, the `payload` encoding.
Thus all operators and the host use one PQS version.

- The pin is the PQS version of Daml SDK 3.7.3, the SDK of the core package.
- The dpm manifest of SDK 3.7.3 (`~/.dpm/cache/sdk/open-source/3.7.3.yaml`) lists the component `scribe` at version 3.7.2.
- Run `dpm install 3.7.3`. dpm puts the jar at `~/.dpm/cache/components/scribe/3.7.2/pqs.jar`.
- The SHA-256 of the cached jar on the reference machine is `d2799203bc1a63648393aa0e59571266e8e72cb75a2559fc072d4bb1273258ce`.
  Compare your copy with this value. If the values are different, stop, and tell the host operator.

To change the pin:

1. Change the SDK of the core package, or read a new PQS version.
2. Run the golden contract test of the host against a store of the new version.
3. Update this section and the value of `PQS_JAR_SHA256` for all operators.

## 4. Open items

- Capacity with many NTT tries and real namespace lengths (Section 1.5).
- A scale test of the covering-node query on a trie with splits. LocalNet has no split trie.
- `creation_package_id` against `package_id` after a core package upgrade.
- A disclosed-contract submission with a blob from PQS. The spike showed that the bytes are equal to the Ledger API blob.
- The host route prefix, the host name and the rate limits.

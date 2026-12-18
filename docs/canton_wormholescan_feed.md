# Canton Feed for Wormholescan

Wormholescan shows Canton transfers. Canton transactions are private, and only the participants that host `guardianGovernance` (`gg`) see the Wormhole contracts. A guardian operator can give Wormholescan this view with a PQS (Participant Query Store) feed. PQS is a component of Digital Asset. It reads the participant and writes into a Postgres database.

The feed uses no `guardiand` code and no Daml change. The operator runs PQS and one script, `canton/indexing/pqs_feed.sh`.

## 1. Security properties

| Property | How the feed gets it |
| - | - |
| Read access to `gg` only | The PQS ledger user has exactly the right `CanReadAs(gg)`. `pqs_feed.sh start` reads the rights of this user. It stops when the rights are different. |
| The guardian accepts no connection from Wormholescan | PQS and the heartbeat connect out to the Wormholescan Postgres. The feed opens no port to the internet. The PQS health port is for local probes. |
| The feed is separate from the guardian | PQS runs as its own process. When it stops, `guardiand` and the watcher continue. Only Wormholescan data becomes old. |
| One stream of participant load | PQS reads one update stream, the same as the watcher. Wormholescan queries go to its own database. |
| The feed holds only Wormhole data | The PQS filter is the `Emitter`, `CoreState` and `NttManager` templates of `gg`, without created-event blobs. |
| A TLS connection to Wormholescan | PQS and `psql` use TLS mode `verify-full` with the CA certificate from Wormholescan. Each feed has its own database roles. |
| Fixed PQS flags | `pqs_feed.sh start` sets every filter and source flag. It stops when an environment variable can override a flag (`PQS_*`, `JAVA_TOOL_OPTIONS`). It checks the SHA-256 of the PQS jar. |

The data in the feed is the data that Wormholescan shows. The trust in the feed is the trust in one guardian, as for any single source. Wormholescan compares the Canton messages in the feed with the VAAs from the guardian network.

## 2. What Wormholescan gives the operator

Wormholescan owns the Postgres database, its roles and its backups. For each feed it gives:

1. A feed id, for example `guardian-0`.
2. The host, the port and the database name.
3. The CA certificate of the database.
4. A PQS role, for example `pqs_writer_guardian_0`, that owns the PQS schema of the feed, and its password.
5. A heartbeat role, for example `pqs_heartbeat_guardian_0`, and its password.

Wormholescan creates the heartbeat table one time:

```sql
CREATE TABLE canton_pqs_heartbeat (
  feed_id text PRIMARY KEY,
  readyz_ok boolean NOT NULL,
  participant_ledger_end_offset bigint,
  written_at timestamptz NOT NULL
);
ALTER TABLE canton_pqs_heartbeat ENABLE ROW LEVEL SECURITY;
```

For each feed, Wormholescan gives the heartbeat role access to its own row only:

```sql
GRANT SELECT, INSERT, UPDATE ON canton_pqs_heartbeat TO pqs_heartbeat_guardian_0;
CREATE POLICY own_feed_guardian_0 ON canton_pqs_heartbeat TO pqs_heartbeat_guardian_0
  USING (feed_id = 'guardian-0') WITH CHECK (feed_id = 'guardian-0');
```

To stop a feed, Wormholescan removes its roles.

## 3. Set up the feed

Prerequisites: Java 21, `curl`, `jq`, `psql`, and the PQS jar of Daml SDK 3.7.2 with its SHA-256.

1. Create a ledger user on the participant that hosts `gg`, for example `wormholescan-feed`.
2. Give the user the right `CanReadAs(gg)`. Give it no other right.
3. Give the user a credential: an access token file, or OAuth2 client credentials.
4. Put the two database passwords in two files that only the feed user can read.
5. Put the CA certificate from Wormholescan in a file.
6. Set the inputs of `pqs_feed.sh` (table below).
7. Run `pqs_feed.sh start` as a service with a restart policy.
8. Run `pqs_feed.sh heartbeat` every 30 seconds, for example with a systemd timer.

| Input | Value |
| - | - |
| `PQS_JAR_PATH`, `PQS_JAR_SHA256` | The PQS jar and its SHA-256 |
| `GG_PARTY` | The `guardianGovernance` party id |
| `LEDGER_API_HOST`, `LEDGER_API_PORT` | The gRPC Ledger API of the participant |
| `JSON_LEDGER_API_URL` | The JSON Ledger API of the participant: an https URL, or http on `localhost` |
| `LEDGER_ACCESS_TOKEN_FILE` | The access token file of the ledger user |
| `PQS_OAUTH_TOKEN_ENDPOINT`, `PQS_OAUTH_CLIENT_ID`, `PQS_OAUTH_CLIENT_SECRET_FILE` | Client credentials of the ledger user, in place of the token file. PQS gets new tokens. |
| `PQS_HEALTH_PORT` | The local health port of PQS |
| `FEED_ID` | The feed id from Wormholescan |
| `WHSCAN_PGHOST`, `WHSCAN_PGPORT`, `WHSCAN_PGDATABASE`, `WHSCAN_PGSSLROOTCERT` | The Wormholescan database and its CA certificate |
| `WHSCAN_PQS_PGUSER`, `WHSCAN_PQS_PGPASSWORD_FILE` | The PQS role and its password file |
| `WHSCAN_HEARTBEAT_PGUSER`, `WHSCAN_HEARTBEAT_PGPASSWORD_FILE` | The heartbeat role and its password file |

Use one credential for PQS and for the script. Then the user that the script checks is the user that PQS reads as.

## 4. Monitor the feed

- `pqs_feed.sh heartbeat` exits 1 when PQS is not ready, or when it cannot read the participant ledger end. It writes the row before it exits.
- Wormholescan monitors the age of the heartbeat row. It also compares the Canton messages in the feed with the VAAs from the guardian network.
- A restart of PQS continues from the last offset in the database.

## 5. Participant pruning

PQS reads the update stream from the start of the ledger. A pruned participant cannot give the history before the pruning offset. Start the feed before you prune, or prune only offsets that the feed already read.

# Canton Feed for Wormholescan

<!-- cspell:ignore CAFILE PGDATABASE PGHOST PGPASSWORD PGPORT PGSSLROOTCERT PGUSER WHSCAN timestamptz -->

Wormholescan shows Canton transfers. Canton transactions are private, and only the participants that host `guardianGovernance` (`gg`) see the Wormhole contracts. A guardian operator can give Wormholescan this view with a PQS (Participant Query Store) feed. PQS is a component of Digital Asset. It reads the participant and writes into a Postgres database.

The feed uses no `guardiand` code and no Daml change. The operator runs PQS and one script, `canton/indexing/pqs_feed.sh`.

## 1. Security properties

| Property | How the feed gets it |
| - | - |
| Read access to `gg` only | The PQS ledger user has exactly the right `CanReadAs(gg)`. `pqs_feed.sh start` reads the rights of this user. It stops when the rights are different. |
| The guardian accepts no connection from Wormholescan | PQS and the heartbeat connect out to the Wormholescan Postgres. The feed opens no port to the internet. The PQS health port is for local probes. |
| The feed is separate from the guardian | PQS runs as its own process. When it stops, `guardiand` and the watcher continue. Only Wormholescan data becomes old. |
| A fault in the feed reaches no other guardian credential | PQS and the heartbeat run in their own container or virtual machine, with only the secrets of the feed (Section 3). A compromised Wormholescan controls the Postgres server that PQS and `psql` connect to, so a fault in their database clients must not reach `guardiand` or its keys. |
| The guardian does not wait for the feed | The guardian prunes its participant on its own schedule (operations guide section 8.1). The feed never delays pruning (Section 5). |
| One stream of participant load | PQS reads one update stream, the same as the watcher. Wormholescan queries go to its own database. |
| The feed holds only Wormhole data | The PQS filter is the `Emitter`, `CoreState` and `NttManager` templates of `gg`, without created-event blobs. |
| A TLS connection to Wormholescan | PQS and `psql` use TLS mode `verify-full` with the CA certificate from Wormholescan. Each feed has its own database roles. |
| A TLS connection to the participant | PQS sends the ledger token with each gRPC call. `pqs_feed.sh start` requires `LEDGER_API_CAFILE` unless the Ledger API is on the same host (`localhost` or `127.0.0.1`), and takes a client certificate for mutual TLS. The JSON Ledger API is `https`, or `http` on `localhost`. |
| Fixed PQS flags | `pqs_feed.sh start` sets every filter and source flag. It stops when an environment variable can override a flag (`PQS_*`, `JAVA_TOOL_OPTIONS`). It checks the SHA-256 of the PQS jar. |

The data in the feed is the data that Wormholescan shows. The trust in the feed is the trust in one guardian, as for any single source. Wormholescan compares the Canton messages in the feed with the VAAs from the guardian network.

## 2. What Wormholescan gives the operator

Wormholescan owns the Postgres databases, their roles and their backups. For each feed it gives:

1. A feed id, for example `guardian-0`.
2. The host, the port and the name of the feed database. Each feed has its own database.
3. The CA certificate of the database.
4. A feed schema, for example `feed_guardian_0`, and a PQS role, for example `pqs_writer_guardian_0`, that owns it, and its password.
5. A heartbeat role, for example `pqs_heartbeat_guardian_0`, and its password.

PQS writes its tables into the feed schema. It does not start in a schema that holds other tables, so the feed schema holds only the tables of PQS, and it is never `public`.
PQS 3.7.2 also keeps one feed schema per database: it creates its types only if no schema of the database has them, so a second feed schema in the same database does not start. `pqs_feed.sh start` refuses such a database.

```sql
CREATE DATABASE canton_feed_guardian_0;
-- In canton_feed_guardian_0:
CREATE ROLE pqs_writer_guardian_0 LOGIN PASSWORD '<password>';
CREATE SCHEMA feed_guardian_0 AUTHORIZATION pqs_writer_guardian_0;
```

The Wormholescan services read the feed with a role of their own that can only read. PQS creates new tables while it runs, so the grant covers future tables:

```sql
CREATE ROLE whscan_feed_reader LOGIN PASSWORD '<password>';
GRANT USAGE ON SCHEMA feed_guardian_0 TO whscan_feed_reader;
ALTER DEFAULT PRIVILEGES FOR ROLE pqs_writer_guardian_0 IN SCHEMA feed_guardian_0 GRANT SELECT ON TABLES TO whscan_feed_reader;
```

Wormholescan creates the heartbeat table in each feed database, outside the feed schema:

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

1. Make a container or virtual machine for the feed, with its own OS user:
   - Do not run the feed in the container, the virtual machine or as the OS user of `guardiand node`, the disclosure service, the registry API or the participant.
   - Put only the secrets of the feed in it: the ledger credential of step 3, the two database passwords and the CA certificates. No guardian key, and no credential of another ledger user.
   - Allow only outbound connections: to the Ledger API and the JSON Ledger API of the participant (operations guide section 3.5), and to the Wormholescan database. The PQS health port listens on `127.0.0.1`. Do not publish it.
2. Create a ledger user on the participant that hosts `gg`, for example `wormholescan-feed`.
3. Give the user the right `CanReadAs(gg)`. Give it no other right.
4. Give the user a credential: OAuth2 client credentials, or an access token file. PQS renews the tokens of client credentials. It cannot renew a token from a file (Section 3.1).
5. Put the two database passwords in two files that only the feed user can read.
6. Put the CA certificate from Wormholescan in a file.
7. Set the inputs of `pqs_feed.sh` (table below).
8. Run `pqs_feed.sh start` as a service that restarts after each exit, also after a successful exit (systemd: `Restart=always`).
9. Run `pqs_feed.sh heartbeat` every 30 seconds, for example with a systemd timer.

| Input | Value |
| - | - |
| `PQS_JAR_PATH`, `PQS_JAR_SHA256` | The PQS jar and its SHA-256 |
| `GG_PARTY` | The `guardianGovernance` party id |
| `LEDGER_API_HOST`, `LEDGER_API_PORT` | The gRPC Ledger API of the participant |
| `LEDGER_API_CAFILE` | The CA bundle of the gRPC Ledger API certificate. Required unless `LEDGER_API_HOST` is `localhost` or `127.0.0.1`. |
| `LEDGER_API_CLIENT_CERT_FILE`, `LEDGER_API_CLIENT_KEY_FILE` | Optional. Client certificate and key for mutual TLS to the gRPC Ledger API. Both or none. |
| `JSON_LEDGER_API_URL` | The JSON Ledger API of the participant: an https URL, or http on `localhost` |
| `JSON_LEDGER_API_CAFILE` | Optional. The CA bundle of an https `JSON_LEDGER_API_URL`, in place of the system roots. |
| `LEDGER_ACCESS_TOKEN_FILE` | The access token file of the ledger user (Section 3.1) |
| `PQS_OAUTH_TOKEN_ENDPOINT`, `PQS_OAUTH_CLIENT_ID`, `PQS_OAUTH_CLIENT_SECRET_FILE` | Client credentials of the ledger user, in place of the token file. PQS gets new tokens. |
| `PQS_OAUTH_CAFILE` | Optional. The CA bundle of the token endpoint, in place of the system roots. |
| `PQS_OAUTH_SCOPE` | Optional. The scope that PQS requests. The default of PQS is `daml_ledger_api`. `None` requests no scope. |
| `PQS_HEALTH_PORT` | The local health port of PQS |
| `FEED_ID` | The feed id from Wormholescan |
| `WHSCAN_PGHOST`, `WHSCAN_PGPORT`, `WHSCAN_PGDATABASE`, `WHSCAN_PGSSLROOTCERT` | The feed database from Wormholescan and its CA certificate |
| `WHSCAN_PQS_PGUSER`, `WHSCAN_PQS_PGPASSWORD_FILE` | The PQS role and its password file |
| `WHSCAN_PQS_SCHEMA` | The feed schema from Wormholescan. Not `public`. |
| `WHSCAN_HEARTBEAT_PGUSER`, `WHSCAN_HEARTBEAT_PGPASSWORD_FILE` | The heartbeat role and its password file |

Use one credential for PQS and for the script. Then the user that the script checks is the user that PQS reads as.

### 3.1 Token file

PQS reads a token from `LEDGER_ACCESS_TOKEN_FILE` one time, at its start. After the token expires, the ledger calls of PQS fail, and the feed stops while PQS still runs. Thus:

- `pqs_feed.sh start` reads the `exp` claim of a JWT. It refuses a token that expires in less than 10 minutes.
- PQS stops 5 minutes before the expiry, and `start` exits 124. The service restarts it, and `start` reads the file again.
- Renew the token in the file before then, for example with a job of your identity provider. A token that the file still holds after it expires stops the feed: each start refuses it.
- A token without an `exp` claim (an opaque token) gets no time limit.

Prefer client credentials. Then PQS gets new tokens itself.

### 3.2 A node from `./guardian`

`./guardian up` makes a login for the feed. On a node that already runs, run `./guardian up` one time to add it. `<STATE_DIR>` is the setting in `guardian.conf`.

| Item | Value |
| - | - |
| Ledger user id for step 2 | The content of `<STATE_DIR>/secrets/wormholescan-feed-user` |
| `PQS_OAUTH_CLIENT_ID` | `wormholescan-feed` |
| `PQS_OAUTH_CLIENT_SECRET_FILE` | A copy of `<STATE_DIR>/secrets/wormholescan-feed-client-secret` that only the feed user can read |
| `PQS_OAUTH_TOKEN_ENDPOINT` | `https://127.0.0.1:<GATEWAY_LOGIN_PORT>/realms/canton/protocol/openid-connect/token` |
| `PQS_OAUTH_CAFILE`, `LEDGER_API_CAFILE` | `<STATE_DIR>/tls/tls.crt` |
| `PQS_OAUTH_SCOPE` | `None` |
| `LEDGER_API_HOST`, `LEDGER_API_PORT` | `127.0.0.1` and `<GATEWAY_LEDGER_PORT>` |
| `JSON_LEDGER_API_URL` | `http://127.0.0.1:<JSON_API_PORT>` |

The JSON Ledger API of this node listens only on `127.0.0.1`. Thus the feed must run on the same server, with its own OS user.

## 4. Monitor the feed

- `pqs_feed.sh heartbeat` exits 1 when PQS is not ready, or when it cannot read the participant ledger end. It writes the row before it exits.
- Wormholescan monitors the age of the heartbeat row. It also compares the Canton messages in the feed with the VAAs from the guardian network.
- A restart of PQS continues from the last offset in the feed schema.
- `pqs_feed.sh start` exits 3 on a history gap (Section 5). A restart cannot clear it. Alert on this exit code.

## 5. Participant pruning

The guardian prunes its participant on its own schedule, with the retention of operations guide section 8.1. The feed does not change this schedule, and the guardian does not wait for Wormholescan.

- In a new feed schema, PQS starts from the oldest offset of the participant, not from the start of the ledger. Thus a new feed has only the history that the participant still keeps at its start.
- After a stop, PQS continues from the end of the feed schema. If the participant pruned past that end, PQS cannot continue: the updates between are gone.
- `pqs_feed.sh start` compares the end of the feed schema with the pruned offset of the participant before it starts PQS. On a gap, it writes the two offsets and exits 3.
- PQS moves the end of the feed schema only on `gg` transactions. Thus a gap can also follow a quiet period with no Wormhole transaction. The script cannot tell the two cases apart.
- To continue after a gap, Wormholescan gives the feed a new database with a feed schema and the heartbeat table (Section 2), and the operator sets `WHSCAN_PGDATABASE` to it. PQS starts there from the oldest offset. The old database keeps the history before the gap.

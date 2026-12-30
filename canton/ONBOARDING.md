# Guardian onboarding to Canton MainNet

This guide is for Wormhole guardian operators. It lists everything you need to run a Canton validator for the Wormhole integration, where each item comes from, and how to set it up.

This guide uses the public Canton docs and the Wormhole `integration/canton` branch as of 2026-11-30. On that date DevNet ran Splice 0.10.3, TestNet 0.10.2 and MainNet 0.10.1. The guardian owner keys are ML-DSA-65, which needs Canton 3.7.7 (Splice 0.10.6) or later on your participant and on the global synchronizer. Check the linked Canton pages for the current version before you deploy. Items marked **TBD** are not set yet. Wormhole Labs owns them, and [Open items](#open-items) lists them.

**The short path.** To run the node on one Linux server with Docker, follow [`guardian/RUNBOOK.md`](guardian/RUNBOOK.md). Its six commands do steps 4 to 11 of this guide and write the `guardiand` settings of step 12. Use this guide for a Kubernetes deployment, for a cloud KMS and for the reasons behind each step.

This guide gets you from nothing to a running node and watcher. The procedures you follow afterwards (package upgrades, key rotation, adding a guardian, fee withdrawals) are in the guardian operations runbook, [`docs/canton_guardian_operations.md`](../docs/canton_guardian_operations.md). Section numbers in this guide that start with "runbook" refer to it.

## What you will run

Each guardian runs one Canton **validator node** per network. A validator node is three things:

- a **participant**, the Canton node that stores and validates contracts;
- a **validator app**, which onboards the node, runs its wallet and buys traffic;
- a **PostgreSQL** database, which you provide.

Your existing `guardiand` connects to your own participant's Ledger API and reads Wormhole messages from it. The watcher is read-only: it never submits to Canton.

Your participant also hosts the guardian parties, which every guardian hosts:

| Party | Role |
|---|---|
| `guardianGovernance` | Signs every bridge contract. `guardiand` reads the ledger as this party. |
| `feeCustody` | Receives the message fees. It co-signs the core bridge state, so its hosts confirm every publish. |
| `nttCustody` | Co-signs every NTT deployment, and owns the locked reserves of the deployments the guardians administer. |
| `onboardingFeeAdmin` | Sets the two onboarding fees: the emitter registration fee and the replay root claim fee. It holds no funds and does not sign genesis. |

The four parties are in one key namespace and always have the same hosts, the same confirmation threshold and the same owner keys.

Your node re-executes and confirms every Wormhole publish on Canton before your `guardiand` can observe it. This is why each guardian needs its own node: `guardiand` signs whatever its participant reports.

The bridge contracts have no operator: none of them is signed, controlled or observed by a Wormhole Labs party. Wormhole Labs' part is the deployment work. It uploads the packages and offers the genesis of the bridge, and the guardians accept that offer in a signing ceremony (step 11). The only role it keeps afterwards is setting the two onboarding fees, within a fixed cap, and the guardians can replace it in that role. The bridge keeps working if the Wormhole Labs node is offline.

## Process at a glance

| Stage | Setup steps | Who acts | Typical wait |
|---|---|---|---|
| IntellectEU requests a validator allocation for the guardian | 1 | Wormhole Labs, IntellectEU | Issued on Mondays |
| Provision a static egress IP and send it to Wormhole Labs | 2 | Guardian | — |
| Super Validators (SVs) add the IP to their allowlists | 3 | SVs | 2–7 days |
| Prepare the database, cluster, OIDC provider and config | 4–6 | Guardian | — |
| Receive the onboarding secret and deploy within 48 hours | 7 | Wormhole Labs, then guardian | — |
| Back up node identities, configure traffic | 8 | Guardian | — |
| Take part in the party setup ceremony | 9 | All guardians | — |
| Vet the Wormhole packages | 10 | Every guardian | — |
| Sign the genesis acceptance | 11 | All guardians | — |
| Start the Canton watcher | 12 | Guardian | — |

You can go straight to MainNet; running on TestNet first is not required.

The same steps apply to DevNet and TestNet, with three differences:

- DevNet needs no validator allocation.
- On DevNet you can generate the onboarding secret yourself (it is then valid for 1 hour, not 48).
- DevNet and TestNet are reset roughly every 3 months. A reset deletes the node and changes its identity, so you redeploy from step 5, take a new identities backup, and the guardians repeat steps 9 to 11.

### Coordination

Wormhole Labs is the coordinator for steps 9 to 11. It builds the transactions, collects the signatures and submits the result. It holds no owner key and cannot sign for your participant, so it cannot change what you signed.

Step 9 starts only when every guardian has finished step 8 and reported its participant ID and owner public key. Wormhole Labs tracks this and announces the ceremony date, outside any freeze window. The channel for these exchanges, and how each side authenticates what it receives, is an [open item](#open-items).

## Everything you need

### Provided to you

| Item | Source | Notes |
|---|---|---|
| Validator allocation | IntellectEU, requested through Wormhole Labs | Required for MainNet. |
| `SPONSOR_SV_URL` | IntellectEU, the sponsoring SV | URL of the sponsor's SV app, of the form `https://sv.sv-1.global.canton.network.<sponsor>`. It starts with `sv.`, not `scan.`. Wormhole Labs will share the exact URL. |
| `ONBOARDING_SECRET` | IntellectEU, requested through Wormhole Labs | One-time use. Expires 48 hours after it is issued. |
| `TRUSTED_SCAN_URL` | Canton Foundation | Seed URL for network discovery, for example `https://scan.sv-1.global.canton.network.sync.global`. |
| `CHART_VERSION` and release bundle | [Splice releases](https://github.com/digital-asset/decentralized-canton-sync/releases) | Use the version MainNet is running, which can be older than the newest release. The MainNet tab of the Canton docs shows it. |
| UI config values | [Foundation configs repo](https://github.com/global-synchronizer-foundation/configs/blob/main/configs/ui-config-values.yaml) | Merged into your validator values file. |
| Wormhole DARs, release commit and package IDs | Wormhole Labs | `wormhole-core`, `ntt`, `wormhole-genesis` and `token-cip0056`. The package IDs are the same for every guardian and change with each version. |
| `guardiand` release | Wormhole Labs | The approved `wormhole-core` package IDs are compiled into `guardiand`. Use a release that lists the package ID you vet. |
| Party IDs of `guardianGovernance`, `feeCustody`, `nttCustody` and `onboardingFeeAdmin` | Wormhole Labs | Exist only after the setup ceremony in step 9. |
| Genesis parameter file | Wormhole Labs, as genesis coordinator | The agreed parameters you compare the genesis offer against in step 11. |

### You provision

| Item | Requirement |
|---|---|
| Kubernetes cluster | Version 1.27 or newer, with admin access to create namespaces. `kubectl` 1.26.1+ and `helm` 3.11.1+ (3.17+ recommended) on your workstation. Canton also offers a Docker Compose deployment, but it does not support an external KMS, so this guide covers Kubernetes only. |
| Compute | The Canton docs give about 2 CPU and 8 GB RAM for a low-activity participant and validator app together. The Helm charts request more by default: 2 CPU and 16 Gi for the participant, 1 CPU and 4 Gi for the validator app. Size your nodes for the defaults or override `resources` (step 6). |
| PostgreSQL | An instance outside the Splice charts, for example a managed database, in the same region and zone as the cluster. About 2 CPU, 4 GB RAM and 10 GB disk to start. The participant keeps all history (step 6), so let the disk grow. The bundled `splice-postgres` chart has been unsupported since 2026-11-12; do not use it. |
| Storage class | A storage class for the validator app's volume. The chart default, `standard-rwo`, exists only on GKE. |
| Static egress IP | At least one per network; the SVs accept up to three. All traffic from the node to the SVs must leave from an allowlisted IP. |
| Outbound access | Port 443 to all SVs, to your OIDC provider and to `ghcr.io` for the charts and images. The Canton network needs no inbound access to your node. |
| OIDC provider | Auth0, Keycloak or Okta. Must support the client-credentials and authorization-code flows and sign tokens with RS256. |
| Hostname and ingress | A domain for the wallet and name-service web UIs, for example `wallet.validator.<your-hostname>`. Only your own operators use them, so the ingress can stay on a private network or behind a VPN. |
| TLS endpoint for the Ledger API | A private gRPC endpoint with TLS in front of the participant's Ledger API, for `guardiand` (step 12). Its certificate must chain to a CA in the trust store of the `guardiand` host. |
| Participant key storage | Plan for an external KMS (AWS or GCP). Whether MainNet requires one is **TBD**. Do not deploy your MainNet node until Wormhole Labs gives this rule. Canton does not support moving an existing participant to a KMS: the only path is a fresh node with a new identity, which after step 9 means a new hosting ceremony. |
| Namespace owner key | An ML-DSA-65 key (FIPS 204, pure mode, empty context) held in your HSM, KMS or offline signer. It is separate from your guardian signing key and from the participant's keys. Runbook Section 5.1 gives the custody options. |
| Canton Coin (CC) for traffic | **TBD** whether you fund this or Wormhole Labs tops up your node. Your node sends a confirmation for every Wormhole publish on Canton, and each confirmation uses traffic, so the cost rises with message volume. A node without traffic cannot confirm and counts as offline. |

### You choose

| Item | Rule |
|---|---|
| `YOUR_VALIDATOR_PARTY_HINT` | Name of your operator party. Format: `<organization>-<function>-<enumerator>`, for example `acme-guardian-1`. |
| `YOUR_VALIDATOR_NODE_NAME` | Name shown on the network. Usually the same as the party hint. |
| `YOUR_NODE_IDENTIFIER` | Participant identity name. Set as `nodeIdentifier` in the validator values. From Splice 0.11.0 the participant values need the same name. |
| `YOUR_CONTACT_POINT` | Slack handle or email other operators can use to reach you. Publicly visible; may be empty. |

## Setup

Canton reference for steps 1 to 8: [Kubernetes-based validator deployment](https://docs.canton.network/global-synchronizer/deployment/validator-kubernetes). That page still installs the bundled Postgres chart; follow this guide for the database instead.

### 1. Validator allocation

You do not apply to the Canton Foundation. IntellectEU onboards the guardians and requests one allocation for each. The Foundation issues allocations on Mondays. Wormhole Labs tells you when yours is ready.

### 2. Static egress IP

1. Reserve a static public IP for the cluster's outbound traffic, typically on a NAT gateway.
2. Confirm it from inside the cluster:

   ```bash
   curl -sSL http://checkip.amazonaws.com
   ```

3. Send the IP to Wormhole Labs as soon as you have it, stating which network it is for. The application does not need it, but allowlisting takes 2–7 days, so an early IP shortens the wait.

Do not release the IP afterwards. A new address means another allowlisting round.

### 3. Verify the allowlist

Once the SVs have adopted the allowlist, run both checks from inside the cluster. They need `jq` and `grpcurl`.

Scan endpoints:

```bash
(set -o pipefail
CURL='curl -fsS -m 5 --connect-timeout 5'
for url in $($CURL https://scan.sv-1.global.canton.network.sync.global/api/scan/v0/scans | jq -r '.scans[].scans[].publicUrl'); do
  echo -n "$url: "
  $CURL "$url"/api/scan/version | jq -r '.version'
done)
```

Sequencer endpoints:

```bash
(set -o pipefail
for url in $(curl -fsS -m 5 --connect-timeout 5 https://scan.sv-1.global.canton.network.sync.global/api/scan/v0/dso-sequencers | jq -r '.domainSequencers[].sequencers[].url | sub("https://"; "")'); do
  echo -n "$url: "
  grpcurl --max-time 10 "$url":443 grpc.health.v1.Health/Check
done)
```

A version number or `"status": "SERVING"` means that SV has allowlisted you. A timeout means it has not yet. The node needs more than one third of the SVs to be reachable, in each of the two lists.

### 4. OIDC provider

Create the following in your provider. Canton reference: [OIDC provider requirements](https://docs.canton.network/global-synchronizer/deployment/validator-kubernetes#oidc-provider-requirements).

| Value | What to create |
|---|---|
| `OIDC_AUTHORITY_URL` | The provider's base URL. It must serve `/.well-known/openid-configuration`. |
| `VALIDATOR_CLIENT_ID`, `VALIDATOR_CLIENT_SECRET` | A machine-to-machine client for the validator app, authorized for the Ledger API audience. |
| `WALLET_UI_CLIENT_ID`, `CNS_UI_CLIENT_ID` | Two web-app clients for the UIs. Allow the callback URLs `https://wallet.validator.<your-hostname>` and `https://cns.validator.<your-hostname>`. |
| `OPERATOR_WALLET_USER_ID` | A user who will log in to the wallet as the operator. Use the full ID, for example `auth0\|43b68e1e4978b000cefba352`. |
| `OIDC_AUTHORITY_LEDGER_API_AUDIENCE` | Audience for the Ledger API. The participant rejects a token whose `aud` claim differs from it. Start with `https://canton.network.global`; move to a dedicated value per network once the node works. |
| `OIDC_AUTHORITY_VALIDATOR_AUDIENCE` | Audience for the validator app API. |
| Watcher client ID and secret | A second machine-to-machine client, authorized for the Ledger API audience and used only by `guardiand` (step 12). |

Two values differ between providers. Read both from your provider instead of guessing them:

- **JWKS URL.** Take `jwks_uri` from the discovery document. Auth0 serves it at `/.well-known/jwks.json`, Keycloak at `/protocol/openid-connect/certs`.
- **`sub` claim of a client.** Request a client-credentials token and read its `sub` claim. Auth0 uses `<client-id>@clients`; Keycloak uses the ID of the client's service account.

Splice 0.10.3 adds authentication for the participant's Admin API. It is opt-in until 0.11.0 and on by default from then, and it needs extra setup in the provider. Configure it now: [Configuring authentication](https://docs.canton.network/global-synchronizer/deployment/validator-kubernetes#configuring-authentication). The Admin API is where topology is signed for your participant (steps 9 and 10), so do not leave it open inside the cluster.

### 5. Prepare the database and the cluster

1. Create the PostgreSQL instance with the user `cnadmin`. Canton reference: [PostgreSQL outside the Splice charts](https://docs.canton.network/global-synchronizer/production-operations/validator-postgres-migration).

2. Download and extract the release bundle for the network's version:

   ```bash
   tar xzvf ${CHART_VERSION}_splice-node.tar.gz
   ```

3. Create the namespace. The charts assume one validator per namespace.

   ```bash
   kubectl create ns validator
   ```

4. Create the database password secret:

   ```bash
   kubectl create --namespace validator secret generic postgres-secrets \
       "--from-literal=postgresPassword=${POSTGRES_PASSWORD}"
   ```

5. Create the authentication secrets:

   ```bash
   kubectl create --namespace validator secret generic splice-app-validator-ledger-api-auth \
       "--from-literal=ledger-api-user=${VALIDATOR_CLIENT_SUB}" \
       "--from-literal=url=${OIDC_AUTHORITY_URL}/.well-known/openid-configuration" \
       "--from-literal=client-id=${VALIDATOR_CLIENT_ID}" \
       "--from-literal=client-secret=${VALIDATOR_CLIENT_SECRET}" \
       "--from-literal=audience=${OIDC_AUTHORITY_LEDGER_API_AUDIENCE}"

   kubectl create --namespace validator secret generic splice-app-wallet-ui-auth \
       "--from-literal=url=${OIDC_AUTHORITY_URL}" \
       "--from-literal=client-id=${WALLET_UI_CLIENT_ID}"

   kubectl create --namespace validator secret generic splice-app-cns-ui-auth \
       "--from-literal=url=${OIDC_AUTHORITY_URL}" \
       "--from-literal=client-id=${CNS_UI_CLIENT_ID}"
   ```

   `VALIDATOR_CLIENT_SUB` is the `sub` claim of the validator client's tokens (step 4).

6. Set up the ingress as described in the Canton guide. It routes the wallet UI, the name-service UI and the validator API under `<your-hostname>`, and needs a TLS certificate for that name. It does not need to be reachable from the internet.

7. Set up the TLS endpoint for the Ledger API (see "You provision"). The Canton ingress does not cover it. Route gRPC to port 5001 of the `participant` service, and admit only the `guardiand` host.

### 6. Fill in the Helm values

The files are under `splice-node/examples/sv-helm/` in the bundle.

In the participant values and the validator values:

- Point `persistence.host` at your PostgreSQL instance, with `persistence.secretName: postgres-secrets`.
- Override `resources` if your nodes are smaller than the chart defaults.

`participant-values.yaml`:

- Replace `OIDC_AUTHORITY_LEDGER_API_AUDIENCE` and `OIDC_AUTHORITY_URL`. Use the JWKS URL from step 4.
- From Splice 0.11.0 only: replace `YOUR_NODE_IDENTIFIER`. The 0.10.x file has no such placeholder.
- Make the participant sign with ML-DSA-65. Add this before the first start, because the root key of a participant cannot change later. Canton reference: [Using ML-DSA signing keys](https://docs.canton.network/global-synchronizer/production-operations/validator-security#using-ml-dsa-signing-keys).

  ```yaml
  additionalEnvVars:
    - name: ADDITIONAL_CONFIG_USE_ML_DSA
      value: canton.participants.participant.crypto.signing { algorithms.default = ml-dsa-65, keys.default = ml-dsa-65 }
  ```

- If you use an external KMS, add its configuration here before the first start. Canton reference: [Validator security](https://docs.canton.network/global-synchronizer/production-operations/validator-security).

`standalone-participant-values.yaml`:

- Set `persistence.databaseName` to `participant` for a new node.

`standalone-validator-values.yaml`:

- Replace `SPONSOR_SV_URL`, `YOUR_VALIDATOR_PARTY_HINT`, `YOUR_VALIDATOR_NODE_NAME` and `YOUR_NODE_IDENTIFIER`.
- Add the connection blocks. Use `bft` for both so the node does not depend on a single SV:

  ```yaml
  scanClient:
    scanType: "bft"
    seedUrls: ["TRUSTED_SCAN_URL"]
  synchronizer:
    connectionType: "bft"
  ```

- Merge in the UI config values file.

`validator-values.yaml`:

- Replace `OPERATOR_WALLET_USER_ID`, `YOUR_CONTACT_POINT`, `OIDC_AUTHORITY_URL` and `OIDC_AUTHORITY_VALIDATOR_AUDIENCE`.
- Set `pvc.volumeStorageClass` to a storage class of your cluster, unless you run on GKE.
- Set the traffic top-up block (see step 8).
- Do not set `participantPruningSchedule`. `guardiand` can observe an old message again only from the full history of your participant. Let the disk of the database grow.

### 7. Deploy

Ask Wormhole Labs for the onboarding secret only when everything above is ready. It is valid for 48 hours and can be used once. If it expires before the validator has onboarded, ask for a new one; the old one cannot be extended.

```bash
kubectl create secret generic splice-app-validator-onboarding-validator \
    "--from-literal=secret=${ONBOARDING_SECRET}" \
    -n validator

helm install participant oci://ghcr.io/digital-asset/decentralized-canton-sync/helm/splice-participant \
  -n validator --version ${CHART_VERSION} \
  -f splice-node/examples/sv-helm/participant-values.yaml \
  -f splice-node/examples/sv-helm/standalone-participant-values.yaml --wait

helm install validator oci://ghcr.io/digital-asset/decentralized-canton-sync/helm/splice-validator \
  -n validator --version ${CHART_VERSION} \
  -f splice-node/examples/sv-helm/validator-values.yaml \
  -f splice-node/examples/sv-helm/standalone-validator-values.yaml --wait
```

Wait for the participant to become stable before installing the validator. Then check the pods and log in to the wallet UI as the operator user:

```bash
kubectl get pods -n validator
```

### 8. Right after onboarding

**Back up the node identities.** Store the backup outside the cluster in a secret manager.

```bash
curl "https://wallet.validator.<your-hostname>/api/validator/v0/admin/participant/identities" \
  -H "authorization: Bearer <token>"
```

With an external KMS the backup holds no private keys, and the endpoint works as it is. Without a KMS the backup holds the participant's private keys and the endpoint is disabled by default: set `enableKeyDownload: true` on the participant chart, take the backup, then turn it off again.

**Schedule database backups.** Back up PostgreSQL at least every 4 hours. Always take the validator app's database before the participant's. A node restored from a backup older than 30 days cannot catch up with the network. Test a restore on DevNet.

**Tune traffic top-ups.** Every participant gets a free allowance per 20 minutes: 200,000 bytes on MainNet and TestNet, 400,000 bytes on DevNet. Beyond that, traffic is bought with CC, at 60 USD per MB in the docs' sample values. The sample default below buys up to 1.2 MB per minute, which is far more than a guardian node needs:

```yaml
topup:
  enabled: true
  targetThroughput: 20000   # bytes per second
  minTopupInterval: "1m"
```

Recommended values are **TBD**. Confirmation responses are free since Splice 0.5.11 (CIP-0104), so traffic pays only for what your node submits. Alert on both your traffic balance and your CC balance: the network refuses the submissions of a node that runs out of traffic.

**Send Wormhole Labs your participant ID.** It is needed for the next step.

**Prepare the guardian scripts.** Steps 9 to 12 are scripts in this repository, directory [`canton/guardian`](guardian/README.md). Each step is one command; you do not type console commands. The scripts reach your participant's Ledger API (port 5001), Admin API (5002) and JSON Ledger API (7575) over a private path, with a token that has participant admin rights.

```bash
cd canton/guardian
cp guardian.env.example guardian.env && chmod 600 guardian.env   # then fill it in
./connect.sh               # kubectl port-forward to the three ports; keep it running
                           # your host also needs a path to a sequencer: guardian/README.md, "Path to a sequencer"
./fetch_console_jar.sh     # the Canton console of your participant's release
./party_setup.sh info      # writes guardian-info.json
```

Send `guardian-info.json` to Wormhole Labs: it holds your participant ID and your owner public key (step 9). The scripts were rehearsed on LocalNet only; `connect.sh` and `fetch_console_jar.sh` have not yet run against a Kubernetes validator.

### 9. Party setup ceremony

Do not schedule this step, step 10 or step 11 inside a synchronizer upgrade freeze window (see [Ongoing operations](#ongoing-operations)). No topology change is possible in that window.

**Namespace owner key.** The guardian parties are controlled by a threshold of guardian-held keys, in the same way the guardian set controls Wormhole elsewhere.

- Generate an ML-DSA-65 key in your custody system. Do not import it into the Canton node, and do not export the private key.
- Export the public key as DER-encoded X.509 SubjectPublicKeyInfo (1974 bytes) and send it to Wormhole Labs.
- Sign in your own system. The coordinator sends you each transaction; you check it, sign its hash with your signer and send back only the signature. Nobody else runs your signer. The signature is the raw 3309-byte ML-DSA-65 signature as lowercase hex (6618 characters).

**The ceremony.** The guardians jointly sign these topology transactions:

1. A namespace delegation for your own key. You sign it alone.
2. The decentralized namespace definition, listing every guardian key and the threshold. Every guardian must sign; a threshold is not enough to create it.
3. The hosting mapping of each party: `guardianGovernance`, `feeCustody`, `nttCustody` and `onboardingFeeAdmin`. Each lists every guardian participant. You sign each one twice: once with your owner key, and once with your participant's own key as consent to host.

Before you sign, decode each transaction and check that:

- every participant is listed with `Confirmation` permission, never `Submission`;
- the confirmation threshold is greater than 1 and a majority of the hosts;
- the four parties have the same hosts, threshold and keys;
- your own owner key and your own participant ID appear exactly once, and are the ones you sent. Nobody else can check your entries for you;
- the hash you calculate from the transaction equals the hash you are asked to sign.

`party_setup.sh` makes these checks for you and refuses to sign if one fails. Wormhole Labs sends one request file with the plan and the unsigned transactions.

```bash
./party_setup.sh review party-setup-request.json   # checks only; prints the plan digest and the hashes
./party_setup.sh sign party-setup-request.json     # signs; writes party-setup-response.json
```

`review` builds every transaction again from the plan in your own console and calculates each hash there. It prints one plan digest: compare it with the other guardians over a channel Wormhole Labs does not control, and check that the guardian list and the thresholds are the agreed ones. `sign` runs your signer for the five hashes and adds your participant's consent to host. Send the response file back. If your signer cannot be run by a script, sign the hashes that `review` wrote and pass the signatures in a file (`OWNER_SIGNATURES_FILE`). The number of guardians that host the parties and the thresholds are not final; see [Open items](#open-items).

When Wormhole Labs has loaded the transactions, which needs the response of every guardian:

```bash
./party_setup.sh verify party-setup-request.json   # writes parties.json
```

It confirms that the topology on your own participant is the plan and that the four parties have one namespace and the same hosts, threshold and keys. Also compare the four party IDs with the other guardians. The bridge contracts cannot check this, so the guardians must.

This comparison is the last step of every later hosting or key change too (runbook 2).

All guardians must host the parties before genesis. Whether a guardian that is not ready on the ceremony date can be added between the ceremony and genesis, when the parties hold no contracts yet, is an [open item](#open-items). A participant that joins after genesis does not receive the existing contracts: it needs Canton offline party replication for all three parties, and joins as an observer first (runbook 4.3 and 4.4).

### 10. Vet the Wormhole packages

A package can run in a bridge transaction only if every guardian participant has vetted it. One guardian that has not vetted a package blocks every transaction that uses it, so your vetting decision is part of the bridge's trust model.

The packages:

| Package | What it is |
|---|---|
| `wormhole-core` | The core bridge. The approved list of `guardiand` contains version 0.15.0. |
| `ntt` | Native Token Transfers. |
| `wormhole-genesis` | The one-time genesis offer. Its code runs once with the authority of `guardianGovernance`, `feeCustody` and `nttCustody`, so this is the vetting decision that matters most. |
| `token-cip0056` | The token used for Wormhole-minted assets. |

The package list of each network gives the version and package ID of each package. The LocalNet list is `canton/guardian/packages.localnet.json`.

They also depend on the Splice token-standard interface packages (`splice-api-token-*`); vet the IDs they depend on. Wormhole Labs publishes the exact package IDs for each network.

These versions are not upgrades of other versions. A participant that already holds another `wormhole-core` or `ntt` package, for example from a rehearsal, rejects the new DARs. Use a participant that has never had them.

Build each DAR from the release commit Wormhole Labs published, with the pinned SDK version (`dpm build --all` in the `canton` directory). Put the published package list in `packages.json` beside `guardian.env`, then:

```bash
./vet_packages.sh check <dar>...   # offline: your builds have the published package IDs
./vet_packages.sh vet <dar>...     # upload, vet exactly these packages, list the result
```

`check` stops if a DAR is not on the list or carries another build of a Wormhole package. `vet` uploads without automatic vetting, vets the packages of the checked DARs, and fails if your participant then vets a Wormhole package that is not on the list. It records each change in `vetting-record.jsonl`.

Vet no other `wormhole-core` package, and do not enable automatic vetting for packages that are not Splice packages. Do not vet a third-party token registry: its code would run with the authority of `nttCustody` and could move every reserve that party holds. Whether and how guardians accept such registries is an [open item](#open-items). Record each vetting change with the package ID, the date and the reason. Canton reference: [Manage Daml packages](https://docs.canton.network/global-synchronizer/production-operations/manage-packages). Policy: runbook 6.

### 11. Genesis acceptance

Wormhole Labs' operator creates one genesis offer that holds every parameter of the bridge. The guardians accept it by signing one prepared transaction, `AcceptGenesis`, for `guardianGovernance`, `feeCustody` and `nttCustody`. That transaction creates the bridge contracts. The full checklist is runbook 7.2; in summary:

Create the watcher user first (`./watcher_user.sh create`, see step 12): the genesis checks read the ledger with it.

Before you sign, compare the agreed parameter file with your own record: the guardian set index, each guardian address and public key, and the fee instrument. No script can do this for you. Then:

```bash
./genesis.sh check genesis-parameters.json                         # before the ceremony
./genesis.sh review genesis-parameters.json genesis-request.json   # checks only
./genesis.sh sign genesis-parameters.json genesis-request.json     # writes genesis-response.json
```

The script refuses to sign unless all of this holds:

1. The parameters name your four parties, a message fee of zero and a first genesis, and the governance emitter is the standard Wormhole one: chain 1, address `0000000000000000000000000000000000000000000000000000000000000004`. The ledger accepts any other value.
2. Your participant shows no existing bridge root contract of `guardianGovernance`. The ledger cannot detect a second genesis.
3. Your participant shows exactly one genesis offer, and its parameters equal your file.
4. The prepared transaction contains only `AcceptGenesis` on that offer, with your parameters, `guardianGovernance`, `feeCustody` and `nttCustody` as actors and only packages from the published list. It creates exactly the eight bridge root contracts, and the operator is a stakeholder of none.
5. The hash that your own console calculates from the transaction equals the hash in the request.

**The signing window is fixed.** `AcceptGenesis` reads the ledger time, so the network accepts the signed transaction only within about one minute of one execution time, which Wormhole Labs sets up to 23 hours ahead when it prepares the request. `review` prints that time. Send your response before it. If the time is missed, Wormhole Labs prepares a new request and every guardian signs again.

After genesis:

```bash
./genesis.sh verify genesis-parameters.json   # writes genesis-record.json
./vet_packages.sh unvet-genesis
```

`verify` confirms that your participant shows exactly one of each bridge root contract with the expected signatories and that the operator signs none of them, records the `rootIdentity` of the NTT governance contract, and runs the emitter ID scan from offset 0 (it must pass with `firstId` 0; runbook 7.2, steps 7 and 8). Compare the `rootIdentity` with the other guardians: you need it later to check NTT registration requests. `wormhole-genesis` is not needed again, so the last command unvets it.

### 12. Start the Canton watcher

**Give the watcher access.** `./watcher_user.sh create` creates a Ledger API user on your participant whose ID equals the `sub` claim of the watcher client's tokens, with read-as rights on `guardianGovernance` and nothing else: no act-as rights, and no rights on `feeCustody` or `nttCustody`. It fails if the user has any other right, or if the watcher client is the same as your admin client. `./watcher_user.sh flags` prints the flags below with your values. Canton reference: [Identity management](https://docs.canton.network/global-synchronizer/deployment/identity-management).

**Configure `guardiand`.** The connection must use TLS. `guardiand` verifies the server certificate against the trust store of its host, and has no flag for plaintext or for a custom CA file. Point it at the TLS endpoint from step 5; if that endpoint uses a private CA, add the CA to the host's trust store.

| Flag | Value |
|---|---|
| `--cantonRPC` | `host:port` of your participant's Ledger API (gRPC). |
| `--cantonPackageID` | The `wormhole-core` package ID. Mandatory. |
| `--cantonPackageVersion` | The version of that package, for example `0.15.0`. Mandatory. |
| `--cantonReadAsParty` | The `guardianGovernance` party ID. Mandatory. |
| `--cantonAuthTokenURL` | Your OIDC provider's token endpoint. Must be an `https` URL. |
| `--cantonAuthClientID` | The watcher client ID. |
| `--cantonAuthClientSecret` | The watcher client secret. Set it through the `GUARDIAND_CANTONAUTHCLIENTSECRET` environment variable so it does not appear in process arguments. |
| `--cantonAuthAudience` | The Ledger API audience of your participant (`OIDC_AUTHORITY_LEDGER_API_AUDIENCE`). Needed when your provider adds the `aud` claim only on request, as Auth0 does. Optional if the provider adds it itself, for example through a Keycloak audience mapper. |

The watcher does not start if the package ID and version are not in the approved list compiled into your `guardiand` release. Leave the `--cantonRetiringPackage*` flags unset.

Keep the Ledger API on a private network path between `guardiand` and the participant. Do not expose it publicly.

## Ongoing operations

- **Upgrades.** Splice releases weekly, and the SVs set a minimum version that your node must run by a given date. Subscribe to the SV Operations Schedule at https://sv-cal.canton.foundation/, read the release notes and run `helm upgrade` before each date. Never delete the databases or change the migration ID during a version upgrade. Canton reference: [Validator upgrades](https://docs.canton.network/global-synchronizer/production-operations/validator-upgrades).
- **Synchronizer upgrade freeze windows.** Before a protocol upgrade the SVs freeze the topology. In that window you cannot vet packages, change party hosting or change owner keys, and a transaction prepared before the upgrade fails after it. The schedule above lists the windows; plan ceremonies and vetting around them.
- **Restarts of `guardiand`.** After a restart the watcher starts at the current end of the ledger, so it never sees the Canton messages of the restart period. After each restart, find those messages and request a reobservation for each (runbook 8.4):

  ```bash
  guardiand admin send-observation-request --socket <admin socket path> 75 <update id>
  ```

- **Package upgrades.** A new `wormhole-core` version has a new package ID. You vet it as in step 10, upgrade to a `guardiand` release that approves it, and change `--cantonPackageID` and `--cantonPackageVersion`. The order and timing are coordinated between all guardians; follow runbook 6.7. A version that is not upgrade-compatible with the previous one needs a new genesis ceremony instead (runbook 6.8).
- **Monitoring.** Alert on participant health, its connection to the synchronizer, and the traffic and CC balances. For the watcher, alert when `wormhole_canton_current_height` stops increasing for 5 minutes and when any of the dropped-message counters increases. Runbook 8.3 lists the metrics and the participant log lines to treat as security incidents. Canton reference for scraping the node's metrics: [Monitoring setup](https://docs.canton.network/global-synchronizer/production-operations/monitoring-setup).
- **Downtime.** Every Wormhole publish on Canton waits for a threshold of guardian nodes to confirm it, so your node's uptime affects the bridge. A node offline for more than 30 days cannot rejoin from its existing state. If too many guardian nodes are down at once, publishing stops, so announce planned maintenance to the other guardians and do not all upgrade in the same hour before a minimum-version date.
- **Incidents.** If your owner key is compromised or lost, or you leave the guardian set, follow runbook 7.7. The procedure for a compromised participant key or OIDC client secret is an [open item](#open-items); report either to Wormhole Labs at once.
- **Network resets.** DevNet and TestNet are reset roughly every 3 months, announced in `#validator-operations`. Redeploy the node, take a new identities backup, and repeat steps 9 to 12. Canton reference: [Validator network resets](https://docs.canton.network/global-synchronizer/deployment/validator-network-resets).
- **Admin API.** The participant's Admin API serves topology, repair and import commands. Admit only your operator hosts to it, and enable its authentication (step 4).
- **Signing requests.** After genesis you will be asked to sign with your owner key on occasion: key rotation, fee withdrawals, some NTT changes. Use the checks of runbook 7.1 each time.
- **Announcements.** Join the `#validator-operations` Slack channel and the `validator-announce` list at https://lists.sync.global/.

## Disclosure services (optional)

Users who submit Wormhole transactions from their own validators need copies of the bridge contracts, called disclosures. Only a guardian participant can serve them. There are two services:

| Service | Serves | Reads as | Reference |
|---|---|---|---|
| `guardiand canton-disclosure-service` | The core bridge contracts | `guardianGovernance` | Runbook 7.12 |
| NTT disclosure service, a separate binary in the NTT repository | The contracts of each NTT flow, and the token registry API of Wormhole-minted tokens | `guardianGovernance` and `nttCustody` | `canton/disclosure/README.md` in the NTT repository |

One public instance of each is needed; which guardian runs them is an [open item](#open-items). Any guardian can also run instances for its own users. The NTT service is not yet ready for public MainNet traffic.

The ledger checks every disclosure, so a wrong answer can only make a transaction fail. If you run an instance:

- Give it its own Ledger API user with read-as rights only. It must never be able to act as a guardian party.
- Run it on a separate gateway host, behind a TLS-terminating proxy with rate limits. Only the gateway has a public address, and it reaches the participant over a private link or mutual TLS.

## Hosting

Run the node in your own infrastructure, as you do for the other chains you guard. Guardian validators are self-hosted for now; do not use a node-as-a-service provider.

The reason is that whoever operates the participant controls what your `guardiand` sees and signs.

## Open items

Wormhole Labs owns these items. This guide changes when an item is complete.

The first group must be settled before the step it affects can run on MainNet.

| Blocking item | Blocks |
|---|---|
| Whether an external KMS for participant keys is required, and which providers. A node cannot be moved to a KMS later. | Step 7 |
| A run of the guardian scripts ([`canton/guardian`](guardian/README.md)) on DevNet or TestNet with Kubernetes validators and OIDC. They are rehearsed on LocalNet only. | Steps 9 to 12 |
| Which guardians host the parties, and the final owner-key and confirmation thresholds. The working number is 5 of 7; with it, three nodes offline stop every Wormhole message on Canton. | Step 9 |
| The channel between guardians and Wormhole Labs for egress IPs, participant IDs and owner public keys, and how each side authenticates them | Steps 2, 8 and 9 |
| The ledger-time tolerance of MainNet, which sets how close to the execution time genesis must be submitted (1 minute on LocalNet) | Step 11 |
| Who funds CC for traffic, and recommended top-up settings | Step 8 |

The rest can be settled while you deploy.

| Item | Affects |
|---|---|
| Exact URL of IntellectEU's SV app | `SPONSOR_SV_URL` |
| Whether a guardian can be added as a host between the ceremony and genesis | Step 9 |
| Procedure for a compromised participant key or OIDC client secret | Ongoing operations |
| Whether and how guardians accept third-party token registries into `nttCustody` custody | Step 10 |
| The Splice versions that Wormhole Labs tests the watcher with (the watcher uses the Canton 3.7.3 protos; LocalNet runs Canton 3.7.7, Splice 0.10.6) | Step 12 |
| Where package IDs, party IDs and the genesis parameters are published, and how you authenticate them | Steps 10 to 12 |
| Package IDs and party IDs for MainNet | Steps 10 to 12 |
| Which guardian runs the public disclosure services | One guardian |
| How long participants must keep history for reobservation | Ongoing operations |
| Alert thresholds for the traffic balance and the number of guardian nodes online | Ongoing operations |
| Expected monthly cost of a node | Step 1 |

# Guardian scripts for Canton

These scripts run the Wormhole steps of a guardian on its own Canton participant: the party setup ceremony, package
vetting, the watcher user and the genesis acceptance. Each guardian runs them against its own participant and with
its own signer. Guardians and the coordinator exchange only files. No file holds a private key.

**To run one node on one server, start with [`RUNBOOK.md`](RUNBOOK.md).** Its command, `./guardian`, runs these scripts for
you. This page describes the scripts themselves, for other deployments and for the coordinator.

The onboarding guide, [`ONBOARDING.md`](../ONBOARDING.md), covers the validator deployment and where these scripts fit
(its steps 8 to 12). Policy and reasons are in the runbook,
[`docs/canton_guardian_operations.md`](../../docs/canton_guardian_operations.md).
The scripts enforce the runbook checks that a script can make. The checks that only you can make are marked
**You check** below.

## Roles and numbers

- **Guardian.** Each guardian has one participant and one namespace owner key. The scripts work for any number of
  guardians `n` from 1 to 32. Nothing in them is specific to a count: a plan with 7 or 19 guardians uses the same
  commands as a plan with 3.
- **Coordinator.** One party, Wormhole Labs on a live network, collects the files, loads the topology transactions and
  submits genesis from the operator participant. The coordinator holds no owner key and hosts no guardian party.
- **Parties.** The ceremony always creates the same four Wormhole parties, `guardianGovernance`, `feeCustody`,
  `nttCustody` and `onboardingFeeAdmin`. Every guardian participant hosts all four. This number does not change with `n`.

Two thresholds are set once, in the plan, and each guardian checks them before it signs:

| Threshold | Meaning | Rule in the scripts |
| - | - | - |
| Namespace threshold `k` | Owner keys that must sign a later topology change or a submission of the four parties | A majority of `n`, and above 1 when `n` is above 1 |
| Confirmation threshold `m` | Guardian participants that must confirm each transaction of the four parties | A majority of `n`, and above 1 when `n` is above 1 |

How many guardians each step needs:

| Step | Needs | A guardian is missing |
| - | - | - |
| Party setup (`load`) | All `n` responses. Canton needs every owner key to create the namespace, and every participant to consent to host. | The ceremony waits. To go on without that guardian, the coordinator makes a new request without it and everyone signs again. |
| Vetting | All `n` participants. A package that one host does not vet cannot run for the four parties. | Genesis and every later bridge transaction on that package fail. |
| Genesis (`execute`) | Any `k` responses, and `m` participants online to confirm. | No effect while `k` signatures arrive before the execution time. |
| Verify steps | Each guardian for itself. | Only that guardian lacks its record. |

A guardian that joins after the ceremony is not covered here. After genesis it needs party replication (runbook 4.3).
Whether one can be added between the ceremony and genesis is an open item.

## What you need

- A participant that is onboarded as a Splice validator, and a host with a private path to it.
- `bash` 4, `curl`, `jq`, `openssl`, `unzip`, Java 17 or later, and `kubectl` for `connect.sh`.
- The Canton console jar of your participant release (`fetch_console_jar.sh`).
- Two OIDC clients: one whose Ledger API user has participant admin rights, and one for the watcher.
- Your namespace owner key in your HSM, KMS or offline signer, and its public key as a DER file (runbook 5.1).
- From Wormhole Labs: the package allowlist of the network (`packages.json`; `packages.localnet.json` shows the form),
  and the agreed genesis parameters.

## Setup

```bash
cp guardian.env.example guardian.env && chmod 600 guardian.env   # then fill it in
./connect.sh                 # keep it running in a second terminal
./fetch_console_jar.sh       # once
```

### Path to a sequencer

The steps `info`, `review`, `sign` and `load` of `party_setup.sh` read the parameters of the synchronizer from a
sequencer. A sequencer accepts only the allowlisted IP address of your validator. `connect.sh` forwards only the ports
of your participant. Thus, when this host has another outbound address, also forward a port to one sequencer through your
validator:

1. Take the host name of one sequencer from `<scan url>/api/scan/v0/dso-sequencers`.
2. Forward the local port 5008 to port 443 of that host.
   - Validator on a server: `ssh -N -L 127.0.0.1:5008:<sequencer host>:443 <server>`.
   - Validator on Kubernetes: `kubectl port-forward` reaches only pods. Run a TCP relay to `<sequencer host>:443` in a pod
     that has the outbound address of the validator, then forward 5008 to that pod.
3. Set `SEQUENCER_PUBLIC_API_URL=https://127.0.0.1:5008` and `SEQUENCER_PUBLIC_API_TLS_NAME=<sequencer host>` in `guardian.env`.

TLS goes from the console to the sequencer, and the console checks the certificate against the TLS name.

## Steps

Each step is one command. A step that fails prints the reason and changes nothing more.
Do not run the party setup, the vetting or the genesis in a synchronizer upgrade freeze window (runbook 3.3).

| # | Who | Command | Result |
| - | - | - | - |
| 1 | You | `./party_setup.sh info` | `guardian-info.json`: your participant id and your owner public key. Send it to the coordinator. |
| 2 | Coordinator | `NAMESPACE_THRESHOLD=<k> CONFIRMATION_THRESHOLD=<m> ./party_setup.sh request <info.json>...` | `party-setup-request.json`: the plan and the unsigned topology transactions. One info file for each of the `n` guardians. |
| 3 | You | `./party_setup.sh review <request.json>` | The checks of the request, the plan digest, and the hashes for your owner key. Signs nothing. |
| 4 | You | `./party_setup.sh sign <request.json>` | `party-setup-response.json`: your owner signatures and the consent of your participant to host. Send it to the coordinator. |
| 5 | Coordinator | `./party_setup.sh load <request.json> <response.json>...` | The namespace and the four parties exist. Needs the response of all `n` guardians. A rerun loads only what is not effective yet. |
| 6 | You | `./party_setup.sh verify <request.json>` | The topology on your participant is the plan. Writes `parties.json`. |
| 7 | You | `./vet_packages.sh check <dar>...`, then `./vet_packages.sh vet <dar>...` | Your participant vets exactly the allowlist. Writes `vetting-record.jsonl`. |
| 8 | You | `./watcher_user.sh create` | The watcher user with only `CanReadAs(guardianGovernance)`. |
| 9 | You | `./genesis.sh check <parameters.json>` | The agreed parameters follow the runbook; no earlier genesis; one offer with these parameters. |
| 10 | Coordinator | `./genesis_coordinator.sh prepare <parameters.json> <minutes>` | `genesis-request.json`: the prepared `AcceptGenesis` and its execution time. |
| 11 | You | `./genesis.sh review <parameters.json> <request.json>` | Your console decodes the transaction and calculates its hash. Signs nothing. |
| 12 | You | `./genesis.sh sign <parameters.json> <request.json>` | `genesis-response.json`: your owner signature. Send it before the execution time. |
| 13 | Coordinator | `./genesis_coordinator.sh execute <request.json> <response.json>...` | Genesis is committed. Needs `k` responses or more, from any of the guardians. |
| 14 | You | `./genesis.sh verify <parameters.json>` | The eight bridge root contracts, the `rootIdentity` record and the emitter id scan. |
| 15 | You | `./vet_packages.sh unvet-genesis` | `wormhole-genesis` is not vetted any more. |
| 16 | You | `./watcher_user.sh flags` | The `guardiand` flags of the Canton watcher for your participant. |

Before step 10 the coordinator also runs `genesis_coordinator.sh offer` and `genesis_coordinator.sh rights`.
The files of your steps are in `WORK_DIR`. A step does not overwrite a file of an earlier run: move the old file away.

For a package upgrade (runbook 6.7), use `./vet_packages.sh vet-upgrade <dar>...`: it vets the new packages beside the old ones.

The guardians do not need to act at the same time or in an order. Steps 1, 3, 4, 6 to 9, 11, 12 and 14 to 16 are each
guardian's own, and the coordinator goes on when the files it needs have arrived. The only clock is the execution
time of the genesis request (step 12).

## You check

The scripts cannot make these checks. Make them before you sign.

- **Plan digest.** `review` prints one digest of the party setup plan. Compare it with each other guardian over a
  channel that the coordinator does not control. The same holds for the parameter digest of `genesis.sh`.
- **The other guardians' entries.** The script proves that your own participant id and your own owner key are in the
  plan exactly once. Each other guardian proves its own entry. Make sure that the list has the guardians you expect.
- **Guardian count and thresholds.** `review` prints `threshold k of n owner keys` and `confirmation threshold m of n
  participants`. The script accepts each majority above 1. Make sure that `n`, `k` and `m` are the agreed numbers.
- **Genesis parameters.** Compare the guardian set index, each guardian address and public key, and the fee
  instrument with your own record. The script checks the governance emitter (chain 1, address
  `0x04`), the message fee 0, the onboarding fees from 1 to 10^16, the four party ids and the first-genesis fields.
  The onboarding fee admin must be the `onboardingFeeAdmin` party of your party record.
  A first genesis has `messageFeeGovernanceTimestampSeconds` null.
- **Package ids.** Build each DAR from the release commit and compare the allowlist with the Wormhole release notes
  (runbook 6.5). `vet_packages.sh check` compares your DAR with the allowlist, not with the release notes.
- **`rootIdentity`.** After genesis, compare the value of `genesis-record.json` with the other guardians.

## What each signature covers

**Party setup.** The coordinator sends the unsigned topology transactions. Your console builds the same mappings from
the plan and stops if one differs, if a serial is not 1, or if the hash that your console calculates from the
transaction bytes is not the stated hash. The plan must give each participant `Confirmation` permission, a
confirmation threshold and a namespace threshold that are majorities, and the same hosts, threshold and keys for
the four parties. You sign six hashes, whatever the number of guardians: your
namespace delegation, the namespace definition, and the hosting of each of the four parties. Your participant signs
the four hosting transactions too. The creation of the namespace needs every owner key. One missing guardian stops
`load`.

**Genesis.** `genesis.sh` calculates the hash of the prepared transaction in your console, with the decoder and the
hash function of the Canton release of your jar. It does not ask a participant for the hash. It stops unless the
transaction has one root action, the consuming choice `AcceptGenesis` on the offer that your participant shows, with
your agreed parameters as its argument, `guardianGovernance`, `feeCustody` and `nttCustody` as its actors, only allowlist packages, and exactly the
eight root contracts as its creates (three of them `GuardianGovernanceReplayNode` roots), none with the operator as a stakeholder. You sign one hash. One owner signature
covers these three parties, because they have the same owner keys, and the coordinator needs `k` such signatures.

`AcceptGenesis` reads the ledger time. Thus the prepared transaction has one fixed ledger time, and the synchronizer
accepts it only within `ledgerTimeRecordTimeTolerance` of that time (1 minute on LocalNet). The coordinator prepares
for an execution time up to 23 hours ahead, which is the time that `k` guardians in different time zones have to
review and sign. Sign before that time. `execute` waits for it. After a missed time, the coordinator prepares again
and each guardian signs again.

## Owner signer

`OWNER_SIGNER_ARGV` is your signer program and its arguments as a JSON array. The scripts add the bytes to sign as
lowercase hex and read the 3309-byte ML-DSA-65 signature as 6618 lowercase hex characters from stdout. The signer signs the bytes that
the hex encodes: 34 bytes for a topology transaction, 32 bytes for the genesis transaction. The scripts check each
signature against `OWNER_PUBLIC_KEY_FILE` before they use it. The signer does not run in your current directory:
give the program and each file argument as an absolute path.

`party_setup.sh sign` runs the signer in one console session and adds the consent of your participant in a second
one, with a new token. A signer with a person in the loop can thus take longer than a token lives
(`OWNER_SIGNER_MAX_SECONDS` for each hash, at most 3600). A sign step stops before it runs the signer when its
response file exists.

For a signer that no script can run, `review` writes the hashes. Sign them by hand, write a JSON object
`{"<hash hex>": "<signature hex>"}`, and run the sign step with `OWNER_SIGNATURES_FILE=<file>`.

[`../devnet/guardian_key_tool.js`](../devnet/guardian_key_tool.js) is a signer for tests only: its key is a file.

## Coordinator notes

- The coordinator participant needs no guardian party. On LocalNet it loads the topology transactions and prepares and
  executes `AcceptGenesis` without hosting one.
- `genesis_coordinator.sh rights` gives the coordinator user `CanReadAs` (for prepare) and `CanExecuteAs` (for
  execute) for `guardianGovernance`, `feeCustody` and `nttCustody`. These rights do not replace owner signatures.
- `OPERATOR_PARTY` and `PARTIES_FILE` (the `parties.json` of one guardian) are in the coordinator's `guardian.env`.
- The coordinator does not hold an owner key, and cannot sign for a guardian.

## Not in these scripts

- Adding a host after genesis (runbook 4.3), owner key rotation (7.4), core package upgrades (6.7) and fee withdrawal
  (7.6). The LocalNet rehearsal scripts of these are in [`../localnet`](../localnet).
- The deployment of the validator itself, its backups and its monitoring.
- An authenticated channel between the guardians and the coordinator. The digests above are the control until one exists.

## What was tested

| Case | Result |
| - | - |
| Complete flow, 2 guardian participants and a separate coordinator participant, 2 of 2, on LocalNet (Splice 0.10.2, Canton 3.7.3) | Passes, with 16 refusals: bad thresholds, a plan with another participant for the guardian, a swapped transaction, a wrong hash, a guardian name with line ends, a second sign run, a missing response, a DAR that is not on the allowlist, a wrong governance emitter, changed genesis parameters, too few genesis signatures. |
| Request for 7 guardians, 5 of 7, reviewed from two separate guardian consoles | Both consoles accept the request and calculate the same hashes. Not signed or loaded: LocalNet has three participants. |
| Complete flow, 3 guardian participants and a separate coordinator participant, 2 of 3, on Kubernetes validators (EKS, Splice 0.10.2 Helm charts, Canton 3.7.3) with Keycloak client-credentials tokens over HTTPS, `connect.sh` and `fetch_console_jar.sh`, from canton-test-infra `e2e/ceremony/run.sh` (2026-12-22) | Passes: genesis committed, `genesis.sh verify` on each guardian with the same `rootIdentity`, `unvet-genesis` on each. No refusal cases run there. |
| Complete flow, 3 guardian participants, 2 of 3, on LocalNet with Splice 0.11.0 (Canton 3.8.1) and client-credentials tokens over HTTPS, from canton-test-infra `vm/ceremony.sh` (2026-12-23). The coordinator used the participant of one guardian: LocalNet has three. | Passes, and a second run changes nothing. |
| The LocalNet rehearsal of the first row, on Splice 0.11.0 (Canton 3.8.1), with the Admin API authentication of the 0.11.0 validator bundle (2026-12-23) | Passes, with the same 16 refusals. A console without a token gets `UNAUTHENTICATED`. The scripts of that date also pass on Canton 3.7.3. |
| `./guardian` with 3 guardians and a separate coordinator, 2 of 3, with ML-DSA-65 owner keys and node keys, on a local network with Splice 0.11.0, and again with 0.10.6 (`test/guardian_cli_rehearsal.sh`, 2026-12-29) | Passes: install, both ceremonies, one guardian that signs by hand, the refusals, and a restore of a backup from before genesis. On 0.10.6 also the upgrade of the three nodes to 0.11.0. |
| The same flow with the fourth party `onboardingFeeAdmin`, on Splice 0.10.6 and on 0.11.0 (2026-12-30) | Passes. The `onboardingFeeAdmin` party changes each onboarding fee with two owner signatures. With one signature, the participant refuses the change. |
| DevNet, TestNet or MainNet; a hardware or KMS owner signer | Not run yet. |

To repeat the LocalNet rehearsal:

```bash
canton/localnet/start.sh
canton/guardian/test/localnet_rehearsal.sh
```

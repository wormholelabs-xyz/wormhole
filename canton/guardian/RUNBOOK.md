# Canton node runbook for guardians

You install one Canton node on one Linux server. Then you take part in two short ceremonies with the other guardians.
The work needs six commands: `setup`, `check`, `up`, `sign`, `verify` and `backup`.

**For DevNet and TestNet only. Do not use this runbook for MainNet.** It installs the node with Docker Compose. A MainNet
guardian runs the node on Kubernetes, with its keys in a cloud KMS. Use [RUNBOOK_MAINNET.md](RUNBOOK_MAINNET.md). A node cannot
move to a KMS later.

## Before you start

| Item | Requirement |
| - | - |
| Server | Linux, 4 CPUs, 16 GB of memory (32 GB is better), 200 GB SSD |
| Software | Docker with the Compose plugin, `bash`, `curl`, `jq`, `openssl`, `unzip`, `flock` |
| Network | One static outbound IP address, and outbound access to port 443. Open no inbound port to the internet. |
| Owner key | A new ML-DSA-65 key, which is safe against quantum computers. See [section 1](#1-make-your-owner-key). Do not use your guardian key. |

Send the outbound IP address to Wormhole Labs now. The approval takes 2 to 7 days. Do not ask for your onboarding secret
yet: it expires after 48 hours. Section 2 tells you when to ask for it.

## Schedule

*The dates in italics are proposals and are open for discussion. The last date cannot move.*

| Date | Step |
| - | - |
| *By January 8, 2027* | Send your outbound IP address to Wormhole Labs |
| *By January 15* | Make your owner key and prepare the server |
| *January 18 to 22* | Install the node and set up backups |
| *Week of January 25* | Party setup, then genesis |
| **February 3** | Last day for genesis |

## 1. Make your owner key

Choose one of the three ways. The result is the file `owner.der`, which you need in section 2.

The owner key controls your part of the shared Wormhole identity on Canton. Keep it off the Canton server. Make a copy
of it in a second safe place. `sign` always checks and compares a request before it asks for a signature.

### AWS KMS

1. Make the key: `aws kms create-key --key-spec ML_DSA_65 --key-usage SIGN_VERIFY`
2. Save the public key: `aws kms get-public-key --key-id <key id> --query PublicKey --output text | base64 -d > owner.der`
3. When you complete [section 2](#2-install-the-node), set this in `guardian.conf`:
   `OWNER_SIGN_COMMAND=("$GUARDIAN_DIR/signers/aws_kms.sh" <key id>)`.
4. Give the Canton server the permission `kms:Sign` for this key. Remove it after the ceremonies.

### Offline computer with OpenSSL

This computer needs OpenSSL 3.5 or later. Check it with `openssl version`.

1. Make the key: `openssl genpkey -algorithm ML-DSA-65 -aes256 -out owner.pem`
2. Save the public key: `openssl pkey -in owner.pem -pubout -outform DER -out owner.der`
3. Copy only `owner.der` to the Canton server. Keep `OWNER_SIGN_COMMAND` empty.
4. In each ceremony, `sign` writes the file `to-sign.json`. Copy it and the directory `signers` to the offline computer.
5. Sign it there: `./signers/sign_file.sh to-sign.json ./signers/openssl.sh owner.pem`
6. Copy `to-sign.json` back. Run the same `sign` command again with `--signatures to-sign.json`.

### Another signer

Set `OWNER_SIGN_COMMAND` to your program. It gets the bytes to sign as hex, and prints the 3309-byte ML-DSA-65 signature as
hex.

## 2. Install the node

1. Get the release that Wormhole Labs names, and go to its directory `canton/guardian`.
2. Copy `owner.der` to the server.
3. Run `./guardian setup`. It asks five questions, checks each answer and writes `guardian.conf`. For example:

   ```
   1/5 Name of your guardian, for example my-guardian. It is permanent: my-guardian
   2/5 Network (mainnet, testnet or devnet): mainnet
   3/5 Path of your owner public key, for example ~/owner.der: ~/owner.der
   4/5 Your guardian address (0x and 40 characters): 0xbefa429d57cd18b7f8a4d91a2da9ab4af05d0fbe
   5/5 Onboarding secret. It stays hidden. Press Enter if you do not have it yet:
   ```

   The guardian address is the address of your key in the Wormhole guardian set. Press Enter at question 5.
4. Run `./guardian check`. Fix each line that starts with `PROBLEM`. When there is no such line, enough network operators
   and sequencers accept your IP address.
5. Ask Wormhole Labs for your onboarding secret. It works once and expires after 48 hours.
6. Run `./guardian setup` again. Now it asks only for the secret.
7. Run `./guardian up`. The first start can take 30 minutes. You can run this command again at any time.
8. Send the file `guardian-info.json` to Wormhole Labs. The command prints its path. The file holds no secret.

## 3. Set up backups

1. Run `./guardian backup`. The node continues to run. On DevNet, a new node made a file of 1.4 GB in 4 minutes.
2. Copy the file to encrypted storage on another machine. **The file holds private keys.**
3. Run the command every 4 hours, for example with this line in `crontab -e`:

   ```
   0 */4 * * * /path/to/canton/guardian/guardian backup
   ```

4. Copy each new file off the server. The server keeps the last 12.

The files grow with the database. A backup needs free space of two times its size, and it stops when there is less. `status`
shows the free space of `BACKUP_DIR`.

## 4. First ceremony: party setup

This ceremony creates the shared Wormhole identity on Canton. Every guardian must sign.

1. Wormhole Labs sends you `party-setup-request.json`.
2. Run `./guardian sign party-setup-request.json`. The command shows the plan.
3. Make sure that the list of guardians and the two thresholds are correct.
4. Post your digest in the guardian channel. Then paste the digest that another guardian posted. Do not take this
   digest from Wormhole Labs.
5. Send `party-setup-response.json` to Wormhole Labs.
6. Wait until Wormhole Labs reports that the party setup is complete. Then run `./guardian verify`.

**If the digests differ, stop.** The command signs nothing. Tell the other guardians and Wormhole Labs.

## 5. Second ceremony: genesis

This ceremony starts the Wormhole contracts. The request has an execution time. Sign before that time.

1. Wormhole Labs sends you `genesis-request.json`.
2. Run `./guardian sign genesis-request.json`. The command shows the guardian set and the fees.
3. Make sure that these values are correct. Compare the digest as in the first ceremony.
4. Send `genesis-response.json` to Wormhole Labs.
5. Wait until Wormhole Labs reports genesis. Then run `./guardian verify`. If you did not sign in time, run
   `./guardian verify genesis-request.json` instead.

## 6. Connect guardiand

`./guardian verify` writes these files to `guardiand` in your state directory:

| File | Use |
| - | - |
| `flags.txt` | Add these flags to `guardiand`. |
| `environment` | Add these variables to the environment of `guardiand`. The file holds a secret. |
| `canton.crt` | The certificate of your node. |

On the server of `guardiand`, install the certificate where `guardiand` can read it:
`sudo install -D -m 644 canton.crt /etc/wormhole-canton/canton.crt`

When `guardiand` runs on another server, set `GUARDIAND_LISTEN_IP` to the private IP address of the Canton server. Then
run `./guardian up` and `./guardian verify`. Allow only `guardiand` to connect to ports 5001 and 8443.

**Rules of `ufw` do not protect these two ports**, because Docker forwards them before `ufw` sees them. Use a firewall outside
the server, such as a security group, or the `DOCKER-USER` chain of `iptables`. Test it: from another server, a connection
to port 5001 must fail.

## Daily operation

| Task | Command |
| - | - |
| Look at the health, the balance and the next step | `./guardian status` |
| Read the logs | `./guardian logs participant` |
| Install a new version | Get the new release. Then run `./guardian up`. |
| Stop the node | `./guardian stop` |
| Accept new Wormhole packages | `./guardian vet`, only as a part of a [package upgrade](#package-upgrade) |

`status` fails when the node is not ready, has no connection to the Canton network, or when the validator app cannot read its wallet, for example after a login problem. The health in `docker ps` does not show the last two problems. Run `status` from your monitoring. It can fail for a short time while the node starts, so send an alert only after some failures in sequence. After a restart of the server, the node starts
again without a command. That takes about 3 minutes. Do not leave the node off for more than 30 days. After that time it cannot join again from its own data. `up` makes a backup before it changes the version. You can install
a new version before the network changes, and some network upgrades require that. The node cannot go back to the old version. For
that, you need the backup.

### Traffic

The confirmations of your node are free. The transactions that it submits use network traffic. A small allowance is free: 200,000
bytes in 20 minutes on MainNet and TestNet, 400,000 on DevNet. Above it, the node must buy traffic with Canton Coin, or the
network refuses its transactions. Before MainNet, set `TRAFFIC_TOPUP_BYTES_PER_SECOND` in `guardian.conf` to the value that Wormhole
Labs gives you, and run `./guardian up`. `status` shows the Canton Coin balance and the purchased traffic that is left.

### History

The node keeps its full history, because `guardiand` can observe an old message again only from that history. Do not turn on
participant pruning. The database grows, so monitor the disk that `status` shows and make it larger in time.

### Package upgrade

Wormhole Labs announces a new version of the Wormhole packages. All guardians change at the same time, so do each step only
when Wormhole Labs asks for it. The full procedure is in section 6.7 of
[`canton_guardian_operations.md`](../../docs/canton_guardian_operations.md).

1. Install the `guardiand` release that Wormhole Labs names. It approves the old and the new core package. Keep the current
   `flags.txt`.
2. Install the new release of this directory, and run `./guardian up`.
3. Run `./guardian vet`. Your node then accepts the old and the new packages.
4. At the agreed time, remove the old packages as Wormhole Labs describes.
5. Do the checks of section 6.7. Then run `./guardian verify`, install the new `flags.txt` and restart `guardiand`.

Between steps 2 and 4, `verify` fails and does not change the `guardiand` settings. This is correct.

## Move to a new server

1. Stop the old node. Two running copies of one node can lose data.
2. Give the new server the same outbound IP address, or ask for the approval of a new one.
3. Install the same release on the new server. Copy `guardian.conf`, your owner public key and the newest backup to it.
4. Run `./guardian restore <backup.tar>`. On DevNet, this took 6 minutes. The backup must be less than 30 days old.
5. If the backup is older than genesis, run `./guardian verify genesis-request.json` with the request from the ceremony.

## Problems

| Message | Action |
| - | - |
| `network operators that answer: 0` | The approval of your IP address is not active yet. Wait, then run `./guardian check` again. |
| `sequencers that answer: 0` | The same. An operator can approve the two addresses at different times. |
| `the network runs Splice ... need 0.10.6 or later` | Do not run `./guardian up`. Wait until Wormhole Labs reports the upgrade of the network. |
| `this release installs Splice ..., but the network runs ...` | Do not run `./guardian up`. Ask Wormhole Labs for the correct release. |
| `the sponsor rejected the onboarding secret` | Ask Wormhole Labs for a new secret. Run `./guardian setup` to save it. Then run `./guardian up` again. |
| `the node is not ready` | Run `./guardian up` again. If it fails again, send the output of `./guardian logs validator` to Wormhole Labs. |
| `the execution time of the request has passed` | Ask Wormhole Labs for a new genesis request. Sign the new one. |
| `the digests differ` | Stop. Tell the other guardians and Wormhole Labs. |

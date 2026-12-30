# Canton MainNet runbook for guardians

You install one Canton node on your Kubernetes cluster. Then you take part in two short ceremonies with the other
guardians. The keys of the node are ML-DSA-65 keys, which are safe against quantum computers. AWS KMS makes and holds them.

**Draft.** On December 30, 2026, three test nodes completed sections 2 to 6 on DevNet with version 0.11.0. The test used one
operator for all three nodes, and it did not have the fourth party `onboardingFeeAdmin`. Text that is marked as a proposal is not final.

## Before you start

| Item | Requirement |
| - | - |
| Kubernetes | An EKS cluster with a version in EKS standard support, preferably 1.36, with one free node of 4 CPUs and 32 GB of memory |
| Cluster add-ons | The [EKS Pod Identity Agent](https://docs.aws.amazon.com/eks/latest/userguide/pod-id-agent-setup.html), and the [Amazon EBS CSI driver](https://docs.aws.amazon.com/eks/latest/userguide/ebs-csi.html) with its IAM role. EKS Auto Mode includes both. |
| Network policies | Turn them on, because EKS does not enforce them by default. See the instructions for the [VPC CNI add-on](https://docs.aws.amazon.com/eks/latest/userguide/cni-network-policy-configure.html) or for [EKS Auto Mode](https://docs.aws.amazon.com/eks/latest/userguide/auto-net-pol.html). |
| Storage class | A class of the type `gp3`. A new EKS cluster has only the old class `gp2`. See [section 2](#2-prepare-the-database-and-the-kms-access). |
| Database | Postgres 15 or later with 2 CPUs, 8 GB of memory and 200 GB of storage. Turn on automatic storage growth. |
| Network | One static public IPv4 address for all outbound connections of the cluster, and outbound access to port 443. Open no inbound port to the internet. You can [reserve the address](#apply-to-the-canton-foundation) before the cluster exists. |
| Path to `guardiand` | When `guardiand` runs outside the cluster: a private network path from it to the cluster, and a private load balancer |
| Control computer | One Linux computer that is always on, in the AWS region of the cluster, with 300 GB of disk. It has `kubectl`, `helm` 3.17 or later, `aws`, `bash` 4 or later, `curl`, `jq`, `openssl`, `shasum`, `unzip` |
| Login of the control computer | An AWS role that is attached to the computer, with access to the cluster. The backups run day and night, and a personal login expires. See [section 2](#2-prepare-the-database-and-the-kms-access). |
| Owner key | A new ML-DSA-65 key. See [section 1](#1-make-your-owner-key). Do not use your guardian key. |

`./guardian check` tests three of these items with small test pods: the participant gets an AWS login, the storage class makes a
disk, and the cluster enforces a network rule. It cannot test the rights of the AWS role in the KMS.

**Run each `./guardian` command on the control computer.** It holds the files that belong to your node, and it makes the
backups. The commands refuse to change the node from a different computer. Keep the owner key on another computer.

**Start now with the application to the Canton Foundation.** It has the longest wait of all steps, and no node can join MainNet
without it. See the next section.

## Apply to the Canton Foundation

The Canton Foundation must approve each organization that runs its own node on MainNet. Each guardian sends its own application.
**All guardians send their applications on the same day, Friday, January 8, 2027.** Then the Foundation can
keep the seven nodes together. Have your answers ready before that day.

If your organization already runs a Canton validator, you still apply, because this node is a second one. Write in the application
that it is a dedicated node for the Wormhole integration. It gets its own allocation and its own onboarding secret.

**Why a second node.** The signing keys of this node must be ML-DSA-65 keys in AWS KMS from its first start, and a node cannot change
its root key later. The node also needs its own database, backups and upgrades. Thus you cannot use a validator that you already have.

1. Tell Wormhole (Adam) that you apply, and agree on your answers. Wormhole sends the Foundation one list of all guardians.
2. Fill in the [Validator Request form](https://canton.foundation/apply-to-set-up-a-validator-node/) of the Canton Foundation.
   See the table below.
3. Reserve the outbound IPv4 address by January 12. You do not need the cluster for this:
   - Run `aws ec2 allocate-address --region <region of the cluster>`. Later, use this address for the NAT gateway of the cluster. All
     connections from the cluster to the internet must leave through it.
   - Use the address only for this node. Do not use the address of another Canton node, also not of a validator that you already run
     on MainNet.
   - Do not release the address. A new address needs a new approval.
   - If you install the node on a cluster that you already have, tell Wormhole (Adam) before you choose the address. Such a cluster
     can have more than one outbound address, for example one for each zone.
4. Wait for the approval. The Foundation sends it to the email address in your application.
5. On the day of the approval, send the outbound IP address with the allowlisting form of the Foundation. Wormhole (Adam) gives
   you the link. Tell Adam when you did this.
   In the form, use the same company name as in your application, and fill in only the field for the MainNet address. The normal
   rule is one address for each company on a network. If you already run a MainNet validator, write in the last field that this is a
   second, dedicated node for the Wormhole integration.
6. Wait for your MainNet allocation. Do not request one yourself. The Foundation looks at the allocations of all guardians together.
7. Tell Wormhole (Adam) when you have the allocation. The Foundation makes your onboarding secret only after that. Do not ask for
   the secret yourself, because it expires after 48 hours. [Section 3](#3-install-the-node) tells you when you need it.

**Your application is public.** The Foundation publishes your name and your answers on its
[mailing list](https://lists.sync.global/g/tokenomics-announce/topics). If a part must stay confidential, write to
`operations@canton.foundation` before you submit the form.

| Field | What to write |
| - | - |
| Name, website and country of incorporation | Those of the organization that runs the node |
| Email address | The business address of one person. The Foundation rejects shared addresses, such as `ops@` or `support@`, and personal ones, such as Gmail. |
| Other emails for the Slack channel | The persons who operate the node |
| Short description of the institution | One or two sentences about your organization |
| Why you qualify, and why you do not use an existing operator | Your experience with validators and guardian nodes. A guardian must control its own node and keys. Write that the node is for the Wormhole integration of CIP-0065. |
| Contact at the Super Validator that sponsors you | `Canton Foundation, operations@canton.foundation` |
| How you heard about the Foundation, and how you plan to contribute | The text that you agreed with Wormhole |

**How long it takes.** This is the usual process for the applications of January 8:

| Step | Usual time | Date |
| - | - | - |
| The committee of the Foundation gets the application | Each Wednesday | January 13 |
| The committee can raise a concern | One week | Until January 20 |
| The network operators accept your IP address | Up to 7 days | Until January 27 |
| MainNet allocation | Each Monday | January 25 or February 1 |
| Onboarding secret | Up to 48 hours after the allocation | January 27 or February 3 |

The Foundation does not guarantee these dates. The party setup needs every guardian, so one late guardian stops all. An allocation on
February 1 can be too late, because the secret can then come on February 3, the last day for genesis. If you cannot apply
on January 8, tell Wormhole (Adam) immediately.

The Foundation describes the process in its [onboarding guide](https://guide.canton.foundation/#step-7) and in the
[Canton documentation](https://docs.canton.network/global-synchronizer/deployment/onboarding-process).

## Schedule

*The dates in italics are proposals and are open for discussion. The last date cannot move.*

| Date | Step |
| - | - |
| **January 8, 2027** | All guardians [apply to the Canton Foundation](#apply-to-the-canton-foundation) on this day |
| *By January 12* | Reserve your outbound IP address |
| *By January 15* | Make your owner key. Prepare the cluster and the database. |
| On the day of the approval, about January 20 | Send your outbound IP address with the allowlisting form |
| *January 27 to February 1* | Install the node when you get the onboarding secret. Set up backups. |
| *February 2 to 3* | Party setup, then genesis |
| **February 3** | Last day for genesis |

## 1. Make your owner key

Choose one of the three ways. The result is the file `owner.der`, which you need in section 2.

The owner key controls your part of the shared Wormhole identity on Canton. Keep it off the cluster. `sign` always checks and compares a request before it asks for a signature.

### AWS KMS

Nobody can export or copy this key. If you delete it, it is lost. Make it in a separate AWS account, not in the account of the
cluster.

First, write this policy to `owner-key-policy.json`. Use the ID of the owner account and the ARN of your login for the ceremonies:

```
{"Version": "2012-10-17", "Statement": [
  {"Effect": "Allow", "Principal": {"AWS": "arn:aws:iam::<owner account>:root"},
   "NotAction": ["kms:Sign", "kms:CreateGrant"], "Resource": "*"},
  {"Effect": "Allow", "Principal": {"AWS": "<ARN of your login>"},
   "Action": ["kms:Sign", "kms:GetPublicKey", "kms:DescribeKey"], "Resource": "*"},
  {"Effect": "Deny", "Principal": "*",
   "Action": ["kms:ScheduleKeyDeletion", "kms:DisableKey"], "Resource": "*"}]}
```

1. Make the key: `aws kms create-key --key-spec ML_DSA_65 --key-usage SIGN_VERIFY --policy file://owner-key-policy.json`
2. Save the public key: `aws kms get-public-key --key-id <key ARN> --query PublicKey --output text | base64 -d > owner.der`
3. Copy `owner.der` to the control computer.
4. In each ceremony, sign on your own computer, which has your login:
   `./signers/sign_file.sh to-sign.json ./signers/aws_kms.sh <key ARN>`. Use the full ARN. [Section 5](#5-first-ceremony-party-setup)
   has all the steps.

The policy lets only your login sign, and it blocks the commands that delete or disable the key. An administrator of the owner
account can change the policy, so keep the number of administrators small. Do not allow the cluster or the control computer.

### Offline computer with OpenSSL

This computer needs OpenSSL 3.5 or later. Check it with `openssl version`.

1. Make the key: `openssl genpkey -algorithm ML-DSA-65 -aes256 -out owner.pem`
2. Save the public key: `openssl pkey -in owner.pem -pubout -outform DER -out owner.der`
3. Copy only `owner.der` to the control computer.
4. Make an encrypted copy of `owner.pem`. Keep it in a second safe place.
5. In each ceremony, sign on the offline computer: `./signers/sign_file.sh to-sign.json ./signers/openssl.sh owner.pem`.
   [Section 5](#5-first-ceremony-party-setup) has all the steps.

### Another signer

Use your program with `./signers/sign_file.sh to-sign.json <your program>`. It gets the bytes to sign as hex, and prints the
3309-byte ML-DSA-65 signature as hex.

### Test your owner key

Do this test when you have the release, before you install the node. Without it, a problem with the key shows only in the first
ceremony, where all guardians must sign. Run these commands in `canton/guardian` on the computer that signs, with `owner.der` in
the same directory:

```
echo '{"74657374": ""}' > test-sign.json
./signers/sign_file.sh test-sign.json ./signers/aws_kms.sh <key ARN>
printf test > test.txt
printf '%b' "$(jq -r '.[]' test-sign.json | sed 's/../\\x&/g')" > test.sig
openssl pkeyutl -verify -rawin -pubin -keyform DER -inkey owner.der -in test.txt -sigfile test.sig
```

For another type of key, use its signer in the second command. The last command must print `Signature Verified Successfully`. It
needs OpenSSL 3.5 or later. You can run it on another computer that has `owner.der`, `test.txt` and `test.sig`.

## 2. Prepare the database and the KMS access

Decide these two values first:

- **The AWS region of the KMS for the node. You cannot change it later.** You choose the region, and `setup` asks for it. It can be a
  different region than the region of the cluster. If you can, use a region that few other guardians use. Then a failure of one
  region does not stop too many guardians. The guardians can compare their regions in the guardian channel.
- **The name of the gateway.** You need it only when `guardiand` runs outside the cluster. Choose a private DNS name, for example
  `canton.example.internal`. The certificate of the node contains this name.

First, prepare the login, `kubectl` and the storage class on the control computer:

1. Attach an AWS role to the control computer, with the permissions `eks:DescribeCluster` and `eks:ListAddons`. Give this role an
   [access entry](https://docs.aws.amazon.com/eks/latest/userguide/access-policies.html) in the cluster, with the policy
   `AmazonEKSClusterAdminPolicy`. The login of such a role renews itself, so that the scheduled backups continue.
2. Run `aws eks update-kubeconfig --region <region> --name <EKS cluster name>`. Use the role of the computer, not your own login.
3. Run `aws eks list-addons --cluster-name <EKS cluster name>`. Without EKS Auto Mode, the list must contain
   `eks-pod-identity-agent`, `aws-ebs-csi-driver` and `vpc-cni`.
4. Run `kubectl get storageclass`. If a class uses `ebs.csi.aws.com` or `ebs.csi.eks.amazonaws.com`, use the name of that class in
   `setup`, and continue with the database. If there is none, write this text to `gp3.yaml`. With EKS Auto Mode, use
   `ebs.csi.eks.amazonaws.com` as the provisioner.

   ```
   apiVersion: storage.k8s.io/v1
   kind: StorageClass
   metadata: {name: gp3}
   provisioner: ebs.csi.aws.com
   parameters: {type: gp3, encrypted: "true"}
   volumeBindingMode: WaitForFirstConsumer
   allowVolumeExpansion: true
   ```

5. Run `kubectl apply -f gp3.yaml`. The name of the class is `gp3`. `setup` asks for it.

Then prepare the database, the settings and the KMS access:

1. Make a Postgres server with the user `cnadmin` and the database `cantonnet`. Use it only for this node.
2. Allow connections to it only from the cluster.
3. Write the password of `cnadmin` to a file. Run `chmod 600` on the file.
4. Get the release that Wormhole Labs names, and keep all its files. The ceremonies also use files outside the directory
   `canton/guardian`. Go to that directory. Now you can [test your owner key](#test-your-owner-key).
5. Run `./guardian setup`. It asks for each setting, checks each answer and writes `guardian.conf`.
6. If `guardiand` runs outside the cluster, set `GUARDIAND_HOST` in `guardian.conf` to the name that you chose.
7. Run `./kubernetes/aws_kms_access.sh create <EKS cluster name>`. It makes an AWS role that only the Canton participant can use.
   Each `aws_kms_access.sh` command changes AWS permissions. Run it with your own administrator login. For example,
   write `AWS_PROFILE=<your profile> AWS_REGION=<region of the cluster>` before the command. Do not give these rights to the role of the control computer.

## 3. Install the node

1. Run `./guardian check`. Fix each line that starts with `PROBLEM`. When there is no such line, the network accepts your IP
   address. Before January 18, one `PROBLEM` line is expected: `this release installs Splice 0.11.0, but the network runs
   0.10.6`. MainNet gets version 0.11.0 on January 18. Fix the other lines, then run `check` again after the upgrade.
2. Tell Wormhole that `check` shows no problem. Wormhole sends you the onboarding secret when it is due. This needs your
   approval and MainNet allocation from the Canton Foundation. The secret works once and expires after 48 hours.
3. Run `./guardian setup` again. Now it asks only for the secret.
4. Run `./guardian up`. The first start can take 30 minutes. You can run this command again at any time.
5. Run `./kubernetes/aws_kms_access.sh lock`. From now on, the node can use only its own four keys, and can make none.
6. Send the file `guardian-info.json` to Wormhole Labs. `up` prints its path. The file holds no secret.
7. Post the `ownerFingerprint` and the `participantId` from this file in the guardian channel. The other guardians compare them in
   the first ceremony.

`up` makes the keys of the node first and checks them. It uses the onboarding secret only when each signing key is an
ML-DSA-65 key in the KMS.

**Never delete the KMS keys.** Without them, the node and its place in the Wormhole identity are lost. No backup has them.

## 4. Set up backups

1. Run `./guardian backup`. The node continues to run. The command copies the full database to the computer that runs it.
   In the test, 1.5 GB took 11 minutes. A backup can run for up to 24 hours, and you can sign during a backup.
2. Copy the file to encrypted storage that is not on the control computer. It holds the login secrets of the node and its data,
   but no private signing key. Also keep a copy of `guardian.conf`, `owner.der` and the file with the database password there. You
   need them when you lose the control computer.
3. Run the command every 4 hours, for example from a scheduler. The control computer keeps the last 12 files.
4. Watch `./guardian status`. It reports a problem when the last backup is older than 24 hours.

The node keeps its full history, so the database and the backups grow. An idle test node grew by 0.25 GB each day. At that rate,
after one year the database has 98 GB and 12 backups need 275 GB. A node with real messages grows faster.

A backup also needs free space of two times its size, and it stops when there is less. Thus a disk of 300 GB is enough for
approximately 10 months at that rate. `status` shows the free space. Make the disk larger before it is full.

A restore needs a backup that is less than 30 days old, and the same KMS keys. In the test, a restore of 1.5 GB took 7 minutes.
If a restore stops before the end, run the same command again.

## 5. First ceremony: party setup

This ceremony creates the shared Wormhole identity on Canton. Every guardian must sign.

1. Wormhole Labs sends you `party-setup-request.json`.
2. Run `./guardian sign party-setup-request.json`. The command shows the plan.
3. Compare each value with the table below. If a value differs, stop.
4. Post your digest in the guardian channel. Then paste the digest that another guardian posted. Do not take this
   digest from Wormhole Labs. The command writes the file `to-sign.json` and prints its path.
5. Copy `to-sign.json` to the computer that signs with your owner key. That computer also needs the directory `signers` of the
   release. Sign the file there with the command from [section 1](#1-make-your-owner-key).
6. Copy the file back. Run `./guardian sign party-setup-request.json --signatures to-sign.json`. The command asks for the digest
   again.
7. Send `party-setup-response.json` to Wormhole Labs.
8. Wait until Wormhole Labs reports that the party setup is complete. Then run `./guardian verify`.

Compare the plan with values that do not come from the request:

| Value | Expected |
| - | - |
| Guardians | 7. **The final list is not decided yet.** |
| Shared parties | `guardianGovernance`, `feeCustody`, `nttCustody`, `onboardingFeeAdmin` |
| Owner key threshold | 5 of 7 |
| Confirmation threshold | 5 of 7 |
| Owner key and participant of each guardian | The values that this guardian posted in the guardian channel |

**If the digests differ, stop.** The command signs nothing. Tell the other guardians and Wormhole Labs.

## 6. Second ceremony: genesis

This ceremony starts the Wormhole contracts. The request has an execution time. Sign before that time.

1. Wormhole Labs sends you `genesis-request.json`.
2. Run `./guardian sign genesis-request.json`. The command shows the guardian set and the fees.
3. Compare each value with the table below. If a value differs, stop. Then compare the digest as in the first ceremony.
4. Sign `to-sign.json` with your owner key and run the command again, as in steps 5 and 6 of the first ceremony.
5. Send `genesis-response.json` to Wormhole Labs.
6. Wait until Wormhole Labs reports genesis. Then run `./guardian verify`. If you did not sign in time, run
   `./guardian verify genesis-request.json` instead. This command asks for the digest of another guardian.

Compare the parameters with values that do not come from the request:

| Value | Expected |
| - | - |
| Guardian set | Index 8 with 19 guardians, as in the Wormhole contract on Ethereum on December 30, 2026. Read it again on the day of the ceremony. |
| Governance emitter | Chain 1, address `0000000000000000000000000000000000000000000000000000000000000004` |
| Message fee | 0 |
| Registration fee and replay root claim fee | 10 Canton Coin each, shown as `100000000000`. **Proposal, not final.** |
| Onboarding fee admin | The `onboardingFeeAdmin` party of the party setup. The command refuses each other party. |
| Fee instrument | In the release notes. **Not published yet.** |

Wormhole Labs publishes the final values in the public release notes before the ceremony. A person who does not prepare the
request approves them.

On Ethereum, call `getCurrentGuardianSetIndex()` and `getGuardianSet(8)` of the contract
`0x98f3c9e6E3fAce36bAAd05FE09d375Ef1464288B`.

## 7. Connect guardiand

`./guardian verify` writes these files to `guardiand` in your state directory:

| File | Use |
| - | - |
| `flags.txt` | Add these flags to `guardiand`. |
| `environment` | Add these variables to the environment of `guardiand`. The file holds a secret. |
| `canton.crt` | The certificate of your node. Install it as `/etc/wormhole-canton/canton.crt`. |

`guardiand` connects to the service `canton-gateway`, ports 5001 and 8443. When `guardiand` runs outside the cluster, make a
private load balancer for this service. Then point the DNS name from [section 2](#2-prepare-the-database-and-the-kms-access) to it.

To change the name later, set `GUARDIAND_HOST` in `guardian.conf` and run `./guardian up`. The node gets a new certificate. Then run
`./guardian verify`, copy the three files again and restart `guardiand`. The connection fails between these steps. `up` also
renews a certificate that expires in less than 60 days.

## 8. Optional: the Wormholescan feed

The feed gives Wormholescan a read-only copy of the Wormhole contracts. Wormholescan needs it from at least one guardian. It
starts after genesis. Tell Wormhole Labs if you want to run it.

## Daily operation

| Task | Command |
| - | - |
| Look at the health, the balance and the next step | `./guardian status` |
| Read the logs | `./guardian logs participant` |
| Install a new version | Get the new release. Then run `./guardian up`. |
| Stop the node | `./guardian stop` |

Use `./guardian status` for your monitoring, not only the health checks of Kubernetes. A node without access to its KMS keys
looks healthy to Kubernetes, but cannot sign. Do not leave the node off for more than 30 days.

You can install a new version before the network changes, and some network upgrades require that. The node cannot go back to the
old version. For that, you need the backup that `up` makes before the upgrade.

The node repairs itself in these cases. These are the times from the DevNet test:

| Failure | Result |
| - | - |
| The participant pod stops | Ready again after 15 seconds |
| A cluster server stops | Ready again after 2 to 3 minutes, when another server has free capacity |
| The network stops for 105 seconds | Connected again 3 seconds after the network returns |

The command `./guardian status` can report a network failure up to one minute late.

## Replace the control computer

The node continues to run without the control computer. Do these steps on a new one:

1. Install the same release. From your encrypted storage, copy `guardian.conf`, `owner.der`, the password file and the newest
   backup to it.
2. Run `./guardian recover-state <backup.tar>`. It changes nothing in the cluster.
3. Run `./guardian status`.

## Move to a new cluster

Wormhole Labs has not tested a move to a different cluster yet. Tell Wormhole Labs before you start. Do these steps on the control
computer:

1. Prepare the new cluster as in [Before you start](#before-you-start), and an empty Postgres server. Use the same AWS account,
   because the KMS keys of the node stay in it. Give the new cluster the same outbound IP address, or ask for the approval of a
   new one.
2. Stop the scheduler of the backups. Then run `./guardian stop`. Two running copies of one node can lose data, so do not start the
   old node again.
3. Run `./guardian backup`. This last backup has all the data of the stopped node.
4. Move the files of the old node away: `mv ~/wormhole-canton ~/wormhole-canton.old`. If you set `STATE_DIR` in `guardian.conf`,
   use that directory. `restore` refuses to start while the directory exists.
5. Set the new cluster and the new database server in `guardian.conf`.
6. Run `./kubernetes/aws_kms_access.sh create <EKS cluster name>`.
7. Run `./guardian restore <backup.tar>` with the backup of step 3.
8. Run `./kubernetes/aws_kms_access.sh lock`. Then run `./guardian status`, and start the scheduler again.
9. If `guardiand` runs outside the cluster, make a private load balancer for the service `canton-gateway` in the new cluster. Then
   point the DNS name from [section 2](#2-prepare-the-database-and-the-kms-access) to it. The node keeps its certificate, so
   `guardiand` needs no new files.

## Problems

| Message | Action |
| - | - |
| `the cluster has no storage class` | Make the class, or correct `STORAGE_CLASS` in `guardian.conf`. See [section 2](#2-prepare-the-database-and-the-kms-access). |
| `network operators that answer: 0` | The network operators do not accept your IP address yet. Did you send the address with the allowlisting form after your approval? If yes, wait, then run `./guardian check` again. |
| `this release installs Splice ..., but the network runs ...` | Do not run `./guardian up`. Before the MainNet upgrade on January 18, this is expected: wait, then run `./guardian check` again. After the upgrade, ask Wormhole Labs for the correct release. |
| `the sponsor rejected the onboarding secret` | Ask Wormhole Labs for a new secret. Run `./guardian setup` to save it. Then run `./guardian up` again. |
| `the node is not ready` | Run `./guardian up` again. If it fails again, send the output of `./guardian logs validator` to Wormhole Labs. |
| `the execution time of the request has passed` | Ask Wormhole Labs for a new genesis request. Sign the new one. |
| `The node cannot send to the network now` | The node used its free network traffic. Wait 20 minutes, then run the same command again. |
| `the node has no connection to the Canton network` | Check the outbound connection of the cluster. The node connects again without a command. |
| `the node cannot sign with its KMS keys` | Check the role of the service account `canton-participant`. |
| `the last backup is older than 24 hours` | Run `./guardian backup`, and find out why the scheduler did not. |
| `BACKUP_DIR has ... MB of free space` | Move old backups to other storage, or make the disk larger. |
| `The TLS certificate needs a renewal` | Run `./guardian up`, then `./guardian verify`. Copy the new `canton.crt` and restart `guardiand`. |
| `does not belong to it` | This is not the control computer of your node. See [Replace the control computer](#replace-the-control-computer). |
| `the digests differ` | Stop. Tell the other guardians and Wormhole Labs. |
| `is not in the KMS`, or `not ML-DSA-65` | Stop. Do not use the onboarding secret. Send the output to Wormhole Labs. |

# ML-DSA-44 key registry for Solana

This program checks `SchemeMLDSA44` guardian signatures on Solana (whitepaper 0018). It does the same task as `ethereum/mldsa`.

> **Warning:** This is research code. It has no audit. Do not deploy it to mainnet.

## Scheme

- FIPS 204 ML-DSA-44, pure mode.
- Context string: empty.
- VAA digest: `keccak256(keccak256(body))`.
- Signed message: `keccak256("vaa_digest_00000000000000000000000|" ‖ digest)`. The prefix is the VAA prefix of the Guardian Signer whitepaper (0009).
- Key commitment: `keccak256(pk)` of the 1,312-byte public key.

The program uses the `solana-ml-dsa` crate, version `0.1.0`, in SHAKE mode (`TURBO = false`). The program uses only SHAKE mode, because TurboSHAKE mode does not agree with FIPS 204.

## Accounts

Each key has one prepared-key account. Its address is the PDA `["mldsa44_prepared_key", commitment]`.

| Offset | Size | Field |
|---:|---:|---|
| 0 | 8 | Discriminator `MLDSA044` |
| 8 | 32 | Key commitment |
| 40 | 1 | PDA bump |
| 41 | 1 | State: 0 = allocating, 1 = ready |
| 42 | 1 | Prepared-key layout version: 1 |
| 43 | 5 | Zero |
| 48 | 20,544 | Prepared key (`PreparedVerifyingKey`) |

The account has 20,592 bytes. The 48-byte header keeps the prepared key on a 4-byte boundary. The program reads the prepared key in place.

## Instructions

Each instruction has one exact length. The program rejects all other lengths.

| Tag | Instruction | Data | Accounts |
|---:|---|---|---|
| 0 | `AllocatePreparedKeyAccount` | Commitment (32 bytes) | Payer (signer, writable), prepared key (writable), System Program |
| 1 | `PreparePublishedKey` | Public key (1,312 bytes) | Prepared key (writable) |
| 2 | `VerifyDigestSignature` | Commitment, digest, signature (32 + 32 + 2,420 bytes) | Prepared key |

To publish a key, send one transaction with these instructions: `Allocate`, `Allocate`, `Prepare`. One instruction can increase an account by a maximum of 10,240 bytes. Thus the account needs two `Allocate` instructions.

The first `Allocate` creates the account and pays the full rent. `Prepare` makes sure that `keccak256(pk)` is equal to the commitment. Then it derives the prepared key on chain and sets the state to ready. You can send each instruction again safely. After the account is ready, each instruction makes no change.

Anyone can publish a key. The verifier trusts the prepared-key bytes. Thus the program accepts prepared-key bytes only from an account that it derived on chain from the committed key.

`VerifyDigestSignature` makes these checks, in this sequence:

1. The registry owns the account.
2. The header is valid and the layout version is 1.
3. The account has exactly 20,592 bytes.
4. The state is ready.
5. The commitment is equal to the requested commitment.
6. The address is the PDA of the commitment.

Then the program calculates the signed message from the digest and checks the signature.

If the signature is correct, the instruction sets the return data to one byte, `[1]`. If the signature is not correct, the instruction fails with `InvalidSignature` and the transaction fails. A caller must accept the signature only if both of these conditions are true:

- The return data is `[1]`.
- The program ID of the return data is the registry program ID.

Read the return data immediately after the call to the registry. Each call to a program clears the return data.

Each call checks one signature. The Core bridge integration will count the quorum.

## Requirements

- SBPF v3. The compute-unit numbers below are for SBPF v3.
- v1 transactions (4,096 bytes). A `VerifyDigestSignature` transaction has 2,708 bytes. This is more than the 1,232-byte limit of legacy and v0 transactions.

## Measured cost

These numbers come from Mollusk with platform-tools v1.56 and SBPF v3.

| Operation | Compute units | v1 transaction |
|---|---:|---:|
| Publish a key (`Allocate`, `Allocate`, `Prepare`) | 1,101,222 | 1,648 bytes |
| Check one signature | 263,207 to 263,821 | 2,708 bytes |
| Check 13 signatures, one in each transaction | 3,426,322 in total | 13 transactions |

The cost of a signature check changes with the signature. Rent for one prepared-key account is about 0.1442 SOL. The program has no instruction that closes an account. If you allocate an account for an incorrect commitment, you cannot get its rent back.

## Test

1. Build the program:

   ```sh
   cargo-build-sbf --tools-version v1.56 --arch v3 --manifest-path programs/mldsa44-key-registry/Cargo.toml -- --locked
   ```

2. Run the tests:

   ```sh
   cargo test --locked --release -- --test-threads=1
   ```

The tests use the fixtures in `ethereum/mldsa/test/fixtures`. Thus both chains use the same vectors.

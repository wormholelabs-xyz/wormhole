#!/usr/bin/env python3
"""
Builds vectors.json, the single fixture read by test/WormholeMLDSA44.t.sol.

Sources:
  * NIST ACVP ML-DSA-44 pure-mode sigVer and sigGen vectors, and Google's
    Wycheproof mldsa_44_verify_test.json, both as stored in the upstream
    Fireblocks repository (see ../../README.md for the pinned commit). Pass a
    checkout of that commit with --upstream.
  * wormhole_vectors.json, produced by node/hack/mldsa44_vectors.

For every public key it also records the SHA-256 of the prepared key that the
vendored prepare.py builds, so the test can check the registry's on-chain
derivation byte for byte. (SHA-256 because the Python standard library has no
Keccak-256; the test hashes the deployed code with the sha256 precompile.)

Standard library only. Usage, from ethereum/mldsa:

  python3 test/fixtures/generate.py --upstream /path/to/evm-ml-dsa-verifier
"""
import argparse
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "vendor", "fireblocks", "prepare"))

import prepare  # noqa: E402

PK_SIZE = 1312


def hx(b):
    return "0x" + b.hex()


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--upstream", required=True, help="checkout of the pinned upstream commit")
    parser.add_argument("--wormhole", default=os.path.join(HERE, "wormhole_vectors.json"))
    parser.add_argument("--out", default=os.path.join(HERE, "vectors.json"))
    args = parser.parse_args()

    keys = []  # list of pk bytes, in first-seen order
    key_index = {}
    vectors = []

    def key(pk):
        if pk not in key_index:
            key_index[pk] = len(keys)
            keys.append(pk)
        return key_index[pk]

    # digest: for Wormhole vectors, the VAA digest that msg was derived from,
    # to check through the registry's ISchemeVerifier interface; else empty.
    def add(pk, ctx, msg, sig, valid, source, digest=b""):
        vectors.append(
            {
                "key": key(pk),
                "ctx": hx(ctx),
                "digest": hx(digest),
                "msg": hx(msg),
                "sig": hx(sig),
                "valid": valid,
                "source": source,
            }
        )

    acvp = json.load(open(os.path.join(args.upstream, "tools/fixtures/acvp_data/mldsa44.json")))
    for section in ("sigVer", "sigGen"):
        for t in acvp[section]["pure"]:
            add(
                bytes.fromhex(t["pk"]),
                bytes.fromhex(t["context"]),
                bytes.fromhex(t["message"]),
                bytes.fromhex(t["signature"]),
                t.get("testPassed", True),
                "acvp %s tcId %d" % (section, t["tcId"]),
            )

    wp = json.load(open(os.path.join(args.upstream, "test/vectors/wycheproof/mldsa_44_verify_test.json")))
    for group in wp["testGroups"]:
        pk = bytes.fromhex(group["publicKey"])
        for t in group["tests"]:
            if t["result"] not in ("valid", "invalid"):
                raise SystemExit("unexpected Wycheproof result %r" % t["result"])
            add(
                pk,
                bytes.fromhex(t.get("ctx", "")),
                bytes.fromhex(t["msg"]),
                bytes.fromhex(t["sig"]),
                t["result"] == "valid",
                "wycheproof tcId %d: %s" % (t["tcId"], t["comment"]),
            )

    # Wormhole vectors all use the empty context.
    wh = json.load(open(args.wormhole))
    for t in wh["vectors"]:
        add(
            bytes.fromhex(wh["keys"][t["key"]][2:]),
            b"",
            bytes.fromhex(t["msg"][2:]),
            bytes.fromhex(t["sig"][2:]),
            t["valid"],
            "wormhole: " + t["comment"],
            digest=bytes.fromhex(t["digest"][2:]),
        )

    out_keys = []
    for pk in keys:
        if len(pk) == PK_SIZE:
            blob_sha256 = hx(hashlib.sha256(prepare.build(pk)).digest())
        else:
            blob_sha256 = hx(bytes(32))  # the registry must refuse this key
        out_keys.append({"pk": hx(pk), "publishable": len(pk) == PK_SIZE, "blobSha256": blob_sha256})

    with open(args.out, "w") as f:
        json.dump({"numKeys": len(out_keys), "numVectors": len(vectors), "keys": out_keys, "vectors": vectors}, f, indent=1)
        f.write("\n")
    print("wrote %d keys and %d vectors to %s" % (len(out_keys), len(vectors), args.out))


if __name__ == "__main__":
    main()

#!/usr/bin/env node
//
// Ed25519 keypair and signing helper for guardianGovernance owner keys. Local stand-in for guardian custody.
// generate: SubjectPublicKeyInfo DER public key and PKCS8 DER private key.
// sign: raw 64-byte Ed25519 signature over a hash.
// Production: replace `sign` with the custody system (hex hash in, hex signature out); callers depend on that contract only.
'use strict';
const crypto = require('crypto');
const fs = require('fs');

const [, , cmd, ...args] = process.argv;

function generate(prefix) {
  const { publicKey, privateKey } = crypto.generateKeyPairSync('ed25519');
  const pubDer = publicKey.export({ type: 'spki', format: 'der' });
  const privDer = privateKey.export({ type: 'pkcs8', format: 'der' });
  fs.writeFileSync(`${prefix}.pub`, pubDer);
  fs.writeFileSync(`${prefix}.key`, privDer, { mode: 0o600 });
  process.stdout.write(`${prefix}.pub\n${prefix}.key\n`);
}

function sign(keyFile, hashHex) {
  const privDer = fs.readFileSync(keyFile);
  const privateKey = crypto.createPrivateKey({ key: privDer, format: 'der', type: 'pkcs8' });
  const msg = Buffer.from(hashHex, 'hex');
  const sig = crypto.sign(null, msg, privateKey);
  process.stdout.write(sig.toString('hex') + '\n');
}

if (cmd === 'generate' && args.length === 1) {
  generate(args[0]);
} else if (cmd === 'sign' && args.length === 2) {
  sign(args[0], args[1]);
} else {
  console.error('usage: guardian_key_tool.js generate <prefix> | sign <keyfile.key> <hashHex>');
  process.exit(1);
}

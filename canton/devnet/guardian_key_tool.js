#!/usr/bin/env node
//
// ML-DSA-65 (FIPS 204, pure, empty context) keypair and signing helper for guardian namespace owner keys. Local
// stand-in for guardian custody. Needs Node.js with ML-DSA in its crypto module (Node 24.7 or later).
// generate: SubjectPublicKeyInfo DER public key (1974 bytes) and PKCS8 DER private key.
// sign: raw 3309-byte ML-DSA-65 signature over a hash, as lowercase hex. Signing is hedged: two signatures of one
// hash differ.
// Production: replace `sign` with the custody system (hex hash in, hex signature out); callers depend on that contract only.
'use strict';
const crypto = require('crypto');
const fs = require('fs');

const ML_DSA_65_PUBLIC_KEY_SPKI_BYTES = 1974;
const ML_DSA_65_SIGNATURE_BYTES = 3309;
const LOWERCASE_HEX_PATTERN = /^([0-9a-f]{2})+$/;

const [, , command, ...commandArguments] = process.argv;

function failWith(message) {
  process.stderr.write(`guardian_key_tool.js: ${message}\n`);
  process.exit(1);
}

function generateMlDsa65KeyPair() {
  try {
    return crypto.generateKeyPairSync('ml-dsa-65');
  } catch (error) {
    return failWith(`Node.js ${process.version} cannot generate ML-DSA-65 keys (${error.message}); use Node 24.7 or later`);
  }
}

function generate(keyFilePrefix) {
  const { publicKey, privateKey } = generateMlDsa65KeyPair();
  const publicKeyDer = publicKey.export({ type: 'spki', format: 'der' });
  if (publicKeyDer.length !== ML_DSA_65_PUBLIC_KEY_SPKI_BYTES) {
    failWith(`the public key has ${publicKeyDer.length} bytes, expected ${ML_DSA_65_PUBLIC_KEY_SPKI_BYTES}`);
  }
  const privateKeyDer = privateKey.export({ type: 'pkcs8', format: 'der' });
  fs.writeFileSync(`${keyFilePrefix}.pub`, publicKeyDer);
  fs.writeFileSync(`${keyFilePrefix}.key`, privateKeyDer, { mode: 0o600 });
  process.stdout.write(`${keyFilePrefix}.pub\n${keyFilePrefix}.key\n`);
}

function sign(privateKeyFile, hashHex) {
  if (!LOWERCASE_HEX_PATTERN.test(hashHex)) failWith(`the hash '${hashHex}' is not lowercase hex of whole bytes`);
  const privateKey = crypto.createPrivateKey({ key: fs.readFileSync(privateKeyFile), format: 'der', type: 'pkcs8' });
  if (privateKey.asymmetricKeyType !== 'ml-dsa-65') {
    failWith(`${privateKeyFile} is a ${privateKey.asymmetricKeyType} key, expected ml-dsa-65`);
  }
  const signature = crypto.sign(null, Buffer.from(hashHex, 'hex'), privateKey);
  if (signature.length !== ML_DSA_65_SIGNATURE_BYTES) {
    failWith(`the signature has ${signature.length} bytes, expected ${ML_DSA_65_SIGNATURE_BYTES}`);
  }
  process.stdout.write(signature.toString('hex') + '\n');
}

if (command === 'generate' && commandArguments.length === 1) {
  generate(commandArguments[0]);
} else if (command === 'sign' && commandArguments.length === 2) {
  sign(commandArguments[0], commandArguments[1]);
} else {
  failWith('usage: guardian_key_tool.js generate <prefix> | sign <keyfile.key> <hashHex>');
}

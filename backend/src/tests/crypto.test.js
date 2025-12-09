import { test } from 'node:test';
import assert from 'node:assert';
import { encrypt, decrypt } from '../utils/crypto.js';

test('encryption and decryption work correctly', () => {
  const original = 'Sensitive user data';
  const encrypted = encrypt(original);
  const decrypted = decrypt(encrypted);
  
  assert.notStrictEqual(encrypted, original);
  assert.strictEqual(decrypted, original);
});

test('null values handled correctly', () => {
  assert.strictEqual(encrypt(null), null);
  assert.strictEqual(decrypt(null), null);
});

test('encrypted format contains iv, authTag, and ciphertext', () => {
  const encrypted = encrypt('test');
  const parts = encrypted.split(':');
  assert.strictEqual(parts.length, 3);
});

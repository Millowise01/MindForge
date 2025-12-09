import { test } from 'node:test';
import assert from 'node:assert';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

test('password hashing works correctly', async () => {
  const password = 'testPassword123';
  const hash = await bcrypt.hash(password, 10);
  const valid = await bcrypt.compare(password, hash);
  assert.strictEqual(valid, true);
});

test('JWT token generation and verification', () => {
  const payload = { userId: 'test-user-id' };
  const secret = 'test-secret';
  const token = jwt.sign(payload, secret, { expiresIn: '1h' });
  const decoded = jwt.verify(token, secret);
  assert.strictEqual(decoded.userId, payload.userId);
});

test('invalid JWT token throws error', () => {
  assert.throws(() => {
    jwt.verify('invalid-token', 'test-secret');
  });
});

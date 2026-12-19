// TESTS.JS - tests avec node:test et node:assert
// Lancer : node --test TESTS.JS   (Ctrl+T dans Zero Node.js Developer)
'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { somme, moyenne, estPremier } = require('./MATH.JS');

test('somme', () => {
  assert.equal(somme(1, 2, 3), 6);
  assert.equal(somme(), 0);
});

test('moyenne', () => {
  assert.equal(moyenne([2, 4, 6]), 4);
  assert.throws(() => moyenne([]), RangeError);
});

test('nombres premiers', () => {
  assert.deepEqual([2, 3, 4, 5, 9, 11].filter(estPremier), [2, 3, 5, 11]);
});

test('asynchrone', async () => {
  const v = await Promise.resolve(42);
  assert.strictEqual(v, 42);
});

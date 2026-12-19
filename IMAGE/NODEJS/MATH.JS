// MATH.JS - petit module CommonJS (utilise par TESTS.JS)
'use strict';

function somme(...nombres) {
  return nombres.reduce((a, b) => a + b, 0);
}

function moyenne(liste) {
  if (liste.length === 0) throw new RangeError('liste vide');
  return somme(...liste) / liste.length;
}

function estPremier(n) {
  if (n < 2) return false;
  for (let d = 2; d * d <= n; d++) if (n % d === 0) return false;
  return true;
}

module.exports = { somme, moyenne, estPremier };

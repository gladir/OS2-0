// ASYNC.JS - promesses, async / await, Promise.all
// Lancer : node ASYNC.JS
'use strict';

const { setTimeout: attendre } = require('node:timers/promises');

async function tache(nom, ms) {
  await attendre(ms);
  console.log(`${nom} terminée (${ms} ms)`);
  return nom.length;
}

async function main() {
  console.time('total');
  const r = await Promise.all([tache('lecture', 300), tache('calcul', 100), tache('envoi', 200)]);
  console.log('Résultats :', r);

  try {
    await Promise.reject(new Error('échec volontaire'));
  } catch (e) {
    console.log('Erreur attrapée :', e.message);
  }
  console.timeEnd('total');
}

main();

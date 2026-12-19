// QUESTION.JS - lire au clavier (readline) : tapez dans la zone Entree
// de la fenetre Sortie, puis Entree
'use strict';

const readline = require('node:readline/promises');
const { stdin: input, stdout: output } = require('node:process');

async function main() {
  const rl = readline.createInterface({ input, output });
  const nom = await rl.question('Votre nom ? ');
  const age = Number(await rl.question('Votre âge ? '));
  console.log(`Bonjour ${nom} ! Dans 10 ans vous aurez ${age + 10} ans.`);
  rl.close();
}

main();

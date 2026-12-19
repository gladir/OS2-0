// LIREFICH.JS - fichiers avec fs/promises (async / await)
// Lancer : node LIREFICH.JS
'use strict';

const fs = require('node:fs/promises');
const path = require('node:path');

async function main() {
  const fichier = path.join(process.cwd(), 'NOTES.TXT');
  const lignes = ['première ligne', 'deuxième ligne', `écrit le ${new Date().toLocaleString()}`];

  await fs.writeFile(fichier, lignes.join('\n') + '\n', 'utf8');
  console.log('Écrit :', fichier);

  const texte = await fs.readFile(fichier, 'utf8');
  texte.trim().split('\n').forEach((l, i) => console.log(`${i + 1}: ${l}`));

  const info = await fs.stat(fichier);
  console.log(`Taille : ${info.size} octets`);

  const entrees = await fs.readdir(process.cwd());
  console.log('Fichiers .JS :', entrees.filter((n) => /\.js$/i.test(n)).join(', '));
}

main().catch((err) => {
  console.error('Erreur :', err.message);
  process.exitCode = 1;
});

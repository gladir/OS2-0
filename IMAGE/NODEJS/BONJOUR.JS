// BONJOUR.JS - premier programme Node.js
// Lancer : node BONJOUR.JS Marie Paul   (F5 dans Zero Node.js Developer)
'use strict';

const os = require('node:os');

const noms = process.argv.slice(2);
const qui = noms.length > 0 ? noms.join(' et ') : 'le monde';

console.log(`Bonjour, ${qui} !`);
console.log(`Node.js ${process.version} sur ${os.platform()} (${os.arch()})`);
console.log('Répertoire courant :', process.cwd());

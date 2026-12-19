// SERVEUR.JS - serveur HTTP avec le module http
// Lancer : node SERVEUR.JS, puis ouvrir http://localhost:3000/
// Arreter : Ctrl+C (ou Maj+F5 dans Zero Node.js Developer)
'use strict';

const http = require('node:http');

const port = Number(process.env.PORT) || 3000;
let visites = 0;

const serveur = http.createServer((req, res) => {
  visites++;
  console.log(`${new Date().toISOString()} ${req.method} ${req.url}`);
  if (req.url === '/json') {
    res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
    res.end(JSON.stringify({ message: 'Bonjour', visites }));
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(`<h1>Bonjour depuis Zero Node.js</h1><p>Visite n° ${visites}</p>`);
});

serveur.listen(port, () => {
  console.log(`Serveur en écoute sur http://localhost:${port}/`);
});

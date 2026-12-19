// EVENEMNT.JS - EventEmitter : emettre et ecouter des evenements
// Lancer : node EVENEMNT.JS
'use strict';

const { EventEmitter } = require('node:events');

class Minuteur extends EventEmitter {
  demarrer(n, ms) {
    let reste = n;
    const id = setInterval(() => {
      reste--;
      this.emit('tic', n - reste);
      if (reste === 0) {
        clearInterval(id);
        this.emit('fin', n);
      }
    }, ms);
  }
}

const m = new Minuteur();
m.on('tic', (i) => console.log(`tic ${i}`));
m.once('fin', (n) => console.log(`Terminé après ${n} tics.`));
m.demarrer(5, 300);

// CLASSES.JS - classes, heritage, getters, champs prives
// Lancer : node CLASSES.JS
'use strict';

class Forme {
  #nom;
  constructor(nom) { this.#nom = nom; }
  get nom() { return this.#nom; }
  aire() { return 0; }
  toString() { return `${this.nom} : aire ${this.aire().toFixed(2)}`; }
}

class Cercle extends Forme {
  constructor(r) { super('cercle'); this.r = r; }
  aire() { return Math.PI * this.r ** 2; }
}

class Rectangle extends Forme {
  constructor(l, h) { super('rectangle'); this.l = l; this.h = h; }
  aire() { return this.l * this.h; }
}

const formes = [new Cercle(1), new Rectangle(3, 4), new Cercle(2.5)];
formes.forEach((f) => console.log(String(f)));
const total = formes.reduce((s, f) => s + f.aire(), 0);
console.log(`Aire totale : ${total.toFixed(2)}`);
console.log(formes.map((f) => f.nom));

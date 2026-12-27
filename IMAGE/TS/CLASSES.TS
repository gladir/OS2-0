// CLASSES.TS - classes, heritage, accesseurs, membres statiques, abstract

abstract class Forme {
  static nombre = 0;
  constructor(public readonly nom: string) {
    Forme.nombre++;
  }
  abstract aire(): number;
  decrire(): string {
    return `${this.nom} : aire ${this.aire().toFixed(2)}`;
  }
}

class Cercle extends Forme {
  constructor(private rayon: number) {
    super("cercle");
  }
  aire(): number {
    return Math.PI * this.rayon * this.rayon;
  }
  get diametre(): number {
    return this.rayon * 2;
  }
}

class Rectangle extends Forme {
  constructor(protected largeur: number, protected hauteur: number) {
    super("rectangle");
  }
  aire(): number {
    return this.largeur * this.hauteur;
  }
}

class Carre extends Rectangle {
  constructor(cote: number) {
    super(cote, cote);
  }
  decrire(): string {
    return "carré, " + super.decrire();
  }
}

const formes: Forme[] = [new Cercle(1), new Rectangle(2, 3), new Carre(4)];
for (const f of formes) console.log(f.decrire());
console.log("Formes créées :", Forme.nombre);
console.log("Diamètre :", new Cercle(2.5).diametre);
const total = formes.reduce((somme, f) => somme + f.aire(), 0);
console.log("Aire totale :", Math.round(total * 100) / 100);

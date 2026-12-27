// GENERIQ.TS - generiques, contraintes, interfaces generiques

interface Comparable<T> {
  comparer(autre: T): number;
}

class Pile<T> {
  private elements: T[] = [];
  empiler(x: T): this {
    this.elements.push(x);
    return this;
  }
  depiler(): T | undefined {
    return this.elements.pop();
  }
  get taille(): number {
    return this.elements.length;
  }
}

function maximum<T extends Comparable<T>>(liste: T[]): T | undefined {
  let m: T | undefined = undefined;
  for (const x of liste) {
    if (m === undefined || x.comparer(m) > 0) m = x;
  }
  return m;
}

class Version implements Comparable<Version> {
  constructor(public majeure: number, public mineure: number) {}
  comparer(v: Version): number {
    return this.majeure - v.majeure || this.mineure - v.mineure;
  }
  toString(): string {
    return `${this.majeure}.${this.mineure}`;
  }
}

function paire<A, B>(a: A, b: B): [A, B] {
  return [a, b];
}

const p = new Pile<number>().empiler(1).empiler(2).empiler(3);
console.log("taille", p.taille, "sommet", p.depiler());
const versions = [new Version(3, 0), new Version(4, 5), new Version(4, 0)];
console.log("Plus récente :", String(maximum(versions)));
const [systeme, numero] = paire("Warp", 4);
console.log(systeme, numero);
const carres = [1, 2, 3, 4].map<number>(n => n * n);
console.log(carres);

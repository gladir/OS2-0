// OUTILS.TS - module importe par CALCUL.TS

export const VERSION = "1.0";

export function factorielle(n: number): number {
  return n <= 1 ? 1 : n * factorielle(n - 1);
}

export function fibonacci(n: number): number[] {
  const r: number[] = [0, 1];
  while (r.length < n) r.push(r[r.length - 1] + r[r.length - 2]);
  return r.slice(0, n);
}

export default class Statistiques {
  constructor(private valeurs: number[]) {}
  moyenne(): number {
    return this.valeurs.reduce((a, b) => a + b, 0) / this.valeurs.length;
  }
  maximum(): number {
    return Math.max(...this.valeurs);
  }
}

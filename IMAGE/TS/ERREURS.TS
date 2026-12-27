// ERREURS.TS - erreurs volontaires : tsc les signale avec leur code
//   ERREURS.TS(6,7): error TS2322: Type 'string' is not assignable to type 'number'.

let compteur: number = 0;
compteur = compteur + 1;
const nom: number = "OS2-Zero";
function carre(x: number): number {
  return x * x;
}
console.log(carre("3"));
console.log(carre(2, 3));
const point = { x: 1, y: 2 };
console.log(point.z);
console.log(inconnu);

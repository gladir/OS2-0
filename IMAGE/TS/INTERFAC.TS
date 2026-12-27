// INTERFAC.TS - interfaces, types, unions discriminees, retrecissement

interface Personne {
  nom: string;
  age: number;
  courriel?: string;
}

interface Employe extends Personne {
  poste: string;
}

type Resultat =
  | { genre: "ok"; valeur: number }
  | { genre: "erreur"; message: string };

function diviser(a: number, b: number): Resultat {
  if (b === 0) return { genre: "erreur", message: "division par zéro" };
  return { genre: "ok", valeur: a / b };
}

function afficher(r: Resultat): void {
  if (r.genre === "ok") console.log("résultat :", r.valeur);
  else console.log("erreur :", r.message);
}

function presenter(p: Personne | string): string {
  if (typeof p === "string") return p.toUpperCase();
  return `${p.nom} (${p.age} ans)${p.courriel ? " <" + p.courriel + ">" : ""}`;
}

const e: Employe = { nom: "Sylvie", age: 34, poste: "analyste" };
console.log(presenter(e), "-", e.poste);
console.log(presenter("invité"));
afficher(diviser(10, 4));
afficher(diviser(1, 0));
const { nom, ...reste } = e;
console.log(nom, reste);
const annuaire: Record<string, Personne> = { a: { nom: "Ana", age: 20 } };
console.log(annuaire["a"]?.nom ?? "inconnu", annuaire["b"]?.nom ?? "inconnu");

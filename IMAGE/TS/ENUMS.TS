// ENUMS.TS - enum numeriques et chaines, const enum, union de litteraux

enum Direction { Nord, Est, Sud, Ouest }
enum Couleur { Rouge = "rouge", Vert = "vert", Bleu = "bleu" }
const enum Taille { Petit = 1, Moyen = 2, Grand = 4 }

type Saison = "printemps" | "été" | "automne" | "hiver";

function tourner(d: Direction): Direction {
  return (d + 1) % 4;
}

function temperature(s: Saison): string {
  switch (s) {
    case "été": return "chaud";
    case "hiver": return "froid";
    default: return "doux";
  }
}

let d = Direction.Nord;
for (let i = 0; i < 5; i++) {
  console.log(i, Direction[d]);
  d = tourner(d);
}
console.log(Couleur.Vert, Object.keys(Couleur));
console.log("Taille", Taille.Moyen | Taille.Grand);
const saisons: Saison[] = ["printemps", "été", "automne", "hiver"];
console.log(saisons.map(s => `${s}=${temperature(s)}`).join(", "));

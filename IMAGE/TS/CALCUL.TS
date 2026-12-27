// CALCUL.TS - modules : tsc CALCUL.TS compile aussi OUTILS.TS
//   tsc --platform os2 CALCUL.TS : un seul CALCUL.EXE avec les deux modules

import Statistiques, { factorielle, fibonacci, VERSION } from "./OUTILS";

console.log("Outils version", VERSION);
for (let n = 1; n <= 10; n += 3) console.log(`${n}! = ${factorielle(n)}`);
const fib = fibonacci(12);
console.log("Fibonacci :", fib.join(" "));
const st = new Statistiques(fib);
console.log("moyenne", st.moyenne().toFixed(3), "maximum", st.maximum());
const pairs = fib.filter(x => x % 2 === 0);
console.log("pairs :", pairs, "somme", pairs.reduce((a, b) => a + b, 0));

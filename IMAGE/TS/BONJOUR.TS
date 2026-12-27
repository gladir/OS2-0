// BONJOUR.TS - premier programme TypeScript pour OS2-Zero
//   tsc BONJOUR.TS               -> BONJOUR.JS (node BONJOUR.JS)
//   tsc --platform os2 BONJOUR.TS -> BONJOUR.EXE (OS/2), aussi win et dos

function salue(nom: string): string {
  return `Bonjour, ${nom} !`;
}

const systemes: string[] = ["OS2-Zero", "OS/2 Warp", "Windows", "MS-DOS"];
for (const s of systemes) {
  console.log(salue(s));
}
console.log("Longueur totale :", systemes.join("").length);

// EXCEPT.TS - exceptions, try/catch/finally, classes d'erreurs

class ErreurSolde extends Error {
  constructor(public manque: number) {
    super(`solde insuffisant (il manque ${manque})`);
    this.name = "ErreurSolde";
  }
}

class Compte {
  private solde = 0;
  deposer(m: number): void {
    if (m <= 0) throw new RangeError("montant invalide : " + m);
    this.solde += m;
  }
  retirer(m: number): void {
    if (m > this.solde) throw new ErreurSolde(m - this.solde);
    this.solde -= m;
  }
  get valeur(): number { return this.solde; }
}

const c = new Compte();
const operations: Array<[string, number]> = [["dépôt", 100], ["retrait", 30], ["retrait", 200], ["dépôt", -5]];
for (const [op, m] of operations) {
  try {
    if (op === "dépôt") c.deposer(m); else c.retirer(m);
    console.log(op, m, "-> solde", c.valeur);
  } catch (e) {
    if (e instanceof ErreurSolde) console.log("refusé :", e.message, "/ manque", e.manque);
    else if (e instanceof Error) console.log(e.name + " :", e.message);
  } finally {
    console.log("  opération terminée");
  }
}
const donnees = JSON.parse('{"nom":"OS2-Zero","versions":[3,4]}');
console.log(donnees.nom, donnees.versions.length, JSON.stringify(donnees));

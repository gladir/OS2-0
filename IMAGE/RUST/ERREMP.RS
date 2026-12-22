// ERREMP.RS - exemple VOLONTAIREMENT faux : le verificateur d'emprunts de
// RUSTC refuse ce programme (comme rustc). Compiler pour voir les messages :
//   RUSTC ERREMP.RS
// Erreurs attendues :
//   ligne 12 : emprunt d'une valeur deplacee (E0382)
//   ligne 16 : emprunt mutable pendant un emprunt partage (E0502)
//   ligne 20 : affectation d'une variable non mutable (E0384)
fn main() {
    let s = String::from("texte");
    let t = s;
    println!("{}", t);
    println!("{}", s);

    let mut v = vec![1, 2, 3];
    let premier = &v[0];
    v.push(4);
    println!("{}", premier);

    let n = 5;
    n = 6;
    println!("{}", n);
}

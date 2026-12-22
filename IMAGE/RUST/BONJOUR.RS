// BONJOUR.RS - premier programme Rust pour RUSTC (OS2-Zero)
// Compilation : RUSTC BONJOUR.RS        (OS/2, par defaut)
//               RUSTC /T:WIN BONJOUR.RS (Windows)
//               RUSTC /T:DOS BONJOUR.RS (MS-DOS)

fn main() {
    println!("Bonjour, le monde !");
    let nom = "OS2-Zero";
    let annee = 2026;
    println!("Rust compilé par RUSTC sur {} en {}.", nom, annee);
    for i in 1..=3 {
        println!("Ligne {} : {} x {} = {}", i, i, i, i * i);
    }
}

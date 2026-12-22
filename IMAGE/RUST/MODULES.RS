// MODULES.RS - modules : en ligne, dans un fichier (mod geom; -> GEOM.RS),
// visibilite (pub), use et chemins
mod geom;

mod outils {
    pub mod texte {
        pub fn encadrer(s: &str) -> String {
            let bord = "-".repeat(s.chars().count() + 4);
            format!("{}\n| {} |\n{}", bord, s, bord)
        }
    }
    pub fn carre(x: i32) -> i32 { x * x }
    #[allow(dead_code)]
    fn prive() {}
}

use geom::{Point, distance};
use outils::texte::encadrer;

fn main() {
    println!("{}", encadrer("Modules Rust"));
    let a = Point::origine();
    let b = Point::new(3.0, 4.0);
    println!("distance de {:?} à {:?} = {}", a, b, distance(&a, &b));
    println!("milieu = {:?}", geom::milieu(&a, &b));
    println!("carré(12) = {}", outils::carre(12));
    println!("aire du cercle unité = {:.5}", geom::formes::aire_cercle(1.0));
    println!("{}", geom::VERSION);
}

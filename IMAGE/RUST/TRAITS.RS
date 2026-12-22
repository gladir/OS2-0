// TRAITS.RS - traits, generiques, objets dyn Trait, surcharge d'operateurs
use std::fmt;
use std::ops::{Add, Mul};

trait Forme {
    fn nom(&self) -> String;
    fn aire(&self) -> f64;
    fn perimetre(&self) -> f64;
    fn decrire(&self) -> String {
        format!("{} : aire {:.2}, périmètre {:.2}", self.nom(), self.aire(), self.perimetre())
    }
}

struct Cercle { r: f64 }
struct Rectangle { l: f64, h: f64 }
struct Triangle { a: f64, b: f64, c: f64 }

impl Forme for Cercle {
    fn nom(&self) -> String { String::from("Cercle") }
    fn aire(&self) -> f64 { std::f64::consts::PI * self.r * self.r }
    fn perimetre(&self) -> f64 { 2.0 * std::f64::consts::PI * self.r }
}

impl Forme for Rectangle {
    fn nom(&self) -> String { "Rectangle".to_string() }
    fn aire(&self) -> f64 { self.l * self.h }
    fn perimetre(&self) -> f64 { 2.0 * (self.l + self.h) }
}

impl Forme for Triangle {
    fn nom(&self) -> String { "Triangle".into() }
    fn aire(&self) -> f64 {
        let s = self.perimetre() / 2.0;
        (s * (s - self.a) * (s - self.b) * (s - self.c)).sqrt()
    }
    fn perimetre(&self) -> f64 { self.a + self.b + self.c }
}

#[derive(Debug, Clone, Copy, PartialEq)]
struct Vecteur { x: i32, y: i32 }

impl Add for Vecteur {
    type Output = Vecteur;
    fn add(self, o: Vecteur) -> Vecteur { Vecteur { x: self.x + o.x, y: self.y + o.y } }
}

impl Mul<i32> for Vecteur {
    type Output = Vecteur;
    fn mul(self, k: i32) -> Vecteur { Vecteur { x: self.x * k, y: self.y * k } }
}

impl fmt::Display for Vecteur {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "({}, {})", self.x, self.y)
    }
}

trait Animal {
    const PATTES: u32;
    fn cri(&self) -> &'static str;
}
struct Chien;
struct Oiseau;
impl Animal for Chien { const PATTES: u32 = 4; fn cri(&self) -> &'static str { "Ouaf" } }
impl Animal for Oiseau { const PATTES: u32 = 2; fn cri(&self) -> &'static str { "Cui-cui" } }

fn presenter<A: Animal>(a: &A, nom: &str) {
    println!("{} : {} pattes, fait \"{}\"", nom, A::PATTES, a.cri());
}

fn plus_grand<T: PartialOrd + Copy>(v: &[T]) -> T {
    let mut m = v[0];
    for &x in v.iter() {
        if x > m { m = x; }
    }
    m
}

fn total_aires(formes: &[Box<dyn Forme>]) -> f64 {
    formes.iter().map(|f| f.aire()).sum()
}

fn fabrique(n: u32) -> impl Fn(i32) -> i32 {
    move |x| x * n as i32
}

fn main() {
    let formes: Vec<Box<dyn Forme>> = vec![
        Box::new(Cercle { r: 1.5 }),
        Box::new(Rectangle { l: 3.0, h: 4.0 }),
        Box::new(Triangle { a: 3.0, b: 4.0, c: 5.0 }),
    ];
    for f in &formes {
        println!("{}", f.decrire());
    }
    println!("Aire totale : {:.3}", total_aires(&formes));

    let a = Vecteur { x: 1, y: 2 };
    let b = Vecteur { x: 10, y: -4 };
    println!("{} + {} = {}", a, b, a + b);
    println!("{} * 3 = {}", a, a * 3);
    println!("{:?}", a + b * 2);
    println!("égaux ? {}", a == Vecteur { x: 1, y: 2 });

    presenter(&Chien, "Chien");
    presenter(&Oiseau, "Oiseau");

    println!("max entiers = {}", plus_grand(&[3, 9, 2, 7]));
    println!("max réels = {}", plus_grand(&[1.5, -2.0, 0.25]));
    println!("max car. = {}", plus_grand(&['a', 'z', 'm']));

    let triple = fabrique(3);
    println!("triple(14) = {}", triple(14));
}

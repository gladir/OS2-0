// ERREURS.RS - gestion des erreurs : Result, Option, operateur ?, erreurs propres
use std::fmt;
use std::num::ParseIntError;

#[derive(Debug)]
enum ErreurCalc {
    Vide,
    Analyse(ParseIntError),
    DivisionParZero,
    Negatif(i64),
}

impl fmt::Display for ErreurCalc {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            ErreurCalc::Vide => write!(f, "entrée vide"),
            ErreurCalc::Analyse(e) => write!(f, "nombre invalide ({})", e),
            ErreurCalc::DivisionParZero => write!(f, "division par zéro"),
            ErreurCalc::Negatif(n) => write!(f, "valeur négative : {}", n),
        }
    }
}

impl From<ParseIntError> for ErreurCalc {
    fn from(e: ParseIntError) -> Self { ErreurCalc::Analyse(e) }
}

fn lire(s: &str) -> Result<i64, ErreurCalc> {
    let t = s.trim();
    if t.is_empty() { return Err(ErreurCalc::Vide); }
    let n: i64 = t.parse()?;
    if n < 0 { Err(ErreurCalc::Negatif(n)) } else { Ok(n) }
}

fn diviser(a: &str, b: &str) -> Result<i64, ErreurCalc> {
    let x = lire(a)?;
    let y = lire(b)?;
    if y == 0 { return Err(ErreurCalc::DivisionParZero); }
    Ok(x / y)
}

fn racine_entiere(n: i64) -> Option<i64> {
    if n < 0 { return None; }
    let mut r = 0;
    while (r + 1) * (r + 1) <= n { r += 1; }
    Some(r)
}

fn somme_racines(a: i64, b: i64) -> Option<i64> {
    Some(racine_entiere(a)? + racine_entiere(b)?)
}

fn main() {
    let cas = [("84", "4"), ("7", "0"), ("abc", "2"), ("", "5"), ("-9", "3"), ("100", " 7 ")];
    for (a, b) in cas.iter() {
        match diviser(a, b) {
            Ok(q) => println!("{:>5} / {:<5} = {}", a, b, q),
            Err(e) => println!("{:>5} / {:<5} : erreur : {}", a, b, e),
        }
    }
    println!("{:?}", diviser("1", "x"));
    println!("somme_racines(16, 81) = {:?}", somme_racines(16, 81));
    println!("somme_racines(16, -1) = {:?}", somme_racines(16, -1));
    let v: Result<Vec<i32>, _> = "1 2 3".split(' ').map(|s| s.parse::<i32>()).collect();
    println!("{:?}", v);
    let w: Result<Vec<i32>, _> = "1 deux 3".split(' ').map(|s| s.parse::<i32>()).collect();
    println!("{:?}", w.is_err());
    let o: Option<i32> = None;
    println!("unwrap_or : {}, map : {:?}", o.unwrap_or(-1), Some(4).map(|x| x * 2));
    println!("ok_or : {:?}", o.ok_or("rien"));
    let r: Result<i32, String> = Err("problème".to_string());
    println!("unwrap_or_else : {}", r.unwrap_or_else(|e| e.len() as i32));
    std::panic::set_hook(Box::new(|_| {}));   // panique silencieuse
    let resultat = std::panic::catch_unwind(|| {
        let v: Vec<i32> = Vec::new();
        v[3]
    });
    let _ = std::panic::take_hook();
    println!("panique rattrapée : {}", resultat.is_err());
    let x: u8 = 200;
    println!("checked_add : {:?}, wrapping_add : {}, saturating_add : {}",
        x.checked_add(100), x.wrapping_add(100), x.saturating_add(100));
}

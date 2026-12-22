// PROPRIO.RS - propriete, emprunts, durees de vie, Rc, RefCell, Drop
use std::cell::{Cell, RefCell};
use std::rc::Rc;

struct Ressource { nom: String }

impl Drop for Ressource {
    fn drop(&mut self) {
        println!("libération de {}", self.nom);
    }
}

fn plus_long<'a>(a: &'a str, b: &'a str) -> &'a str {
    if a.len() >= b.len() { a } else { b }
}

fn ajouter(v: &mut Vec<i32>, x: i32) { v.push(x); }

fn longueur(s: &String) -> usize { s.len() }

fn prendre(s: String) -> String {
    let mut t = s;
    t.push_str(" (modifié)");
    t
}

#[derive(Debug)]
struct Noeud {
    valeur: i32,
    enfants: RefCell<Vec<Rc<Noeud>>>,
}

struct Premier<'a> { mot: &'a str }

impl<'a> Premier<'a> {
    fn nouveau(texte: &'a str) -> Premier<'a> {
        Premier { mot: texte.split(' ').next().unwrap_or("") }
    }
}

fn main() {
    let s1 = String::from("bonjour");
    let s2 = s1.clone();
    let s3 = prendre(s1);
    println!("{} / {}", s2, s3);
    println!("longueur de s2 : {}", longueur(&s2));

    let mut v = Vec::new();
    ajouter(&mut v, 1);
    ajouter(&mut v, 2);
    {
        let r = &v;
        println!("v = {:?}, premier = {}", r, r[0]);
    }
    v.push(3);
    println!("v = {:?}", v);

    let a = String::from("chaîne longue");
    let res;
    {
        let b = String::from("court");
        res = plus_long(a.as_str(), b.as_str()).to_string();
    }
    println!("plus longue : {}", res);

    let p = Premier::nouveau("Rust est sûr");
    println!("premier mot : {}", p.mot);

    {
        let _x = Ressource { nom: "A".to_string() };
        let y = Ressource { nom: "B".to_string() };
        println!("dans le bloc");
        drop(y);
        println!("fin du bloc");
    }

    let partage = Rc::new(Ressource { nom: "partagée".to_string() });
    let copie = Rc::clone(&partage);
    println!("compteur Rc = {}", Rc::strong_count(&partage));
    drop(copie);
    println!("compteur Rc = {}", Rc::strong_count(&partage));

    let feuille = Rc::new(Noeud { valeur: 3, enfants: RefCell::new(vec![]) });
    let racine = Rc::new(Noeud { valeur: 5, enfants: RefCell::new(vec![]) });
    racine.enfants.borrow_mut().push(Rc::clone(&feuille));
    println!("racine {} a {} enfant(s), valeur {}", racine.valeur, racine.enfants.borrow().len(),
        racine.enfants.borrow()[0].valeur);

    let c = Cell::new(10);
    c.set(c.get() + 1);
    println!("Cell = {}", c.get());

    let mut boite = Box::new(41);
    *boite += 1;
    println!("Box = {}", boite);
    let mut x = 5;
    let rx = &mut x;
    *rx *= 2;
    println!("x = {}", x);
    println!("fin de main");
}

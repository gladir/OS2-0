// ENUMS.RS - enumerations, match, Option, if let, while let, let else
#[derive(Debug, Clone, PartialEq)]
enum Jeton {
    Nombre(f64),
    Op(char),
    ParG,
    ParD,
}

#[derive(Debug)]
enum Expr {
    Num(f64),
    Bin(Box<Expr>, char, Box<Expr>),
}

fn analyser_lex(s: &str) -> Vec<Jeton> {
    let mut v = Vec::new();
    let c: Vec<char> = s.chars().collect();
    let mut i = 0;
    while i < c.len() {
        let ch = c[i];
        match ch {
            ' ' => { i += 1; }
            '0'..='9' | '.' => {
                let deb = i;
                while i < c.len() && (c[i].is_ascii_digit() || c[i] == '.') { i += 1; }
                let t: String = c[deb..i].iter().collect();
                v.push(Jeton::Nombre(t.parse().unwrap()));
            }
            '+' | '-' | '*' | '/' => { v.push(Jeton::Op(ch)); i += 1; }
            '(' => { v.push(Jeton::ParG); i += 1; }
            ')' => { v.push(Jeton::ParD); i += 1; }
            _ => panic!("caractère inattendu : {}", ch),
        }
    }
    v
}

struct Analyseur { j: Vec<Jeton>, p: usize }

impl Analyseur {
    fn voir(&self) -> Option<&Jeton> { self.j.get(self.p) }
    fn expr(&mut self) -> Expr {
        let mut g = self.terme();
        while let Some(Jeton::Op(o)) = self.voir().cloned() {
            if o != '+' && o != '-' { break; }
            self.p += 1;
            let d = self.terme();
            g = Expr::Bin(Box::new(g), o, Box::new(d));
        }
        g
    }
    fn terme(&mut self) -> Expr {
        let mut g = self.facteur();
        loop {
            match self.voir() {
                Some(Jeton::Op(o)) if *o == '*' || *o == '/' => {
                    let o = *o;
                    self.p += 1;
                    let d = self.facteur();
                    g = Expr::Bin(Box::new(g), o, Box::new(d));
                }
                _ => break,
            }
        }
        g
    }
    fn facteur(&mut self) -> Expr {
        let j = self.j[self.p].clone();
        self.p += 1;
        match j {
            Jeton::Nombre(n) => Expr::Num(n),
            Jeton::ParG => {
                let e = self.expr();
                self.p += 1;
                e
            }
            autre => panic!("jeton inattendu {:?}", autre),
        }
    }
}

fn evaluer(e: &Expr) -> f64 {
    match e {
        Expr::Num(n) => *n,
        Expr::Bin(g, op, d) => {
            let (a, b) = (evaluer(g), evaluer(d));
            match op {
                '+' => a + b,
                '-' => a - b,
                '*' => a * b,
                '/' => a / b,
                _ => unreachable!(),
            }
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
enum Jour { Lundi = 1, Mardi, Mercredi, Jeudi, Vendredi, Samedi, Dimanche }

impl Jour {
    fn depuis(n: u8) -> Option<Jour> {
        use Jour::*;
        let tous = [Lundi, Mardi, Mercredi, Jeudi, Vendredi, Samedi, Dimanche];
        tous.iter().copied().find(|j| *j as u8 == n)
    }
    fn fin_de_semaine(self) -> bool { matches!(self, Jour::Samedi | Jour::Dimanche) }
}

fn premier_pair(v: &[i32]) -> Option<i32> {
    let Some(&x) = v.iter().find(|x| *x % 2 == 0) else {
        return None;
    };
    Some(x * 10)
}

fn main() {
    for s in ["1 + 2 * 3", "(1 + 2) * 3", "10 / 4 - 0.5", "2 * (3 + 4) * 5"] {
        let j = analyser_lex(s);
        let mut a = Analyseur { j, p: 0 };
        let e = a.expr();
        println!("{} = {}", s, evaluer(&e));
    }
    let e = Expr::Bin(Box::new(Expr::Num(1.0)), '+', Box::new(Expr::Num(2.5)));
    println!("{:?}", e);

    for n in [1u8, 5, 6, 7, 9] {
        match Jour::depuis(n) {
            Some(j) => println!("{} -> {:?} (fin de semaine : {})", n, j, j.fin_de_semaine()),
            None => println!("{} -> aucun jour", n),
        }
    }
    println!("Mardi < Jeudi : {}", Jour::Mardi < Jour::Jeudi);

    if let Some(v) = premier_pair(&[3, 5, 8, 10]) {
        println!("premier pair x 10 = {}", v);
    }
    println!("{:?}", premier_pair(&[1, 3, 5]));

    let mut pile = vec![1, 2, 3];
    while let Some(sommet) = pile.pop() {
        print!("{} ", sommet);
    }
    println!();

    let n = 42;
    let texte = match n {
        0 => "zéro",
        1..=9 => "petit",
        10 | 20 | 30 => "rond",
        x if x % 2 == 0 => "pair",
        _ => "autre",
    };
    println!("{} est {}", n, texte);
}

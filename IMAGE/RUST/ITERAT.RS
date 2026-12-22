// ITERAT.RS - fermetures et iterateurs
struct Fibonacci { a: u64, b: u64 }

impl Iterator for Fibonacci {
    type Item = u64;
    fn next(&mut self) -> Option<u64> {
        let r = self.a;
        self.a = self.b;
        self.b += r;
        Some(r)
    }
}

fn appliquer<F: Fn(i32) -> i32>(f: F, v: i32) -> i32 { f(v) }

fn compose<A, B, C>(f: impl Fn(A) -> B, g: impl Fn(B) -> C) -> impl Fn(A) -> C {
    move |x| g(f(x))
}

fn main() {
    let v: Vec<i32> = (1..=10).collect();
    let carres: Vec<i32> = v.iter().map(|x| x * x).collect();
    println!("carrés : {:?}", carres);
    let pairs: Vec<&i32> = v.iter().filter(|x| *x % 2 == 0).collect();
    println!("pairs : {:?}", pairs);
    println!("somme = {}, produit = {}", v.iter().sum::<i32>(), v.iter().product::<i32>());
    println!("max = {:?}, min = {:?}", v.iter().max(), v.iter().min());

    let fib: Vec<u64> = Fibonacci { a: 0, b: 1 }.take(15).collect();
    println!("Fibonacci : {:?}", fib);
    let grand = Fibonacci { a: 0, b: 1 }.skip_while(|&x| x < 1000).next().unwrap();
    println!("premier Fibonacci >= 1000 : {}", grand);

    let mots = vec!["pomme", "banane", "cerise", "datte"];
    for (i, m) in mots.iter().enumerate() {
        println!("{} : {} ({} lettres)", i, m, m.len());
    }
    let longs: Vec<String> = mots.iter().filter(|m| m.len() > 5).map(|m| m.to_uppercase()).collect();
    println!("longs : {:?}", longs);
    let total: usize = mots.iter().map(|m| m.len()).sum();
    println!("lettres au total : {}", total);

    let noms = ["Ada", "Bob", "Cléo"];
    let ages = [36, 25, 41];
    for (n, a) in noms.iter().zip(ages.iter()) {
        println!("{} a {} ans", n, a);
    }
    let tout = noms.iter().zip(ages.iter()).fold(String::new(), |acc, (n, a)| {
        if acc.is_empty() { format!("{}={}", n, a) } else { format!("{}, {}={}", acc, n, a) }
    });
    println!("{}", tout);

    let mut compteur = 0;
    let mut incremente = || { compteur += 5; compteur };
    incremente();
    incremente();
    println!("compteur = {}", compteur);

    let double = |x| x * 2;
    println!("appliquer(double, 21) = {}", appliquer(double, 21));
    let f = compose(|x: i32| x + 1, |y: i32| y * 10);
    println!("compose(+1, *10)(4) = {}", f(4));

    println!("tous positifs : {}", v.iter().all(|&x| x > 0));
    println!("un multiple de 7 : {}", v.iter().any(|&x| x % 7 == 0));
    println!("position de 6 : {:?}", v.iter().position(|&x| x == 6));
    let rev: Vec<i32> = v.iter().rev().step_by(3).cloned().collect();
    println!("inverse par pas de 3 : {:?}", rev);
    let morceaux: Vec<Vec<i32>> = v.chunks(4).map(|c| c.to_vec()).collect();
    println!("morceaux : {:?}", morceaux);
    let fenetres: Vec<i32> = v.windows(3).map(|w| w.iter().sum()).collect();
    println!("fenêtres : {:?}", fenetres);
    let (petits, grands): (Vec<i32>, Vec<i32>) = v.iter().partition(|&&x| x <= 5);
    println!("{:?} | {:?}", petits, grands);
    let aplati: Vec<i32> = vec![vec![1, 2], vec![3], vec![]].into_iter().flatten().collect();
    println!("aplati : {:?}", aplati);
    let chaine: Vec<i32> = (1..4).chain(7..9).collect();
    println!("chaîné : {:?}", chaine);
}

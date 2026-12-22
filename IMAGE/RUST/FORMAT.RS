// FORMAT.RS - mise en forme : format!, largeur, precision, bases, Debug
#[derive(Debug, Clone, Default)]
struct Article { nom: String, prix: f64, quantite: u32 }

fn main() {
    let pi = 3.14159265358979;
    println!("[{}] [{:.2}] [{:8.3}] [{:<8.1}] [{:^9.0}] [{:+.4}]", pi, pi, pi, pi, pi, pi);
    println!("[{:5}] [{:<5}] [{:^5}] [{:>5}] [{:05}] [{:+}]", 42, 42, 42, 42, 42, 42);
    println!("[{:x}] [{:X}] [{:o}] [{:b}] [{:#x}] [{:#b}] [{:08b}]", 255, 255, 8, 5, 255, 5, 19);
    println!("[{:*^11}] [{:-<6}] [{:>w$}]", "milieu", "a", "droite", w = 9);
    let nom = "Ada";
    let age = 36;
    println!("{nom} a {age} ans ; {0} {1} {0}", "x", "y");
    println!("{:e} {:e} {:.3e}", 1234.5, 0.00012, 6.02214076e23);
    println!("{} {} {} {}", 1.0, 0.1 + 0.2, 1e21, 1.5e-7);
    println!("{} {} {}", f64::MAX, f64::MIN_POSITIVE, -0.0);
    println!("{} {} {}", f64::NAN, f64::INFINITY, -f64::INFINITY);
    println!("{:?} {:?} {:?}", 1.0f64, 0.25f32, 100.0f32 / 3.0);
    println!("{} {} {}", i64::MAX, i64::MIN, u64::MAX);
    println!("{} {}", i128::MAX, u128::MAX);
    println!("{:?} {:?} {:?}", 'é', "guillemets \"et\" tab\t", Some("x"));
    let a = Article { nom: "Stylo".into(), prix: 1.25, quantite: 12 };
    println!("{:?}", a);
    println!("{:#?}", a);
    println!("{:?}", Article::default());
    let t = (1, "deux", 3.0, [4, 5], vec![(6, 'z')]);
    println!("{:?}", t);
    let s = format!("{:>10}|{:<10}|", "droite", "gauche");
    println!("{} ({} car.)", s, s.len());
    let mut sortie = String::new();
    use std::fmt::Write;
    for i in 0..3 {
        write!(sortie, "<{}>", i).unwrap();
    }
    writeln!(sortie, " fin").unwrap();
    print!("{}", sortie);
    eprintln!("ceci va sur la sortie d'erreur");
    println!("{}", format!("{:.0} {:.0} {:.0} {:.1}", 0.5, 1.5, 2.5, 0.05));
    println!("{:10.3}|{:<10.3e}|", 2.0f64.sqrt(), 12345.678);
    println!("{}", 255u8 as char);
    println!("{}", "ok".repeat(3));
}

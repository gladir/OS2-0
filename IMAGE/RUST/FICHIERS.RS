// FICHIERS.RS - fichiers, repertoires et arguments (std::fs, std::io, std::env)
use std::env;
use std::fs;
use std::fs::File;
use std::io::{self, BufRead, BufReader, Write};

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().collect();
    println!("{} argument(s) après le nom du programme", args.len() - 1);
    for (i, a) in args.iter().enumerate().skip(1) {
        println!("  argument {} : {}", i, a);
    }

    let nom = "ESSAI.TXT";
    {
        let mut f = File::create(nom)?;
        writeln!(f, "première ligne")?;
        writeln!(f, "deuxième ligne")?;
        for i in 1..=3 {
            writeln!(f, "ligne {} : {}", i + 2, i * 111)?;
        }
    }
    let contenu = fs::read_to_string(nom)?;
    println!("{} octets lus", contenu.len());
    let f = File::open(nom)?;
    let lecteur = BufReader::new(f);
    for (n, ligne) in lecteur.lines().enumerate() {
        println!("{:2}: {}", n + 1, ligne?);
    }
    let mut f = fs::OpenOptions::new().append(true).open(nom)?;
    f.write_all(b"ajout final\n")?;
    drop(f);
    let lignes = fs::read_to_string(nom)?.lines().count();
    println!("après ajout : {} lignes", lignes);
    let meta = fs::metadata(nom)?;
    println!("taille : {} octets, fichier : {}", meta.len(), meta.is_file());

    fs::create_dir("ESSAIREP")?;
    fs::write("ESSAIREP/A.TXT", "a")?;
    fs::write("ESSAIREP/B.TXT", "bb")?;
    let mut noms: Vec<String> = fs::read_dir("ESSAIREP")?
        .map(|e| e.unwrap().file_name().to_string_lossy().to_string())
        .collect();
    noms.sort();
    println!("ESSAIREP contient : {:?}", noms);
    fs::remove_file("ESSAIREP/A.TXT")?;
    fs::remove_file("ESSAIREP/B.TXT")?;
    fs::remove_dir("ESSAIREP")?;
    fs::remove_file(nom)?;
    match File::open("ABSENT.TXT") {
        Ok(_) => println!("inattendu"),
        Err(e) => println!("ABSENT.TXT : {:?}", e.kind()),
    }

    print!("Votre nom ? ");
    io::stdout().flush()?;
    let mut ligne = String::new();
    let n = io::stdin().read_line(&mut ligne)?;
    if n == 0 {
        println!("(aucune entrée)");
    } else {
        println!("Bonjour, {} !", ligne.trim());
    }
    Ok(())
}

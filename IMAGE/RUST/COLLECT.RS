// COLLECT.RS - collections de la bibliotheque standard
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet, VecDeque};

fn main() {
    // Vec
    let mut v = vec![5, 3, 8, 1, 9, 2];
    v.push(7);
    v.sort();
    println!("Vec triée : {:?} (taille {})", v, v.len());
    v.retain(|&x| x != 8);
    v.insert(0, 100);
    v.dedup();
    println!("après retain/insert : {:?}", v);
    println!("contient 9 : {}, recherche 7 : {:?}", v.contains(&9), v[1..].binary_search(&7));
    v.sort_by(|a, b| b.cmp(a));
    println!("ordre décroissant : {:?}", v);

    // VecDeque
    let mut f: VecDeque<&str> = VecDeque::new();
    f.push_back("b");
    f.push_back("c");
    f.push_front("a");
    println!("file : {:?}, avant = {:?}", f, f.front());
    f.pop_front();
    println!("file après pop_front : {:?}", f);

    // HashMap (affichage trie pour un resultat stable)
    let texte = "le chat et le chien et le lapin";
    let mut freq: HashMap<&str, i32> = HashMap::new();
    for mot in texte.split_whitespace() {
        *freq.entry(mot).or_insert(0) += 1;
    }
    let mut cles: Vec<_> = freq.iter().collect();
    cles.sort();
    println!("fréquences : {:?}", cles);
    println!("« le » : {:?}, « souris » : {:?}", freq.get("le"), freq.get("souris"));
    if let Some(n) = freq.get_mut("chat") { *n += 10; }
    println!("chat = {}", freq["chat"]);
    freq.remove("lapin");
    println!("taille = {}", freq.len());

    // BTreeMap
    let mut notes = BTreeMap::new();
    notes.insert("Zoé", 17);
    notes.insert("Adam", 12);
    notes.insert("Marc", 15);
    for (nom, n) in &notes {
        println!("{:<5} {:>3}", nom, n);
    }
    let premiers: Vec<_> = notes.keys().take(2).collect();
    println!("premières clés : {:?}", premiers);
    println!("moyenne : {:.2}", notes.values().sum::<i32>() as f64 / notes.len() as f64);

    // HashSet / BTreeSet
    let a: HashSet<i32> = [1, 2, 3, 4].iter().cloned().collect();
    let b: HashSet<i32> = [3, 4, 5].iter().cloned().collect();
    let mut inter: Vec<_> = a.intersection(&b).collect();
    inter.sort();
    let mut uni: Vec<_> = a.union(&b).collect();
    uni.sort();
    println!("intersection : {:?}, union : {:?}", inter, uni);
    let s: BTreeSet<char> = "mississippi".chars().collect();
    println!("lettres : {:?}", s);

    // String
    let mut t = String::from("Rust");
    t.push_str(" sur OS/2");
    t.push('!');
    println!("{} ({} octets)", t, t.len());
    println!("majuscules : {}", t.to_uppercase());
    println!("remplacé : {}", t.replace("OS/2", "OS2-Zero"));
    let parties: Vec<&str> = "a,b,,c".split(',').collect();
    println!("{:?}", parties);
    println!("trim : [{}]", "   espaces   ".trim());
    println!("commence par Ru : {}, trouve « sur » : {:?}", t.starts_with("Ru"), t.find("sur"));
    let inverse: String = "été".chars().rev().collect();
    println!("inverse : {}", inverse);
    let nombres: Vec<i32> = "10 20 x 30".split(' ').filter_map(|s| s.parse().ok()).collect();
    println!("nombres : {:?}", nombres);
}

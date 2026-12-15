// Exemple de Zero C# pour OS2-Zero
// ITERAT.CS : iterateurs (yield return) et sequences paresseuses.
//
// Dans Zero C#, chaque iterateur est une coroutine avec sa propre
// pile (64 Ko sous OS/2 et Windows, 16 Ko sous DOS) : on peut donc
// ecrire des iterateurs recursifs comme ParcoursArbre ci-dessous.

using System;
using System.Collections.Generic;
using System.Linq;

class Noeud
{
    public int Valeur;
    public Noeud Gauche, Droite;
    public Noeud(int v) { Valeur = v; }

    public void Inserer(int v)
    {
        if (v < Valeur) { if (Gauche == null) Gauche = new Noeud(v); else Gauche.Inserer(v); }
        else { if (Droite == null) Droite = new Noeud(v); else Droite.Inserer(v); }
    }
}

class Programme
{
    // suite infinie : on n'en prend que ce qu'il faut
    static IEnumerable<long> Fibonacci()
    {
        long a = 0, b = 1;
        while (true)
        {
            yield return a;
            long t = a + b; a = b; b = t;
        }
    }

    // un iterateur avec un parametre et yield break
    static IEnumerable<int> Diviseurs(int n)
    {
        if (n <= 0) yield break;
        for (int d = 1; d <= n; d++)
            if (n % d == 0) yield return d;
    }

    // parcours infixe d'un arbre binaire, recursif
    static IEnumerable<int> ParcoursArbre(Noeud n)
    {
        if (n == null) yield break;
        foreach (int v in ParcoursArbre(n.Gauche)) yield return v;
        yield return n.Valeur;
        foreach (int v in ParcoursArbre(n.Droite)) yield return v;
    }

    static void Main()
    {
        Console.WriteLine("Fibonacci : " + string.Join(" ", Fibonacci().Take(15)));
        Console.WriteLine("Premier terme > 1000000 : " + Fibonacci().First(x => x > 1000000));
        Console.WriteLine("Diviseurs de 120 : " + string.Join(" ", Diviseurs(120)));

        var racine = new Noeud(50);
        foreach (int v in new[] { 30, 70, 20, 40, 60, 80, 35, 65 })
            racine.Inserer(v);
        Console.Write("Arbre trie :");
        foreach (int v in ParcoursArbre(racine))
            Console.Write(" " + v);
        Console.WriteLine();

        // un enumerateur a la main
        IEnumerator<int> it = Diviseurs(28).GetEnumerator();
        int somme = 0;
        while (it.MoveNext())
            if (it.Current != 28) somme += it.Current;
        Console.WriteLine($"28 est parfait : {somme == 28}");
    }
}

// Exemple de Zero C# pour OS2-Zero
// COLLECT.CS : generiques et collections : List<T>, Dictionary<K,V>,
// Queue<T>, Stack<T>, HashSet<T>, et une classe generique a soi.

using System;
using System.Collections.Generic;

// une classe generique avec une contrainte
class Boite<T> where T : IComparable<T>
{
    private readonly List<T> elements = new List<T>();
    public void Ajouter(T x) => elements.Add(x);
    public T Maximum()
    {
        T m = elements[0];
        foreach (T x in elements)
            if (x.CompareTo(m) > 0) m = x;
        return m;
    }
    public int Nombre => elements.Count;
}

class Programme
{
    // une methode generique
    static void Echanger<T>(ref T a, ref T b) { T t = a; a = b; b = t; }

    static void Main()
    {
        // List<T>
        var nombres = new List<int> { 42, 7, 19, 3, 88, 21 };
        nombres.Add(10);
        nombres.Sort();
        Console.WriteLine("Tries : " + string.Join(", ", nombres));
        nombres.Reverse();
        Console.WriteLine("Inverses : " + string.Join(", ", nombres));
        Console.WriteLine($"Indice de 19 : {nombres.IndexOf(19)}, contient 5 : {nombres.Contains(5)}");

        // Dictionary<K,V> : compter les mots d'une phrase
        string phrase = "le chat et le chien et le canari";
        var compte = new Dictionary<string, int>();
        foreach (string mot in phrase.Split(' '))
        {
            if (compte.TryGetValue(mot, out int n)) compte[mot] = n + 1;
            else compte[mot] = 1;
        }
        foreach (KeyValuePair<string, int> kv in compte)
            Console.WriteLine($"  {kv.Key,-7} {kv.Value}");

        // Queue<T> et Stack<T>
        var file = new Queue<string>();
        file.Enqueue("premier"); file.Enqueue("deuxieme"); file.Enqueue("troisieme");
        var pile = new Stack<string>();
        while (file.Count > 0) pile.Push(file.Dequeue());
        Console.Write("Pile :");
        while (pile.Count > 0) Console.Write(" " + pile.Pop());
        Console.WriteLine();

        // HashSet<T>
        var a = new HashSet<int> { 1, 2, 3, 4, 5 };
        var b = new HashSet<int> { 4, 5, 6, 7 };
        a.IntersectWith(b);
        Console.WriteLine("Intersection : " + string.Join(" ", a));

        // classe et methode generiques
        var mots = new Boite<string>();
        mots.Ajouter("pomme"); mots.Ajouter("zeste"); mots.Ajouter("kiwi");
        var reels = new Boite<double>();
        reels.Ajouter(2.5); reels.Ajouter(-1); reels.Ajouter(9.75);
        Console.WriteLine($"Maximum : {mots.Maximum()} (sur {mots.Nombre}) et {reels.Maximum()}");
        int x = 1, y = 2;
        Echanger(ref x, ref y);
        Console.WriteLine($"Apres l'echange : x = {x}, y = {y}");
    }
}

// Exemple de Zero C# pour OS2-Zero
// REQUETES.CS : LINQ (Where, Select, OrderBy, GroupBy, Sum, Average,
// First, Any, All...) sur une petite liste d'eleves.

using System;
using System.Collections.Generic;
using System.Linq;

record Eleve(string Nom, string Classe, int Note);

class Programme
{
    static void Main()
    {
        var eleves = new List<Eleve>
        {
            new Eleve("Alice", "A", 17), new Eleve("Bruno", "B", 12),
            new Eleve("Chloe", "A", 9),  new Eleve("David", "B", 15),
            new Eleve("Emma", "A", 13),  new Eleve("Felix", "C", 18),
            new Eleve("Gaelle", "C", 11)
        };

        // filtrer, trier, projeter
        var recus = eleves.Where(e => e.Note >= 12)
                          .OrderByDescending(e => e.Note)
                          .Select(e => $"{e.Nom} ({e.Note})");
        Console.WriteLine("Recus : " + string.Join(", ", recus));

        // agregats
        Console.WriteLine($"Moyenne generale : {eleves.Average(e => e.Note):F2}");
        Console.WriteLine($"Meilleure note : {eleves.Max(e => e.Note)}, total : {eleves.Sum(e => e.Note)}");
        Console.WriteLine($"Quelqu'un sous 10 ? {eleves.Any(e => e.Note < 10)}  Tous au-dessus de 5 ? {eleves.All(e => e.Note > 5)}");

        // regrouper par classe
        foreach (var groupe in eleves.GroupBy(e => e.Classe).OrderBy(g => g.Key))
        {
            Console.WriteLine($"Classe {groupe.Key} : {groupe.Count()} eleves, moyenne {groupe.Average(e => e.Note):F1}, " +
                              "premier " + groupe.OrderByDescending(e => e.Note).First().Nom);
        }

        // sur des nombres : les carres impairs des 20 premiers entiers
        var carres = Enumerable.Range(1, 20).Where(n => n % 2 == 1).Select(n => n * n).ToList();
        Console.WriteLine("Carres impairs : " + string.Join(" ", carres));
        Console.WriteLine("Les trois plus grands : " + string.Join(" ", carres.OrderByDescending(n => n).Take(3)));

        // syntaxe de requete
        var noms = from e in eleves where e.Classe == "A" orderby e.Nom select e.Nom.ToUpper();
        Console.WriteLine("Classe A : " + string.Join(", ", noms));
    }
}

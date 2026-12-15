// Exemple de Zero C# pour OS2-Zero
// ERREURS.CS : les exceptions : try, catch, finally, filtres "when",
// exceptions a soi, throw, et les erreurs detectees a l'execution
// (division par zero, indice hors limites, reference nulle, format).

using System;
using System.Collections.Generic;

class SoldeInsuffisant : Exception
{
    public double Manque { get; }
    public SoldeInsuffisant(double manque)
        : base($"solde insuffisant, il manque {manque:F2}") { Manque = manque; }
}

class Compte
{
    public double Solde { get; private set; }
    public void Deposer(double m)
    {
        if (m <= 0) throw new ArgumentOutOfRangeException(nameof(m), "le montant doit etre positif");
        Solde += m;
    }
    public void Retirer(double m)
    {
        if (m > Solde) throw new SoldeInsuffisant(m - Solde);
        Solde -= m;
    }
}

class Programme
{
    static int Diviser(int a, int b) => a / b;

    static void Essayer(string titre, Action action)
    {
        try
        {
            action();
            Console.WriteLine($"{titre} : pas d'erreur");
        }
        catch (DivideByZeroException)
        {
            Console.WriteLine($"{titre} : division par zero");
        }
        catch (FormatException e) when (e.Message.Length > 0)
        {
            Console.WriteLine($"{titre} : format incorrect");
        }
        catch (Exception e)
        {
            Console.WriteLine($"{titre} : {e.GetType().Name}");
            Console.WriteLine("   " + e.Message);
        }
        finally
        {
            Console.WriteLine("   (finally execute)");
        }
    }

    static void Main()
    {
        int zero = 0;
        int[] t = new int[3];
        string rien = null;
        Essayer("Division", () => Console.WriteLine(Diviser(10, zero)));
        Essayer("Tableau", () => t[5] = 1);
        Essayer("Reference nulle", () => Console.WriteLine(rien.Length));
        Essayer("Conversion", () => int.Parse("douze"));
        Essayer("Dictionnaire", () => Console.WriteLine(new Dictionary<string, int>()["absent"]));
        Essayer("Tout va bien", () => Console.WriteLine(Diviser(10, 3)));

        var c = new Compte();
        c.Deposer(100);
        try
        {
            c.Retirer(30);
            c.Retirer(250);
        }
        catch (SoldeInsuffisant e)
        {
            Console.WriteLine($"Refuse : {e.Message} (manque {e.Manque})");
        }
        Essayer("Depot negatif", () => c.Deposer(-5));
        Console.WriteLine($"Solde final : {c.Solde:F2}");

        // une exception relancee avec throw
        try
        {
            try { checked { int grand = int.MaxValue; grand++; } }
            catch (OverflowException) { Console.WriteLine("Debordement, on relance..."); throw; }
        }
        catch (Exception e) { Console.WriteLine("Rattrapee plus haut : " + e.GetType().Name); }
    }
}

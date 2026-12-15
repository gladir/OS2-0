// Exemple de Zero C# pour OS2-Zero
// DEVINE.CS : un petit jeu console. L'ordinateur choisit un nombre
// entre 1 et 100 ; vous avez 7 essais pour le trouver. Montre
// Random, Console.ReadLine, int.TryParse et les couleurs.

using System;

class Devinette
{
    static void Couleur(ConsoleColor c, string texte)
    {
        Console.ForegroundColor = c;
        Console.WriteLine(texte);
        Console.ResetColor();
    }

    static bool Partie(Random hasard)
    {
        int secret = hasard.Next(1, 101);
        for (int essai = 1; essai <= 7; essai++)
        {
            Console.Write($"Essai {essai}/7 : votre nombre ? ");
            string ligne = Console.ReadLine();
            if (ligne == null) return false;               // fin de l'entree
            if (!int.TryParse(ligne.Trim(), out int n) || n < 1 || n > 100)
            {
                Couleur(ConsoleColor.Red, "Entrez un nombre entre 1 et 100.");
                essai--;
                continue;
            }
            if (n == secret)
            {
                Couleur(ConsoleColor.Green, $"Bravo ! Trouve en {essai} essai(s).");
                return true;
            }
            Couleur(ConsoleColor.Yellow, n < secret ? "C'est plus." : "C'est moins.");
        }
        Couleur(ConsoleColor.Red, $"Perdu ! Le nombre etait {secret}.");
        return true;
    }

    static void Main()
    {
        Couleur(ConsoleColor.Cyan, "=== Devinette ===");
        Console.WriteLine("J'ai choisi un nombre entre 1 et 100.");
        var hasard = new Random();
        while (Partie(hasard))
        {
            Console.Write("Une autre partie (o/n) ? ");
            string r = Console.ReadLine();
            if (r == null || !r.Trim().ToLower().StartsWith("o")) break;
        }
        Console.WriteLine("Au revoir !");
    }
}

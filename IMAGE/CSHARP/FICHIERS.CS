// Exemple de Zero C# pour OS2-Zero
// FICHIERS.CS : fichiers texte : ecrire, ajouter, relire ligne par
// ligne, File.ReadAllLines, File.Exists, File.Delete, et
// l'instruction using qui ferme le fichier.
// Le fichier NOTES.TXT est cree dans le repertoire courant (nom court
// 8.3 pour MS-DOS), puis efface a la fin.

using System;
using System.IO;

class Programme
{
    const string Nom = "NOTES.TXT";

    static void Main()
    {
        // ecrire avec un StreamWriter
        using (var w = new StreamWriter(Nom))
        {
            w.WriteLine("Liste des courses");
            w.WriteLine("-----------------");
            string[] articles = { "pain", "lait", "pommes", "fromage" };
            for (int i = 0; i < articles.Length; i++)
                w.WriteLine($"{i + 1}. {articles[i]}");
        }

        // ajouter a la fin
        File.AppendAllText(Nom, "5. chocolat\r\n");
        Console.WriteLine($"{Nom} existe : {File.Exists(Nom)}");

        // relire ligne par ligne
        int n = 0;
        using (var r = new StreamReader(Nom))
        {
            string ligne;
            while ((ligne = r.ReadLine()) != null)
            {
                n++;
                Console.WriteLine($"{n,2} | {ligne}");
            }
        }

        // tout d'un coup, et un peu de statistique
        string[] lignes = File.ReadAllLines(Nom);
        int lettres = 0;
        foreach (string l in lignes)
            foreach (char ch in l)
                if (char.IsLetter(ch)) lettres++;
        Console.WriteLine($"{lignes.Length} lignes, {lettres} lettres, {File.ReadAllText(Nom).Length} caracteres");

        // copier en majuscules, puis nettoyer
        File.WriteAllText("COPIE.TXT", File.ReadAllText(Nom).ToUpper());
        Console.WriteLine("Premiere ligne de la copie : " + File.ReadAllLines("COPIE.TXT")[0]);
        File.Delete("COPIE.TXT");
        File.Delete(Nom);
        Console.WriteLine($"Apres effacement, {Nom} existe : {File.Exists(Nom)}");

        try { File.ReadAllText("ABSENT.TXT"); }
        catch (FileNotFoundException) { Console.WriteLine("ABSENT.TXT : fichier introuvable (exception attendue)"); }
    }
}

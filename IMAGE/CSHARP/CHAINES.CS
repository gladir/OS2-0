// Exemple de Zero C# pour OS2-Zero
// CHAINES.CS : chaines de caracteres, interpolation, formats,
// Split/Join, recherche, et StringBuilder pour construire un texte.

using System;
using System.Text;

class Programme
{
    static string Inverser(string s)
    {
        var sb = new StringBuilder(s.Length);
        for (int i = s.Length - 1; i >= 0; i--) sb.Append(s[i]);
        return sb.ToString();
    }

    static void Main()
    {
        string s = "  Zero C# compile pour OS/2, Windows et DOS  ";
        string t = s.Trim();
        Console.WriteLine($"[{t}] longueur {t.Length}");
        Console.WriteLine("Majuscules : " + t.ToUpper());
        Console.WriteLine("Inverse    : " + Inverser(t));
        Console.WriteLine($"Position de \"OS/2\" : {t.IndexOf("OS/2")}, commence par Zero : {t.StartsWith("Zero")}");
        Console.WriteLine("Remplace   : " + t.Replace("DOS", "MS-DOS"));
        Console.WriteLine("Extrait    : " + t.Substring(5, 2));

        // decouper et recoller
        string[] mots = t.Split(' ');
        Array.Sort(mots);
        Console.WriteLine("Mots tries : " + string.Join(" | ", mots));

        // formats numeriques
        double pi = Math.PI;
        int n = 48879;
        Console.WriteLine($"{pi:F3}  {pi,10:F5}|  {n:X}  {n:N0}  {0.256:P1}  {7:D4}");
        Console.WriteLine(string.Format("{0} + {1} = {2}", 2, 3, 2 + 3));

        // StringBuilder : une table de multiplication
        var table = new StringBuilder();
        table.Append("   |");
        for (int j = 1; j <= 9; j++) table.Append($"{j,4}");
        table.AppendLine();
        table.Append('-', 3).Append('+').Append('-', 36).AppendLine();
        for (int i = 1; i <= 9; i++)
        {
            table.Append($"{i,2} |");
            for (int j = 1; j <= 9; j++) table.Append($"{i * j,4}");
            table.AppendLine();
        }
        Console.Write(table.ToString());

        // caracteres
        int voyelles = 0;
        foreach (char c in t.ToLower())
            if ("aeiouy".IndexOf(c) >= 0) voyelles++;
        Console.WriteLine($"{voyelles} voyelles ; code de 'Z' : {(int)'Z'} ; caractere 97 : {(char)97}");
        Console.WriteLine(string.Concat("Reponse : ", 42.ToString().PadLeft(6, '.'), " ; ", "fin".PadRight(5, '!')));
    }
}

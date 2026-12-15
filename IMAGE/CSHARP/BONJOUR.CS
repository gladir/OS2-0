// Exemple de Zero C# pour OS2-Zero
// BONJOUR.CS : le premier programme. Il salue, montre les arguments
// de la ligne de commande, la date et l'heure, et le systeme.
//
// Compiler :  CSC BONJOUR.CS                    (OS/2, par defaut)
//             CSC /platform:win32 BONJOUR.CS     (Windows)
//             CSC /platform:dos BONJOUR.CS       (MS-DOS, 8086)
// Lancer   :  BONJOUR un deux trois

using System;

class Bonjour
{
    static void Main(string[] args)
    {
        Console.WriteLine("Bonjour, monde !");
        Console.WriteLine("Systeme : " + Environment.OSVersion);

        // les arguments de la ligne de commande
        if (args.Length == 0)
            Console.WriteLine("Aucun argument (essayez : BONJOUR un deux trois)");
        else
            for (int i = 0; i < args.Length; i++)
                Console.WriteLine($"Argument {i} : {args[i]}");

        // la date et l'heure de l'horloge du systeme
        DateTime d = DateTime.Now;
        Console.WriteLine($"Nous sommes le {d.Day:00}/{d.Month:00}/{d.Year}, il est {d.Hour:00}:{d.Minute:00}.");

        // un peu de couleur
        Console.ForegroundColor = ConsoleColor.Yellow;
        Console.WriteLine("Zero C# : un compilateur C# ecrit en Pascal.");
        Console.ResetColor();
    }
}

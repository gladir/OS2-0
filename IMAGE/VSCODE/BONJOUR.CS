// BONJOUR.CS - exemple C# du projet de Vitrine Studio Code
// Ctrl+F5 : compiler avec Zero C# (CSC) puis executer

using System;

class Bonjour
{
    static int Carre(int n)
    {
        return n * n;
    }

    static void Main(string[] args)
    {
        Console.WriteLine("Bonjour de Vitrine Studio Code (C#) !");
        for (int i = 1; i <= 5; i++)
        {
            Console.WriteLine("Le carre de " + i + " est " + Carre(i));
        }
        Console.WriteLine("Arguments : " + args.Length);
    }
}

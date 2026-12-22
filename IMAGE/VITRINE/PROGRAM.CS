// Program.cs - projet Bonjour de la solution DEMO de Vitrine Studio.
// Programme console en C# : il utilise la bibliotheque de classes Outils
// (reference de projet). Generer : Ctrl+Maj+B ; executer : Ctrl+F5.

using System;
using Vitrine.Outils;

namespace Vitrine.Bonjour
{
    internal class Program
    {
        static void Main(string[] args)
        {
            Console.WriteLine(Texte.Encadrer("Bonjour depuis Vitrine Studio !"));
            Console.WriteLine();
            Console.WriteLine("Compile par Zero C# pour OS2-Zero.");
            Console.WriteLine();

            for (int n = 1; n <= 10; n++)
            {
                string premier = Calcul.EstPremier(n) ? "premier" : "";
                Console.WriteLine($"{n,3}! = {Calcul.Factorielle(n),9}   fib({n,2}) = {Calcul.Fibonacci(n),3}  {premier}");
            }

            Console.WriteLine();
            Console.WriteLine("Somme des 100 premiers entiers : " + Calcul.Somme(100));
            if (args.Length > 0)
                Console.WriteLine("Arguments : " + string.Join(" ", args));
        }
    }
}

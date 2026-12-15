// Exemple de Zero C# pour OS2-Zero
// PREMIERS.CS : calcul des nombres premiers par le crible
// d'Eratosthene, puis decomposition en facteurs premiers et une
// mesure du temps de calcul.
// Sous DOS, un objet (ici le tableau du crible) doit tenir dans un
// segment de 64 Ko : le crible fait donc au plus 60000 cases ; sous
// OS/2 et Windows on peut aller beaucoup plus loin.

using System;
using System.Collections.Generic;

class Premiers
{
    static bool[] Crible(int max)
    {
        var compose = new bool[max + 1];
        for (int i = 2; (long)i * i <= max; i++)
            if (!compose[i])
                for (int j = i * i; j <= max; j += i)
                    compose[j] = true;
        return compose;
    }

    static List<long> Facteurs(long n)
    {
        var f = new List<long>();
        for (long d = 2; d * d <= n; d++)
            while (n % d == 0) { f.Add(d); n /= d; }
        if (n > 1) f.Add(n);
        return f;
    }

    static void Main(string[] args)
    {
        int max = 60000;                    // PREMIERS 1000 : jusqu'a 1000
        if (args.Length > 0 && int.TryParse(args[0], out int m) && m >= 2)
            max = m;

        int debut = Environment.TickCount;
        bool[] compose = Crible(max);
        int temps = Environment.TickCount - debut;

        int nombre = 0, dernier = 2;
        Console.WriteLine("Les premiers nombres premiers :");
        for (int i = 2; i <= max; i++)
        {
            if (compose[i]) continue;
            nombre++;
            dernier = i;
            if (nombre <= 60)
            {
                Console.Write($"{i,6}");
                if (nombre % 12 == 0) Console.WriteLine();
            }
        }
        if (Math.Min(nombre, 60) % 12 != 0) Console.WriteLine();
        Console.WriteLine($"Il y a {nombre} nombres premiers jusqu'a {max} ; le plus grand est {dernier}.");
        Console.WriteLine($"Calcul du crible : {temps} ms");

        foreach (long n in new long[] { 360, 9973, 1234567890, 600851475143 })
            Console.WriteLine($"{n} = {string.Join(" x ", Facteurs(n))}");
    }
}

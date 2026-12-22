// Calcul.cs - bibliotheque de classes Outils (solution DEMO de Vitrine Studio).

namespace Vitrine.Outils
{
    /// <summary>Petites fonctions de calcul.</summary>
    public static class Calcul
    {
        public static long Factorielle(int n)
        {
            long r = 1;
            for (int i = 2; i <= n; i++)
                r *= i;
            return r;
        }

        public static bool EstPremier(int n)
        {
            if (n < 2) return false;
            for (int d = 2; d * d <= n; d++)
                if (n % d == 0) return false;
            return true;
        }

        public static int Fibonacci(int n)
        {
            int a = 0, b = 1;
            for (int i = 0; i < n; i++)
            {
                int t = a + b;
                a = b;
                b = t;
            }
            return a;
        }

        public static int Somme(int n) => n * (n + 1) / 2;
    }
}

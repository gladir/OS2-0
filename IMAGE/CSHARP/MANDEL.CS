// Exemple de Zero C# pour OS2-Zero
// MANDEL.CS : l'ensemble de Mandelbrot dessine en caracteres, avec
// des nombres complexes (une structure et ses operateurs) et des
// calculs en double.
// Sous DOS, les double demandent un coprocesseur arithmetique (8087
// ou mieux) : le programme le verifie au demarrage.

using System;

struct Complexe
{
    public double Re, Im;
    public Complexe(double re, double im) { Re = re; Im = im; }
    public static Complexe operator +(Complexe a, Complexe b) => new Complexe(a.Re + b.Re, a.Im + b.Im);
    public static Complexe operator *(Complexe a, Complexe b) =>
        new Complexe(a.Re * b.Re - a.Im * b.Im, a.Re * b.Im + a.Im * b.Re);
    public double Module2 => Re * Re + Im * Im;
}

class Mandelbrot
{
    const string Nuances = " .:-=+*%#@";

    static int Iterations(Complexe c, int max)
    {
        var z = new Complexe(0, 0);
        for (int n = 0; n < max; n++)
        {
            z = z * z + c;
            if (z.Module2 > 4) return n;
        }
        return max;
    }

    static void Main()
    {
        const int Largeur = 72, Hauteur = 22, Max = 60;
        int dedans = 0;
        for (int y = 0; y < Hauteur; y++)
        {
            var ligne = new char[Largeur];
            for (int x = 0; x < Largeur; x++)
            {
                var c = new Complexe(-2.2 + 3.0 * x / Largeur, -1.2 + 2.4 * y / Hauteur);
                int n = Iterations(c, Max);
                if (n == Max) { ligne[x] = '@'; dedans++; }
                else ligne[x] = Nuances[n % (Nuances.Length - 1)];
            }
            Console.WriteLine(new string(ligne));
        }
        double aire = 3.0 * 2.4 * dedans / (Largeur * Hauteur);
        Console.WriteLine($"Points dans l'ensemble : {dedans} ; aire estimee : {aire:F3} (environ 1.506)");
    }
}

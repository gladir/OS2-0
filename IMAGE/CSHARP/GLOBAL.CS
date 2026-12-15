// Exemple de Zero C# pour OS2-Zero
// GLOBAL.CS : fonctions et variables hors des classes.
//
// C'est une particularite de Zero C# : comme en C ou en Pascal, on
// peut ecrire des fonctions, des constantes et des variables au
// premier niveau du fichier, sans classe. Elles sont rangees dans une
// classe implicite et appelables de partout. Les instructions de
// premier niveau (C# 9) servent de Main.
// (Le C# de Microsoft refuse les fonctions globales : l'option
// /strict de CSC les refuse aussi, erreur CS9001.)

using System;
using System.Collections.Generic;

const double TauxTva = 0.20;
int appels = 0;

// fonctions globales
long Factorielle(int n)
{
    appels++;
    return n <= 1 ? 1 : n * Factorielle(n - 1);
}

int Pgcd(int a, int b) => b == 0 ? a : Pgcd(b, a % b);

double PrixTtc(double ht) => Math.Round(ht * (1 + TauxTva), 2);

bool EstPalindrome(string s)
{
    for (int i = 0, j = s.Length - 1; i < j; i++, j--)
        if (s[i] != s[j]) return false;
    return true;
}

// le programme principal (instructions de premier niveau)
for (int n = 1; n <= 12; n += 3)
    Console.WriteLine($"{n,2}! = {Factorielle(n)}");
Console.WriteLine($"Appels de Factorielle : {appels}");
Console.WriteLine($"Pgcd(1071, 462) = {Pgcd(1071, 462)}");
Console.WriteLine($"{19.99} HT = {PrixTtc(19.99)} TTC");
foreach (string mot in new List<string> { "kayak", "radar", "OS2-Zero", "ressasser" })
    Console.WriteLine($"{mot} : {(EstPalindrome(mot) ? "palindrome" : "non")}");
Console.WriteLine(new Point(3, 4) + " est a " + Distance(new Point(0, 0), new Point(3, 4)) + " de l'origine");

// une fonction globale peut etre placee apres son emploi
static double Distance(Point a, Point b) =>
    Math.Sqrt((a.X - b.X) * (a.X - b.X) + (a.Y - b.Y) * (a.Y - b.Y));

// un type peut suivre les instructions de premier niveau
record Point(int X, int Y);

// Texte.cs - bibliotheque de classes Outils (solution DEMO de Vitrine Studio).

namespace Vitrine.Outils
{
    /// <summary>Mise en forme de texte pour la console.</summary>
    public static class Texte
    {
        public static string Encadrer(string s)
        {
            string ligne = "+" + new string('-', s.Length + 2) + "+";
            return ligne + "\n| " + s + " |\n" + ligne;
        }
    }
}

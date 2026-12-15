// Exemple de Zero C# pour OS2-Zero
// FORMES.CS : classes, heritage, classes abstraites, interfaces,
// proprietes, methodes virtuelles et surcharge d'operateurs.

using System;
using System.Collections.Generic;

interface IDessinable
{
    void Dessiner();
}

abstract class Forme : IDessinable, IComparable<Forme>
{
    public string Nom { get; }
    protected Forme(string nom) { Nom = nom; }

    public abstract double Aire { get; }
    public virtual double Perimetre => 0;

    public virtual void Dessiner() => Console.WriteLine($"[{Nom}]");

    public int CompareTo(Forme autre) => Aire.CompareTo(autre.Aire);

    public override string ToString() =>
        $"{Nom,-10} aire {Aire,8:F2}  perimetre {Perimetre,7:F2}";
}

class Rectangle : Forme
{
    public double Largeur, Hauteur;
    public Rectangle(double l, double h) : this("Rectangle", l, h) { }
    protected Rectangle(string nom, double l, double h) : base(nom) { Largeur = l; Hauteur = h; }
    public override double Aire => Largeur * Hauteur;
    public override double Perimetre => 2 * (Largeur + Hauteur);
    public override void Dessiner()
    {
        for (int y = 0; y < (int)Hauteur; y++)
            Console.WriteLine(new string('#', (int)Largeur * 2));
    }
}

class Carre : Rectangle
{
    public Carre(double c) : base("Carre", c, c) { }
}

class Cercle : Forme
{
    public double Rayon { get; set; }
    public Cercle(double r) : base("Cercle") { Rayon = r; }
    public override double Aire => Math.PI * Rayon * Rayon;
    public override double Perimetre => 2 * Math.PI * Rayon;
}

struct Vecteur
{
    public int X, Y;
    public Vecteur(int x, int y) { X = x; Y = y; }
    public static Vecteur operator +(Vecteur a, Vecteur b) => new Vecteur(a.X + b.X, a.Y + b.Y);
    public static Vecteur operator *(int k, Vecteur v) => new Vecteur(k * v.X, k * v.Y);
    public override string ToString() => $"({X}, {Y})";
}

class Programme
{
    static void Main()
    {
        var formes = new List<Forme> { new Rectangle(6, 2), new Cercle(1.5), new Carre(3), new Cercle(0.5) };
        formes.Sort();                       // par aire, grace a IComparable<Forme>
        foreach (Forme f in formes)
            Console.WriteLine(f);

        IDessinable d = new Rectangle(5, 2);
        d.Dessiner();
        new Cercle(1).Dessiner();

        Forme plusGrande = formes[formes.Count - 1];
        if (plusGrande is Rectangle r)
            Console.WriteLine($"La plus grande est un rectangle de {r.Largeur} x {r.Hauteur}");

        Vecteur v = new Vecteur(1, 2) + 3 * new Vecteur(2, -1);
        Console.WriteLine("Vecteur : " + v);
    }
}

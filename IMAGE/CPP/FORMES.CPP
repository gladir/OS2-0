// FORMES.CPP - heritage, fonctions virtuelles et classes abstraites
#include <iostream>
#include <vector>

using namespace std;

const double PI = 3.14159265358979;

// classe de base abstraite : chaque forme sait calculer son aire
class Forme {
public:
    Forme(const char* n) : nom(n) {}
    virtual ~Forme() {}
    virtual double aire() const = 0;
    virtual double perimetre() const = 0;
    void afficher() const
    {
        cout << nom << " : aire = " << aire() << ", perimetre = " << perimetre() << endl;
    }
protected:
    const char* nom;
};

class Rectangle : public Forme {
public:
    Rectangle(double l, double h) : Forme("Rectangle"), larg(l), haut(h) {}
    double aire() const { return larg * haut; }
    double perimetre() const { return 2 * (larg + haut); }
private:
    double larg, haut;
};

class Carre : public Rectangle {
public:
    Carre(double c) : Rectangle(c, c) { nom = "Carre"; }
};

class Cercle : public Forme {
public:
    Cercle(double r) : Forme("Cercle"), rayon(r) {}
    double aire() const { return PI * rayon * rayon; }
    double perimetre() const { return 2 * PI * rayon; }
private:
    double rayon;
};

int main()
{
    vector<Forme*> formes;
    formes.push_back(new Rectangle(3, 4));
    formes.push_back(new Carre(2.5));
    formes.push_back(new Cercle(1));

    double total = 0;
    for (size_t i = 0; i < formes.size(); i++) {
        formes[i]->afficher();          // appel virtuel
        total += formes[i]->aire();
    }
    cout << "Aire totale : " << total << endl;

    for (size_t i = 0; i < formes.size(); i++)
        delete formes[i];               // destructeur virtuel
    return 0;
}

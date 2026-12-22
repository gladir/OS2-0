// Formes.h - projet CppDemo de la solution DEMO de Vitrine Studio.
#pragma once
#include <string>

class Forme
{
public:
    virtual ~Forme() {}
    virtual double Aire() const = 0;
    virtual std::string Nom() const = 0;
};

class Rectangle : public Forme
{
public:
    Rectangle(double l, double h) : largeur(l), hauteur(h) {}
    double Aire() const;
    std::string Nom() const { return "rectangle"; }
private:
    double largeur, hauteur;
};

class Cercle : public Forme
{
public:
    Cercle(double r) : rayon(r) {}
    double Aire() const;
    std::string Nom() const { return "cercle"; }
private:
    double rayon;
};

// Formes.cpp - projet CppDemo de la solution DEMO de Vitrine Studio.
#include "Formes.h"

double Rectangle::Aire() const
{
    return largeur * hauteur;
}

double Cercle::Aire() const
{
    return 3.14159265358979 * rayon * rayon;
}

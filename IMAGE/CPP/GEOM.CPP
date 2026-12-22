// GEOM.CPP - fonctions de geometrie (deuxieme fichier du programme)
#include <cmath>
#include "GEOM.H"

int nbAppels = 0;

double distance(const Point& a, const Point& b)
{
    nbAppels++;
    double dx = b.x - a.x, dy = b.y - a.y;
    return sqrt(dx * dx + dy * dy);
}

double perimetre(const Point* p, int n)
{
    double t = 0;
    for (int i = 0; i < n; i++) t += distance(p[i], p[(i + 1) % n]);
    return t;
}

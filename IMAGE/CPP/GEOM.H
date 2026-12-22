// GEOM.H - declarations partagees par PRINCIP.CPP et GEOM.CPP
// Compiler les deux fichiers ensemble : CPPC PRINCIP.CPP GEOM.CPP
#ifndef GEOM_H
#define GEOM_H

struct Point {
    double x, y;
};

double distance(const Point& a, const Point& b);
double perimetre(const Point* p, int n);

extern int nbAppels;      // defini dans GEOM.CPP

#endif

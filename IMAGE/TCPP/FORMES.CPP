// FORMES.CPP - classes, heritage et fonctions virtuelles (toutes les
// cibles). Fait partie du projet DEMO.PRJ avec AIRES.CPP.
#include <stdio.h>
#include "AIRES.H"

class forme {
public:
    virtual ~forme() {}
    virtual const char *nom() = 0;
    virtual double aire() = 0;
};

class rectangle : public forme {
    double l, h;
public:
    rectangle(double ll, double hh) : l(ll), h(hh) {}
    const char *nom() { return "rectangle"; }
    double aire() { return aire_rectangle(l, h); }
};

class disque : public forme {
    double r;
public:
    disque(double rr) : r(rr) {}
    const char *nom() { return "disque"; }
    double aire() { return aire_disque(r); }
};

int main()
{
    forme *t[3];
    t[0] = new rectangle(3, 4);
    t[1] = new disque(1);
    t[2] = new rectangle(2.5, 2);
    for (int i = 0; i < 3; i++) {
        printf("%-10s aire = %8.3f\n", t[i]->nom(), t[i]->aire());
        delete t[i];
    }
    return 0;
}

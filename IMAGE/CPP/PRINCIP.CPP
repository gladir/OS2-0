// PRINCIP.CPP - programme en deux fichiers (avec GEOM.CPP et GEOM.H)
// Compiler : CPPC PRINCIP.CPP GEOM.CPP   (produit PRINCIP.EXE)
#include <iostream>
#include "GEOM.H"

using namespace std;

int main()
{
    Point triangle[3] = {{0, 0}, {3, 0}, {3, 4}};
    cout << "Cote AB : " << distance(triangle[0], triangle[1]) << endl;
    cout << "Cote BC : " << distance(triangle[1], triangle[2]) << endl;
    cout << "Cote CA : " << distance(triangle[2], triangle[0]) << endl;
    cout << "Perimetre : " << perimetre(triangle, 3) << endl;
    cout << "Appels de distance() : " << nbAppels << endl;
    return 0;
}

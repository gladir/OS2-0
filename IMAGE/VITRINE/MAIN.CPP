// Main.cpp - projet CppDemo de la solution DEMO de Vitrine Studio.
// Programme console C++ compile par CPPC (deux unites de traduction).
#include <iostream>
#include <vector>
#include "Formes.h"

using namespace std;

int main()
{
    vector<Forme*> formes;
    formes.push_back(new Rectangle(3, 4));
    formes.push_back(new Cercle(2));
    formes.push_back(new Rectangle(1.5, 10));

    double total = 0;
    for (size_t i = 0; i < formes.size(); i++)
    {
        cout << "Forme " << i + 1 << " : " << formes[i]->Nom()
             << ", aire " << formes[i]->Aire() << endl;
        total += formes[i]->Aire();
    }
    cout << "Aire totale : " << total << endl;
#ifdef _DEBUG
    cout << "(configuration Debug)" << endl;
#endif
    for (size_t i = 0; i < formes.size(); i++)
        delete formes[i];
    return 0;
}

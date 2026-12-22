// BONJOUR.CPP - exemple C++ du projet de Vitrine Studio Code
// Ctrl+F5 : compiler avec CPPC puis executer
#include <iostream>
#include <string>

using namespace std;

int carre(int n)
{
    return n * n;
}

int main()
{
    string nom = "OS2-Zero";
    cout << "Bonjour de Vitrine Studio Code (C++) !" << endl;
    for (int i = 1; i <= 5; i++)
        cout << "Le carre de " << i << " est " << carre(i) << endl;
    cout << "Compile par CPPC pour " << nom << "." << endl;
    return 0;
}

// BONJOUR.CPP - premier programme C++ pour CPPC (OS2-Zero)
// Compiler : CPPC BONJOUR.CPP          (OS/2, par defaut)
//            CPPC /T:WIN BONJOUR.CPP   (Windows)
//            CPPC /T:DOS BONJOUR.CPP   (MS-DOS)
#include <iostream>
#include <string>

using namespace std;

int main()
{
    string nom = "OS2-Zero";
    cout << "Bonjour, monde !" << endl;
    cout << "Ce programme a ete compile par CPPC pour " << nom << "." << endl;
    for (int i = 1; i <= 3; i++)
        cout << "Ligne " << i << " : " << i * i << endl;
    return 0;
}

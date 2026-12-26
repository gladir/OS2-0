// BONJOUR.CPP - premier programme pour Zero Turbo C++ (TC.EXE)
// Toutes les cibles : Options, Application (DOS, Windows, OS/2).
// Ctrl+F9 : compiler (CPPC --turbocpp) et executer ; Alt+F5 : ecran.
#include <iostream.h>

int main()
{
    cout << "Bonjour de Zero Turbo C++ !" << endl;
    for (int i = 1; i <= 5; i++)
        cout << i << " x " << i << " = " << i * i << endl;
    return 0;
}

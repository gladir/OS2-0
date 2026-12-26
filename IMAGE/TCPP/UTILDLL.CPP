// UTILDLL.CPP - programme Windows qui appelle MADLL.DLL (Zero Turbo C++)
// 1. Ouvrir MADLL.CPP, Options, Application : DLL Windows, F9.
// 2. Ouvrir ce fichier, Options, Application : Windows, Ctrl+F9.
// La DLL est nommee par #pragma comment(lib, ...) : CPPC lit ses
// exportations (MADLL.DLL a cote du source) ; au chargement, OS2-Zero
// la cherche dans le repertoire du programme, puis dans LIBPATH.
#include <stdio.h>
#pragma comment(lib, "MADLL")

extern "C" int Addition(int a, int b);
int far pascal Puissance(int x, int n);
extern "C" double Moyenne(double a, double b, double c);
extern "C" int Majuscules(char far *s);
extern "C" int NombreAppels();
extern "C" void Salut(const char *nom);

int main()
{
    char texte[32] = "Zero Turbo C++";
    printf("Addition(19, 23)     = %d\n", Addition(19, 23));
    printf("Puissance(2, 10)     = %d\n", Puissance(2, 10));
    printf("Moyenne(1.5, 2, 4.0) = %.3f\n", Moyenne(1.5, 2, 4.0));
    int n = Majuscules(texte);
    printf("Majuscules           = %s (%d)\n", texte, n);
    printf("NombreAppels()       = %d\n", NombreAppels());
    Salut("UTILDLL.EXE");
    return 0;
}

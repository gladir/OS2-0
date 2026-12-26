// MADLL.CPP - DLL Windows pour Zero Turbo C++ (TC.EXE)
// Options, Application : DLL Windows, puis F9 (Make) : MADLL.DLL.
// Le programme UTILDLL.CPP (Options, Application : Windows) l'appelle.
// Exportations : _export (ou __declspec(dllexport), ou MADLL.DEF dans
// le projet MADLL.PRJ). pascal : la fonction depile ses arguments.
#include <windows.h>
#include <stdio.h>
#include <string.h>
#include <ctype.h>

static int appels = 0;          // compteur interne de la DLL

extern "C" int _export Addition(int a, int b)
{
    appels++;
    return a + b;
}

int far pascal _export Puissance(int x, int n)
{
    int r = 1;
    appels++;
    while (n-- > 0) r *= x;
    return r;
}

extern "C" double _export Moyenne(double a, double b, double c)
{
    appels++;
    return (a + b + c) / 3.0;
}

// met la chaine en majuscules (sur place) ; rend sa longueur
extern "C" int _export Majuscules(char far *s)
{
    int n = 0;
    appels++;
    while (s[n]) { s[n] = (char)toupper(s[n]); n++; }
    return n;
}

extern "C" int _export NombreAppels()
{
    return appels;
}

extern "C" void _export Salut(const char *nom)
{
    printf("MADLL.DLL salue %s (%d appel(s) de la DLL)\n", nom, appels);
}

// point d'entree : appele au chargement, apres l'initialisation des
// variables globales de la DLL
BOOL WINAPI DllMain(HINSTANCE inst, DWORD raison, LPVOID reserve)
{
    if (raison == DLL_PROCESS_ATTACH) appels = 0;
    return TRUE;
}

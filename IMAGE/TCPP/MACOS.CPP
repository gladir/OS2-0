// MACOS.CPP - un programme macOS produit par Zero Turbo C++ (TC.EXE)
// Options, Application : macOS 64 bits (Mach-O x86-64). CPPC ecrit
// MACOS (sans extension), un executable Mach-O 64 bits pour macOS en
// mode console : Ctrl+F9 le lance sous OS2-Zero par la couche macOS
// MACHORUN. Le programme fait lui-meme ses appels systeme (SYSCALL,
// classe BSD de macOS) ; il ne demande que dyld et libSystem.
// Executer, Parametres : par exemple  NOTES.TXT un deux trois
// Le programme ecrit ses arguments dans le fichier nomme (MACNOTES.TXT
// par defaut), le relit, et rend le nombre de lignes comme code de sortie.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <iostream>
#include <string>
#include <vector>
#include <map>

int main(int argc, char* argv[])
{
#if defined(__APPLE__) && defined(__MACH__)
    std::cout << "Bonjour de macOS 64 bits (Mach-O x86-64) !" << std::endl;
#else
    std::cout << "Choisissez la cible macOS (Options, Application)." << std::endl;
#endif
    printf("sizeof(int) = %d, sizeof(long) = %d, sizeof(void *) = %d\n",
           (int)sizeof(int), (int)sizeof(long), (int)sizeof(void *));
    // long : 64 bits sous macOS x86-64 (comme sous Linux 64 bits)
    long grand = 1;
    for (int i = 0; i < 20; i++) grand *= 7;
    printf("7 puissance 20 = %ld\n", grand);
    std::map<std::string, int> couches;
    couches["MACHORUN (macOS)"] = 64;
    couches["ELFRUN (Linux)"] = 64;
    couches["noyau (OS/2)"] = 32;
    for (std::map<std::string, int>::iterator it = couches.begin(); it != couches.end(); ++it)
        std::cout << "  " << it->first << " : " << it->second << " bits" << std::endl;

    const char* nom = argc > 1 ? argv[1] : "MACNOTES.TXT";
    FILE* f = fopen(nom, "w");
    if (!f) {
        printf("Impossible de creer %s\n", nom);
        return 255;
    }
    fprintf(f, "Programme : %s\n", argv[0]);
    for (int i = 2; i < argc; i++) fprintf(f, "Argument %d : %s\n", i - 1, argv[i]);
    fclose(f);
    f = fopen(nom, "r");
    if (!f) return 255;
    char ligne[200];
    int n = 0;
    while (fgets(ligne, sizeof ligne, f)) {
        n++;
        printf("%2d| %s", n, ligne);
    }
    fclose(f);
    const char* home = getenv("HOME");
    printf("%s : %d ligne(s) ; HOME = %s\n", nom, n, home ? home : "(absent)");
    return n;
}

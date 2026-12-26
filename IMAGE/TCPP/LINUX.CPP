// LINUX.CPP - un programme Linux produit par Zero Turbo C++ (TC.EXE)
// Options, Application : Linux 32 bits (ELF i386) ou Linux 64 bits
// (ELF x86-64). CPPC ecrit LINUX (sans extension), lie statiquement :
// Ctrl+F9 le lance sous OS2-Zero par la couche Linux ELFRUN, et le
// meme fichier s'execute tel quel sur un vrai Linux.
#include <stdio.h>
#include <stdlib.h>
#include <iostream>
#include <string>
#include <vector>

int main(int argc, char* argv[])
{
#if defined(__x86_64__)
    std::cout << "Bonjour de Linux 64 bits (ELF x86-64) !" << std::endl;
#elif defined(__linux__)
    std::cout << "Bonjour de Linux 32 bits (ELF i386) !" << std::endl;
#else
    std::cout << "Choisissez une cible Linux (Options, Application)." << std::endl;
#endif
    printf("sizeof(int) = %d, sizeof(long) = %d, sizeof(void *) = %d\n",
           (int)sizeof(int), (int)sizeof(long), (int)sizeof(void *));
    // long : 64 bits sous Linux 64 bits ; en 32 bits, le resultat deborde
    long grand = 1;
    for (int i = 0; i < 20; i++) grand *= 7;
    printf("7 puissance 20 = %ld\n", grand);
    std::vector<std::string> mots;
    mots.push_back("noyau");
    mots.push_back("ELFRUN");
    mots.push_back("CPPC");
    for (size_t i = 0; i < mots.size(); i++) std::cout << "  " << mots[i] << std::endl;
    const char* home = getenv("HOME");
    printf("argc = %d, argv[0] = %s, HOME = %s\n", argc, argv[0], home ? home : "(absent)");
    return 0;
}

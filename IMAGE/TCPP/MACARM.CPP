// MACARM.CPP - un programme macOS ARM produit par Zero Turbo C++ (TC.EXE)
// Options, Application : macOS 64 bits ARM (Mach-O arm64, demande 254).
// CPPC ecrit MACARM (sans extension), un executable Mach-O 64 bits pour
// les Mac a processeur Apple (M1 et suivants), en mode console, signe ad
// hoc : Ctrl+F9 le lance sous OS2-Zero par la couche macOS MACHORUN.
// CPPC traduit son code 80386 en instructions AArch64 ; sinus, cosinus,
// exponentielle et logarithme sont calcules en C++ (pas de x87 sur ARM).
// Executer, Parametres : par exemple  10 20 30
// Le programme fait la somme de ses arguments, calcule quelques valeurs,
// ecrit et relit MACARM.TXT, et rend le nombre d'arguments.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <iostream>
#include <string>
#include <vector>

int main(int argc, char* argv[])
{
#if defined(__APPLE__) && defined(__aarch64__)
    std::cout << "Bonjour de macOS 64 bits ARM (Mach-O arm64) !" << std::endl;
#elif defined(__APPLE__)
    std::cout << "macOS 64 bits (Mach-O x86-64) : choisissez la cible ARM." << std::endl;
#else
    std::cout << "Choisissez la cible macOS ARM (Options, Application)." << std::endl;
#endif
    printf("sizeof(int) = %d, sizeof(long) = %d, sizeof(void *) = %d\n",
           (int)sizeof(int), (int)sizeof(long), (int)sizeof(void *));
    std::vector<long> v;
    long somme = 0;
    for (int i = 1; i < argc; i++) {
        v.push_back(atol(argv[i]));
        somme += v.back();
    }
    printf("%d argument(s), somme = %ld\n", (int)v.size(), somme);
    long f = 1;
    for (int i = 2; i <= 20; i++) f *= i;
    printf("20! = %ld\n", f);
    double pi = 4.0 * atan(1.0);
    printf("pi = %.6f  sin(pi/6) = %.4f  cos(pi/3) = %.4f\n", pi, sin(pi / 6), cos(pi / 3));
    printf("exp(1) = %.6f  log(10) = %.6f  sqrt(2) = %.6f\n", exp(1.0), log(10.0), sqrt(2.0));
    printf("floor(-2.5) = %g  ceil(2.1) = %g  fmod(7.5, 2) = %g\n", floor(-2.5), ceil(2.1), fmod(7.5, 2.0));
    FILE* fp = fopen("MACARM.TXT", "w");
    if (!fp) return 255;
    for (int i = 0; i < argc; i++) fprintf(fp, "%d : %s\n", i, argv[i]);
    fclose(fp);
    fp = fopen("MACARM.TXT", "r");
    if (!fp) return 255;
    char ligne[200];
    int n = 0;
    while (fgets(ligne, sizeof ligne, fp)) n++;
    fclose(fp);
    remove("MACARM.TXT");
    std::string s = "MACARM.TXT relu : ";
    printf("%s%d ligne(s)\n", s.c_str(), n);
    return argc - 1;
}

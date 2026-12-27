// ANDROID.CPP - un programme Android ARM64 produit par Zero Turbo C++ (TC.EXE)
// Options, Application : Android ARM64 (ELF aarch64, /T:ANDROID64,
// demandes 262 et 263). CPPC ecrit ANDROID (sans extension), un
// executable ELF 64 bits pour processeur ARM 64 bits (aarch64), statique
// et independant de son adresse (PIE) : il tourne sur Android 5.0 et plus
// (et sur Linux arm64, ou par qemu-aarch64). CPPC traduit son code 80386
// en instructions AArch64 ; les appels systeme sont ceux de Linux aarch64.
// Sur un appareil Android : adb push ANDROID /data/local/tmp/ puis
//   adb shell chmod 755 /data/local/tmp/ANDROID
//   adb shell /data/local/tmp/ANDROID 10 20 30
// Le programme fait la somme de ses arguments, calcule quelques valeurs,
// ecrit, renomme, relit et supprime un fichier, et rend le nombre
// d'arguments.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <iostream>
#include <string>
#include <vector>

int main(int argc, char* argv[])
{
#if defined(__ANDROID__) && defined(__aarch64__)
    std::cout << "Bonjour d'Android ARM64 (ELF aarch64, API " << __ANDROID_API__ << ") !" << std::endl;
#elif defined(__APPLE__) && defined(__aarch64__)
    std::cout << "macOS 64 bits ARM : choisissez la cible Android ARM64." << std::endl;
#else
    std::cout << "Choisissez la cible Android ARM64 (Options, Application)." << std::endl;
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
    char* tampon = (char*)malloc(4000000);
    if (!tampon) return 255;
    memset(tampon, 'A', 4000000);
    printf("malloc de 4 Mo : %s\n", tampon[3999999] == 'A' ? "oui" : "non");
    free(tampon);
    time_t t0 = time(0);
    printf("Heure : %s", t0 > 1000000000 ? "lue\n" : "absente\n");
    FILE* fp = fopen("ANDROID.TMP", "w");
    if (!fp) return 255;
    for (int i = 0; i < argc; i++) fprintf(fp, "%d : %s\n", i, argv[i]);
    fclose(fp);
    rename("ANDROID.TMP", "ANDROID.TXT");
    fp = fopen("ANDROID.TXT", "r");
    if (!fp) return 255;
    char ligne[200];
    int n = 0;
    while (fgets(ligne, sizeof ligne, fp)) n++;
    fclose(fp);
    remove("ANDROID.TXT");
    std::string s = "ANDROID.TXT renomm\x82 et relu : ";
    printf("%s%d ligne(s)\n", s.c_str(), n);
    fp = fopen("ANDROID.TXT", "r");
    printf("ANDROID.TXT supprim\x82 : %s\n", fp ? "non" : "oui");
    if (fp) fclose(fp);
    return argc - 1;
}

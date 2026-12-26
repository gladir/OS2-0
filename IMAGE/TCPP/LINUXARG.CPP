// LINUXARG.CPP - arguments et fichiers d'un programme Linux (CPPC)
// Options, Application : Linux 32 bits ou Linux 64 bits ; Executer,
// Parametres : par exemple  NOTES.TXT un deux trois
// Le programme ecrit ses arguments dans le fichier nomme (NOTES.TXT
// par defaut), le relit ligne par ligne, et rend le nombre de lignes
// comme code de sortie (echo $? sous Linux, %ERRORLEVEL% sous CMD).
#include <stdio.h>
#include <string.h>

int main(int argc, char* argv[])
{
    const char* nom = argc > 1 ? argv[1] : "NOTES.TXT";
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
    long octets = 0;
    while (fgets(ligne, sizeof ligne, f)) {
        n++;
        octets += (long)strlen(ligne);
        printf("%2d| %s", n, ligne);
    }
    fclose(f);
    printf("%s : %d ligne(s), %ld octet(s)\n", nom, n, octets);
    return n;
}

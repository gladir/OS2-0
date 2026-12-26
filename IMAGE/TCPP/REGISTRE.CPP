// REGISTRE.CPP - extensions de Turbo C++ pour la cible DOS :
// pseudo-registres (_AX, _AH, _DX...), geninterrupt, asm en ligne.
// Options, Application : DOS standard (les autres cibles refusent
// ces extensions avec un message clair).
#include <stdio.h>
#include <dos.h>

char message[] = "Bonjour par INT 21h, fonction 09h$";

// comme dans Turbo C++, les etiquettes sont des etiquettes C,
// placees entre les instructions asm (pas dans un bloc asm)
int somme(int n)
{
    int s;
    asm {
        mov  cx, n
        xor  ax, ax
    }
boucle:
    asm add  ax, cx
    asm loop boucle
    asm mov  s, ax
    return s;
}

int main()
{
    // DOS : afficher une chaine terminee par $
    _DX = FP_OFF(message);
    _DS = FP_SEG(message);
    _AH = 0x09;
    geninterrupt(0x21);
    printf("\n");

    // version de DOS (INT 21h, AH = 30h)
    _AH = 0x30;
    geninterrupt(0x21);
    printf("Version de DOS : %d.%d\n", _AL, _AH);

    // mode video courant (INT 10h, AH = 0Fh)
    _AH = 0x0F;
    geninterrupt(0x10);
    printf("Mode video : %02Xh, %d colonnes\n", _AL, _AH);

    // assembleur en ligne
    printf("1 + 2 + ... + 10 = %d (asm loop)\n", somme(10));
    asm mov ax, 1234
    printf("_AX apres asm : %d\n", _AX);

    // memoire du BIOS : taille de la memoire conventionnelle
    printf("Memoire conventionnelle : %u Ko\n", peek(0x40, 0x13));
    return 0;
}

// HORLOGE.CPP - fonction interrupt de Turbo C++ (cible DOS) :
// gestionnaire de l'INT 1Ch (18,2 fois par seconde), getvect, setvect.
#include <stdio.h>
#include <dos.h>
#include <conio.h>

void interrupt (*ancien)(...);
volatile long ticks = 0;

void interrupt horloge(...)
{
    ticks++;
    ancien();                       // chaine vers l'ancien gestionnaire
}

int main()
{
    ancien = getvect(0x1C);
    setvect(0x1C, horloge);
    printf("Attente d'une seconde...\n");
    delay(1000);
    setvect(0x1C, ancien);
    printf("Interruptions 1Ch comptees : %ld (environ 18)\n", ticks);
    return 0;
}

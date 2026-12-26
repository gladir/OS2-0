// COULEURS.CPP - conio.h de Turbo C++ : couleurs, positions, fenetre.
// DOS : par le BIOS ; Windows et OS/2 : sequences ANSI.
#include <conio.h>
#include <stdio.h>

int main()
{
    int c;
    clrscr();
    textcolor(WHITE); textbackground(BLUE);
    gotoxy(20, 2);
    cprintf("  Zero Turbo C++ : les 16 couleurs  ");
    textbackground(BLACK);
    for (c = 0; c < 16; c++) {
        gotoxy(10 + (c % 4) * 16, 5 + c / 4 * 2);
        textcolor(c == BLACK ? DARKGRAY : c);
        cprintf("Couleur %2d", c);
    }
    textcolor(LIGHTGRAY);
    gotoxy(1, 14);
    cprintf("Une touche pour finir...");
    getch();
    clrscr();
    return 0;
}

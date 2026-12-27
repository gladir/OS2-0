// CIBLE.CPP - quelle cible ? Le meme source pour DOS, Windows, OS/2, Linux, macOS et Android
// (Options, Application). Macros de CPPC --turbocpp : __TURBOC__,
// __MSDOS__, _Windows, __OS2__, __linux__, __APPLE__, __ANDROID__, __SMALL__... (Aide,
// Preprocesseur).
#include <stdio.h>
#include <conio.h>

int main()
{
    textcolor(YELLOW);
    cprintf("Zero Turbo C++ : __TURBOC__ = 0x%04X\r\n", __TURBOC__);
    textcolor(LIGHTGRAY);
#if defined(__MSDOS__)
    printf("Cible : MS-DOS (programme MZ 16 bits)\n");
#if defined(__TINY__)
    printf("Modele : Tiny\n");
#elif defined(__SMALL__)
    printf("Modele : Small\n");
#elif defined(__LARGE__)
    printf("Modele : Large\n");
#else
    printf("Modele : Medium, Compact ou Huge\n");
#endif
#elif defined(_Windows)
    printf("Cible : Windows (programme PE 32 bits)\n");
#elif defined(__OS2__)
    printf("Cible : OS/2 (programme LX 32 bits)\n");
#elif defined(__APPLE__) && defined(__aarch64__)
    printf("Cible : macOS 64 bits ARM (programme Mach-O arm64)\n");
#elif defined(__APPLE__)
    printf("Cible : macOS 64 bits (programme Mach-O x86-64)\n");
#elif defined(__ANDROID__) && defined(__aarch64__)
    printf("Cible : Android ARM64 (programme ELF aarch64)\n");
#elif defined(__x86_64__)
    printf("Cible : Linux 64 bits (programme ELF x86-64)\n");
#elif defined(__linux__)
    printf("Cible : Linux 32 bits (programme ELF i386)\n");
#endif
    printf("sizeof(int) = %d, sizeof(void *) = %d\n", (int)sizeof(int), (int)sizeof(void *));
    return 0;
}

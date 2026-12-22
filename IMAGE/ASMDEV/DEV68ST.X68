* DEV68ST.X68 - Bonjour pour l'Atari ST (appels GEMDOS par TRAP #1)
*
* Assembler : ASM68 DEV68ST.X68 -o DEV68ST.OBJ   (S-records)
* Executer  : Assembler Developer, menu Executer : dans le simulateur
*             (Ctrl+F9) ou Dans l'emulateur Atari ST (le .PRG est
*             fabrique a partir des S-records).
* Le code ne depend pas de son adresse (PEA msg(PC)) : il tourne tel
* quel dans un .PRG sans table de relocation.
* ASMDEV: 68000

Cconws  EQU     9               ; ecrire une chaine finie par 0
Cconin  EQU     1               ; lire une touche

        ORG     $1000

start:  PEA     msg(PC)         ; adresse du message
        MOVE.W  #Cconws,-(SP)
        TRAP    #1              ; GEMDOS
        ADDQ.L  #6,SP
        MOVE.W  #Cconin,-(SP)   ; attendre une touche
        TRAP    #1
        ADDQ.L  #2,SP
        CLR.W   -(SP)           ; Pterm0 : fin du programme
        TRAP    #1

msg:    DC.B    'Bonjour depuis le 68000 (GEMDOS, Atari ST) !',13,10
        DC.B    'Appuyez sur une touche...',0

        END     start

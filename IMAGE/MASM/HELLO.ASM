; HELLO.ASM - premier programme : afficher un message sous DOS
; Assembler et lancer dans OS2-Zero :  MASM /EXE HELLO   puis   HELLO
; (exemple d'apres hello.asm du depot DEV-COOLS)

        .MODEL  SMALL
        .STACK  256

        .DATA
msg     DB      'Bonjour, MASM pour OS2-Zero !', 0Dh, 0Ah, '$'

        .CODE
start:
        MOV     AX, @DATA
        MOV     DS, AX

        ; afficher la chaine (INT 21h, AH=09h)
        MOV     AH, 09h
        LEA     DX, msg
        INT     21h

        ; terminer le programme (INT 21h, AH=4Ch, code de retour 0)
        MOV     AX, 4C00h
        INT     21h

        END     start

; COMHELLO.ASM - programme .COM (modele TINY) : afficher un message sous DOS
; Assembler, lier et lancer dans OS2-Zero :
;     MASM COMHELLO   puis   LINK /TINY COMHELLO;   puis   COMHELLO
; LINK /TINY ecrit COMHELLO.COM : l'image commence a 100h (ORG 100h),
; derriere le PSP, sans en-tete ni relocation.

        .MODEL  TINY
        .CODE
        ORG     100h
start:  JMP     SHORT debut

msg     DB      'Bonjour, programme .COM lie par LINK pour OS2-Zero !', 0Dh, 0Ah, '$'

debut:
        ; afficher la chaine (INT 21h, AH=09h)
        MOV     AH, 09h
        LEA     DX, msg
        INT     21h

        ; terminer le programme (INT 21h, AH=4Ch, code de retour 0)
        MOV     AX, 4C00h
        INT     21h

        END     start

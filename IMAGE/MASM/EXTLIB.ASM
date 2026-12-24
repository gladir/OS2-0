; EXTLIB.ASM - second module de EXTMAIN.ASM : procedures et variables
; PUBLIC appelees par EXTMAIN, et un appel croise vers EXTMAIN (RAPPEL).
; Assembler et lier les deux modules :
;     MASM EXTMAIN   puis   MASM EXTLIB
;     LINK EXTMAIN+EXTLIB;   puis   EXTMAIN

        .MODEL  SMALL

        PUBLIC  ECRIRE, ECRLOIN, APPELA, compteur, msgb
        EXTRN   RAPPEL:NEAR             ; procedure de EXTMAIN

        .DATA
compteur DW     3
msgb    DB      '  variable externe msgb (DW msgb dans EXTMAIN)', 0Dh, 0Ah, '$'
loin    DB      '  procedure FAR ECRLOIN (segment LOINTAIN de EXTLIB)', 0Dh, 0Ah, '$'

        .CODE
; ECRIRE : afficher la chaine DS:DX terminee par '$'
ECRIRE  PROC    NEAR
        MOV     AH, 09h
        INT     21h
        RET
ECRIRE  ENDP

; APPELA : appel croise, EXTLIB appelle RAPPEL de EXTMAIN
APPELA  PROC    NEAR
        CALL    RAPPEL
        RET
APPELA  ENDP

; ECRLOIN : procedure lointaine dans son propre segment de code
LOINTAIN SEGMENT WORD PUBLIC 'CODE'
ECRLOIN PROC    FAR
        PUSH    DS
        MOV     AX, SEG loin            ; base de DGROUP
        MOV     DS, AX
        MOV     DX, OFFSET loin
        MOV     AH, 09h
        INT     21h
        POP     DS
        RET                             ; RETF (PROC FAR)
ECRLOIN ENDP
LOINTAIN ENDS

        END

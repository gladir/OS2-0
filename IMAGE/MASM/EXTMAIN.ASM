; EXTMAIN.ASM - programme de deux modules : EXTRN et donnees relogeables
; (procedures et variables de EXTLIB.ASM, tables de pointeurs DW/DD)
;     MASM EXTMAIN   puis   MASM EXTLIB
;     LINK EXTMAIN+EXTLIB;   puis   EXTMAIN
; (MASM 1.2 : corrections des EXTRN et des donnees relogeables)

        .MODEL  SMALL
        .STACK  256

        EXTRN   ECRIRE:NEAR, APPELA:NEAR, ECRLOIN:FAR
        EXTRN   compteur:WORD, msgb:BYTE
        PUBLIC  RAPPEL

        .DATA
titre   DB      'EXTMAIN + EXTLIB : EXTRN, DW et DD relogeables', 0Dh, 0Ah, '$'
m1      DB      '  DW etiquette (table de pointeurs proches)', 0Dh, 0Ah, '$'
m2      DB      '  DD etiquette (pointeur lointain seg:off)', 0Dh, 0Ah, '$'
m3      DB      '  DW SEG etiquette = DS (DGROUP)', 0Dh, 0Ah, '$'
m4      DB      '  table de procedures : CALL tproc[BX]', 0Dh, 0Ah, '$'
m5      DB      '  RAPPEL (EXTMAIN) appele par APPELA (EXTLIB)', 0Dh, 0Ah, '$'
m6      DB      '  compteur externe + OFFSET compteur : $'
merr    DB      '  ERREUR', 0Dh, 0Ah, '$'
fin     DB      'Fin : tout est juste.', 0Dh, 0Ah, '$'
crlf    DB      0Dh, 0Ah, '$'
tabp    DW      m1, m2, m3              ; pointeurs proches
tabf    DD      m2                      ; pointeur lointain
segd    DW      SEG m1                  ; base de DGROUP
pext    DW      msgb                    ; offset d'une variable externe
pfar    DD      ECRLOIN                 ; pointeur lointain vers un EXTRN FAR
tproc   DW      proc1, proc2            ; table de procedures
pcpt    DW      OFFSET compteur

        .CODE
proc1   PROC    NEAR
        MOV     DX, OFFSET m4
        CALL    ECRIRE
        RET
proc1   ENDP

proc2   PROC    NEAR
        MOV     AX, 4C02h               ; ne doit pas etre appelee
        INT     21h
proc2   ENDP

RAPPEL  PROC    NEAR
        MOV     DX, OFFSET m5
        CALL    ECRIRE
        RET
RAPPEL  ENDP

erreur: MOV     DX, OFFSET merr
        CALL    ECRIRE
        MOV     AX, 4C01h
        INT     21h

debut:  MOV     AX, @DATA
        MOV     DS, AX
        MOV     DX, OFFSET titre
        CALL    ECRIRE                  ; EXTRN NEAR (E8 + correction)
        MOV     SI, OFFSET tabp         ; 1. DW etiquette
        MOV     DX, [SI]
        CALL    ECRIRE
        PUSH    DS                      ; 2. DD etiquette
        LDS     DX, tabf
        CALL    ECRIRE
        POP     DS
        MOV     AX, segd                ; 3. DW SEG etiquette
        MOV     BX, DS
        CMP     AX, BX
        JNE     erreur
        MOV     DX, tabp+4
        CALL    ECRIRE
        MOV     BX, 0                   ; 4. table de procedures
        CALL    tproc[BX]
        MOV     DX, pext                ; 5. DW variable externe
        CALL    ECRIRE
        MOV     DX, OFFSET m6
        CALL    ECRIRE
        MOV     AX, compteur            ; 6. variable externe (3)
        MOV     BX, pcpt
        ADD     AX, [BX]                ; 6
        MOV     DL, AL
        ADD     DL, '0'
        MOV     AH, 02h
        INT     21h
        MOV     DX, OFFSET crlf
        CALL    ECRIRE
        MOV     AX, SEG compteur        ; 7. SEG d'un EXTRN
        MOV     ES, AX
        CMP     WORD PTR ES:compteur, 3
        JE      ok6
        JMP     erreur
ok6:    CALL    ECRLOIN                 ; 8. EXTRN FAR : CALL 9A
        CALL    DWORD PTR pfar          ; 9. appel par pointeur DD
        CALL    APPELA                  ; 10. appel croise
        MOV     DX, OFFSET fin
        CALL    ECRIRE
        MOV     AX, 4C00h
        INT     21h

        END     debut

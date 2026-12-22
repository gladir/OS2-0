; 386HELLO.ASM - Bonjour, monde ! en assembleur 80386 (ML, PE32 Win32)
;
; Assembler et lier : ML 386HELLO.ASM   -> 386HELLO.EXE (PE32 console)
; Executer          : 386HELLO          (directement dans OS2-Zero)
;
; Le chargeur d'OS2-Zero lie les importations de KERNEL32.DLL par nom
; aux fonctions Win32 du noyau (GetStdHandle, WriteFile, ExitProcess).

.386
.MODEL FLAT

EXTERN GetStdHandle:PROC
EXTERN WriteFile:PROC
EXTERN ExitProcess:PROC

.DATA
msg     DB 'Bonjour, monde ! (80386, PE32 Win32)', 13, 10
LONGMSG EQU $ - msg
ecrit   DD 0

.CODE
start:
        PUSH -11                ; STD_OUTPUT_HANDLE
        CALL GetStdHandle       ; EAX = sortie standard

        PUSH 0                  ; lpOverlapped
        PUSH OFFSET ecrit       ; lpNumberOfBytesWritten
        PUSH LONGMSG            ; nNumberOfBytesToWrite
        PUSH OFFSET msg         ; lpBuffer
        PUSH EAX                ; hFile
        CALL WriteFile

        PUSH 0                  ; code de retour 0
        CALL ExitProcess

END start

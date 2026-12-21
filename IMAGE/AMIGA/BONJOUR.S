* Bonjour - premier programme pour l'assembleur Asm d'OS2-Zero
* Du Shell, ecrit le message dans la fenetre du Shell (Output()).
* Du Workbench, ouvre une fenetre CON: pour l'afficher, attend
* trois secondes (Delay) et la referme.
* Assembler :  Asm Bonjour.s Bonjour

ExecBase        equ     4
_LVOOpenLibrary equ     -552
_LVOCloseLibrary equ    -414
_LVOFindTask    equ     -294
_LVOForbid      equ     -132
_LVOWaitPort    equ     -384
_LVOGetMsg      equ     -372
_LVOReplyMsg    equ     -378
_LVOOpen        equ     -30
_LVOClose       equ     -36
_LVOWrite       equ     -48
_LVOOutput      equ     -60
_LVODelay       equ     -198
pr_MsgPort      equ     92
pr_CLI          equ     172
MODE_NEWFILE    equ     1006

Debut   movem.l d2-d4/a4-a6,-(sp)
        move.l  ExecBase.w,a6
        sub.l   a1,a1
        jsr     _LVOFindTask(a6)
        move.l  d0,a4
        tst.l   pr_CLI(a4)
        bne.s   .cli
        lea     pr_MsgPort(a4),a0       ; lance par le Workbench
        jsr     _LVOWaitPort(a6)
        lea     pr_MsgPort(a4),a0
        jsr     _LVOGetMsg(a6)
        move.l  d0,WbMsg
.cli    lea     DosNom(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,DosBase
        beq.s   .fin
        move.l  d0,a6
        tst.l   WbMsg
        bne.s   .fenetre
        jsr     _LVOOutput(a6)
        move.l  d0,d4
        bsr.s   Ecrit
        bra.s   .ferme
.fenetre
        lea     ConNom(pc),a0
        move.l  a0,d1
        move.l  #MODE_NEWFILE,d2
        jsr     _LVOOpen(a6)
        move.l  d0,d4
        beq.s   .ferme
        bsr.s   Ecrit
        move.l  #150,d1                 ; 3 secondes
        jsr     _LVODelay(a6)
        move.l  d4,d1
        jsr     _LVOClose(a6)
.ferme  move.l  a6,a1
        move.l  ExecBase.w,a6
        jsr     _LVOCloseLibrary(a6)
.fin    move.l  WbMsg,d0
        beq.s   .rendu
        move.l  ExecBase.w,a6
        jsr     _LVOForbid(a6)
        move.l  WbMsg,a1
        jsr     _LVOReplyMsg(a6)
.rendu  movem.l (sp)+,d2-d4/a4-a6
        moveq   #0,d0
        rts

* Ecrit : le texte dans le fichier d4
Ecrit   move.l  d4,d1
        lea     Texte(pc),a0
        move.l  a0,d2
        move.l  #TexteFin-Texte,d3
        jmp     _LVOWrite(a6)

DosNom  dc.b    'dos.library',0
ConNom  dc.b    'CON:40/40/560/60/Bonjour',0
Texte   dc.b    'Bonjour ! Ce programme a ',$E9,'t',$E9,' assembl',$E9
        dc.b    ' par Asm, l''assembleur 68000 int',$E9,'gr',$E9,'.',10
TexteFin
        even
DosBase dc.l    0
WbMsg   dc.l    0
        end

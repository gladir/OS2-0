* Serpent - jeu pour la manette du port 2 (ou le pave numerique)
* Ecran a lui (320 x 200, 4 couleurs), lecture directe du materiel :
* JOY1DAT ($DFF00C) pour les directions, le port A du CIA-A ($BFE001,
* bit 7) pour le bouton de tir, Paula (voie 0) pour les sons.
* Fleches du clavier aussi ; Echap quitte.
* Se lance du Shell ou du Workbench (message WBStartup).
* Assembler :  Asm Serpent.s Serpent

ExecBase        equ     4
_LVOOpenLibrary equ     -552
_LVOCloseLibrary equ    -414
_LVOAllocMem    equ     -198
_LVOFreeMem     equ     -210
_LVOFindTask    equ     -294
_LVOForbid      equ     -132
pr_MsgPort      equ     92
pr_CLI          equ     172
_LVOWaitPort    equ     -384
_LVOGetMsg      equ     -372
_LVOReplyMsg    equ     -378
_LVOOpenScreen  equ     -198
_LVOCloseScreen equ     -66
_LVOOpenWindow  equ     -204
_LVOCloseWindow equ     -72
_LVOMove        equ     -240
_LVODraw        equ     -246
_LVOSetAPen     equ     -342
_LVORectFill    equ     -306
_LVOText        equ     -60
_LVOSetRast     equ     -234
_LVOWaitTOF     equ     -270
_LVOSetRGB4     equ     -288

wd_RPort        equ     50
wd_UserPort     equ     86
sc_ViewPort     equ     44
im_Class        equ     20
im_Code         equ     24
IDCMP_RAWKEY    equ     $400

COLS            equ     40
LIGNES          equ     23
HAUT            equ     16              ; premiere ligne du terrain
CUSTOM          equ     $DFF000
JOY1DAT         equ     $00C
VHPOSR          equ     $006
DMACON          equ     $096
AUD0LC          equ     $0A0
AUD0LEN         equ     $0A4
AUD0PER         equ     $0A6
AUD0VOL         equ     $0A8
CIAAPRA         equ     $BFE001

Debut   movem.l d2-d7/a2-a6,-(sp)
        move.l  ExecBase.w,a6           ; lance par le Workbench ?
        sub.l   a1,a1
        jsr     _LVOFindTask(a6)
        move.l  d0,a4
        tst.l   pr_CLI(a4)
        bne.s   .cli
        lea     pr_MsgPort(a4),a0       ; oui : message WBStartup
        jsr     _LVOWaitPort(a6)
        lea     pr_MsgPort(a4),a0
        jsr     _LVOGetMsg(a6)
        move.l  d0,WbMsg
.cli
        move.l  ExecBase.w,a6
        lea     IntNom(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,IntBase
        beq     Sortie
        lea     GfxNom(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,GfxBase
        beq     Sortie
        moveq   #16,d0                  ; forme d'onde en memoire Chip
        move.l  #$10002,d1              ; MEMF_CHIP ! MEMF_CLEAR
        jsr     _LVOAllocMem(a6)
        move.l  d0,Onde
        beq     Sortie
        move.l  d0,a0
        moveq   #7,d1
.onde   move.b  #$50,(a0)+
        dbra    d1,.onde
        moveq   #7,d1
.onde2  move.b  #$B0,(a0)+
        dbra    d1,.onde2

        move.l  IntBase,a6
        lea     NouvEcran,a0
        jsr     _LVOOpenScreen(a6)
        move.l  d0,Ecran
        beq     Sortie
        lea     NouvFen,a0
        move.l  d0,NfEcran-NouvFen(a0)
        jsr     _LVOOpenWindow(a6)
        move.l  d0,Fenetre
        beq     Sortie
        move.l  d0,a0
        move.l  wd_RPort(a0),a5

* palette : fond bleu nuit, texte blanc, serpent vert, fruit rouge
        move.l  GfxBase,a6
        lea     Palette(pc),a2
        moveq   #0,d4
.pal    move.l  Ecran,a0
        lea     sc_ViewPort(a0),a0
        move.l  d4,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d3
        move.b  (a2)+,d1
        move.b  (a2)+,d2
        move.b  (a2)+,d3
        jsr     _LVOSetRGB4(a6)
        addq.l  #1,d4
        cmp.l   #4,d4
        blt.s   .pal
        move.w  CUSTOM+VHPOSR,d0        ; graine du hasard
        add.w   d0,Graine

* ecran de titre
        bsr     Efface
        lea     TxTitre(pc),a0
        moveq   #116,d0
        moveq   #60,d1
        moveq   #3,d2
        bsr     Ecrit
        lea     TxAide1(pc),a0
        moveq   #20,d0
        moveq   #92,d1
        moveq   #1,d2
        bsr     Ecrit
        lea     TxAide2(pc),a0
        moveq   #20,d0
        moveq   #108,d1
        moveq   #1,d2
        bsr     Ecrit
        lea     TxAide3(pc),a0
        moveq   #20,d0
        move.l  #140,d1
        moveq   #2,d2
        bsr     Ecrit
        lea     TxAide4(pc),a0
        moveq   #20,d0
        moveq   #124,d1
        moveq   #1,d2
        bsr     Ecrit
        lea     TxAide5(pc),a0
        moveq   #20,d0
        move.l  #156,d1
        moveq   #2,d2
        bsr     Ecrit
        bsr     AttendTir
        tst.w   Quitte
        bne     Sortie

NouvPartie
        bsr     Efface
        lea     Grille,a0               ; terrain vide
        move.w  #COLS*LIGNES-1,d0
.vide   clr.b   (a0)+
        dbra    d0,.vide
        move.l  GfxBase,a6              ; trait sous la ligne du score
        move.l  a5,a1
        moveq   #1,d0
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        moveq   #0,d0
        moveq   #HAUT-3,d1
        jsr     _LVOMove(a6)
        move.l  a5,a1
        move.l  #319,d0
        moveq   #HAUT-3,d1
        jsr     _LVODraw(a6)
        clr.w   Score
        clr.w   Pousse
        clr.w   Tempo
        clr.w   Dir
        clr.w   Voulu
        clr.w   Queue
        move.w  #-1,Tete
        moveq   #5,d6                   ; trois anneaux en ligne 11
.anneau move.w  d6,d0
        moveq   #11,d1
        bsr     Ajoute
        addq.w  #1,d6
        cmp.w   #8,d6
        blt.s   .anneau
        bsr     PoseFruit
        bsr     AfficheScore

Boucle  move.l  GfxBase,a6
        jsr     _LVOWaitTOF(a6)
        bsr     SonTrame
        bsr     Messages
        tst.w   Quitte
        bne     Sortie
        bsr     Manette
        addq.w  #1,Tempo
        cmp.w   #5,Tempo
        blt.s   Boucle
        clr.w   Tempo
        move.w  Voulu,d0                ; pas de demi-tour
        move.w  Dir,d1
        eor.w   d0,d1
        cmp.w   #2,d1
        beq.s   .garde
        move.w  d0,Dir
.garde  move.w  Tete,d0                 ; position de la tete
        lea     Corps,a0
        add.w   d0,d0
        move.w  0(a0,d0.w),d0
        moveq   #0,d1
        move.b  d0,d1                   ; ligne
        lsr.w   #8,d0                   ; colonne
        move.w  Dir,d2
        bne.s   .d1
        addq.w  #1,d0                   ; 0 : droite
        bra.s   .test
.d1     cmp.w   #1,d2
        bne.s   .d2
        addq.w  #1,d1                   ; 1 : bas
        bra.s   .test
.d2     cmp.w   #2,d2
        bne.s   .d3
        subq.w  #1,d0                   ; 2 : gauche
        bra.s   .test
.d3     subq.w  #1,d1                   ; 3 : haut
.test   tst.w   d0
        bmi     Perdu
        cmp.w   #COLS,d0
        bge     Perdu
        tst.w   d1
        bmi     Perdu
        cmp.w   #LIGNES,d1
        bge     Perdu
        move.w  d1,d2
        mulu    #COLS,d2
        add.w   d0,d2
        lea     Grille,a0
        move.b  0(a0,d2.w),d3
        cmp.b   #1,d3
        beq     Perdu
        movem.w d0-d1,-(sp)
        cmp.b   #2,d3
        bne.s   .pasfruit
        addq.w  #1,Score
        addq.w  #3,Pousse
        move.w  #254,d0
        moveq   #5,d1
        bsr     Bip
        bsr     AfficheScore
        movem.w (sp),d0-d1
        bsr     Ajoute
        bsr     PoseFruit
        bra.s   .suite
.pasfruit
        tst.w   Pousse
        beq.s   .queue
        subq.w  #1,Pousse
        bra.s   .tete
.queue  bsr     Retire
.tete   movem.w (sp),d0-d1
        bsr     Ajoute
.suite  addq.l  #4,sp
        bra     Boucle

Perdu   move.w  #800,d0
        moveq   #25,d1
        bsr     Bip
        lea     TxPerdu(pc),a0
        moveq   #120,d0
        moveq   #90,d1
        moveq   #3,d2
        bsr     Ecrit
        lea     TxRejoue(pc),a0
        moveq   #40,d0
        moveq   #110,d1
        moveq   #1,d2
        bsr     Ecrit
        bsr     AttendTir
        tst.w   Quitte
        beq     NouvPartie

Sortie  move.w  #1,CUSTOM+DMACON
        move.l  IntBase,d0
        beq.s   .s3
        move.l  d0,a6
        move.l  Fenetre,d0
        beq.s   .s1
        move.l  d0,a0
        jsr     _LVOCloseWindow(a6)
.s1     move.l  Ecran,d0
        beq.s   .s2
        move.l  d0,a0
        jsr     _LVOCloseScreen(a6)
.s2     move.l  ExecBase.w,a6
        move.l  IntBase,a1
        jsr     _LVOCloseLibrary(a6)
.s3     move.l  ExecBase.w,a6
        move.l  Onde,d0
        beq.s   .s4
        move.l  d0,a1
        moveq   #16,d0
        jsr     _LVOFreeMem(a6)
.s4     move.l  GfxBase,d0
        beq.s   .s5
        move.l  d0,a1
        jsr     _LVOCloseLibrary(a6)
.s5
        move.l  WbMsg,d0                ; rendre le message WBStartup
        beq.s   .rendu
        move.l  ExecBase.w,a6
        jsr     _LVOForbid(a6)
        move.l  WbMsg,a1
        jsr     _LVOReplyMsg(a6)
.rendu
        movem.l (sp)+,d2-d7/a2-a6
        moveq   #0,d0
        rts

* Ajoute : nouvelle tete en (d0 colonne, d1 ligne)
Ajoute  move.w  Tete,d2
        addq.w  #1,d2
        and.w   #1023,d2
        move.w  d2,Tete
        add.w   d2,d2
        lea     Corps,a0
        move.w  d0,d3
        lsl.w   #8,d3
        or.w    d1,d3
        move.w  d3,0(a0,d2.w)
        move.w  d1,d2
        mulu    #COLS,d2
        add.w   d0,d2
        lea     Grille,a0
        move.b  #1,0(a0,d2.w)
        moveq   #2,d2
        bra     Case

* Retire : efface le dernier anneau
Retire  move.w  Queue,d2
        move.w  d2,d3
        addq.w  #1,d3
        and.w   #1023,d3
        move.w  d3,Queue
        add.w   d2,d2
        lea     Corps,a0
        move.w  0(a0,d2.w),d0
        moveq   #0,d1
        move.b  d0,d1
        lsr.w   #8,d0
        move.w  d1,d2
        mulu    #COLS,d2
        add.w   d0,d2
        lea     Grille,a0
        clr.b   0(a0,d2.w)
        moveq   #0,d2
        bra     Case

* Case : carre de la case (d0, d1) en couleur d2
Case    movem.l d2-d3/a6,-(sp)
        move.l  GfxBase,a6
        move.w  d0,-(sp)
        move.w  d1,-(sp)
        move.l  a5,a1
        move.l  d2,d0
        jsr     _LVOSetAPen(a6)
        moveq   #0,d0
        moveq   #0,d1
        move.w  (sp)+,d1
        move.w  (sp)+,d0
        lsl.l   #3,d0
        lsl.l   #3,d1
        add.l   #HAUT,d1
        move.l  d0,d2
        addq.l  #6,d2
        move.l  d1,d3
        addq.l  #6,d3
        move.l  a5,a1
        jsr     _LVORectFill(a6)
        movem.l (sp)+,d2-d3/a6
        rts

* PoseFruit : une case libre au hasard
PoseFruit
.encore bsr     Hasard
        moveq   #0,d1
        move.w  d0,d1
        divu    #COLS,d1
        swap    d1
        move.w  d1,d4                   ; colonne
        bsr     Hasard
        moveq   #0,d1
        move.w  d0,d1
        divu    #LIGNES,d1
        swap    d1                      ; ligne
        move.w  d1,d2
        mulu    #COLS,d2
        add.w   d4,d2
        lea     Grille,a0
        tst.b   0(a0,d2.w)
        bne.s   .encore
        move.b  #2,0(a0,d2.w)
        move.w  d4,d0
        moveq   #3,d2
        bra     Case

Hasard  move.w  Graine,d0
        mulu    #25173,d0
        add.l   #13849,d0
        move.w  d0,Graine
        lsr.w   #3,d0
        rts

* Manette : JOY1DAT -> direction voulue
Manette move.w  CUSTOM+JOY1DAT,d0
        move.w  d0,d1
        lsr.w   #1,d1
        eor.w   d0,d1
        btst    #1,d0
        beq.s   .m1
        clr.w   Voulu                   ; droite
        rts
.m1     btst    #9,d0
        beq.s   .m2
        move.w  #2,Voulu                ; gauche
        rts
.m2     btst    #0,d1
        beq.s   .m3
        move.w  #1,Voulu                ; bas
        rts
.m3     btst    #8,d1
        beq.s   .m4
        move.w  #3,Voulu                ; haut
.m4     rts

* Messages : touches (fleches, Echap, Espace)
Messages
        move.l  Fenetre,a0
        move.l  wd_UserPort(a0),a0
        move.l  ExecBase.w,a6
        jsr     _LVOGetMsg(a6)
        tst.l   d0
        beq.s   .fin
        move.l  d0,a1
        move.l  im_Class(a1),d2
        move.w  im_Code(a1),d3
        jsr     _LVOReplyMsg(a6)
        cmp.l   #IDCMP_RAWKEY,d2
        bne.s   Messages
        cmp.w   #$45,d3
        bne.s   .k1
        move.w  #1,Quitte
.k1     cmp.w   #$40,d3
        bne.s   .k2
        move.w  #1,TirClavier
.k2     cmp.w   #$4C,d3
        bne.s   .k3
        move.w  #3,Voulu
.k3     cmp.w   #$4D,d3
        bne.s   .k4
        move.w  #1,Voulu
.k4     cmp.w   #$4E,d3
        bne.s   .k5
        clr.w   Voulu
.k5     cmp.w   #$4F,d3
        bne.s   Messages
        move.w  #2,Voulu
        bra.s   Messages
.fin    rts

* AttendTir : attend le bouton de tir (ou Espace, ou Echap)
AttendTir
        clr.w   TirClavier
.lache  move.l  GfxBase,a6              ; d'abord bouton relache
        jsr     _LVOWaitTOF(a6)
        bsr     SonTrame
        bsr     Messages
        btst    #7,CIAAPRA
        beq.s   .lache
.attend move.l  GfxBase,a6
        jsr     _LVOWaitTOF(a6)
        bsr     SonTrame
        bsr     Messages
        tst.w   Quitte
        bne.s   .fin
        tst.w   TirClavier
        bne.s   .fin
        btst    #7,CIAAPRA
        bne.s   .attend
.fin    rts

* Bip : son carre de periode d0 pendant d1 trames (voie 0 de Paula)
Bip     lea     CUSTOM,a0
        move.l  Onde,AUD0LC(a0)
        move.w  #8,AUD0LEN(a0)
        move.w  d0,AUD0PER(a0)
        move.w  #48,AUD0VOL(a0)
        move.w  #$8201,DMACON(a0)
        move.w  d1,BipT
        rts

SonTrame
        tst.w   BipT
        beq.s   .rien
        subq.w  #1,BipT
        bne.s   .rien
        move.w  #1,CUSTOM+DMACON
.rien   rts

* Efface : terrain et score
Efface  move.l  GfxBase,a6
        move.l  a5,a1
        moveq   #0,d0
        jmp     _LVOSetRast(a6)

AfficheScore
        move.l  GfxBase,a6
        move.l  a5,a1
        moveq   #0,d0
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        moveq   #0,d0
        moveq   #0,d1
        move.l  #319,d2
        moveq   #11,d3
        jsr     _LVORectFill(a6)
        lea     TxScore(pc),a0          ; "Score : " puis le nombre
        lea     Tampon,a1
.cp     move.b  (a0)+,(a1)+
        bne.s   .cp
        subq.l  #1,a1
        moveq   #0,d0
        move.w  Score,d0
        lea     Chiffres+6,a0
        clr.b   -(a0)
.ch     divu    #10,d0
        swap    d0
        add.b   #'0',d0
        move.b  d0,-(a0)
        clr.w   d0
        swap    d0
        tst.w   d0
        bne.s   .ch
.cp2    move.b  (a0)+,(a1)+
        bne.s   .cp2
        lea     Tampon,a0
        moveq   #8,d0
        moveq   #9,d1
        moveq   #1,d2
        bra     Ecrit

* Ecrit : texte a0 (termine par 0) en (d0, d1), couleur d2
Ecrit   movem.l d2-d4/a2/a6,-(sp)
        move.l  a0,a2
        move.l  d0,d3
        move.l  d1,d4
        move.l  GfxBase,a6
        move.l  a5,a1
        move.l  d2,d0
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        move.l  d3,d0
        move.l  d4,d1
        jsr     _LVOMove(a6)
        move.l  a2,a0
        moveq   #-1,d0
.long   addq.l  #1,d0
        tst.b   (a0)+
        bne.s   .long
        move.l  a2,a0
        move.l  a5,a1
        jsr     _LVOText(a6)
        movem.l (sp)+,d2-d4/a2/a6
        rts

IntNom  dc.b    'intuition.library',0
GfxNom  dc.b    'graphics.library',0
TxEcran dc.b    'Serpent',0
TxTitre dc.b    'S E R P E N T',0
TxAide1 dc.b    'Manette (port 2) ou fl',$E8,'ches',0
TxAide2 dc.b    'Mangez les fruits, ',$E9,'vitez les murs',0
TxAide4 dc.b    'et ne vous mordez pas la queue !',0
TxAide3 dc.b    'Tir ou Espace : jouer',0
TxAide5 dc.b    'Echap : quitter',0
TxPerdu dc.b    'P E R D U !',0
TxRejoue dc.b   'Tir : rejouer  Echap : quitter',0
TxScore dc.b    'Serpent      Score : ',0
Palette dc.b    0,0,4, 15,15,15, 2,12,2, 15,3,1
        even
IntBase dc.l    0
GfxBase dc.l    0
Onde    dc.l    0
Ecran   dc.l    0
Fenetre dc.l    0
WbMsg   dc.l    0
Graine  dc.w    12345
Quitte  dc.w    0
TirClavier dc.w 0
BipT    dc.w    0
Score   dc.w    0
Pousse  dc.w    0
Tempo   dc.w    0
Dir     dc.w    0
Voulu   dc.w    0
Tete    dc.w    0
Queue   dc.w    0
NouvEcran
        dc.w    0,0,320,200,2
        dc.b    0,1
        dc.w    0,$F                    ; basse resolution, CUSTOMSCREEN
        dc.l    0,TxEcran,0,0
NouvFen dc.w    0,0,320,200
        dc.b    0,1
        dc.l    IDCMP_RAWKEY
        dc.l    $11900                  ; BACKDROP BORDERLESS ACTIVATE RMBTRAP
        dc.l    0,0,0
NfEcran dc.l    0,0
        dc.w    0,0,0,0,$F
Chiffres ds.b   6
Tampon  ds.b    40
        even
Grille  ds.b    COLS*LIGNES
        even
Corps   ds.w    1024
        end

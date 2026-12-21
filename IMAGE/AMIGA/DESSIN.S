* Dessin - fenetre du Workbench dessinee avec graphics.library
* Un eventail de traits de couleur, un cadre et un texte ; un clic
* dans la fenetre y pose un carre. Le gadget de fermeture termine.
* Se lance du Shell ou du Workbench (message WBStartup).
* Assembler :  Asm Dessin.s Dessin

ExecBase        equ     4
_LVOOpenLibrary equ     -552
_LVOCloseLibrary equ    -414
_LVOWaitPort    equ     -384
_LVOFindTask    equ     -294
_LVOForbid      equ     -132
pr_MsgPort      equ     92
pr_CLI          equ     172
_LVOGetMsg      equ     -372
_LVOReplyMsg    equ     -378
_LVOOpenWindow  equ     -204
_LVOCloseWindow equ     -72
_LVOMove        equ     -240
_LVODraw        equ     -246
_LVOSetAPen     equ     -342
_LVORectFill    equ     -306
_LVOText        equ     -60

wd_RPort        equ     50
wd_UserPort     equ     86
im_Class        equ     20
im_Code         equ     24
im_MouseX       equ     32
im_MouseY       equ     34
IDCMP_CLOSEWINDOW equ   $200
IDCMP_MOUSEBUTTONS equ  $8
SELECTDOWN      equ     $68
LARGEUR         equ     300
HAUTEUR         equ     150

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
        beq     .fin
        lea     GfxNom(pc),a1
        moveq   #0,d0
        jsr     _LVOOpenLibrary(a6)
        move.l  d0,GfxBase
        beq     .fermeint
        move.l  IntBase,a6
        lea     NouvFen,a0
        jsr     _LVOOpenWindow(a6)
        move.l  d0,Fenetre
        beq     .fermegfx
        move.l  d0,a0
        move.l  wd_RPort(a0),a5         ; a5 = RastPort
        move.l  GfxBase,a6

* eventail : des traits du coin inferieur gauche vers le haut
        moveq   #0,d6                   ; numero du trait
.trait  move.l  d6,d0
        and.l   #3,d0
        addq.l  #1,d0                   ; couleurs 1 a 3
        cmp.l   #4,d0
        bne.s   .coul
        moveq   #1,d0
.coul   move.l  a5,a1
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        moveq   #12,d0
        move.l  #HAUTEUR-8,d1
        jsr     _LVOMove(a6)
        move.l  d6,d0
        mulu    #9,d0
        add.l   #12,d0
        moveq   #16,d1
        move.l  a5,a1
        jsr     _LVODraw(a6)
        addq.l  #1,d6
        cmp.l   #31,d6
        blt.s   .trait

* cadre plein en couleur 3 et texte
        move.l  a5,a1
        moveq   #3,d0
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        move.l  #170,d0
        move.l  #96,d1
        move.l  #288,d2
        move.l  #140,d3
        jsr     _LVORectFill(a6)
        move.l  a5,a1
        moveq   #1,d0
        jsr     _LVOSetAPen(a6)
        move.l  a5,a1
        move.l  #176,d0
        move.l  #114,d1
        jsr     _LVOMove(a6)
        move.l  a5,a1
        lea     Msg1(pc),a0
        moveq   #Msg1Fin-Msg1,d0
        jsr     _LVOText(a6)
        move.l  a5,a1
        move.l  #176,d0
        move.l  #130,d1
        jsr     _LVOMove(a6)
        move.l  a5,a1
        lea     Msg2(pc),a0
        moveq   #Msg2Fin-Msg2,d0
        jsr     _LVOText(a6)

* boucle des messages
.attend move.l  Fenetre,a0
        move.l  wd_UserPort(a0),a0
        move.l  ExecBase.w,a6
        jsr     _LVOWaitPort(a6)
.msg    move.l  Fenetre,a0
        move.l  wd_UserPort(a0),a0
        move.l  ExecBase.w,a6
        jsr     _LVOGetMsg(a6)
        tst.l   d0
        beq.s   .attend
        move.l  d0,a1
        move.l  im_Class(a1),d7
        move.w  im_Code(a1),d5
        move.w  im_MouseX(a1),d3
        move.w  im_MouseY(a1),d4
        jsr     _LVOReplyMsg(a6)
        cmp.l   #IDCMP_CLOSEWINDOW,d7
        beq.s   .ferme
        cmp.l   #IDCMP_MOUSEBUTTONS,d7
        bne.s   .msg
        cmp.w   #SELECTDOWN,d5
        bne.s   .msg
        bsr     Carre
        bra.s   .msg

.ferme  move.l  IntBase,a6
        move.l  Fenetre,a0
        jsr     _LVOCloseWindow(a6)
.fermegfx
        move.l  ExecBase.w,a6
        move.l  GfxBase,a1
        jsr     _LVOCloseLibrary(a6)
.fermeint
        move.l  ExecBase.w,a6
        move.l  IntBase,a1
        jsr     _LVOCloseLibrary(a6)
.fin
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

* Carre : un carre de 9 points en (d3,d4), couleur suivante
Carre   move.l  GfxBase,a6
        move.l  Couleur,d0
        addq.l  #1,d0
        and.l   #3,d0
        bne.s   .c1
        moveq   #1,d0
.c1     move.l  d0,Couleur
        move.l  a5,a1
        jsr     _LVOSetAPen(a6)
        ext.l   d3
        ext.l   d4
        subq.l  #4,d3
        bmi.s   .rien
        subq.l  #4,d4
        bmi.s   .rien
        move.l  d3,d0
        move.l  d4,d1
        move.l  d3,d2
        addq.l  #8,d2
        move.l  d4,d3
        addq.l  #8,d3
        move.l  a5,a1
        jsr     _LVORectFill(a6)
.rien   rts

IntNom  dc.b    'intuition.library',0
GfxNom  dc.b    'graphics.library',0
Titre   dc.b    'Dessin (assembl',$E9,' par Asm)',0
Msg1    dc.b    'Cliquez dans'
Msg1Fin
Msg2    dc.b    'la fen',$EA,'tre !'
Msg2Fin
        even
IntBase dc.l    0
GfxBase dc.l    0
Fenetre dc.l    0
Couleur dc.l    0
WbMsg   dc.l    0
NouvFen dc.w    40,30,LARGEUR,HAUTEUR
        dc.b    0,1
        dc.l    IDCMP_CLOSEWINDOW!IDCMP_MOUSEBUTTONS
        dc.l    $100E                   ; DRAG DEPTH CLOSE ACTIVATE
        dc.l    0,0,Titre,0,0
        dc.w    100,50,640,256,1        ; WBENCHSCREEN
        end

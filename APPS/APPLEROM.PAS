{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CAPPLEIIROM)
  @description: APPLEROM - ROM maison de l'Apple II (14 Ko, $C800-$FFFF)
                pour l'emulateur APPLE2 d'OS2-Zero : moniteur et BASIC
                compatible Applesoft, ecrits en Pascal.
}

{ Compilation : OS2PC -CAPPLEIIROM APPS\APPLEROM.PAS OS2ZERO.ROM

  Taille (demande 153) : 14 Ko, de $C800 a $FFFF (directive IMAGE $C800,$FFFF).
  Les 12 Ko de $D000-$FFFF etaient pleins (11 octets libres) ; les 2 Ko
  de $C800-$CFFF sont une banque de ROM maison, toujours visible dans
  l'emulateur (aucune carte de l'emulateur n'utilise sa ROM d'extension
  $C800 : le Disk II n'a que $C600, le disque dur ProDOS que $C500). Le
  compilateur y range les plus gros sous-programmes (PtrGet, les mots
  cles, FOUT, la boucle du moniteur, le ramasse-miettes...). APPLE2
  charge les 2 premiers Ko en $C800 et les 12 suivants en $D000 ; une
  ROM d'origine de 12 Ko reste lue comme avant ($C800 vide).

  Cette ROM remplace les ROM d'origine de l'Apple II+ (proprietaires) :
  rien n'y est copie, tout est ecrit ici, en Pascal compile pour le 6502
  par OS2PC (blocs Asm pour les routines qui doivent preserver les
  registres ou etre rapides). Elle vise l'Apple II+ (48 Ko, 6502 NMOS,
  40 colonnes en majuscules) : c'est la machine dont les programmes
  dependent le moins des details de la ROM, et la carte langage (16 Ko
  de RAM en $D000-$FFFF) y est facultative.

  Compatibilite :
  - les points d'entree officiels du moniteur sont a leur adresse
    (COUT $FDED, COUT1 $FDF0, RDKEY $FD0C, KEYIN $FD1B, GETLN $FD6A,
    GETLN1 $FD6F, CROUT $FD8E, CROUT1 $FD8B, PRBYTE $FDDA, PRHEX $FDE3,
    HOME $FC58, CLREOP $FC42, CLREOL $FC9C, CLEOLZ $FC9E, VTAB $FC22,
    VTABZ $FC24, BASCALC $FBC1, BELL1 $FBDD, BELL $FF3A, WAIT $FCA8,
    PLOT $F800, HLINE $F819, VLINE $F828, CLRSCR $F832, CLRTOP $F836,
    GBASCALC $F847, SETCOL $F864, SCRN $F871, PRNTAX $F941, PRBLNK
    $F948, INIT $FB2F, SETTXT $FB39, SETGR $FB40, SETINV $FE80, SETNORM
    $FE84, SETKBD $FE89, SETVID $FE93, IRQ $FA40, RESET $FA62, MON
    $FF65, MONZ $FF69 ; les vecteurs $FFFA-$FFFF) ; une petite souche
    (instruction de 2 ou 3 octets puis JMP) y renvoie au code ;
  - la page zero du moniteur est la meme (WNDLFT $20 ... CV $25, BASL
    $28, INVFLG $32, PROMPT $33, CSWL $36, KSWL $38, A1L $3C ... RNDL
    $4E) ; la page 3 aussi : $3F0 BRK, $3F2 RESET (et $3F4 = $3F3 EOR
    $A5), $3F5 & (JMP), $3F8 Ctrl-Y (JMP), $3FB NMI (JMP), $3FE IRQ ;
  - le BASIC range les lignes comme Applesoft (a partir de $0801 : lien,
    numero, jetons Applesoft $80-$EA, 0), garde ses pointeurs aux memes
    adresses (TXTTAB $67, VARTAB $69, ARYTAB $6B, STREND $6D, FRETOP $6F,
    MEMSIZ $73, CURLIN $75, PRGEND $AF, TXTPTR $B8 avec CHRGET en $B1 et
    CHRGOT en $B7), les variables au meme format (7 octets, nombres de 5
    octets, entiers %, chaines $) ; HIMEM: est en $9600 au demarrage ;
    l'entree a froid est en $E000, a chaud en $E003, & passe par $3F5,
    USR par $0A. Les adresses internes d'Applesoft ne sont pas toutes
    reprises, mais (demande 153) celles qu'appellent DOS 3.3 et
    BASIC.SYSTEM de ProDOS le sont (voir la fin du fichier) : RESTART
    $D43C/$D43F, FIX.LINKS $D4F2, FNDLIN $D61A, SETPTRS $D665, NEWSTT
    $D7D2, la trace $D80E-$D812, EXECUTE.STATEMENT $D820, l'erreur
    $D865 (X = numero, ONERR), LINPRT $ED24, NORMAL $F273 ; et dans le
    moniteur INSDS2 $F88E (LENGTH $2F, relogeur de DOS 3.3), OLDBRK
    $FA59, INPORT $FE8B, OUTPORT $FE95, IORTS $FF58, $FE1F (RTS) et
    $FBB3 = $EA (Apple II+). Les memes adresses de page zero que l'Apple
    II+ servent : REMSTK $F8 (pile a l'instruction), TRCFLG $F2 (TRACE),
    LOCK $D6, ERRFLG $D8, ERRNUM $DE, ONERR $F4. Ainsi DOS 3.3 (CATALOG,
    SAVE, LOAD, RUN, BLOAD, BSAVE, BRUN, INIT, erreurs par ONERR) et
    ProDOS 2.4 avec BASIC.SYSTEM (CAT, PREFIX, CREATE, SAVE, LOAD, RUN,
    -fichier, BSAVE, BRUN) marchent comme avec la ROM d'origine.

  Le moniteur (CALL -151 ou ]CALL -151, invite *) : adresse (affiche un
  octet), adr1.adr2 (zone), adr: octets (modifie), adrG (lance),
  destination<debut.finM (copie), Ctrl-E (registres), Ctrl-Y ($3F8),
  Ctrl-C ou Ctrl-B (retour au BASIC), et le Retour seul (suite de la
  zone). Faute de place dans la ROM, il n'y a ni desassembleur (L),
  ni mini-assembleur, ni comparaison (V), ni lecture et ecriture sur
  cassette (R, W) : ces commandes font sonner la cloche.

  Le BASIC (invite ]) : NEW, LIST, RUN, CONT, END, STOP, LET, PRINT
  (; , TAB( SPC(), INPUT, GET, IF ... THEN, GOTO, GOSUB, RETURN, POP,
  ON ... GOTO/GOSUB, FOR ... TO ... STEP, NEXT, DIM, DATA, READ, RESTORE,
  REM, DEF FN, CLEAR, HOME, HTAB, VTAB, TEXT, GR, COLOR=, PLOT, HLIN,
  VLIN, HGR, HGR2, HCOLOR=, HPLOT ... TO, INVERSE, NORMAL, FLASH, POKE,
  CALL, PR#, IN#, HIMEM:, LOMEM:, SPEED=, ONERR GOTO, RESUME, WAIT, &,
  TRACE, NOTRACE, LOAD et SAVE (fichiers texte de l'hote par la carte
  de service de l'emulateur, connecteur 7), DEL ; fonctions ABS SGN INT
  SQR RND LOG EXP SIN COS TAN ATN PEEK FRE POS PDL SCRN( USR LEN ASC VAL
  STR$ CHR$ LEFT$ RIGHT$ MID$ FN ; operateurs + - * / ^ = <> < > <= >=
  AND OR NOT ; nombres en virgule flottante de 5 octets (9 chiffres).
  DRAW, XDRAW, ROT=, SCALE= (tables de formes), SHLOAD, STORE et
  RECALL (cassette) sont reconnus mais sans effet (ignores comme DATA).

  Page zero propre a cette ROM (zones internes d'Applesoft, que les
  programmes n'utilisent pas) : $0D-$12 temporaires du compilateur,
  $13-$18 cadres des routines appelables de l'exterieur (region 2),
  $50-$66, $87-$89 et $D0-$D3 variables du BASIC, $8A-$9C cadres des procedures
  du BASIC et du moniteur (qui se recouvrent selon les appels), $0100-
  $013F tampons et variables (la pile du 6502 ne descend pas si bas). Les zones laissees
  libres aux programmes par Applesoft ($06-$09, $19-$1F, $CE-$CF, $D7,
  $E3, $EB-$EF, $FA-$FF) ne sont jamais touchees. }

Program AppleRom;

{$R-,S-,I-}
{$IMAGE $C800,$FFFF}
{$TEMP $0D,$0F,$11}
{$FRAME1 $8A,$98}
{$FRAME2 $13,$18}
{$RAM $0100,$010F}
{ $0110-$011F CBUF, $0120-$0133 TMP5 a TMP8, $0134-$0139 moniteur, $013A-$014F BASIC,
  pile du 6502 de $01F8 a $0150 }

Const
  { commutateurs }
  KBD = $C000; KBDSTRB = $C010; SPKR = $C030;
  TXTCLR = $C050; TXTSET = $C051; MIXCLR = $C052; MIXSET = $C053;
  LOWSCR = $C054; HISCR = $C055; LORES = $C056; HIRES = $C057;

Var
  { --- page zero du moniteur (adresses officielles) --- }
  WndLft : Byte Absolute $20;
  WndWdth : Byte Absolute $21;
  WndTop : Byte Absolute $22;
  WndBtm : Byte Absolute $23;
  Ch : Byte Absolute $24;
  Cv : Byte Absolute $25;
  GBas : Word Absolute $26;
  Bas : Word Absolute $28;
  Bas2 : Word Absolute $2A;
  H2 : Byte Absolute $2C;
  V2 : Byte Absolute $2D;
  Color : Byte Absolute $30;
  Mode : Byte Absolute $31;
  InvFlg : Byte Absolute $32;
  Prompt : Byte Absolute $33;
  YSav : Byte Absolute $34;
  Csw : Word Absolute $36;
  Ksw : Word Absolute $38;
  PcW : Word Absolute $3A;
  A1 : Word Absolute $3C;
  A2 : Word Absolute $3E;
  A3 : Word Absolute $40;
  A4 : Word Absolute $42;
  A5 : Word Absolute $44;
  RegA : Byte Absolute $45;
  RegX : Byte Absolute $46;
  RegY : Byte Absolute $47;
  RegP : Byte Absolute $48;
  RegS : Byte Absolute $49;
  RndW : Word Absolute $4E;
  { --- variables du moniteur (page 1, sous la pile) --- }
  MonMode : Byte Absolute $0134;      { 0 rien, 1 '.', 2 ':' }
  MonPtr : Byte Absolute $0135;       { position dans la ligne }
  MonNum : Word Absolute $0136;
  MonLast : Word Absolute $0138;
  { tampon de saisie }
  InBuf : Array[0..255] Of Byte Absolute $0200;

{ ==================================================================== }
{ Ecran texte : BASCALC, COUT1, retour a la ligne, defilement           }
{ ==================================================================== }

{$REGION 2}
Procedure Bell1; Forward;

{ BASCALC : A = ligne (0-23) -> BASL/BASH (sans la marge) }
{$ORG $FBC1}
Procedure BasCalc; Assembler;
Asm
  PHA
  LSR A
  AND #$03
  ORA #$04
  STA $29
  PLA
  AND #$18
  BCC @1
  ADC #$7F
@1:
  STA $28
  ASL A
  ASL A
  ORA $28
  STA $28
End;

{ VTABZ : A = ligne -> BASL = debut de la ligne + marge gauche }
Procedure VTabZ; Assembler;
Asm
  JSR BasCalc
  CLC
  LDA $28
  ADC $20
  STA $28
End;

{ efface la ligne de BASL depuis la colonne Y jusqu'au bord droit }
Procedure ClEolZ; Assembler;
Asm
  LDA #$A0
@1:
  STA ($28),Y
  INY
  CPY $21
  BCC @1
End;

{ defilement de la fenetre d'une ligne vers le haut }
Procedure Scroll; Assembler;
Asm
  LDA $22
  PHA
  JSR VTabZ
@L:
  LDA $28
  STA $2A
  LDA $29
  STA $2B
  PLA
  CLC
  ADC #1
  CMP $23
  BCS @Last
  PHA
  JSR VTabZ
  LDY $21
@C:
  DEY
  BMI @L
  LDA ($28),Y
  STA ($2A),Y
  JMP @C
@Last:
  LDY #0
  JSR ClEolZ
  LDA $25
  JMP VTabZ
End;

{ saut de ligne : CV+1, defilement en bas de la fenetre }
Procedure LineFeed; Assembler;
Asm
  INC $25
  LDA $25
  CMP $23
  BCC @1
  DEC $25
  JMP Scroll
@1:
  JMP VTabZ
End;

{ retour du chariot : colonne 0 et saut de ligne }
Procedure CarRet; Assembler;
Asm
  LDA #0
  STA $24
  JMP LineFeed
End;

{ curseur une ligne plus haut (si possible) }
Procedure CurUp; Assembler;
Asm
  LDA $22
  CMP $25
  BCS @1
  DEC $25
  LDA $25
  JMP VTabZ
@1:
End;

{ COUT1 : sortie d'un caractere (A, bit 7 a 1) sur l'ecran ; A, X et Y
  sont preserves }
Procedure Cout1Body; Assembler;
Asm
  CMP #$A0
  BCC @Ctl
  AND $32
  LDY $24
  STA ($28),Y
  INC $24
  LDA $24
  CMP $21
  BCC @Ret
  JMP CarRet
@Ctl:
  CMP #$8D
  BNE @1
  JMP CarRet
@1:
  CMP #$8A
  BNE @2
  JMP LineFeed
@2:
  CMP #$88
  BNE @3
  DEC $24
  BPL @Ret
  LDA $21
  STA $24
  DEC $24
  JMP CurUp
@3:
  CMP #$87
  BNE @Ret
  JMP Bell1
@Ret:
End;

{ COUT1 : caractere dans A, A, X et Y preserves }
{$ORG $FDF0}
Procedure Cout1Impl; Assembler;
Asm
  PHA
  STY $35
  JSR Cout1Body
  LDY $35
  PLA
End;

{ ==================================================================== }
{ Clavier : RDKEY, KEYIN, GETLN                                         }
{ ==================================================================== }

{ KEYIN : attend une touche (A = caractere sous le curseur, Y = CH) ;
  compte RNDL/RNDH pendant l'attente (germe du hasard) }
{$ORG $FD1B}
Procedure KeyInImpl; Assembler;
Asm
@W:
  INC $4E
  BNE @1
  INC $4F
@1:
  BIT $C000
  BPL @W
  STA ($28),Y
  LDA $C000
  BIT $C010
End;

{ GETLN1 : lit une ligne dans $0200 (fin : $8D) ; X = longueur.
  Gauche (Ctrl-H) recule (au debut de la ligne : nouvelle ligne et invite,
  comme le moniteur d'origine ; BASIC.SYSTEM de ProDOS rend ce code apres
  chacune de ses commandes pour faire reafficher l'invite), droite
  (Ctrl-U) reprend le caractere de l'ecran, Ctrl-X annule la ligne. }
Procedure GetLn1Impl; Assembler;
Asm
@Start:
  LDX #0
@Next:
  JSR $FD0C
  CMP #$95
  BNE @NoCopy
  LDY $24
  LDA ($28),Y
  CMP #$A0
  BCS @NoCopy
  AND #$3F
  CMP #$20
  BCS @Up
  ORA #$40
@Up:
  ORA #$80
@NoCopy:
  CMP #$88
  BNE @NoBs
  TXA
  BNE @Bs1
  JMP $FD67
@Bs1:
  DEX
  LDA #$88
  JSR $FDED
  JMP @Next
@NoBs:
  CMP #$98
  BNE @NoCan
  LDA #$DC
  JSR $FDED
  JSR $FD8E
  LDA $33
  JSR $FDED
  JMP @Start
@NoCan:
  STA $0200,X
  CMP #$8D
  BEQ @End
  JSR $FDED
  INX
  CPX #$F8
  BCC @Next
  JSR $FF3A
  JMP @Next
@End:
  JSR $FC9C
  LDA #$8D
  JMP $FDED
End;

{ ==================================================================== }
{ Hexadecimal, effacements, temporisation, son                          }
{ ==================================================================== }

Procedure PrHexImpl; Assembler;
Asm
  AND #$0F
  ORA #$B0
  CMP #$BA
  BCC @1
  ADC #$06
@1:
  JMP $FDED
End;

Procedure PrByteImpl; Assembler;
Asm
  PHA
  LSR A
  LSR A
  LSR A
  LSR A
  JSR PrHexImpl
  PLA
  JMP PrHexImpl
End;

{ CLREOP : efface de la position du curseur au bas de la fenetre }
Procedure ClEopImpl; Assembler;
Asm
  LDY $24
  LDA $25
@L:
  PHA
  JSR VTabZ
  JSR ClEolZ
  LDY #0
  PLA
  CLC
  ADC #1
  CMP $23
  BCC @L
  LDA $25
  JMP VTabZ
End;

Procedure HomeImpl; Assembler;
Asm
  LDA $22
  STA $25
  LDA #0
  STA $24
  JMP ClEopImpl
End;

{ PRBL2 : X espaces }
Procedure PrBl2Impl; Assembler;
Asm
@1:
  LDA #$A0
  JSR $FDED
  DEX
  BNE @1
End;

{ BELL1 : bip d'environ 1 kHz pendant 0,1 s }
{$ORG $FBDD}
Procedure Bell1; Assembler;
Asm
  LDY #$C0
@1:
  LDA #$0D
  JSR $FCA8
  BIT $C030
  DEY
  BNE @1
End;

{ ==================================================================== }
{ Basse resolution (40 x 48, 16 couleurs)                               }
{ ==================================================================== }

{$ORG $F847}
Procedure GBasCalcImpl; Assembler;
Asm
  PHA
  LSR A
  AND #$03
  ORA #$04
  STA $27
  PLA
  AND #$18
  BCC @1
  ADC #$7F
@1:
  STA $26
  ASL A
  ASL A
  ORA $26
  STA $26
End;

{ PLOT : A = ligne (0-47), Y = colonne ; PLOT1 : meme bloc, Y = colonne }
{$ORG $F80E}
Procedure Plot1Impl; Assembler;
Asm
  LDA ($26),Y
  EOR $30
  AND $2E
  EOR ($26),Y
  STA ($26),Y
End;

Procedure PlotImpl; Assembler;
Asm
  LSR A
  PHP
  JSR GBasCalcImpl
  PLP
  LDA #$0F
  BCC @1
  LDA #$F0
@1:
  STA $2E
  JMP Plot1Impl
End;

{ HLINE : A = ligne, Y = premiere colonne, H2 = derniere }
{$ORG $F819}
Procedure HLineImpl; Assembler;
Asm
  JSR PlotImpl
@1:
  CPY $2C
  BCS @2
  INY
  JSR Plot1Impl
  JMP @1
@2:
End;

{ VLINE : A = premiere ligne, Y = colonne, V2 = derniere ligne }
Procedure VLineImpl; Assembler;
Asm
@1:
  PHA
  JSR PlotImpl
  PLA
  CMP $2D
  BCS @2
  ADC #1
  JMP @1
@2:
End;

{ CLRSC2 : efface les lignes 0 a Y de la basse resolution }
Procedure ClrSc2Impl; Assembler;
Asm
  STY $2D
  LDA #0
  STA $30
  LDY #39
@1:
  LDA #0
  JSR VLineImpl
  DEY
  BPL @1
End;

{$ORG $F864}
Procedure SetColImpl; Assembler;
Asm
  AND #$0F
  STA $30
  ASL A
  ASL A
  ASL A
  ASL A
  ORA $30
  STA $30
End;

{ SCRN : A = ligne, Y = colonne -> couleur du bloc }
{$ORG $F871}
Procedure ScrnImpl; Assembler;
Asm
  LSR A
  PHP
  JSR GBasCalcImpl
  LDA ($26),Y
  PLP
  BCC @1
  LSR A
  LSR A
  LSR A
  LSR A
@1:
  AND #$0F
End;

{ ==================================================================== }
{ Modes video : INIT, SETTXT, SETGR                                     }
{ ==================================================================== }

Procedure SetWndImpl; Assembler;
Asm
  STA $22
  LDA #0
  STA $20
  LDA #40
  STA $21
  LDA #24
  STA $23
  LDA #23
  STA $25
  JMP VTabZ
End;

Procedure SetGrImpl; Assembler;
Asm
  BIT $C050
  BIT $C053
  JSR $F836
  LDA #20
  JMP SetWndImpl
End;

{ ==================================================================== }
{ Points d'entree officiels du moniteur                                 }
{ ==================================================================== }

{$ORG $F800}
Procedure EPlot; Assembler; Asm JMP PlotImpl End;
{$ORG $F828}
Procedure EVLine; Assembler; Asm JMP VLineImpl End;
{$ORG $F832}
Procedure EClrScr; Assembler;
Asm
  LDY #$2F
  BNE @1
  LDY #$27
@1:
  JMP ClrSc2Impl
End;
{ INSDS2 ($F88E) : longueur de l'instruction dont A est le code ;
  LENGTH ($2F) = nombre d'octets apres le code (0 a 2 ; 0 pour un code
  inconnu). Le relogeur de DOS 3.3 (disquette System Master) s'en sert
  pour deplacer le DOS en haut de la memoire. Calcul par les champs du
  code (aaabbbcc) : table des longueurs par cc et bbb. }
Const InsLen : Array Of Byte = (
  0, 1, 0, 2, 1, 1, 0, 2,
  1, 1, 1, 2, 1, 1, 2, 2,
  1, 1, 0, 2, 0, 1, 0, 2);
{ $F88C : LDA (PCL,X), puis INSDS2 }
{$ORG $F88C}
Const InsDs1End : Array Of Byte = ($A1, $3A);
{$ORG $F88E}
Procedure EInsDs2; Assembler;
Asm
  TAY
  AND #3
  CMP #3
  BEQ @Bad
  ASL A
  ASL A
  ASL A
  STA $2F
  TYA
  LSR A
  LSR A
  AND #7
  ORA $2F
  TAX
  LDA InsLen,X
  CPX #0
  BNE @1
  CPY #$20
  BEQ @Jsr
  CPY #$A0
  LDA #0
  ROL A
  BPL @1
@Jsr:
  LDA #2
  BNE @1
@Bad:
  LDA #0
@1:
  STA $2F
  TYA
End;

{$ORG $F940}
Procedure EPrntYX; Assembler;
Asm
  TYA
  JSR PrByteImpl
  TXA
  JMP PrByteImpl
  LDX #3
  JMP PrBl2Impl
End;
{$ORG $FB2F}
Procedure EInit; Assembler;
Asm
  LDA #0
  STA $48
  BIT $C056
  BIT $C054
  BIT $C051
  LDA #0
  BEQ @W
  JMP SetGrImpl
@W:
  JMP SetWndImpl
End;
{$ORG $FBB3}
Const IdByte : Array Of Byte = ($EA);         { Apple II+ (ProDOS le lit) }
{$ORG $FC22}
Procedure EVTab; Assembler; Asm LDA $25; JMP VTabZ End;
{$ORG $FC42}
Procedure EClEop; Assembler; Asm JMP ClEopImpl End;
{$ORG $FC58}
Procedure EHome; Assembler; Asm JMP HomeImpl End;
{$ORG $FC62}
Procedure ECr; Assembler; Asm JMP CarRet End;
{$ORG $FC66}
Procedure ELf; Assembler; Asm JMP LineFeed End;
{$ORG $FC70}
Procedure EScroll; Assembler; Asm JMP Scroll End;
{$ORG $FC9C}
Procedure EClEol; Assembler; Asm LDY $24; JMP ClEolZ End;
{$ORG $FCA8}
Procedure EWait; Assembler;
Asm
  SEC
@1:
  PHA
@2:
  SBC #1
  BNE @2
  PLA
  SBC #1
  BNE @1
End;
{$ORG $FCB4}
{ NXTA4 : A4 + 1 puis NXTA1 ; NXTA1 : C = 1 si A1 >= A2, puis A1 + 1 }
Procedure NxtA4; Assembler;
Asm
  INC $42
  BNE @1
  INC $43
@1:
  LDA $3C
  CMP $3E
  LDA $3D
  SBC $3F
  INC $3C
  BNE @2
  INC $3D
@2:
End;
{$ORG $FD0C}
Procedure ERdKey; Assembler;
Asm
  LDY $24
  LDA ($28),Y
  PHA
  AND #$3F
  ORA #$40
  STA ($28),Y
  PLA
  JMP ($0038)
End;
{$ORG $FD67}
Procedure EGetLnZ; Assembler;
Asm
  JSR $FD8E
  LDA $33
  JSR $FDED
  JMP GetLn1Impl
End;
{$ORG $FD8B}
Procedure ECrOut1; Assembler;
Asm
  JSR $FC9C
  LDA #$8D
  JMP ($0036)
End;
{$ORG $FDDA}
Procedure EPrByte; Assembler; Asm JMP PrByteImpl End;
{$ORG $FDE3}
Procedure EPrHex; Assembler; Asm JMP PrHexImpl End;
{$ORG $FDED}
Procedure ECout; Assembler; Asm JMP ($0036) End;
{$ORG $FE80}
Procedure ESetInv; Assembler;
Asm
  LDY #$3F
  BNE @1
  LDY #$FF
@1:
  STY $32
End;
{ SETKBD $FE89 (LDA #0 puis INPORT $FE8B : KSW = emplacement A) et
  SETVID $FE93 (LDA #0 puis OUTPORT $FE95 : CSW = emplacement A) ; DOS 3.3
  s'en sert pour IN# et PR# }
Procedure PortSet; Forward;
{$ORG $FE89}
Const SetKbdCode : Array Of Byte = ($A9, $00);
{$ORG $FE8B}
Procedure EInPort; Assembler; Asm LDX #2; JMP PortSet End;
{$ORG $FE93}
Const SetVidCode : Array Of Byte = ($A9, $00);
{$ORG $FE95}
Procedure EOutPort; Assembler; Asm LDX #0; JMP PortSet End;
{ IDROUTINE de l'Apple IIgs : SEC / JSR $FE1F laisse C = 1 sur un II+ }
{$ORG $FE1F}
Const IdRts : Array Of Byte = ($60);
{ IORTS : un RTS (les cartes y trouvent leur adresse par JSR $FF58) }
{$ORG $FF58}
Const IoRts : Array Of Byte = ($60);
{$ORG $FF3A}
Procedure EBell; Assembler; Asm LDA #$87; JMP ($0036) End;

{ ==================================================================== }
{ Moniteur : commandes (invite *)                                       }
{ ==================================================================== }

{$REGION 1}

Procedure CrOut; External $FD8E;
Procedure PrByte(V : Byte); External $FDDA;
Procedure PrBlnk; External $F948;
Procedure GetLnZ; External $FD67;
Procedure Bell; External $FF3A;


{ chaine de la ROM terminee par 0 (bit 7 ajoute) }
Procedure PrStr(P : Word); Assembler;
Asm
  STA $0D
  STX $0E
  LDY #0
@1:
  LDA ($0D),Y
  BEQ @9
  ORA #$80
  JSR $FDED
  INY
  BNE @1
@9:
End;

Const RegNames : Array Of Byte = ($C1, $D8, $D9, $D0, $D3);

{ registres sauves par BRK / Ctrl-E : A=.. X=.. Y=.. P=.. S=.. }
Procedure ShowRegs; Assembler;
Asm
  JSR $FD8E
  LDA #0
  STA $2E
@1:
  LDA #$A0
  JSR $FDED
  LDX $2E
  LDA RegNames,X
  JSR $FDED
  LDA #$BD
  JSR $FDED
  LDX $2E
  LDA $45,X
  JSR $FDDA
  INC $2E
  LDA $2E
  CMP #5
  BCC @1
End;

{ affiche A1 a A2 : "adr- oo oo ..." (8 octets par ligne) }
Procedure MonDump; Assembler;
Asm
  SEC
  BCS @H
@1:
  LDA $3C
  AND #7
  BNE @3
@H:
  JSR $FD8E
  LDA $3D
  JSR $FDDA
  LDA $3C
  JSR $FDDA
  LDA #$AD
  JSR $FDED
@3:
  LDA #$A0
  JSR $FDED
  LDY #0
  LDA ($3C),Y
  JSR $FDDA
  JSR NxtA4
  BCC @1
End;

Procedure MonGo; Assembler;
Asm
  LDA $45
  LDX $46
  LDY $47
  JMP ($003C)
End;

{ boucle du moniteur : $34 position dans la ligne, $31 mode (0, 1 apres
  '.', 2 apres ':'), $2E chiffres lus, nombre en $0136 }
Procedure MonLoop; Assembler;
Asm
@Top:
  LDA #$AA
  STA $33
  JSR $FD67
  LDA #0
  STA $34
  STA $31
@Item:
  LDA #0
  STA $0136
  STA $0137
  STA $2E
@Dig:
  LDY $34
  LDA $0200,Y
  EOR #$B0
  CMP #10
  BCC @D1
  ADC #$88
  CMP #$FA
  BCC @NoHx
  AND #$0F
@D1:
  LDX #4
@D2:
  ASL $0136
  ROL $0137
  DEX
  BNE @D2
  ORA $0136
  STA $0136
  INC $34
  INC $2E
  BNE @Dig
@NoHx:
  LDA $2E
  BEQ @Cmd
  LDA $31
  CMP #2
  BNE @M1
  LDA $0136
  LDY #0
  STA ($40),Y
  INC $40
  BNE @Cmd
  INC $41
  BNE @Cmd
@M1:
  LDX $0136
  STX $3E
  LDX $0137
  STX $3F
  CMP #1
  BNE @M0
  LDA #0
  STA $31
  BEQ @Cmd
@M0:
  LDA $0136
  STA $3C
  LDA $0137
  STA $3D
@Cmd:
  LDY $34
  INC $34
  LDA $0200,Y
  CMP #$A0
  BEQ @Item
  CMP #$AE
  BNE @K1
  LDA #1
  STA $31
  BNE @Item
@K1:
  CMP #$BA
  BNE @K2
  LDA $3C
  STA $40
  LDA $3D
  STA $41
  LDA #2
  STA $31
  BNE @Item
@K2:
  CMP #$BC
  BNE @K3
  LDA $3E
  STA $42
  LDA $3F
  STA $43
  JMP @Item
@K3:
  CMP #$C7
  BNE @K4
  JSR MonGo
  JMP @Item
@K4:
  CMP #$CD
  BNE @K5
  LDY #0
@Mv:
  LDA ($3C),Y
  STA ($42),Y
  JSR NxtA4
  BCC @Mv
  JMP @Item
@K5:
  CMP #$83
  BNE @K6
  JMP $E003
@K6:
  CMP #$82
  BNE @K7
  JMP $E000
@K7:
  CMP #$99
  BNE @K8
  JSR $03F8
  JMP @Item
@K8:
  CMP #$85
  BNE @K9
  JSR ShowRegs
  JMP @Item
@K9:
  CMP #$8D
  BEQ @CR
  JSR $FF3A
  JMP @Top
@CR:
  LDA $2E
  BEQ @CR2
  LDA $31
  CMP #2
  BEQ @Top2
  JSR MonDump
  JMP @Top
@CR2:
  LDA $34
  CMP #1
  BNE @Top2
  LDA $3C
  ORA #7
  STA $3E
  LDA $3D
  STA $3F
  JSR MonDump
@Top2:
  JMP @Top
End;

{ MON : Retour seul = suite ; BRK : registres puis moniteur }
Procedure MonBrk; Assembler;
Asm
  JSR $FD8E
  SEC
  LDA $3A
  SBC #2
  PHA
  LDA $3B
  SBC #0
  JSR $FDDA
  PLA
  JSR $FDDA
  LDA #$AD
  JSR $FDED
  JSR ShowRegs
  JMP MonLoop
End;

Procedure MonEntry; Assembler;
Asm
  JSR $FD8E
  JMP MonLoop
End;

{ interruption : BRK (bit B du registre P empile) ou IRQ ($3FE) }
Procedure BrkSave; Forward;
{$ORG $FA40}
Procedure EIrq; Assembler;
Asm
  STA $45
  PLA
  PHA
  AND #$10
  BNE @Brk
  LDA $45
  JMP ($03FE)
@Brk:
  JMP BrkSave
End;
{ OLDBRK ($FA59) : affiche PC et registres, puis le moniteur (DOS 3.3 met
  JMP $FA59 dans le vecteur BRK $3F0) }
{$ORG $FA59}
Procedure EOldBrk; Assembler; Asm JMP MonBrk End;

Procedure BrkSave; Assembler;
Asm
  PLA
  STA $48
  PLA
  STA $3A
  PLA
  STA $3B
  STX $46
  STY $47
  TSX
  STX $49
  CLD
  JMP ($03F0)
End;

{ ==================================================================== }
{ Mise sous tension et Reset                                            }
{ ==================================================================== }

Const
  PwrTab : Array Of Byte = ($4C, $65, $FF, $4C, $65, $FF, $4C, $65, $FF, $65, $FF);
  BootMsg : Array Of Byte = ('OS2-ZERO ][', 0);

{ mise sous tension : vecteurs de la page 3, message, puis amorce par la
  premiere carte d'amorce trouvee (empreinte $20 $00 $03 $3C de la carte
  disque, connecteurs 7 a 1), sinon BASIC }
Procedure PwrUp; Assembler;
Asm
  LDA #<MonBrk
  STA $03F0
  LDA #>MonBrk
  STA $03F1
  LDA #$03
  STA $03F2
  LDA #$E0
  STA $03F3
  EOR #$A5
  STA $03F4
  LDX #10
@1:
  LDA PwrTab,X
  STA $03F5,X
  DEX
  BPL @1
  JSR $FC58
  LDA #13
  STA $24
  LDA #<BootMsg
  LDX #>BootMsg
  JSR PrStr
  LDX #$C7
@S:
  STX $3D
  LDA #0
  STA $3C
  LDY #1
  LDA ($3C),Y
  CMP #$20
  BNE @N
  LDY #3
  LDA ($3C),Y
  BNE @N
  LDY #5
  LDA ($3C),Y
  CMP #$03
  BNE @N
  LDY #7
  LDA ($3C),Y
  CMP #$3C
  BNE @N
  JMP ($003C)
@N:
  DEX
  CPX #$C0
  BNE @S
  JMP $E000
End;

Procedure ResetBody;
Begin
  Asm
    CLD
    JSR $FE84
    JSR $FB2F
    JSR $FE93
    JSR $FE89
    BIT $C058
    BIT $C05A
    BIT $C05D
    BIT $C05F
    BIT $C010
  End;
  If (Mem[$3F3] Xor $A5) = Mem[$3F4] Then Asm JMP ($03F2) End;
  PwrUp;
End;

{$ORG $FA62}
Procedure EReset; Assembler; Asm JMP ResetBody End;

{$ORG $FF59}
Procedure EOldRst; Assembler;
Asm
  JSR $FE84
  JSR $FB2F
  JSR $FE93
  JSR $FE89
  CLD
  JMP MonEntry
End;
{$ORG $FF69}
Procedure EMonZ; Assembler; Asm CLD; JMP MonEntry End;

{$ORG $FFFA}
Const Vectors : Array Of Word = ($03FB, $FA62, $FA40);

{ ==================================================================== }
{ BASIC : variables globales (page zero, adresses d'Applesoft)          }
{ ==================================================================== }

Var
  UsrJmp : Byte Absolute $0A;         { JMP de USR ($0A-$0C) }
  UsrAdr : Word Absolute $0B;
  TxtTab : Word Absolute $67;
  VarTab : Word Absolute $69;
  AryTab : Word Absolute $6B;
  StrEnd : Word Absolute $6D;
  FreTop : Word Absolute $6F;
  FreSpc : Word Absolute $71;
  MemSiz : Word Absolute $73;
  CurLin : Word Absolute $75;
  OldLin : Word Absolute $77;
  OldText : Word Absolute $79;
  DatLin : Word Absolute $7B;
  DatPtr : Word Absolute $7D;
  InPtr : Word Absolute $7F;
  VarNam : Word Absolute $81;
  VarPnt : Word Absolute $83;
  ForPnt : Word Absolute $85;
  Fac : Array[0..5] Of Byte Absolute $9D;   { exposant, mantisse (4), signe }
  FacW : Word Absolute $A0;                 { chaine : adresse (Fac[3..4]) }
  Arg : Array[0..5] Of Byte Absolute $A5;
  ArgW : Word Absolute $A8;
  SgnCmp : Byte Absolute $AB;
  FacExt : Byte Absolute $AC;
  PrgEnd : Word Absolute $AF;
  TxtPtr : Word Absolute $B8;
  RndSeed : Array[0..4] Of Byte Absolute $C9;
  ErrFlg : Byte Absolute $D8;
  ErrLin : Word Absolute $DA;
  ErrPos : Word Absolute $DC;
  ErrNum : Byte Absolute $DE;
  ErrStk : Byte Absolute $DF;
  HgrX : Word Absolute $E0;
  HgrY : Byte Absolute $E2;
  HColor : Byte Absolute $E4;
  HPag : Byte Absolute $E6;
  SpeedZ : Byte Absolute $F1;
  TrcFlg : Byte Absolute $F2;
  { variables propres a cette ROM (zones internes d'Applesoft) }
  ValTyp : Byte Absolute $50;         { $FF chaine, 0 nombre }
  IntFlg : Byte Absolute $51;         { $80 : variable entiere }
  Tok : Byte Absolute $52;
  Prec : Byte Absolute $53;
  RelOp : Byte Absolute $54;
  StkSav : Byte Absolute $55;         { pile du 6502 au debut de l'instruction }
  DimFlg : Byte Absolute $56;
  SubFlg : Byte Absolute $57;         { $80 : pas de tableau (FOR, FN) }
  P1 : Word Absolute $58;
  P2 : Word Absolute $5A;
  P3 : Word Absolute $5C;
  N1 : Word Absolute $5E;
  N2 : Word Absolute $60;
  B1 : Byte Absolute $62;
  B2 : Byte Absolute $63;
  B3 : Byte Absolute $64;
  FStk : Byte Absolute $65;           { ecriture de FOUT }
  DescLen : Byte Absolute $66;        { chaine temporaire : longueur, adresse }
  G1 : Byte Absolute $87;             { variables des procedures recursives }
  G2 : Byte Absolute $88;
  G3 : Byte Absolute $89;
  LinNum : Word Absolute $D0;
  DescPtr : Word Absolute $D2;
  I32 : Array[0..3] Of Byte Absolute $A6;   { entier de 32 bits (dans la mantisse d'ARG) }
  Tmp5 : Array[0..4] Of Byte Absolute $0120;   { nombres temporaires }
  Tmp6 : Array[0..4] Of Byte Absolute $0125;
  Tmp7 : Array[0..4] Of Byte Absolute $012A;
  Tmp8 : Array[0..4] Of Byte Absolute $012F;
  TempD : Array[0..11] Of Byte Absolute $013A;  { 4 descripteurs de chaines temporaires }
  TempN : Byte Absolute $0146;
  Subs : Array[0..3] Of Word Absolute $0147;   { indices d'un tableau }
  NSubs : Byte Absolute $014F;
  StmPtr : Word Absolute $D4;         { debut de l'instruction en cours (ONERR, CONT) }
  StmVec : Word Absolute $EC;         { adresse de l'instruction (JMP indirect) }
  OnErrLin : Word Absolute $F4;       { ligne de ONERR GOTO }
  GcTop : Word Absolute $00D0;        { (LinNum, libre pendant le ramasse-miettes) }
  GcLim : Word Absolute $0087;        { (G1/G2, libres pendant le ramasse-miettes) }
  FlashBit : Byte Absolute $F3;
  CBuf : Array[0..15] Of Byte Absolute $0110;   { conversion des nombres en texte }

Procedure ChrGet; External $00B1;
Procedure ChrGot; External $00B7;
Function KbdIn : Byte; External $FD0C;

{ caractere courant (CHRGOT) et suivant (CHRGET) en Pascal }
Function Cur : Byte; Assembler;
Asm
  JSR $00B7
End;


{ CHRGET d'Applesoft (copie en $B1-$C8 au demarrage a froid) : lit
  l'octet suivant du texte en sautant les espaces ; retenue a 0 si c'est
  un chiffre, Z a 1 si c'est ':' ou 0 }
Const ChrGetCode : Array Of Byte = (
  $E6, $B8, $D0, $02, $E6, $B9, $AD, $00, $08, $C9, $3A, $B0, $0A, $C9, $20,
  $F0, $EF, $38, $E9, $30, $38, $E9, $D0, $60);

{ ==================================================================== }
{ Erreurs                                                               }
{ ==================================================================== }

Const
  ErNext = 0; ErSyntax = 16; ErReturn = 22; ErData = 42; ErQty = 53; ErOver = 69; ErMem = 77;
  ErUndef = 90; ErSubs = 107; ErRedim = 120; ErDiv = 133; ErType = 163; ErLong = 176;
  ErDirect = 149; ErCplx = 191; ErCont = 210; ErUndFn = 224; ErBreak = 254;
  { messages : numero d'erreur puis texte (dernier caractere : bit 7) }
  { le code d'erreur est la position du message dans la table (comme
    Applesoft) ; BREAK (254) est a la position 240 }
  ErrMsgs : Array Of Byte = (
    'NEXT WITHOUT FO', $D2, 'SYNTA', $D8, 'RETURN WITHOUT GOSU', $C2,
    'OUT OF DAT', $C1, 'ILLEGAL QUANTIT', $D9, 'OVERFLO', $D7,
    'OUT OF MEMOR', $D9, 'UNDEF''D STATEMEN', $D4, 'BAD SUBSCRIP', $D4,
    'REDIM''D ARRA', $D9, 'DIVISION BY ZER', $CF, 'ILLEGAL DIREC', $D4,
    'TYPE MISMATC', $C8, 'STRING TOO LON', $C7, 'FORMULA TOO COMPLE', $D8,
    'CAN''T CONTINU', $C5, 'UNDEF''D FUNCTIO', $CE, 'BREA', $CB);

Procedure ErrorMain; Forward;

{ erreur A (ErrorMain remet la pile du 6502 en etat) }
Procedure Error(E : Byte); Assembler;
Asm
  STA $DE
  JMP ($E006)
End;

Procedure SynErr; Assembler; Asm LDA #16; JMP Error End;
Procedure QtyErr; Assembler; Asm LDA #53; JMP Error End;
Procedure TypErr; Assembler; Asm LDA #163; JMP Error End;

{ --- declarations anticipees --- }
Procedure FreeFac; Forward;
Procedure SaveOld; Forward;
Procedure DoRestore; Forward;
Procedure FreeTmp(D : Word); Forward;

{ le caractere courant doit etre C ; il est passe }
Procedure ChkCh(C : Byte); Assembler;
Asm
  LDY #0
  CMP ($B8),Y
  BEQ @1
  JMP SynErr
@1:
  JMP $00B1
End;

Procedure ChkComma; Assembler;
Asm
  LDA #$2C
  JMP ChkCh
End;

{ TXTPTR := TXTPTR + Y }
Procedure AddTxtY; Assembler;
Asm
  TYA
  CLC
  ADC $B8
  STA $B8
  BCC @1
  INC $B9
@1:
End;

{ virgule facultative : C = 1 si elle est la (et passee) }
Procedure ComOpt; Assembler;
Asm
  JSR $00B7
  CMP #$2C
  CLC
  BNE @9
  JSR $00B1
  SEC
@9:
End;

{ ==================================================================== }
{ Mots-cles : jetons $80-$EA (ordre et valeurs d'Applesoft)             }
{ ==================================================================== }

Const
  TkEnd = $80; TkFor = $81; TkNext = $82; TkData = $83; TkInput = $84; TkDim = $86; TkRead = $87;
  TkGr = $88; TkText = $89; TkHgr2 = $90; TkHgr = $91; TkHPlot = $93; TkHome = $97; TkLet = $AA;
  TkGoto = $AB; TkRun = $AC; TkIf = $AD; TkGosub = $B0; TkRem = $B2; TkOn = $B4; TkDef = $B8;
  TkPrint = $BA; TkTab = $C0; TkTo = $C1; TkFn = $C2; TkSpc = $C3; TkThen = $C4; TkAt = $C5;
  TkNot = $C6; TkStep = $C7; TkPlus = $C8; TkMinus = $C9; TkMul = $CA; TkDivi = $CB; TkPow = $CC;
  TkAnd = $CD; TkOr = $CE; TkGt = $CF; TkEq = $D0; TkLt = $D1; TkSgn = $D2; TkScrn = $D7;
  TkUsr = $D5; TkLen = $E3; TkStrS = $E4; TkChrS = $E7; TkLeftS = $E8; TkMidS = $EA;
  Keywords : Array Of Byte = (
    'EN', $C4, 'FO', $D2, 'NEX', $D4, 'DAT', $C1, 'INPU', $D4, 'DE', $CC, 'DI', $CD, 'REA', $C4,
    'G', $D2, 'TEX', $D4, 'PR', $A3, 'IN', $A3, 'CAL', $CC, 'PLO', $D4, 'HLI', $CE, 'VLI', $CE,
    'HGR', $B2, 'HG', $D2, 'HCOLOR', $BD, 'HPLO', $D4, 'DRA', $D7, 'XDRA', $D7, 'HTA', $C2,
    'HOM', $C5, 'ROT', $BD, 'SCALE', $BD, 'SHLOA', $C4, 'TRAC', $C5, 'NOTRAC', $C5,
    'NORMA', $CC, 'INVERS', $C5, 'FLAS', $C8, 'COLOR', $BD, 'PO', $D0, 'VTA', $C2,
    'HIMEM', $BA, 'LOMEM', $BA, 'ONER', $D2, 'RESUM', $C5, 'RECAL', $CC, 'STOR', $C5,
    'SPEED', $BD, 'LE', $D4, 'GOT', $CF, 'RU', $CE, 'I', $C6, 'RESTOR', $C5, $A6,
    'GOSU', $C2, 'RETUR', $CE, 'RE', $CD, 'STO', $D0, 'O', $CE, 'WAI', $D4, 'LOA', $C4,
    'SAV', $C5, 'DE', $C6, 'POK', $C5, 'PRIN', $D4, 'CON', $D4, 'LIS', $D4, 'CLEA', $D2,
    'GE', $D4, 'NE', $D7, 'TAB', $A8, 'T', $CF, 'F', $CE, 'SPC', $A8, 'THE', $CE, 'A', $D4,
    'NO', $D4, 'STE', $D0, $AB, $AD, $AA, $AF, $DE, 'AN', $C4, 'O', $D2, $BE, $BD, $BC,
    'SG', $CE, 'IN', $D4, 'AB', $D3, 'US', $D2, 'FR', $C5, 'SCRN', $A8, 'PD', $CC, 'PO', $D3,
    'SQ', $D2, 'RN', $C4, 'LO', $C7, 'EX', $D0, 'CO', $D3, 'SI', $CE, 'TA', $CE, 'AT', $CE,
    'PEE', $CB, 'LE', $CE, 'STR', $A4, 'VA', $CC, 'AS', $C3, 'CHR', $A4, 'LEFT', $A4,
    'RIGHT', $A4, 'MID', $A4, 0);

{ adresse du mot-cle du jeton T (P1) }
Procedure KwFind(T : Byte); Assembler;
Asm
  TAX
  LDA #<Keywords
  STA $58
  LDA #>Keywords
  STA $59
  LDY #0
@1:
  CPX #$80
  BEQ @9
@2:
  LDA ($58),Y
  INC $58
  BNE @3
  INC $59
@3:
  ASL A
  BCC @2
  DEX
  JMP @1
@9:
End;

{ ==================================================================== }
{ Saisie des lignes : texte -> jetons (dans $0200)                      }
{ ==================================================================== }

{ InBuf (bits 7 a 0) -> jetons, en place ; espaces retires sauf entre
  guillemets, apres REM et apres DATA (jusqu'a ':') ; mots-cles reconnus
  meme avec des espaces au milieu ; AT suivi de N ou de O n'est pas AT
  (ATN, A TO). $0D destination, $0E mode (0, 1 guillemets, 2 DATA,
  3 REM), $0F caractere, $10 jeton, $11 debut du mot-cle }
Procedure Crunch; Assembler;
Asm
  LDX #0
  STX $0D
  STX $0E
@Lp:
  LDA $0200,X
  AND #$7F
  CMP #$0D
  BNE @1
  LDA #0
@1:
  STA $0F
  LDY $0E
  BNE @NoSp
  CMP #$20
  BNE @NoSp
  INX
  JMP @Lp
@NoSp:
  CMP #$22
  BNE @2
  LDA $0E
  CMP #2
  BCS @2
  EOR #1
  STA $0E
@2:
  LDA $0E
  BNE @Store
  LDA $0F
  CMP #$20
  BCC @Store
  CMP #$30
  BCC @Kw
  CMP #$3C
  BCC @Store
@Kw:
  LDA #<Keywords
  STA $58
  LDA #>Keywords
  STA $59
  LDA #$80
  STA $10
  STX $11
@K1:
  LDY #0
  LDA ($58),Y
  BEQ @Store
@K2:
  LDA $0200,X
  AND #$7F
  CMP #$20
  BNE @K3
  INX
  BNE @K2
@K3:
  EOR ($58),Y
  BEQ @Kmid
  CMP #$80
  BEQ @Klast
@Kno:
  LDX $11
@Kskip:
  LDA ($58),Y
  BMI @Knext
  INY
  BNE @Kskip
@Knext:
  INY
  TYA
  CLC
  ADC $58
  STA $58
  BCC @K4
  INC $59
@K4:
  INC $10
  JMP @K1
@Kmid:
  INX
  INY
  JMP @K2
@Klast:
  LDA $10
  CMP #$C5
  BNE @Kok
  LDA $0201,X
  AND #$7F
  CMP #$4E
  BEQ @Kno
  CMP #$4F
  BEQ @Kno
@Kok:
  LDA $10
  STA $0F
  CMP #$B2
  BNE @K5
  LDA #3
  STA $0E
@K5:
  CMP #$83
  BNE @Store
  LDA #2
  STA $0E
@Store:
  LDA $0E
  CMP #2
  BNE @S1
  LDA $0F
  CMP #$3A
  BNE @S1
  LDA #0
  STA $0E
@S1:
  LDY $0D
  LDA $0F
  STA $0200,Y
  INC $0D
  INX
  CMP #0
  BNE @Lp
  STA $0201,Y
End;

{ ==================================================================== }
{ Lignes du programme                                                   }
{ ==================================================================== }

{ numero de ligne au texte courant -> LinNum (CHRGOT sur le chiffre) }
Procedure LinGet; Assembler;
Asm
  LDA #0
  STA $D0
  STA $D1
@1:
  JSR $00B7
  BCS @9
  SBC #$2F
  STA $0D
  LDA $D1
  CMP #25
  BCS @Syn
  LDA $D0
  ASL A
  ROL $D1
  STA $D0
  LDX $D1
  ASL A
  ROL $D1
  ASL A
  ROL $D1
  CLC
  ADC $D0
  STA $D0
  TXA
  ADC $D1
  STA $D1
  LDA $D0
  CLC
  ADC $0D
  STA $D0
  BCC @2
  INC $D1
@2:
  JSR $00B1
  JMP @1
@Syn:
  JMP SynErr
@9:
End;

{ cherche la ligne LinNum : P1 = la ligne ou la suivante ; Vrai si trouvee }
Function FindLin : Boolean; Assembler;
Asm
  LDA $67
  LDX $68
@1:
  STA $58
  STX $59
  LDY #1
  LDA ($58),Y
  BEQ @No
  LDY #3
  LDA ($58),Y
  CMP $D1
  BNE @2
  DEY
  LDA ($58),Y
  CMP $D0
  BEQ @Yes
@2:
  BCS @No
  LDY #0
  LDA ($58),Y
  PHA
  INY
  LDA ($58),Y
  TAX
  PLA
  JMP @1
@No:
  LDA #0
  RTS
@Yes:
  LDA #1
End;

{ recalcule les liens des lignes ; VarTab apres la fin }
Procedure Relink; Assembler;
Asm
  LDA $67
  LDX $68
@1:
  STA $58
  STX $59
  LDY #1
  LDA ($58),Y
  BEQ @End
  LDY #4
@2:
  LDA ($58),Y
  BEQ @3
  INY
  BNE @2
@3:
  INY
  TYA
  CLC
  ADC $58
  LDY #0
  STA ($58),Y
  PHA
  LDA $59
  ADC #0
  INY
  STA ($58),Y
  TAX
  PLA
  JMP @1
@End:
  CLC
  LDA $58
  ADC #2
  STA $69
  STA $AF
  LDA $59
  ADC #0
  STA $6A
  STA $B0
End;

{ deplace N1 octets de P2 vers P3 (dans le bon sens) }
Procedure MoveMem; Assembler;
Asm
  LDA $5C
  CMP $5A
  LDA $5D
  SBC $5B
  BCS @Up
  LDY #0
  LDX $5F
  BEQ @F2
@F1:
  LDA ($5A),Y
  STA ($5C),Y
  INY
  BNE @F1
  INC $5B
  INC $5D
  DEX
  BNE @F1
@F2:
  LDX $5E
  BEQ @9
@F3:
  LDA ($5A),Y
  STA ($5C),Y
  INY
  DEX
  BNE @F3
  RTS
@Up:
  CLC
  LDA $5B
  ADC $5F
  STA $5B
  CLC
  LDA $5D
  ADC $5F
  STA $5D
  LDY $5E
  BEQ @B3
@B2:
  DEY
  LDA ($5A),Y
  STA ($5C),Y
  TYA
  BNE @B2
@B3:
  LDX $5F
  BEQ @9
@B4:
  DEC $5B
  DEC $5D
@B5:
  DEY
  LDA ($5A),Y
  STA ($5C),Y
  TYA
  BNE @B5
  DEX
  BNE @B4
@9:
End;

Procedure ClearVars; Forward;

{ ligne tapee avec un numero (LinNum) : InBuf[B1..] = jetons }
Procedure StoreLine; Assembler;
Asm
  JSR FindLin
  BEQ @1
  { retire l'ancienne ligne }
  LDA $58
  STA $5C
  LDA $59
  STA $5D
  LDY #0
  LDA ($58),Y
  STA $5A
  INY
  LDA ($58),Y
  STA $5B
  SEC
  LDA $69
  SBC $5A
  STA $5E
  LDA $6A
  SBC $5B
  STA $5F
  JSR MoveMem
  JSR Relink
  JSR FindLin
@1:
  LDX $62
  LDY #0
@L:
  LDA $0200,X
  BEQ @2
  INX
  INY
  BNE @L
@2:
  TYA
  BEQ @Clr
  CLC
  ADC #5
  STA $0F
  { place : VARTAB + taille < FRETOP }
  CLC
  LDA $69
  ADC $0F
  TAX
  LDA $6A
  ADC #0
  CPX $6F
  SBC $70
  BCC @3
  LDA #77
  JMP Error
@3:
  LDA $58
  STA $5A
  CLC
  ADC $0F
  STA $5C
  LDA $59
  STA $5B
  ADC #0
  STA $5D
  SEC
  LDA $69
  SBC $58
  STA $5E
  LDA $6A
  SBC $59
  STA $5F
  JSR MoveMem
  LDY #0
  LDA #$FF
  STA ($58),Y
  INY
  STA ($58),Y
  INY
  LDA $D0
  STA ($58),Y
  INY
  LDA $D1
  STA ($58),Y
  LDX $62
  INY
@C:
  LDA $0200,X
  STA ($58),Y
  BEQ @D
  INX
  INY
  BNE @C
@D:
  JSR Relink
@Clr:
  JMP ClearVars
End;

{ ==================================================================== }
{ Virgule flottante (format d'Applesoft : 5 octets, exposant biaise de  }
{ 128, 32 bits de mantisse dont le premier, implicite, porte le signe   }
{ en memoire). FAC ($9D-$A2) et ARG ($A5-$AA) sont deplies : exposant,  }
{ 4 octets de mantisse (bit 7 du premier a 1), signe ; FACEXT ($AC)     }
{ garde 8 bits de plus pour l'arrondi. Ecrit pour cette ROM.            }
{ ==================================================================== }

{ FAC := memoire (A = adresse basse, X = haute) }
Procedure FLoad(P : Word); Assembler;
Asm
  STA $A3
  STX $A4
  LDY #4
@1:
  LDA ($A3),Y
  STA $9D,Y
  DEY
  BPL @1
  LDA $9E
  STA $A2
  ORA #$80
  STA $9E
  LDA #0
  STA $AC
End;

{ ARG := memoire ; SGNCMP = signe(FAC) xor signe(ARG) }
Procedure ALoad(P : Word); Assembler;
Asm
  STA $A3
  STX $A4
  LDY #4
@1:
  LDA ($A3),Y
  STA $A5,Y
  DEY
  BPL @1
  LDA $A6
  STA $AA
  EOR $A2
  STA $AB
  LDA $A6
  ORA #$80
  STA $A6
End;

{ arrondi de FAC (FACEXT) }
Procedure FRound; Assembler;
Asm
  LDA $9D
  BEQ @9
  ASL $AC
  BCC @9
  LDY #4
@1:
  LDA $9D,Y
  ADC #0
  STA $9D,Y
  DEY
  BNE @1
  BCC @9
  ROR $9E
  INC $9D
  BNE @9
  LDA #69
  JMP Error
@9:
  LDA #0
  STA $AC
End;

{ memoire := FAC (arrondi) }
Procedure FStore(P : Word); Assembler;
Asm
  STA $A3
  STX $A4
  JSR FRound
  LDY #4
@1:
  LDA $9D,Y
  STA ($A3),Y
  DEY
  BNE @1
  LDA $9D
  STA ($A3),Y
  LDA $A2
  ORA #$7F
  AND $9E
  LDY #1
  STA ($A3),Y
End;

{ ARG := FAC (arrondi) }
Procedure FtoA; Assembler;
Asm
  JSR FRound
  LDX #5
@1:
  LDA $9D,X
  STA $A5,X
  DEX
  BPL @1
  LDA #0
  STA $AB
End;

{ FAC := ARG }
Procedure AtoF; Assembler;
Asm
  LDX #5
@1:
  LDA $A5,X
  STA $9D,X
  DEX
  BPL @1
  LDA #0
  STA $AC
End;

{ FAC := 0 }
Procedure FZero; Assembler;
Asm
  LDA #0
  LDX #6
@1:
  STA $9D,X
  DEX
  BPL @1
  STA $AC
End;

{ normalisation de FAC (mantisse et FACEXT) }
Procedure FNorm; Assembler;
Asm
  LDX #0
@Byte:
  LDA $9E
  BNE @Bit
  { decalage d'un octet entier }
  LDA $9F
  STA $9E
  LDA $A0
  STA $9F
  LDA $A1
  STA $A0
  LDA $AC
  STA $A1
  LDA #0
  STA $AC
  INX
  CPX #5
  BCC @Byte
  JMP FZero
@Bit:
  TXA
  ASL A
  ASL A
  ASL A
  STA $A3
  LDA $9D
  SEC
  SBC $A3
  BCC @Zer
  BEQ @Zer
  STA $9D
@B2:
  LDA $9E
  BMI @9
  ASL $AC
  ROL $A1
  ROL $A0
  ROL $9F
  ROL $9E
  DEC $9D
  BNE @B2
@Zer:
  JMP FZero
@9:
End;

{ FAC := -FAC }
Procedure FNeg; Assembler;
Asm
  LDA $9D
  BEQ @1
  LDA $A2
  EOR #$80
  STA $A2
@1:
End;

{ FAC := FAC + ARG }
Procedure FAdd; Assembler;
Asm
  LDA $A5
  BNE @A1
  RTS
@A1:
  LDA $9D
  BNE @A2
  JMP AtoF
@A2:
  { FAC doit avoir le plus grand exposant : sinon echange }
  CMP $A5
  BCS @A3
  LDX #5
@Sw:
  LDY $9D,X
  LDA $A5,X
  STA $9D,X
  STY $A5,X
  DEX
  BPL @Sw
  LDA #0
  STA $AC
@A3:
  LDA #0
  STA $A4
  LDA $9D
  SEC
  SBC $A5
  CMP #33
  BCC @A4
  RTS
@A4:
  TAX
  BEQ @Al9
@Al:
  LSR $A6
  ROR $A7
  ROR $A8
  ROR $A9
  ROR $A4
  DEX
  BNE @Al
@Al9:
  LDA $A2
  EOR $AA
  BMI @Sub
  { meme signe : addition }
  CLC
  LDA $AC
  ADC $A4
  STA $AC
  LDX #3
@Ad:
  LDA $9E,X
  ADC $A6,X
  STA $9E,X
  DEX
  BPL @Ad
  BCC @Ad9
  ROR $9E
  ROR $9F
  ROR $A0
  ROR $A1
  ROR $AC
  INC $9D
  BNE @Ad9
  LDA #69
  JMP Error
@Ad9:
  RTS
@Sub:
  SEC
  LDA $AC
  SBC $A4
  STA $AC
  LDX #3
@Sb:
  LDA $9E,X
  SBC $A6,X
  STA $9E,X
  DEX
  BPL @Sb
  BCS @Sb9
  { resultat negatif : complement a deux et changement de signe }
  LDA $A2
  EOR #$80
  STA $A2
  SEC
  LDA #0
  SBC $AC
  STA $AC
  LDX #3
@Ng:
  LDA #0
  SBC $9E,X
  STA $9E,X
  DEX
  BPL @Ng
@Sb9:
  JMP FNorm
End;

{ FAC := ARG - FAC }
Procedure FSub; Assembler;
Asm
  JSR FNeg
  JMP FAdd
End;

{ FAC := FAC * ARG }
Procedure FMul; Assembler;
Asm
  JSR FRound
  LDA $9D
  BEQ @Z
  LDA $A5
  BNE @M1
@Z:
  JMP FZero
@M1:
  CLC
  ADC $9D
  ROR $A3
  SEC
  SBC #$80
  TAX
  LDA $A3
  BMI @Big
  BCC @Z
  BCS @Ok
@Big:
  BCC @Ok
  LDA #69
  JMP Error
@Ok:
  TXA
  BEQ @Z
  STX $9D
  LDA $A2
  EOR $AA
  STA $A2
  { produit : FAC[1..4] est le multiplicateur, le resultat s'accumule
    dans $99-$9C (haut -> bas) puis FACEXT }
  LDA #0
  STA $99
  STA $9A
  STA $9B
  STA $9C
  STA $AC
  LDY #32
@Lp:
  LSR $9E
  ROR $9F
  ROR $A0
  ROR $A1
  BCC @Nadd
  CLC
  LDX #3
@Ad:
  LDA $99,X
  ADC $A6,X
  STA $99,X
  DEX
  BPL @Ad
@Nadd:
  ROR $99
  ROR $9A
  ROR $9B
  ROR $9C
  ROR $AC
  DEY
  BNE @Lp
  LDX #3
@Cp:
  LDA $99,X
  STA $9E,X
  DEX
  BPL @Cp
  JMP FNorm
End;

{ FAC := ARG / FAC }
Procedure FDiv; Assembler;
Asm
  JSR FRound
  LDA $9D
  BNE @D1
  LDA #133
  JMP Error
@D1:
  LDA $A5
  BNE @D2
  JMP FZero
@D2:
  SEC
  SBC $9D
  ROR $A3
  CLC
  ADC #$81
  TAX
  LDA $A3
  BMI @Pos
  { ARG.exp < FAC.exp : ajout sans retenue = sous-depassement }
  BCS @Ok
  JMP FZero
@Pos:
  BCC @Ok
  LDA #69
  JMP Error
@Ok:
  TXA
  BNE @Ok2
  JMP FZero
@Ok2:
  STA $9D
  LDA $A2
  EOR $AA
  STA $A2
  { dividende : ARG[1..4] ; diviseur : FAC[1..4] ; quotient : 40 bits
    dans $AD/$AE/$A3/$A4/FACEXT ; essai de soustraction dans $99-$9C,
    bit sorti du dividende dans $AB }
  LDA #0
  STA $AD
  STA $AE
  STA $A3
  STA $A4
  STA $AC
  STA $AB
  LDY #40
@Lp:
  LDX #3
  SEC
@S:
  LDA $A6,X
  SBC $9E,X
  STA $99,X
  DEX
  BPL @S
  BCS @Cm
  LDA $AB
  BEQ @Bit
@Cm:
  LDX #3
@C:
  LDA $99,X
  STA $A6,X
  DEX
  BPL @C
  SEC
@Bit:
  ROL $AC
  ROL $A4
  ROL $A3
  ROL $AE
  ROL $AD
  ASL $A9
  ROL $A8
  ROL $A7
  ROL $A6
  LDA #0
  ROL A
  STA $AB
  DEY
  BNE @Lp
  LDA $AD
  STA $9E
  LDA $AE
  STA $9F
  LDA $A3
  STA $A0
  LDA $A4
  STA $A1
  JMP FNorm
End;

{ compare FAC a ARG : 0 egaux, 1 FAC > ARG, $FF FAC < ARG }
Function FCmp : Byte; Assembler;
Asm
  LDA $9D
  BNE @C1
  LDA $A5
  BEQ @Eq
  LDA $AA
  JMP @Sg2
@C1:
  LDA $A5
  BNE @C2
  LDA $A2
  JMP @Sg1
@C2:
  LDA $A2
  EOR $AA
  BPL @C3
  LDA $A2
  JMP @Sg1
@C3:
  LDX #0
@C4:
  LDA $9D,X
  CMP $A5,X
  BNE @Df
  INX
  CPX #5
  BCC @C4
@Eq:
  LDA #0
  RTS
@Df:
  { C = 1 : |FAC| > |ARG| ; resultat 1 si (C = 1) xor (FAC negatif) }
  ROR A
  EOR $A2
@Sg2:
  EOR #$80
@Sg1:
  { signe du bit 7 : 0 -> 1, 1 -> $FF }
  ASL A
  LDA #1
  BCC @R
  LDA #$FF
@R:
End;

{ FAC := entier signe de 16 bits (A = bas, X = haut) }
Procedure FFromInt(V : Integer); Assembler;
Asm
  STX $9E
  STA $9F
  LDA #0
  STA $A0
  STA $A1
  STA $AC
  STX $A2
  TXA
  BPL @1
  SEC
  LDA #0
  SBC $9F
  STA $9F
  LDA #0
  SBC $9E
  STA $9E
@1:
  LDA #$90
  STA $9D
  JMP FNorm
End;

{ FAC (partie entiere vers zero) -> entier signe de 16 bits (A/X) ;
  ILLEGAL QUANTITY hors de -32767..32767 }
Function FToInt : Integer; Assembler;
Asm
  LDA #0
  STA $A3
  STA $A4
  LDA $9D
  CMP #$81
  BCC @Done
  CMP #$90
  BCC @Ok
  LDA #53
  JMP Error
@Ok:
  LDA $9E
  STA $A4
  LDA $9F
  STA $A3
  LDA #$90
  SEC
  SBC $9D
  TAX
  BEQ @Done
@Sh:
  LSR $A4
  ROR $A3
  DEX
  BNE @Sh
@Done:
  LDA $A2
  BPL @P
  SEC
  LDA #0
  SBC $A3
  STA $A3
  LDA #0
  SBC $A4
  STA $A4
@P:
  LDA $A3
  LDX $A4
End;

{ INT : FAC := plus grand entier <= FAC }
Procedure FInt; Assembler;
Asm
  LDA $9D
  CMP #$A0
  BCS @9
  LDA #0
  STA $A3
  STA $AC
  LDA $9D
  BNE @1
@9:
  RTS
@1:
  { decale la mantisse a droite jusqu'a l'exposant 160 (bits perdus dans $A3) }
  LDA $9D
  CMP #$A0
  BCS @2
  LSR $9E
  ROR $9F
  ROR $A0
  ROR $A1
  BCC @Sk
  INC $A3
@Sk:
  INC $9D
  JMP @1
@2:
  LDA $A2
  BPL @3
  LDA $A3
  BEQ @3
  { negatif avec partie fractionnaire : magnitude + 1 }
  LDX #3
  SEC
@In:
  LDA $9E,X
  ADC #0
  STA $9E,X
  DEX
  BPL @In
@3:
  JMP FNorm
End;

{ --- entier de 32 bits sans signe en $97-$9A (octet haut en premier) --- }

{ I32 := I32 * 10 + D }
Procedure I32Mul10(D : Byte); Assembler;
Asm
  STA $A4
  { * 2, copie sur la pile }
  ASL $A9
  ROL $A8
  ROL $A7
  ROL $A6
  LDX #0
@1:
  LDA $A6,X
  PHA
  INX
  CPX #4
  BCC @1
  { * 8 }
  ASL $A9
  ROL $A8
  ROL $A7
  ROL $A6
  ASL $A9
  ROL $A8
  ROL $A7
  ROL $A6
  CLC
  LDX #3
@2:
  PLA
  ADC $A6,X
  STA $A6,X
  DEX
  BPL @2
  LDA $A9
  ADC $A4
  STA $A9
  BCC @9
  INC $A8
  BNE @9
  INC $A7
  BNE @9
  INC $A6
@9:
End;

{ I32 := I32 div 10 ; rend le reste }
Function I32Div10 : Byte; Assembler;
Asm
  LDA #0
  LDX #0
@B:
  TAY
  BNE @Go
  LDY $A6,X
  BEQ @Nx
@Go:
  LDY #8
@1:
  ASL $A6,X
  ROL A
  CMP #10
  BCC @2
  SBC #10
  INC $A6,X
@2:
  DEY
  BNE @1
@Nx:
  INX
  CPX #4
  BCC @B
End;

{ FAC := I32 }
Procedure I32ToFac; Assembler;
Asm
  LDX #3
@1:
  LDA $A6,X
  STA $9E,X
  DEX
  BPL @1
  LDA #$A0
  STA $9D
  LDA #0
  STA $A2
  STA $AC
  JMP FNorm
End;

{ I32 := partie entiere de |FAC| (FAC < 2^32) }
Procedure FacToI32; Assembler;
Asm
  LDA #0
  STA $A6
  STA $A7
  STA $A8
  STA $A9
  LDA $9D
  CMP #$81
  BCC @9
@1:
  LDA $9D
  CMP #$A0
  BCS @2
  LSR $9E
  ROR $9F
  ROR $A0
  ROR $A1
  INC $9D
  JMP @1
@2:
  LDX #3
@3:
  LDA $9E,X
  STA $A6,X
  DEX
  BPL @3
@9:
End;

Const
  FTen : Array Of Byte = ($84, $20, 0, 0, 0);
  FHalf : Array Of Byte = ($80, 0, 0, 0, 0);
  FOne : Array Of Byte = ($81, 0, 0, 0, 0);
  F1E9 : Array Of Byte = ($9E, $6E, $6B, $28, 0);
  F1E8 : Array Of Byte = ($9B, $3E, $BC, $20, 0);

Procedure FMul10; Assembler;
Asm
  LDA #<FTen
  LDX #>FTen
  JSR ALoad
  JMP FMul
End;

Procedure FDiv10; Assembler;
Asm
  JSR FtoA
  LDA #<FTen
  LDX #>FTen
  JSR FLoad
  JMP FDiv
End;

{ FAC := FAC + 0,5 (ou + 1) }
Procedure FAddC(P : Word); Assembler;
Asm
  JSR ALoad
  JMP FAdd
End;

{ FAC compare a une constante }
Function FCmpC(P : Word) : Byte; Assembler;
Asm
  JSR ALoad
  JMP FCmp
End;


{ FIN : nombre du texte (TXTPTR, CHRGOT dessus) -> FAC }
Procedure FIn; Assembler;
Asm
  LDA #0
  STA $0D
  STA $0E
  STA $0F
  STA $10
  STA $A6
  STA $A7
  STA $A8
  STA $A9
  JSR $00B7
  CMP #$C9
  BEQ @Ng
  CMP #$2D
  BNE @P1
@Ng:
  DEC $0D
  BNE @Nx
@P1:
  CMP #$C8
  BEQ @Nx
  CMP #$2B
  BNE @Lp1
@Nx:
  JSR $00B1
@Lp1:
  JSR $00B7
@Lp:
  BCS @NotD
  SBC #$2F
  LDX $0F
  CPX #9
  BCS @Many
  PHA
  JSR I32Mul10
  PLA
  LDX $0F
  BNE @Sig
  CMP #0
  BEQ @NoSig
@Sig:
  INC $0F
@NoSig:
  LDA $0E
  BEQ @Nx2
  DEC $10
  JMP @Nx2
@Many:
  LDA $0E
  BNE @Nx2
  INC $10
@Nx2:
  JSR $00B1
  JMP @Lp
@NotD:
  CMP #$2E
  BNE @E
  LDA $0E
  BNE @Done
  INC $0E
  JMP @Nx2
@E:
  CMP #$45
  BNE @Done
  LDA #0
  STA $11
  STA $12
  JSR $00B1
  CMP #$C9
  BEQ @EM
  CMP #$2D
  BNE @EP
@EM:
  DEC $11
  JMP @EN
@EP:
  CMP #$C8
  BEQ @EN
  CMP #$2B
  BNE @ED
@EN:
  JSR $00B1
@ED:
  JSR $00B7
  BCS @EX
  SBC #$2F
  TAX
  LDA $12
  CMP #7
  BCS @EN
  ASL A
  ASL A
  ADC $12
  ASL A
  STA $12
  TXA
  CLC
  ADC $12
  STA $12
  JMP @EN
@EX:
  LDA $12
  BIT $11
  BPL @EA
  EOR #$FF
  CLC
  ADC #1
@EA:
  CLC
  ADC $10
  STA $10
@Done:
  JSR I32ToFac
  LDA $9D
  BEQ @Sg
@Sc:
  LDA $10
  BEQ @Sg
  BMI @Dv
  JSR FMul10
  DEC $10
  JMP @Sc
@Dv:
  JSR FDiv10
  INC $10
  JMP @Sc
@Sg:
  LDA $0D
  BPL @9
  JSR FNeg
@9:
End;

{ FOUT : FAC -> texte dans CBuf (termine par 0), format d'Applesoft
  (9 chiffres, sans 0 avant le point, notation E hors de 0,01..1E9) }
Procedure FOut; Assembler;
Asm
  LDA #0
  STA $65
  LDA $9D
  BNE @1
  LDA #$30
  JSR @Put
  JMP @End
@1:
  LDA $A2
  BPL @2
  LDA #$2D
  JSR @Put
  LDA #0
  STA $A2
@2:
  { entier de moins de 2^29 : chiffres directs (rapide) }
  LDA #9
  STA $0F
  LDA $9D
  CMP #$9E
  BCS @3
  JSR FtoA
  JSR FInt
  JSR FCmp
  BNE @NI
  JSR FacToI32
  JMP @Dg
@NI:
  JSR AtoF
@3:
  LDA #<F1E9
  LDX #>F1E9
  JSR FCmpC
  CMP #$FF
  BEQ @4
  JSR FDiv10
  INC $0F
  JMP @3
  { moins de 1E8 : un seul produit par 1E9 (puis divisions par 10 au
    besoin) plutot que neuf produits par 10 dont les arrondis
    s'additionnent (1/3 donnait .333333334) }
@4:
  LDA #<F1E8
  LDX #>F1E8
  JSR FCmpC
  CMP #$FF
  BNE @5
  LDA #<F1E9
  LDX #>F1E9
  JSR ALoad
  JSR FMul
  LDA $0F
  SEC
  SBC #9
  STA $0F
  JMP @3
@5:
  LDA #<FHalf
  LDX #>FHalf
  JSR FAddC
  JSR FacToI32
@Dg:
  LDX #9
@7:
  TXA
  PHA
  JSR I32Div10
  TAY
  PLA
  TAX
  TYA
  STA $0120,X
  DEX
  BPL @7
@Z:
  DEC $0F
  LDA $0120
  BNE @Z9
  LDX #0
@S0:
  LDA $0121,X
  STA $0120,X
  INX
  CPX #9
  BCC @S0
  LDA #0
  STA $0129
  BEQ @Z
@Z9:
  INC $0F
@6:
  LDX #9
@8:
  LDA $011F,X
  BNE @9
  DEX
  BNE @8
@9:
  STX $10
  LDA $0F
  BMI @Neg
  CMP #9
  BCS @Sci
  LDX #0
@F1:
  JSR @Dig
  INX
  CPX $0F
  BEQ @F1
  BCC @F1
  CPX $10
  BCS @End
  LDA #$2E
  JSR @Put
@F2:
  JSR @Dig
  INX
  CPX $10
  BCC @F2
  JMP @End
@Neg:
  CMP #$FE
  BCC @Sci
  PHA
  LDA #$2E
  JSR @Put
  PLA
  CMP #$FE
  BNE @N1
  LDA #$30
  JSR @Put
@N1:
  LDX #0
@N2:
  JSR @Dig
  INX
  CPX $10
  BCC @N2
  JMP @End
@Sci:
  LDX #0
  JSR @Dig
  INX
  CPX $10
  BCS @S2
  LDA #$2E
  JSR @Put
@S1:
  JSR @Dig
  INX
  CPX $10
  BCC @S1
@S2:
  LDA #$45
  JSR @Put
  LDA $0F
  LDX #$2B
  CMP #$80
  BCC @S3
  EOR #$FF
  ADC #0
  LDX #$2D
@S3:
  PHA
  TXA
  JSR @Put
  PLA
  LDX #$2F
  SEC
@S4:
  INX
  SBC #10
  BCS @S4
  ADC #$3A
  PHA
  TXA
  JSR @Put
  PLA
  JSR @Put
@End:
  LDA #0
  JMP @Put
@Dig:
  LDA #$30
  CPX $10
  BCS @Put
  LDA $0120,X
  ORA #$30
@Put:
  LDY $65
  STA $0110,Y
  INC $65
End;

{ ==================================================================== }
{ Memoire du BASIC : variables, tableaux, chaines                       }
{ ==================================================================== }
{ Variables simples entre VARTAB et ARYTAB (7 octets : nom de 2 octets,
  valeur de 5), tableaux entre ARYTAB et STREND, chaines de FRETOP a
  MEMSIZ. Une chaine est decrite par 3 octets (longueur, adresse) ; dans
  FAC, une chaine est l'adresse de son descripteur (FAC+3/4), comme dans
  Applesoft. Les chaines nouvelles (concatenation, fonctions) ont un
  descripteur temporaire (4 au plus, liberes a chaque instruction). }

Procedure ClearVars; Assembler;
Asm
  LDA $69
  STA $6B
  STA $6D
  LDA $6A
  STA $6C
  STA $6E
  LDA $73
  STA $6F
  LDA $74
  STA $70
  LDA #0
  STA $0146
  JMP DoRestore
End;



{ insere N1 octets nuls en P3 (decale jusqu'a STREND) }
Procedure OpenGap; Assembler;
Asm
  CLC
  LDA $6D
  ADC $5E
  TAX
  LDA $6E
  ADC $5F
  BCS @Om
  CPX $6F
  SBC $70
  BCC @1
@Om:
  LDA #77
  JMP Error
@1:
  LDX #1
@2:
  LDA $5E,X
  STA $60,X
  LDA $5C,X
  STA $5A,X
  STA $0D,X
  DEX
  BPL @2
  SEC
  LDA $6D
  SBC $5C
  STA $5E
  LDA $6E
  SBC $5D
  STA $5F
  CLC
  LDA $5C
  ADC $60
  STA $5C
  LDA $5D
  ADC $61
  STA $5D
  JSR MoveMem
  LDX #1
@3:
  LDA $0D,X
  STA $5C,X
  DEX
  BPL @3
  CLC
  LDA $6D
  ADC $60
  STA $6D
  LDA $6E
  ADC $61
  STA $6E
  LDA #0
  TAY
  LDX $61
  BEQ @Z2
@Z1:
  STA ($0D),Y
  INY
  BNE @Z1
  INC $0E
  DEX
  BNE @Z1
@Z2:
  LDX $60
  BEQ @9
@Z3:
  STA ($0D),Y
  INY
  DEX
  BNE @Z3
@9:
End;

Procedure FrmEval; Forward;
Procedure FrmNum; Forward;
Function GetInt : Integer; Forward;

{ $0D/$0E := $0D/$0E * $0F/$10 (debordement : OUT OF MEMORY) }
Procedure Mul16; Assembler;
Asm
  LDA #0
  STA $11
  STA $12
  LDX #16
@1:
  LSR $10
  ROR $0F
  BCC @2
  CLC
  LDA $11
  ADC $0D
  STA $11
  LDA $12
  ADC $0E
  STA $12
  BCS @Ov
@2:
  ASL $0D
  ROL $0E
  BCC @3
  LDA $0F
  ORA $10
  BNE @Ov
@3:
  DEX
  BNE @1
  LDA $11
  STA $0D
  LDA $12
  STA $0E
  RTS
@Ov:
  LDA #77
  JMP Error
End;

Const ZeroV : Array Of Byte = (0, 0, 0, 0, 0);

{ PTRGET : nom de variable au texte -> VARNAM, VALTYP/INTFLG, VARPNT
  (adresse de la valeur). SUBFLG : $40 nom de fonction (FN), $80 pas de
  tableau, $20 pas de creation (variable inconnue dans une expression :
  valeur nulle, comme Applesoft, pour ne pas deplacer les tableaux).
  Tableaux au format d'Applesoft : nom, taille, nombre de dimensions,
  dimensions (la derniere d'abord, poids fort d'abord), elements (le
  premier indice varie le plus vite). Les indices passent par la pile
  (PTRGET est rappelee par FRMEVAL pour A(B(1))). }
Procedure PtrGet; Assembler;
Asm
  JSR $00B7
  JSR @Let
  BCS @L1
  JMP SynErr
@L1:
  STA $81
  LDA #0
  STA $82
  STA $50
  STA $51
@L2:
  JSR $00B1
  BCC @L3
  JSR @Let
  BCC @L4
@L3:
  LDX $82
  BNE @L2
  STA $82
  JMP @L2
@L4:
  CMP #$24
  BNE @L5
  DEC $50
  BNE @L6
@L5:
  CMP #$25
  BNE @L7
  LDA #$80
  STA $51
  ORA $81
  STA $81
@L6:
  LDA #$80
  ORA $82
  STA $82
  JSR $00B1
@L7:
  LDA $57
  AND #$40
  ASL A
  ORA $81
  STA $81
  LDA $57
  AND #$C0
  BNE @Smp
  JSR $00B7
  CMP #$28
  BNE @Smp
  JMP @Arr
@Let:
  CMP #$41
  BCC @LtN
  CMP #$5B
  BCS @LtF
  SEC
  RTS
@LtF:
  CLC
@LtN:
  RTS
@Smp:
  LDA $69
  LDX $6A
@S1:
  STA $83
  STX $84
  CPX $6C
  BNE @S2
  CMP $6B
  BEQ @SNew
@S2:
  LDY #0
  LDA ($83),Y
  CMP $81
  BNE @S3
  INY
  LDA ($83),Y
  CMP $82
  BEQ @SFnd
@S3:
  CLC
  LDA $83
  ADC #7
  LDX $84
  BCC @S1
  INX
  BNE @S1
@SNew:
  LDA $57
  AND #$20
  BEQ @SN0
  LDA #<ZeroV
  STA $83
  LDA #>ZeroV
  STA $84
  RTS
@SN0:
  LDA #7
  STA $5E
  LDA #0
  STA $5F
  LDA $6B
  STA $5C
  LDA $6C
  STA $5D
  JSR OpenGap
  LDY #0
  LDA $81
  STA ($5C),Y
  INY
  LDA $82
  STA ($5C),Y
  CLC
  LDA $6B
  ADC #7
  STA $6B
  BCC @SN1
  INC $6C
@SN1:
  LDA $5C
  STA $83
  LDA $5D
  STA $84
@SFnd:
  CLC
  LDA $83
  ADC #2
  STA $83
  BCC @SF1
  INC $84
@SF1:
  RTS
@Arr:
  LDA $50
  PHA
  LDA $51
  PHA
  LDA $81
  PHA
  LDA $82
  PHA
  LDA $56
  PHA
  LDA #0
  STA $56
  PHA
@A1:
  JSR $00B1
  JSR FrmNum
  JSR FToInt
  CPX #$80
  BCC @A2
  JMP QtyErr
@A2:
  STA $0D
  PLA
  TAY
  INY
  TXA
  PHA
  LDA $0D
  PHA
  TYA
  PHA
  JSR $00B7
  CMP #$2C
  BEQ @A1
  CMP #$29
  BEQ @A3
  JMP SynErr
@A3:
  JSR $00B1
  PLA
  STA $014F
  CMP #5
  BCC @A3b
  JMP @Bad
@A3b:
  ASL A
  TAX
@A4:
  PLA
  STA $0145,X
  PLA
  STA $0146,X
  DEX
  DEX
  BNE @A4
  PLA
  STA $56
  PLA
  STA $82
  PLA
  STA $81
  PLA
  STA $51
  PLA
  STA $50
  LDA #3
  LDX $50
  BNE @A5
  LDA #2
  LDX $51
  BNE @A5
  LDA #5
@A5:
  STA $89
  LDA $6B
  LDX $6C
@A6:
  STA $58
  STX $59
  CPX $6E
  BNE @A7
  CMP $6D
  BEQ @ANew
@A7:
  LDY #0
  LDA ($58),Y
  CMP $81
  BNE @A8
  INY
  LDA ($58),Y
  CMP $82
  BEQ @AFnd
@A8:
  LDY #2
  LDA ($58),Y
  CLC
  ADC $58
  PHA
  INY
  LDA ($58),Y
  ADC $59
  TAX
  PLA
  JMP @A6
@AFnd:
  LDA $56
  BEQ @A9
  LDA #120
  JMP Error
@A9:
  LDY #4
  LDA ($58),Y
  CMP $014F
  BEQ @Elem
@Bad:
  LDA #107
  JMP Error
@ANew:
  LDA $89
  STA $0D
  LDA #0
  STA $0E
  TAX
@N1:
  JSR @Dim
  TXA
  PHA
  JSR Mul16
  PLA
  TAX
  INX
  CPX $014F
  BCC @N1
  LDA $014F
  ASL A
  ADC #5
  ADC $0D
  STA $5E
  LDA $0E
  ADC #0
  STA $5F
  LDA $6D
  STA $5C
  LDA $6E
  STA $5D
  JSR OpenGap
  LDA $5C
  STA $58
  LDA $5D
  STA $59
  LDY #0
  LDA $81
  STA ($58),Y
  INY
  LDA $82
  STA ($58),Y
  INY
  LDA $60
  STA ($58),Y
  INY
  LDA $61
  STA ($58),Y
  INY
  LDA $014F
  STA ($58),Y
  TAX
@N2:
  DEX
  TYA
  PHA
  JSR @Dim
  PLA
  TAY
  INY
  LDA $10
  STA ($58),Y
  INY
  LDA $0F
  STA ($58),Y
  TXA
  BNE @N2
  LDA $56
  BEQ @Elem
  RTS
@Dim:
  LDA #11
  STA $0F
  LDA #0
  STA $10
  LDA $56
  BEQ @D9
  TXA
  ASL A
  TAY
  CLC
  LDA $0147,Y
  ADC #1
  STA $0F
  LDA $0148,Y
  ADC #0
  STA $10
@D9:
  RTS
@Elem:
  LDA #0
  STA $0D
  STA $0E
  LDY #5
  LDX $014F
@E1:
  DEX
  LDA ($58),Y
  STA $10
  INY
  LDA ($58),Y
  STA $0F
  INY
  TYA
  PHA
  TXA
  ASL A
  TAY
  LDA $0147,Y
  CMP $0F
  LDA $0148,Y
  SBC $10
  BCC @E2
  JMP @Bad
@E2:
  TXA
  PHA
  JSR Mul16
  PLA
  TAX
  ASL A
  TAY
  CLC
  LDA $0D
  ADC $0147,Y
  STA $0D
  LDA $0E
  ADC $0148,Y
  STA $0E
  PLA
  TAY
  TXA
  BNE @E1
  LDA $89
  STA $0F
  LDA #0
  STA $10
  TYA
  PHA
  JSR Mul16
  PLA
  CLC
  ADC $58
  STA $83
  LDA $59
  ADC #0
  STA $84
  CLC
  LDA $83
  ADC $0D
  STA $83
  LDA $84
  ADC $0E
  STA $84
End;

{ --- chaines --- }

{ nouveau descripteur temporaire (longueur DescLen, adresse DescPtr) ;
  FAC+3/4 = son adresse }
Procedure PutTemp; Assembler;
Asm
  LDX $0146
  CPX #12
  BCC @1
  LDA #191
  JMP Error
@1:
  LDA $66
  STA $013A,X
  LDA $D2
  STA $013B,X
  LDA $D3
  STA $013C,X
  TXA
  CLC
  ADC #$3A
  STA $A0
  LDA #1
  STA $A1
  INX
  INX
  INX
  STX $0146
  LDA #$FF
  STA $50
End;

{ descripteur de FAC -> DescLen/DescPtr }
Procedure GetDesc; Assembler;
Asm
  LDY #0
  LDA ($A0),Y
  STA $66
  INY
  LDA ($A0),Y
  STA $D2
  INY
  LDA ($A0),Y
  STA $D3
End;

{ copie DescLen octets de P2 vers DescPtr }
Procedure MoveStr; Assembler;
Asm
  LDA $D2
  STA $5C
  LDA $D3
  STA $5D
  LDA $66
  STA $5E
  LDA #0
  STA $5F
  JMP MoveMem
End;

{ ramasse-miettes : les chaines vivantes (variables, tableaux,
  temporaires) sont tassees vers MEMSIZ }
{ ramasse-miettes : les chaines vivantes (variables, tableaux,
  temporaires) sont tassees vers MEMSIZ, la plus haute d'abord (comme
  Applesoft). GcTry : le descripteur ($0D) designe-t-il la chaine la plus
  haute sous GcLim ? (meilleur : descripteur en N2, adresse en DescPtr) }
Procedure GcTry; Assembler;
Asm
  LDY #0
  LDA ($0D),Y
  BEQ @9
  INY
  LDA ($0D),Y
  STA $0F
  INY
  LDA ($0D),Y
  STA $10
  LDA $0F
  CMP $87
  LDA $10
  SBC $88
  BCS @9
  LDA $0F
  CMP $6F
  LDA $10
  SBC $70
  BCC @9
  LDA $0F
  CMP $D2
  LDA $10
  SBC $D3
  BCC @9
  LDA $0F
  STA $D2
  LDA $10
  STA $D3
  LDA $0D
  STA $60
  LDA $0E
  STA $61
@9:
End;

Procedure GarbageCollect; Assembler;
Asm
  LDA $73
  STA $D0
  STA $87
  LDA $74
  STA $D1
  STA $88
@Rd:
  LDA #0
  STA $60
  STA $61
  STA $D2
  STA $D3
  LDA $69
  STA $0D
  LDA $6A
  STA $0E
@V1:
  LDA $0D
  CMP $6B
  LDA $0E
  SBC $6C
  BCS @A1
  LDY #0
  LDA ($0D),Y
  BMI @V3
  INY
  LDA ($0D),Y
  BPL @V3
  CLC
  LDA $0D
  ADC #2
  STA $0D
  BCC @V2
  INC $0E
@V2:
  JSR GcTry
  LDA #5
  BNE @V4
@V3:
  LDA #7
@V4:
  CLC
  ADC $0D
  STA $0D
  BCC @V1
  INC $0E
  JMP @V1
@A1:
  LDA $0D
  CMP $6D
  LDA $0E
  SBC $6E
  BCS @Tm
  LDY #2
  LDA ($0D),Y
  CLC
  ADC $0D
  STA $11
  INY
  LDA ($0D),Y
  ADC $0E
  STA $12
  LDY #0
  LDA ($0D),Y
  BMI @A3
  INY
  LDA ($0D),Y
  BPL @A3
  LDY #4
  LDA ($0D),Y
  ASL A
  ADC #5
  CLC
  ADC $0D
  STA $0D
  BCC @A2
  INC $0E
@A2:
  LDA $0D
  CMP $11
  LDA $0E
  SBC $12
  BCS @A3
  JSR GcTry
  CLC
  LDA $0D
  ADC #3
  STA $0D
  BCC @A2
  INC $0E
  JMP @A2
@A3:
  LDA $11
  STA $0D
  LDA $12
  STA $0E
  JMP @A1
@Tm:
  LDA #$3A
  STA $0D
  LDA #$01
  STA $0E
@T1:
  LDA $0D
  SEC
  SBC #$3A
  CMP $0146
  BCS @Mv
  JSR GcTry
  CLC
  LDA $0D
  ADC #3
  STA $0D
  JMP @T1
@Mv:
  LDA $60
  ORA $61
  BEQ @Done
  LDA $D2
  STA $87
  STA $5A
  LDA $D3
  STA $88
  STA $5B
  LDY #0
  LDA ($60),Y
  STA $5E
  STY $5F
  SEC
  LDA $D0
  SBC $5E
  STA $D0
  STA $5C
  LDA $D1
  SBC #0
  STA $D1
  STA $5D
  JSR MoveMem
  LDY #1
  LDA $D0
  STA ($60),Y
  INY
  LDA $D1
  STA ($60),Y
  JMP @Rd
@Done:
  LDA $D0
  STA $6F
  LDA $D1
  STA $70
End;

{ reserve N octets de chaine : DescPtr = adresse }
Procedure GetSpa(N : Byte); Assembler;
Asm
  STA $66
  JSR @Chk
  BCS @Ok
  JSR GarbageCollect
  JSR @Chk
  BCS @Ok
  LDA #77
  JMP Error
@Ok:
  LDA $D2
  STA $6F
  LDA $D3
  STA $70
  RTS
@Chk:
  SEC
  LDA $6F
  SBC $66
  STA $D2
  LDA $70
  SBC #0
  STA $D3
  BCC @C9
  LDA $D2
  CMP $6D
  LDA $D3
  SBC $6E
@C9:
End;

{ ==================================================================== }
{ Expressions                                                           }
{ ==================================================================== }

Procedure EvalPrec; Forward;
Procedure FuncCall; Forward;
Procedure FnCall; Forward;
Procedure OpBool0; Forward;

{ valeur de la variable VARPNT -> FAC }
Procedure LoadVar; Assembler;
Asm
  LDA $50
  BEQ @1
  LDA $83
  STA $A0
  LDA $84
  STA $A1
  RTS
@1:
  LDA $51
  BEQ @2
  LDY #1
  LDA ($83),Y
  PHA
  DEY
  LDA ($83),Y
  TAX
  PLA
  JMP FFromInt
@2:
  LDA $83
  LDX $84
  JMP FLoad
End;

Procedure ChkNum; Assembler;
Asm
  LDA $50
  BEQ @1
  JMP TypErr
@1:
End;

Procedure ChkStr; Assembler;
Asm
  LDA $50
  BNE @1
  JMP TypErr
@1:
End;

Procedure EvalFactor; Assembler;
Asm
  LDA #0
  STA $50
  JSR $00B7
  BCC @Num
  CMP #$2E
  BEQ @Num
  CMP #$22
  BEQ @Str
  CMP #$C9
  BEQ @Neg
  CMP #$C8
  BEQ @Plus
  CMP #$C6
  BEQ @Not
  CMP #$28
  BEQ @Par
  CMP #$C2
  BEQ @Fn
  CMP #$D2
  BCS @Func
  CMP #$41
  BCC @Syn
  CMP #$5B
  BCS @Syn
  LDA #$20
  STA $57
  JSR PtrGet
  JMP LoadVar
@Num:
  JMP FIn
@Fn:
  JMP FnCall
@Func:
  CMP #$EB
  BCS @Syn
  JMP FuncCall
@Syn:
  JMP SynErr
@Plus:
  JSR $00B1
  JMP EvalFactor
@Par:
  JSR $00B1
  JSR FrmEval
  LDA #$29
  JMP ChkCh
@Neg:
  LDA #$7D
  JSR @Sub
  JMP FNeg
@Not:
  LDA #$5A
  JSR @Sub
  LDA $9D
  JMP OpBool0
@Sub:
  TAY
  LDA $53
  PHA
  STY $53
  JSR $00B1
  JSR EvalPrec
  PLA
  STA $53
  JMP ChkNum
@Str:
  CLC
  LDA $B8
  ADC #1
  STA $D2
  LDA $B9
  ADC #0
  STA $D3
  LDY #0
@S1:
  LDA ($D2),Y
  BEQ @S2
  CMP #$22
  BEQ @S2
  INY
  BNE @S1
@S2:
  STY $66
  TYA
  CLC
  ADC $D2
  STA $B8
  LDA $D3
  ADC #0
  STA $B9
  LDA ($D2),Y
  BEQ @S3
  JSR $00B1
@S3:
  JMP PutTemp
End;

Procedure FPow; Forward;
Function StrCmp : Byte; Forward;
Procedure Concat; Forward;

{ priorites des operateurs $C8..$CE : + - * / ^ AND OR }
Const
  OpPrec : Array Of Byte = ($79, $79, $7B, $7B, $7F, $50, $46);
  RelBit : Array Of Byte = (1, 2, 4);

{ A <> 0 (drapeau Z) -> FAC = 1, sinon 0 }
Procedure OpBool; Assembler;
Asm
  BEQ @0
  LDA #<FOne
  LDX #>FOne
  JMP FLoad
@0:
  JMP FZero
End;

{ NOT : A = 0 -> 1 }
Procedure OpBool0; Assembler;
Asm
  BEQ @1
  JMP FZero
@1:
  LDA #<FOne
  LDX #>FOne
  JMP FLoad
End;

Procedure OpAnd; Assembler;
Asm
  LDA $9D
  BEQ @1
  LDA $A5
@1:
  JMP OpBool
End;

Procedure OpOr; Assembler;
Asm
  LDA $9D
  ORA $A5
  JMP OpBool
End;

Const OpTab : Array Of Word = (@FAdd, @FSub, @FMul, @FDiv, @FPow, @OpAnd, @OpOr);

{ evaluation par priorites (recursive, sans variables locales : la
  valeur de gauche, son type, l'operateur et la priorite passent par la
  pile du 6502) ; comparaisons : masque 1 >, 2 =, 4 < }
Procedure EvalPrec; Assembler;
Asm
  TSX
  CPX #$70
  BCS @Ok
  LDA #191
  JMP Error
@Ok:
  JSR EvalFactor
@Lp:
  JSR $00B7
  CMP #$CF
  BCC @Ar
  CMP #$D2
  BCS @Ret
  LDA #$64
  BNE @Pr
@Ar:
  CMP #$C8
  BCC @Ret
  SBC #$C8
  TAX
  LDA OpPrec,X
@Pr:
  CMP $53
  BEQ @Ret
  BCC @Ret
  STA $87
  CMP #$64
  BNE @NotRel
  LDA #0
  STA $54
@R1:
  JSR $00B7
  SEC
  SBC #$CF
  CMP #3
  BCS @R2
  TAX
  LDA RelBit,X
  ORA $54
  STA $54
  JSR $00B1
  JMP @R1
@R2:
  LDA $54
  STA $52
  JMP @Push
@NotRel:
  JSR $00B7
  STA $52
  JSR $00B1
@Push:
  LDX #5
@P1:
  LDA $9D,X
  PHA
  DEX
  BPL @P1
  LDA $50
  PHA
  LDA $52
  PHA
  LDA $53
  PHA
  LDA $87
  CMP #$7F
  BNE @P2
  LDA #$7E
@P2:
  STA $53
  JSR EvalPrec
  PLA
  STA $53
  PLA
  STA $52
  PLA
  STA $54
  LDX #0
@P3:
  PLA
  STA $A5,X
  INX
  CPX #6
  BCC @P3
  LDA $AA
  EOR $A2
  STA $AB
  LDA #0
  STA $AC
  LDA $52
  CMP #8
  BCS @Arith
  LDA $54
  CMP $50
  BEQ @C1
  JMP TypErr
@C1:
  LDA $54
  BEQ @C2
  JSR StrCmp
  JMP @C3
@C2:
  JSR FCmp
@C3:
  TAX
  BEQ @C4
  BMI @C5
  LDA #4
  BNE @C6
@C4:
  LDA #2
  BNE @C6
@C5:
  LDA #1
@C6:
  AND $52
  JSR OpBool
  LDA #0
  STA $50
  JMP @Lp
@Arith:
  CMP #$C8
  BNE @A1
  LDA $54
  BEQ @A1
  JSR ChkStr
  JSR Concat
  JMP @Lp
@A1:
  LDA $54
  ORA $50
  BEQ @A2
  JMP TypErr
@A2:
  LDA $52
  SEC
  SBC #$C8
  ASL A
  TAX
  LDA OpTab,X
  STA $EC
  LDA OpTab+1,X
  STA $ED
  JSR @Call
  JMP @Lp
@Call:
  JMP ($00EC)
@Ret:
End;

Procedure FrmEval; Assembler;
Asm
  LDA $53
  PHA
  LDA #0
  STA $53
  JSR EvalPrec
  PLA
  STA $53
End;

Procedure FrmNum; Assembler;
Asm
  JSR FrmEval
  JMP ChkNum
End;

Procedure FrmStr; Assembler;
Asm
  JSR FrmEval
  JSR ChkStr
  JMP GetDesc
End;

{ FAC -> entier signe (ILLEGAL QUANTITY si hors limites) }
Function GetInt : Integer; Assembler;
Asm
  JSR ChkNum
  JMP FToInt
End;

{ expression -> octet 0..255 }
Function GetByte : Byte; Assembler;
Asm
  JSR FrmNum
  JSR FToInt
  CPX #0
  BEQ @1
  JMP QtyErr
@1:
End;

Const F65536 : Array Of Byte = ($91, 0, 0, 0, 0);

{ expression -> adresse 0..65535 (les negatifs -65535..-1 : + 65536) }
Function FacAdr : Word; Assembler;
Asm
  JSR ChkNum
  LDA $A2
  BPL @1
  LDA #<F65536
  LDX #>F65536
  JSR FAddC
@1:
  LDA $9D
  CMP #$91
  BCC @2
  JMP QtyErr
@2:
  JSR FacToI32
  LDA $A9
  LDX $A8
End;

Function GetAdr : Word; Assembler;
Asm
  JSR FrmNum
  JMP FacAdr
End;

{ comparaison de chaines : ARG (gauche) et FAC (droite) -> comme FCmp }
Function StrCmp : Byte; Assembler;
Asm
  LDY #0
  LDA ($A8),Y
  STA $0F
  LDA ($A0),Y
  STA $10
  INY
  LDA ($A8),Y
  STA $0D
  LDA ($A0),Y
  STA $11
  INY
  LDA ($A8),Y
  STA $0E
  LDA ($A0),Y
  STA $12
  LDY #0
@1:
  CPY $0F
  BEQ @E1
  CPY $10
  BEQ @Gt
  LDA ($0D),Y
  CMP ($11),Y
  BCC @Lt
  BNE @Gt
  INY
  BNE @1
@E1:
  LDA #0
  CPY $10
  BEQ @Fin
@Lt:
  LDA #1
  BNE @Fin
@Gt:
  LDA #$FF
@Fin:
  PHA
  JSR FreeFac
  LDA $A8
  LDX $A9
  JSR FreeTmp
  PLA
End;

{ libere le descripteur temporaire D s'il est le dernier }
Procedure FreeTmp(D : Word); Assembler;
Asm
  CPX #1
  BNE @9
  SEC
  SBC #$37
  CMP $0146
  BNE @9
  SBC #3
  STA $0146
@9:
End;

{ libere le temporaire de FAC ; DescFree : descripteur puis liberation }
Procedure FreeFac; Assembler;
Asm
  LDA $A0
  LDX $A1
  JMP FreeTmp
End;

Procedure DescFree; Assembler;
Asm
  JSR GetDesc
  JMP FreeFac
End;

{ FAC := mot de 16 bits sans signe }
Procedure FFromWord(W : Word); Assembler;
Asm
  STA $A9
  STX $A8
  LDA #0
  STA $A6
  STA $A7
  JMP I32ToFac
End;

{ FAC (nombre) -> octet }
Function FacByte : Byte; Assembler;
Asm
  JSR ChkNum
  JSR FToInt
  CPX #0
  BEQ @1
  JMP QtyErr
@1:
End;

{ ==================================================================== }
{ Fonctions mathematiques (coefficients calcules pour cette ROM)        }
{ ==================================================================== }

Const
  CLog : Array Of Byte = (
    $7D, $3A, $2E, $8B, $A3,
    $7D, $63, $8E, $38, $E4,
    $7E, $12, $49, $24, $92,
    $7E, $4C, $CC, $CC, $CD,
    $7F, $2A, $AA, $AA, $AB,
    $81, $00, $00, $00, $00);
  CExp : Array Of Byte = (
    $6B, $13, $F2, $7D, $BC,
    $6E, $38, $EF, $1D, $2B,
    $71, $50, $0D, $00, $D0,
    $74, $50, $0D, $00, $D0,
    $77, $36, $0B, $60, $B6,
    $7A, $08, $88, $88, $89,
    $7C, $2A, $AA, $AA, $AB,
    $7E, $2A, $AA, $AA, $AB,
    $80, $00, $00, $00, $00,
    $81, $00, $00, $00, $00,
    $81, $00, $00, $00, $00);
  CSin : Array Of Byte = (
    $58, $D7, $3F, $9F, $3A,
    $60, $30, $92, $30, $9D,
    $67, $D7, $32, $2B, $40,
    $6E, $38, $EF, $1D, $2B,
    $74, $D0, $0D, $00, $D0,
    $7A, $08, $88, $88, $89,
    $7E, $AA, $AA, $AA, $AB,
    $81, $00, $00, $00, $00);
  CAtn : Array Of Byte = (
    $7D, $88, $88, $88, $89,
    $7D, $1D, $89, $D8, $9E,
    $7D, $BA, $2E, $8B, $A3,
    $7D, $63, $8E, $38, $E4,
    $7E, $92, $49, $24, $92,
    $7E, $4C, $CC, $CC, $CD,
    $7F, $AA, $AA, $AA, $AB,
    $81, $00, $00, $00, $00);
  FLn2 : Array Of Byte = ($80, $31, $72, $17, $F8);
  FLog2E : Array Of Byte = ($81, $38, $AA, $3B, $29);
  FSqrt2 : Array Of Byte = ($81, $35, $04, $F3, $34);
  FSqrtH : Array Of Byte = ($80, $35, $04, $F3, $34);
  F2Pi : Array Of Byte = ($83, $49, $0F, $DA, $A2);
  FInv2Pi : Array Of Byte = ($7E, $22, $F9, $83, $6E);
  FPi2 : Array Of Byte = ($81, $49, $0F, $DA, $A2);
  FPi6 : Array Of Byte = ($80, $06, $0A, $91, $C1);
  FSqrt3 : Array Of Byte = ($81, $5D, $B3, $D7, $43);
  FTan15 : Array Of Byte = ($7F, $09, $30, $A2, $F5);
  FQuart : Array Of Byte = ($7F, $00, $00, $00, $00);


{ Petit interprete de calcul en virgule flottante : JSR FScr suivi
  d'octets termines par 0 ; un octet = une operation (1 a 63 : routine
  de FOps), ou $40 + n : FLoad, $80 + n : ALoad, $C0 + n : FStore de
  l'adresse n de FAdrs. Une operation par octet au lieu de 3 ou 7 octets
  d'appel : les fonctions mathematiques en sont bien plus courtes. }
Const
  SADD = 1; SSUB = 2; SMUL = 3; SDIV = 4; SNEG = 5; SFTOA = 6; SINT = 7;
  SSIN = 8; SCOS = 9; SPLOG = 10; SPEXP = 11; SPSIN = 12; SPATN = 13; SINCE = 14;
  SLD = $40; SAL = $80; SST = $C0;
  AT5 = 0; AT6 = 1; AT7 = 2; AT8 = 3; AONE = 4; AHALF = 5; ALN2 = 6; ALOG2E = 7;
  ASQRT2 = 8; A2PI = 9; AINV2PI = 10; API2 = 11; API6 = 12; ASQRT3 = 13;

Procedure FScr; Forward;

{ FAC := polynome de Tmp5 (Horner) : coefficients en A/X, nombre en Y }
Procedure Poly; Assembler;
Asm
  STA $0D
  STX $0E
  STY $0F
  JSR FLoad
@1:
  DEC $0F
  BEQ @9
  LDA #$20
  LDX #$01
  JSR ALoad
  JSR FMul
  CLC
  LDA $0D
  ADC #5
  STA $0D
  BCC @2
  INC $0E
@2:
  LDX $0E
  JSR ALoad
  JSR FAdd
  JMP @1
@9:
End;

{ serie impaire : x * P(x^2) (x en Tmp6, x^2 en Tmp5) }
Procedure OddPoly; Assembler;
Asm
  PHA
  TXA
  PHA
  TYA
  PHA
  JSR FScr
  DB SST+AT6, SFTOA, SMUL, SST+AT5, 0
  PLA
  TAY
  PLA
  TAX
  PLA
  JSR Poly
  JSR FScr
  DB SAL+AT6, SMUL, 0
End;

Procedure PLog; Assembler;
Asm
  LDA #<CLog
  LDX #>CLog
  LDY #6
  JMP OddPoly
End;

Procedure PExp; Assembler;
Asm
  LDA #<CExp
  LDX #>CExp
  LDY #11
  JMP Poly
End;

Procedure PSin; Assembler;
Asm
  LDA #<CSin
  LDX #>CSin
  LDY #8
  JMP OddPoly
End;

Procedure PAtn; Assembler;
Asm
  LDA #<CAtn
  LDX #>CAtn
  LDY #8
  JMP OddPoly
End;

{ FAC := FAC * 2 }
Procedure IncExp; Assembler;
Asm
  LDA $9D
  BEQ @1
  INC $9D
@1:
End;

{ SQR : methode de Newton }
Procedure FSqr; Assembler;
Asm
  LDA $9D
  BEQ @9
  LDA $A2
  BPL @1
  JMP QtyErr
@1:
  JSR FScr
  DB SST+AT6, 0
  LDA $9D
  LSR A
  CLC
  ADC #$40
  STA $9D
  LDX #6
@2:
  TXA
  PHA
  JSR FScr
  DB SST+AT5, SAL+AT6, SDIV, SAL+AT5, SADD, 0
  DEC $9D
  PLA
  TAX
  DEX
  BNE @2
@9:
End;

{ LOG : ln(m) = 2t(1 + t2/3 + t4/5 ...), t = (m-1)/(m+1), m dans [0,7;1,4] }
Procedure FLog; Assembler;
Asm
  LDA $9D
  BEQ @Q
  LDA $A2
  BPL @1
@Q:
  JMP QtyErr
@1:
  LDA $9D
  EOR #$80
  PHA
  LDA #$80
  STA $9D
  LDA #<FSqrtH
  LDX #>FSqrtH
  JSR FCmpC
  CMP #$FF
  BNE @2
  INC $9D
  PLA
  SEC
  SBC #1
  PHA
@2:
  JSR FScr
  DB SST+AT6, SAL+AONE, SSUB, SNEG, SST+AT5, SLD+AT6, SAL+AONE, SADD
  DB SAL+AT5, SDIV, SPLOG, SINCE, SST+AT6, 0
  PLA
  LDX #0
  CMP #$80
  BCC @3
  DEX
@3:
  JSR FFromInt
  JSR FScr
  DB SAL+ALN2, SMUL, SAL+AT6, SADD, 0
End;

{ EXP : 2^(x/ln 2) = 2^n * 2^f ; 2^f = racine(2) * e^((f-0,5) ln 2) }
Procedure FExp; Assembler;
Asm
  LDA $9D
  CMP #$88
  BCC @1
  LDA $A2
  BPL @Ov
  JMP FZero
@Ov:
  LDA #69
  JMP Error
@1:
  JSR FScr
  DB SAL+ALOG2E, SMUL, SST+AT6, SINT, 0
  JSR FToInt
  PHA
  TXA
  PHA
  JSR FScr
  DB SAL+AT6, SSUB, SAL+AHALF, SSUB, SNEG, SAL+ALN2, SMUL, SST+AT5
  DB SPEXP, SAL+ASQRT2, SMUL, 0
  PLA
  TAX
  PLA
  CLC
  ADC $9D
  BCC @2
  INX
@2:
  CPX #0
  BMI @Z
  BNE @Ov
  TAY
  BEQ @Z
  STA $9D
  RTS
@Z:
  JMP FZero
End;

{ SIN : reduction a [0 ; pi/2] puis serie de Taylor }
Procedure FSin; Assembler;
Asm
  JSR FScr
  DB SAL+AINV2PI, SMUL, SST+AT6, SINT, SAL+AT6, SSUB, 0
  LDA #<FHalf
  LDX #>FHalf
  JSR FCmpC
  CMP #$FF
  BEQ @1
  JSR FScr
  DB SAL+AHALF, SSUB, SNEG, 0
  LDA #1
@1:
  PHA
  LDA #<FQuart
  LDX #>FQuart
  JSR FCmpC
  CMP #1
  BNE @2
  JSR FScr
  DB SAL+AHALF, SSUB, 0
@2:
  JSR FScr
  DB SAL+A2PI, SMUL, SPSIN, 0
  PLA
  CMP #1
  BNE @9
  JMP FNeg
@9:
End;

Procedure FCos; Assembler;
Asm
  JSR FScr
  DB SAL+API2, SADD, 0
  JMP FSin
End;

Procedure FTan; Assembler;
Asm
  JSR FScr
  DB SST+AT7, SSIN, SST+AT8, SLD+AT7, SCOS, SAL+AT8, SDIV, 0
End;

{ ATN : |x| > 1 -> pi/2 - atn(1/x) ; x > tan 15 -> pi/6 + atn((x racine 3 - 1)/(x + racine 3)) }
Procedure FAtn; Assembler;
Asm
  LDA $A2
  PHA
  LDA #0
  STA $A2
  LDA #<FOne
  LDX #>FOne
  JSR FCmpC
  PHA
  CMP #1
  BNE @1
  JSR FScr
  DB SAL+AONE, SDIV, 0
@1:
  LDA #<FTan15
  LDX #>FTan15
  JSR FCmpC
  PHA
  CMP #1
  BNE @2
  JSR FScr
  DB SST+AT6, SAL+ASQRT3, SMUL, SAL+AONE, SSUB, SNEG, SST+AT5, SLD+AT6
  DB SAL+ASQRT3, SADD, SAL+AT5, SDIV, 0
@2:
  JSR PAtn
  PLA
  CMP #1
  BNE @3
  JSR FScr
  DB SAL+API6, SADD, 0
@3:
  PLA
  CMP #1
  BNE @4
  JSR FScr
  DB SAL+API2, SSUB, 0
@4:
  PLA
  BPL @9
  JMP FNeg
@9:
End;

{ ARG ^ FAC : produit exact pour un exposant entier de -255 a 255,
  sinon EXP(y LOG x) ; x en Tmp7, y en Tmp8 }
Procedure FPow; Assembler;
Asm
  JSR FScr
  DB SST+AT8, 0
  JSR AtoF
  JSR FScr
  DB SST+AT7, SLD+AT8, 0
  LDA $9D
  BNE @1
  JSR FScr
  DB SLD+AONE, 0
  RTS
@1:
  LDA #0
  STA $11
  JSR FScr
  DB SINT, SAL+AT8, 0
  JSR FCmp
  BNE @NotInt
  LDA $9D
  CMP #$89
  BCS @Big
  JSR FToInt
  STX $0E
  STA $0F
  STX $10
  TXA
  BPL @2
  LDA #0
  SEC
  SBC $0F
  STA $0F
  LDA #0
  SBC $10
  STA $10
@2:
  JSR FScr
  DB SLD+AT7, SST+AT6, SLD+AONE, SST+AT5, 0
@3:
  LDA $0F
  ORA $10
  BEQ @5
  LSR $10
  ROR $0F
  BCC @4
  JSR FScr
  DB SLD+AT5, SAL+AT6, SMUL, SST+AT5, 0
@4:
  LDA $0F
  ORA $10
  BEQ @5
  JSR FScr
  DB SLD+AT6, SFTOA, SMUL, SST+AT6, 0
  JMP @3
@5:
  JSR FScr
  DB SLD+AT5, 0
  LDA $0E
  BPL @6
  JSR FScr
  DB SAL+AONE, SDIV, 0
@6:
  RTS
@Big:
  CMP #$A1
  BCS @Gen
  JSR FacToI32
  LDA $A9
  AND #1
  STA $11
  JMP @Gen
@NotInt:
  LDA $012B
  BPL @Gen
  JMP QtyErr
@Gen:
  JSR FScr
  DB SLD+AT7, 0
  LDA $9D
  BNE @7
  LDA $0130
  BPL @6
  LDA #133
  JMP Error
@7:
  LDA $11
  PHA
  LDA #0
  STA $A2
  JSR FLog
  JSR FScr
  DB SAL+AT8, SMUL, 0
  JSR FExp
  PLA
  BEQ @6
  LDA $012B
  BPL @6
  JMP FNeg
End;

Const
  FOps : Array Of Word = (0, @FAdd, @FSub, @FMul, @FDiv, @FNeg, @FtoA, @FInt,
    @FSin, @FCos, @PLog, @PExp, @PSin, @PAtn, @IncExp);
  FAdrs : Array Of Word = ($0120, $0125, $012A, $012F, @FOne, @FHalf, @FLn2, @FLog2E,
    @FSqrt2, @F2Pi, @FInv2Pi, @FPi2, @FPi6, @FSqrt3);

Procedure FScr; Assembler;
Asm
  PLA
  STA $E8
  PLA
  STA $E9
@Lp:
  INC $E8
  BNE @1
  INC $E9
@1:
  LDY #0
  LDA ($E8),Y
  BNE @2
  LDA $E9
  PHA
  LDA $E8
  PHA
  RTS
@2:
  TAX
  LDA $E9
  PHA
  LDA $E8
  PHA
  TXA
  JSR @Do
  PLA
  STA $E8
  PLA
  STA $E9
  JMP @Lp
@Do:
  ASL A
  BCS @AS
  BMI @Ld
  TAX
  LDA FOps,X
  STA $EA
  LDA FOps+1,X
  STA $EB
  JMP ($00EA)
@Ld:
  JSR @Adr
  JMP FLoad
@AS:
  PHP
  JSR @Adr
  PLP
  BMI @St
  JMP ALoad
@St:
  JMP FStore
@Adr:
  AND #$7E
  TAY
  LDA FAdrs,Y
  PHA
  LDA FAdrs+1,Y
  TAX
  PLA
End;

{ RND : registre a decalage de 32 bits (Galois) dans RNDSEED+1..4 }
Procedure RndStep; Assembler;
Asm
  LDY #32
@1:
  LSR $CA
  ROR $CB
  ROR $CC
  ROR $CD
  BCC @2
  LDA $CA
  EOR #$80
  STA $CA
  LDA $CB
  EOR #$20
  STA $CB
  LDA $CD
  EOR #$03
  STA $CD
@2:
  DEY
  BNE @1
End;

Procedure FRnd; Assembler;
Asm
  LDA $A2
  BPL @1
  LDX #3
@0:
  LDA $9E,X
  EOR $9D
  STA $CA,X
  DEX
  BPL @0
  LDA $CD
  ORA #1
  STA $CD
@1:
  LDA $9D
  BEQ @2
  JSR RndStep
@2:
  LDX #3
@3:
  LDA $CA,X
  STA $A6,X
  DEX
  BPL @3
  JSR I32ToFac
  LDA $9D
  BEQ @9
  SEC
  SBC #32
  STA $9D
@9:
End;

{ ==================================================================== }
{ Chaines : concatenation, fonctions                                    }
{ ==================================================================== }

{ ARG + FAC (deux chaines) }
Procedure Concat; Assembler;
Asm
  LDY #0
  LDA ($A8),Y
  CLC
  ADC ($A0),Y
  BCC @1
  LDA #176
  JMP Error
@1:
  JSR GetSpa
  LDA $A8
  LDX $A9
  JSR @Cp
  LDA $A0
  LDX $A1
  JSR @Cp
  LDA $6F
  STA $D2
  LDA $70
  STA $D3
  LDY #0
  LDA ($A8),Y
  CLC
  ADC ($A0),Y
  STA $66
  JSR FreeFac
  LDA $A8
  LDX $A9
  JSR FreeTmp
  JMP PutTemp
@Cp:
  STA $0D
  STX $0E
  LDY #1
  LDA ($0D),Y
  STA $5A
  INY
  LDA ($0D),Y
  STA $5B
  LDY #0
  LDA ($0D),Y
  STA $5E
  STY $5F
  LDA $D2
  STA $5C
  CLC
  ADC $5E
  STA $D2
  LDA $D3
  STA $5D
  ADC #0
  STA $D3
  JMP MoveMem
End;

{ sous-chaine de la chaine FacW : depart S (0..), longueur N }
{ sous-chaine de FAC : debut A, longueur B3 (bornees) }
Procedure SubStr; Assembler;
Asm
  STA $62
  LDY #0
  LDA ($A0),Y
  CMP $62
  BCS @1
  STA $62
@1:
  SEC
  SBC $62
  CMP $64
  BCS @2
  STA $64
@2:
  LDA $64
  JSR GetSpa
  LDY #1
  LDA ($A0),Y
  CLC
  ADC $62
  STA $5A
  INY
  LDA ($A0),Y
  ADC #0
  STA $5B
  JSR MoveStr
  JSR FreeFac
  JMP PutTemp
End;

{ chaine CBuf (terminee par 0) -> chaine temporaire }
Procedure CBufStr; Assembler;
Asm
  LDX #0
@1:
  LDA $0110,X
  BEQ @2
  INX
  BNE @1
@2:
  TXA
  JSR GetSpa
  LDA #$10
  STA $5A
  LDA #$01
  STA $5B
  JSR MoveStr
  JMP PutTemp
End;

{ VAL : le texte de la chaine est lu par FIN (un 0 est pose a la fin) }
Procedure FVal; Assembler;
Asm
  JSR DescFree
  CLC
  LDA $D2
  ADC $66
  STA $5A
  LDA $D3
  ADC #0
  STA $5B
  LDY #0
  LDA ($5A),Y
  PHA
  TYA
  STA ($5A),Y
  LDA $5A
  PHA
  LDA $5B
  PHA
  LDA $B8
  PHA
  LDA $B9
  PHA
  LDA $D2
  BNE @1
  DEC $D3
@1:
  DEC $D2
  LDA $D2
  STA $B8
  LDA $D3
  STA $B9
  JSR $00B1
  JSR FIn
  PLA
  STA $B9
  PLA
  STA $B8
  PLA
  STA $5B
  PLA
  STA $5A
  PLA
  LDY #0
  STA ($5A),Y
  STY $50
End;



{ --- fonctions (jeton dans Tok, arguments : FAC, B2, B3) --- }

{ FAC := A (0..255), nombre }
Procedure FNumAX; Assembler;
Asm
  JSR FFromWord
  LDA #0
  STA $50
End;

Procedure FNumA; Assembler;
Asm
  LDX #0
  JMP FNumAX
End;

Procedure FnSgn; Assembler;
Asm
  LDA $9D
  BEQ @9
  LDA $A2
  PHA
  LDA #<FOne
  LDX #>FOne
  JSR FLoad
  PLA
  STA $A2
@9:
End;

Procedure FnAbs; Assembler;
Asm
  LDA #0
  STA $A2
End;

Procedure FnUsr; Assembler;
Asm
  JMP $000A
End;

Procedure FnFre; Assembler;
Asm
  LDA $50
  BEQ @1
  JSR FreeFac
@1:
  JSR GarbageCollect
  SEC
  LDA $6F
  SBC $6D
  PHA
  LDA $70
  SBC $6E
  TAX
  PLA
  JMP FNumAX
End;

Procedure FnScrn; Assembler;
Asm
  LDA $63
  LDY $A1
  JSR $F871
  JMP FNumA
End;

Procedure FnPdl; Assembler;
Asm
  JSR FacByte
  TAX
  JSR $FB1E
  TYA
  JMP FNumA
End;

Procedure FnPos; Assembler;
Asm
  LDA $24
  JMP FNumA
End;

Procedure FnPeek; Assembler;
Asm
  JSR FacAdr
  STA $0D
  STX $0E
  LDY #0
  LDA ($0D),Y
  JMP FNumA
End;

Procedure FnLen; Assembler;
Asm
  JSR DescFree
  LDA $66
  JMP FNumA
End;

Procedure FnStr; Assembler;
Asm
  JSR FOut
  JMP CBufStr
End;

Procedure FnAsc; Assembler;
Asm
  JSR DescFree
  LDA $66
  BNE @1
  JMP QtyErr
@1:
  LDY #0
  LDA ($D2),Y
  JMP FNumA
End;

Procedure FnChr; Assembler;
Asm
  JSR FacByte
  STA $0110
  LDA #0
  STA $0111
  JMP CBufStr
End;

Procedure FnLeft; Assembler;
Asm
  LDA $63
  STA $64
  LDA #0
  JMP SubStr
End;

Procedure FnRight; Assembler;
Asm
  LDY #0
  LDA ($A0),Y
  STA $64
  SEC
  SBC $63
  BCS @1
  LDA #0
@1:
  JMP SubStr
End;

Procedure FnMid; Assembler;
Asm
  LDX $63
  BNE @1
  JMP QtyErr
@1:
  DEX
  TXA
  JMP SubStr
End;

Const FnTab : Array Of Word = (@FnSgn, @FInt, @FnAbs, @FnUsr, @FnFre, @FnScrn, @FnPdl, @FnPos,
  @FSqr, @FRnd, @FLog, @FExp, @FCos, @FSin, @FTan, @FAtn, @FnPeek, @FnLen, @FnStr, @FVal,
  @FnAsc, @FnChr, @FnLeft, @FnRight, @FnMid);

Procedure FuncDo; Assembler;
Asm
  LDA $52
  CMP #$E8
  BCS @2
  CMP #$E3
  BCS @1
  CMP #$D6
  BEQ @2
  CMP #$D7
  BEQ @2
@N:
  JSR ChkNum
  JMP @2
@1:
  CMP #$E4
  BEQ @N
  CMP #$E7
  BEQ @N
  JSR ChkStr
@2:
  LDA $52
  SEC
  SBC #$D2
  ASL A
  TAX
  LDA FnTab,X
  STA $EC
  LDA FnTab+1,X
  STA $ED
  JMP ($00EC)
End;

{ appel de fonction (recursif par FRMEVAL : pas de variables locales ;
  le jeton et les premiers arguments passent par la pile) }
Procedure FuncCall; Assembler;
Asm
  JSR $00B7
  PHA
  JSR $00B1
  PLA
  PHA
  CMP #$D7
  BEQ @1
  LDA #$28
  JSR ChkCh
@1:
  JSR FrmEval
  PLA
  PHA
  CMP #$D7
  BEQ @2
  CMP #$E8
  BCC @9
  JSR ChkStr
  JMP @3
@2:
  JSR FacByte
  STA $A1
@3:
  LDA $A0
  PHA
  LDA $A1
  PHA
  JSR ChkComma
  JSR GetByte
  PHA
  LDA #$FF
  STA $64
  JSR ComOpt
  BCC @4
  JSR GetByte
  STA $64
@4:
  PLA
  STA $63
  PLA
  STA $A1
  PLA
  STA $A0
@9:
  LDA #$29
  JSR ChkCh
  PLA
  STA $52
  JMP FuncDo
End;

{ FN nom(x) (recursif : pas de variables locales) }
Procedure FnCall; Assembler;
Asm
  JSR $00B1
  LDA #$60
  STA $57
  JSR PtrGet
  LDY #1
  LDA ($83),Y
  BNE @1
  LDA #224
  JMP Error
@1:
  LDA $83
  PHA
  LDA $84
  PHA
  LDA #$28
  JSR ChkCh
  JSR FrmNum
  LDA #$29
  JSR ChkCh
  PLA
  STA $5B
  PLA
  STA $5A
  LDY #2
  LDA ($5A),Y
  STA $5C
  INY
  LDA ($5A),Y
  STA $5D
  LDY #4
@2:
  LDA ($5C),Y
  PHA
  DEY
  BPL @2
  LDA $B8
  PHA
  LDA $B9
  PHA
  LDA $5C
  PHA
  LDA $5D
  PHA
  LDA $5C
  LDX $5D
  JSR FStore
  LDY #0
  LDA ($5A),Y
  STA $B8
  INY
  LDA ($5A),Y
  STA $B9
  JSR FrmNum
  JSR $00B7
  BEQ @3
  JMP SynErr
@3:
  PLA
  STA $5D
  PLA
  STA $5C
  PLA
  STA $B9
  PLA
  STA $B8
  LDY #0
@4:
  PLA
  STA ($5C),Y
  INY
  CPY #5
  BCC @4
End;

{ ==================================================================== }
{ Sortie des caracteres                                                 }
{ ==================================================================== }

{ caractere vers COUT (bit 7 mis, FLASH, vitesse SPEED=) }
Procedure Out(C : Byte); Assembler;
Asm
  ORA #$80
  CMP #$A0
  BCC @1
  ORA $F3
@1:
  JSR $FDED
  LDA $F1
  CMP #1
  BEQ @2
  JSR $FCA8
@2:
End;

Procedure OutStr(P : Word); Assembler;
Asm
  STA $0D
  STX $0E
  LDY #0
@1:
  LDA ($0D),Y
  BEQ @9
  JSR Out
  INY
  BNE @1
@9:
End;

Procedure OutCr; Assembler;
Asm
  LDA #13
  JMP Out
End;

Procedure PrDec(W : Word); Assembler;
Asm
  JSR FFromWord
  JSR FOut
  LDA #$10
  LDX #$01
  JMP OutStr
End;

{ chaine du FAC (descripteur temporaire libere) }
Procedure OutFacStr; Assembler;
Asm
  JSR DescFree
  LDY #0
@1:
  CPY $66
  BCS @9
  LDA ($D2),Y
  JSR Out
  INY
  BNE @1
@9:
End;

{ ==================================================================== }
{ Execution                                                             }
{ ==================================================================== }

Procedure ExecLoop; Forward;
Procedure ExecStm; Forward;
Procedure ETrace; Forward;
Procedure MainLoop; Forward;
Procedure MainKeep; Forward;
Procedure MainIn; Forward;

{ fin de l'instruction : ':' ou 0 (guillemets respectes) }
Procedure DoData; Assembler;
Asm
  LDY #0
  LDX #0
@1:
  LDA ($B8),Y
  BEQ @9
  CMP #$22
  BNE @2
  TXA
  EOR #1
  TAX
  BPL @3
@2:
  CMP #$3A
  BNE @3
  TXA
  BEQ @9
@3:
  INY
  BNE @1
@9:
  JMP AddTxtY
End;

{ fin de la ligne }
Procedure DoRem; Assembler;
Asm
  LDY #0
@1:
  LDA ($B8),Y
  BEQ @9
  INY
  BNE @1
@9:
  JMP AddTxtY
End;

Procedure ChkDirect; Assembler;
Asm
  LDA $76
  CMP #$FF
  BNE @1
  LDA #149
  JMP Error
@1:
End;

Procedure GotoLine; Assembler;
Asm
  JSR FindLin
  BNE @1
  LDA #90
  JMP Error
@1:
  LDA $D0
  STA $75
  LDA $D1
  STA $76
  LDA $58
  SEC
  SBC #1
  STA $B8
  LDA $59
  SBC #0
  STA $B9
End;

Procedure DoGoto; Assembler;
Asm
  JSR LinGet
  JMP GotoLine
End;

{ affectation : variable = expression }
{ affectation de FAC a la variable VARPNT : type A (ValTyp), entier si
  Y <> 0 ; une chaine du tampon de saisie, ou d'une autre variable, est
  recopiee dans l'espace des chaines }
Procedure LetStore; Assembler;
Asm
  TAX
  BEQ @Num
  JSR ChkStr
  JSR GetDesc
  LDA $D2
  CMP $67
  LDA $D3
  SBC $68
  BCC @Cp
  LDA $A1
  CMP #1
  BEQ @NoCp
  LDA $D2
  CMP $69
  LDA $D3
  SBC $6A
  BCC @NoCp
@Cp:
  LDA $66
  JSR GetSpa
  LDY #1
  LDA ($A0),Y
  STA $5A
  INY
  LDA ($A0),Y
  STA $5B
  JSR MoveStr
@NoCp:
  JSR FreeFac
  LDY #0
  LDA $66
  STA ($83),Y
  INY
  LDA $D2
  STA ($83),Y
  INY
  LDA $D3
  STA ($83),Y
  RTS
@Num:
  TYA
  PHA
  JSR ChkNum
  PLA
  BEQ @Flt
  JSR FToInt
  LDY #1
  STA ($83),Y
  TXA
  DEY
  STA ($83),Y
  RTS
@Flt:
  LDA $83
  LDX $84
  JMP FStore
End;

Procedure DoLet; Assembler;
Asm
  JSR PtrGet
  LDA $83
  PHA
  LDA $84
  PHA
  LDA $50
  PHA
  LDA $51
  PHA
  LDA #$D0
  JSR ChkCh
  JSR FrmEval
  PLA
  TAY
  PLA
  TAX
  PLA
  STA $84
  PLA
  STA $83
  TXA
  JMP LetStore
End;

Procedure DoLetS; Assembler;
Asm
  LDA #0
  STA $57
  JMP DoLet
End;

{ remet la pile du 6502 a vide (RUN, CLEAR, NEW) }
Procedure StkReset; Assembler;
Asm
  PLA
  TAY
  PLA
  LDX #$F8
  TXS
  PHA
  TYA
  PHA
  LDA #0
  STA $01F9
End;

Procedure DoEnd; Assembler;
Asm
  JSR SaveOld
  PLA
  PLA
  JMP ($E00A)
End;

{ OLDTEXT, OLDLIN := TXTPTR, CURLIN (pour CONT) }
Procedure SaveOld; Assembler;
Asm
  LDA $B8
  STA $79
  LDA $B9
  STA $7A
  LDA $75
  STA $77
  LDA $76
  STA $78
End;

Procedure DoStop; Assembler;
Asm
  JSR SaveOld
  LDA #254
  JMP Error
End;

Procedure DoCont; Assembler;
Asm
  LDA $7A
  BNE @1
  LDA #210
  JMP Error
@1:
  STA $B9
  LDA $79
  STA $B8
  LDA $77
  STA $75
  LDA $78
  STA $76
End;

Procedure Scratch; Assembler;
Asm
  LDA $67
  SEC
  SBC #1
  STA $0D
  LDA $68
  SBC #0
  STA $0E
  LDA #0
  TAY
  STA ($0D),Y
  INY
  STA ($0D),Y
  INY
  STA ($0D),Y
  CLC
  LDA $67
  ADC #2
  STA $69
  STA $AF
  LDA $68
  ADC #0
  STA $6A
  STA $B0
  LDA #0
  STA $7A
  STA $D6
  JMP ClearVars
End;

Procedure DoNew;
Begin
  Scratch;
  Asm JMP ($E00C) End;
End;

Procedure DoClear; Assembler;
Asm
  JSR ClearVars
  JSR StkReset
  JMP ($E008)
End;

{ RUN [ligne] : la pile est remise a zero, retour par EXECLOOP }
Procedure TxtStart; Forward;
Procedure DoRun; Assembler;
Asm
  JSR ClearVars
  JSR StkReset
  LDA #0
  STA $D8
  JSR $00B7
  BCS @1
  JSR DoGoto
  JMP ($E008)
@1:
  LDA #0
  STA $75
  STA $76
  JSR TxtStart
  JMP ($E008)
End;

{ TXTPTR := TXTTAB - 1 (l'octet nul avant la premiere ligne) }
Procedure TxtStart; Assembler;
Asm
  LDA $67
  SEC
  SBC #1
  STA $B8
  LDA $68
  SBC #0
  STA $B9
End;

Procedure DoIf; Assembler;
Asm
  JSR FrmEval
  LDA $50
  BEQ @1
  JSR DescFree
  LDA $66
  STA $9D
@1:
  LDA $9D
  BNE @2
  JMP DoRem
@2:
  JSR $00B7
  CMP #$C4
  BEQ @Th
  CMP #$AB
  BEQ @Go
  JMP SynErr
@Th:
  JSR $00B1
  BCS @St
  JMP DoGoto
@Go:
  JSR $00B1
  JMP DoGoto
@St:
  LDA $B8
  BNE @3
  DEC $B9
@3:
  DEC $B8
End;

{ GOSUB vers LinNum ; TxtPtr = point de retour ; la pile contient
  l'adresse de retour de l'instruction (retiree) }
Procedure GosubTail; Assembler;
Asm
  TSX
  CPX #$A0
  BCS @1
  LDA #77
  JMP Error
@1:
  PLA
  PLA
  LDA $B9
  PHA
  LDA $B8
  PHA
  LDA $76
  PHA
  LDA $75
  PHA
  LDA #$B0
  PHA
  JSR GotoLine
  JMP ($E008)
End;

Procedure DoGosub; Assembler;
Asm
  JSR LinGet
  JMP GosubTail
End;

{ RETURN et POP : les boucles FOR ouvertes dans le sous-programme sont
  retirees avec l'entree du GOSUB }
Procedure FindGosub; Assembler;
Asm
  TSX
  INX
  INX
  INX
  INX
@Lp:
  LDA $0101,X
  CMP #$B0
  BEQ @9
  CMP #$81
  BNE @Er
  TXA
  CLC
  ADC #17
  TAX
  JMP @Lp
@Er:
  LDA #22
  JMP Error
@9:
End;

Procedure DoReturn; Assembler;
Asm
  JSR FindGosub
  LDA $0102,X
  STA $75
  LDA $0103,X
  STA $76
  LDA $0104,X
  STA $B8
  LDA $0105,X
  STA $B9
  TXA
  CLC
  ADC #5
  TAX
  TXS
  JMP ($E008)
End;

Procedure DoPop; Assembler;
Asm
  JSR FindGosub
  TXA
  CLC
  ADC #5
  TAX
  TXS
  JMP ($E008)
End;

Procedure DoOn; Assembler;
Asm
  JSR GetByte
  PHA
  JSR $00B7
  CMP #$AB
  BEQ @1
  CMP #$B0
  BEQ @1
  JMP SynErr
@1:
  PHA
@Lp:
  JSR $00B1
  JSR LinGet
  TSX
  DEC $0102,X
  BEQ @Hit
  JSR $00B7
  CMP #$2C
  BEQ @Lp
  PLA
  PLA
  RTS
@Hit:
  JSR DoData
  PLA
  TAX
  PLA
  CPX #$AB
  BNE @Gs
  JMP GotoLine
@Gs:
  JMP GosubTail
End;

{ cherche l'entree FOR de la variable ForPnt (0 : la derniere) ;
  A = position dans la pile (au niveau de ExecLoop), retenue si trouvee }
Procedure FindFor; Assembler;
Asm
  TSX
  INX
  INX
  INX
  INX
@Lp:
  LDA $0101,X
  CMP #$81
  BNE @No
  LDA $86
  BEQ @Fnd
  CMP $0103,X
  BNE @Nx
  LDA $85
  CMP $0102,X
  BEQ @Fnd
@Nx:
  TXA
  CLC
  ADC #17
  TAX
  JMP @Lp
@No:
  CLC
  RTS
@Fnd:
  TXA
  SEC
End;

{ FOR v = a TO b [STEP c] : entree de 17 octets sur la pile du 6502
  ($81, VARPNT, pas, limite, CURLIN, TXTPTR) ; la limite reste sur la
  pile pendant le calcul du pas (qui peut se servir de Tmp7/Tmp8) }
Procedure DoFor; Assembler;
Asm
  LDA #0
  STA $57
  JSR PtrGet
  LDA $50
  ORA $51
  BEQ @0
  JMP TypErr
@0:
  LDA $83
  STA $85
  LDA $84
  STA $86
  LDA #$D0
  JSR ChkCh
  JSR FrmNum
  LDA $85
  LDX $86
  JSR FStore
  LDA #$C1
  JSR ChkCh
  JSR FrmNum
  JSR FScr
  DB SST+AT7, 0
  LDX #4
@a:
  LDA $012A,X
  PHA
  DEX
  BPL @a
  JSR FScr
  DB SLD+AONE, 0
  JSR $00B7
  CMP #$C7
  BNE @b
  JSR $00B1
  JSR FrmNum
@b:
  JSR FScr
  DB SST+AT8, 0
  LDX #0
@c:
  PLA
  STA $012A,X
  INX
  CPX #5
  BCC @c
  JSR DoData
  JSR FindFor
  BCC @1
  CLC
  ADC #17
  TAX
  PLA
  TAY
  PLA
  TXS
  PHA
  TYA
  PHA
@1:
  TSX
  CPX #$B0
  BCS @2
  LDA #77
  JMP Error
@2:
  PLA
  PLA
  LDA $B9
  PHA
  LDA $B8
  PHA
  LDA $76
  PHA
  LDA $75
  PHA
  LDX #4
@3:
  LDA $012A,X
  PHA
  DEX
  BPL @3
  LDX #4
@4:
  LDA $012F,X
  PHA
  DEX
  BPL @4
  LDA $86
  PHA
  LDA $85
  PHA
  LDA #$81
  PHA
  JMP ($E008)
End;

Procedure DoNext; Assembler;
Asm
  LDA #0
  STA $85
  STA $86
  JSR $00B7
  BEQ @1
  LDA #0
  STA $57
  JSR PtrGet
  LDA $83
  STA $85
  LDA $84
  STA $86
@1:
  JSR FindFor
  BCS @2
  LDA #0
  JMP Error
@2:
  STA $62
  CLC
  ADC #1
  STA $5C
  LDA #1
  ADC #0
  STA $5D
  LDY #1
  LDA ($5C),Y
  STA $83
  INY
  LDA ($5C),Y
  STA $84
  LDA $83
  LDX $84
  JSR FLoad
  CLC
  LDA $5C
  ADC #3
  LDX $5D
  BCC @3
  INX
@3:
  JSR ALoad
  JSR FAdd
  LDA $83
  LDX $84
  JSR FStore
  CLC
  LDA $5C
  ADC #8
  LDX $5D
  BCC @4
  INX
@4:
  JSR ALoad
  JSR FCmp
  TAX
  LDY #4
  LDA ($5C),Y
  BPL @5
  TXA
  EOR #$FE
  TAX
@5:
  CPX #1
  BEQ @Done
  LDY #13
  LDA ($5C),Y
  STA $75
  INY
  LDA ($5C),Y
  STA $76
  INY
  LDA ($5C),Y
  STA $B8
  INY
  LDA ($5C),Y
  STA $B9
  RTS
@Done:
  JSR ComOpt
  BCC @6
  LDA $62
  CLC
  ADC #15
  TAX
  TXS
  JMP DoNext
@6:
  LDA $62
  CLC
  ADC #17
  TAX
  TXS
  JMP ($E008)
End;

Procedure DoDim; Assembler;
Asm
@1:
  LDA #1
  STA $56
  LDA #0
  STA $57
  JSR PtrGet
  LDA #0
  STA $56
  JSR ComOpt
  BCC @9
  JMP @1
@9:
End;

Procedure DoPrint; Assembler;
Asm
@Lp:
  JSR $00B7
  BEQ @Cr
  CMP #$3B
  BEQ @Nx
  CMP #$2C
  BEQ @Com
  CMP #$C0
  BEQ @Tab
  CMP #$C3
  BEQ @Tab
  JSR FrmEval
  LDA $50
  BEQ @Num
  JSR OutFacStr
  JMP @Lp
@Num:
  JSR FOut
  LDA #$10
  LDX #$01
  JSR OutStr
  JMP @Lp
@Cr:
  JMP OutCr
@Com:
  LDA $24
  CMP #24
  BCC @C1
  JSR OutCr
  JMP @Nx
@C1:
  LDA #$20
  JSR Out
  LDA $24
  AND #15
  BNE @C1
  BEQ @Nx
@Tab:
  PHA
  JSR $00B1
  JSR GetByte
  STA $62
  LDA #$29
  JSR ChkCh
  PLA
  CMP #$C0
  BNE @Spc
@T1:
  LDA $24
  CLC
  ADC #1
  CMP $62
  BCS @Nx2
  LDA #$20
  JSR Out
  JMP @T1
@Spc:
  LDA $62
  BEQ @Nx2
  LDA #$20
  JSR Out
  DEC $62
  JMP @Spc
@Nx:
  JSR $00B1
  BNE @Lp
  RTS
@Nx2:
  JSR $00B7
  BNE @Lp
End;

{ ligne lue au clavier dans $0200 (bit 7 retire, 0 a la fin) ;
  Ctrl-C au debut : BREAK }
{ Ctrl-C au debut de la ligne : BREAK (CONT possible) }
Procedure DoBreak; Assembler;
Asm
  LDA $D4
  STA $79
  LDA $D5
  STA $7A
  LDA $75
  STA $77
  LDA $76
  STA $78
  LDA #254
  JMP Error
End;

Procedure InLine; Assembler;
Asm
  JSR $FD6F
  LDX #0
@1:
  LDA $0200,X
  AND #$7F
  CMP #$0D
  BNE @2
  LDA #0
@2:
  STA $0200,X
  INX
  TAY
  BNE @1
  LDA $0200
  CMP #3
  BNE @3
  JMP DoBreak
@3:
  LDA #$2C
  STA $01FF
  LDA #$FF
  STA $7F
  LDA #$01
  STA $80
End;

{ valeur suivante (TxtPtr juste avant) dans la variable VarPnt ;
  Faux si le nombre est incorrect }
{ donnee de INPUT ou de READ au texte -> variable VARPNT ; C = 0 si un
  nombre est mal forme }
Procedure GetItem; Assembler;
Asm
  JSR $00B1
  LDX $50
  BEQ @Num
  LDY #0
  CMP #$22
  BNE @U
  INC $B8
  BNE @Q0
  INC $B9
@Q0:
  LDA ($B8),Y
  BEQ @Q1
  CMP #$22
  BEQ @Q1
  INY
  BNE @Q0
@Q1:
  JSR @Set
  LDY #0
  LDA ($B8),Y
  BEQ @S
  JSR $00B1
  JMP @S
@U:
  LDA ($B8),Y
  BEQ @U1
  CMP #$2C
  BEQ @U1
  CMP #$3A
  BEQ @U1
  INY
  BNE @U
@U1:
  JSR @Set
@S:
  JSR PutTemp
  LDA #$FF
  JSR LetStore
  SEC
  RTS
@Set:
  STY $66
  LDA $B8
  STA $D2
  LDA $B9
  STA $D3
  JMP AddTxtY
@Num:
  JSR FIn
  JSR $00B7
  BEQ @N1
  CMP #$2C
  BEQ @N1
  CLC
  RTS
@N1:
  LDA #0
  LDY $51
  JSR LetStore
  SEC
End;

Const
  ReTxt : Array Of Byte = ('?REENTER', 13, 0);
  ExTxt : Array Of Byte = ('?EXTRA IGNORED', 13, 0);

Procedure DoInput; Assembler;
Asm
  JSR ChkDirect
  LDA $B8
  PHA
  LDA $B9
  PHA
@Again:
  TSX
  LDA $0101,X
  STA $B9
  LDA $0102,X
  STA $B8
  JSR $00B7
  CMP #$22
  BNE @Q
  JSR FrmStr
  JSR OutFacStr
  LDA #$3B
  JSR ChkCh
  JMP @In
@Q:
  LDA #$3F
  JSR Out
@In:
  JSR InLine
@Var:
  LDA #0
  STA $57
  JSR PtrGet
  LDA $B8
  PHA
  LDA $B9
  PHA
  LDA $7F
  STA $B8
  LDA $80
  STA $B9
  LDY #0
  LDA ($B8),Y
  BNE @Go
  LDA #$3F
  JSR Out
  LDA #$3F
  JSR Out
  JSR InLine
  LDA $7F
  STA $B8
  LDA $80
  STA $B9
@Go:
  JSR GetItem
  BCS @Ok
  PLA
  PLA
  LDA #<ReTxt
  LDX #>ReTxt
  JSR OutStr
  JMP @Again
@Ok:
  LDA $B8
  STA $7F
  LDA $B9
  STA $80
  PLA
  STA $B9
  PLA
  STA $B8
  JSR ComOpt
  BCC @End
  JMP @Var
@End:
  PLA
  PLA
  LDY #0
  LDA ($7F),Y
  BEQ @9
  LDA #<ExTxt
  LDX #>ExTxt
  JMP OutStr
@9:
End;

{ READ : valeurs des DATA (DatPtr) }
Procedure DoRead; Assembler;
Asm
@Var:
  LDA #0
  STA $57
  JSR PtrGet
  LDA $B8
  PHA
  LDA $B9
  PHA
  LDA $7D
  STA $B8
  LDA $7E
  STA $B9
  LDY #0
  LDA ($B8),Y
  CMP #$2C
  BEQ @Go
@Nx:
  JSR DoData
  LDY #0
  LDA ($B8),Y
  BNE @Tk
  INY
  LDA ($B8),Y
  INY
  ORA ($B8),Y
  BNE @L
  LDA #42
  JMP Error
@L:
  INY
  LDA ($B8),Y
  STA $7B
  INY
  LDA ($B8),Y
  STA $7C
  JSR AddTxtY
@Tk:
  JSR $00B1
  CMP #$83
  BNE @Nx
@Go:
  JSR GetItem
  BCS @Ok
  LDA $7B
  STA $75
  LDA $7C
  STA $76
  JMP SynErr
@Ok:
  LDA $B8
  STA $7D
  LDA $B9
  STA $7E
  PLA
  STA $B9
  PLA
  STA $B8
  JSR ComOpt
  BCC @9
  JMP @Var
@9:
End;

Procedure DoRestore; Assembler;
Asm
  LDA $67
  SEC
  SBC #1
  STA $7D
  LDA $68
  SBC #0
  STA $7E
End;

Procedure DoGet; Assembler;
Asm
  JSR ChkDirect
  LDA #0
  STA $57
  JSR PtrGet
  JSR $FD0C
  AND #$7F
  LDX $50
  BEQ @Num
  STA $0110
  LDA #0
  STA $0111
  JSR CBufStr
  LDA #$FF
  JMP LetStore
@Num:
  SEC
  SBC #$30
  CMP #10
  BCC @1
  LDA #0
@1:
  LDX #0
  JSR FFromWord
  LDA #0
  LDY $51
  JMP LetStore
End;

Procedure DoDef; Assembler;
Asm
  JSR ChkDirect
  LDA #$C2
  JSR ChkCh
  LDA #$40
  STA $57
  JSR PtrGet
  LDA $83
  PHA
  LDA $84
  PHA
  LDA #$28
  JSR ChkCh
  LDA #$80
  STA $57
  JSR PtrGet
  LDA $50
  BEQ @1
  JMP TypErr
@1:
  LDA #$29
  JSR ChkCh
  LDA #$D0
  JSR ChkCh
  PLA
  STA $0E
  PLA
  STA $0D
  LDY #0
  LDA $B8
  STA ($0D),Y
  INY
  LDA $B9
  STA ($0D),Y
  INY
  LDA $83
  STA ($0D),Y
  INY
  LDA $84
  STA ($0D),Y
  JMP DoData
End;

Procedure DoPoke; Assembler;
Asm
  JSR GetAdr
  PHA
  TXA
  PHA
  JSR ChkComma
  JSR GetByte
  TAX
  PLA
  STA $0E
  PLA
  STA $0D
  TXA
  LDY #0
  STA ($0D),Y
End;

Procedure DoCall; Assembler;
Asm
  JSR GetAdr
  STA $5E
  STX $5F
  JMP ($005E)
End;

Procedure DoWait; Assembler;
Asm
  JSR GetAdr
  PHA
  TXA
  PHA
  JSR ChkComma
  JSR GetByte
  PHA
  LDA #0
  STA $64
  JSR ComOpt
  BCC @1
  JSR GetByte
  STA $64
@1:
  PLA
  STA $63
  PLA
  STA $0E
  PLA
  STA $0D
  LDY #0
@2:
  LDA ($0D),Y
  EOR $64
  AND $63
  BEQ @2
End;

Procedure DoHome;
Begin
  Asm JSR $FC58 End;
End;

{ TEXT : page 1 puis SETTXT ; GR : basse resolution (LORES) et page 1
  puis SETGR (comme le BASIC d'origine, apres un HGR) }
Procedure DoText; Assembler;
Asm
  BIT $C054
  JMP $FB39
End;

Procedure DoGr; Assembler;
Asm
  BIT $C056
  BIT $C054
  JMP $FB40
End;

Procedure DoColor;
Begin
  Asm
    JSR GetByte
    JMP $F864
  End;
End;

{ deux coordonnees de basse resolution : B1 = x (0..39), resultat y (0..47) }
Function GetXY : Byte; Assembler;
Asm
  JSR GetByte
  CMP #40
  BCS @Q
  PHA
  JSR ChkComma
  JSR GetByte
  CMP #48
  BCS @Q
  TAY
  PLA
  STA $62
  TYA
  RTS
@Q:
  JMP QtyErr
End;

Procedure DoPlot;
Begin
  Asm
    JSR GetXY
    LDY $62
    JMP $F800
  End;
End;

{ HLIN x1,x2 AT y ; VLIN y1,y2 AT x }
{ HLIN a,b AT y (A = 0) et VLIN a,b AT x (A = 1) }
Procedure DoLin; Assembler;
Asm
  PHA
  JSR GetByte
  PHA
  JSR ChkComma
  JSR GetByte
  PHA
  LDA #$C5
  JSR ChkCh
  JSR GetByte
  STA $64
  PLA
  STA $63
  PLA
  STA $62
  CMP $63
  BCC @1
  LDX $63
  STA $63
  STX $62
@1:
  PLA
  BEQ @H
  LDA $63
  CMP #48
  BCS @Q
  LDA $64
  CMP #40
  BCS @Q
  LDA $63
  STA $2D
  LDY $64
  LDA $62
  JMP $F828
@H:
  LDA $63
  CMP #40
  BCS @Q
  LDA $64
  CMP #48
  BCS @Q
  LDA $63
  STA $2C
  LDY $62
  LDA $64
  JMP $F819
@Q:
  JMP QtyErr
End;

Procedure DoHLin; Assembler;
Asm
  LDA #0
  JMP DoLin
End;

Procedure DoVLin; Assembler;
Asm
  LDA #1
  JMP DoLin
End;

Procedure DoHTab; Assembler;
Asm
  JSR GetByte
  TAX
  BEQ @Q
  DEX
  STX $24
  RTS
@Q:
  JMP QtyErr
End;

Procedure DoVTab; Assembler;
Asm
  JSR GetByte
  TAX
  BEQ @Q
  CMP #25
  BCS @Q
  DEX
  STX $25
  JMP $FC22
@Q:
  JMP QtyErr
End;

Procedure DoNormal;
Begin
  Mem[$32] := $FF; FlashBit := 0;
End;

Procedure DoInverse;
Begin
  Mem[$32] := $3F; FlashBit := 0;
End;

Procedure DoFlash;
Begin
  Mem[$32] := $7F; FlashBit := $40;
End;

Procedure DoSpeed; Assembler;
Asm
  JSR GetByte
  EOR #$FF
  CLC
  ADC #1
  STA $F1
End;

Procedure DoTrace;
Begin
  TrcFlg := $80;
End;

Procedure DoNoTrace;
Begin
  TrcFlg := 0;
End;

{ PR# n et IN# n : n = 0 ecran / clavier, 1 a 7 carte de l'emplacement }
{ PR#n (A = 0) et IN#n (A = 2) }
{ A = emplacement (0 : ecran ou clavier), X = 0 (CSW) ou 2 (KSW) }
Procedure PortSet; Assembler;
Asm
  AND #7
  BNE @1
  LDA #$F0
  LDY #$FD
  CPX #0
  BEQ @2
  LDA #$1B
  BNE @2
@1:
  ORA #$C0
  TAY
  LDA #0
@2:
  STA $36,X
  STY $37,X
End;

Procedure DoPrIn; Assembler;
Asm
  PHA
  JSR GetByte
  TAY
  PLA
  TAX
  TYA
  JMP PortSet
End;

Procedure DoPr; Assembler;
Asm
  LDA #0
  JMP DoPrIn
End;

Procedure DoIn; Assembler;
Asm
  LDA #2
  JMP DoPrIn
End;

Procedure DoHimem; Assembler;
Asm
  JSR GetAdr
  STA $73
  STA $6F
  STX $74
  STX $70
End;

Procedure DoLomem; Assembler;
Asm
  JSR GetAdr
  STA $69
  STX $6A
  JMP ClearVars
End;

Procedure DoOnErr; Assembler;
Asm
  LDA #$AB
  JSR ChkCh
  JSR LinGet
  LDA $D0
  STA $F4
  LDA $D1
  STA $F5
  LDA #$80
  STA $D8
  JMP DoData
End;

Procedure DoResume; Assembler;
Asm
  LDA $DA
  STA $75
  LDA $DB
  STA $76
  LDA $DC
  STA $B8
  LDA $DD
  STA $B9
  LDX $DF
  TXS
  JMP ($E008)
End;

Procedure DoAmper;
Begin
  Asm JMP $03F5 End;
End;

{ DEL a,b }
Procedure DoDel; Assembler;
Asm
  JSR LinGet
  JSR FindLin
  LDA $58
  PHA
  LDA $59
  PHA
  JSR ChkComma
  JSR LinGet
  INC $D0
  BNE @1
  INC $D1
@1:
  JSR FindLin
  LDA $58
  STA $5A
  LDA $59
  STA $5B
  PLA
  STA $5D
  PLA
  STA $5C
  SEC
  LDA $69
  SBC $5A
  STA $5E
  LDA $6A
  SBC $5B
  STA $5F
  JSR MoveMem
  JSR Relink
  JMP ClearVars
End;

{ --- haute resolution --- }

Const
  HColors : Array Of Byte = ($00, $2A, $55, $7F, $80, $AA, $D5, $FF);
  HBits : Array Of Byte = (1, 2, 4, 8, 16, 32, 64);
  HRow40 : Array Of Byte = (0, 40, 80);

{ HGR (page $20, ecran mixte) et HGR2 (page $40, plein ecran) : page effacee }
Procedure DoHgrX(Pg : Byte); Assembler;
Asm
  STA $E6
  STA $0E
  BIT $C050
  BIT $C057
  CMP #$20
  BNE @2
  BIT $C053
  BIT $C054
  JMP @3
@2:
  BIT $C052
  BIT $C055
@3:
  LDA #0
  STA $0D
  TAY
  LDX #$20
@4:
  STA ($0D),Y
  INY
  BNE @4
  INC $0E
  DEX
  BNE @4
End;

Procedure DoHgr; Assembler;
Asm
  LDA #$20
  JMP DoHgrX
End;

Procedure DoHgr2; Assembler;
Asm
  LDA #$40
  JMP DoHgrX
End;

Procedure DoHColor; Assembler;
Asm
  JSR GetByte
  CMP #8
  BCC @1
  JMP QtyErr
@1:
  TAX
  LDA HColors,X
  STA $E4
End;

{ point (HgrX, HgrY) de la couleur HCOLOR : l'octet de la colonne
  impaire inverse les couleurs 1/2 et 5/6 (motif decale) ; le bit 7 de
  l'octet prend celui de la couleur, comme Applesoft }
Procedure HPlotPt; Assembler;
Asm
  LDA $E2
  AND #7
  ASL A
  ASL A
  ORA $E6
  STA $0E
  LDA $E2
  LSR A
  LSR A
  LSR A
  AND #7
  LSR A
  ORA $0E
  STA $0E
  LDA #0
  ROR A
  STA $0D
  LDA $E2
  ASL A
  ROL A
  ROL A
  AND #3
  TAX
  LDA HRow40,X
  CLC
  ADC $0D
  STA $0D
  { colonne : x / 7 (octet) et x mod 7 (bit) ; x >= 256 : 36 + (x - 252) / 7 }
  LDA #0
  STA $10
  LDA $E0
  LDY $E1
  BEQ @A
  CLC
  ADC #4
  LDY #36
  STY $10
@A:
  STA $0F
  LDA #0
  LDX #8
@D:
  ASL $0F
  ROL A
  CMP #7
  BCC @N
  SBC #7
  INC $0F
@N:
  DEX
  BNE @D
  TAX
  LDA $0F
  CLC
  ADC $10
  TAY
  LDA HBits,X
  STA $11
  LDA $E4
  STA $12
  TYA
  LSR A
  BCC @E
  LDA $12
  AND #$7F
  BEQ @E
  CMP #$7F
  BEQ @E
  LDA $12
  EOR #$7F
  STA $12
@E:
  LDA ($0D),Y
  EOR $12
  AND $11
  EOR ($0D),Y
  AND #$7F
  STA $0F
  LDA $12
  AND #$80
  ORA $0F
  STA ($0D),Y
End;

{ x (0..279), y (0..191) -> $5C/$5D, $5E }
Procedure HGetXY; Assembler;
Asm
  JSR FrmNum
  JSR FToInt
  CPX #2
  BCS @Q
  CPX #1
  BNE @1
  CMP #24
  BCS @Q
@1:
  PHA
  TXA
  PHA
  JSR ChkComma
  JSR GetByte
  CMP #192
  BCS @Q
  STA $5E
  PLA
  STA $5D
  PLA
  STA $5C
  RTS
@Q:
  JMP QtyErr
End;

{ point courant := ($5C/$5D, $5E), puis trace }
Procedure HPlotTo; Assembler;
Asm
  LDA $5C
  STA $E0
  LDA $5D
  STA $E1
  LDA $5E
  STA $E2
  JMP HPlotPt
End;

{ segment du point courant (HgrX, HgrY) a ($5C/$5D, $5E) : coupe en deux
  (recursivement) tant que les extremites ne sont pas voisines ; au
  retour, le point courant est l'extremite }
Procedure HSeg; Assembler;
Asm
  SEC
  LDA $5C
  SBC $E0
  TAX
  LDA $5D
  SBC $E1
  TAY
  TXA
  CLC
  ADC #1
  BCC @1
  INY
@1:
  CPY #0
  BNE @Sp
  CMP #3
  BCS @Sp
  SEC
  LDA $5E
  SBC $E2
  CLC
  ADC #1
  CMP #3
  BCS @Sp
  JMP HPlotTo
@Sp:
  LDA $5C
  PHA
  LDA $5D
  PHA
  LDA $5E
  PHA
  CLC
  LDA $5C
  ADC $E0
  TAX
  LDA $5D
  ADC $E1
  LSR A
  STA $5D
  TXA
  ROR A
  STA $5C
  CLC
  LDA $5E
  ADC $E2
  ROR A
  STA $5E
  JSR HSeg
  PLA
  STA $5E
  PLA
  STA $5D
  PLA
  STA $5C
  JMP HSeg
End;

{ HPLOT x,y [TO x,y ...] et HPLOT TO x,y }
Procedure DoHPlot; Assembler;
Asm
  JSR $00B7
  CMP #$C1
  BEQ @To
  JSR HGetXY
  JSR HPlotTo
@To:
  JSR $00B7
  CMP #$C1
  BNE @9
  JSR $00B1
  JSR HGetXY
  JSR HSeg
  JMP @To
@9:
End;

{ --- LIST --- }

{ LIST [a][-[b]] : mots-cles entoures d'espaces, comme Applesoft ;
  Ctrl-C arrete. Ligne en P3, fin en N2, position en B3 }
Procedure DoList; Assembler;
Asm
  LDA #0
  STA $11
  STA $12
  LDA #$FF
  STA $60
  STA $61
  JSR $00B7
  BCS @1
  JSR LinGet
  LDA $D0
  STA $11
  STA $60
  LDA $D1
  STA $12
  STA $61
  JSR $00B7
@1:
  CMP #$C9
  BEQ @2
  CMP #$2C
  BNE @3
@2:
  LDA #$FF
  STA $60
  STA $61
  JSR $00B1
  BCS @3
  JSR LinGet
  LDA $D0
  STA $60
  LDA $D1
  STA $61
@3:
  LDA $11
  STA $D0
  LDA $12
  STA $D1
  JSR FindLin
  LDA $58
  STA $5C
  LDA $59
  STA $5D
@L:
  LDY #1
  LDA ($5C),Y
  BEQ @End
  INY
  LDA ($5C),Y
  STA $D0
  INY
  LDA ($5C),Y
  STA $D1
  LDA $60
  CMP $D0
  LDA $61
  SBC $D1
  BCC @End
  LDA $C000
  CMP #$83
  BNE @4
  STA $C010
  JMP @End
@4:
  JSR OutCr
  LDA $D0
  LDX $D1
  JSR PrDec
  LDA #$20
  JSR Out
  LDY #4
@5:
  LDA ($5C),Y
  BEQ @Nx
  BPL @Ch
  STY $64
  JSR KwFind
  LDA #$20
  JSR Out
  LDY #0
@T1:
  LDA ($58),Y
  PHA
  AND #$7F
  JSR Out
  INY
  PLA
  BPL @T1
  LDA #$20
  JSR Out
  LDY $64
  JMP @Nx2
@Ch:
  STY $64
  JSR Out
  LDY $64
@Nx2:
  INY
  BNE @5
@Nx:
  LDY #0
  LDA ($5C),Y
  TAX
  INY
  LDA ($5C),Y
  STA $5D
  STX $5C
  JMP @L
@End:
  JMP OutCr
End;

{ --- LOAD et SAVE : fichiers texte de l'hote (carte de service, $C0F0) --- }

{ la carte de service doit etre dans le connecteur 7 ; l'emulateur lit
  le nom du fichier au texte (TXTPTR), jusqu'a ':' ou la fin de la ligne }
Procedure HostCmd; Assembler;
Asm
  LDX $C701
  CPX #$4F
  BEQ @1
  JMP SynErr
@1:
  STA $C0F0
  JMP DoData
End;

Procedure HostCh; Assembler;
Asm
  STA $C0F1
End;

Procedure DoSave; Assembler;
Asm
  LDA #1
  JSR HostCmd
  LDA #<HostCh
  STA $36
  LDA #>HostCh
  STA $37
  JSR DoList
  JSR $FE93
  LDA #2
  STA $C0F0
End;

Procedure DoLoad; Assembler;
Asm
  LDA #3
  JSR HostCmd
  JSR Scratch
  JMP ($E00C)
End;

{ ==================================================================== }
{ Table des instructions (jetons $80-$BF)                               }
{ ==================================================================== }

Const StmTab : Array Of Word = (
  @DoEnd, @DoFor, @DoNext, @DoData, @DoInput, @DoDel, @DoDim, @DoRead,
  @DoGr, @DoText, @DoPr, @DoIn, @DoCall, @DoPlot, @DoHLin, @DoVLin,
  @DoHgr2, @DoHgr, @DoHColor, @DoHPlot, @DoData, @DoData, @DoHTab, @DoHome,
  @DoData, @DoData, @DoData, @DoTrace, @DoNoTrace, @DoNormal, @DoInverse, @DoFlash,
  @DoColor, @DoPop, @DoVTab, @DoHimem, @DoLomem, @DoOnErr, @DoResume, @DoData,
  @DoData, @DoSpeed, @DoLetS, @DoGoto, @DoRun, @DoIf, @DoRestore, @DoAmper,
  @DoGosub, @DoReturn, @DoRem, @DoStop, @DoOn, @DoWait, @DoLoad, @DoSave,
  @DoDef, @DoPoke, @DoPrint, @DoCont, @DoList, @DoClear, @DoGet, @DoNew);

Procedure CallStm; Assembler;
Asm
  JMP ($00EC)
End;

{ boucle d'execution : une instruction a chaque tour. Entree par JMP
  (jamais par JSR) : la pile du 6502 ne contient alors que les entrees
  de FOR et de GOSUB }
Procedure ExecLoop; Assembler;
Asm
@Top:
  TSX
  STX $F8
  LDA $C000
  CMP #$83
  BNE @1
  STA $C010
  JSR SaveOld
  LDA #254
  JMP Error
@1:
  LDA #0
  STA $0146
  LDA $B8
  STA $D4
  LDA $B9
  STA $D5
  JSR $00B7
  BNE @2
  TAX
  BNE @3
  LDA $76
  CMP #$FF
  BNE @L1
@Keep:
  JMP ($E00A)
@L1:
  LDY #1
  LDA ($B8),Y
  INY
  ORA ($B8),Y
  BNE @L2
  STA $7A
  BEQ @Keep
@L2:
  INY
  LDA ($B8),Y
  STA $75
  INY
  LDA ($B8),Y
  STA $76
  CLC
  LDA $B8
  ADC #4
  STA $B8
  BCC @L3
  INC $B9
@L3:
  BIT $F2
  BPL @3
  JSR ETrace
  JMP @3
@2:
  CMP #$C4
  BEQ @3
@Syn:
  JMP SynErr
@3:
  JSR $00B1
  JMP ExecStm
End;

{ une instruction : A = son premier caractere (TXTPTR dessus), Z = 1 si
  c'est ':' ou la fin de la ligne (EXECUTE.STATEMENT d'Applesoft, entree
  $D820 : BASIC.SYSTEM de ProDOS y rend la main apres ses commandes) }
Procedure ExecStm; Assembler;
Asm
  BNE @1
  JMP ExecLoop
@1:
  TSX
  STX $55
  CMP #$80
  BCC @Let
  CMP #$C0
  BCS @Syn
  ASL A
  TAX
  LDA StmTab,X
  STA $EC
  LDA StmTab+1,X
  STA $ED
  JSR $00B1
  JSR CallStm
  JMP ExecLoop
@Syn:
  JMP SynErr
@Let:
  JSR DoLetS
  JMP ExecLoop
End;

{ erreur : message (ou ONERR GOTO), puis retour a l'invite }
Const
  ErrTxt : Array Of Byte = (' ERROR', 0);
  InTxt : Array Of Byte = (' IN ', 0);

Procedure ErrorMain; Assembler;
Asm
  LDA $D8
  BPL @1
  LDA $76
  CMP #$FF
  BEQ @1
  LDA $75
  STA $DA
  LDA $76
  STA $DB
  LDA $D4
  STA $DC
  LDA $D5
  STA $DD
  LDA $55
  STA $DF
  LDA $F4
  STA $D0
  LDA $F5
  STA $D1
  JSR GotoLine
  LDX $55
  TXS
  JMP ($E008)
@1:
  LDX #$F8
  LDA $DE
  CMP #254
  BNE @2
  LDX $55
  BNE @3
@2:
  LDA #0
  STA $7A
@3:
  TXS
  LDA #0
  STA $01F9
  LDA $24
  BEQ @4
  JSR OutCr
@4:
  LDA $DE
  CMP #254
  BEQ @5
  LDA #$3F
  JSR Out
@5:
  LDY $DE
  CPY #254
  BNE @6
  LDY #240
@6:
  LDA ErrMsgs,Y
  PHA
  AND #$7F
  JSR Out
  INY
  PLA
  BPL @6
  LDA $DE
  CMP #254
  BEQ @9
  LDA #<ErrTxt
  LDX #>ErrTxt
  JSR OutStr
  JSR $FF3A
@9:
  LDA $76
  CMP #$FF
  BEQ @10
  LDA #<InTxt
  LDX #>InTxt
  JSR OutStr
  LDA $75
  LDX $76
  JSR PrDec
@10:
  JSR OutCr
  JMP ($E00A)
End;

{ invite ] : lignes numerotees rangees, les autres executees }
Procedure MainKeep; Assembler;
Asm
  LDA $24
  BEQ @1
  JSR OutCr
@1:
  JMP MainIn
End;

{ invite ] sans retour a la ligne (entree $D43F, utilisee par BASIC.SYSTEM
  apres ses commandes) }
Procedure MainIn; Assembler;
Asm
  LDA #$FF
  STA $75
  STA $76
  LDA #$DD
  STA $33
  JSR $FD6A
  JSR Crunch
  LDA #$FF
  STA $B8
  LDA #$01
  STA $B9
  LDA #$3A
  STA $01FF
  JSR $00B1
  BCC @Num
  LDA #$FF
  STA $B8
  LDA #$01
  STA $B9
  JMP ($E008)
@Num:
  JSR LinGet
  LDA $B8
  STA $62
  JSR StoreLine
  JMP MainKeep
End;

{ demarrage a chaud : pile remise a vide }
Procedure MainLoop; Assembler;
Asm
  LDX #$F8
  TXS
  LDA #0
  STA $01F9
  JMP MainKeep
End;

{ demarrage a froid ($E000) }
Const SeedTab : Array Of Byte = ('OS2Z');

Procedure BasCold; Assembler;
Asm
  CLD
  LDX #23
@1:
  LDA ChrGetCode,X
  STA $B1,X
  DEX
  BPL @1
  LDA #$4C
  STA $0A
  LDA #<QtyErr
  STA $0B
  LDA #>QtyErr
  STA $0C
  LDX #3
@2:
  LDA SeedTab,X
  STA $CA,X
  DEX
  BPL @2
  LDA #$01
  STA $67
  LDA #$08
  STA $68
  LDA #$00
  STA $73
  LDA #$C0
  STA $74
  LDA #1
  STA $F1
  LDA #0
  STA $F2
  STA $D8
  STA $56
  STA $F3
  STA $E4
  LDA #$20
  STA $E6
  LDA #$FF
  STA $32
  JSR Scratch
  JMP ($E00C)
End;

{ demarrage a chaud ($E003, Ctrl+C du moniteur) : si le BASIC n'a jamais
  ete initialise (amorce d'une disquette qui ne l'a pas fait), CHRGET n'est
  pas en place en $B1 : demarrage a froid a la place }
Procedure BasWarm; Assembler;
Asm
  LDA $B1
  CMP #$E6
  BEQ @1
  JMP BasCold
@1:
  JMP MainLoop
End;

{$ORG $E000}
Procedure BasEntry; Assembler;
Asm
  JMP BasCold
  JMP BasWarm
End;
{ vecteurs (sauts sans retour : ils ne comptent pas comme des appels
  pour la superposition des cadres) }
{$ORG $E006}
Const BasVecs : Array Of Word = (@ErrorMain, @ExecLoop, @MainKeep, @MainLoop);

{$ORG $FB1E}
{ PREAD : manette X -> Y (0..255) }
Procedure EPRead; Assembler;
Asm
  LDA $C070
  LDY #0
  NOP
  NOP
@1:
  LDA $C064,X
  BPL @2
  INY
  BNE @1
  DEY
@2:
End;

{ ==================================================================== }
{ Points d'entree d'Applesoft appeles par DOS 3.3 et ProDOS            }
{ ==================================================================== }
{ DOS 3.3 (vecteurs de sa page $9D56) et BASIC.SYSTEM de ProDOS appellent
  quelques sous-programmes d'Applesoft par leur adresse. Chacun a ici une
  entree au meme endroit, qui fait la meme chose avec le code de cette
  ROM (memes cellules de la page zero : CURLIN $75, ERRFLG $D8, ERRNUM
  $DE, LINNUM $50, LOWTR $9B, TXTPTR $B8, PRGEND $AF). }

{ RESTART ($D43C) : retour a la ligne si besoin, puis l'invite ] }
{$ORG $D43C}
Procedure ERestart; Assembler; Asm JMP MainKeep End;
{ $D43F : l'invite ] sans retour a la ligne }
{$ORG $D43F}
Procedure ERestart2; Assembler; Asm JMP MainIn End;

{ FIX.LINKS ($D4F2) : apres le LOAD d'un programme par le DOS, refait les
  liens des lignes (et PRGEND, VARTAB), efface les variables, invite ] }
{$ORG $D4F2}
Procedure EFixLinks; Assembler;
Asm
  JSR Relink
  JSR ClearVars
  JMP MainLoop
End;

{ FNDLIN ($D61A) : cherche la ligne LINNUM ($50) ; C = 1 trouvee, LOWTR
  ($9B) = son adresse (sinon celle de la ligne suivante) }
{$ORG $D61A}
Procedure EFndLin; Assembler;
Asm
  LDA $50
  STA $D0
  LDA $51
  STA $D1
  JSR FindLin
  LSR A
  LDA $58
  STA $9B
  LDA $59
  STA $9C
End;

{ SETPTRS ($D665) : variables effacees, TXTPTR au debut du programme,
  pile du 6502 remise a vide (l'adresse de retour est gardee) ; A = 0 }
{$ORG $D665}
Procedure ESetPtrs; Assembler;
Asm
  JSR ClearVars
  JSR TxtStart
  LDA #0
  STA $7A
  JMP StkReset
End;

{ NEWSTT ($D7D2) : execution a partir de TXTPTR (RUN de DOS 3.3 et de
  BASIC.SYSTEM) ; hors du tampon de saisie, le programme est en cours }
{$ORG $D7D2}
Procedure ENewStt; Assembler;
Asm
  LDA $B9
  CMP #$03
  BCC @1
  LDX $76
  INX
  BNE @1
  STX $76
@1:
  JMP ExecLoop
End;

{ TRACE : # et le numero de la ligne. Le JSR de '#' est en $D810, comme
  dans Applesoft : BASIC.SYSTEM reconnait a cette adresse de retour ($D812,
  deux niveaux sous sa routine de sortie) le passage d'une ligne a
  l'autre (il met TRCFLG $F2 a $A5 pour reprendre la main a chaque ligne,
  puis il relance l'instruction par $D820) }
{$ORG $D80E}
Procedure ETrace; Assembler;
Asm
  LDA #$23
  JSR Out
  LDA $75
  LDX $76
  JSR PrDec
  LDA #$20
  JMP Out
End;

{ $D820 : execute l'instruction dont A est le premier caractere }
{$ORG $D820}
Procedure EExecStm; Assembler; Asm JMP ExecStm End;

{ $D865 : erreur X du DOS. ONERR GOTO actif : saut a la ligne prevue ;
  sinon, A = 3 : arret comme STOP (BREAK IN ...) }
{$ORG $D865}
Procedure EDosErr; Assembler;
Asm
  STX $DE
  BIT $D8
  BPL @1
  JMP ($E006)
@1:
  CMP #3
  BNE @2
  JMP DoStop
@2:
End;

{ LINPRT ($ED24) : ecrit en decimal le nombre A (fort) X (faible) }
{$ORG $ED24}
Procedure ELinPrt; Assembler;
Asm
  STX $0D
  TAX
  LDA $0D
  JMP PrDec
End;

{ NORMAL ($F273) }
{$ORG $F273}
Procedure ENormal; Assembler; Asm JMP DoNormal End;

Begin
End.

{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CC64ROM)
  @description: C64ROM - ROM maison de l'emulateur C64 d'OS2-Zero : noyau
                (KERNAL), interpreteur BASIC compatible avec le BASIC V2
                et jeu de caracteres, ecrits en Pascal et compiles en
                code 6502 natif par OS2PC.
}

{ Compilation : OS2PC -Q -CC64ROM APPS\C64ROM.PAS C64ROM.BIN
  (option -asm : liste d'assemblage C64ROM.LST avec les adresses)

  Ce que contient l'image (45056 octets, dans cet ordre)
  ------------------------------------------------------
    0     8 Ko   noyau, vu en $E000-$FFFF
    8192  8 Ko   BASIC, banque 0, vu en $A000-$BFFF (boucle principale,
                 lignes, GOTO, GOSUB, IF, LIST, RUN, mots-cles)
    16384 4 Ko   jeu de caracteres, vu en $D000-$DFFF par le VIC-II
                 (majuscules et graphismes, puis minuscules ; chaque
                 moitie est suivie de sa version en video inverse)
    20480 8 Ko   banque 1 du BASIC : calcul en virgule flottante
    28672 8 Ko   banque 2 : memoire, variables, tableaux, chaines,
                 evaluateur des expressions et fonctions
    36864 8 Ko   banque 3 : FOR, NEXT, DIM, PRINT, INPUT, GET, READ,
                 DEF FN, fichiers (OPEN, CLOSE, CMD, LOAD, SAVE,
                 VERIFY), SYS
  Les banques 0 a 3 sont vues tour a tour en $A000-$BFFF, selon le
  registre $DF0E de l'emulateur.

  La machine que voit un programme
  --------------------------------
  Les programmes du C64 n'appellent la ROM que par des adresses
  connues : la table de saut du noyau ($FF81-$FFF3 : CINT, IOINIT,
  RAMTAS, RESTOR, VECTOR, SETMSG, SCNKEY, READST, SETLFS, SETNAM, OPEN,
  CLOSE, CHKIN, CHKOUT, CLRCHN, CHRIN, CHROUT, LOAD, SAVE, SETTIM,
  RDTIM, STOP, GETIN, CLALL, UDTIM, SCREEN, PLOT, IOBASE...), les
  vecteurs du 6510 ($FFFA-$FFFF), les vecteurs en memoire vive ($0300-
  $0333 : CINV $0314, CBINV $0316, NMINV $0318, IOPEN... ILOAD, ISAVE),
  et quelques points d'entree tres utilises ($EA31 et $EA81 dans les
  interruptions, $E544 effacer l'ecran, $E566 curseur en haut, $E50C
  et $E56C positionner le curseur, $E716 afficher un caractere, $FCE2
  redemarrage, $FE66 demarrage a chaud, $A474 READY., $AB1E afficher
  une chaine, $BDCD afficher un entier, $B7F7 et $B79E lire un
  parametre...). La ROM maison place a ces adresses (directive Org)
  un saut vers sa propre routine ; tout le reste est libre.

  Les variables du systeme sont aux memes adresses que sur la machine
  d'origine (page zero et pages 2-3), puisque les programmes les lisent
  et les ecrivent : pointeurs du BASIC ($2B-$38 : debut du programme,
  des variables, des tableaux, des chaines, haut de la memoire), ligne
  courante ($39), TXTPTR ($7A-$7B ; la routine CHRGET n'est pas
  recopiee en page zero : $73-$79 et $7C-$8A servent aux cadres),
  accumulateurs du calcul ($61-$6E), germe de RND ($8B), STATUS ($90),
  touche STOP ($91), horloge ($A0-$A2), nom de fichier ($B7-$BC),
  editeur d'ecran ($C5-$F4 : touches, curseur, mode guillemets, table
  des lignes logiques $D9-$F2), tampon du clavier ($0277), couleur
  ($0286), repetition des touches ($028A-$028C), majuscules ($0291)...
  Le format du programme BASIC (lignes chainees a partir de $0801,
  mots-cles en jetons $80-$CB et $FF), celui des variables (7 octets :
  nom, puis reel de 5 octets, entier ou descripteur de chaine) et
  celui des tableaux sont ceux du BASIC V2 : un programme sauve par
  l'une ou l'autre ROM se recharge dans l'autre.

  Les reels sont au format de 5 octets du BASIC V2 (exposant biaise de
  129, mantisse de 32 bits dont le bit de poids fort porte le signe) ;
  les quatre operations, la normalisation, les conversions et la
  comparaison sont ecrites en assembleur 6502 (blocs Asm), le reste
  (conversions en texte et depuis le texte, SQR, LOG, EXP, SIN, COS,
  TAN, ATN, puissance, RND) en Pascal avec nos propres developpements
  en serie.

  L'interpreteur BASIC
  --------------------
  Le langage est celui du BASIC V2 : END FOR NEXT DATA INPUT# INPUT DIM
  READ LET GOTO RUN IF RESTORE GOSUB RETURN REM STOP ON WAIT LOAD SAVE
  VERIFY DEF POKE PRINT# PRINT CONT LIST CLR CMD SYS OPEN CLOSE GET
  GET# NEW, TAB( SPC( FN NOT STEP TO THEN, les operateurs + - * / ^
  AND OR > = <, les fonctions SGN INT ABS USR FRE POS SQR RND LOG EXP
  COS SIN TAN ATN PEEK LEN STR$ VAL ASC CHR$ LEFT$ RIGHT$ MID$, les
  variables reelles, entieres (%) et chaines ($), les tableaux a
  plusieurs dimensions, PI, TI, TI$ et ST. L'evaluation des expressions
  n'est pas recursive (le compilateur refuse la recursion) : une pile
  d'operateurs et une pile de valeurs (priorites du BASIC V2 : ^, moins
  unaire, * /, + -, comparaisons, NOT, AND, OR) ; les appels de fonction,
  les indices de tableaux et les FN y sont des marques de la pile. FOR
  et GOSUB empilent leurs cadres dans la page 1, sous la pile du 6510.
  Les chaines sont rangees du haut de la memoire vers le bas ; le
  ramasse-miettes les recompacte quand la place manque.

  Le noyau
  --------
  Editeur d'ecran plein ecran (lignes logiques de 80 caracteres, mode
  guillemets, mode insertion, couleurs, video inverse, majuscules et
  minuscules), clavier lu dans la matrice du CIA 1 a chaque interruption
  (60 par seconde : horloge, curseur clignotant, touche STOP), tables
  des fichiers ouverts (10 au plus), clavier (0), ecran (3), lecteur de
  disquette (8 et 9 ; aussi 1, le magnetophone, pour LOAD "NOM") et
  imprimante (4). Les peripheriques 1, 4, 8 et 9 passent par
  l'interface de l'hote de l'emulateur ($DF00-$DF0F, voir C64.PAS) :
  le lecteur 8 est le repertoire C:\C64 d'OS2-Zero (ou une image .D64
  montee), LOAD "$",8 en donne le catalogue comme un vrai lecteur.

  Les extensions de l'emulateur
  -----------------------------
  La ROM maison a besoin de deux choses que la machine d'origine n'a
  pas, et que l'emulateur ne donne qu'a elle : une page de memoire vive
  privee en $DE00-$DEFF (zone d'entree-sortie 1, vide sur la machine
  d'origine : piles de l'evaluateur, variables du Pascal) et un registre
  de banque en $DF0E qui choisit la banque du BASIC vue en $A000-$BFFF.
  Le compilateur genere lui-meme les relais des appels d'une banque a
  l'autre (dans le noyau, toujours visible) : un relais de 5 octets par
  routine appelee d'une autre banque (LDY #n ; JMP _BANQUES), et un
  aiguillage commun qui change de banque, appelle la routine et remet
  la banque de l'appelant (A et X passent dans les deux sens).

  Le compilateur
  --------------
  Le moteur -CC64ROM d'OS2PC (moteur M6) compile ce sous-ensemble de
  Pascal en code 6502 : segments de ROM (Segment), memoire vive (Pool),
  variables a adresse fixe (Absolute), routines a adresse fixe (Org),
  assembleur 6502 en ligne (Asm), banques (Segment ... Bank n). Pas de
  pile de donnees : les cadres des routines sont en page zero,
  superposes selon le graphe des appels ; le premier parametre arrive
  dans A (et X). La directive Static met les parametres et variables
  d'une routine hors de la page zero (en $DExx/$DFxx) : la page zero ne
  suffit pas a tout l'interpreteur. NoReturn marque une routine qui ne
  revient jamais (erreurs du BASIC : la pile est remise en place) ; la
  recursion etant refusee, les chemins d'erreur ne comptent pas comme
  des appels. Dans un bloc Asm, CALLS p1, p2 declare les routines
  appelees par un vecteur ou une table (pour le graphe des appels).

  Aucun octet de la ROM d'origine n'est repris : le code, les messages
  de demarrage et le dessin des caracteres sont propres a OS2-Zero. }

Program C64Rom;

Segment Kernal = $E000..$FFFF;
Segment Basic = $A000..$BFFF Bank 0;
Segment Chars = $D000..$DFFF;
Segment Basic2 = $A000..$BFFF Bank 1;
Segment Basic3 = $A000..$BFFF Bank 2;
Segment Basic4 = $A000..$BFFF Bank 3;

{ memoire vive : registres du runtime, cadres en page zero, globales }
Pool ZRt = $A3..$AA;
Pool ZA = $03..$13;
Pool ZB = $16..$21;
Pool ZC = $3B..$60;
Pool ZD = $AB..$AD;
Pool ZE = $B0..$B6;
Pool ZF = $73..$79;
Pool ZG = $7C..$8A;
Pool Priv = $DE00..$DEFF;
Pool Priv2 = $DF10..$DFFC;

Const
  { registre de banque et sa copie (relais des appels entre banques) }
  BANKREG = $DF0E;
  BANKSHADOW = $9F;
  BANKVEC = $DFFD;      { 3 octets : vecteur des appels entre banques }

  { interface de l'hote ($DF00-$DF0F) }
  HD_CMD = $DF00; HD_RES = $DF01; HD_ADDR = $DF02; HD_END = $DF04;
  HD_SA = $DF06; HD_DEV = $DF07; HD_FNLEN = $DF08; HD_FNADR = $DF09;
  HD_LFN = $DF0B; HD_DATA = $DF0C; HD_ST = $DF0D;
  HC_LOAD = 1; HC_VERIFY = 2; HC_SAVE = 3; HC_OPEN = 4; HC_CLOSE = 5;
  HC_CHKIN = 6; HC_CHKOUT = 7; HC_CLRCHN = 8;

  { erreurs du noyau }
  KE_TOOMANY = 1; KE_FILEOPEN = 2; KE_NOTOPEN = 3; KE_NOTFOUND = 4;
  KE_NODEVICE = 5; KE_NOTINPUT = 6; KE_NOTOUTPUT = 7; KE_NONAME = 8;
  KE_ILLDEV = 9;

  { couleurs }
  COL_BLUE = 6; COL_LTBLUE = 14;

  { jetons du BASIC V2 }
  TK_END = $80; TK_FOR = $81; TK_NEXT = $82; TK_DATA = $83; TK_INPUTN = $84;
  TK_INPUT = $85; TK_DIM = $86; TK_READ = $87; TK_LET = $88; TK_GOTO = $89;
  TK_RUN = $8A; TK_IF = $8B; TK_RESTORE = $8C; TK_GOSUB = $8D;
  TK_RETURN = $8E; TK_REM = $8F; TK_STOP = $90; TK_ON = $91; TK_WAIT = $92;
  TK_LOAD = $93; TK_SAVE = $94; TK_VERIFY = $95; TK_DEF = $96; TK_POKE = $97;
  TK_PRINTN = $98; TK_PRINT = $99; TK_CONT = $9A; TK_LIST = $9B; TK_CLR = $9C;
  TK_CMD = $9D; TK_SYS = $9E; TK_OPEN = $9F; TK_CLOSE = $A0; TK_GET = $A1;
  TK_NEW = $A2; TK_TAB = $A3; TK_TO = $A4; TK_FN = $A5; TK_SPC = $A6;
  TK_THEN = $A7; TK_NOT = $A8; TK_STEP = $A9; TK_PLUS = $AA; TK_MINUS = $AB;
  TK_MUL = $AC; TK_DIV = $AD; TK_POW = $AE; TK_AND = $AF; TK_OR = $B0;
  TK_GT = $B1; TK_EQ = $B2; TK_LT = $B3; TK_SGN = $B4; TK_INT = $B5;
  TK_ABS = $B6; TK_USR = $B7; TK_FRE = $B8; TK_POS = $B9; TK_SQR = $BA;
  TK_RND = $BB; TK_LOG = $BC; TK_EXP = $BD; TK_COS = $BE; TK_SIN = $BF;
  TK_TAN = $C0; TK_ATN = $C1; TK_PEEK = $C2; TK_LEN = $C3; TK_STRS = $C4;
  TK_VAL = $C5; TK_ASC = $C6; TK_CHRS = $C7; TK_LEFTS = $C8;
  TK_RIGHTS = $C9; TK_MIDS = $CA; TK_GO = $CB; TK_PI = $FF;

  { erreurs du BASIC (rang dans la table des messages) }
  BE_TOOMANY = 1; BE_FILEOPEN = 2; BE_NOTOPEN = 3; BE_NOTFOUND = 4;
  BE_NODEVICE = 5; BE_NOTINPUT = 6; BE_NOTOUTPUT = 7; BE_NONAME = 8;
  BE_ILLDEV = 9; BE_NEXT = 10; BE_SYNTAX = 11; BE_RETURN = 12;
  BE_DATA = 13; BE_QUANT = 14; BE_OVERFLOW = 15; BE_MEMORY = 16;
  BE_UNDEF = 17; BE_SUBSCR = 18; BE_REDIM = 19; BE_DIVZERO = 20;
  BE_DIRECT = 21; BE_TYPE = 22; BE_LONG = 23; BE_FILEDATA = 24;
  BE_COMPLEX = 25; BE_CONT = 26; BE_UNDEFFN = 27; BE_VERIFY = 28;
  BE_LOAD = 29; BE_BREAK = 30;

{ ==================================================================== }
{ Variables du systeme (adresses de la machine d'origine)               }
{ ==================================================================== }

Var
  CpuDdr : Byte Absolute $00;
  CpuPort : Byte Absolute $01;
  Linnum : Word Absolute $14;
  TxtTab : Word Absolute $2B;
  VarTab : Word Absolute $2D;
  AryTab : Word Absolute $2F;
  StrEnd : Word Absolute $31;
  FreTop : Word Absolute $33;
  FreSpc : Word Absolute $35;
  MemSiz : Word Absolute $37;
  CurLin : Word Absolute $39;
  TxtPtr : Word Absolute $7A;
  RndSeed : Array[0..4] Of Byte Absolute $8B;
  Status : Byte Absolute $90;
  StKey : Byte Absolute $91;
  Verck : Byte Absolute $93;
  Ldtnd : Byte Absolute $98;
  Dfltn : Byte Absolute $99;
  Dflto : Byte Absolute $9A;
  Msgflg : Byte Absolute $9D;
  KTmp : Byte Absolute $9E;
  BankSh : Byte Absolute $9F;
  Jiffy : Array[0..2] Of Byte Absolute $A0;
  Eal : Word Absolute $AE;
  Fnlen : Byte Absolute $B7;
  La : Byte Absolute $B8;
  Sa : Byte Absolute $B9;
  Fa : Byte Absolute $BA;
  Fnadr : Word Absolute $BB;
  Stal : Word Absolute $C1;
  Memuss : Word Absolute $C3;
  Lstx : Byte Absolute $C5;
  Ndx : Byte Absolute $C6;
  Rvs : Byte Absolute $C7;
  Indx : Byte Absolute $C8;
  Lxsp : Byte Absolute $C9;
  Lysp : Byte Absolute $CA;
  Sfdx : Byte Absolute $CB;
  Blnsw : Byte Absolute $CC;
  Blnct : Byte Absolute $CD;
  Gdbln : Byte Absolute $CE;
  Blnon : Byte Absolute $CF;
  Crsw : Byte Absolute $D0;
  Pnt : Word Absolute $D1;
  Pntr : Byte Absolute $D3;
  Qtsw : Byte Absolute $D4;
  Lnmx : Byte Absolute $D5;
  Tblx : Byte Absolute $D6;
  DataB : Byte Absolute $D7;
  Insrt : Byte Absolute $D8;
  Ldtb1 : Array[0..25] Of Byte Absolute $D9;
  User : Word Absolute $F3;
  Lat : Array[0..9] Of Byte Absolute $0259;
  Fat : Array[0..9] Of Byte Absolute $0263;
  Sat : Array[0..9] Of Byte Absolute $026D;
  Keyd : Array[0..9] Of Byte Absolute $0277;
  MemStrK : Word Absolute $0281;
  MemSizK : Word Absolute $0283;
  Color : Byte Absolute $0286;
  Gdcol : Byte Absolute $0287;
  Hibase : Byte Absolute $0288;
  Xmax : Byte Absolute $0289;
  Rptflg : Byte Absolute $028A;
  Kount : Byte Absolute $028B;
  Delay : Byte Absolute $028C;
  Shflag : Byte Absolute $028D;
  Lstshf : Byte Absolute $028E;
  Keylog : Word Absolute $028F;
  Mode : Byte Absolute $0291;
  Autodn : Byte Absolute $0292;
  PalNts : Byte Absolute $02A6;
  VecRam : Array[0..19] Of Word Absolute $0300;
  Cinv : Word Absolute $0314;
  Cbinv : Word Absolute $0316;
  Nminv : Word Absolute $0318;
  ILoad : Word Absolute $0330;
  ISave : Word Absolute $0332;

  { accumulateurs du calcul (asm) }
  FacExp : Byte Absolute $61;
  FacSgn : Byte Absolute $66;
  ArgExp : Byte Absolute $69;
  ArgSgn : Byte Absolute $6E;

  { variables privees du noyau (page $DE) }
  KRow, KCol, KTab : Byte;
  KBlinkSave : Byte;
  KInStart : Byte;          { colonne du debut de la saisie }
  KInRow : Byte;            { ligne (physique) du debut de la saisie }
  KInEnd : Byte;
  KInPos : Byte;
  KInQuote : Byte;
  KLine : Word;             { ligne logique lue par KbdIn }

{ ==================================================================== }
{ NOYAU ($E000-$FFFF)                                                   }
{ ==================================================================== }

Segment Kernal;

Const
  { debut de chaque ligne de l'ecran (40 colonnes) }
  RowOfs : Array[0..25] Of Word = (
    0, 40, 80, 120, 160, 200, 240, 280, 320, 360, 400, 440, 480, 520, 560,
    600, 640, 680, 720, 760, 800, 840, 880, 920, 960, 1000);

  { codes de couleur de PETSCII, par couleur }
  ColCodes : Array[0..15] Of Byte = (
    144, 5, 28, 159, 156, 30, 31, 158, 129, 149, 150, 151, 152, 153, 154, 155);

  { registres du VIC-II au demarrage ($D000-$D02E) }
  VicInit : Array[0..46] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, $1B, 0, 0, 0, 0, $C8, 0, $14, $0F, 0, 0, 0, 0, 0, 0,
    COL_LTBLUE, COL_BLUE, 1, 2, 3, 1, 2, 1, 2, 3, 4, 5, 6, 7, 12);

  { clavier : caractere de chaque touche de la matrice (colonne * 8 +
    ligne), sans modificateur, avec Maj, avec C= et avec Ctrl ($FF :
    aucun) }
  KeyStd : Array[0..63] Of Byte = (
    $14, $0D, $1D, $88, $85, $86, $87, $11,
    $33, $57, $41, $34, $5A, $53, $45, $FF,
    $35, $52, $44, $36, $43, $46, $54, $58,
    $37, $59, $47, $38, $42, $48, $55, $56,
    $39, $49, $4A, $30, $4D, $4B, $4F, $4E,
    $2B, $50, $4C, $2D, $2E, $3A, $40, $2C,
    $5C, $2A, $3B, $13, $FF, $3D, $5E, $2F,
    $31, $5F, $FF, $32, $20, $FF, $51, $03);
  KeyShf : Array[0..63] Of Byte = (
    $94, $8D, $9D, $8C, $89, $8A, $8B, $91,
    $23, $D7, $C1, $24, $DA, $D3, $C5, $FF,
    $25, $D2, $C4, $26, $C3, $C6, $D4, $D8,
    $27, $D9, $C7, $28, $C2, $C8, $D5, $D6,
    $29, $C9, $CA, $30, $CD, $CB, $CF, $CE,
    $DB, $D0, $CC, $DD, $3E, $5B, $BA, $3C,
    $A9, $C0, $5D, $93, $FF, $3D, $DE, $3F,
    $21, $5F, $FF, $22, $A0, $FF, $D1, $83);
  KeyCbm : Array[0..63] Of Byte = (
    $94, $8D, $9D, $8C, $89, $8A, $8B, $91,
    $96, $B3, $B0, $97, $AD, $AE, $B1, $FF,
    $98, $B2, $AC, $99, $BC, $BB, $A3, $BD,
    $9A, $B7, $A5, $9B, $BF, $B4, $B8, $BE,
    $29, $A2, $B5, $30, $A7, $A1, $B9, $AA,
    $A6, $AF, $B6, $DC, $3E, $5B, $A4, $3C,
    $A8, $DF, $5D, $93, $FF, $3D, $DE, $3F,
    $81, $5F, $FF, $95, $A0, $FF, $AB, $83);
  KeyCtl : Array[0..63] Of Byte = (
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $1C, $17, $01, $9F, $1A, $13, $05, $FF,
    $9C, $12, $04, $1E, $03, $06, $14, $18,
    $1F, $19, $07, $9E, $02, $08, $15, $16,
    $12, $09, $0A, $92, $0D, $0B, $0F, $0E,
    $FF, $10, $0C, $FF, $FF, $1B, $00, $FF,
    $1C, $FF, $1D, $FF, $FF, $1F, $1E, $FF,
    $90, $06, $FF, $05, $FF, $FF, $11, $FF);

  { touches de RUN (Maj + RUN/STOP) }
  RunKeys : Array[0..8] Of Byte = ($4C, $CF, $0D, $52, $D5, $0D, 0, 0, 0);

{ --- copie et remplissage de memoire (assembleur) --- }

Procedure MemMove(Src, Dst, Len : Word); Assembler;
Asm
  STA $22
  STX $23
  LDA Dst
  STA $24
  LDA Dst+1
  STA $25
  LDA Len
  ORA Len+1
  BEQ @done
  LDA $25
  CMP $23
  BCC @fwd
  BNE @bwd
  LDA $24
  CMP $22
  BCC @fwd
  BEQ @done
@bwd:
  CLC
  LDA $23
  ADC Len+1
  STA $23
  CLC
  LDA $25
  ADC Len+1
  STA $25
  LDY Len
  BEQ @bpage
@b1:
  DEY
  LDA ($22),Y
  STA ($24),Y
  CPY #0
  BNE @b1
@bpage:
  LDX Len+1
  BEQ @done
@b2:
  DEC $23
  DEC $25
@b3:
  DEY
  LDA ($22),Y
  STA ($24),Y
  CPY #0
  BNE @b3
  DEX
  BNE @b2
  RTS
@fwd:
  LDY #0
  LDX Len+1
  BEQ @fpart
@f1:
  LDA ($22),Y
  STA ($24),Y
  INY
  BNE @f1
  INC $23
  INC $25
  DEX
  BNE @f1
@fpart:
  LDX Len
  BEQ @done
@f2:
  LDA ($22),Y
  STA ($24),Y
  INY
  DEX
  BNE @f2
@done:
  RTS
End;

Procedure MemFill(Dst, Len : Word; V : Byte); Assembler;
Asm
  STA $24
  STX $25
  LDA V
  LDX Len+1
  BEQ @part
  LDY #0
@p:
  STA ($24),Y
  INY
  BNE @p
  INC $25
  DEX
  BNE @p
@part:
  LDY Len
  BEQ @done
@q:
  DEY
  STA ($24),Y
  BNE @q
@done:
  RTS
End;

{ --- editeur d'ecran --- }

Function ScrBase : Word;
Begin
  ScrBase := Word(Hibase) Shl 8;
End;

{ premiere ligne physique de la ligne logique qui contient R }
Function LineStart(R : Byte) : Byte;
Begin
  While (R > 0) And ((Ldtb1[R] And $80) = 0) Do Dec(R);
  LineStart := R;
End;

{ curseur en ligne physique Row, colonne physique Col }
Procedure CurSet(Row, Col : Byte);
Var S : Byte;
Begin
  Tblx := Row;
  S := LineStart(Row);
  Pnt := ScrBase + RowOfs[S];
  User := $D800 + RowOfs[S];
  If Row <> S Then Pntr := Col + 40 Else Pntr := Col;
  Lnmx := 39;
  If S < 24 Then
    If (Ldtb1[S + 1] And $80) = 0 Then Lnmx := 79;
End;

Function PhysCol : Byte;
Begin
  If Pntr >= 40 Then PhysCol := Pntr - 40 Else PhysCol := Pntr;
End;

Procedure InitLinks;
Var I : Byte;
Begin
  For I := 0 To 24 Do Ldtb1[I] := $80 Or (Hibase + Hi(RowOfs[I]));
End;

Procedure ClrScr;
Begin
  MemFill(ScrBase, 1000, 32);
  MemFill($D800, 1000, Color);
  InitLinks;
  CurSet(0, 0);
End;

{ fait monter l'ecran d'une ligne logique ; rend le nombre de lignes
  physiques montees }
Function ScrollUp : Byte;
Var B : Word; N, I : Byte;
Begin
  N := 0;
  Repeat
    B := ScrBase;
    MemMove(B + 40, B, 960);
    MemMove($D828, $D800, 960);
    MemFill(B + 960, 40, 32);
    MemFill($DBC0, 40, Color);
    For I := 0 To 23 Do Ldtb1[I] := Ldtb1[I + 1];
    Ldtb1[24] := $80 Or (Hibase + 3);
    Ldtb1[0] := Ldtb1[0] Or $80;
    If KInRow > 0 Then Dec(KInRow);
    Inc(N);
  Until (Ldtb1[1] And $80) <> 0;
  { Ctrl ralentit le defilement }
  Mem[$DC00] := $7F;
  If (Mem[$DC01] And 4) = 0 Then
    For I := 0 To 200 Do B := Mem[$D012];
  ScrollUp := N;
End;

{ insere une ligne physique vide sous la ligne R, qui devient la suite
  de R }
Procedure LinkBelow(R : Byte);
Var B : Word; I : Byte;
Begin
  B := ScrBase;
  If R < 23 Then
  Begin
    MemMove(B + RowOfs[R + 1], B + RowOfs[R + 2], RowOfs[23 - R]);
    MemMove($D800 + RowOfs[R + 1], $D800 + RowOfs[R + 2], RowOfs[23 - R]);
    For I := 24 DownTo R + 2 Do Ldtb1[I] := Ldtb1[I - 1];
  End;
  MemFill(B + RowOfs[R + 1], 40, 32);
  MemFill($D800 + RowOfs[R + 1], 40, Color);
  Ldtb1[R + 1] := Ldtb1[R + 1] And $7F;
End;

{ la ligne logique du curseur passe a 80 colonnes }
Procedure ExtendLine;
Var R, C : Byte;
Begin
  R := LineStart(Tblx);
  C := Pntr;
  If R = 24 Then R := 24 - ScrollUp;
  LinkBelow(R);
  CurSet(R, 0);
  Pntr := C;
  If C >= 40 Then Tblx := R + 1;
End;

{ debut de la ligne logique suivante }
Procedure NewLine;
Var R : Byte;
Begin
  R := LineStart(Tblx) + 1;
  If Lnmx = 79 Then Inc(R);
  If R >= 25 Then R := 25 - ScrollUp;
  CurSet(R, 0);
End;

Procedure CurDown;
Var R, C : Byte;
Begin
  C := PhysCol;
  R := Tblx + 1;
  If R >= 25 Then R := 25 - ScrollUp;
  CurSet(R, C);
End;

Procedure PutScr(C : Byte);
Begin
  Mem[Pnt + Pntr] := C;
  Mem[User + Pntr] := Color;
End;

Procedure AdvCursor;
Begin
  Inc(Pntr);
  If Pntr = 40 Then
  Begin
    If Lnmx = 39 Then ExtendLine Else Inc(Tblx);
  End
  Else If Pntr >= 80 Then NewLine;
End;

Function PetToScr(C : Byte) : Byte;
Begin
  If C < $40 Then PetToScr := C
  Else If C < $60 Then PetToScr := C - $40
  Else If C < $80 Then PetToScr := C - $20
  Else If C < $C0 Then PetToScr := C - $40
  Else If C = $FF Then PetToScr := $5E
  Else PetToScr := C - $80;
End;

{ caractere de controle montre en video inverse (mode guillemets) }
Procedure PutCtl(C : Byte);
Begin
  If C < $20 Then PutScr(C Or $80) Else PutScr((C - $40) Or $80);
  If Insrt > 0 Then Dec(Insrt);
  AdvCursor;
End;

Procedure DelChar;
Var A : Word; N : Byte;
Begin
  If Pntr = 0 Then Exit;
  A := Pnt + Pntr;
  N := Lnmx - Pntr + 1;
  MemMove(A, A - 1, N);
  MemMove(User + Pntr, User + Pntr - 1, N);
  Mem[Pnt + Lnmx] := 32;
  Mem[User + Lnmx] := Color;
  Dec(Pntr);
  If Pntr = 39 Then Dec(Tblx);
End;

Procedure InsChar;
Var A : Word; N : Byte;
Begin
  If Mem[Pnt + Lnmx] <> 32 Then
  Begin
    If Lnmx = 79 Then Exit;
    ExtendLine;
  End;
  A := Pnt + Pntr;
  N := Lnmx - Pntr;
  MemMove(A, A + 1, N);
  MemMove(User + Pntr, User + Pntr + 1, N);
  Mem[A] := 32;
  Mem[User + Pntr] := Color;
  If Insrt < 255 Then Inc(Insrt);
End;

{ sortie d'un caractere a l'ecran (codes de controle de PETSCII) }
Procedure ScrOut(C : Byte);
Var I, T : Byte;
Begin
  If (C = 13) Or (C = 141) Then
  Begin
    NewLine;
    Qtsw := 0; Insrt := 0; Rvs := 0;
    Exit;
  End;
  T := C And $7F;
  If T < $20 Then
  Begin
    { caractere de controle }
    If Insrt > 0 Then Begin PutCtl(C); Exit; End;
    If (Qtsw <> 0) And (C <> 20) And (C <> 148) Then Begin PutCtl(C); Exit; End;
    For I := 0 To 15 Do
      If ColCodes[I] = C Then
      Begin
        Color := I;
        Exit;
      End;
    Case C Of
      17 : CurDown;
      145 : If Tblx > 0 Then CurSet(Tblx - 1, PhysCol);
      29 :
      Begin
        I := PhysCol + 1;
        If I = 40 Then
        Begin
          CurDown;
          CurSet(Tblx, 0);
        End
        Else CurSet(Tblx, I);
      End;
      157 :
      Begin
        I := PhysCol;
        If I > 0 Then CurSet(Tblx, I - 1)
        Else If Tblx > 0 Then CurSet(Tblx - 1, 39);
      End;
      19 : CurSet(0, 0);
      147 : ClrScr;
      20 : DelChar;
      148 : InsChar;
      18 : Rvs := 1;
      146 : Rvs := 0;
      14 : Mem[$D018] := Mem[$D018] Or 2;
      142 : Mem[$D018] := Mem[$D018] And $FD;
      8 : Mode := $80;
      9 : Mode := 0;
    End;
    Exit;
  End;
  If C = 34 Then Qtsw := Qtsw Xor 1;
  T := PetToScr(C);
  If Rvs <> 0 Then T := T Or $80;
  PutScr(T);
  If Insrt > 0 Then Dec(Insrt);
  AdvCursor;
End;

Procedure KPrint(S : Word);
Var I, N : Byte;
Begin
  N := Mem[S];
  For I := 1 To N Do ScrOut(Mem[S + I]);
End;

{ --- clavier --- }

Procedure ScanKey;
Var Col, Bits, Row, K, Key, Ch, Msk : Byte;
Begin
  Shflag := 0;
  Key := 64;
  Mem[$DC00] := 0;
  If Mem[$DC01] <> $FF Then
  Begin
    K := 0;
    Msk := $FE;
    For Col := 0 To 7 Do
    Begin
      Mem[$DC00] := Msk;
      Bits := Mem[$DC01];
      For Row := 0 To 7 Do
      Begin
        If (Bits And 1) = 0 Then
        Begin
          Case K Of
            15, 52 : Shflag := Shflag Or 1;
            61 : Shflag := Shflag Or 2;
            58 : Shflag := Shflag Or 4;
          Else
            Key := K;
          End;
        End;
        Bits := Bits Shr 1;
        Inc(K);
      End;
      Msk := (Msk Shl 1) Or 1;
    End;
  End;
  Mem[$DC00] := $7F;
  Sfdx := Key;
  If (Shflag And 3) = 3 Then
    If ((Lstshf And 3) <> 3) And (Mode = 0) Then Mem[$D018] := Mem[$D018] Xor 2;
  Lstshf := Shflag;
  If Key = 64 Then
  Begin
    Lstx := 64;
    Exit;
  End;
  If (Shflag And 4) <> 0 Then Ch := KeyCtl[Key]
  Else If (Shflag And 2) <> 0 Then Ch := KeyCbm[Key]
  Else If (Shflag And 1) <> 0 Then Ch := KeyShf[Key]
  Else Ch := KeyStd[Key];
  If Key = Lstx Then
  Begin
    If (Rptflg And $40) <> 0 Then Exit;
    If (Rptflg And $80) = 0 Then
      If Not (Ch In [17, 145, 29, 157, 20, 148, 32]) Then Exit;
    If Delay <> 0 Then Begin Dec(Delay); Exit; End;
    If Kount <> 0 Then Begin Dec(Kount); Exit; End;
    Kount := 4;
  End
  Else
  Begin
    Lstx := Key;
    Delay := 16;
    Kount := 4;
  End;
  If Ch = $FF Then Exit;
  If Ndx < Xmax Then
  Begin
    Keyd[Ndx] := Ch;
    Inc(Ndx);
  End;
End;

Procedure UdTim;
Begin
  Inc(Jiffy[2]);
  If Jiffy[2] = 0 Then
  Begin
    Inc(Jiffy[1]);
    If Jiffy[1] = 0 Then Inc(Jiffy[0]);
  End;
  If Jiffy[0] = $4F Then
    If Jiffy[1] = $1A Then
      If Jiffy[2] = $01 Then
      Begin
        Jiffy[0] := 0; Jiffy[1] := 0; Jiffy[2] := 0;
      End;
  Mem[$DC00] := $7F;
  StKey := Mem[$DC01];
End;

{ travail de l'interruption de 60 Hz }
Procedure IrqWork; Interrupt;
Var A : Word;
Begin
  UdTim;
  If Blnsw = 0 Then
  Begin
    Dec(Blnct);
    If Blnct = 0 Then
    Begin
      Blnct := 20;
      A := Pnt + Pntr;
      If Blnon = 0 Then
      Begin
        Gdbln := Mem[A];
        Gdcol := Mem[User + Pntr];
        Mem[User + Pntr] := Color;
        Blnon := 1;
      End
      Else Blnon := 0;
      Mem[A] := Mem[A] Xor $80;
    End;
  End;
  ScanKey;
End;

Function GetKey : Byte;
Var I : Byte;
Begin
  Asm SEI End;
  GetKey := Keyd[0];
  For I := 0 To 8 Do Keyd[I] := Keyd[I + 1];
  If Ndx > 0 Then Dec(Ndx);
  Asm CLI End;
End;

Procedure CursorOff;
Begin
  Blnsw := 1;
  If Blnon <> 0 Then
  Begin
    Mem[Pnt + Pntr] := Gdbln;
    Mem[User + Pntr] := Gdcol;
    Blnon := 0;
  End;
End;

Function ScrToPet(S : Byte) : Byte;
Var T : Byte;
Begin
  T := S And $7F;
  If ((S And $80) <> 0) And (KInQuote <> 0) Then
  Begin
    If T < $20 Then Begin ScrToPet := T; Exit; End;
    If (T >= $40) And (T < $60) Then Begin ScrToPet := T + $40; Exit; End;
  End;
  If T < $20 Then T := T + $40
  Else If T < $40 Then T := T
  Else If T < $60 Then T := T + $80
  Else T := T + $40;
  If T = 34 Then KInQuote := KInQuote Xor 1;
  ScrToPet := T;
End;

{ lecture d'une ligne au clavier avec l'editeur plein ecran }
Function KbdIn : Byte;
Var C, R, I : Byte; E : Integer;
Begin
  If Crsw = 0 Then
  Begin
    KInRow := Tblx;
    KInStart := Pntr;
    Lxsp := Tblx;
    Lysp := Pntr;
    Repeat
      Blnct := 1;
      Blnsw := 0;
      While Ndx = 0 Do ;
      CursorOff;
      C := GetKey;
      If C = 131 Then
      Begin
        { Maj + RUN/STOP : LOAD puis RUN }
        Asm SEI End;
        For I := 0 To 5 Do Keyd[I] := RunKeys[I];
        Ndx := 6;
        Asm CLI End;
      End
      Else If C <> 13 Then ScrOut(C);
    Until C = 13;
    R := LineStart(Tblx);
    CurSet(Tblx, PhysCol);
    If R = LineStart(KInRow) Then KInPos := KInStart Else KInPos := 0;
    E := Lnmx;
    While (E >= KInPos) And (Mem[Pnt + E] = 32) Do Dec(E);
    KInEnd := E + 1;
    KInQuote := 0;
    KLine := Pnt;
    Crsw := 1;
  End;
  If KInPos < KInEnd Then
  Begin
    KbdIn := ScrToPet(Mem[KLine + KInPos]);
    Inc(KInPos);
    Exit;
  End;
  Crsw := 0;
  Qtsw := 0;
  Insrt := 0;
  NewLine;
  KbdIn := 13;
End;

{ --- fichiers et peripheriques --- }

Function FindLfn(L : Byte) : Byte;
Var I : Byte;
Begin
  FindLfn := $FF;
  If Ldtnd = 0 Then Exit;
  For I := 0 To Ldtnd - 1 Do
    If Lat[I] = L Then
    Begin
      FindLfn := I;
      Exit;
    End;
End;

Function IsHost(D : Byte) : Boolean;
Begin
  IsHost := (D = 1) Or (D = 4) Or ((D >= 8) And (D <= 11));
End;

Procedure HostFile;
Begin
  Mem[HD_FNLEN] := Fnlen;
  Mem[HD_FNADR] := Lo(Fnadr);
  Mem[HD_FNADR + 1] := Hi(Fnadr);
  Mem[HD_DEV] := Fa;
  Mem[HD_SA] := Sa;
  Mem[HD_LFN] := La;
End;

Function KOpen : Byte;
Var R : Byte;
Begin
  KOpen := 0;
  If FindLfn(La) <> $FF Then Begin KOpen := KE_FILEOPEN; Exit; End;
  If Ldtnd >= 10 Then Begin KOpen := KE_TOOMANY; Exit; End;
  Lat[Ldtnd] := La;
  Fat[Ldtnd] := Fa;
  Sat[Ldtnd] := Sa Or $60;
  Inc(Ldtnd);
  If IsHost(Fa) Then
  Begin
    { comme le KERNAL d'origine : ST remis a zero a l'ouverture }
    Status := 0;
    HostFile;
    Mem[HD_CMD] := HC_OPEN;
    R := Mem[HD_RES];
    If R <> 0 Then
    Begin
      Dec(Ldtnd);
      KOpen := R;
    End;
  End;
End;

Procedure KClose(L : Byte);
Var I : Byte;
Begin
  I := FindLfn(L);
  If I = $FF Then Exit;
  If IsHost(Fat[I]) Then
  Begin
    Mem[HD_LFN] := L;
    Mem[HD_CMD] := HC_CLOSE;
  End;
  Dec(Ldtnd);
  Lat[I] := Lat[Ldtnd];
  Fat[I] := Fat[Ldtnd];
  Sat[I] := Sat[Ldtnd];
End;

Procedure KClrChn;
Begin
  If IsHost(Dfltn) Or IsHost(Dflto) Then Mem[HD_CMD] := HC_CLRCHN;
  Dfltn := 0;
  Dflto := 3;
End;

Function KChkIn(L : Byte) : Byte;
Var I, D : Byte;
Begin
  KChkIn := 0;
  I := FindLfn(L);
  If I = $FF Then Begin KChkIn := KE_NOTOPEN; Exit; End;
  D := Fat[I];
  If D = 4 Then Begin KChkIn := KE_NOTINPUT; Exit; End;
  If IsHost(D) Then
  Begin
    { nouvel echange avec le lecteur : ST repart de zero }
    Status := 0;
    Mem[HD_LFN] := L;
    Mem[HD_CMD] := HC_CHKIN;
    D := Mem[HD_RES];
    If D <> 0 Then Begin KChkIn := D; Exit; End;
    D := Fat[I];
  End;
  Dfltn := D;
End;

Function KChkOut(L : Byte) : Byte;
Var I, D : Byte;
Begin
  KChkOut := 0;
  I := FindLfn(L);
  If I = $FF Then Begin KChkOut := KE_NOTOPEN; Exit; End;
  D := Fat[I];
  If D = 0 Then Begin KChkOut := KE_NOTOUTPUT; Exit; End;
  If IsHost(D) Then
  Begin
    { nouvel echange avec le lecteur : ST repart de zero }
    Status := 0;
    Mem[HD_LFN] := L;
    Mem[HD_CMD] := HC_CHKOUT;
    D := Mem[HD_RES];
    If D <> 0 Then Begin KChkOut := D; Exit; End;
    D := Fat[I];
  End;
  Dflto := D;
End;

Function KChrIn : Byte;
Begin
  If (Dfltn = 0) Or (Dfltn = 3) Then KChrIn := KbdIn
  Else
  Begin
    KChrIn := Mem[HD_DATA];
    Status := Status Or Mem[HD_ST];
  End;
End;

Procedure KChrOut(C : Byte);
Begin
  If Dflto = 3 Then ScrOut(C)
  Else If IsHost(Dflto) Then
  Begin
    Mem[HD_DATA] := C;
    Status := Status Or Mem[HD_ST];
  End;
End;

Function KGetIn : Byte;
Begin
  If Dfltn = 0 Then
  Begin
    If Ndx = 0 Then KGetIn := 0 Else KGetIn := GetKey;
  End
  Else KGetIn := KChrIn;
End;

Procedure PrintName;
Var I : Byte;
Begin
  If Fnlen = 0 Then Exit;
  For I := 0 To Fnlen - 1 Do ScrOut(Mem[Fnadr + I]);
End;

Function KLoad(V : Byte) : Byte;
Var R : Byte;
Begin
  KLoad := 0;
  Status := 0;
  Verck := V;
  If Not IsHost(Fa) Or (Fa = 4) Then Begin KLoad := KE_ILLDEV; Exit; End;
  If (Fnlen = 0) And (Fa >= 8) Then Begin KLoad := KE_NONAME; Exit; End;
  If (Msgflg And $80) <> 0 Then
  Begin
    NewLine;
    KPrint('SEARCHING FOR ');
    PrintName;
  End;
  HostFile;
  Mem[HD_ADDR] := Lo(Memuss);
  Mem[HD_ADDR + 1] := Hi(Memuss);
  If V = 0 Then Mem[HD_CMD] := HC_LOAD Else Mem[HD_CMD] := HC_VERIFY;
  R := Mem[HD_RES];
  If R <> 0 Then Begin KLoad := R; Exit; End;
  If (Msgflg And $80) <> 0 Then
  Begin
    NewLine;
    If V = 0 Then KPrint('LOADING') Else KPrint('VERIFYING');
  End;
  Eal := Mem[HD_ADDR] + Word(Mem[HD_ADDR + 1]) Shl 8;
  Status := Mem[HD_ST];
End;

Function KSave : Byte;
Begin
  KSave := 0;
  Status := 0;
  If Not IsHost(Fa) Or (Fa = 4) Then Begin KSave := KE_ILLDEV; Exit; End;
  If (Fnlen = 0) And (Fa >= 8) Then Begin KSave := KE_NONAME; Exit; End;
  If (Msgflg And $80) <> 0 Then
  Begin
    NewLine;
    KPrint('SAVING ');
    PrintName;
  End;
  HostFile;
  Mem[HD_ADDR] := Lo(Stal);
  Mem[HD_ADDR + 1] := Hi(Stal);
  Mem[HD_END] := Lo(Eal);
  Mem[HD_END + 1] := Hi(Eal);
  Mem[HD_CMD] := HC_SAVE;
  KSave := Mem[HD_RES];
End;

Procedure KPlotSet(Row : Byte);
Begin
  If Row > 24 Then Row := 24;
  If KCol > 39 Then KCol := 39;
  CurSet(Row, KCol);
End;

{ $E56C : le curseur suit Tblx et Pntr ecrits par le programme }
Procedure KPlotSync;
Begin
  KCol := Pntr;
  If KCol >= 40 Then KCol := KCol - 40;
  KPlotSet(Tblx);
End;

Procedure KCint;
Var I, M : Byte;
Begin
  For I := 0 To 46 Do Mem[$D000 + I] := VicInit[I];
  Hibase := 4;
  Color := COL_LTBLUE;
  Xmax := 10;
  Delay := 4;
  Kount := 6;
  Rptflg := 0;
  Mode := 0;
  Autodn := 0;
  Ndx := 0;
  Qtsw := 0;
  Insrt := 0;
  Rvs := 0;
  Crsw := 0;
  Blnsw := 1;
  Blnon := 0;
  Blnct := 20;
  Lstx := 64;
  Sfdx := 64;
  Keylog := $EB48;
  Dfltn := 0;
  Dflto := 3;
  ClrScr;
  { PAL (312 lignes) ou NTSC (263 lignes) }
  Repeat Until (Mem[$D011] And $80) <> 0;
  M := 0;
  While (Mem[$D011] And $80) <> 0 Do
    If Mem[$D012] > M Then M := Mem[$D012];
  If M > 8 Then
  Begin
    PalNts := 1;
    Mem[$DC04] := $25;
    Mem[$DC05] := $40;
  End
  Else
  Begin
    PalNts := 0;
    Mem[$DC04] := $95;
    Mem[$DC05] := $42;
  End;
  Mem[$DC0D] := $81;
  Mem[$DC0E] := $11;
End;

Procedure KIoInit;
Begin
  Mem[$DC0D] := $7F;
  Mem[$DD0D] := $7F;
  Mem[$DC00] := $7F;
  Mem[$DC0E] := 8;
  Mem[$DD0E] := 8;
  Mem[$DC0F] := 8;
  Mem[$DD0F] := 8;
  Mem[$DC03] := 0;
  Mem[$DD03] := 0;
  Mem[$DC02] := $FF;
  Mem[$D418] := 0;
  Mem[$DD00] := 7;
  Mem[$DD02] := $3F;
  CpuPort := $E7;
  CpuDdr := $2F;
  Mem[$D019] := $0F;
End;

Procedure KRamTas; Assembler;
Asm
  LDA #0
  TAY
@clr:
  STA $0002,Y
  STA $0200,Y
  STA $0300,Y
  INY
  BNE @clr
  LDA #$3C
  STA $B2
  LDA #$03
  STA $B3
  LDA #$00
  STA $0281
  STA $0283
  LDA #$08
  STA $0282
  LDA #$A0
  STA $0284
  LDA #$04
  STA $0288
  LDA #0
  STA $DF0E
  RTS
End;

{ --- points d'entree du noyau (assembleur : registres du 6510) --- }

{ CHROUT : A = caractere ; A, X et Y sont gardes }
Procedure BsoutW; Assembler;
Asm
  PHA
  TXA
  PHA
  TYA
  PHA
  TSX
  LDA $0103,X
  JSR KChrOut
  PLA
  TAY
  PLA
  TAX
  PLA
  CLC
End;

{ CHRIN : rend A ; X et Y sont gardes }
Procedure BasinW; Assembler;
Asm
  TXA
  PHA
  TYA
  PHA
  JSR KChrIn
  STA $9E
  PLA
  TAY
  PLA
  TAX
  LDA $9E
  CLC
End;

Procedure GetinW; Assembler;
Asm
  TXA
  PHA
  TYA
  PHA
  JSR KGetIn
  STA $9E
  PLA
  TAY
  PLA
  TAX
  LDA $9E
  CLC
End;

{ STOP : Z = 1 si la touche RUN/STOP est enfoncee }
Procedure StopW; Assembler;
Asm
  LDA $91
  CMP #$7F
  BNE @r
  PHP
  JSR KClrChn
  LDA #0
  STA $C6
  PLP
@r:
  RTS
End;

Procedure OpenW; Assembler;
Asm
  JSR KOpen
  CMP #1
End;

Procedure CloseW; Assembler;
Asm
  JSR KClose
  CLC
End;

Procedure ChkinW; Assembler;
Asm
  TXA
  JSR KChkIn
  CMP #1
End;

Procedure ChkoutW; Assembler;
Asm
  TXA
  JSR KChkOut
  CMP #1
End;

Procedure ClrchnW; Assembler;
Asm
  JSR KClrChn
End;

Procedure ClallW; Assembler;
Asm
  LDA #0
  STA $98
  JSR KClrChn
End;

Procedure LoadW; Assembler;
Asm
  JSR KLoad
  CMP #1
  BCS @err
  LDX $AE
  LDY $AF
  CLC
@err:
  RTS
End;

Procedure SaveW; Assembler;
Asm
  JSR KSave
  CMP #1
End;

Procedure LoadE; Assembler;
Asm
  STX $C3
  STY $C4
  JMP ($0330)
End;

Procedure SaveE; Assembler;
Asm
  STX $AE
  STY $AF
  TAX
  LDA $00,X
  STA $C1
  LDA $01,X
  STA $C2
  JMP ($0332)
End;

Procedure SetLfsE; Assembler;
Asm
  STA $B8
  STX $BA
  STY $B9
End;

Procedure SetNamE; Assembler;
Asm
  STA $B7
  STX $BB
  STY $BC
End;

Procedure ReadStE; Assembler;
Asm
  LDA $90
End;

Procedure SetMsgE; Assembler;
Asm
  STA $9D
  LDA $90
End;

Procedure SetTimE; Assembler;
Asm
  SEI
  STA $A2
  STX $A1
  STY $A0
  CLI
End;

Procedure RdTimE; Assembler;
Asm
  SEI
  LDA $A2
  LDX $A1
  LDY $A0
  CLI
End;

Procedure ScreenE; Assembler;
Asm
  LDX #40
  LDY #25
End;

Procedure PlotE; Assembler;
Asm
  BCS @get
  STY KCol
  TXA
  JSR KPlotSet
  CLC
  RTS
@get:
  LDX $D6
  LDY $D3
End;

Procedure IoBaseE; Assembler;
Asm
  LDX #$00
  LDY #$DC
End;

Procedure MemTopE; Assembler;
Asm
  BCS @get
  STX $0283
  STY $0284
  RTS
@get:
  LDX $0283
  LDY $0284
End;

Procedure MemBotE; Assembler;
Asm
  BCS @get
  STX $0281
  STY $0282
  RTS
@get:
  LDX $0281
  LDY $0282
End;

Procedure SetTmoE; Assembler;
Asm
  STA $0285
End;

{ bus serie : pas de lecteur branche sur le bus (les lecteurs passent
  par l'hote) }
Procedure IecE; Assembler;
Asm
  LDA $90
  ORA #$80
  STA $90
  LDA #0
  SEC
End;

Procedure UdTimE; Assembler;
Asm
  JMP UdTim
End;

Procedure ScnKeyE; Assembler;
Asm
  JMP ScanKey
End;

Procedure CintE; Assembler;
Asm
  JMP KCint
End;

Procedure IoInitE; Assembler;
Asm
  JMP KIoInit
End;

Procedure ClrScrE; Assembler; Org $E544;
Asm
  JMP ClrScr
End;

Procedure KHome;
Begin
  CurSet(0, 0);
End;

Procedure HomeE; Assembler; Org $E566;
Asm
  JMP KHome
End;

Procedure PlotSyncE; Assembler; Org $E56C;
Asm
  JMP KPlotSync
End;

Procedure ScrOutE; Assembler; Org $E716;
Asm
  JMP BsoutW
End;

{ table des vecteurs par defaut ($0314-$0333) }
Const
  VecDefault : Array[0..15] Of Word = (
    $EA31, $FE66, $FE47, $F34A, $F291, $F20E, $F250, $F333,
    $F157, $F1CA, $F6ED, $F13E, $F32F, $FE66, $F4A5, $F5ED);

Procedure KRestor;
Var I : Byte;
Begin
  For I := 0 To 15 Do VecRam[10 + I] := VecDefault[I];
End;

{ VECTOR : X/Y = table de l'utilisateur ; C = 1 lire, C = 0 ecrire }
Procedure VectorE; Assembler;
Asm
  STX $22
  STY $23
  LDY #31
  BCC @wr
@rd:
  LDA $0314,Y
  STA ($22),Y
  DEY
  BPL @rd
  RTS
@wr:
  LDA ($22),Y
  STA $0314,Y
  DEY
  BPL @wr
End;

Procedure RestorE; Assembler;
Asm
  JMP KRestor
End;

Procedure RamTasE; Assembler;
Asm
  JMP KRamTas
End;

{ vecteurs par defaut, aux adresses de la machine d'origine }
Procedure VOpen; Assembler; Org $F34A;
Asm
  JMP OpenW
End;
Procedure VClose; Assembler; Org $F291;
Asm
  JMP CloseW
End;
Procedure VChkin; Assembler; Org $F20E;
Asm
  JMP ChkinW
End;
Procedure VChkout; Assembler; Org $F250;
Asm
  JMP ChkoutW
End;
Procedure VClrchn; Assembler; Org $F333;
Asm
  JMP ClrchnW
End;
Procedure VBasin; Assembler; Org $F157;
Asm
  JMP BasinW
End;
Procedure VBsout; Assembler; Org $F1CA;
Asm
  JMP BsoutW
End;
Procedure VStop; Assembler; Org $F6ED;
Asm
  JMP StopW
End;
Procedure VGetin; Assembler; Org $F13E;
Asm
  JMP GetinW
End;
Procedure VClall; Assembler; Org $F32F;
Asm
  JMP ClallW
End;
Procedure VLoad; Assembler; Org $F4A5;
Asm
  JMP LoadW
End;
Procedure VSave; Assembler; Org $F5ED;
Asm
  JMP SaveW
End;

{ interruptions }
Procedure IrqStd; Assembler; Org $EA31;
Asm
  JSR IrqWork
  JMP $EA7E
End;

Procedure IrqEnd; Assembler; Org $EA7E;
Asm
  LDA $DC0D
  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
End;

Procedure ScnKeyF; Assembler; Org $EA87;
Asm
  JMP ScanKey
End;

Procedure WarmStart; Assembler; Org $FE66;
Asm
  LDA #0
  STA $9F
  STA $DF0E
  JSR KRestor
  JSR KIoInit
  JSR KCint
  JMP ($A002)
End;

Procedure NmiWork; Assembler;
Asm
  PHA
  TXA
  PHA
  TYA
  PHA
  LDA #$7F
  STA $DD0D
  LDY $DD0D
  LDA #$7F
  STA $DC00
  LDA $DC01
  CMP #$7F
  BNE @ret
  JMP $FE66
@ret:
  PLA
  TAY
  PLA
  TAX
  PLA
  RTI
End;

Procedure NmiStd; Assembler; Org $FE47;
Asm
  JMP NmiWork
End;

Procedure NmiEntry; Assembler; Org $FE43;
Asm
  SEI
  JMP ($0318)
End;

Procedure ResetE; Assembler; Org $FCE2;
Asm
  LDX #$FF
  SEI
  TXS
  CLD
  JSR KIoInit
  JSR KRamTas
  JSR KRestor
  JSR KCint
  CLI
  JMP ($A000)
End;

Procedure IrqEntry; Assembler; Org $FF48;
Asm
  PHA
  TXA
  PHA
  TYA
  PHA
  TSX
  LDA $0104,X
  AND #$10
  BEQ @irq
  JMP ($0316)
@irq:
  JMP ($0314)
End;

{ table de saut du noyau }
Procedure JumpTable; Assembler; Org $FF81;
Asm
  JMP CintE
  JMP IoInitE
  JMP RamTasE
  JMP RestorE
  JMP VectorE
  JMP SetMsgE
  JMP IecE
  JMP IecE
  JMP MemTopE
  JMP MemBotE
  JMP ScnKeyE
  JMP SetTmoE
  JMP IecE
  JMP IecE
  JMP IecE
  JMP IecE
  JMP IecE
  JMP IecE
  JMP ReadStE
  JMP SetLfsE
  JMP SetNamE
  JMP ($031A)
  JMP ($031C)
  JMP ($031E)
  JMP ($0320)
  JMP ($0322)
  JMP ($0324)
  JMP ($0326)
  JMP LoadE
  JMP SaveE
  JMP SetTimE
  JMP RdTimE
  JMP ($0328)
  JMP ($032A)
  JMP ($032C)
  JMP UdTimE
  JMP ScreenE
  JMP PlotE
  JMP IoBaseE
End;

Procedure HwVectors; Assembler; Org $FFFA;
Asm
  DW $FE43
  DW $FCE2
  DW $FF48
End;

{ ==================================================================== }
{ BASIC : variables (memoire vive privee) et declarations anticipees    }
{ des routines de la banque 0 appelees des autres banques               }
{ ==================================================================== }

Segment Basic;

Procedure BErr(N : Byte); Forward; NoReturn; Static;
Procedure ReadyLoop; Forward; Static;
Procedure ClrVars; Forward; Static;
Function Relink : Word; Forward; Static;

Var
  { pile des valeurs de l'evaluateur : 6 octets par valeur (type 0 =
    reel de 5 octets, $FF = chaine : longueur, adresse, 1 si temporaire) }
  VStk : Array[0..71] Of Byte;
  VSp : Byte;
  { pile des operateurs }
  OStk : Array[0..15] Of Byte;
  OCnt : Array[0..15] Of Byte;
  ONm1 : Array[0..15] Of Byte;
  ONm2 : Array[0..15] Of Byte;
  OSp : Byte;
  { sauvegardes des appels FN : variable, valeur, TXTPTR }
  FnVar : Array[0..3] Of Word;
  FnTxt : Array[0..3] Of Word;
  FnVal : Array[0..19] Of Byte;
  FnSp : Byte;
  { indices d'un tableau }
  Idx : Array[0..7] Of Word;
  NIdx : Byte;
  { pile du BASIC (FOR, GOSUB) dans la page 1 }
  BSp : Byte;
  DatPtr : Word;
  OldLin, OldTxt : Word;
  ContOk : Byte;
  VNm1, VNm2 : Byte;      { nom de la derniere variable lue }
  VAdr : Word;            { adresse de sa valeur }
  VTyp : Byte;            { 0 reel, 1 entier, $FF chaine }
  Direct : Byte;          { 1 : ligne tapee (mode direct) }
  NoCr : Byte;
  ExprTyp : Byte;         { type du resultat de Eval }
  TmpW : Word;
  DatIn : Byte;
  DatLin : Word;
  TiTgt : Byte;
  Again : Byte;
  { pile du BASIC (cadres FOR et GOSUB) : bas de la page 1, la pile du
    processeur garde $0190-$01FF }
  BStk : Array[0..127] Of Byte Absolute $0110;
  DimFl : Byte;
  OutP : Byte;
  GcTop, GcBest, GcDesc : Word;

{ ==================================================================== }
{ Outils du BASIC places dans le segment du KERNAL (toujours visibles   }
{ de toutes les banques ; ils lisent les donnees de la banque qui les   }
{ appelle, par exemple les chaines de PrStr)                            }
{ ==================================================================== }

Segment Kernal;

Procedure ChrOut(C : Byte); Assembler;
Asm
  CALLS BsoutW
  JMP $FFD2
End;

Function ChrIn : Byte; Assembler;
Asm
  CALLS BasinW
  JMP $FFCF
End;

Function GetIn : Byte; Assembler;
Asm
  CALLS GetinW
  JMP $FFE4
End;

Procedure ClrChn; Assembler;
Asm
  CALLS ClrchnW
  JMP $FFCC
End;

Procedure CloseAll; Assembler;
Asm
  CALLS ClallW
  JMP $FFE7
End;

{ chaine Pascal de la banque de l'appelant }
Procedure PrStr(S : Word);
Var I, N : Byte;
Begin
  N := Mem[S];
  For I := 1 To N Do ChrOut(Mem[S + I]);
End;

{ chaine dont le dernier caractere a le bit 7 (tables) }
Procedure PrBits(P : Word);
Var C : Byte;
Begin
  Repeat
    C := Mem[P];
    ChrOut(C And $7F);
    Inc(P);
  Until (C And $80) <> 0;
End;

Procedure PrCr; Static;
Begin
  ChrOut(13);
End;

{ retour a la ligne si le curseur n'est pas en debut de ligne }
Procedure CrIfNeeded; Static;
Begin
  If (Dflto = 3) And (Pntr <> 0) Then PrCr;
End;

{ reprise : pile du processeur vide, banque 0, invite READY. }
Procedure Restart; Assembler; NoReturn;
Asm
  LDX #$FF
  TXS
  CLI
  LDA #0
  STA $9F
  STA $DF0E
  JMP ReadyLoop
End;

{ caractere suivant du texte (espaces sautes), sans avancer }
Function GetC : Byte; Assembler;
Asm
@l:
  LDY #0
  LDA ($7A),Y
  CMP #$20
  BNE @r
  INC $7A
  BNE @l
  INC $7B
  JMP @l
@r:
End;

Function Accept(C : Byte) : Boolean; Assembler;
Asm
  STA $71
  JSR GetC
  CMP $71
  BNE @n
  INC $7A
  BNE @y
  INC $7B
@y:
  LDA #1
  RTS
@n:
  LDA #0
End;

Procedure SynErr; Assembler; NoReturn;
Asm
  LDA #11
  JMP BErr
End;

Procedure QtyErr; Assembler; NoReturn;
Asm
  LDA #14
  JMP BErr
End;

Procedure TypeErr; Assembler; NoReturn;
Asm
  LDA #22
  JMP BErr
End;

Procedure Expect(C : Byte); Assembler;
Asm
  JSR Accept
  BNE @r
  JMP SynErr
@r:
End;

Function IsDigit(C : Byte) : Boolean; Assembler;
Asm
  CMP #$30
  BCC @n
  CMP #$3A
  BCS @n
  LDA #1
  RTS
@n:
  LDA #0
End;

Function IsAlpha(C : Byte) : Boolean; Assembler;
Asm
  CMP #$41
  BCC @n
  CMP #$5B
  BCS @n
  LDA #1
  RTS
@n:
  LDA #0
End;

{ fin d'instruction : 0 ou deux-points }
Function AtEnd : Boolean; Assembler;
Asm
  JSR GetC
  CMP #0
  BEQ @y
  CMP #$3A
  BEQ @y
  LDA #0
  RTS
@y:
  LDA #1
End;

{ saute jusqu'au deux-points ou a la fin de la ligne (les chaines entre
  guillemets sont sautees) }
Procedure SkipStmt;
Var C, Q : Byte;
Begin
  Q := 0;
  Repeat
    C := Mem[TxtPtr];
    If C = 0 Then Exit;
    If C = $22 Then Q := Q Xor 1
    Else If (C = $3A) And (Q = 0) Then Exit;
    Inc(TxtPtr);
  Until False;
End;

Procedure SkipLine;
Begin
  While Mem[TxtPtr] <> 0 Do Inc(TxtPtr);
End;

Segment Basic2;

{ ==================================================================== }
{ BASIC, banque 1 : calcul en virgule flottante                         }
{ ==================================================================== }
{ Accumulateur FAC : $61 exposant (0 = zero, biais 128 : valeur =       }
{ 0.1mmm... x 2^(exp-128)), $62-$65 mantisse (bit 7 de $62 a 1 si      }
{ normalise), $66 signe (bit 7), $70 octet d'arrondi. ARG : $69-$6E,  }
{ $6F octet d'extension pendant l'addition. $26-$2A : produit et       }
{ quotient. Format en memoire (5 octets) : exposant, puis la mantisse  }
{ dont le bit de poids fort est remplace par le signe.                 }

Segment Basic2;

Procedure FErrOvf; Forward; Static;
Procedure FErrDiv; Forward; Static;

{ FAC <- (A/X) }
Procedure FLd(P : Word); Assembler;
Asm
  STA $22
  STX $23
  LDY #4
  LDA ($22),Y
  STA $65
  DEY
  LDA ($22),Y
  STA $64
  DEY
  LDA ($22),Y
  STA $63
  DEY
  LDA ($22),Y
  STA $66
  ORA #$80
  STA $62
  DEY
  LDA ($22),Y
  STA $61
  STY $70
End;

{ ARG <- (A/X) }
Procedure FLdArg(P : Word); Assembler;
Asm
  STA $22
  STX $23
  LDY #4
  LDA ($22),Y
  STA $6D
  DEY
  LDA ($22),Y
  STA $6C
  DEY
  LDA ($22),Y
  STA $6B
  DEY
  LDA ($22),Y
  STA $6E
  ORA #$80
  STA $6A
  DEY
  LDA ($22),Y
  STA $69
End;

{ arrondi de FAC selon l'octet $70 }
Procedure FRound; Assembler;
Asm
  LDA $61
  BEQ @z
  ASL $70
  BCC @z
  INC $65
  BNE @z
  INC $64
  BNE @z
  INC $63
  BNE @z
  INC $62
  BNE @z
  LDA #$80
  STA $62
  INC $61
  BNE @z
  JMP FErrOvf
@z:
  LDA #0
  STA $70
End;

{ (A/X) <- FAC, arrondi }
Procedure FSt(P : Word); Assembler;
Asm
  STA $22
  STX $23
  JSR FRound
  LDY #0
  LDA $61
  STA ($22),Y
  INY
  LDA $66
  ORA #$7F
  AND $62
  STA ($22),Y
  INY
  LDA $63
  STA ($22),Y
  INY
  LDA $64
  STA ($22),Y
  INY
  LDA $65
  STA ($22),Y
End;

Procedure FArgToFac; Assembler;
Asm
  LDX #5
@l:
  LDA $69,X
  STA $61,X
  DEX
  BPL @l
  LDA #0
  STA $70
End;

Procedure FFacToArg; Assembler;
Asm
  JSR FRound
  LDX #5
@l:
  LDA $61,X
  STA $69,X
  DEX
  BPL @l
End;

Procedure FSwap; Assembler;
Asm
  LDX #5
@l:
  LDA $61,X
  LDY $69,X
  STA $69,X
  STY $61,X
  DEX
  BPL @l
End;

Procedure FZero; Assembler;
Asm
  LDA #0
  STA $61
  STA $66
  STA $70
End;

{ normalisation de FAC (mantisse de 40 bits avec $70) }
Procedure FNorm; Assembler;
Asm
  LDX #5
@byte:
  LDA $62
  BNE @bits
  DEX
  BEQ @zero
  LDA $63
  STA $62
  LDA $64
  STA $63
  LDA $65
  STA $64
  LDA $70
  STA $65
  LDA #0
  STA $70
  LDA $61
  SEC
  SBC #8
  BCC @zero
  BEQ @zero
  STA $61
  JMP @byte
@bits:
  BMI @done
@sh:
  ASL $70
  ROL $65
  ROL $64
  ROL $63
  ROL $62
  DEC $61
  BEQ @zero
  LDA $62
  BPL @sh
@done:
  RTS
@zero:
  JMP FZero
End;

{ mantisse de FAC en complement a deux }
Procedure FNegMant; Assembler;
Asm
  SEC
  LDA #0
  SBC $70
  STA $70
  LDA #0
  SBC $65
  STA $65
  LDA #0
  SBC $64
  STA $64
  LDA #0
  SBC $63
  STA $63
  LDA #0
  SBC $62
  STA $62
End;

{ FAC <- ARG + FAC }
Procedure FAdd; Assembler;
Asm
  LDA $69
  BNE @a1
  RTS
@a1:
  LDA $61
  BNE @a2
  JMP FArgToFac
@a2:
  CMP $69
  BCS @a3
  JSR FSwap
@a3:
  LDA #0
  STA $6F
  SEC
  LDA $61
  SBC $69
  CMP #40
  BCC @a4
  RTS
@a4:
  TAX
@sb:
  CPX #8
  BCC @sbits
  LDA $6D
  STA $6F
  LDA $6C
  STA $6D
  LDA $6B
  STA $6C
  LDA $6A
  STA $6B
  LDA #0
  STA $6A
  TXA
  SEC
  SBC #8
  TAX
  JMP @sb
@sbits:
  CPX #0
  BEQ @al
@sl:
  LSR $6A
  ROR $6B
  ROR $6C
  ROR $6D
  ROR $6F
  DEX
  BNE @sl
@al:
  LDA $66
  EOR $6E
  BMI @sub
  CLC
  LDA $70
  ADC $6F
  STA $70
  LDA $65
  ADC $6D
  STA $65
  LDA $64
  ADC $6C
  STA $64
  LDA $63
  ADC $6B
  STA $63
  LDA $62
  ADC $6A
  STA $62
  BCC @ret
  ROR $62
  ROR $63
  ROR $64
  ROR $65
  ROR $70
  INC $61
  BNE @ret
  JMP FErrOvf
@ret:
  RTS
@sub:
  SEC
  LDA $70
  SBC $6F
  STA $70
  LDA $65
  SBC $6D
  STA $65
  LDA $64
  SBC $6C
  STA $64
  LDA $63
  SBC $6B
  STA $63
  LDA $62
  SBC $6A
  STA $62
  BCS @pos
  LDA $66
  EOR #$FF
  STA $66
  JSR FNegMant
@pos:
  JMP FNorm
End;

{ FAC <- ARG - FAC }
Procedure FSub; Assembler;
Asm
  LDA $66
  EOR #$FF
  STA $66
  JMP FAdd
End;

{ FAC <- ARG * FAC }
Procedure FMul; Assembler;
Asm
  LDA $61
  BEQ @zero
  LDA $69
  BEQ @zero
  LDA $66
  EOR $6E
  STA $66
  CLC
  LDA $61
  ADC $69
  BCC @lo
  CMP #$80
  BCC @hiok
  JMP FErrOvf
@hiok:
  ORA #$80
  STA $61
  JMP @mul
@lo:
  CMP #$81
  BCC @zero
  AND #$7F
  STA $61
@mul:
  LDA #0
  STA $26
  STA $27
  STA $28
  STA $29
  STA $2A
  LDX #$65
@byte:
  LDA $00,X
  STA $9C
  LDY #8
@bit:
  LSR $9C
  BCC @noadd
  CLC
  LDA $29
  ADC $6D
  STA $29
  LDA $28
  ADC $6C
  STA $28
  LDA $27
  ADC $6B
  STA $27
  LDA $26
  ADC $6A
  STA $26
@noadd:
  ROR $26
  ROR $27
  ROR $28
  ROR $29
  ROR $2A
  DEY
  BNE @bit
  DEX
  CPX #$61
  BNE @byte
  LDA $26
  STA $62
  LDA $27
  STA $63
  LDA $28
  STA $64
  LDA $29
  STA $65
  LDA $2A
  STA $70
  JMP FNorm
@zero:
  JMP FZero
End;

{ FAC <- ARG / FAC }
Procedure FDiv; Assembler;
Asm
  LDA $61
  BNE @d1
  JMP FErrDiv
@d1:
  LDA $69
  BNE @d2
  JMP FZero
@d2:
  LDA $66
  EOR $6E
  STA $66
  SEC
  LDA $69
  SBC $61
  TAY
  LDA #0
  SBC #0
  TAX
  TYA
  CLC
  ADC #129
  TAY
  TXA
  ADC #0
  BMI @zero
  BEQ @eok
  JMP FErrOvf
@eok:
  TYA
  BEQ @zero
  STA $61
  LDA #0
  STA $6F
  LDX #40
@lp:
  SEC
  LDA $6D
  SBC $65
  STA $6D
  LDA $6C
  SBC $64
  STA $6C
  LDA $6B
  SBC $63
  STA $6B
  LDA $6A
  SBC $62
  STA $6A
  LDA $6F
  SBC #0
  STA $6F
  BCS @one
  CLC
  LDA $6D
  ADC $65
  STA $6D
  LDA $6C
  ADC $64
  STA $6C
  LDA $6B
  ADC $63
  STA $6B
  LDA $6A
  ADC $62
  STA $6A
  LDA $6F
  ADC #0
  STA $6F
  CLC
  JMP @shift
@one:
  SEC
@shift:
  ROL $2A
  ROL $29
  ROL $28
  ROL $27
  ROL $26
  ASL $6D
  ROL $6C
  ROL $6B
  ROL $6A
  ROL $6F
  DEX
  BNE @lp
  LDA $26
  STA $62
  LDA $27
  STA $63
  LDA $28
  STA $64
  LDA $29
  STA $65
  LDA $2A
  STA $70
  JMP FNorm
@zero:
  JMP FZero
End;

{ comparaison de FAC et ARG : A = 0 egaux, 1 FAC > ARG, $FF FAC < ARG }
Function FCmp : Byte; Assembler;
Asm
  JSR FRound
  LDA $61
  ORA $69
  BEQ @eq
  LDA $61
  BNE @f1
  LDA $6E
  BMI @gt
  JMP @lt
@f1:
  LDA $69
  BNE @f2
  LDA $66
  BMI @lt
  JMP @gt
@f2:
  LDA $66
  EOR $6E
  BPL @same
  LDA $66
  BMI @lt
  JMP @gt
@same:
  LDA $61
  CMP $69
  BNE @mag
  LDA $62
  CMP $6A
  BNE @mag
  LDA $63
  CMP $6B
  BNE @mag
  LDA $64
  CMP $6C
  BNE @mag
  LDA $65
  CMP $6D
  BEQ @eq
@mag:
  BCC @less
  LDA $66
  BMI @lt
  JMP @gt
@less:
  LDA $66
  BMI @gt
  JMP @lt
@eq:
  LDA #0
  RTS
@gt:
  LDA #1
  RTS
@lt:
  LDA #$FF
End;

{ FAC <- entier signe de 16 bits (A = poids faible, X = poids fort) }
Procedure FFromInt(V : Integer); Assembler;
Asm
  STA $63
  STX $62
  LDA #0
  STA $64
  STA $65
  STA $70
  STA $66
  LDA #$90
  STA $61
  LDA $62
  BPL @pos
  LDA #$FF
  STA $66
  SEC
  LDA #0
  SBC $63
  STA $63
  LDA #0
  SBC $62
  STA $62
@pos:
  JMP FNorm
End;

{ FAC <- mot non signe }
Procedure FFromWord(V : Word); Assembler;
Asm
  STA $63
  STX $62
  LDA #0
  STA $64
  STA $65
  STA $70
  STA $66
  LDA #$90
  STA $61
  JMP FNorm
End;

{ FAC <- entier signe de 32 bits en $62-$65 (poids fort d'abord) }
Procedure FFrom32; Assembler;
Asm
  LDA #0
  STA $70
  STA $66
  LDA #$A0
  STA $61
  LDA $62
  BPL @pos
  LDA #$FF
  STA $66
  JSR FNegMant
@pos:
  JMP FNorm
End;

{ partie entiere de FAC, tronquee vers zero, en entier signe de 32 bits
  dans $62-$65 ; $9C = 1 si une partie fractionnaire a ete perdue ;
  depassement si |FAC| >= 2^31 }
Procedure FTrunc32; Assembler;
Asm
  LDA #0
  STA $9C
  LDA $61
  CMP #$81
  BCS @big
  LDA $61
  BEQ @zero0
  LDA #1
  STA $9C
@zero0:
  LDA #0
  STA $62
  STA $63
  STA $64
  STA $65
  RTS
@big:
  CMP #$A0
  BCC @ok
  JMP FErrOvf
@ok:
  LDA $70
  BEQ @nf
  LDA #1
  STA $9C
@nf:
  SEC
  LDA #$A0
  SBC $61
  TAX
  BEQ @sgn
@sh:
  LSR $62
  ROR $63
  ROR $64
  ROR $65
  BCC @n2
  LDA #1
  STA $9C
@n2:
  DEX
  BNE @sh
@sgn:
  LDA $66
  BPL @r
  SEC
  LDA #0
  SBC $65
  STA $65
  LDA #0
  SBC $64
  STA $64
  LDA #0
  SBC $63
  STA $63
  LDA #0
  SBC $62
  STA $62
@r:
End;

Procedure FNeg; Assembler;
Asm
  LDA $61
  BEQ @r
  LDA $66
  EOR #$FF
  STA $66
@r:
End;

Procedure FAbs; Assembler;
Asm
  LDA #0
  STA $66
End;

{ signe de FAC : A = 0, 1 ou $FF }
Function FSign : Byte; Assembler;
Asm
  LDA $61
  BEQ @r
  LDA $66
  BMI @n
  LDA #1
  RTS
@n:
  LDA #$FF
@r:
End;

{ --- constantes (format de 5 octets) --- }
Const
  C1E9 : Array[0..4] Of Byte = ($9E, $6E, $6B, $28, $00);
  C1E8 : Array[0..4] Of Byte = ($9B, $3E, $BC, $20, $00);
  CHalf : Array[0..4] Of Byte = ($80, $00, $00, $00, $00);
  C10 : Array[0..4] Of Byte = ($84, $20, $00, $00, $00);
  CM1 : Array[0..4] Of Byte = ($81, $80, $00, $00, $00);
  COne : Array[0..4] Of Byte = ($81, $00, $00, $00, $00);
  CPi2 : Array[0..4] Of Byte = ($81, $49, $0F, $DA, $A2);
  CPi : Array[0..4] Of Byte = ($82, $49, $0F, $DA, $A2);
  C2Pi : Array[0..4] Of Byte = ($83, $49, $0F, $DA, $A2);
  CInv2Pi : Array[0..4] Of Byte = ($7E, $22, $F9, $83, $6E);
  CLn2 : Array[0..4] Of Byte = ($80, $31, $72, $17, $F8);
  CLog2E : Array[0..4] Of Byte = ($81, $38, $AA, $3B, $29);
  CSqrHalf : Array[0..4] Of Byte = ($80, $35, $04, $F3, $34);
  CSqr3 : Array[0..4] Of Byte = ($81, $5D, $B3, $D7, $43);
  CPi6 : Array[0..4] Of Byte = ($80, $06, $0A, $91, $C1);
  CTan15 : Array[0..4] Of Byte = ($7F, $09, $30, $A2, $F5);
  C127 : Array[0..4] Of Byte = ($87, $7E, $00, $00, $00);
  CM129 : Array[0..4] Of Byte = ($88, $81, $00, $00, $00);
  C65536 : Array[0..4] Of Byte = ($91, $00, $00, $00, $00);
  CSinP : Array[0..34] Of Byte = (
    $60, $30, $92, $30, $9D, $67, $D7, $32, $2B, $40,
    $6E, $38, $EF, $1D, $2B, $74, $D0, $0D, $00, $D0,
    $7A, $08, $88, $88, $89, $7E, $AA, $AA, $AA, $AB,
    $81, $00, $00, $00, $00);
  CAtnP : Array[0..49] Of Byte = (
    $7C, $D7, $94, $35, $E5, $7C, $70, $F0, $F0, $F1,
    $7D, $88, $88, $88, $89, $7D, $1D, $89, $D8, $9E,
    $7D, $BA, $2E, $8B, $A3, $7D, $63, $8E, $38, $E4,
    $7E, $92, $49, $24, $92, $7E, $4C, $CC, $CC, $CD,
    $7F, $AA, $AA, $AA, $AB, $81, $00, $00, $00, $00);
  CLogP : Array[0..29] Of Byte = (
    $7D, $3A, $2E, $8B, $A3, $7D, $63, $8E, $38, $E4,
    $7E, $12, $49, $24, $92, $7E, $4C, $CC, $CC, $CD,
    $7F, $2A, $AA, $AA, $AB, $81, $00, $00, $00, $00);
  CExpP : Array[0..64] Of Byte = (
    $64, $0F, $76, $C7, $80, $67, $57, $32, $2B, $40,
    $6B, $13, $F2, $7D, $BC, $6E, $38, $EF, $1D, $2B,
    $71, $50, $0D, $00, $D0, $74, $50, $0D, $00, $D0,
    $77, $36, $0B, $60, $B6, $7A, $08, $88, $88, $89,
    $7C, $2A, $AA, $AA, $AB, $7E, $2A, $AA, $AA, $AB,
    $80, $00, $00, $00, $00, $81, $00, $00, $00, $00,
    $81, $00, $00, $00, $00);


Var
  FT1, FT2, FT3, FT4, FPz : Array[0..4] Of Byte;
  FBuf : Array[0..11] Of Byte;     { chiffres de FOut }

Const
  { puissances de dix sur 32 bits (poids fort d'abord) }
  Pow10 : Array[0..35] Of Byte = (
    $05, $F5, $E1, $00,  $00, $98, $96, $80,  $00, $0F, $42, $40,
    $00, $01, $86, $A0,  $00, $00, $27, $10,  $00, $00, $03, $E8,
    $00, $00, $00, $64,  $00, $00, $00, $0A,  $00, $00, $00, $01);

Procedure FErrOvf; Static;
Begin
  BErr(BE_OVERFLOW);
End;

Procedure FErrDiv; Static;
Begin
  BErr(BE_DIVZERO);
End;

Procedure FErrQty; Static;
Begin
  BErr(BE_QUANT);
End;

{ entier de 32 bits ($62-$65, < 10^9) en 9 chiffres ASCII dans FBuf }
Procedure Bin32Dec; Assembler;
Asm
  LDX #0
  LDY #0
@dig:
  LDA #$30
  STA $9C
@sub:
  SEC
  LDA $65
  SBC Pow10+3,X
  STA $26
  LDA $64
  SBC Pow10+2,X
  STA $27
  LDA $63
  SBC Pow10+1,X
  STA $28
  LDA $62
  SBC Pow10,X
  BCC @nx
  STA $62
  LDA $28
  STA $63
  LDA $27
  STA $64
  LDA $26
  STA $65
  INC $9C
  JMP @sub
@nx:
  LDA $9C
  STA FBuf,Y
  INY
  INX
  INX
  INX
  INX
  CPX #36
  BNE @dig
End;

{ FAC <- FAC * 10 }
Procedure FMul10; Assembler;
Asm
  LDA $61
  BEQ @r
  JSR FFacToArg
  LDA $61
  CMP #252
  BCC @ok
  JMP FErrOvf
@ok:
  CLC
  ADC #2
  STA $61
  JSR FAdd
  INC $61
  BNE @r
  JMP FErrOvf
@r:
End;

{ FAC <- FAC / 10 }
Procedure FDiv10; Static;
Begin
  FFacToArg;
  FLd(Addr(C10));
  FDiv;
End;

Procedure FAddC(C : Word); Static;
Begin
  FLdArg(C);
  FAdd;
End;

Procedure FMulC(C : Word); Static;
Begin
  FLdArg(C);
  FMul;
End;

{ comparaison de FAC avec la constante C }
Function FCmpC(C : Word) : Byte; Static;
Begin
  FLdArg(C);
  FCmpC := FCmp;
End;

{ FAC <- polynome de FAC : coefficients du plus haut degre au plus bas }
Procedure FPoly(T : Word; N : Byte); Static;
Var I : Byte;
Begin
  FSt(Addr(FPz));
  FLd(T);
  For I := 1 To N Do
  Begin
    FLdArg(Addr(FPz));
    FMul;
    Inc(T, 5);
    FAddC(T);
  End;
End;

{ FAC <- FAC * P(FAC^2) (series impaires) }
Procedure FOddPoly(T : Word; N : Byte); Static;
Begin
  FSt(Addr(FT4));
  FFacToArg;
  FMul;
  FPoly(T, N);
  FLdArg(Addr(FT4));
  FMul;
End;

Procedure OPut(C : Byte);
Begin
  Mem[$0100 + OutP] := C;
  Inc(OutP);
End;

Procedure ODigits(F, T : Byte);
Begin
  While F < T Do
  Begin
    OPut(FBuf[F]);
    Inc(F);
  End;
End;

{ FAC en texte a partir de $0100 (termine par 0) ; rend la longueur }
Function FOut : Byte; Static;
Var Nd, Lead, E : Byte; Ex : Integer;
Begin
  OutP := 0;
  If (FacExp <> 0) And ((FacSgn And $80) <> 0) Then OPut($2D) Else OPut($20);
  If FacExp = 0 Then
  Begin
    OPut($30);
    Mem[$0102] := 0;
    FOut := 2;
    Exit;
  End;
  FAbs;
  Ex := 8;
  While FCmpC(Addr(C1E9)) <> $FF Do
  Begin
    FDiv10;
    Inc(Ex);
  End;
  While FCmpC(Addr(C1E8)) = $FF Do
  Begin
    FMul10;
    Dec(Ex);
  End;
  FAddC(Addr(CHalf));
  If FCmpC(Addr(C1E9)) <> $FF Then
  Begin
    FDiv10;
    Inc(Ex);
  End;
  FTrunc32;
  Bin32Dec;
  Nd := 9;
  While (Nd > 1) And (FBuf[Nd - 1] = $30) Do Dec(Nd);
  If (Ex >= -2) And (Ex <= 8) Then
  Begin
    If Ex >= 0 Then
    Begin
      Lead := Lo(Ex) + 1;
      While Nd < Lead Do
      Begin
        FBuf[Nd] := $30;
        Inc(Nd);
      End;
      ODigits(0, Lead);
      If Nd > Lead Then
      Begin
        OPut($2E);
        ODigits(Lead, Nd);
      End;
    End
    Else
    Begin
      OPut($2E);
      If Ex = -2 Then OPut($30);
      ODigits(0, Nd);
    End;
  End
  Else
  Begin
    ODigits(0, 1);
    If Nd > 1 Then
    Begin
      OPut($2E);
      ODigits(1, Nd);
    End;
    OPut($45);
    If Ex < 0 Then
    Begin
      OPut($2D);
      Ex := -Ex;
    End
    Else OPut($2B);
    E := Lo(Ex);
    OPut($30 + E Div 10);
    OPut($30 + E Mod 10);
  End;
  Mem[$0100 + OutP] := 0;
  FOut := OutP;
End;

{ lecture d'un nombre a l'adresse P (espaces ignores) ; FAC <- nombre ;
  rend l'adresse qui suit le nombre }
Function FIn(P : Word) : Word;
Var C, D, Neg, ENeg, Dot, Big : Byte; W : Word; Ex, E2 : Integer;
Begin
  Neg := 0;
  While Mem[P] = 32 Do Inc(P);
  If Mem[P] = $2D Then Begin Neg := 1; Inc(P); End
  Else If Mem[P] = $2B Then Inc(P)
  Else If Mem[P] = $AB Then Begin Neg := 1; Inc(P); End
  Else If Mem[P] = $AA Then Inc(P);
  W := 0;
  Big := 0;
  Dot := 0;
  Ex := 0;
  Repeat
    C := Mem[P];
    If C = 32 Then Inc(P)
    Else If (C >= $30) And (C <= $39) Then
    Begin
      D := C - $30;
      If Big = 0 Then
      Begin
        If W < 6553 Then W := W * 10 + D
        Else
        Begin
          FFromWord(W);
          Big := 1;
        End;
      End;
      If Big <> 0 Then
      Begin
        If W <> 0 Then
        Begin
          FMul10;
          FFacToArg;
          FFromWord(D);
          FAdd;
        End;
        W := 1;
      End;
      If Dot <> 0 Then Dec(Ex);
      Inc(P);
    End
    Else If (C = $2E) And (Dot = 0) Then
    Begin
      Dot := 1;
      Inc(P);
    End
    Else Break;
  Until False;
  If Big = 0 Then FFromWord(W);
  If C = $45 Then
  Begin
    Inc(P);
    While Mem[P] = 32 Do Inc(P);
    ENeg := 0;
    If (Mem[P] = $2D) Or (Mem[P] = $AB) Then Begin ENeg := 1; Inc(P); End
    Else If (Mem[P] = $2B) Or (Mem[P] = $AA) Then Inc(P);
    E2 := 0;
    Repeat
      C := Mem[P];
      If C = 32 Then Inc(P)
      Else If (C >= $30) And (C <= $39) Then
      Begin
        If E2 < 100 Then E2 := E2 * 10 + (C - $30);
        Inc(P);
      End
      Else Break;
    Until False;
    If ENeg <> 0 Then Ex := Ex - E2 Else Ex := Ex + E2;
  End;
  While Ex > 0 Do Begin FMul10; Dec(Ex); End;
  While Ex < 0 Do Begin FDiv10; Inc(Ex); End;
  If Neg <> 0 Then FNeg;
  FIn := P;
End;

{ partie entiere (INT) }
Procedure FInt; Static;
Begin
  If FacExp >= $A0 Then Exit;
  FTrunc32;
  FFrom32;
  If ((FacSgn And $80) <> 0) And (Mem[$9C] <> 0) Then
  Begin
    FFacToArg;
    FLd(Addr(CM1));
    FAdd;
  End
  Else If (FacExp = 0) And (Mem[$9C] <> 0) Then
  Begin
    { -0.5 : le signe est perdu par FFrom32 }
  End;
End;

{ FAC (partie entiere vers moins l'infini) en entier de -32768 a 32767 }
Function FToInt : Integer; Static;
Begin
  If FacExp = 0 Then Begin FToInt := 0; Exit; End;
  If FacExp > $90 Then FErrQty;
  FInt;
  FTrunc32;
  If Mem[$62] <> Mem[$63] Then
    If Not ((Mem[$62] = $FF) And (Mem[$63] = $FF)) Then FErrQty;
  If ((Mem[$62] = 0) And (Mem[$64] >= $80)) Or ((Mem[$62] = $FF) And (Mem[$64] < $80)) Then FErrQty;
  FToInt := Integer(Word(Mem[$64]) Shl 8 + Mem[$65]);
End;

{ FAC (tronque) en mot de 0 a 65535 }
Function FToWord : Word; Static;
Begin
  If FacExp = 0 Then Begin FToWord := 0; Exit; End;
  If FacExp > $90 Then FErrQty;
  FTrunc32;
  If (Mem[$62] Or Mem[$63]) <> 0 Then FErrQty;
  FToWord := Word(Mem[$64]) Shl 8 + Mem[$65];
End;

Function FToByte : Byte; Static;
Var W : Word;
Begin
  W := FToWord;
  If W > 255 Then FErrQty;
  FToByte := Lo(W);
End;

Procedure FSqr; Static;
Var I : Byte;
Begin
  If FacExp = 0 Then Exit;
  If (FacSgn And $80) <> 0 Then FErrQty;
  FSt(Addr(FT1));
  { premiere estimation : exposant divise par deux }
  FacExp := (FacExp Shr 1) + 64;
  For I := 1 To 6 Do
  Begin
    FSt(Addr(FT2));
    FLdArg(Addr(FT1));
    FDiv;
    FLdArg(Addr(FT2));
    FAdd;
    If FacExp > 1 Then Dec(FacExp);
  End;
End;

Procedure FLog; Static;
Var E : Integer;
Begin
  If (FacExp = 0) Or ((FacSgn And $80) <> 0) Then FErrQty;
  E := Integer(FacExp) - 128;
  FacExp := 128;
  If FCmpC(Addr(CSqrHalf)) = $FF Then
  Begin
    FacExp := 129;
    Dec(E);
  End;
  { t = (m - 1) / (m + 1) }
  FSt(Addr(FT1));
  FAddC(Addr(COne));
  FSt(Addr(FT2));
  FLd(Addr(FT1));
  FLdArg(Addr(CM1));
  FAdd;
  FLdArg(Addr(FT2));
  FSwap;
  FDiv;
  FOddPoly(Addr(CLogP), 5);
  If FacExp <> 0 Then Inc(FacExp);
  FSt(Addr(FT1));
  FFromInt(E);
  FMulC(Addr(CLn2));
  FLdArg(Addr(FT1));
  FAdd;
End;

Procedure FExp; Static;
Var N : Integer;
Begin
  FMulC(Addr(CLog2E));
  If FCmpC(Addr(C127)) = 1 Then FErrOvf;
  If FCmpC(Addr(CM129)) = $FF Then Begin FZero; Exit; End;
  FSt(Addr(FT1));
  FInt;
  FSt(Addr(FT2));
  N := FToInt;
  { f = y - n }
  FLd(Addr(FT2));
  FLdArg(Addr(FT1));
  FSub;
  FMulC(Addr(CLn2));
  FPoly(Addr(CExpP), 12);
  If FacExp = 0 Then Exit;
  N := N + FacExp;
  If N > 255 Then FErrOvf;
  If N <= 0 Then Begin FZero; Exit; End;
  FacExp := Lo(N);
End;

Procedure FSin; Static;
Begin
  { x / 2pi, partie fractionnaire : un tour }
  FMulC(Addr(CInv2Pi));
  FSt(Addr(FT1));
  FInt;
  FFacToArg;
  FLd(Addr(FT1));
  FSwap;
  FSub;
  FMulC(Addr(C2Pi));
  { x dans [0, 2pi) ; ramener dans [-pi/2, pi/2] }
  If FCmpC(Addr(CPi2)) = 1 Then
  Begin
    FSt(Addr(FT1));
    FLd(Addr(CPi));
    FFacToArg;
    FLd(Addr(FT1));
    FSwap;
    FSub;
    { d = x - pi }
    If FCmpC(Addr(CPi2)) = $FF Then FNeg
    Else
    Begin
      FFacToArg;
      FLd(Addr(CPi));
      FSub;
    End;
  End;
  FOddPoly(Addr(CSinP), 6);
End;

Procedure FCos; Static;
Begin
  FAddC(Addr(CPi2));
  FSin;
End;

Procedure FTan; Static;
Begin
  FSt(Addr(FT3));
  FCos;
  If FacExp = 0 Then FErrDiv;
  FSt(Addr(FT2));
  FLd(Addr(FT3));
  FSin;
  FLdArg(Addr(FT2));
  FSwap;
  FDiv;
End;

Procedure FAtn; Static;
Var Neg, Inv, Shift : Byte;
Begin
  Neg := 0; Inv := 0; Shift := 0;
  If (FacSgn And $80) <> 0 Then Begin Neg := 1; FAbs; End;
  If FCmpC(Addr(COne)) = 1 Then
  Begin
    Inv := 1;
    FFacToArg;
    FLd(Addr(COne));
    FSwap;
    FDiv;
  End;
  If FCmpC(Addr(CTan15)) = 1 Then
  Begin
    { (x * sqrt3 - 1) / (x + sqrt3) }
    Shift := 1;
    FSt(Addr(FT1));
    FAddC(Addr(CSqr3));
    FSt(Addr(FT2));
    FLd(Addr(FT1));
    FMulC(Addr(CSqr3));
    FAddC(Addr(CM1));
    FLdArg(Addr(FT2));
    FSwap;
    FDiv;
  End;
  FOddPoly(Addr(CAtnP), 9);
  If Shift <> 0 Then FAddC(Addr(CPi6));
  If Inv <> 0 Then
  Begin
    FFacToArg;
    FLd(Addr(CPi2));
    FSwap;
    FSub;
  End;
  If Neg <> 0 Then FNeg;
End;

{ ARG ^ FAC }
Procedure FPow; Static;
Var K : Word; Neg, Rec, IsInt : Byte;
Begin
  FSt(Addr(FT1));             { exposant }
  If FacExp = 0 Then
  Begin
    FLd(Addr(COne));
    Exit;
  End;
  FArgToFac;
  FSt(Addr(FT2));             { base }
  If FacExp = 0 Then
  Begin
    FLd(Addr(FT1));
    If (FacSgn And $80) <> 0 Then FErrDiv;
    FZero;
    Exit;
  End;
  Neg := 0;
  IsInt := 0;
  { exposant entier ? }
  FLd(Addr(FT1));
  FInt;
  FLdArg(Addr(FT1));
  If FCmp = 0 Then
  Begin
    IsInt := 1;
    FLd(Addr(FT1));
    Rec := 0;
    If (FacSgn And $80) <> 0 Then Begin Rec := 1; FAbs; End;
    If FCmpC(Addr(C127)) <> 1 Then
    Begin
      { multiplications successives }
      K := FToWord;
      FLd(Addr(COne));
      FSt(Addr(FT3));
      While K <> 0 Do
      Begin
        If (K And 1) <> 0 Then
        Begin
          FLd(Addr(FT3));
          FLdArg(Addr(FT2));
          FMul;
          FSt(Addr(FT3));
        End;
        K := K Shr 1;
        If K <> 0 Then
        Begin
          FLd(Addr(FT2));
          FFacToArg;
          FMul;
          FSt(Addr(FT2));
        End;
      End;
      FLd(Addr(FT3));
      If Rec <> 0 Then
      Begin
        FFacToArg;
        FLd(Addr(COne));
        FSwap;
        FDiv;
      End;
      Exit;
    End;
    { grand exposant entier : signe selon la parite }
    FLd(Addr(FT1));
    FMulC(Addr(CHalf));
    FSt(Addr(FT3));
    FInt;
    FLdArg(Addr(FT3));
    If FCmp <> 0 Then Neg := 1;
  End;
  FLd(Addr(FT2));
  If (FacSgn And $80) <> 0 Then
  Begin
    If IsInt = 0 Then FErrQty;
    FAbs;
  End
  Else Neg := 0;
  FLog;
  FLdArg(Addr(FT1));
  FMul;
  FExp;
  If Neg <> 0 Then FNeg;
End;

{ generateur de RND : xorshift de 32 bits sur $8C-$8F }
Procedure RndStep; Assembler;
Asm
  LDA $8C
  ORA $8D
  ORA $8E
  ORA $8F
  BNE @go
  LDA #$5A
  STA $8C
  STA $8F
@go:
  LDX #3
@c1:
  LDA $8C,X
  STA $26,X
  DEX
  BPL @c1
  LDY #13
@s1:
  ASL $29
  ROL $28
  ROL $27
  ROL $26
  DEY
  BNE @s1
  JSR @xor
  LDX #3
@c2:
  LDA $8C,X
  STA $26,X
  DEX
  BPL @c2
  LDY #17
@s2:
  LSR $26
  ROR $27
  ROR $28
  ROR $29
  DEY
  BNE @s2
  JSR @xor
  LDX #3
@c3:
  LDA $8C,X
  STA $26,X
  DEX
  BPL @c3
  LDY #5
@s3:
  ASL $29
  ROL $28
  ROL $27
  ROL $26
  DEY
  BNE @s3
@xor:
  LDX #3
@x:
  LDA $8C,X
  EOR $26,X
  STA $8C,X
  DEX
  BPL @x
End;

Procedure FRnd; Static;
Var S : Byte;
Begin
  S := FSign;
  If S = $FF Then
  Begin
    Mem[$8C] := Mem[$62] Xor Mem[$65];
    Mem[$8D] := Mem[$63];
    Mem[$8E] := Mem[$64] Xor Mem[$61];
    Mem[$8F] := Mem[$65];
    RndStep;
  End
  Else If S = 0 Then
  Begin
    Mem[$8C] := Mem[$DC04];
    Mem[$8D] := Mem[$DC05];
    Mem[$8E] := Mem[$DC06] Xor Mem[$D012];
    Mem[$8F] := Mem[$DC07] Xor Mem[$A2];
    RndStep;
  End
  Else RndStep;
  Mem[$62] := Mem[$8C];
  Mem[$63] := Mem[$8D];
  Mem[$64] := Mem[$8E];
  Mem[$65] := Mem[$8F];
  Mem[$70] := 0;
  FacSgn := 0;
  FacExp := $80;
  FNorm;
  Mem[$8B] := FacExp;
End;


Procedure FLdPi; Static;
Begin
  FLd(Addr(CPi));
End;

{ $62-$64 (24 bits) divise par D : quotient en place, reste rendu }
Function Div24(D : Byte) : Byte; Assembler;
Asm
  STA $71
  LDA #0
  LDX #24
@l:
  ASL $64
  ROL $63
  ROL $62
  ROL A
  BCS @s
  CMP $71
  BCC @n
@s:
  SBC $71
  INC $64
@n:
  DEX
  BNE @l
End;

{ $62-$64 <- $62-$64 * M + $65 }
Procedure Mul24(M : Byte); Assembler;
Asm
  STA $71
  LDA #0
  STA $26
  STA $27
  STA $28
  LDX #8
@l:
  LSR $71
  BCC @n
  CLC
  LDA $28
  ADC $64
  STA $28
  LDA $27
  ADC $63
  STA $27
  LDA $26
  ADC $62
  STA $26
@n:
  ASL $64
  ROL $63
  ROL $62
  DEX
  BNE @l
  CLC
  LDA $28
  ADC $65
  STA $64
  LDA $27
  ADC #0
  STA $63
  LDA $26
  ADC #0
  STA $62
End;

Procedure Put2(P : Word; V : Byte);
Begin
  Mem[P] := $30 + V Div 10;
  Mem[P + 1] := $30 + V Mod 10;
End;

{ TI$ : horloge ($62-$64 = jiffies) en HHMMSS a l'adresse P }
Procedure TiStr(P : Word); Static;
Var S, M : Byte;
Begin
  S := Div24(60);
  S := Div24(60);
  M := Div24(60);
  Put2(P, Mem[$64]);
  Put2(P + 2, M);
  Put2(P + 4, S);
End;

{ TI$ = "HHMMSS" : chaine de 6 chiffres a l'adresse P }
Procedure TiSet(P : Word); Static;
Var I, D : Byte;
Begin
  Mem[$62] := 0;
  Mem[$63] := 0;
  Mem[$64] := 0;
  For I := 0 To 5 Do
  Begin
    D := Mem[P + I] - $30;
    If D > 9 Then FErrQty;
    If (I = 2) Or (I = 4) Then
    Begin
      Mem[$65] := 0;
      Mul24(6);
    End;
    Mem[$65] := D;
    Mul24(10);
  End;
  Mem[$65] := 0;
  Mul24(60);
  Asm SEI End;
  Jiffy[0] := Mem[$62];
  Jiffy[1] := Mem[$63];
  Jiffy[2] := Mem[$64];
  Asm CLI End;
End;

{ texte de FOut ($0100), sans l'espace de tete si Skip }
Procedure PrFOut(Skip : Byte);
Begin
  While Mem[$0100 + Skip] <> 0 Do
  Begin
    ChrOut(Mem[$0100 + Skip]);
    Inc(Skip);
  End;
End;

Procedure PrWord(W : Word); Static;
Begin
  FFromWord(W);
  OutP := FOut;
  PrFOut(1);
End;

{ sortie d'un nombre (FAC) suivi d'un espace (curseur a droite a l'ecran) }
Procedure PrintNum; Static;
Begin
  OutP := FOut;
  PrFOut(0);
  If Dflto = 3 Then ChrOut(29) Else ChrOut(32);
End;

{ ==================================================================== }
{ BASIC, banque 2 : variables, chaines, evaluation des expressions,     }
{ affectations, FOR/NEXT, DIM, POKE, WAIT                               }
{ ==================================================================== }

Segment Basic3;

Procedure Garbage; Forward; Static;

Const
  FR_FOR = 18;     { taille d'un cadre FOR sur la pile du BASIC }
  FR_GOSUB = 6;
{ place libre pour N octets entre les tableaux et les chaines }
Procedure NeedMem(N : Word); Static;
Begin
  If (FreTop < StrEnd) Or (FreTop - StrEnd < N + 2) Then
  Begin
    Garbage;
    If (FreTop < StrEnd) Or (FreTop - StrEnd < N + 2) Then BErr(BE_MEMORY);
  End;
End;

Procedure GcCheck(D : Word);
Var Q : Word;
Begin
  If Mem[D] = 0 Then Exit;
  Q := MemW[D + 1];
  If (Q >= FreTop) And (Q < GcTop) And (Q >= GcBest) Then
  Begin
    GcBest := Q;
    GcDesc := D;
  End;
End;

{ ramasse-miettes : les chaines vivantes remontent en haut de la memoire }
Procedure Garbage;
Var P, E, Q : Word; I, L : Byte;
Begin
  GcTop := MemSiz;
  Repeat
    GcBest := 0;
    GcDesc := 0;
    P := VarTab;
    While P < AryTab Do
    Begin
      If ((Mem[P] And $80) = 0) And ((Mem[P + 1] And $80) <> 0) Then GcCheck(P + 2);
      Inc(P, 7);
    End;
    P := AryTab;
    While P < StrEnd Do
    Begin
      E := P + MemW[P + 2];
      If ((Mem[P] And $80) = 0) And ((Mem[P + 1] And $80) <> 0) Then
      Begin
        Q := P + 5 + Word(Mem[P + 4]) Shl 1;
        While Q < E Do
        Begin
          GcCheck(Q);
          Inc(Q, 3);
        End;
      End;
      P := E;
    End;
    I := 0;
    While I < VSp Do
    Begin
      If VStk[I] <> 0 Then GcCheck(Addr(VStk) + I + 1);
      Inc(I, 6);
    End;
    If GcDesc = 0 Then Break;
    L := Mem[GcDesc];
    Dec(GcTop, L);
    MemMove(GcBest, GcTop, L);
    MemW[GcDesc + 1] := GcTop;
  Until False;
  FreTop := GcTop;
End;

Function StrAlloc(L : Byte) : Word; Static;
Begin
  NeedMem(L);
  Dec(FreTop, L);
  StrAlloc := FreTop;
End;

{ nom de variable : VNm1, VNm2, VTyp }
Procedure ParseName; Static;
Var C : Byte;
Begin
  C := GetC;
  If Not IsAlpha(C) Then SynErr;
  VNm1 := C;
  VNm2 := 0;
  Inc(TxtPtr);
  C := Mem[TxtPtr];
  If IsAlpha(C) Or IsDigit(C) Then
  Begin
    VNm2 := C;
    Inc(TxtPtr);
    While IsAlpha(Mem[TxtPtr]) Or IsDigit(Mem[TxtPtr]) Do Inc(TxtPtr);
  End;
  C := Mem[TxtPtr];
  VTyp := 0;
  If C = $24 Then
  Begin
    VTyp := $FF;
    VNm2 := VNm2 Or $80;
    Inc(TxtPtr);
  End
  Else If C = $25 Then
  Begin
    VTyp := 1;
    VNm1 := VNm1 Or $80;
    VNm2 := VNm2 Or $80;
    Inc(TxtPtr);
  End;
End;

{ variable simple VNm1/VNm2 : adresse de sa valeur, ou 0 si elle
  n'existe pas et que Create est faux }
Function FindVar(Create : Boolean) : Word;
Var P : Word;
Begin
  P := VarTab;
  While P < AryTab Do
  Begin
    If (Mem[P] = VNm1) And (Mem[P + 1] = VNm2) Then
    Begin
      FindVar := P + 2;
      Exit;
    End;
    Inc(P, 7);
  End;
  FindVar := 0;
  If Not Create Then Exit;
  NeedMem(7);
  P := AryTab;
  MemMove(P, P + 7, StrEnd - P);
  Mem[P] := VNm1;
  Mem[P + 1] := VNm2;
  MemFill(P + 2, 5, 0);
  Inc(AryTab, 7);
  Inc(StrEnd, 7);
  FindVar := P + 2;
End;

Function ElemSize : Byte; Static;
Begin
  If (VNm2 And $80) = 0 Then ElemSize := 5
  Else If (VNm1 And $80) <> 0 Then ElemSize := 2
  Else ElemSize := 3;
End;
Function DimOf(I : Byte) : Word; Static;
Begin
  If DimFl <> 0 Then DimOf := Idx[I] + 1 Else DimOf := 11;
End;

{ element de tableau VNm1/VNm2 d'indices Idx[0..NIdx-1] ; avec DoDim = 1 :
  creation (DIM) }
Function ArrElem(DoDim : Byte) : Word;
Var P, Q, Sz, Off, Mult, D : Word; ES, I : Byte;
Begin
  ES := ElemSize;
  DimFl := DoDim;
  P := AryTab;
  While P < StrEnd Do
  Begin
    If (Mem[P] = VNm1) And (Mem[P + 1] = VNm2) Then Break;
    P := P + MemW[P + 2];
  End;
  If P >= StrEnd Then
  Begin
    Sz := ES;
    For I := 0 To NIdx - 1 Do
    Begin
      D := DimOf(I);
      If D > 40000 Div Sz Then BErr(BE_MEMORY);
      Sz := Sz * D;
    End;
    Sz := Sz + 5 + NIdx + NIdx;
    NeedMem(Sz);
    P := StrEnd;
    MemFill(P, Sz, 0);
    Mem[P] := VNm1;
    Mem[P + 1] := VNm2;
    MemW[P + 2] := Sz;
    Mem[P + 4] := NIdx;
    Q := P + 5;
    For I := 0 To NIdx - 1 Do
    Begin
      D := DimOf(I);
      Mem[Q] := Hi(D);
      Mem[Q + 1] := Lo(D);
      Inc(Q, 2);
    End;
    StrEnd := StrEnd + Sz;
    If DoDim <> 0 Then
    Begin
      ArrElem := 0;
      Exit;
    End;
  End
  Else If DoDim <> 0 Then BErr(BE_REDIM);
  If Mem[P + 4] <> NIdx Then BErr(BE_SUBSCR);
  Off := 0;
  Mult := 1;
  Q := P + 5;
  For I := 0 To NIdx - 1 Do
  Begin
    D := Word(Mem[Q]) Shl 8 + Mem[Q + 1];
    If Idx[I] >= D Then BErr(BE_SUBSCR);
    Off := Off + Idx[I] * Mult;
    Mult := Mult * D;
    Inc(Q, 2);
  End;
  ArrElem := Q + Off * ES;
End;
Procedure VPush; Static;
Begin
  If VSp >= 66 Then BErr(BE_COMPLEX);
  Inc(VSp, 6);
End;

{ FAC sur la pile }
Procedure PushNum; Static;
Begin
  VPush;
  VStk[VSp - 6] := 0;
  FSt(Addr(VStk) + VSp - 5);
End;

Procedure PushStr(L : Byte; P : Word; T : Byte);
Var I : Byte;
Begin
  VPush;
  I := VSp - 6;
  VStk[I] := $FF;
  VStk[I + 1] := L;
  VStk[I + 2] := Lo(P);
  VStk[I + 3] := Hi(P);
  VStk[I + 4] := T;
End;

{ sommet de la pile dans FAC (reel attendu) }
Procedure PopNum; Static;
Begin
  Dec(VSp, 6);
  If VStk[VSp] <> 0 Then TypeErr;
  FLd(Addr(VStk) + VSp + 1);
End;

Procedure PopArg; Static;
Begin
  Dec(VSp, 6);
  If VStk[VSp] <> 0 Then TypeErr;
  FLdArg(Addr(VStk) + VSp + 1);
End;

{ chaine au sommet : longueur et adresse (sans la retirer) }
Function TopLen : Byte; Static;
Begin
  If VStk[VSp - 6] = 0 Then TypeErr;
  TopLen := VStk[VSp - 5];
End;

Function TopPtr : Word;
Begin
  TopPtr := Word(VStk[VSp - 3]) Shl 8 + VStk[VSp - 4];
End;

{ valeur reelle d'une variable (V : adresse, T : type) dans FAC }
Procedure LoadVar(V : Word; T : Byte); Static;
Begin
  If T = 1 Then FFromInt(Integer(Word(Mem[V]) Shl 8 + Mem[V + 1]))
  Else FLd(V);
End;

{ affectation de FAC a une variable numerique }
Procedure StoreNum(V : Word; T : Byte); Static;
Var I : Integer;
Begin
  If T = 1 Then
  Begin
    I := FToInt;
    Mem[V] := Hi(I);
    Mem[V + 1] := Lo(I);
  End
  Else FSt(V);
End;

{ affectation de la chaine au sommet de la pile au descripteur D }
Procedure StoreStr(D : Word);
Var L : Byte; P, Q : Word;
Begin
  L := TopLen;
  P := TopPtr;
  If (VStk[VSp - 2] = 0) And (L > 0) Then
  Begin
    Q := StrAlloc(L);
    P := TopPtr;
    MemMove(P, Q, L);
    P := Q;
  End;
  Dec(VSp, 6);
  Mem[D] := L;
  MemW[D + 1] := P;
End;

{ comparaison de deux chaines : -1, 0, 1 (rendu $FF, 0, 1) }
Function StrCmp(L1 : Byte; P1 : Word; L2 : Byte; P2 : Word) : Byte;
Var I, A, B : Byte;
Begin
  I := 0;
  While (I < L1) And (I < L2) Do
  Begin
    A := Mem[P1 + I];
    B := Mem[P2 + I];
    If A < B Then Begin StrCmp := $FF; Exit; End;
    If A > B Then Begin StrCmp := 1; Exit; End;
    Inc(I);
  End;
  If L1 < L2 Then StrCmp := $FF
  Else If L1 > L2 Then StrCmp := 1
  Else StrCmp := 0;
End;

Const
  OP_ADD = 1; OP_SUB = 2; OP_MUL = 3; OP_DIV = 4; OP_POW = 5; OP_AND = 6;
  OP_OR = 7; OP_REL = 8; OP_NEG = 9; OP_NOT = 10; OP_PAREN = 11;
  OP_FUNC = 12; OP_ARR = 13; OP_FN = 14; OP_FNRET = 15;

  OpPrec : Array[0..15] Of Byte = (
    0, $79, $79, $7B, $7B, $7F, $50, $46, $64, $7D, $5A, 0, 0, 0, 0, 0);

Function ShortSign(S : Byte) : Integer; Static;
Begin
  If S = $FF Then ShortSign := -1 Else ShortSign := S;
End;

Procedure PushOp(Op, N, A, B : Byte); Static;
Begin
  If OSp >= 16 Then BErr(BE_COMPLEX);
  OStk[OSp] := Op;
  OCnt[OSp] := N;
  ONm1[OSp] := A;
  ONm2[OSp] := B;
  Inc(OSp);
End;

{ deux valeurs entieres (AND, OR) : gauche dans TmpW, droite rendue }
Function PopInts : Integer; Static;
Var R : Integer;
Begin
  PopNum;
  R := FToInt;
  PopNum;
  TmpW := Word(FToInt);
  PopInts := R;
End;

{ chaine temporaire de longueur L, remplie ensuite par l'appelant }
Procedure Concat;
Var L1, L2 : Byte; Q, P : Word; I : Byte;
Begin
  L2 := TopLen;
  I := VSp - 12;
  If VStk[I] = 0 Then TypeErr;
  L1 := VStk[I + 1];
  If Word(L1) + L2 > 255 Then BErr(BE_LONG);
  Q := StrAlloc(L1 + L2);
  P := Word(VStk[I + 3]) Shl 8 + VStk[I + 2];
  MemMove(P, Q, L1);
  MemMove(TopPtr, Q + L1, L2);
  Dec(VSp, 12);
  PushStr(L1 + L2, Q, 1);
End;

Procedure ApplyOp(Op, M : Byte); Static;
Var R : Byte; A, B : Integer; L1, L2 : Byte; P1, P2 : Word;
Begin
  Case Op Of
    OP_ADD :
    Begin
      If VStk[VSp - 6] <> 0 Then Begin Concat; Exit; End;
      PopNum; PopArg; FAdd;
    End;
    OP_SUB : Begin PopNum; PopArg; FSub; End;
    OP_MUL : Begin PopNum; PopArg; FMul; End;
    OP_DIV : Begin PopNum; PopArg; FDiv; End;
    OP_POW : Begin PopNum; PopArg; FPow; End;
    OP_AND : Begin A := PopInts; FFromInt(A And Integer(TmpW)); End;
    OP_OR : Begin A := PopInts; FFromInt(A Or Integer(TmpW)); End;
    OP_NEG : Begin PopNum; FNeg; End;
    OP_NOT : Begin PopNum; A := FToInt; FFromInt(Not A); End;
    OP_REL :
    Begin
      If VStk[VSp - 6] <> 0 Then
      Begin
        L2 := TopLen; P2 := TopPtr;
        Dec(VSp, 6);
        L1 := TopLen; P1 := TopPtr;
        Dec(VSp, 6);
        R := StrCmp(L1, P1, L2, P2);
        If R = $FF Then R := 4 Else If R = 0 Then R := 2 Else R := 1;
      End
      Else
      Begin
        PopNum;
        PopArg;
        R := FCmp;
        If R = 1 Then R := 4 Else If R = 0 Then R := 2 Else R := 1;
      End;
      If (R And M) <> 0 Then FFromInt(-1) Else FZero;
    End;
  End;
  PushNum;
End;

{ applique les operateurs de priorite >= P }
Procedure Reduce(P : Byte); Static;
Var Op : Byte;
Begin
  While OSp > 0 Do
  Begin
    Op := OStk[OSp - 1];
    If Op >= OP_PAREN Then Exit;
    If OpPrec[Op] < P Then Exit;
    Dec(OSp);
    ApplyOp(Op, OCnt[OSp]);
  End;
End;

{ valeur d'une variable simple (VNm1, VNm2, VTyp) sur la pile }
Procedure PushVar; Static;
Var V, T : Word; I : Byte;
Begin
  If ((VNm1 And $7F) = $54) And ((VNm2 And $7F) = $49) And ((VNm1 And $80) = 0) Then
  Begin
    { TI et TI$ : l'horloge }
    T := 0;
    If VTyp <> 0 Then T := StrAlloc(6);
    Asm SEI End;
    Mem[$62] := Jiffy[0];
    Mem[$63] := Jiffy[1];
    Mem[$64] := Jiffy[2];
    Asm CLI End;
    If VTyp = 0 Then
    Begin
      Mem[$65] := 0;
      Mem[$70] := 0;
      FacSgn := 0;
      FacExp := $98;
      FNorm;
      PushNum;
      Exit;
    End;
    { TI$ : HHMMSS }
    TiStr(T);
    PushStr(6, T, 1);
    Exit;
  End;
  If (VNm1 = $53) And (VNm2 = $54) Then
  Begin
    FFromWord(Status);
    PushNum;
    Exit;
  End;
  V := FindVar(False);
  If VTyp = $FF Then
  Begin
    If V = 0 Then PushStr(0, 0, 0)
    Else PushStr(Mem[V], MemW[V + 1], 0);
    Exit;
  End;
  If V = 0 Then FZero Else LoadVar(V, VTyp);
  PushNum;
End;

{ indices (nombres) au sommet de la pile vers Idx }
Procedure PopIdx(N : Byte); Static;
Var I : Byte;
Begin
  If N > 8 Then BErr(BE_SUBSCR);
  NIdx := N;
  I := N;
  While I > 0 Do
  Begin
    Dec(I);
    PopNum;
    If (FacSgn And $80) <> 0 Then
      If FacExp <> 0 Then QtyErr;
    Idx[I] := FToWord;
  End;
End;

Procedure PushElem(A : Word); Static;
Begin
  If VTyp = $FF Then PushStr(Mem[A], MemW[A + 1], 0)
  Else
  Begin
    LoadVar(A, VTyp);
    PushNum;
  End;
End;

Procedure ApplyFunc(Tk, N : Byte); Forward; Static;

{ evaluation de l'expression a TXTPTR : resultat au sommet de la pile }
Procedure Eval; Static;
Var C, Op, M, Want, Base : Byte; A : Word;
Begin
  Base := OSp;
  Want := 0;
  Repeat
    C := GetC;
    If Want = 0 Then
    Begin
      { operande attendu }
      If IsDigit(C) Or (C = $2E) Then
      Begin
        TxtPtr := FIn(TxtPtr);
        PushNum;
        Want := 1;
      End
      Else If C = $22 Then
      Begin
        Inc(TxtPtr);
        A := TxtPtr;
        While (Mem[TxtPtr] <> 0) And (Mem[TxtPtr] <> $22) Do Inc(TxtPtr);
        PushStr(Lo(TxtPtr - A), A, 0);
        If Mem[TxtPtr] = $22 Then Inc(TxtPtr);
        Want := 1;
      End
      Else If C = $28 Then
      Begin
        Inc(TxtPtr);
        PushOp(OP_PAREN, 0, 0, 0);
      End
      Else If C = TK_MINUS Then Begin Inc(TxtPtr); PushOp(OP_NEG, 0, 0, 0); End
      Else If C = TK_PLUS Then Inc(TxtPtr)
      Else If C = TK_NOT Then Begin Inc(TxtPtr); PushOp(OP_NOT, 0, 0, 0); End
      Else If C = TK_PI Then
      Begin
        Inc(TxtPtr);
        FLdPi;
        PushNum;
        Want := 1;
      End
      Else If C = TK_FN Then
      Begin
        Inc(TxtPtr);
        ParseName;
        If VTyp <> 0 Then TypeErr;
        VNm1 := VNm1 Or $80;
        A := FindVar(False);
        If A = 0 Then BErr(BE_UNDEFFN);
        Expect($28);
        PushOp(OP_FN, 0, Lo(A), Hi(A));
      End
      Else If (C >= TK_SGN) And (C <= TK_MIDS) Then
      Begin
        Inc(TxtPtr);
        Expect($28);
        PushOp(OP_FUNC, 0, C, 0);
      End
      Else If IsAlpha(C) Then
      Begin
        ParseName;
        If GetC = $28 Then
        Begin
          Inc(TxtPtr);
          PushOp(OP_ARR, 0, VNm1, VNm2);
        End
        Else
        Begin
          PushVar;
          Want := 1;
        End;
      End
      Else SynErr;
    End
    Else
    Begin
      { operateur attendu }
      Op := 0;
      M := 0;
      If (C >= TK_PLUS) And (C <= TK_OR) Then
      Begin
        Case C Of
          TK_PLUS : Op := OP_ADD;
          TK_MINUS : Op := OP_SUB;
          TK_MUL : Op := OP_MUL;
          TK_DIV : Op := OP_DIV;
          TK_POW : Op := OP_POW;
          TK_AND : Op := OP_AND;
          TK_OR : Op := OP_OR;
        End;
        Inc(TxtPtr);
      End
      Else If (C >= TK_GT) And (C <= TK_LT) Then
      Begin
        Op := OP_REL;
        While (C >= TK_GT) And (C <= TK_LT) Do
        Begin
          If C = TK_GT Then M := M Or 1
          Else If C = TK_EQ Then M := M Or 2
          Else M := M Or 4;
          Inc(TxtPtr);
          C := GetC;
        End;
      End;
      If Op <> 0 Then
      Begin
        Reduce(OpPrec[Op]);
        PushOp(Op, M, 0, 0);
        Want := 0;
      End
      Else
      Begin
        Reduce(1);
        Op := 0;
        If OSp > Base Then Op := OStk[OSp - 1];
        If (C = $2C) And ((Op = OP_FUNC) Or (Op = OP_ARR)) Then
        Begin
          Inc(OCnt[OSp - 1]);
          Inc(TxtPtr);
          Want := 0;
        End
        Else If (C = $29) And (Op >= OP_PAREN) And (Op <= OP_FN) Then
        Begin
          Inc(TxtPtr);
          Dec(OSp);
          Case Op Of
            OP_FUNC : ApplyFunc(ONm1[OSp], OCnt[OSp] + 1);
            OP_ARR :
            Begin
              PopIdx(OCnt[OSp] + 1);
              VNm1 := ONm1[OSp];
              VNm2 := ONm2[OSp];
              VTyp := 0;
              If (VNm2 And $80) <> 0 Then
              Begin
                If (VNm1 And $80) <> 0 Then VTyp := 1 Else VTyp := $FF;
              End;
              PushElem(ArrElem(0));
            End;
            OP_FN :
            Begin
              { appel FN : la variable de la definition prend l'argument }
              If FnSp >= 4 Then BErr(BE_COMPLEX);
              A := Word(ONm2[OSp]) Shl 8 + ONm1[OSp];
              FnTxt[FnSp] := TxtPtr;
              TxtPtr := MemW[A];
              A := MemW[A + 2];
              FnVar[FnSp] := A;
              MemMove(A, Addr(FnVal) + FnSp * 5, 5);
              PopNum;
              FSt(A);
              Inc(FnSp);
              PushOp(OP_FNRET, 0, 0, 0);
              Want := 0;
            End;
          End;
        End
        Else If Op = OP_FNRET Then
        Begin
          { fin du corps d'une fonction FN }
          Dec(OSp);
          Dec(FnSp);
          A := FnVar[FnSp];
          MemMove(Addr(FnVal) + FnSp * 5, A, 5);
          TxtPtr := FnTxt[FnSp];
        End
        Else
        Begin
          If OSp <> Base Then SynErr;
          ExprTyp := VStk[VSp - 6];
          Exit;
        End;
      End;
    End;
  Until False;
End;

{ --- formes courantes --- }

Procedure EvalNum; Static;
Begin
  Eval;
  PopNum;
End;

Procedure EvalStr; Static;
Begin
  Eval;
  If ExprTyp = 0 Then TypeErr;
End;

Function EvalWord : Word; Static;
Begin
  EvalNum;
  EvalWord := FToWord;
End;

Function EvalByte : Byte; Static;
Begin
  EvalNum;
  EvalByte := FToByte;
End;

Function EvalInt : Integer; Static;
Begin
  EvalNum;
  EvalInt := FToInt;
End;

{ ,octet }
Function CommaByte : Byte; Static;
Begin
  Expect($2C);
  CommaByte := EvalByte;
End;

{ --- fonctions --- }

{ chaine temporaire faite des L octets a partir de l'adresse P du
  sommet de la pile (decalage Ofs), qui remplace les N valeurs du haut }
Procedure SubStr(Ofs, L, N : Byte);
Var Q : Word; I : Byte;
Begin
  I := VSp - N * 6;
  Q := StrAlloc(L);
  MemMove(Word(VStk[I + 3]) Shl 8 + VStk[I + 2] + Ofs, Q, L);
  VSp := I;
  PushStr(L, Q, 1);
End;

Procedure ApplyFunc(Tk, N : Byte); Static;
Var B, L, K : Byte; W, P : Word; I : Integer;
Begin
  If (Tk >= TK_LEFTS) Then
  Begin
    { LEFT$, RIGHT$, MID$ : chaine, nombre[, nombre] }
    If (N < 2) Or (N > 3) Or ((N = 3) And (Tk <> TK_MIDS)) Then SynErr;
    K := 255;
    If N = 3 Then
    Begin
      PopNum;
      K := FToByte;
    End;
    PopNum;
    B := FToByte;
    L := TopLen;
    If Tk = TK_LEFTS Then
    Begin
      If B > L Then B := L;
      SubStr(0, B, 1);
    End
    Else If Tk = TK_RIGHTS Then
    Begin
      If B > L Then B := L;
      SubStr(L - B, B, 1);
    End
    Else
    Begin
      If B = 0 Then QtyErr;
      Dec(B);
      If B >= L Then SubStr(0, 0, 1)
      Else
      Begin
        If K > L - B Then K := L - B;
        SubStr(B, K, 1);
      End;
    End;
    Exit;
  End;
  If N <> 1 Then SynErr;
  Case Tk Of
    TK_LEN :
    Begin
      L := TopLen;
      Dec(VSp, 6);
      FFromWord(L);
    End;
    TK_ASC :
    Begin
      L := TopLen;
      If L = 0 Then QtyErr;
      B := Mem[TopPtr];
      Dec(VSp, 6);
      FFromWord(B);
    End;
    TK_VAL :
    Begin
      L := TopLen;
      P := TopPtr;
      Dec(VSp, 6);
      If L = 0 Then
      Begin
        FZero;
        PushNum;
        Exit;
      End;
      B := Mem[P + L];
      Mem[P + L] := 0;
      FIn(P);
      Mem[P + L] := B;
    End;
    TK_STRS :
    Begin
      PopNum;
      L := FOut;
      P := StrAlloc(L);
      MemMove($0100, P, L);
      PushStr(L, P, 1);
      Exit;
    End;
    TK_CHRS :
    Begin
      PopNum;
      B := FToByte;
      P := StrAlloc(1);
      Mem[P] := B;
      PushStr(1, P, 1);
      Exit;
    End;
  Else
    PopNum;
    Case Tk Of
      TK_SGN : FFromInt(Integer(ShortSign(FSign)));
      TK_INT : FInt;
      TK_ABS : FAbs;
      TK_USR : Asm JSR $0310 End;
      TK_FRE :
      Begin
        Garbage;
        FFromInt(Integer(FreTop - StrEnd));
      End;
      TK_POS : FFromWord(Pntr);
      TK_SQR : FSqr;
      TK_RND : FRnd;
      TK_LOG : FLog;
      TK_EXP : FExp;
      TK_COS : FCos;
      TK_SIN : FSin;
      TK_TAN : FTan;
      TK_ATN : FAtn;
      TK_PEEK :
      Begin
        W := FToWord;
        FFromWord(Mem[W]);
      End;
    Else
      SynErr;
    End;
  End;
  PushNum;
End;
{ cible d'une affectation : VAdr, VTyp (TiTgt = 1 pour TI$) }
Procedure GetTarget; Static;
Var N1, N2, T, N : Byte;
Begin
  TiTgt := 0;
  ParseName;
  If GetC = $28 Then
  Begin
    Inc(TxtPtr);
    N1 := VNm1; N2 := VNm2; T := VTyp;
    N := 0;
    Repeat
      Eval;
      Inc(N);
    Until Not Accept($2C);
    Expect($29);
    PopIdx(N);
    VNm1 := N1; VNm2 := N2; VTyp := T;
    VAdr := ArrElem(0);
    Exit;
  End;
  If ((VNm1 = $54) And ((VNm2 And $7F) = $49)) Or ((VNm1 = $53) And (VNm2 = $54)) Then
  Begin
    If VNm2 <> ($49 Or $80) Then SynErr;
    TiTgt := 1;
    VAdr := 0;
    Exit;
  End;
  VAdr := FindVar(True);
End;

{ affecte la valeur au sommet de la pile a la cible }
Procedure Assign(A : Word; T, Ti : Byte); Static;
Begin
  If T = $FF Then
  Begin
    If VStk[VSp - 6] = 0 Then TypeErr;
    If Ti <> 0 Then
    Begin
      If TopLen <> 6 Then QtyErr;
      TiSet(TopPtr);
      Dec(VSp, 6);
    End
    Else StoreStr(A);
  End
  Else
  Begin
    PopNum;
    StoreNum(A, T);
  End;
End;

Procedure DoLet; Static;
Var A : Word; T, Ti : Byte;
Begin
  GetTarget;
  A := VAdr; T := VTyp; Ti := TiTgt;
  Expect(TK_EQ);
  Eval;
  Assign(A, T, Ti);
End;

{ ==================================================================== }
{ BASIC, banque 3 : PRINT, INPUT, GET, READ/DATA, DEF FN, fichiers      }
{ (OPEN, CLOSE, CMD, LOAD, SAVE, VERIFY), SYS                           }
{ ==================================================================== }

Segment Basic4;

{ cadre FOR de la variable V (0 : le premier) : rend sa base + 1, ou 0 ;
  les cadres FOR au-dessus sont retires }
Function FindFor(V : Word) : Byte; Static;
Var B : Byte;
Begin
  FindFor := 0;
  B := BSp;
  While B > 0 Do
  Begin
    If BStk[B - 1] <> TK_FOR Then Exit;
    Dec(B, FR_FOR);
    If (V = 0) Or ((BStk[B] = Lo(V)) And (BStk[B + 1] = Hi(V))) Then
    Begin
      BSp := B + FR_FOR;
      FindFor := B + 1;
      Exit;
    End;
  End;
End;

Procedure DoFor; Static;
Var A : Word; B, I : Byte;
Begin
  GetTarget;
  If VTyp <> 0 Then TypeErr;
  A := VAdr;
  Expect(TK_EQ);
  EvalNum;
  FSt(A);
  B := FindFor(A);
  If B <> 0 Then BSp := B - 1;
  If BSp > 128 - FR_FOR Then BErr(BE_MEMORY);
  B := BSp;
  Expect(TK_TO);
  EvalNum;
  FSt(Addr(BStk) + B + 7);
  If Accept(TK_STEP) Then EvalNum Else FFromWord(1);
  FSt(Addr(BStk) + B + 2);
  BStk[B] := Lo(A);
  BStk[B + 1] := Hi(A);
  SkipStmt;
  BStk[B + 12] := Lo(CurLin);
  BStk[B + 13] := Hi(CurLin);
  BStk[B + 14] := Lo(TxtPtr);
  BStk[B + 15] := Hi(TxtPtr);
  BStk[B + 16] := Direct;
  BStk[B + 17] := TK_FOR;
  BSp := B + FR_FOR;
End;

Procedure DoNext; Static;
Var A : Word; B, S, R : Byte;
Begin
  Repeat
    A := 0;
    If Not AtEnd Then
    Begin
      ParseName;
      A := FindVar(False);
      If A = 0 Then BErr(BE_NEXT);
    End;
    B := FindFor(A);
    If B = 0 Then BErr(BE_NEXT);
    Dec(B);
    A := Word(BStk[B + 1]) Shl 8 + BStk[B];
    FLd(Addr(BStk) + B + 2);
    S := FSign;
    FLdArg(A);
    FAdd;
    FSt(A);
    FLdArg(Addr(BStk) + B + 7);
    R := FCmp;
    { R : 1 si variable > limite }
    If ((S <> $FF) And (R = 1)) Or ((S = $FF) And (R = $FF)) Then
    Begin
      BSp := B;
      If Not Accept($2C) Then Exit;
    End
    Else
    Begin
      CurLin := Word(BStk[B + 13]) Shl 8 + BStk[B + 12];
      TxtPtr := Word(BStk[B + 15]) Shl 8 + BStk[B + 14];
      Direct := BStk[B + 16];
      Exit;
    End;
  Until False;
End;

Procedure DoDim; Static;
Var N1, N2, T, N : Byte; A : Word;
Begin
  Repeat
    ParseName;
    N1 := VNm1; N2 := VNm2; T := VTyp;
    Expect($28);
    N := 0;
    Repeat
      Eval;
      Inc(N);
    Until Not Accept($2C);
    Expect($29);
    PopIdx(N);
    VNm1 := N1; VNm2 := N2; VTyp := T;
    TmpW := ArrElem(1);
  Until Not Accept($2C);
End;

Procedure DoPoke; Static;
Var A : Word; B : Byte;
Begin
  A := EvalWord;
  B := CommaByte;
  Mem[A] := B;
End;

Procedure DoWait; Static;
Var A : Word; M, X : Byte;
Begin
  A := EvalWord;
  M := CommaByte;
  X := 0;
  If Accept($2C) Then X := EvalByte;
  While ((Mem[A] Xor X) And M) = 0 Do ;
End;
{ appel d'une routine du KERNAL par sa table de sauts ; rend 0 ou le
  numero d'erreur (retenue mise) }
Function KCall(A : Word) : Byte; Assembler;
Asm
  CALLS OpenW, CloseW, ChkinW, ChkoutW, ClrchnW, ClallW, LoadW, SaveW, BsoutW, BasinW, GetinW
  STA $14
  STX $15
  JSR @t
  BCC @ok
  CMP #0
  BNE @r
  LDA #9
@r:
  RTS
@ok:
  LDA #0
  RTS
@t:
  JMP ($0014)
End;

Procedure KCheck2(E : Byte); Static;
Begin
  If E <> 0 Then BErr(E);
End;

Function KChkOutB(L : Byte) : Byte; Assembler;
Asm
  CALLS ChkoutW
  TAX
  JSR $FFC9
  BCS @e
  LDA #0
@e:
End;

Function KChkInB(L : Byte) : Byte; Assembler;
Asm
  CALLS ChkinW
  TAX
  JSR $FFC6
  BCS @e
  LDA #0
@e:
End;

Function LoadCall(V : Byte) : Byte; Assembler;
Asm
  CALLS LoadW
  LDX $2B
  LDY $2C
  JSR $FFD5
  BCS @e
  STX $AE
  STY $AF
  LDA #0
@e:
End;

Function SaveCall : Byte; Assembler;
Asm
  CALLS SaveW
  LDA #$2B
  LDX $2D
  LDY $2E
  JSR $FFD8
  BCS @e
  LDA #0
@e:
End;

Procedure CloseCall(L : Byte); Assembler;
Asm
  CALLS CloseW
  JSR $FFC3
End;

Procedure KCheck(A : Word); Static;
Var E : Byte;
Begin
  E := KCall(A);
  If E <> 0 Then BErr(E);
End;

{ cherche la prochaine instruction DATA a partir de DatPtr }
Procedure SeekData;
Var P : Word; C, Q : Byte;
Begin
  If DatPtr = 0 Then
  Begin
    P := TxtTab;
    If MemW[P] = 0 Then BErr(BE_DATA);
    DatLin := MemW[P + 2];
    P := P + 4;
  End
  Else P := DatPtr;
  Q := 0;
  Repeat
    C := Mem[P];
    If C = 0 Then
    Begin
      If MemW[P + 1] = 0 Then
      Begin
        DatPtr := P;
        BErr(BE_DATA);
      End;
      DatLin := MemW[P + 3];
      P := P + 5;
      Q := 0;
    End
    Else
    Begin
      If C = $22 Then Q := Q Xor 1
      Else If Q = 0 Then
      Begin
        If C = TK_DATA Then
        Begin
          DatPtr := P + 1;
          DatIn := 1;
          Exit;
        End;
        If C = TK_REM Then
        Begin
          While Mem[P + 1] <> 0 Do Inc(P);
        End;
      End;
      Inc(P);
    End;
  Until False;
End;

{ lit un element (DATA ou ligne tapee) a l'adresse P vers la cible A/T ;
  rend l'adresse qui suit, ou 0 si le nombre est mal ecrit }
Function ReadItem(P, A : Word; T, Ti : Byte) : Word;
Var Q : Word; L : Byte;
Begin
  While Mem[P] = 32 Do Inc(P);
  If T = $FF Then
  Begin
    If Mem[P] = $22 Then
    Begin
      Inc(P);
      Q := P;
      While (Mem[P] <> 0) And (Mem[P] <> $22) Do Inc(P);
      L := Lo(P - Q);
      If Mem[P] = $22 Then Inc(P);
      While Mem[P] = 32 Do Inc(P);
    End
    Else
    Begin
      Q := P;
      While (Mem[P] <> 0) And (Mem[P] <> $2C) And (Mem[P] <> $3A) Do Inc(P);
      L := Lo(P - Q);
    End;
    PushStr(L, Q, 0);
    Assign(A, T, Ti);
  End
  Else
  Begin
    If (Mem[P] = 0) Or (Mem[P] = $2C) Or (Mem[P] = $3A) Then
    Begin
      FZero;
      Q := P;
    End
    Else Q := FIn(P);
    While Mem[Q] = 32 Do Inc(Q);
    If (Mem[Q] <> 0) And (Mem[Q] <> $2C) And (Mem[Q] <> $3A) Then
    Begin
      ReadItem := 0;
      Exit;
    End;
    StoreNum(A, T);
    P := Q;
  End;
  ReadItem := P;
End;

Procedure DoRead; Static;
Var A, P : Word; T, Ti : Byte;
Begin
  Repeat
    GetTarget;
    A := VAdr; T := VTyp; Ti := TiTgt;
    If DatIn = 0 Then SeekData;
    P := ReadItem(DatPtr, A, T, Ti);
    If P = 0 Then
    Begin
      CurLin := DatLin;
      Direct := 0;
      SynErr;
    End;
    If Mem[P] = $2C Then
    Begin
      DatPtr := P + 1;
      DatIn := 1;
    End
    Else
    Begin
      DatPtr := P;
      DatIn := 0;
    End;
  Until Not Accept($2C);
End;

Procedure SysCall; Assembler;
Asm
  CALLS OpenW, CloseW, ChkinW, ChkoutW, ClrchnW, ClallW, LoadW, SaveW, BsoutW, BasinW, GetinW
  CALLS KPlotSet, KPlotSync, ClrScr, KHome, ScanKey, KCint, KIoInit, KRestor
  LDA $030F
  PHA
  LDA $030C
  LDX $030D
  LDY $030E
  PLP
  JSR @t
  PHP
  STA $030C
  STX $030D
  STY $030E
  PLA
  STA $030F
  RTS
@t:
  JMP ($0014)
End;

Procedure DoSys; Static;
Begin
  Linnum := EvalWord;
  SysCall;
End;

Procedure PrintCore; Static;
Var C, N, Sep : Byte; I : Byte;
Begin
  Sep := 0;
  Repeat
    C := GetC;
    If (C = 0) Or (C = $3A) Then
    Begin
      If Sep = 0 Then PrCr;
      Exit;
    End;
    Sep := 0;
    If C = $3B Then
    Begin
      Inc(TxtPtr);
      Sep := 1;
    End
    Else If C = $2C Then
    Begin
      Inc(TxtPtr);
      Sep := 1;
      If Dflto = 3 Then
      Begin
        Repeat
          ChrOut(29);
        Until (Pntr Mod 10) = 0;
      End
      Else ChrOut(32);
    End
    Else If (C = TK_TAB) Or (C = TK_SPC) Then
    Begin
      Inc(TxtPtr);
      N := EvalByte;
      Expect($29);
      Sep := 1;
      If C = TK_TAB Then
      Begin
        If Dflto = 3 Then
        Begin
          If N > Pntr Then N := N - Pntr Else N := 0;
        End;
      End;
      If Dflto = 3 Then C := 29 Else C := 32;
      For I := 1 To N Do ChrOut(C);
    End
    Else
    Begin
      Eval;
      If ExprTyp = 0 Then
      Begin
        PopNum;
        PrintNum;
      End
      Else
      Begin
        N := TopLen;
        For I := 0 To N - 1 Do ChrOut(Mem[TopPtr + I]);
        Dec(VSp, 6);
      End;
    End;
  Until False;
End;

Procedure DoPrint; Static;
Begin
  PrintCore;
End;

Procedure DoPrintN; Static;
Var L : Byte;
Begin
  L := EvalByte;
  KCheck2(KChkOutB(L));
  Accept($2C);
  PrintCore;
  ClrChn;
End;

Procedure DoCmd; Static;
Var L : Byte;
Begin
  L := EvalByte;
  KCheck2(KChkOutB(L));
  Accept($2C);
  If Not AtEnd Then PrintCore;
End;

{ ligne tapee au clavier (ou lue sur le canal) dans le tampon $0200 }
Function ReadLine : Byte; Static;
Var C, I : Byte;
Begin
  I := 0;
  Repeat
    C := ChrIn;
    If C = 13 Then Break;
    If (Status And $40) <> 0 Then
      If Dfltn <> 0 Then
      Begin
        If I < 88 Then Begin Mem[$0200 + I] := C; Inc(I); End;
        Break;
      End;
    If I < 88 Then
    Begin
      Mem[$0200 + I] := C;
      Inc(I);
    End;
  Until False;
  Mem[$0200 + I] := 0;
  ReadLine := I;
End;

{ INPUT et INPUT# : F = 1 si lecture d'un fichier }
Procedure InputCore(F : Byte); Static;
Var A, P, Start : Word; T, Ti, Go : Byte;
Begin
  Start := TxtPtr;
  Repeat
    TxtPtr := Start;
    If F = 0 Then ChrOut($3F);
    If F = 0 Then ChrOut(32);
    ReadLine;
    P := $0200;
    Go := 1;
    Repeat
      GetTarget;
      A := VAdr; T := VTyp; Ti := TiTgt;
      If Mem[P] = 0 Then
      Begin
        { il manque des valeurs : nouvelle ligne }
        If F = 0 Then
        Begin
          ChrOut($3F); ChrOut($3F); ChrOut(32);
        End;
        ReadLine;
        P := $0200;
      End;
      P := ReadItem(P, A, T, Ti);
      If P = 0 Then
      Begin
        If F <> 0 Then BErr(BE_FILEDATA);
        PrStr('?REDO FROM START'#13);
        Go := 0;
        Break;
      End;
      If Mem[P] = $2C Then Inc(P);
    Until Not Accept($2C);
    If Go <> 0 Then
    Begin
      If (Mem[P] <> 0) And (F = 0) Then PrStr('?EXTRA IGNORED'#13);
      Exit;
    End;
  Until False;
End;

Procedure DoInput; Static;
Var I : Byte;
Begin
  If Direct <> 0 Then BErr(BE_DIRECT);
  If GetC = $22 Then
  Begin
    Eval;
    For I := 0 To TopLen - 1 Do ChrOut(Mem[TopPtr + I]);
    Dec(VSp, 6);
    Expect($3B);
  End;
  InputCore(0);
End;

Procedure DoInputN; Static;
Var L : Byte;
Begin
  If Direct <> 0 Then BErr(BE_DIRECT);
  L := EvalByte;
  Expect($2C);
  KCheck2(KChkInB(L));
  InputCore(1);
  ClrChn;
End;

Procedure DoGet; Static;
Var A, P : Word; T, Ti, C, F : Byte;
Begin
  If Direct <> 0 Then BErr(BE_DIRECT);
  F := 0;
  If Accept($23) Then
  Begin
    F := EvalByte;
    Expect($2C);
    KCheck2(KChkInB(F));
  End;
  Repeat
    GetTarget;
    A := VAdr; T := VTyp; Ti := TiTgt;
    C := GetIn;
    If T = $FF Then
    Begin
      If (C = 0) And (F = 0) Then PushStr(0, 0, 0)
      Else
      Begin
        P := StrAlloc(1);
        Mem[P] := C;
        PushStr(1, P, 1);
      End;
      Assign(A, T, Ti);
    End
    Else
    Begin
      If C = 0 Then FZero
      Else If IsDigit(C) Then FFromWord(C - $30)
      Else SynErr;
      StoreNum(A, T);
    End;
  Until Not Accept($2C);
  If F <> 0 Then ClrChn;
End;

Procedure DoDef; Static;
Var A, V : Word;
Begin
  If Direct <> 0 Then BErr(BE_DIRECT);
  Expect(TK_FN);
  ParseName;
  If VTyp <> 0 Then TypeErr;
  VNm1 := VNm1 Or $80;
  A := FindVar(True);
  Expect($28);
  ParseName;
  If VTyp <> 0 Then TypeErr;
  V := FindVar(True);
  Expect($29);
  Expect(TK_EQ);
  MemW[A] := TxtPtr;
  MemW[A + 2] := V;
  SkipStmt;
End;

{ parametres de LOAD, SAVE, VERIFY et OPEN : "nom",peripherique,sa }
Procedure FileParams(Dev : Byte); Static;
Var L : Byte; P : Word;
Begin
  Fnlen := 0;
  Fa := Dev;
  Sa := 0;
  If AtEnd Then Exit;
  EvalStr;
  Fnlen := TopLen;
  Fnadr := TopPtr;
  Dec(VSp, 6);
  If Accept($2C) Then
  Begin
    Fa := EvalByte;
    If Accept($2C) Then Sa := EvalByte;
  End;
End;

Procedure DoLoad(V : Byte); Static;
Var E : Byte;
Begin
  FileParams(1);
  If Direct <> 0 Then Msgflg := $80 Else Msgflg := 0;
  La := 0;
  E := LoadCall(V);
  If E <> 0 Then BErr(E);
  If V <> 0 Then
  Begin
    If (Status And $10) <> 0 Then BErr(BE_VERIFY);
    If Direct <> 0 Then PrStr(#13'OK');
    Exit;
  End;
  If (Status And $BF) <> 0 Then BErr(BE_LOAD);
  If Direct <> 0 Then
  Begin
    VarTab := MemW[$AE];
    TmpW := Relink;
    ClrVars;
    Restart;
  End;
  TmpW := Relink;
  ClrVars;
  TxtPtr := TxtTab - 1;
End;

Procedure DoSave; Static;
Var E : Byte;
Begin
  FileParams(1);
  If Direct <> 0 Then Msgflg := $80 Else Msgflg := 0;
  E := SaveCall;
  If E <> 0 Then BErr(E);
End;

Procedure DoOpen; Static;
Var L : Byte;
Begin
  L := EvalByte;
  Fnlen := 0;
  Fa := 0;
  Sa := $FF;
  If Accept($2C) Then
  Begin
    Fa := EvalByte;
    If Accept($2C) Then
    Begin
      Sa := EvalByte;
      If Accept($2C) Then
      Begin
        EvalStr;
        Fnlen := TopLen;
        Fnadr := TopPtr;
        Dec(VSp, 6);
      End;
    End;
  End;
  La := L;
  KCheck($FFC0);
End;

Procedure DoClose; Static;
Var L : Byte;
Begin
  L := EvalByte;
  CloseCall(L);
End;

Procedure DoLoad0; Static;
Begin
  DoLoad(0);
End;

Procedure DoVerify; Static;
Begin
  DoLoad(1);
End;

{ ==================================================================== }
{ BASIC, banque 0 : erreurs, lignes du programme, mots clefs, boucle    }
{ principale, instructions de controle, demarrage                       }
{ ==================================================================== }

Segment Basic;

Const
  KwTab : Array[0..255] Of Byte = (
    $45, $4E, $C4, $46, $4F, $D2, $4E, $45, $58, $D4, $44, $41, $54, $C1, $49, $4E,
    $50, $55, $54, $A3, $49, $4E, $50, $55, $D4, $44, $49, $CD, $52, $45, $41, $C4,
    $4C, $45, $D4, $47, $4F, $54, $CF, $52, $55, $CE, $49, $C6, $52, $45, $53, $54,
    $4F, $52, $C5, $47, $4F, $53, $55, $C2, $52, $45, $54, $55, $52, $CE, $52, $45,
    $CD, $53, $54, $4F, $D0, $4F, $CE, $57, $41, $49, $D4, $4C, $4F, $41, $C4, $53,
    $41, $56, $C5, $56, $45, $52, $49, $46, $D9, $44, $45, $C6, $50, $4F, $4B, $C5,
    $50, $52, $49, $4E, $54, $A3, $50, $52, $49, $4E, $D4, $43, $4F, $4E, $D4, $4C,
    $49, $53, $D4, $43, $4C, $D2, $43, $4D, $C4, $53, $59, $D3, $4F, $50, $45, $CE,
    $43, $4C, $4F, $53, $C5, $47, $45, $D4, $4E, $45, $D7, $54, $41, $42, $A8, $54,
    $CF, $46, $CE, $53, $50, $43, $A8, $54, $48, $45, $CE, $4E, $4F, $D4, $53, $54,
    $45, $D0, $AB, $AD, $AA, $AF, $DE, $41, $4E, $C4, $4F, $D2, $BE, $BD, $BC, $53,
    $47, $CE, $49, $4E, $D4, $41, $42, $D3, $55, $53, $D2, $46, $52, $C5, $50, $4F,
    $D3, $53, $51, $D2, $52, $4E, $C4, $4C, $4F, $C7, $45, $58, $D0, $43, $4F, $D3,
    $53, $49, $CE, $54, $41, $CE, $41, $54, $CE, $50, $45, $45, $CB, $4C, $45, $CE,
    $53, $54, $52, $A4, $56, $41, $CC, $41, $53, $C3, $43, $48, $52, $A4, $4C, $45,
    $46, $54, $A4, $52, $49, $47, $48, $54, $A4, $4D, $49, $44, $A4, $47, $CF, $00);
  ErrTab : Array[0..399] Of Byte = (
    $54, $4F, $4F, $20, $4D, $41, $4E, $59, $20, $46, $49, $4C, $45, $D3, $46, $49,
    $4C, $45, $20, $4F, $50, $45, $CE, $46, $49, $4C, $45, $20, $4E, $4F, $54, $20,
    $4F, $50, $45, $CE, $46, $49, $4C, $45, $20, $4E, $4F, $54, $20, $46, $4F, $55,
    $4E, $C4, $44, $45, $56, $49, $43, $45, $20, $4E, $4F, $54, $20, $50, $52, $45,
    $53, $45, $4E, $D4, $4E, $4F, $54, $20, $49, $4E, $50, $55, $54, $20, $46, $49,
    $4C, $C5, $4E, $4F, $54, $20, $4F, $55, $54, $50, $55, $54, $20, $46, $49, $4C,
    $C5, $4D, $49, $53, $53, $49, $4E, $47, $20, $46, $49, $4C, $45, $20, $4E, $41,
    $4D, $C5, $49, $4C, $4C, $45, $47, $41, $4C, $20, $44, $45, $56, $49, $43, $45,
    $20, $4E, $55, $4D, $42, $45, $D2, $4E, $45, $58, $54, $20, $57, $49, $54, $48,
    $4F, $55, $54, $20, $46, $4F, $D2, $53, $59, $4E, $54, $41, $D8, $52, $45, $54,
    $55, $52, $4E, $20, $57, $49, $54, $48, $4F, $55, $54, $20, $47, $4F, $53, $55,
    $C2, $4F, $55, $54, $20, $4F, $46, $20, $44, $41, $54, $C1, $49, $4C, $4C, $45,
    $47, $41, $4C, $20, $51, $55, $41, $4E, $54, $49, $54, $D9, $4F, $56, $45, $52,
    $46, $4C, $4F, $D7, $4F, $55, $54, $20, $4F, $46, $20, $4D, $45, $4D, $4F, $52,
    $D9, $55, $4E, $44, $45, $46, $27, $44, $20, $53, $54, $41, $54, $45, $4D, $45,
    $4E, $D4, $42, $41, $44, $20, $53, $55, $42, $53, $43, $52, $49, $50, $D4, $52,
    $45, $44, $49, $4D, $27, $44, $20, $41, $52, $52, $41, $D9, $44, $49, $56, $49,
    $53, $49, $4F, $4E, $20, $42, $59, $20, $5A, $45, $52, $CF, $49, $4C, $4C, $45,
    $47, $41, $4C, $20, $44, $49, $52, $45, $43, $D4, $54, $59, $50, $45, $20, $4D,
    $49, $53, $4D, $41, $54, $43, $C8, $53, $54, $52, $49, $4E, $47, $20, $54, $4F,
    $4F, $20, $4C, $4F, $4E, $C7, $46, $49, $4C, $45, $20, $44, $41, $54, $C1, $46,
    $4F, $52, $4D, $55, $4C, $41, $20, $54, $4F, $4F, $20, $43, $4F, $4D, $50, $4C,
    $45, $D8, $43, $41, $4E, $27, $54, $20, $43, $4F, $4E, $54, $49, $4E, $55, $C5,
    $55, $4E, $44, $45, $46, $27, $44, $20, $46, $55, $4E, $43, $54, $49, $4F, $CE,
    $56, $45, $52, $49, $46, $D9, $4C, $4F, $41, $C4, $42, $52, $45, $41, $CB, $00);

Procedure BErr(N : Byte); NoReturn; Static;
Var P : Word;
Begin
  ClrChn;
  NoCr := 0;
  VSp := 0;
  OSp := 0;
  FnSp := 0;
  PrCr;
  P := Addr(ErrTab);
  While N > 1 Do
  Begin
    While (Mem[P] And $80) = 0 Do Inc(P);
    Inc(P);
    Dec(N);
  End;
  ChrOut($3F);
  PrBits(P);
  PrStr('  ERROR');
  If Direct = 0 Then
  Begin
    PrStr(' IN ');
    PrWord(CurLin);
  End;
  Restart;
End;

{ numero de ligne (0 a 63999) }
Function GetLineNum : Word;
Var W : Word; C : Byte;
Begin
  W := 0;
  C := GetC;
  If Not IsDigit(C) Then SynErr;
  While IsDigit(C) Do
  Begin
    If W >= 6400 Then SynErr;
    W := W * 10 + (C - $30);
    Inc(TxtPtr);
    C := Mem[TxtPtr];
  End;
  GetLineNum := W;
End;

{ lignes : chainage a partir de TxtTab, rend la fin du programme }
Function Relink : Word;
Var P, Q : Word;
Begin
  P := TxtTab;
  While MemW[P] <> 0 Do
  Begin
    Q := P + 4;
    While Mem[Q] <> 0 Do Inc(Q);
    Inc(Q);
    MemW[P] := Q;
    P := Q;
  End;
  Relink := P + 2;
End;

{ premiere ligne dont le numero est >= N (adresse du chainage) }
Function FindLine(N : Word) : Word;
Var P : Word;
Begin
  P := TxtTab;
  While (MemW[P] <> 0) And (MemW[P + 2] < N) Do P := MemW[P];
  FindLine := P;
End;
Procedure ClrVars; Static;
Begin
  CloseAll;
  AryTab := VarTab;
  StrEnd := VarTab;
  FreTop := MemSiz;
  BSp := 0;
  DatPtr := 0;
  DatIn := 0;
  ContOk := 0;
  FnSp := 0;
End;
{ ligne N : TXTPTR sur l'octet nul qui la precede (voir Execute) }
Procedure GotoLine(N : Word); Static;
Var P : Word;
Begin
  P := FindLine(N);
  If (MemW[P] = 0) Or (MemW[P + 2] <> N) Then BErr(BE_UNDEF);
  TxtPtr := P - 1;
  Direct := 0;
End;

Procedure DoGoto; Static;
Begin
  GotoLine(GetLineNum);
End;

Procedure PushFrame(T : Byte); Static;
Begin
  BStk[BSp] := Lo(CurLin);
  BStk[BSp + 1] := Hi(CurLin);
  BStk[BSp + 2] := Lo(TxtPtr);
  BStk[BSp + 3] := Hi(TxtPtr);
  BStk[BSp + 4] := Direct;
  BStk[BSp + 5] := T;
  Inc(BSp, 6);
End;

Procedure PopFrame; Static;
Begin
  Dec(BSp, 6);
  CurLin := Word(BStk[BSp + 1]) Shl 8 + BStk[BSp];
  TxtPtr := Word(BStk[BSp + 3]) Shl 8 + BStk[BSp + 2];
  Direct := BStk[BSp + 4];
End;

Procedure DoGosub; Static;
Var N : Word;
Begin
  N := GetLineNum;
  If BSp > 128 - FR_GOSUB Then BErr(BE_MEMORY);
  SkipStmt;
  PushFrame(TK_GOSUB);
  GotoLine(N);
End;

Procedure DoReturn; Static;
Begin
  Repeat
    If BSp = 0 Then BErr(BE_RETURN);
    If BStk[BSp - 1] = TK_GOSUB Then Break;
    If BStk[BSp - 1] <> TK_FOR Then BErr(BE_RETURN);
    Dec(BSp, FR_FOR);
  Until False;
  PopFrame;
End;

Procedure DoIf; Static;
Var C : Byte;
Begin
  Eval;
  If ExprTyp = 0 Then
  Begin
    PopNum;
    C := FacExp;
  End
  Else
  Begin
    C := TopLen;
    Dec(VSp, 6);
  End;
  If C = 0 Then
  Begin
    SkipLine;
    Exit;
  End;
  C := GetC;
  If C = TK_GOTO Then
  Begin
    Inc(TxtPtr);
    DoGoto;
  End
  Else
  Begin
    Expect(TK_THEN);
    If IsDigit(GetC) Then DoGoto
    Else Again := 1;
  End;
End;

Procedure DoOn; Static;
Var N : Byte; T : Byte; L : Word;
Begin
  N := EvalByte;
  T := GetC;
  If (T <> TK_GOTO) And (T <> TK_GOSUB) Then SynErr;
  Inc(TxtPtr);
  Repeat
    L := GetLineNum;
    Dec(N);
    If N = 0 Then
    Begin
      If T = TK_GOTO Then GotoLine(L)
      Else
      Begin
        If BSp > 128 - FR_GOSUB Then BErr(BE_MEMORY);
        SkipStmt;
        PushFrame(TK_GOSUB);
        GotoLine(L);
      End;
      Exit;
    End;
  Until Not Accept($2C);
End;

Procedure DoRestore; Static;
Begin
  DatPtr := 0;
  DatIn := 0;
End;

Procedure DoData; Static;
Begin
  SkipStmt;
End;

Procedure DoRem; Static;
Begin
  SkipLine;
End;

Procedure DoEnd(S : Byte); Static;
Begin
  If Direct = 0 Then
  Begin
    OldLin := CurLin;
    OldTxt := TxtPtr;
    ContOk := 1;
  End;
  If S <> 0 Then
  Begin
    ClrChn;
    PrCr;
    PrStr('BREAK');
    If Direct = 0 Then
    Begin
      PrStr(' IN ');
      PrWord(CurLin);
    End;
  End;
  Restart;
End;

Procedure DoCont; Static;
Begin
  If ContOk = 0 Then BErr(BE_CONT);
  CurLin := OldLin;
  TxtPtr := OldTxt;
  Direct := 0;
  Again := 1;
End;

Procedure DoClr; Static;
Begin
  ClrVars;
End;

Procedure DoNew; Static;
Begin
  Mem[TxtTab] := 0;
  Mem[TxtTab + 1] := 0;
  VarTab := TxtTab + 2;
  ClrVars;
  Restart;
End;

Procedure DoRun; Static;
Begin
  ClrVars;
  If IsDigit(GetC) Then DoGoto
  Else
  Begin
    TxtPtr := TxtTab - 1;
    Direct := 0;
  End;
End;

Procedure PrKeyword(C : Byte);
Var P : Word;
Begin
  P := Addr(KwTab);
  C := C - $80;
  While C > 0 Do
  Begin
    While (Mem[P] And $80) = 0 Do Inc(P);
    Inc(P);
    Dec(C);
  End;
  PrBits(P);
End;

Procedure DoList;
Var A, B, P : Word; C, Q : Byte;
Begin
  A := 0;
  B := $FFFF;
  If IsDigit(GetC) Then
  Begin
    A := GetLineNum;
    B := A;
  End;
  If Accept(TK_MINUS) Then
  Begin
    B := $FFFF;
    If IsDigit(GetC) Then B := GetLineNum;
  End;
  P := FindLine(A);
  While (MemW[P] <> 0) And (MemW[P + 2] <= B) Do
  Begin
    If StKey = $7F Then
    Begin
      Ndx := 0;
      Break;
    End;
    PrCr;
    PrWord(MemW[P + 2]);
    ChrOut(32);
    P := P + 4;
    Q := 0;
    Repeat
      C := Mem[P];
      If C = 0 Then Break;
      If C = $22 Then Q := Q Xor 1;
      If (C >= $80) And (C <> $FF) And (Q = 0) Then PrKeyword(C)
      Else ChrOut(C);
      Inc(P);
    Until False;
    Inc(P);
  End;
  Restart;
End;

Procedure DoEnd0; Static;
Begin
  DoEnd(0);
End;

Procedure DoStop; Static;
Begin
  DoEnd(1);
End;

{ table des instructions (jetons $80 a $A2) }
Procedure StmtTab; Assembler;
Asm
  DW DoEnd0, DoFor, DoNext, DoData, DoInputN, DoInput, DoDim, DoRead
  DW DoLet, DoGoto, DoRun, DoIf, DoRestore, DoGosub, DoReturn, DoRem
  DW DoStop, DoOn, DoWait, DoLoad0, DoSave, DoVerify, DoDef, DoPoke
  DW DoPrintN, DoPrint, DoCont, DoList, DoClr, DoCmd, DoSys, DoOpen
  DW DoClose, DoGet, DoNew
End;

Procedure StmtJump(T : Byte); Assembler;
Asm
  ASL A
  TAX
  LDA StmtTab,X
  STA TmpW
  LDA StmtTab+1,X
  STA TmpW+1
  JMP (TmpW)
End;

Procedure ExecStmt; Static;
Var C : Byte;
Begin
  C := GetC;
  If IsAlpha(C) Then
  Begin
    DoLet;
    Exit;
  End;
  Inc(TxtPtr);
  If (C >= $80) And (C <= TK_NEW) Then StmtJump(C - $80)
  Else If C = TK_GO Then
  Begin
    Expect(TK_TO);
    DoGoto;
  End
  Else SynErr;
End;
{ execution a partir de TXTPTR (ligne directe ou programme) }
Procedure Execute; Static;
Var C : Byte; P : Word;
Begin
  Repeat
    If StKey = $7F Then
    Begin
      Ndx := 0;
      DoEnd(1);
    End;
    C := GetC;
    If C = 0 Then
    Begin
      If Direct <> 0 Then Exit;
      P := TxtPtr + 1;
      If MemW[P] = 0 Then
      Begin
        Direct := 1;
        Exit;
      End;
      CurLin := MemW[P + 2];
      TxtPtr := P + 4;
    End
    Else If C = $3A Then Inc(TxtPtr)
    Else
    Begin
      Again := 0;
      VSp := 0;
      OSp := 0;
      ExecStmt;
      If Again = 0 Then
      Begin
        C := GetC;
        If (C <> 0) And (C <> $3A) Then SynErr;
      End;
    End;
  Until False;
End;

{ conversion des mots clefs en jetons, sur place dans le tampon $0200 ;
  rend la longueur }
Function Crunch(P : Word) : Byte;
Var I, O, C, J, T, Md : Byte; K : Word; D : Byte;
Begin
  I := 0;
  O := 0;
  Md := 0;          { 1 : chaine, 2 : DATA, 3 : REM }
  Repeat
    C := Mem[P + I];
    If C = 0 Then Break;
    If Md = 3 Then
    Begin
      Mem[P + O] := C; Inc(O); Inc(I);
      Continue;
    End;
    If C = $22 Then
    Begin
      If Md = 1 Then Md := 0
      Else If Md = 0 Then Md := 1
      Else If Md = 2 Then Md := 4
      Else If Md = 4 Then Md := 2;
      Mem[P + O] := C; Inc(O); Inc(I);
      Continue;
    End;
    If (Md = 1) Or (Md = 4) Then
    Begin
      Mem[P + O] := C; Inc(O); Inc(I);
      Continue;
    End;
    If Md = 2 Then
    Begin
      If C = $3A Then Md := 0;
      Mem[P + O] := C; Inc(O); Inc(I);
      Continue;
    End;
    If C = $3F Then
    Begin
      Mem[P + O] := TK_PRINT; Inc(O); Inc(I);
      Continue;
    End;
    If ((C >= $30) And (C <= $3B)) Or (C = 32) Or (C >= $80) Then
    Begin
      Mem[P + O] := C; Inc(O); Inc(I);
      Continue;
    End;
    { recherche d'un mot clef }
    K := Addr(KwTab);
    T := $80;
    J := 0;
    Repeat
      D := Mem[P + I + J] - Mem[K];
      If D = 0 Then
      Begin
        If (Mem[K] And $80) <> 0 Then Break;
        Inc(J);
        Inc(K);
      End
      Else If D = $80 Then Break
      Else
      Begin
        While (Mem[K] And $80) = 0 Do Inc(K);
        Inc(K);
        Inc(T);
        J := 0;
        If Mem[K] = 0 Then
        Begin
          T := 0;
          Break;
        End;
      End;
    Until False;
    If T = 0 Then
    Begin
      Mem[P + O] := C; Inc(O); Inc(I);
    End
    Else
    Begin
      Mem[P + O] := T;
      Inc(O);
      I := I + J + 1;
      If T = TK_DATA Then Md := 2
      Else If T = TK_REM Then Md := 3;
    End;
  Until False;
  Mem[P + O] := 0;
  Crunch := O;
End;

{ ligne numerotee tapee : insertion, remplacement ou suppression }
Procedure EditLine;
Var N, P, E, Sz : Word; L, S : Byte;
Begin
  TxtPtr := $0200;
  N := GetLineNum;
  While Mem[TxtPtr] = 32 Do Inc(TxtPtr);
  S := Lo(TxtPtr - $0200);
  L := 0;
  While Mem[TxtPtr + L] <> 0 Do Inc(L);
  E := Relink;
  P := FindLine(N);
  If (MemW[P] <> 0) And (MemW[P + 2] = N) Then
  Begin
    Sz := MemW[P] - P;
    MemMove(P + Sz, P, E - (P + Sz));
    E := E - Sz;
    Mem[E - 2] := 0;
    Mem[E - 1] := 0;
  End;
  If L <> 0 Then
  Begin
    Sz := L + 5;
    If E + Sz + 64 > FreTop Then
    Begin
      VarTab := E;
      BErr(BE_MEMORY);
    End;
    MemMove(P, P + Sz, E - P);
    MemW[P] := 1;
    MemW[P + 2] := N;
    MemMove($0200 + S, P + 4, L + 1);
    E := E + Sz;
  End;
  VarTab := Relink;
  ClrVars;
End;

Procedure MainLoop; Forward; Static;

{ remet l'entree au clavier (la sortie de CMD est conservee) }
Procedure ClrChnIn; Static;
Begin
  If Dfltn <> 0 Then
  Begin
    If Dflto = 3 Then ClrChn
    Else Dfltn := 0;
  End;
End;

Procedure ReadyLoop; Static;
Begin
  ClrChnIn;
  Direct := 1;
  PrStr(#13'READY.'#13);
  MainLoop;
End;

Procedure MainLoop; Static;
Var L : Byte;
Begin
  Repeat
    Direct := 1;
    VSp := 0;
    OSp := 0;
    FnSp := 0;
    L := ReadLine;
    If L = 0 Then Continue;
    Crunch($0200);
    TxtPtr := $0200;
    If IsDigit(GetC) Then
    Begin
      EditLine;
      Continue;
    End;
    Execute;
    Restart;
  Until False;
End;


Const
  BasVecInit : Array[0..11] Of Byte = (
    $8B, $E3, $83, $A4, $7C, $A5, $1A, $A7, $E4, $A7, $86, $AE);

Procedure InitBasic; Static;
Var I : Byte;
Begin
  For I := 0 To 11 Do Mem[$0300 + I] := BasVecInit[I];
  Mem[$0310] := $4C;
  Mem[$0311] := $48;
  Mem[$0312] := $B2;
  Mem[$8B] := $80;
  Mem[$8C] := $4F;
  Mem[$8D] := $C7;
  Mem[$8E] := $52;
  Mem[$8F] := $58;
  TxtTab := MemStrK + 1;
  MemSiz := MemSizK;
  Mem[TxtTab - 1] := 0;
  Mem[TxtTab] := 0;
  Mem[TxtTab + 1] := 0;
  VarTab := TxtTab + 2;
  ClrVars;
  Direct := 1;
  OldLin := 0;
End;

Procedure BasCold; Static;
Begin
  Asm
    LDX #$FF
    TXS
  End;
  InitBasic;
  PrStr(#13'    **** OS2-ZERO 64 BASIC V2 ****'#13#13' 64K RAM  ');
  PrWord(MemSiz - TxtTab);
  PrStr(' OCTETS BASIC LIBRES'#13);
  Restart;
End;

Procedure BasWarm; Static;
Begin
  Asm
    LDX #$FF
    TXS
  End;
  ClrChn;
  Mem[$13] := 0;
  Restart;
End;

{ points d'entree aux adresses habituelles, pour les programmes qui
  les appellent }
Procedure BasVectors; Assembler; Org $A000;
Asm
  DW BasCold
  DW BasWarm
End;

Procedure OrgReady; Assembler; Org $A474;
Asm
  JMP Restart
End;

Procedure OrgLink; Assembler; Org $A533;
Asm
  JMP Relink
End;

Procedure OrgClr; Assembler; Org $A659;
Asm
  JMP ClrVars
End;

Procedure PrintAY; Static;
Begin
  While Mem[TmpW] <> 0 Do
  Begin
    ChrOut(Mem[TmpW]);
    Inc(TmpW);
  End;
End;

Procedure OrgStrOut; Assembler; Org $AB1E;
Asm
  STA TmpW
  STY TmpW+1
  JMP PrintAY
End;

Procedure LinPrt(W : Word); Static;
Begin
  PrWord(W);
End;

Procedure OrgLinPrt; Assembler; Org $BDCD;
Asm
  TAY
  TXA
  PHA
  TYA
  TAX
  PLA
  JMP LinPrt
End;

Procedure OrgQty; Assembler; Org $B248;
Asm
  JMP QtyErr
End;

Procedure OrgErr; Assembler; Org $A437;
Asm
  TXA
  JMP BErr
End;

{ ==================================================================== }
{ Police 8x8 (4096 octets, a $D000 pour le VIC-II) : jeu majuscules/    }
{ graphiques puis jeu minuscules/majuscules, chacun en 128 caracteres  }
{ normaux suivis des memes en inverse. Lettres et signes : police 8x8  }
{ d'OS2-Zero ; caracteres graphiques dessines pour la ROM maison.      }
{ ==================================================================== }

Segment Chars;

Const
  CharRom : Array[0..4095] Of Byte = (
    $7C, $C6, $DE, $DE, $DC, $C0, $7C, $00, $18, $3C, $66, $66, $7E, $66, $66, $00,
    $7C, $66, $66, $7C, $66, $66, $7C, $00, $3C, $66, $60, $60, $60, $66, $3C, $00,
    $78, $6C, $66, $66, $66, $6C, $78, $00, $7E, $60, $60, $7C, $60, $60, $7E, $00,
    $7E, $60, $60, $7C, $60, $60, $60, $00, $3C, $66, $60, $6E, $66, $66, $3E, $00,
    $66, $66, $66, $7E, $66, $66, $66, $00, $3C, $18, $18, $18, $18, $18, $3C, $00,
    $1E, $0C, $0C, $0C, $0C, $6C, $38, $00, $66, $6C, $78, $70, $78, $6C, $66, $00,
    $60, $60, $60, $60, $60, $60, $7E, $00, $C6, $EE, $FE, $D6, $C6, $C6, $C6, $00,
    $66, $76, $7E, $7E, $6E, $66, $66, $00, $3C, $66, $66, $66, $66, $66, $3C, $00,
    $7C, $66, $66, $7C, $60, $60, $60, $00, $3C, $66, $66, $66, $6E, $6C, $36, $00,
    $7C, $66, $66, $7C, $78, $6C, $66, $00, $3C, $66, $60, $3C, $06, $66, $3C, $00,
    $7E, $18, $18, $18, $18, $18, $18, $00, $66, $66, $66, $66, $66, $66, $3C, $00,
    $66, $66, $66, $66, $66, $3C, $18, $00, $C6, $C6, $C6, $D6, $FE, $EE, $C6, $00,
    $66, $66, $3C, $18, $3C, $66, $66, $00, $66, $66, $66, $3C, $18, $18, $18, $00,
    $7E, $06, $0C, $18, $30, $60, $7E, $00, $3C, $30, $30, $30, $30, $30, $3C, $00,
    $38, $6C, $60, $F0, $60, $66, $FC, $00, $3C, $0C, $0C, $0C, $0C, $0C, $3C, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $18, $3C, $3C, $18, $18, $00, $18, $00,
    $66, $66, $24, $00, $00, $00, $00, $00, $6C, $6C, $FE, $6C, $FE, $6C, $6C, $00,
    $10, $7C, $C4, $78, $16, $F8, $10, $00, $C2, $C6, $0C, $18, $30, $66, $C6, $00,
    $38, $6C, $38, $76, $DC, $CC, $76, $00, $18, $18, $30, $00, $00, $00, $00, $00,
    $0C, $18, $30, $30, $30, $18, $0C, $00, $30, $18, $0C, $0C, $0C, $18, $30, $00,
    $00, $66, $3C, $FF, $3C, $66, $00, $00, $00, $18, $18, $7E, $18, $18, $00, $00,
    $00, $00, $00, $00, $00, $18, $18, $30, $00, $00, $00, $7E, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $18, $18, $00, $03, $06, $0C, $18, $30, $60, $C0, $00,
    $3C, $66, $6E, $7E, $76, $66, $3C, $00, $18, $38, $18, $18, $18, $18, $7E, $00,
    $3C, $66, $06, $0C, $38, $60, $7E, $00, $3C, $66, $06, $1C, $06, $66, $3C, $00,
    $0C, $1C, $3C, $6C, $7E, $0C, $0C, $00, $7E, $60, $7C, $06, $06, $66, $3C, $00,
    $1C, $30, $60, $7C, $66, $66, $3C, $00, $7E, $06, $0C, $18, $30, $30, $30, $00,
    $3C, $66, $66, $3C, $66, $66, $3C, $00, $3C, $66, $66, $3E, $06, $0C, $38, $00,
    $00, $18, $18, $00, $18, $18, $00, $00, $00, $18, $18, $00, $18, $18, $30, $00,
    $0C, $18, $30, $60, $30, $18, $0C, $00, $00, $00, $7E, $00, $7E, $00, $00, $00,
    $60, $30, $18, $0C, $18, $30, $60, $00, $3C, $66, $06, $0C, $18, $00, $18, $00,
    $00, $00, $00, $FF, $FF, $00, $00, $00, $18, $3C, $7E, $FF, $FF, $18, $3C, $00,
    $18, $18, $18, $18, $18, $18, $18, $18, $00, $00, $00, $FF, $FF, $00, $00, $00,
    $00, $00, $FF, $FF, $00, $00, $00, $00, $00, $FF, $FF, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $FF, $FF, $00, $00, $30, $30, $30, $30, $30, $30, $30, $30,
    $0C, $0C, $0C, $0C, $0C, $0C, $0C, $0C, $00, $00, $00, $E0, $F0, $18, $18, $18,
    $18, $18, $18, $0F, $07, $00, $00, $00, $18, $18, $18, $F0, $E0, $00, $00, $00,
    $C0, $C0, $C0, $C0, $C0, $C0, $FF, $FF, $C0, $E0, $70, $38, $1C, $0E, $07, $03,
    $03, $07, $0E, $1C, $38, $70, $E0, $C0, $FF, $FF, $C0, $C0, $C0, $C0, $C0, $C0,
    $FF, $FF, $03, $03, $03, $03, $03, $03, $00, $3C, $7E, $7E, $7E, $7E, $3C, $00,
    $00, $00, $00, $00, $00, $FF, $FF, $00, $66, $FF, $FF, $FF, $7E, $3C, $18, $00,
    $60, $60, $60, $60, $60, $60, $60, $60, $00, $00, $00, $07, $0F, $18, $18, $18,
    $C3, $E7, $7E, $3C, $3C, $7E, $E7, $C3, $00, $3C, $66, $42, $42, $66, $3C, $00,
    $18, $3C, $18, $66, $66, $18, $3C, $00, $06, $06, $06, $06, $06, $06, $06, $06,
    $18, $3C, $7E, $FF, $7E, $3C, $18, $00, $18, $18, $18, $FF, $FF, $18, $18, $18,
    $C0, $C0, $30, $30, $C0, $C0, $30, $30, $18, $18, $18, $18, $18, $18, $18, $18,
    $00, $00, $00, $00, $00, $00, $00, $00, $FF, $7F, $3F, $1F, $0F, $07, $03, $01,
    $00, $00, $00, $00, $00, $00, $00, $00, $F0, $F0, $F0, $F0, $F0, $F0, $F0, $F0,
    $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $FF, $80, $80, $80, $80, $80, $80, $80, $80,
    $CC, $CC, $33, $33, $CC, $CC, $33, $33, $01, $01, $01, $01, $01, $01, $01, $01,
    $00, $00, $00, $00, $CC, $CC, $33, $33, $FF, $FE, $FC, $F8, $F0, $E0, $C0, $80,
    $03, $03, $03, $03, $03, $03, $03, $03, $18, $18, $18, $1F, $1F, $18, $18, $18,
    $00, $00, $00, $00, $0F, $0F, $0F, $0F, $18, $18, $18, $1F, $1F, $00, $00, $00,
    $00, $00, $00, $F8, $F8, $18, $18, $18, $00, $00, $00, $00, $00, $00, $FF, $FF,
    $00, $00, $00, $1F, $1F, $18, $18, $18, $18, $18, $18, $FF, $FF, $00, $00, $00,
    $00, $00, $00, $FF, $FF, $18, $18, $18, $18, $18, $18, $F8, $F8, $18, $18, $18,
    $C0, $C0, $C0, $C0, $C0, $C0, $C0, $C0, $E0, $E0, $E0, $E0, $E0, $E0, $E0, $E0,
    $07, $07, $07, $07, $07, $07, $07, $07, $FF, $FF, $00, $00, $00, $00, $00, $00,
    $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $FF, $FF, $FF,
    $00, $01, $03, $86, $CC, $78, $30, $00, $00, $00, $00, $00, $F0, $F0, $F0, $F0,
    $0F, $0F, $0F, $0F, $00, $00, $00, $00, $18, $18, $18, $F8, $F8, $00, $00, $00,
    $F0, $F0, $F0, $F0, $00, $00, $00, $00, $F0, $F0, $F0, $F0, $0F, $0F, $0F, $0F,
    $83, $39, $21, $21, $23, $3F, $83, $FF, $E7, $C3, $99, $99, $81, $99, $99, $FF,
    $83, $99, $99, $83, $99, $99, $83, $FF, $C3, $99, $9F, $9F, $9F, $99, $C3, $FF,
    $87, $93, $99, $99, $99, $93, $87, $FF, $81, $9F, $9F, $83, $9F, $9F, $81, $FF,
    $81, $9F, $9F, $83, $9F, $9F, $9F, $FF, $C3, $99, $9F, $91, $99, $99, $C1, $FF,
    $99, $99, $99, $81, $99, $99, $99, $FF, $C3, $E7, $E7, $E7, $E7, $E7, $C3, $FF,
    $E1, $F3, $F3, $F3, $F3, $93, $C7, $FF, $99, $93, $87, $8F, $87, $93, $99, $FF,
    $9F, $9F, $9F, $9F, $9F, $9F, $81, $FF, $39, $11, $01, $29, $39, $39, $39, $FF,
    $99, $89, $81, $81, $91, $99, $99, $FF, $C3, $99, $99, $99, $99, $99, $C3, $FF,
    $83, $99, $99, $83, $9F, $9F, $9F, $FF, $C3, $99, $99, $99, $91, $93, $C9, $FF,
    $83, $99, $99, $83, $87, $93, $99, $FF, $C3, $99, $9F, $C3, $F9, $99, $C3, $FF,
    $81, $E7, $E7, $E7, $E7, $E7, $E7, $FF, $99, $99, $99, $99, $99, $99, $C3, $FF,
    $99, $99, $99, $99, $99, $C3, $E7, $FF, $39, $39, $39, $29, $01, $11, $39, $FF,
    $99, $99, $C3, $E7, $C3, $99, $99, $FF, $99, $99, $99, $C3, $E7, $E7, $E7, $FF,
    $81, $F9, $F3, $E7, $CF, $9F, $81, $FF, $C3, $CF, $CF, $CF, $CF, $CF, $C3, $FF,
    $C7, $93, $9F, $0F, $9F, $99, $03, $FF, $C3, $F3, $F3, $F3, $F3, $F3, $C3, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $E7, $C3, $C3, $E7, $E7, $FF, $E7, $FF,
    $99, $99, $DB, $FF, $FF, $FF, $FF, $FF, $93, $93, $01, $93, $01, $93, $93, $FF,
    $EF, $83, $3B, $87, $E9, $07, $EF, $FF, $3D, $39, $F3, $E7, $CF, $99, $39, $FF,
    $C7, $93, $C7, $89, $23, $33, $89, $FF, $E7, $E7, $CF, $FF, $FF, $FF, $FF, $FF,
    $F3, $E7, $CF, $CF, $CF, $E7, $F3, $FF, $CF, $E7, $F3, $F3, $F3, $E7, $CF, $FF,
    $FF, $99, $C3, $00, $C3, $99, $FF, $FF, $FF, $E7, $E7, $81, $E7, $E7, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $E7, $E7, $CF, $FF, $FF, $FF, $81, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $E7, $E7, $FF, $FC, $F9, $F3, $E7, $CF, $9F, $3F, $FF,
    $C3, $99, $91, $81, $89, $99, $C3, $FF, $E7, $C7, $E7, $E7, $E7, $E7, $81, $FF,
    $C3, $99, $F9, $F3, $C7, $9F, $81, $FF, $C3, $99, $F9, $E3, $F9, $99, $C3, $FF,
    $F3, $E3, $C3, $93, $81, $F3, $F3, $FF, $81, $9F, $83, $F9, $F9, $99, $C3, $FF,
    $E3, $CF, $9F, $83, $99, $99, $C3, $FF, $81, $F9, $F3, $E7, $CF, $CF, $CF, $FF,
    $C3, $99, $99, $C3, $99, $99, $C3, $FF, $C3, $99, $99, $C1, $F9, $F3, $C7, $FF,
    $FF, $E7, $E7, $FF, $E7, $E7, $FF, $FF, $FF, $E7, $E7, $FF, $E7, $E7, $CF, $FF,
    $F3, $E7, $CF, $9F, $CF, $E7, $F3, $FF, $FF, $FF, $81, $FF, $81, $FF, $FF, $FF,
    $9F, $CF, $E7, $F3, $E7, $CF, $9F, $FF, $C3, $99, $F9, $F3, $E7, $FF, $E7, $FF,
    $FF, $FF, $FF, $00, $00, $FF, $FF, $FF, $E7, $C3, $81, $00, $00, $E7, $C3, $FF,
    $E7, $E7, $E7, $E7, $E7, $E7, $E7, $E7, $FF, $FF, $FF, $00, $00, $FF, $FF, $FF,
    $FF, $FF, $00, $00, $FF, $FF, $FF, $FF, $FF, $00, $00, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $00, $00, $FF, $FF, $CF, $CF, $CF, $CF, $CF, $CF, $CF, $CF,
    $F3, $F3, $F3, $F3, $F3, $F3, $F3, $F3, $FF, $FF, $FF, $1F, $0F, $E7, $E7, $E7,
    $E7, $E7, $E7, $F0, $F8, $FF, $FF, $FF, $E7, $E7, $E7, $0F, $1F, $FF, $FF, $FF,
    $3F, $3F, $3F, $3F, $3F, $3F, $00, $00, $3F, $1F, $8F, $C7, $E3, $F1, $F8, $FC,
    $FC, $F8, $F1, $E3, $C7, $8F, $1F, $3F, $00, $00, $3F, $3F, $3F, $3F, $3F, $3F,
    $00, $00, $FC, $FC, $FC, $FC, $FC, $FC, $FF, $C3, $81, $81, $81, $81, $C3, $FF,
    $FF, $FF, $FF, $FF, $FF, $00, $00, $FF, $99, $00, $00, $00, $81, $C3, $E7, $FF,
    $9F, $9F, $9F, $9F, $9F, $9F, $9F, $9F, $FF, $FF, $FF, $F8, $F0, $E7, $E7, $E7,
    $3C, $18, $81, $C3, $C3, $81, $18, $3C, $FF, $C3, $99, $BD, $BD, $99, $C3, $FF,
    $E7, $C3, $E7, $99, $99, $E7, $C3, $FF, $F9, $F9, $F9, $F9, $F9, $F9, $F9, $F9,
    $E7, $C3, $81, $00, $81, $C3, $E7, $FF, $E7, $E7, $E7, $00, $00, $E7, $E7, $E7,
    $3F, $3F, $CF, $CF, $3F, $3F, $CF, $CF, $E7, $E7, $E7, $E7, $E7, $E7, $E7, $E7,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $80, $C0, $E0, $F0, $F8, $FC, $FE,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F,
    $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F,
    $33, $33, $CC, $CC, $33, $33, $CC, $CC, $FE, $FE, $FE, $FE, $FE, $FE, $FE, $FE,
    $FF, $FF, $FF, $FF, $33, $33, $CC, $CC, $00, $01, $03, $07, $0F, $1F, $3F, $7F,
    $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $E7, $E7, $E7, $E0, $E0, $E7, $E7, $E7,
    $FF, $FF, $FF, $FF, $F0, $F0, $F0, $F0, $E7, $E7, $E7, $E0, $E0, $FF, $FF, $FF,
    $FF, $FF, $FF, $07, $07, $E7, $E7, $E7, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00,
    $FF, $FF, $FF, $E0, $E0, $E7, $E7, $E7, $E7, $E7, $E7, $00, $00, $FF, $FF, $FF,
    $FF, $FF, $FF, $00, $00, $E7, $E7, $E7, $E7, $E7, $E7, $07, $07, $E7, $E7, $E7,
    $3F, $3F, $3F, $3F, $3F, $3F, $3F, $3F, $1F, $1F, $1F, $1F, $1F, $1F, $1F, $1F,
    $F8, $F8, $F8, $F8, $F8, $F8, $F8, $F8, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF,
    $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00, $00,
    $FF, $FE, $FC, $79, $33, $87, $CF, $FF, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F,
    $F0, $F0, $F0, $F0, $FF, $FF, $FF, $FF, $E7, $E7, $E7, $07, $07, $FF, $FF, $FF,
    $0F, $0F, $0F, $0F, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F, $F0, $F0, $F0, $F0,
    $7C, $C6, $DE, $DE, $DC, $C0, $7C, $00, $00, $00, $3C, $06, $3E, $66, $3E, $00,
    $60, $60, $7C, $66, $66, $66, $7C, $00, $00, $00, $3C, $60, $60, $60, $3C, $00,
    $06, $06, $3E, $66, $66, $66, $3E, $00, $00, $00, $3C, $66, $7E, $60, $3C, $00,
    $1C, $30, $30, $7C, $30, $30, $30, $00, $00, $00, $3E, $66, $66, $3E, $06, $3C,
    $60, $60, $7C, $66, $66, $66, $66, $00, $18, $00, $38, $18, $18, $18, $3C, $00,
    $0C, $00, $1C, $0C, $0C, $0C, $6C, $38, $60, $60, $66, $6C, $78, $6C, $66, $00,
    $38, $18, $18, $18, $18, $18, $3C, $00, $00, $00, $6C, $FE, $D6, $D6, $C6, $00,
    $00, $00, $7C, $66, $66, $66, $66, $00, $00, $00, $3C, $66, $66, $66, $3C, $00,
    $00, $00, $7C, $66, $66, $7C, $60, $60, $00, $00, $3E, $66, $66, $3E, $06, $06,
    $00, $00, $7C, $66, $60, $60, $60, $00, $00, $00, $3E, $60, $3C, $06, $7C, $00,
    $30, $30, $7C, $30, $30, $30, $1C, $00, $00, $00, $66, $66, $66, $66, $3E, $00,
    $00, $00, $66, $66, $66, $3C, $18, $00, $00, $00, $C6, $D6, $D6, $FE, $6C, $00,
    $00, $00, $66, $3C, $18, $3C, $66, $00, $00, $00, $66, $66, $66, $3E, $06, $3C,
    $00, $00, $7E, $0C, $18, $30, $7E, $00, $3C, $30, $30, $30, $30, $30, $3C, $00,
    $38, $6C, $60, $F0, $60, $66, $FC, $00, $3C, $0C, $0C, $0C, $0C, $0C, $3C, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $18, $3C, $3C, $18, $18, $00, $18, $00,
    $66, $66, $24, $00, $00, $00, $00, $00, $6C, $6C, $FE, $6C, $FE, $6C, $6C, $00,
    $10, $7C, $C4, $78, $16, $F8, $10, $00, $C2, $C6, $0C, $18, $30, $66, $C6, $00,
    $38, $6C, $38, $76, $DC, $CC, $76, $00, $18, $18, $30, $00, $00, $00, $00, $00,
    $0C, $18, $30, $30, $30, $18, $0C, $00, $30, $18, $0C, $0C, $0C, $18, $30, $00,
    $00, $66, $3C, $FF, $3C, $66, $00, $00, $00, $18, $18, $7E, $18, $18, $00, $00,
    $00, $00, $00, $00, $00, $18, $18, $30, $00, $00, $00, $7E, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $18, $18, $00, $03, $06, $0C, $18, $30, $60, $C0, $00,
    $3C, $66, $6E, $7E, $76, $66, $3C, $00, $18, $38, $18, $18, $18, $18, $7E, $00,
    $3C, $66, $06, $0C, $38, $60, $7E, $00, $3C, $66, $06, $1C, $06, $66, $3C, $00,
    $0C, $1C, $3C, $6C, $7E, $0C, $0C, $00, $7E, $60, $7C, $06, $06, $66, $3C, $00,
    $1C, $30, $60, $7C, $66, $66, $3C, $00, $7E, $06, $0C, $18, $30, $30, $30, $00,
    $3C, $66, $66, $3C, $66, $66, $3C, $00, $3C, $66, $66, $3E, $06, $0C, $38, $00,
    $00, $18, $18, $00, $18, $18, $00, $00, $00, $18, $18, $00, $18, $18, $30, $00,
    $0C, $18, $30, $60, $30, $18, $0C, $00, $00, $00, $7E, $00, $7E, $00, $00, $00,
    $60, $30, $18, $0C, $18, $30, $60, $00, $3C, $66, $06, $0C, $18, $00, $18, $00,
    $00, $00, $00, $FF, $FF, $00, $00, $00, $18, $3C, $66, $66, $7E, $66, $66, $00,
    $7C, $66, $66, $7C, $66, $66, $7C, $00, $3C, $66, $60, $60, $60, $66, $3C, $00,
    $78, $6C, $66, $66, $66, $6C, $78, $00, $7E, $60, $60, $7C, $60, $60, $7E, $00,
    $7E, $60, $60, $7C, $60, $60, $60, $00, $3C, $66, $60, $6E, $66, $66, $3E, $00,
    $66, $66, $66, $7E, $66, $66, $66, $00, $3C, $18, $18, $18, $18, $18, $3C, $00,
    $1E, $0C, $0C, $0C, $0C, $6C, $38, $00, $66, $6C, $78, $70, $78, $6C, $66, $00,
    $60, $60, $60, $60, $60, $60, $7E, $00, $C6, $EE, $FE, $D6, $C6, $C6, $C6, $00,
    $66, $76, $7E, $7E, $6E, $66, $66, $00, $3C, $66, $66, $66, $66, $66, $3C, $00,
    $7C, $66, $66, $7C, $60, $60, $60, $00, $3C, $66, $66, $66, $6E, $6C, $36, $00,
    $7C, $66, $66, $7C, $78, $6C, $66, $00, $3C, $66, $60, $3C, $06, $66, $3C, $00,
    $7E, $18, $18, $18, $18, $18, $18, $00, $66, $66, $66, $66, $66, $66, $3C, $00,
    $66, $66, $66, $66, $66, $3C, $18, $00, $C6, $C6, $C6, $D6, $FE, $EE, $C6, $00,
    $66, $66, $3C, $18, $3C, $66, $66, $00, $66, $66, $66, $3C, $18, $18, $18, $00,
    $7E, $06, $0C, $18, $30, $60, $7E, $00, $18, $18, $18, $FF, $FF, $18, $18, $18,
    $C0, $C0, $30, $30, $C0, $C0, $30, $30, $18, $18, $18, $18, $18, $18, $18, $18,
    $CC, $CC, $33, $33, $CC, $CC, $33, $33, $CC, $66, $33, $99, $CC, $66, $33, $99,
    $00, $00, $00, $00, $00, $00, $00, $00, $F0, $F0, $F0, $F0, $F0, $F0, $F0, $F0,
    $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $FF, $80, $80, $80, $80, $80, $80, $80, $80,
    $CC, $CC, $33, $33, $CC, $CC, $33, $33, $01, $01, $01, $01, $01, $01, $01, $01,
    $00, $00, $00, $00, $CC, $CC, $33, $33, $FF, $FE, $FC, $F8, $F0, $E0, $C0, $80,
    $03, $03, $03, $03, $03, $03, $03, $03, $18, $18, $18, $1F, $1F, $18, $18, $18,
    $00, $00, $00, $00, $0F, $0F, $0F, $0F, $18, $18, $18, $1F, $1F, $00, $00, $00,
    $00, $00, $00, $F8, $F8, $18, $18, $18, $00, $00, $00, $00, $00, $00, $FF, $FF,
    $00, $00, $00, $1F, $1F, $18, $18, $18, $18, $18, $18, $FF, $FF, $00, $00, $00,
    $00, $00, $00, $FF, $FF, $18, $18, $18, $18, $18, $18, $F8, $F8, $18, $18, $18,
    $C0, $C0, $C0, $C0, $C0, $C0, $C0, $C0, $E0, $E0, $E0, $E0, $E0, $E0, $E0, $E0,
    $07, $07, $07, $07, $07, $07, $07, $07, $FF, $FF, $00, $00, $00, $00, $00, $00,
    $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $FF, $FF, $FF,
    $00, $01, $03, $86, $CC, $78, $30, $00, $00, $00, $00, $00, $F0, $F0, $F0, $F0,
    $0F, $0F, $0F, $0F, $00, $00, $00, $00, $18, $18, $18, $F8, $F8, $00, $00, $00,
    $F0, $F0, $F0, $F0, $00, $00, $00, $00, $F0, $F0, $F0, $F0, $0F, $0F, $0F, $0F,
    $83, $39, $21, $21, $23, $3F, $83, $FF, $FF, $FF, $C3, $F9, $C1, $99, $C1, $FF,
    $9F, $9F, $83, $99, $99, $99, $83, $FF, $FF, $FF, $C3, $9F, $9F, $9F, $C3, $FF,
    $F9, $F9, $C1, $99, $99, $99, $C1, $FF, $FF, $FF, $C3, $99, $81, $9F, $C3, $FF,
    $E3, $CF, $CF, $83, $CF, $CF, $CF, $FF, $FF, $FF, $C1, $99, $99, $C1, $F9, $C3,
    $9F, $9F, $83, $99, $99, $99, $99, $FF, $E7, $FF, $C7, $E7, $E7, $E7, $C3, $FF,
    $F3, $FF, $E3, $F3, $F3, $F3, $93, $C7, $9F, $9F, $99, $93, $87, $93, $99, $FF,
    $C7, $E7, $E7, $E7, $E7, $E7, $C3, $FF, $FF, $FF, $93, $01, $29, $29, $39, $FF,
    $FF, $FF, $83, $99, $99, $99, $99, $FF, $FF, $FF, $C3, $99, $99, $99, $C3, $FF,
    $FF, $FF, $83, $99, $99, $83, $9F, $9F, $FF, $FF, $C1, $99, $99, $C1, $F9, $F9,
    $FF, $FF, $83, $99, $9F, $9F, $9F, $FF, $FF, $FF, $C1, $9F, $C3, $F9, $83, $FF,
    $CF, $CF, $83, $CF, $CF, $CF, $E3, $FF, $FF, $FF, $99, $99, $99, $99, $C1, $FF,
    $FF, $FF, $99, $99, $99, $C3, $E7, $FF, $FF, $FF, $39, $29, $29, $01, $93, $FF,
    $FF, $FF, $99, $C3, $E7, $C3, $99, $FF, $FF, $FF, $99, $99, $99, $C1, $F9, $C3,
    $FF, $FF, $81, $F3, $E7, $CF, $81, $FF, $C3, $CF, $CF, $CF, $CF, $CF, $C3, $FF,
    $C7, $93, $9F, $0F, $9F, $99, $03, $FF, $C3, $F3, $F3, $F3, $F3, $F3, $C3, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $E7, $C3, $C3, $E7, $E7, $FF, $E7, $FF,
    $99, $99, $DB, $FF, $FF, $FF, $FF, $FF, $93, $93, $01, $93, $01, $93, $93, $FF,
    $EF, $83, $3B, $87, $E9, $07, $EF, $FF, $3D, $39, $F3, $E7, $CF, $99, $39, $FF,
    $C7, $93, $C7, $89, $23, $33, $89, $FF, $E7, $E7, $CF, $FF, $FF, $FF, $FF, $FF,
    $F3, $E7, $CF, $CF, $CF, $E7, $F3, $FF, $CF, $E7, $F3, $F3, $F3, $E7, $CF, $FF,
    $FF, $99, $C3, $00, $C3, $99, $FF, $FF, $FF, $E7, $E7, $81, $E7, $E7, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $E7, $E7, $CF, $FF, $FF, $FF, $81, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $E7, $E7, $FF, $FC, $F9, $F3, $E7, $CF, $9F, $3F, $FF,
    $C3, $99, $91, $81, $89, $99, $C3, $FF, $E7, $C7, $E7, $E7, $E7, $E7, $81, $FF,
    $C3, $99, $F9, $F3, $C7, $9F, $81, $FF, $C3, $99, $F9, $E3, $F9, $99, $C3, $FF,
    $F3, $E3, $C3, $93, $81, $F3, $F3, $FF, $81, $9F, $83, $F9, $F9, $99, $C3, $FF,
    $E3, $CF, $9F, $83, $99, $99, $C3, $FF, $81, $F9, $F3, $E7, $CF, $CF, $CF, $FF,
    $C3, $99, $99, $C3, $99, $99, $C3, $FF, $C3, $99, $99, $C1, $F9, $F3, $C7, $FF,
    $FF, $E7, $E7, $FF, $E7, $E7, $FF, $FF, $FF, $E7, $E7, $FF, $E7, $E7, $CF, $FF,
    $F3, $E7, $CF, $9F, $CF, $E7, $F3, $FF, $FF, $FF, $81, $FF, $81, $FF, $FF, $FF,
    $9F, $CF, $E7, $F3, $E7, $CF, $9F, $FF, $C3, $99, $F9, $F3, $E7, $FF, $E7, $FF,
    $FF, $FF, $FF, $00, $00, $FF, $FF, $FF, $E7, $C3, $99, $99, $81, $99, $99, $FF,
    $83, $99, $99, $83, $99, $99, $83, $FF, $C3, $99, $9F, $9F, $9F, $99, $C3, $FF,
    $87, $93, $99, $99, $99, $93, $87, $FF, $81, $9F, $9F, $83, $9F, $9F, $81, $FF,
    $81, $9F, $9F, $83, $9F, $9F, $9F, $FF, $C3, $99, $9F, $91, $99, $99, $C1, $FF,
    $99, $99, $99, $81, $99, $99, $99, $FF, $C3, $E7, $E7, $E7, $E7, $E7, $C3, $FF,
    $E1, $F3, $F3, $F3, $F3, $93, $C7, $FF, $99, $93, $87, $8F, $87, $93, $99, $FF,
    $9F, $9F, $9F, $9F, $9F, $9F, $81, $FF, $39, $11, $01, $29, $39, $39, $39, $FF,
    $99, $89, $81, $81, $91, $99, $99, $FF, $C3, $99, $99, $99, $99, $99, $C3, $FF,
    $83, $99, $99, $83, $9F, $9F, $9F, $FF, $C3, $99, $99, $99, $91, $93, $C9, $FF,
    $83, $99, $99, $83, $87, $93, $99, $FF, $C3, $99, $9F, $C3, $F9, $99, $C3, $FF,
    $81, $E7, $E7, $E7, $E7, $E7, $E7, $FF, $99, $99, $99, $99, $99, $99, $C3, $FF,
    $99, $99, $99, $99, $99, $C3, $E7, $FF, $39, $39, $39, $29, $01, $11, $39, $FF,
    $99, $99, $C3, $E7, $C3, $99, $99, $FF, $99, $99, $99, $C3, $E7, $E7, $E7, $FF,
    $81, $F9, $F3, $E7, $CF, $9F, $81, $FF, $E7, $E7, $E7, $00, $00, $E7, $E7, $E7,
    $3F, $3F, $CF, $CF, $3F, $3F, $CF, $CF, $E7, $E7, $E7, $E7, $E7, $E7, $E7, $E7,
    $33, $33, $CC, $CC, $33, $33, $CC, $CC, $33, $99, $CC, $66, $33, $99, $CC, $66,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F,
    $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $7F, $7F, $7F, $7F, $7F, $7F, $7F, $7F,
    $33, $33, $CC, $CC, $33, $33, $CC, $CC, $FE, $FE, $FE, $FE, $FE, $FE, $FE, $FE,
    $FF, $FF, $FF, $FF, $33, $33, $CC, $CC, $00, $01, $03, $07, $0F, $1F, $3F, $7F,
    $FC, $FC, $FC, $FC, $FC, $FC, $FC, $FC, $E7, $E7, $E7, $E0, $E0, $E7, $E7, $E7,
    $FF, $FF, $FF, $FF, $F0, $F0, $F0, $F0, $E7, $E7, $E7, $E0, $E0, $FF, $FF, $FF,
    $FF, $FF, $FF, $07, $07, $E7, $E7, $E7, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00,
    $FF, $FF, $FF, $E0, $E0, $E7, $E7, $E7, $E7, $E7, $E7, $00, $00, $FF, $FF, $FF,
    $FF, $FF, $FF, $00, $00, $E7, $E7, $E7, $E7, $E7, $E7, $07, $07, $E7, $E7, $E7,
    $3F, $3F, $3F, $3F, $3F, $3F, $3F, $3F, $1F, $1F, $1F, $1F, $1F, $1F, $1F, $1F,
    $F8, $F8, $F8, $F8, $F8, $F8, $F8, $F8, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF,
    $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $00, $00, $00,
    $FF, $FE, $FC, $79, $33, $87, $CF, $FF, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F,
    $F0, $F0, $F0, $F0, $FF, $FF, $FF, $FF, $E7, $E7, $E7, $07, $07, $FF, $FF, $FF,
    $0F, $0F, $0F, $0F, $FF, $FF, $FF, $FF, $0F, $0F, $0F, $0F, $F0, $F0, $F0, $F0);

Begin
End.

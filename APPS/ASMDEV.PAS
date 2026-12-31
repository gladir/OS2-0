{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ASMDEV - Assembler Developer, environnement de developpement des assembleurs (11 processeurs) avec simulateurs integres.
}

Program ASMDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\ASMDEV.PAS   (produit ASMDEV.EXE)

  Assembler Developer est l'environnement de developpement (EDI) des
  assembleurs d'OS2-Zero pour le Presentation Manager (dossier Developer
  Kit). Il edite, assemble et execute des programmes pour douze
  processeurs, avec les assembleurs portes du depot DEV-COOLS (et
  l'assembleur ARM ecrit pour OS2-Zero) :

    Zilog Z80 ............ ASMZ80.EXE     Intel 8080 .......... ASM8080.EXE
    MOS 6502 ............. ASM6502.EXE    Motorola 68000 ...... ASM68.EXE
    ARM (A32 et Thumb) ... ASMARM.EXE     TI MSP430 ........... ASM430.EXE
    Motorola 6809 (OS-9)   OS9ASM.EXE     Zilog Z8000 ......... ASMZ8000.EXE
    p-code UCSD .......... ASMPCODE.EXE   Intel 8089 .......... ASM89.EXE
    Intel 80386 (Win32) .. ML.EXE         Intel 8086 (MS-DOS) . MASM.EXE

  Intel 8086 (MS-DOS) : MASM, le macro assembleur 8086 compatible MASM
  5.x deja present dans le Developer Kit (MASM.PAS de la racine, porte de
  DEV-COOLS). F9 lance "MASM /EXE source" (executable MZ d'un seul
  module) ; un source au modele TINY (.MODEL TINY ou ORG 100h) passe par
  "MASM source & LINK /TINY nom;" et donne un .COM. Un gabarit de ligne
  de commande peut ainsi enchainer deux programmes par " & " : le second
  ne part que si le premier a reussi, et leurs messages vont ensemble
  dans la fenetre Messages. Ctrl+F9 lance le programme MS-DOS dans une
  fenetre OS/2 (machine virtuelle DOS du noyau), avec une pause a la fin,
  comme le 80386. Le 8086 n'a pas de simulateur integre. Les exemples de
  C:\MASM s'ajoutent a ceux de C:\ASMDEV dans Fichier, Exemples.

  La charpente (editeur a fenetres multiples dessinees dans la fenetre
  principale, fenetre Messages, annuler/retablir, recherche, fichiers
  recents, boites non modales) vient de Modula-2 Developer
  (APPS/M2DEV.PAS), elle-meme tiree d'Ada Developer (APPS/ADADEV.PAS) et
  de Zero C# Developer (APPS/CSDEV.PAS). Tout le code de l'EDI et des
  simulateurs est dans ce fichier ; seuls les assembleurs sont des
  programmes a part.

  Processeur cible (menu Assembleur) : chaque fenetre de source a son
  processeur, coche dans le menu Assembleur, affiche dans la barre d'etat
  et dans le titre de la fenetre. Il est choisi a l'ouverture :
    1. une ligne "; ASMDEV: Z80" (ou "* ASMDEV: 68000", "@ ASMDEV: ARM"...)
       dans les 20 premieres lignes du source (menu Assembleur, Inscrire
       le processeur dans le source) ;
    2. sinon le choix memorise pour ce fichier dans ASMDEV.INI (ligne
       Proc=ID|chemin, 64 fichiers au plus), fait par le menu ;
    3. sinon l'analyse du contenu (DetectCpu) : chaque processeur a des
       mnemoniques, registres et directives qui lui sont propres (LD A,(HL)
       et DJNZ du Z80 ; MVI et LXI du 8080 ; LDA #$ et STA $F001 du 6502 ;
       MOVE.L et D0..A7 du 68000 ; R0..R15, LDR/STR et .global de l'ARM ;
       MOV.W R4,R5 et &0x... du MSP430 ; LDD, LBSR, OS9 et MOD/EMOD du
       6809 ; LDB RL0, RH1, OUTB du Z8000 ; SLDC/CSP du p-code ; TSL, GA/GB
       du 8089 ; .386, .MODEL, EAX du 80386) : chaque ligne apporte des
       points, le meilleur total gagne ;
    4. sinon l'extension (.Z80, .A80/.8080, .A65/.65S, .S68/.X68/.A68,
       .ARM/.S, .S43/.430, .A69/.OS9, .Z8K, .PCD, .A89, .ASM -> 80386).
  L'extension seule ne suffit pas (.ASM et .S servent a tous) : c'est
  pourquoi le contenu passe avant elle, et le menu permet toujours de
  corriger (le choix est alors memorise dans ASMDEV.INI).

  Coloration propre a chaque processeur (LexLine) : mnemoniques (bleu
  fonce), registres (cyan fonce), directives (brun), nombres dans toutes
  les notations ($FF, 0FFh, 0xFF, %1010, 1010b, @17, 17o, 'A'), chaines
  (rouge fonce), commentaires (vert : ';' partout, '*' en colonne 1 pour
  le 68000 et le 6809, '@' et '//' pour l'ARM a la GNU, '#' en colonne 1
  pour l'ARM), etiquettes en colonne 1 (noir gras simule : rose fonce).

  Assembler (F9) : l'assembleur du processeur est lance par DosExecPgm en
  mode asynchrone (EXEC_ASYNCRESULT), sa sortie standard et sa sortie
  d'erreur redirigees vers ASMDEVOU.TXT, puis une minuterie de 100 ms
  (CompilePoll) demande DosWaitChild sans attente : le bureau n'est
  jamais gele. La ligne de commande de chaque assembleur est un gabarit
  (Options) : %S source, %L listing, %O objet, %B binaire, %E executable,
  %N nom sans extension ; ">%L" envoie la sortie standard dans le listing
  (OS9ASM ecrit son listing sur la sortie standard et ses erreurs sur la
  sortie d'erreur). L'assembleur travaille dans le repertoire du source
  (fichiers inclus) ; les fichiers produits vont a cote du source, ou dans
  le repertoire de travail si celui du source est en lecture seule (CD).
  Les messages sont analyses (ParseDiag) sous toutes les formes de ces
  assembleurs : "FICHIER(12) : erreur : texte", "FICHIER(12): Erreur col
  5: texte" (ASM68), "FICHIER(12) : error A2008: texte" (ML),
  "FICHIER(12): texte" (OS9ASM), "Erreur ligne 12: texte", "*** Erreur :
  texte ***" ; double-clic ou Entree sur un message : la ligne du source.
  Le code de retour de l'assembleur (0 : succes) est montre.

  Executer (Ctrl+F9) : un simulateur integre execute le programme
  assemble dans une fenetre MDI "Execution" : console (sortie et entree
  au clavier), registres, drapeaux, vidage de la memoire, compteur
  d'instructions et limite (Options : une boucle sans fin s'arrete
  proprement), pas a pas (F7), pas a pas principal (F8 : un appel de
  sous-programme est execute d'un coup), executer jusqu'au curseur (F4),
  points d'arret (F5 sur une ligne du source : l'adresse vient du
  listing de l'assembleur, voir MapListing ; sans listing, par adresse),
  reinitialiser (Ctrl+F2), arreter (Echap). Le simulateur tourne par
  tranches d'instructions a la minuterie (30 ms au plus par tranche) :
  PM n'est jamais bloque. Le fichier produit est charge d'apres son
  contenu (LoadImage) : S-records de Motorola (ASM68), Intel HEX, objet
  texte de DEV-COOLS (":ADDR" puis un octet par ligne, ASMZ80, ASM8080,
  ASM6502), module OS-9 (OS9ASM), ELF32 (ASMARM), binaire brut place a
  l'origine lue dans le listing ou a l'adresse habituelle du processeur.
  Conventions d'entree/sortie des simulateurs :
    Z80, 8080 : programme CP/M .COM en 0100h ; BDOS par CALL 0005h (C=1
      lire un caractere, C=2 ecrire E, C=9 chaine terminee par '$', C=11
      etat de la console, C=0 fin) ; fin aussi par JP 0000h ou RET. Le
      8080 utilise le coeur Z80 en mode 8080 (codes 08h, 10h... = NOP,
      parite dans P/V, pas de DJNZ ni de prefixes).
    6502 : charge en $0200 (ou a l'origine du fichier) ; ecrire un octet
      en $F001 l'affiche, lire $F004 rend la touche suivante (0 : aucune) ;
      fin par BRK. Mode decimal (ADC/SBC) gere.
    68000 : charge en $1000 ; TRAP #15 a la Easy68K (D0 = 0, 1 chaine A1
      de D1.W octets avec ou sans CR LF ; 2 lire une ligne ; 3 nombre
      D1.L ; 4 lire un nombre ; 5 lire un caractere ; 6 caractere D1.B ;
      9 fin ; 13, 14 chaine terminee par 0 ; 15 D1.L dans la base D2.B) ;
      TRAP #1 : Cconout, Cconws, Cconin, Pterm0, Pterm du GEMDOS ;
      Executer, Dans l'emulateur Atari ST : un .PRG fait des S-records
      (en-tete $601A, sans relocation : code independant de l'adresse)
      est lance par ATARIST.EXE (exemple DEV68ST.X68).
    ARM : charge en $8000 (ou ELF32) ; semihosting Angel (SVC 0x123456 en
      ARM, SVC 0xAB en Thumb : R0=3 SYS_WRITEC, 4 SYS_WRITE0, 5 SYS_WRITE,
      7 SYS_READC, 0x18 fin) et appels Linux EABI (SVC 0, R7=4 write,
      R7=3 read, R7=1 exit) ; ARMv5TE A32 et Thumb.
    MSP430 : charge a l'origine (vecteur de reset en $FFFE s'il est
      ecrit) ; ecrire un octet en $00FF ou dans UCA0TXBUF ($0067)
      l'affiche, lire $00FE rend la touche suivante ; fin par JMP $ ou
      BIS #CPUOFF,SR.
    6809 : module OS-9 (en-tete $87CD, entree = debut + offset
      d'execution) ; SWI2 suivi du code : F$Exit ($06), I$WritLn ($8C),
      I$Write ($8A), I$ReadLn ($8B), I$Read ($89) sur les chemins 0, 1, 2.
    Z8000 : charge en $0000 (non segmente, vecteur de reset lu s'il est
      present) ; OUTB vers le port $FF affiche, INB du port $FE lit ; fin
      par HALT.
    p-code UCSD : le .COD d'ASMPCODE (code brut d'une procedure) charge
      en 0 ; globales en $8000, locales en $9000, pile d'evaluation ;
      CXP 0,13 ecrit l'entier depile, 0,17 le caractere, 0,19 la chaine
      (adresse et longueur), 0,22 fin de ligne, 0,7 et 0,8 lisent un
      caractere ou un entier ; fin par CSP 4, RNP ou XIT. Un code non
      reconnu arrete le simulateur avec son numero (CStep).
    8089 : programme de canal ; MOV vers $FF00 affiche ; fin par HLT.
    80386 : ML produit un .EXE Win32 (PE) : Executer le lance dans une
      fenetre OS/2 (le noyau lie ses importations KERNEL32), avec une
      pause a la fin.

  Fenetres : les fenetres d'edition, Messages et Execution sont dessinees
  par l'EDI dans sa zone client (MDI a la facon d'OS/2) ; Cascade,
  Mosaique, liste des fenetres (menu Fenetre) et F6.

  Exemples (Fichier, Exemples...) : les programmes de C:\ASMDEV (ou
  D:\ASMDEV sur le CD, ou \ASMDEV de l'unite du programme), avec le
  processeur de chacun ; lance sans fichier, l'EDI se place dans ce
  repertoire.

  Reglages : ASMDEV.INI a cote de l'executable (ou dans le repertoire de
  travail) : fichiers recents, gabarits des assembleurs, limite
  d'instructions, processeur choisi par fichier, position de la fenetre.

  Sources UTF-8 (meme methode que C++ Developer, APPS/CPPDEV.PAS,
  demande 381) : voir RawUnits, LoadFile et SaveFile. L'editeur montre
  un source UTF-8 (marque EF BB BF, ou suites UTF-8 valides) en page 850
  et l'enregistre sans perte : lignes non modifiees recopiees octet par
  octet, debut et fin communs d'une ligne modifiee gardes tels quels,
  perte annoncee avant d'enregistrer. L'encodage (UTF-8, UTF-8 BOM,
  Page 850) est dans la ligne d'etat ; menu Fichier, Encodage : UTF-8,
  UTF-8 avec BOM, page 850, Rouvrir en UTF-8, Rouvrir en page 850.
  /TEST : detection, conversion aller-retour, fichiers UTF-8, UTF-8
  avec BOM et page 850 ouverts puis enregistres a l'identique, lignes
  modifiees, perte annoncee, et chaque fichier de C:\U8 s'il existe.

  Touches : F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N
  nouveau, Alt+F3 fermer, F6 fenetre suivante, F3 rechercher le suivant,
  Ctrl+F rechercher, Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+Z
  annuler, Ctrl+Y retablir, Ctrl+K commenter, Ctrl+U decommenter, F9
  assembler, Ctrl+F9 executer (ou continuer), F7 pas a pas, F8 pas a pas
  principal, F4 jusqu'au curseur, F5 point d'arret, Ctrl+F2
  reinitialiser, Echap arreter, Alt+F8 / Alt+F7 erreur suivante /
  precedente, Alt+X quitter.

  Parametres : ASMDEV [fichier] [/CPU:Z80] ; ASMDEV /TEST : essais
  internes sans fenetre (simulateurs sur de petits programmes en octets,
  detection du processeur sur des extraits, analyse des messages
  d'erreur, coloration, chargeurs), resultats sur la sortie standard et
  sur COM1 : "N essais, N reussis". }

Uses Dos;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MAXIMIZE = $800;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMTEXT = $018E;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40;
  MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZENWSE = 5;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;

  PRODUCT = 'Assembler Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107; CM_EXAMPLES = 108;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 111..122 : modeles (un par processeur) }
  CM_RECMENU = 130; CM_REC0 = 131;     { 131..138 : fichiers recents ; 139 : (aucun) }
  CM_RECNONE = 139;
  { Fichier, Encodage (sources UTF-8 dans l'editeur) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_VMSG = 301; CM_VTOOL = 302; CM_VSTATUS = 303; CM_VLINES = 304; CM_VRUN = 305;
  CM_OPTIONS = 404; CM_PARAMS = 405;
  CM_CPU0 = 410;                       { 410..421 : processeur de la fenetre active }
  CM_CPUAUTO = 425; CM_CPUTAG = 426;
  CM_COMPILE = 501; CM_RUN = 503; CM_STOP = 505;
  CM_NEXTERR = 506; CM_PREVERR = 507; CM_INFO = 508; CM_LISTING = 509;
  CM_STEP = 520; CM_STEPOVER = 521; CM_TOCURSOR = 522; CM_BREAK = 523; CM_RESET = 524;
  CM_BREAKADDR = 525; CM_CLRBREAK = 526; CM_RUNATARI = 527; CM_MEMADDR = 528; CM_RUNEXT = 529;
  CM_SIMSTOP = 530;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_HELPCPU = 702; CM_HELPIO = 703; CM_HELPASM = 704; CM_KEYS = 705; CM_ABOUT = 706;
  CM_PAUSE = 230;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_BRKADDR = 6; DM_MEMADDR = 7;
  DM_WINLIST = 8; DM_EXAMPLES = 9;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Messages, Execution, aide) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  { encodage d'un source : page 850 (defaut d'un nouveau document),
    UTF-8, UTF-8 avec BOM (EF BB BF) }
  EN_850 = 0; EN_UTF8 = 1; EN_BOM = 2;
  { fin d'une ligne d'origine : aucune (derniere ligne), LF, CR LF, CR }
  OE_NONE = 0; OE_LF = 1; OE_CRLF = 2; OE_CR = 3;
  ORGSZ = 12;                          { origine d'une case : decalage, longueur+fin, pertes }
  MAXUN = 600;                         { unites (caracteres) d'une ligne d'origine analysees }
  MAXMSG = 400;                        { lignes de la fenetre Messages }
  MAXMF = 32;                          { fichiers cites par les messages }
  MAXPF = 32;
  MAXREC = 8;                          { fichiers recents }
  MAXPROC = 64;                        { choix de processeur memorises (ASMDEV.INI) }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  GUTC = 6;                            { colonnes des numeros de ligne }
  TABSZ = 8;                           { tabulation : taquets de l'assembleur (8 colonnes) }
  WK_EDIT = 1; WK_MSG = 2; WK_RUN = 3;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  ST_NORMAL = 0;
  MAXDEPTH = 200;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_ESC = CLR_DARKPINK; C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_ATTR = CLR_BROWN;
  C_PRAG = CLR_BROWN; C_LBL = CLR_BLUE;
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;
  { travaux }
  RK_NONE = 0; RK_COMPILE = 1;

  { --- processeurs --- }
  NCPU = 12;
  CPU_Z80 = 0; CPU_8080 = 1; CPU_6502 = 2; CPU_68K = 3; CPU_ARM = 4; CPU_430 = 5;
  CPU_6809 = 6; CPU_Z8K = 7; CPU_PCODE = 8; CPU_8089 = 9; CPU_386 = 10; CPU_8086 = 11;
  CpuNames : Array[0..NCPU - 1] Of String[24] = ('Zilog Z80', 'Intel 8080', 'MOS 6502', 'Motorola 68000',
    'ARM (A32/Thumb)', 'TI MSP430', 'Motorola 6809 (OS-9)', 'Zilog Z8000', 'p-code UCSD', 'Intel 8089',
    'Intel 80386 (Win32)', 'Intel 8086 (MS-DOS)');
  CpuIds : Array[0..NCPU - 1] Of String[8] = ('Z80', '8080', '6502', '68000', 'ARM', 'MSP430', '6809',
    'Z8000', 'PCODE', '8089', '386', '8086');
  CpuAsm : Array[0..NCPU - 1] Of String[8] = ('ASMZ80', 'ASM8080', 'ASM6502', 'ASM68', 'ASMARM', 'ASM430',
    'OS9ASM', 'ASMZ8000', 'ASMPCODE', 'ASM89', 'ML', 'MASM');
  { mnemoniques des menus (~) }
  CpuMenu : Array[0..NCPU - 1] Of String[40] = ('~Zilog Z80 (ASMZ80)', 'Intel ~8080 (ASM8080)',
    'MOS ~6502 (ASM6502)', 'Motorola 6~8000 (ASM68)', '~ARM (ASMARM)', 'TI ~MSP430 (ASM430)',
    'Motorola 6~809 / OS-9 (OS9ASM)', 'Zilog Z8~000 (ASMZ8000)', '~p-code UCSD (ASMPCODE)',
    'Intel 808~9 (ASM89)', 'Intel 80~386 / Win32 (ML)', 'Intel 8086 / MS-DOS (MA~SM)');
  { gabarits par defaut de la ligne de commande (voir l'en-tete) }
  CpuCmdDef : Array[0..NCPU - 1] Of String[60] = (
    'ASMZ80 %S -L=%L -O=%O -B=%B',
    'ASM8080 %S -L=%L -O=%O -B=%B',
    'ASM6502 %S -L=%L -O=%O -B=%B',
    'ASM68 %S -o %O -l %L',
    'ASMARM %S -L=%L -B=%B',
    'ASM430 %S -B=%B -L=%L',
    'OS9ASM %S O=%O L >%L',
    'ASMZ8000 %S -B=%B -L=%L',
    'ASMPCODE %S %N.COD',
    'ASM89 %S -B=%B -L=%L',
    'ML /nologo %S',
    'MASM /EXE %S');
  { adresse de chargement habituelle d'un binaire brut }
  CpuOrg : Array[0..NCPU - 1] Of LongInt = ($0100, $0100, $0200, $1000, $8000, $F800, $1000, $0000, $0000,
    $0000, 0, 0);
  { taille de l'espace d'adresses simule (masque) }
  CpuMask : Array[0..NCPU - 1] Of LongInt = ($FFFF, $FFFF, $FFFF, $FFFFF, $FFFFF, $FFFF, $FFFF, $FFFF,
    $FFFF, $FFFFF, 0, 0);
  { extension d'un nouveau source }
  CpuExt : Array[0..NCPU - 1] Of String[4] = ('.Z80', '.A80', '.A65', '.X68', '.ARM', '.S43', '.A69', '.Z8K', '.PCA',
    '.A89', '.ASM', '.ASM');
  { commentaire de ligne (Ctrl+K) }
  CpuCmt : Array[0..NCPU - 1] Of String[2] = (';', ';', ';', ';', '@', ';', '*', ';', ';', ';', ';', ';');
  { 8086 : un source au modele TINY (.COM) passe par LINK /TINY }
  CMD_TINY86 = 'MASM %S & LINK /TINY %N;';

  { etats du simulateur }
  SS_NONE = 0; SS_PAUSE = 1; SS_RUN = 2; SS_INPUT = 3; SS_HALT = 4; SS_ERROR = 5;
  MAXBRK = 32;
  CONW = 78; CONLINES = 200;           { console : colonnes, lignes gardees }

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT, WK_MSG ou WK_RUN }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.ASM }
    Modified : Boolean;
    ReadOnly : Boolean;                { aide : lecture seule }
    NLines, Cap : LongInt;             { lignes, capacite du bloc }
    Mem : LongInt;                     { bloc : lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt : LongInt;
    StValid : LongInt;                 { etats de coloration valides pour les lignes 0..StValid-1 }
    CX, CY : LongInt;                  { curseur : colonne et ligne (0 = premiere) }
    TopL, LeftC : LongInt;             { defilement }
    SelOn : Boolean;
    SAX, SAY : LongInt;                { ancre de la selection }
    Num : LongInt;                     { numero affiche dans le titre }
    ShownMod : Boolean;                { etat Modifie dessine dans le titre }
    Caption : String[60];              { titre d'une fenetre sans fichier (aide...) }
    Cpu : LongInt;                     { processeur du source (CPU_*) }
    CpuHow : LongInt;                  { origine du choix : 0 extension, 1 contenu, 2 ASMDEV.INI, 3 ligne ASMDEV:, 4 menu }
    { annuler / retablir : journaux (voir UndoBegin) }
    UMem, ULen, RMem, RLen : LongInt;
    UCurGrp : LongInt;                 { groupe en cours (action de l'utilisateur) }
    UTypeLine : LongInt;               { frappe en cours sur cette ligne (-1 : aucune) }
    UBroken : Boolean;                 { groupe trop gros : non enregistre }
    SavedGrp : LongInt;                { groupe au sommet du journal a l'enregistrement }
    { encodage et fichier d'origine (sources UTF-8, voir LoadFile) }
    Enc : LongInt;                     { EN_850, EN_UTF8, EN_BOM : encodage a l'enregistrement }
    OrgUtf : Boolean;                  { les lignes d'origine sont lues comme de l'UTF-8 }
    Eol : LongInt;                     { fin de ligne des nouvelles lignes (0 : CR LF) }
    NoFinalEol : Boolean;              { pas de fin de ligne apres la derniere ligne }
    RawMem, RawLen : LongInt;          { octets du fichier tels quels (0 : aucun) }
    OrgOfs : LongInt;                  { origines des cases dans le bloc }
    LosMem, LosN, LosTot : LongInt;    { lignes d'origine a perte (voir LosBuild) }
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  MsgWin, RunWin : LongInt;            { fenetres Messages et Execution (-1) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine, MsgCol, MsgFile : Array[0..MAXMSG - 1] Of LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;
  MsgCount, MsgSel : LongInt;
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par les assembleurs }
  NMsgFiles : LongInt;
  InsMode : Boolean;
  DefCpu : LongInt;                    { processeur d'un nouveau document }
  ForceCpu : LongInt;                  { /CPU: de la ligne de commande (-1 : aucun) }
  LexCpu : LongInt;                    { processeur de la ligne coloree }
  RunParams : String;
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowLines : Boolean;
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { repertoires }
  ExeDir, WorkDir, IniPath, StartDir, SmpDir : String;
  MasmDir : String;                    { exemples de MASM (C:\MASM), 8086 }
  { options }
  OptPause : Boolean;                  { pause a la fin d'un programme lance (80386) }
  OptMaxIns : LongInt;                 { limite d'instructions du simulateur }
  CpuCmd : Array[0..NCPU - 1] Of String;   { gabarits des lignes de commande }
  { fichiers recents }
  Recent : Array[1..MAXREC] Of String;
  { processeurs memorises par fichier }
  ProcFile : Array[1..MAXPROC] Of String;
  ProcCpu : Array[1..MAXPROC] Of LongInt;
  ProcN : LongInt;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir : String;
  { boites Information, A propos, Options, Rechercher }
  InfoFr, AboutFr, CompFr, CompCl, OptFr, OptCl, FindFr, FindCl : LongInt;
  FindRepl : Boolean;
  InModal : LongInt;                   { boite de message ouverte : minuterie suspendue }
  EditSeq : LongInt;                   { incremente a chaque modification d'un texte }
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  ArgBuf : Array[0..4095] Of Byte;
  ArgLen, ArgStart0 : LongInt;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  TestMode : Boolean;

{ --- PMWIN.DLL, PMGPI.DLL, PMVIOP.DLL, DOSCALLS.DLL --- }

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Ld : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Fl : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdB(A : LongInt) : LongInt;
Var Q : PByte;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NStr := R;
End;

{ duree en millisecondes -> "3,2 s" }
Function SecStr(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  SecStr := IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s';
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 255) Do
  Begin
    S := S + ' ';
    Dec(N);
  End;
  Spaces := S;
End;

Function TrimR(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

{ nombre d'espaces au debut de S }
Function IndentOf(S : String) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  IndentOf := K;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

{ position de T dans S a partir de l'indice K (0 : absent) }
Function PosFrom(T, S : String; K : LongInt) : LongInt;
Var P : LongInt;
Begin
  PosFrom := 0;
  If K < 1 Then K := 1;
  If K > Length(S) Then Exit;
  P := Pos(T, Copy(S, K, 255));
  If P > 0 Then PosFrom := P + K - 1;
End;

{ copie memoire avec recouvrement }
Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
End;

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    FileSizeOf := FileSize(F);
    Close(F);
  End;
End;

{ repertoire d'un chemin (avec \ final), nom sans repertoire, extension }
Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function HasExt(S : String) : Boolean;
Begin
  HasExt := ExtOf(S) <> '';
End;

{ chemin complet (lecteur et repertoire courants) }
Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

{ chemin relatif au repertoire D si le fichier y est, sinon complet }
Function RelTo(S, D : String) : String;
Begin
  If (D <> '') And (UpStr(DirOf(S)) = UpStr(D)) Then RelTo := NameOf(S) Else RelTo := S;
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'ASMDEV.$$$');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  DirWritable := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

{ caracteres du CP850 pour les accents des messages }
Function Acc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '^') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'e' : R := R + Chr(130);       { e aigu }
        'E' : R := R + Chr(144);       { E aigu }
        'g' : R := R + Chr(138);       { e grave }
        'a' : R := R + Chr(133);       { a grave }
        'c' : R := R + Chr(135);       { c cedille }
        'o' : R := R + Chr(147);       { o circonflexe }
        'i' : R := R + Chr(140);       { i circonflexe }
        'u' : R := R + Chr(150);       { u circonflexe }
        'x' : R := R + Chr(136);       { e circonflexe }
        't' : R := R + Chr(139);       { i trema }
        'A' : R := R + Chr(131);       { a circonflexe }
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ journal du mode /TEST : sortie standard et port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  WriteLn(S);
  S := S + Chr(13) + Chr(10);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    asm
      mov dx,3FDh
      mov ecx,100000
    @w:
      in al,dx
      test al,20h
      jnz @ok
      dec ecx
      jnz @w
    @ok:
      mov dx,3F8h
      mov eax,C
      out dx,al
    end;
  End;
End;

{ boites de message : la minuterie de compilation est suspendue tant
  qu'une boite modale est ouverte (InModal) }
Procedure ShowMsg(Text, Cap : String; Fl : LongInt);
Begin
  If TestMode Then
  Begin
    Log('[' + Cap + '] ' + Text);
    Exit;
  End;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskYesNo(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InModal);
  AskYesNo := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InModal);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem                           }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat du lexeur au debut de chaque
  ligne (C octets). Inserer ou supprimer une ligne deplace seulement
  l'index. Sources UTF-8 : puis l'origine de chaque case (ORGSZ octets :
  decalage de la ligne dans le fichier d'origine RawMem ou -1, longueur
  plus fin de ligne OE_* dans les 4 bits du haut, nombre de caracteres
  a perte), voir LoadFile et SaveFile. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C + C * ORGSZ;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), C, $13) <> 0 Then P := 0;
  AllocBlock := P;
End;

Procedure SetLayout(W : LongInt);
Begin
  Wins[W].IdxOfs := Wins[W].Cap * SLOT;
  Wins[W].FreeOfs := Wins[W].IdxOfs + Wins[W].Cap * 4;
  Wins[W].StOfs := Wins[W].FreeOfs + Wins[W].Cap * 4;
  Wins[W].OrgOfs := Wins[W].StOfs + Wins[W].Cap;
End;

Function SlotOf(W, I : LongInt) : LongInt;
Begin
  SlotOf := RdL(Wins[W].Mem + Wins[W].IdxOfs + I * 4);
End;

Function LineAddr(W, I : LongInt) : LongInt;
Begin
  LineAddr := Wins[W].Mem + SlotOf(W, I) * SLOT;
End;

Function GetLine(W, I : LongInt) : String;
Var P : PStr;
Begin
  If (W < 0) Or (I < 0) Or (I >= Wins[W].NLines) Then GetLine := ''
  Else
  Begin
    P := Pointer(LineAddr(W, I));
    GetLine := P^;
  End;
End;

Function LineLen(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then LineLen := 0
  Else LineLen := RdB(LineAddr(W, I));
End;

{ --- marques des messages : une ligne inseree ou supprimee dans un
  fichier decale les lignes des messages qui le concernent --- }
Function FileIdx(N : String) : LongInt;
Var K : LongInt;
Begin
  FileIdx := -1;
  If N = '' Then Exit;
  For K := 0 To NMsgFiles - 1 Do
    If MsgFiles[K] = N Then
    Begin
      FileIdx := K;
      Exit;
    End;
End;

Procedure MsgShift(W, I, D : LongInt);
Var F, K : LongInt;
Begin
  If (MsgCount = 0) Or (Wins[W].FileName = '') Then Exit;
  F := FileIdx(Wins[W].FileName);
  If F < 0 Then Exit;
  For K := 0 To MsgCount - 1 Do
    If (MsgFile[K] = F) And (MsgLine[K] > I) Then
    Begin
      If (D < 0) And (MsgLine[K] = I + 1) Then Continue;
      MsgLine[K] := MaxI(1, MsgLine[K] + D);
    End;
End;

{ ==================================================================== }
{ Annuler / Retablir                                                    }
{ ==================================================================== }
{ Chaque fenetre d'edition a deux journaux (blocs DosAllocMem) : Annuler
  (UMem, ULen) et Retablir (RMem, RLen). Les trois operations de base sur
  les lignes y ecrivent leur inverse : SetLine (U_SET : ancien texte),
  DocIns (U_INS : la ligne inseree) et DocDel (U_DEL : texte de la ligne
  supprimee). Un enregistrement : longueur (1 octet), texte, puis un
  en-tete de 18 octets (genre, longueur, ligne, groupe, colonne et ligne
  du curseur) : on peut le lire depuis la fin (Annuler) ou depuis le debut
  (oubli des plus anciens quand le journal est plein). Une action de
  l'utilisateur (frappe sur une ligne, Entree, Coller, Remplacer tout...)
  forme un groupe (UndoBegin) ; Annuler defait tout le dernier groupe et
  ecrit les inverses dans Retablir, et reciproquement. }

Const
  U_SET = 1; U_INS = 2; U_DEL = 3;
  UHDR = 18;

Var
  UTarget : LongInt;                   { 0 : action (Annuler, efface Retablir), 1 : Retablir, 2 : Annuler }
  UndoOff : Boolean;                   { chargement d'un fichier : pas de journal }
  UGrpSeq : LongInt;
  UBegX, UBegY : LongInt;              { curseur au debut du groupe }

Procedure UndoAlloc(W : LongInt);
Begin
  Wins[W].UMem := 0; Wins[W].RMem := 0;
  Wins[W].ULen := 0; Wins[W].RLen := 0;
  If DosAllocMem(LongInt(@Wins[W].UMem), UNDOSZ, $13) <> 0 Then Wins[W].UMem := 0;
  If DosAllocMem(LongInt(@Wins[W].RMem), REDOSZ, $13) <> 0 Then Wins[W].RMem := 0;
  Wins[W].UCurGrp := 0; Wins[W].UTypeLine := -1; Wins[W].UBroken := False; Wins[W].SavedGrp := 0;
End;

Procedure UndoFree(W : LongInt);
Begin
  If Wins[W].UMem <> 0 Then Dummy := DosFreeMem(Wins[W].UMem);
  If Wins[W].RMem <> 0 Then Dummy := DosFreeMem(Wins[W].RMem);
  Wins[W].UMem := 0; Wins[W].RMem := 0; Wins[W].ULen := 0; Wins[W].RLen := 0;
End;

{ groupe de l'enregistrement au sommet d'un journal (0 : vide) }
Function TopGrp(M, L : LongInt) : LongInt;
Begin
  If (M = 0) Or (L < UHDR + 1) Then TopGrp := 0
  Else TopGrp := RdL(M + L - UHDR + 6);
End;

{ debut d'une action : nouveau groupe, sauf frappe continue sur la meme
  ligne (Typing) }
Procedure UndoBegin(W : LongInt; Typing : Boolean);
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Typing And (Wins[W].UTypeLine = Wins[W].CY) And (Wins[W].UCurGrp <> 0) And
     (TopGrp(Wins[W].UMem, Wins[W].ULen) = Wins[W].UCurGrp) Then Exit;
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Typing Then Wins[W].UTypeLine := Wins[W].CY Else Wins[W].UTypeLine := -1;
End;

{ oublier les groupes les plus anciens jusqu'a liberer Need octets ; faux
  si le groupe en cours lui-meme ne tient pas }
Function UndoTrim(W, Need : LongInt) : Boolean;
Var M, P, G, L : LongInt;
Begin
  UndoTrim := False;
  M := Wins[W].UMem;
  While UNDOSZ - Wins[W].ULen < Need Do
  Begin
    If Wins[W].ULen = 0 Then Exit;
    { groupe du premier enregistrement }
    L := RdB(M);
    G := RdL(M + 1 + L + 6);
    If G = Wins[W].UCurGrp Then Exit;
    P := 0;
    While P < Wins[W].ULen Do
    Begin
      L := RdB(M + P);
      If RdL(M + P + 1 + L + 6) <> G Then Break;
      P := P + L + 1 + UHDR;
    End;
    MemMove(M + P, M, Wins[W].ULen - P);
    Wins[W].ULen := Wins[W].ULen - P;
  End;
  UndoTrim := True;
End;

Procedure URec(W, Kind, Line : LongInt; Const S : String);
Var M, L, N, Sz, P, K : LongInt;
Begin
  If UndoOff Or (Wins[W].Kind <> WK_EDIT) Or Wins[W].ReadOnly Then Exit;
  If UTarget = 1 Then Begin M := Wins[W].RMem; L := Wins[W].RLen; Sz := REDOSZ; End
  Else
  Begin
    M := Wins[W].UMem; L := Wins[W].ULen; Sz := UNDOSZ;
    { une nouvelle modification rend Retablir caduc }
    If UTarget = 0 Then Wins[W].RLen := 0;
  End;
  If M = 0 Then Exit;
  If (UTarget = 0) And Wins[W].UBroken Then Exit;
  N := Length(S);
  If L + N + 1 + UHDR > Sz Then
  Begin
    If UTarget = 1 Then
    Begin
      { Retablir plein : on le vide (rare) }
      Wins[W].RLen := 0;
      L := 0;
    End
    Else If Not UndoTrim(W, N + 1 + UHDR) Then
    Begin
      { action plus grosse que le journal : on ne peut plus l'annuler }
      Wins[W].ULen := 0;
      Wins[W].UBroken := True;
      Exit;
    End
    Else L := Wins[W].ULen;
  End;
  P := M + L;
  WrB(P, N);
  For K := 1 To N Do WrB(P + K, Ord(S[K]));
  P := P + N + 1;
  WrB(P, Kind); WrB(P + 1, N);
  WrL(P + 2, Line); WrL(P + 6, Wins[W].UCurGrp);
  WrL(P + 10, UBegX); WrL(P + 14, UBegY);
  If UTarget = 1 Then Wins[W].RLen := L + N + 1 + UHDR Else Wins[W].ULen := L + N + 1 + UHDR;
End;

Procedure Touch(W, I : LongInt);
Begin
  If I < Wins[W].StValid Then Wins[W].StValid := MaxI(0, I);
  Wins[W].Modified := True;
  Inc(EditSeq);
End;

{ ecrire la ligne I sans journal (DocIns, chargement) }
Procedure PutLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  P^ := S;
End;

Procedure SetLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  If P^ = S Then Exit;
  URec(W, U_SET, I, P^);
  P^ := S;
  Touch(W, I + 1);
End;

{ nouveau document vide de capacite C (aucune ligne) }
Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Wins[W].Mem := AllocBlock(BlockSize(C));
  If Wins[W].Mem = 0 Then Exit;
  Wins[W].Cap := C;
  SetLayout(W);
  { cases libres : C-1 ... 0 (la case 0 sort en premier) }
  For K := 0 To C - 1 Do WrL(Wins[W].Mem + Wins[W].FreeOfs + K * 4, C - 1 - K);
  Wins[W].FreeCnt := C;
  Wins[W].NLines := 0;
  Wins[W].StValid := 0;
  UndoAlloc(W);
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  If Wins[W].Mem <> 0 Then Dummy := DosFreeMem(Wins[W].Mem);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].RawMem := 0; Wins[W].RawLen := 0;
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
  UndoFree(W);
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt, OldOrg : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  OldOrg := OldMem + Wins[W].OrgOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  MemMove(OldOrg, NM + Wins[W].OrgOfs, OldCap * ORGSZ);
  { nouvelles cases libres OldCap..NC-1, au-dessous des anciennes libres }
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Wins[W].FreeOfs + (NC - OldCap) * 4, Wins[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Wins[W].FreeOfs + K * 4, NC - 1 - K);
  Wins[W].FreeCnt := Wins[W].FreeCnt + NC - OldCap;
  Dummy := DosFreeMem(OldMem);
  DocGrow := True;
End;

{ inserer la ligne S avant la ligne I (I = NLines : a la fin) }
Function DocIns(W, I : LongInt; S : String) : Boolean;
Var Sl, A : LongInt;
Begin
  DocIns := False;
  If Wins[W].FreeCnt = 0 Then
    If Not DocGrow(W) Then
    Begin
      ShowMsg(Acc('M^emoire insuffisante : le fichier est trop grand.'), PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
  Dec(Wins[W].FreeCnt);
  Sl := RdL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4);
  A := Wins[W].Mem + Wins[W].IdxOfs;
  MemMove(A + I * 4, A + (I + 1) * 4, (Wins[W].NLines - I) * 4);
  WrL(A + I * 4, Sl);
  Inc(Wins[W].NLines);
  WrB(Wins[W].Mem + Sl * SLOT, 0);
  { ligne nouvelle : sans origine dans le fichier (sources UTF-8) }
  WrL(Wins[W].Mem + Wins[W].OrgOfs + Sl * ORGSZ, -1);
  PutLine(W, I, S);
  URec(W, U_INS, I, '');
  Touch(W, I);
  If Not UndoOff Then MsgShift(W, I, 1);
  DocIns := True;
End;

Procedure DocDel(W, I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  URec(W, U_DEL, I, GetLine(W, I));
  A := Wins[W].Mem + Wins[W].IdxOfs;
  WrL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4, SlotOf(W, I));
  Inc(Wins[W].FreeCnt);
  MemMove(A + (I + 1) * 4, A + I * 4, (Wins[W].NLines - I - 1) * 4);
  Dec(Wins[W].NLines);
  Touch(W, I);
  MsgShift(W, I, -1);
End;

Function UndoAvail(W : LongInt) : Boolean;
Begin
  UndoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].ULen > 0);
End;

Function RedoAvail(W : LongInt) : Boolean;
Begin
  RedoAvail := (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].RLen > 0);
End;

{ defaire le dernier groupe du journal Annuler (Redo faux) ou Retablir
  (Redo vrai) ; rend faux si le journal est vide }
Function UndoStep(W : LongInt; Redo : Boolean) : Boolean;
Var M, G, H, N, Kind, Line, K, X, Y : LongInt; S : String;
Begin
  UndoStep := False;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Redo Then Begin M := Wins[W].RMem; N := Wins[W].RLen; End
  Else Begin M := Wins[W].UMem; N := Wins[W].ULen; End;
  If (M = 0) Or (N <= 0) Then Exit;
  G := TopGrp(M, N);
  Inc(UGrpSeq);
  Wins[W].UCurGrp := UGrpSeq;
  Wins[W].UBroken := False;
  UBegX := Wins[W].CX; UBegY := Wins[W].CY;
  If Redo Then UTarget := 2 Else UTarget := 1;
  X := Wins[W].CX; Y := Wins[W].CY;
  While (N > 0) And (TopGrp(M, N) = G) Do
  Begin
    H := M + N - UHDR;
    Kind := RdB(H);
    K := RdB(H + 1);
    Line := RdL(H + 2);
    X := RdL(H + 10); Y := RdL(H + 14);
    S := '';
    For N := 1 To K Do S := S + Chr(RdB(H - K + N - 1));
    N := H - K - 1 - M;
    If Redo Then Wins[W].RLen := N Else Wins[W].ULen := N;
    Case Kind Of
      U_SET : SetLine(W, Line, S);
      U_INS : DocDel(W, Line);
      U_DEL : If DocIns(W, Line, S) Then ;
    End;
    If Redo Then N := Wins[W].RLen Else N := Wins[W].ULen;
  End;
  UTarget := 0;
  Wins[W].UTypeLine := -1;
  Wins[W].SelOn := False;
  If Wins[W].NLines = 0 Then
  Begin
    UndoOff := True;
    If DocIns(W, 0, '') Then ;
    UndoOff := False;
  End;
  Wins[W].CX := X; Wins[W].CY := Y;
  { le texte est-il revenu a l'etat enregistre ? }
  Wins[W].Modified := TopGrp(Wins[W].UMem, Wins[W].ULen) <> Wins[W].SavedGrp;
  UndoStep := True;
End;

{ a l'enregistrement : l'etat courant devient l'etat "non modifie" }
Procedure UndoMarkSaved(W : LongInt);
Begin
  Wins[W].SavedGrp := TopGrp(Wins[W].UMem, Wins[W].ULen);
  Wins[W].UTypeLine := -1;
  Wins[W].UCurGrp := 0;
End;


{ ==================================================================== }
{ Coloration syntaxique des onze assembleurs                            }
{ ==================================================================== }
{ LexLine colore la ligne S pour le processeur LexCpu : etiquette en
  colonne 1, mnemonique (ou macro inconnue), operandes (registres,
  nombres, chaines, symboles), commentaire. Les assembleurs n'ont pas de
  commentaire sur plusieurs lignes : l'etat rendu est toujours 0 (il est
  garde pour la charpente commune, voir StateAt). Les listes de mots sont
  dans AsmWords : chaque ligne commence par le processeur ('0' + CPU_*,
  'A' pour le 80386, 'B' pour le 8086, qui prend aussi les listes 'A') et le genre (M mnemonique, R registre, D
  directive), puis les mots en majuscules separes par des blancs. }

Const
  NASMW = 60;
  AsmWords : Array[1..NASMW] Of String[250] = (
    { Z80 }
    '0M ADC ADD AND BIT CALL CCF CP CPD CPDR CPI CPIR CPL DAA DEC DI DJNZ EI EX EXX HALT IM IN INC IND ' +
      'INDR INI INIR JP JR LD LDD LDDR LDI LDIR NEG NOP OR OTDR OTIR OUT OUTD OUTI POP PUSH RES RET ',
    '0M RETI RETN RL RLA RLC RLCA RLD RR RRA RRC RRCA RRD RST SBC SCF SET SLA SRA SRL SUB XOR SLL ',
    '0R A B C D E H L F I R AF BC DE HL IX IY SP PC IXH IXL IYH IYL NZ Z NC PO PE P M ',
    '0D ORG EQU DB DW DS DEFB DEFW DEFS DEFM DEFL END SET TITLE PAGE INCLUDE IF ELSE ENDIF MACRO ENDM ' +
      'BYTE WORD TEXT ASCII ASCIZ DC NAME CSEG DSEG ASEG PUBLIC EXTRN ENT ',
    { 8080 }
    '1M ACI ADC ADD ADI ANA ANI CALL CC CM CMA CMC CMP CNC CNZ CP CPE CPI CPO CZ DAA DAD DCR DCX DI EI ' +
      'HLT IN INR INX JC JM JMP JNC JNZ JP JPE JPO JZ LDA LDAX LHLD LXI MOV MVI NOP ORA ORI OUT PCHL ',
    '1M POP PUSH RAL RAR RC RET RLC RM RNC RNZ RP RPE RPO RRC RST RZ SBB SBI SHLD SPHL STA STAX STC SUB ' +
      'SUI XCHG XRA XRI XTHL RIM SIM ',
    '1R A B C D E H L M SP PSW ',
    '1D ORG EQU DB DW DS END SET TITLE PAGE INCLUDE IF ELSE ENDIF MACRO ENDM DEFB DEFW DEFS NAME CSEG ' +
      'DSEG ASEG PUBLIC EXTRN ',
    { 6502 }
    '2M ADC AND ASL BCC BCS BEQ BIT BMI BNE BPL BRK BVC BVS CLC CLD CLI CLV CMP CPX CPY DEC DEX DEY EOR ' +
      'INC INX INY JMP JSR LDA LDX LDY LSR NOP ORA PHA PHP PLA PLP ROL ROR RTI RTS SBC SEC SED SEI STA ',
    '2M STX STY TAX TAY TSX TXA TXS TYA BRA PHX PHY PLX PLY STZ TRB TSB ',
    '2R A X Y ',
    '2D ORG EQU DB DW DS END BYTE WORD TEXT ASC DFB DFW DS RMB FCB FDB FCC ALIGN INCLUDE IF ELSE ENDIF ' +
      'MACRO ENDM DEFB DEFW SET TITLE PAGE ',
    { 68000 }
    '3M ABCD ADD ADDA ADDI ADDQ ADDX AND ANDI ASL ASR BCC BCS BEQ BGE BGT BHI BLE BLS BLT BMI BNE BPL ' +
      'BVC BVS BRA BSR BCHG BCLR BSET BTST BHS BLO CHK CLR CMP CMPA CMPI CMPM DBCC DBCS DBEQ DBF DBRA ',
    '3M DBNE DBGE DBGT DBLE DBLT DBMI DBPL DBT DBHI DBLS DBVC DBVS DIVS DIVU EOR EORI EXG EXT ILLEGAL ' +
      'JMP JSR LEA LINK LSL LSR MOVE MOVEA MOVEM MOVEP MOVEQ MULS MULU NBCD NEG NEGX NOP NOT OR ORI ',
    '3M PEA RESET ROL ROR ROXL ROXR RTE RTR RTS SBCD SCC SCS SEQ SF SGE SGT SHI SLE SLS SLT SMI SNE SPL ' +
      'ST SVC SVS STOP SUB SUBA SUBI SUBQ SUBX SWAP TAS TRAP TRAPV TST UNLK ',
    '3R D0 D1 D2 D3 D4 D5 D6 D7 A0 A1 A2 A3 A4 A5 A6 A7 SP PC SR CCR USP ',
    '3D ORG EQU DC DS DCB END SECTION XDEF XREF OPT INCLUDE MACRO ENDM IF IFC IFNC IFEQ IFNE ENDC SET ' +
      'REG EVEN TTL NOLIST LIST PAGE SPC RORG OFFSET IDNT CNOP ALIGN ',
    { ARM }
    '4M ADC ADD AND B BIC BL BLX BX CDP CLZ CMN CMP EOR LDC LDM LDR LDRB LDRH LDRSB LDRSH LDRD LDRT ' +
      'LDRBT MCR MCRR MLA MOV MRC MRRC MRS MSR MUL MVN ORR RSB RSC SBC SMLAL SMULL STC STM STR STRB ',
    '4M STRH STRD STRT STRBT SUB SWI SVC SWP SWPB TEQ TST UMLAL UMULL NOP PUSH POP ADR LSL LSR ASR ROR ' +
      'RRX NEG BKPT LDMIA LDMIB LDMDA LDMDB LDMFD LDMFA LDMED LDMEA STMIA STMIB STMDA STMDB STMFD ',
    '4M STMFA STMED STMEA QADD QSUB QDADD QDSUB SMLABB SMLABT SMLATB SMLATT SMULBB SMULBT SMULTB ' +
      'SMULTT SMLAWB SMLAWT SMULWB SMULWT SMLALBB PLD CBZ CBNZ MOVS ADDS SUBS ',
    '4R R0 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 SP LR PC IP FP SL CPSR SPSR APSR ' +
      'CPSR_C CPSR_F CPSR_FC CPSR_FSXC SPSR_C SPSR_F SPSR_FC A1 A2 A3 A4 V1 V2 V3 V4 V5 V6 V7 V8 ',
    '4D AREA DCD DCB DCW EQU END ENTRY ALIGN SPACE EXPORT IMPORT CODE32 CODE16 THUMB ARM LTORG GLOBAL ' +
      'EXTERN PRESERVE8 REQUIRE8 RN FILL ',
    { MSP430 }
    '5M ADD ADDC AND BIC BIS BIT CALL CMP DADD JC JEQ JGE JHS JL JLO JMP JN JNC JNE JNZ JZ MOV PUSH ' +
      'RETI RRA RRC SUB SUBC SWPB SXT XOR ADC BR CLR CLRC CLRN CLRZ DADC DEC DECD DINT EINT INC INCD ',
    '5M INV NOP POP RET RLA RLC SBC SETC SETN SETZ TST ',
    '5R R0 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 PC SP SR CG ',
    '5D ORG EQU DB DW DS BYTE WORD BSS END EVEN ALIGN TEXT DATA SECT INCLUDE ',
    { 6809 }
    '6M ABX ADCA ADCB ADDA ADDB ADDD ANDA ANDB ANDCC ASL ASLA ASLB ASR ASRA ASRB BCC BCS BEQ BGE BGT ' +
      'BHI BHS BITA BITB BLE BLO BLS BLT BMI BNE BPL BRA BRN BSR BVC BVS CLR CLRA CLRB CMPA CMPB CMPD ',
    '6M CMPS CMPU CMPX CMPY COM COMA COMB CWAI DAA DEC DECA DECB EORA EORB EXG INC INCA INCB JMP JSR ' +
      'LBCC LBCS LBEQ LBGE LBGT LBHI LBHS LBLE LBLO LBLS LBLT LBMI LBNE LBPL LBRA LBRN LBSR LBVC ',
    '6M LBVS LDA LDB LDD LDS LDU LDX LDY LEAS LEAU LEAX LEAY LSL LSLA LSLB LSR LSRA LSRB MUL NEG NEGA ' +
      'NEGB NOP ORA ORB ORCC PSHS PSHU PULS PULU ROL ROLA ROLB ROR RORA RORB RTI RTS SBCA SBCB SEX ',
    '6M STA STB STD STS STU STX STY SUBA SUBB SUBD SWI SWI2 SWI3 SYNC TFR TST TSTA TSTB OS9 ',
    '6R A B D X Y U S PC CC DP PCR ',
    '6D ORG EQU SET FCB FDB FCC FCS RMB MOD EMOD END NAM TTL USE IFEQ IFNE IFLT IFLE IFGT IFGE IFP1 ' +
      'ENDC SETDP OPT PAG SPC CSECT ENDSECT VSECT ENDS ELSE ',
    { Z8000 }
    '7M ADC ADCB ADD ADDB ADDL AND ANDB BIT BITB CALL CALR CLR CLRB COM COMB CP CPB CPL DAB DEC DECB DI ' +
      'DIV DIVL DJNZ DBJNZ EI EX EXB EXTS EXTSB EXTSL HALT IN INB INC INCB IRET JP JR LD LDA LDAR LDB ',
    '7M LDCTL LDK LDL LDM LDR LDRB LDRL MULT MULTL NEG NEGB NOP OR ORB OUT OUTB POP POPL PUSH PUSHL RES ' +
      'RESB RET RL RLB RLC RLCB RR RRB RRC RRCB SBC SBCB SC SDA SDL SET SETB SLA SLL SRA SRL SUB SUBB ',
    '7M SUBL TCC TEST TESTB TESTL TSET XOR XORB LDIR LDIRB LDDR LDDRB CPIR CPIRB ',
    '7R R0 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 RH0 RH1 RH2 RH3 RH4 RH5 RH6 RH7 RL0 RL1 ' +
      'RL2 RL3 RL4 RL5 RL6 RL7 RR0 RR2 RR4 RR6 RR8 RR10 RR12 RR14 RQ0 RQ4 RQ8 RQ12 FCW PSAP NSP ',
    '7R REFRESH Z NZ C NC EQ NE OV NOV MI PL LT GE LE GT ULT UGE ULE UGT ',
    '7D ORG EQU DB DW DL DS BYTE WORD LONG BSS EVEN END ',
    { p-code }
    '8M ABI ABR ADI ADR LAND DIF DVI DVR CHK FLO FLT INN INT IOR MODI MPI MPR NGI NGR LNOT SRS SBI SBR ' +
      'SGS SQI SQR STO IXS UNI LDE CSP LDCN ADJ FJP INC IND IXA LAO LSA LAE MOV LDO SAS SRO XJP RNP ',
    '8M CIP EQU GEQ GRT LDA LDC LEQ LES LOD NEQ STR UJP LDP STP LDM STM LDB STB IXP RBP CBP EQUI GEQI ' +
      'GRTI LLA LDCI LEQI LESI LDL NEQI STL CXP CLP CGP LPA STE EFJ NFJ BPT XIT NOP SLDC ',
    '8M SLDL1 SLDL2 SLDL3 SLDL4 SLDL5 SLDL6 SLDL7 SLDL8 SLDL9 SLDL10 SLDL11 SLDL12 SLDL13 SLDL14 ' +
      'SLDL15 SLDL16 SLDO1 SLDO2 SLDO3 SLDO4 SLDO5 SLDO6 SLDO7 SLDO8 SLDO9 SLDO10 SLDO11 SLDO12 ',
    '8M SLDO13 SLDO14 SLDO15 SLDO16 SIND0 SIND1 SIND2 SIND3 SIND4 SIND5 SIND6 SIND7 ',
    '8D DB ORG END ',
    { 8089 }
    '9M ADD ADDB ADDBI ADDI AND ANDB ANDBI ANDI CALL CLR DEC DECB HLT INC INCB JBT JMCE JMCNE JMP JNBT ' +
      'JNZ JNZB JZ JZB LCALL LJBT LJMCE LJMCNE LJMP LJNBT LJNZ LJNZB LJZ LJZB LPD LPDI MOV MOVB MOVBI ',
    '9M MOVI MOVP NOP NOT NOTB OR ORB ORBI ORI SETB SINTR TSL WID XFER ',
    '9R GA GB GC BC TP IX CC MC PP ',
    '9D ORG EQU DB DW DD DS BYTE WORD BSS EVEN NAME SEGMENT ENDS PUBLIC EXTRN END ',
    { 80386 (ML) }
    'AM AAA AAD AAM AAS ADC ADD AND BOUND BSF BSR BSWAP BT BTC BTR BTS CALL CBW CDQ CLC CLD CLI CMC CMP ' +
      'CMPSB CMPSD CMPSW CMPXCHG CWD CWDE DAA DAS DEC DIV ENTER HLT IDIV IMUL IN INC INSB INSD INT INTO ',
    'AM IRET IRETD JA JAE JB JBE JC JCXZ JECXZ JE JG JGE JL JLE JMP JNA JNAE JNB JNBE JNC JNE JNG JNGE ' +
      'JNL JNLE JNO JNP JNS JNZ JO JP JPE JPO JS JZ LAHF LDS LEA LEAVE LES LFS LGS LODSB LODSD LODSW ',
    'AM LOOP LOOPE LOOPNE LOOPNZ LOOPZ LSS MOV MOVSB MOVSD MOVSW MOVSX MOVZX MUL NEG NOP NOT OR OUT ' +
      'OUTSB POP POPA POPAD POPF POPFD PUSH PUSHA PUSHAD PUSHF PUSHFD RCL RCR REP REPE REPNE REPNZ REPZ ',
    'AM RET RETN RETF ROL ROR SAHF SAL SAR SBB SCASB SCASD SCASW SETA SETAE SETB SETBE SETC SETE SETG ' +
      'SETGE SETL SETLE SETNE SETNZ SETZ SHL SHLD SHR SHRD STC STD STI STOSB STOSD STOSW SUB TEST XADD ',
    'AM XCHG XLAT XOR INVOKE ',
    'AR EAX EBX ECX EDX ESI EDI EBP ESP AX BX CX DX SI DI BP SP AL AH BL BH CL CH DL DH CS DS ES FS GS SS ',
    'AD .386 .486 .586 .MODEL .CODE .DATA .DATA? .CONST .STACK .LIST .NOLIST PROC ENDP SEGMENT ENDS END ' +
      'DB DW DD DQ DT DF EQU INCLUDE INCLUDELIB EXTERN EXTRN PUBLIC PROTO OFFSET PTR BYTE WORD DWORD ',
    'AD ADDR FLAT STDCALL ASSUME ORG ALIGN MACRO ENDM LOCAL USES SBYTE SWORD SDWORD QWORD STRUCT ' +
      'RECORD TYPEDEF OPTION COMMENT IF ELSE ENDIF IFDEF IFNDEF EXITM REPT IRP DUP SIZEOF LENGTHOF ',
    'AD NEAR FAR SHORT C PASCAL SYSCALL CASEMAP NONE TEXTEQU LABEL THIS HIGH LOW ',
    { commun : directives que tous ces assembleurs admettent }
    '*D INCLUDE END ',
    '*D EQU ORG ',
    '*D ',
    'BD .8086 .8087 .186 .286 DOSSEG GROUP STRUC TINY SMALL COMPACT MEDIUM LARGE HUGE @DATA @CODE IRPC ');

Var
  Col : Array[0..257] Of LongInt;      { couleurs des caracteres de la ligne analysee }
  LexPaint : Boolean;

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  If A < 1 Then A := 1;
  If B > 256 Then B := 256;
  For K := A To B Do Col[K] := C;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

Function CpuTag(Cpu : LongInt) : Char;
Begin
  If Cpu < 10 Then CpuTag := Chr(48 + Cpu) Else CpuTag := Chr(65 + Cpu - 10);
End;

{ le mot Wd (majuscules) est-il dans la liste Kind ('M', 'R', 'D') du
  processeur Cpu ? }
Function InWords(Cpu : LongInt; Kind : Char; Const Wd : String) : Boolean;
Var K : LongInt; T : String; C : Char;
Begin
  InWords := False;
  If Wd = '' Then Exit;
  T := ' ' + Wd + ' ';
  C := CpuTag(Cpu);
  For K := 1 To NASMW Do
    If ((AsmWords[K][1] = C) Or (AsmWords[K][1] = '*') Or ((Cpu = CPU_8086) And (AsmWords[K][1] = 'A'))) And
       (AsmWords[K][2] = Kind) Then
      If Pos(T, AsmWords[K]) > 0 Then
      Begin
        InWords := True;
        Exit;
      End;
End;

{ mnemonique de Cpu, avec ses suffixes (.B .W .L .S du 68000 et du
  MSP430, conditions et S de l'ARM) ? }
Function IsMnem(Cpu : LongInt; Wd : String) : Boolean;
Const ArmCond = 'EQNECSHSCCLOMIPLVSVCHILSGELTGTLEAL';
Var K, N, P : LongInt; U, B : String;
Begin
  U := UpStr(Wd);
  IsMnem := True;
  If InWords(Cpu, 'M', U) Then Exit;
  K := Pos('.', U);
  If (K > 1) And ((Cpu = CPU_68K) Or (Cpu = CPU_430) Or (Cpu = CPU_ARM)) Then
    If InWords(Cpu, 'M', Copy(U, 1, K - 1)) Then Exit;
  If Cpu = CPU_ARM Then
  Begin
    { B, BL... + condition, puis S ; LDR + condition + B/H/SB/SH }
    N := Length(U);
    If (N > 1) And (U[N] = 'S') And InWords(Cpu, 'M', Copy(U, 1, N - 1)) Then Exit;
    For K := 0 To 16 Do
    Begin
      P := Pos(Copy(ArmCond, K * 2 + 1, 2), Copy(U, 2, 255));
      If P > 0 Then
      Begin
        B := U;
        Delete(B, P + 1, 2);
        If InWords(Cpu, 'M', B) Then Exit;
        If (Length(B) > 1) And (B[Length(B)] = 'S') And InWords(Cpu, 'M', Copy(B, 1, Length(B) - 1)) Then Exit;
      End;
    End;
  End;
  IsMnem := False;
End;

Function IsReg(Cpu : LongInt; Wd : String) : Boolean;
Begin
  IsReg := InWords(Cpu, 'R', UpStr(Wd));
End;

Function IsDirective(Cpu : LongInt; Wd : String) : Boolean;
Var U : String;
Begin
  U := UpStr(Wd);
  IsDirective := InWords(Cpu, 'D', U) Or ((Length(U) > 1) And (U[1] = '.') And (Cpu <> CPU_68K));
End;

Function IsHexCh(C : Char) : Boolean;
Begin
  IsHexCh := ((C >= '0') And (C <= '9')) Or ((C >= 'A') And (C <= 'F')) Or ((C >= 'a') And (C <= 'f'));
End;

{ caractere d'un symbole d'assembleur }
Function IsSymCh(C : Char) : Boolean;
Begin
  IsSymCh := IsIdCh(C) Or (C = '.') Or (C = '$') Or (C = '?') Or (C = '@');
End;

{ nombre en K : $FF, 0FFh, 0xFF, %1010, 1010b, 17o, 17q, 0b101, decimal ;
  rend l'indice qui suit }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '$') Or (S[J] = '%') Or (S[J] = '&') Or (S[J] = '@') Then Inc(J)
  Else If (S[J] = '0') And (J < N) And ((S[J + 1] = 'x') Or (S[J + 1] = 'X') Or (S[J + 1] = 'b') Or (S[J + 1] = 'B')) And
          (J + 1 < N) And IsHexCh(S[J + 2]) Then J := J + 2;
  While (J <= N) And (IsHexCh(S[J]) Or (S[J] = '_')) Do Inc(J);
  If (J <= N) And (UpCase(S[J]) In ['H', 'O', 'Q']) Then Inc(J);
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ chaine '...' ou "..." en K ('' ou \' dans la chaine) ; rend l'indice qui suit }
Function LexString(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt; Q : Char;
Begin
  N := Length(S);
  Q := S[K];
  J := K + 1;
  While J <= N Do
  Begin
    If (S[J] = '\') And (J < N) And (LexCpu = CPU_ARM) Then J := J + 2
    Else If S[J] = Q Then
    Begin
      If (J < N) And (S[J + 1] = Q) Then J := J + 2 Else Break;
    End
    Else Inc(J);
  End;
  If J > N Then J := N;
  SetC(K, J, C_STR);
  LexString := J + 1;
End;

{ debut d'un commentaire en K ? }
Function IsCmtAt(Const S : String; K : LongInt) : Boolean;
Var Ch : Char;
Begin
  Ch := S[K];
  IsCmtAt := True;
  If Ch = ';' Then Exit;
  If (K = 1) And (Ch = '*') And ((LexCpu = CPU_68K) Or (LexCpu = CPU_6809) Or (LexCpu = CPU_8080) Or
     (LexCpu = CPU_Z80) Or (LexCpu = CPU_6502)) Then Exit;
  If LexCpu = CPU_ARM Then
  Begin
    If Ch = '@' Then Exit;
    If (Ch = '/') And (K < Length(S)) And (S[K + 1] = '/') Then Exit;
    If (K = 1) And (Ch = '#') Then Exit;
  End;
  If (LexCpu = CPU_430) And (Ch = '/') And (K < Length(S)) And (S[K + 1] = '/') Then Exit;
  IsCmtAt := False;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, J, Field : LongInt; Ch : Char; Wd : String; Paren : LongInt;
Begin
  LexPaint := Paint;
  LexLine := ST_NORMAL;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  If N = 0 Then Exit;
  K := 1;
  Field := 0;                          { 0 etiquette, 1 mnemonique, 2 operandes }
  Paren := 0;
  { etiquette en colonne 1 }
  If Not IsCmtAt(S, 1) And (IsSymCh(S[1]) Or IsDigit(S[1])) And (S[1] <> '.') Or
     ((S[1] = '.') And (LexCpu = CPU_ARM) And (Pos(':', S) > 0) And (Pos(':', S) < Pos(' ', S + ' '))) Then
  Begin
    J := 1;
    While (J <= N) And (IsSymCh(S[J]) Or IsDigit(S[J])) Do Inc(J);
    Wd := Copy(S, 1, J - 1);
    { un mnemonique en colonne 1 (sources sans retrait) n'est pas une etiquette }
    If (J <= N) And (S[J] = ':') Then
    Begin
      SetC(1, J, C_LBL);
      K := J + 1;
      Field := 1;
    End
    Else If IsMnem(LexCpu, Wd) And ((LexCpu = CPU_ARM) Or (LexCpu = CPU_386) Or (LexCpu = CPU_8086) Or (LexCpu = CPU_430)) Then
      Field := 1
    Else If IsDirective(LexCpu, Wd) And (Wd[1] = '.') Then Field := 1
    Else
    Begin
      SetC(1, J - 1, C_LBL);
      K := J;
      Field := 1;
    End;
  End
  Else Field := 1;
  While K <= N Do
  Begin
    Ch := S[K];
    If IsCmtAt(S, K) And (Ch <> '*') Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    If (Ch = '*') And (K = 1) And IsCmtAt(S, K) Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    If (Ch = ' ') Or (Ch = #9) Then
    Begin
      { 6809 et 68000 : ce qui suit le champ des operandes est un commentaire }
      If (Field = 3) And (Paren = 0) And ((LexCpu = CPU_6809) Or (LexCpu = CPU_68K)) Then
      Begin
        J := K;
        While (J <= N) And (S[J] = ' ') Do Inc(J);
        If (J <= N) And (S[J] <> ';') Then
        Begin
          SetC(J, N, C_CMT);
          Exit;
        End;
      End;
      Inc(K);
      Continue;
    End;
    If (Ch = '''') Or (Ch = '"') Then
    Begin
      { 'A du 68000 / Z80 : un seul caractere (AF' du Z80 : registre) }
      If (Ch = '''') And (K > 1) And (UpStr(Copy(S, K - 2, 2)) = 'AF') And (LexCpu = CPU_Z80) Then
      Begin
        SetC(K, K, C_TYPE);
        Inc(K);
        Continue;
      End;
      K := LexString(S, K);
      If Field = 2 Then Field := 3;
      Continue;
    End;
    If IsDigit(Ch) Or ((Ch = '$') And (K < N) And IsHexCh(S[K + 1])) Or
       ((Ch = '%') And (K < N) And ((S[K + 1] = '0') Or (S[K + 1] = '1'))) Or
       ((Ch = '@') And (K < N) And IsDigit(S[K + 1]) And (LexCpu <> CPU_ARM)) Then
    Begin
      If (Field = 1) And IsDigit(Ch) And (LexCpu = CPU_ARM) Then
      Begin
        { etiquette locale numerique de l'ARM : 1: }
        J := K;
        While (J <= N) And IsDigit(S[J]) Do Inc(J);
        If (J <= N) And (S[J] = ':') Then
        Begin
          SetC(K, J, C_LBL);
          K := J + 1;
          Continue;
        End;
      End;
      K := LexNumber(S, K);
      If Field = 2 Then Field := 3;
      Continue;
    End;
    If IsLetter(Ch) Or (Ch = '.') Or (Ch = '_') Or (Ch = '?') Then
    Begin
      J := K;
      While (J <= N) And (IsSymCh(S[J]) Or ((S[J] = '''') And (LexCpu = CPU_Z80) And (UpStr(Copy(S, K, J - K)) = 'AF'))) Do
        Inc(J);
      Wd := Copy(S, K, J - K);
      If Field = 1 Then
      Begin
        If IsMnem(LexCpu, Wd) Then SetC(K, J - 1, C_KW)
        Else If IsDirective(LexCpu, Wd) Then SetC(K, J - 1, C_ATTR)
        Else If (J <= N) And (S[J] = ':') Then
        Begin
          { etiquette apres un retrait : "  boucle:" }
          SetC(K, J, C_LBL);
          K := J + 1;
          Continue;
        End
        Else If IsReg(LexCpu, Wd) Then SetC(K, J - 1, C_TYPE)
        Else SetC(K, J - 1, C_TEXT);
        { LABEL EQU : le deuxieme mot est la directive }
        If Not IsMnem(LexCpu, Wd) And Not IsDirective(LexCpu, Wd) Then
        Begin
          K := J;
          Continue;
        End;
        Field := 2;
        K := J;
        Continue;
      End;
      If IsReg(LexCpu, Wd) Then SetC(K, J - 1, C_TYPE)
      Else If IsDirective(LexCpu, Wd) Then SetC(K, J - 1, C_ATTR)
      Else If (UpStr(Wd) = 'OFFSET') Or (UpStr(Wd) = 'PTR') Then SetC(K, J - 1, C_ATTR);
      If Field = 2 Then Field := 3;
      K := J;
      Continue;
    End;
    If Ch = '(' Then Inc(Paren);
    If (Ch = ')') And (Paren > 0) Then Dec(Paren);
    If Field = 2 Then Field := 3;
    Inc(K);
  End;
End;

{ etat du lexeur au debut de la ligne I de la fenetre W (toujours 0 pour
  les assembleurs ; garde pour la charpente commune) }
Function StateAt(W, I : LongInt) : LongInt;
Begin
  StateAt := ST_NORMAL;
End;

{ couleurs de la ligne I de W dans Col }
Procedure ColorLine(W, I : LongInt);
Begin
  If Wins[W].Caption <> '' Then
  Begin
    { aide : texte sans coloration }
    LexPaint := True;
    SetC(1, LineLen(W, I), C_TEXT);
    Exit;
  End;
  LexCpu := Wins[W].Cpu;
  Dummy := LexLine(GetLine(W, I), ST_NORMAL, True);
End;

{ ==================================================================== }
{ Detection du processeur d'un source                                   }
{ ==================================================================== }
{ Chaque ligne de code (sans commentaire) apporte des points aux
  processeurs dont elle utilise un mnemonique (1 point) et surtout des
  formes qui leur sont propres (3 a 6 points). Le meilleur total gagne ;
  egalite ou aucun point : l'extension decide (CpuOfExt). }

Var DetScore : Array[0..NCPU - 1] Of LongInt;

Procedure DetAdd(C, N : LongInt);
Begin
  DetScore[C] := DetScore[C] + N;
End;

{ une ligne du source (majuscules, sans commentaire) }
Procedure DetLine(S : String);
Var U, Mn, Op, T : String; K, J, C : LongInt;
Begin
  U := UpStr(S);
  If Trim(U) = '' Then Exit;
  { directive en colonne 1 (.386, .MODEL, EXTERN... ; .text, .global...) }
  T := Trim(U);
  J := 1;
  While (J <= Length(T)) And Not (T[J] In [' ', #9, ':']) Do Inc(J);
  T := ' ' + Copy(T, 1, J - 1) + ' ';
  { 8086 (MASM 5) ou 80386 (ML) : .MODEL dit lequel ; .CODE, .DATA... sont
    communs aux deux }
  If Pos(T, ' .8086 .186 .286 DOSSEG ') > 0 Then
  Begin
    DetAdd(CPU_8086, 8);
    Exit;
  End;
  If T = ' .MODEL ' Then
  Begin
    If Pos('FLAT', U) > 0 Then DetAdd(CPU_386, 8)
    Else If (Pos('TINY', U) > 0) Or (Pos('SMALL', U) > 0) Or (Pos('COMPACT', U) > 0) Or (Pos('MEDIUM', U) > 0) Or
            (Pos('LARGE', U) > 0) Or (Pos('HUGE', U) > 0) Then DetAdd(CPU_8086, 8)
    Else DetAdd(CPU_386, 4);
    Exit;
  End;
  If Pos(T, ' .CODE .DATA .DATA? .CONST .STACK EXTRN PUBLIC ') > 0 Then
  Begin
    DetAdd(CPU_386, 3);
    DetAdd(CPU_8086, 3);
    Exit;
  End;
  If Pos(T, ' .386 .386P .486 .586 EXTERN INCLUDELIB OPTION ') > 0 Then
  Begin
    DetAdd(CPU_386, 6);
    Exit;
  End;
  If Pos(T, ' .GLOBAL .GLOBL .TEXT .ARM .THUMB .SYNTAX .SECTION ') > 0 Then
  Begin
    DetAdd(CPU_ARM, 3);
    Exit;
  End;
  { mnemonique : premier mot apres l'etiquette eventuelle }
  K := 1;
  If (U[1] <> ' ') And (U[1] <> #9) Then
  Begin
    While (K <= Length(U)) And Not (U[K] In [' ', #9, ':']) Do Inc(K);
    If (K <= Length(U)) And (U[K] = ':') Then Inc(K);
  End;
  While (K <= Length(U)) And (U[K] In [' ', #9]) Do Inc(K);
  J := K;
  While (J <= Length(U)) And Not (U[J] In [' ', #9]) Do Inc(J);
  Mn := Copy(U, K, J - K);
  Op := Trim(Copy(U, J, 255));
  { mot de la colonne 1 sans retrait (sources ARM ou MSP430 sans etiquette) }
  If (K = 1) Or (Mn = '') Then Exit;
  For C := 0 To NCPU - 1 Do
    If IsMnem(C, Mn) Then DetAdd(C, 1);
  { formes propres }
  T := ' ' + Mn + ' ';
  { Z80 }
  If (Mn = 'LD') And ((Pos('(HL)', Op) > 0) Or (Pos('(IX', Op) > 0) Or (Pos('(IY', Op) > 0) Or (Copy(Op, 1, 2) = 'A,') Or
     (Copy(Op, 1, 3) = 'HL,') Or (Copy(Op, 1, 3) = 'BC,') Or (Copy(Op, 1, 3) = 'DE,') Or (Copy(Op, 1, 3) = 'SP,')) Then DetAdd(CPU_Z80, 5);
  If Pos(T, ' DJNZ LDIR LDDR EXX JR CPIR OTIR ') > 0 Then DetAdd(CPU_Z80, 4);
  If (Mn = 'LD') And ((Copy(Op, 1, 3) = 'RL0') Or (Copy(Op, 1, 1) = 'R')) And (Pos(',', Op) > 0) Then DetAdd(CPU_Z8K, 3);
  { 8080 }
  If Pos(T, ' MVI LXI LDAX STAX DAD INX DCX INR DCR HLT XCHG PCHL SHLD LHLD JMP ') > 0 Then DetAdd(CPU_8080, 3);
  If (Mn = 'MOV') And (Length(Op) = 3) And (Op[2] = ',') And (Pos(Op[1], 'ABCDEHLM') > 0) And (Pos(Op[3], 'ABCDEHLM') > 0) Then
    DetAdd(CPU_8080, 6);
  { 6502 }
  If (Pos(T, ' LDA STA LDX LDY STX STY ') > 0) And ((Copy(Op, 1, 2) = '#$') Or (Copy(Op, 1, 1) = '$') Or (Pos(',X', Op) > 0) Or
     (Pos(',Y', Op) > 0)) Then DetAdd(CPU_6502, 5);
  If Pos(T, ' JSR RTS BNE BEQ INX DEX INY DEY TAX TXA BRK CLC SEC ') > 0 Then DetAdd(CPU_6502, 2);
  If Pos(T, ' TAY TYA PHA PLA BCC BCS ') > 0 Then DetAdd(CPU_6502, 2);
  { 68000 }
  If (Pos('.L ', U + ' ') > 0) Or (Pos('.W ', U + ' ') > 0) Or (Pos('.B ', U + ' ') > 0) Then
    If (Pos('MOVE', Mn) = 1) Or (Pos('ADD', Mn) = 1) Or (Pos('SUB', Mn) = 1) Or (Pos('CMP', Mn) = 1) Or (Pos('CLR', Mn) = 1) Or
       (Pos('TST', Mn) = 1) Or (Pos('LEA', Mn) = 1) Or (Pos('BRA', Mn) = 1) Or (Pos('BSR', Mn) = 1) Or (Pos('DB', Mn) = 1) Then
      DetAdd(CPU_68K, 6);
  If (Pos('D0', Op) > 0) Or (Pos('D1', Op) > 0) Or (Pos('A0', Op) > 0) Or (Pos('A1', Op) > 0) Or (Pos('(A7)', Op) > 0) Or
     (Pos('(SP)+', Op) > 0) Or (Pos('-(SP)', Op) > 0) Then DetAdd(CPU_68K, 2);
  If Pos(T, ' MOVEQ MOVEM LEA TRAP DBRA DBF RTS LINK UNLK PEA EXG SWAP ') > 0 Then DetAdd(CPU_68K, 3);
  { ARM }
  If (Pos('R0', Op) > 0) Or (Pos('R1', Op) > 0) Or (Pos('LR', Op) > 0) Or (Pos('PC}', Op) > 0) Then DetAdd(CPU_ARM, 2);
  If (Pos(T, ' LDR STR LDMFD STMFD BX BL SVC SWI ADR ORR MVN ') > 0) Then DetAdd(CPU_ARM, 3);
  { PUSH/POP : liste de registres entre accolades pour l'ARM, un seul operande pour le 386 }
  If (Mn = 'PUSH') Or (Mn = 'POP') Then
    If Copy(Op, 1, 1) = '{' Then DetAdd(CPU_ARM, 3) Else If Pos(',', Op) = 0 Then DetAdd(CPU_386, 3);
  If (Pos('[R', Op) > 0) Or (Pos('{R', Op) > 0) Or (Pos('=', Op) = 1) Then DetAdd(CPU_ARM, 4);
  If Pos(T, ' .GLOBAL .GLOBL .TEXT .ARM .THUMB .WORD .ASCIZ .ASCII .ALIGN .HWORD .BALIGN AREA DCD ') > 0 Then DetAdd(CPU_ARM, 3);
  If (Copy(Op, 1, 1) = '#') And ((Pos(',R', Op) > 0) Or (Mn = 'SVC') Or (Mn = 'SWI')) Then DetAdd(CPU_ARM, 2);
  If (Pos(',#', Op) > 0) And ((Pos('R', Op) = 1) Or (Pos('SP', Op) = 1)) Then DetAdd(CPU_ARM, 3);
  { MSP430 }
  If ((Pos('.W', Mn) > 1) Or (Pos('.B', Mn) > 1)) And ((Pos('R4', Op) > 0) Or (Pos('R5', Op) > 0) Or (Pos('R12', Op) > 0) Or
     (Pos('R15', Op) > 0) Or (Pos('&', Op) > 0) Or (Pos('@R', Op) > 0)) Then DetAdd(CPU_430, 7);
  If (Pos('&0X', Op) > 0) Or (Pos('&$', Op) > 0) Or (Pos('@R', Op) > 0) Or (Pos('#CPUOFF', Op) > 0) Then DetAdd(CPU_430, 4);
  If Pos(T, ' BIS BIC JEQ JNE JNZ JZ RETI DINT EINT SWPB SXT RRA RRC ') > 0 Then DetAdd(CPU_430, 3);
  If (Mn = 'MOV') And (Copy(Op, 1, 1) = '#') And (Pos(',R', Op) > 0) Then DetAdd(CPU_430, 2);
  { 6809 }
  If Pos(T, ' LDD STD LDU LBSR LBRA LEAX LEAY LEAS LEAU PSHS PULS TFR CMPX OS9 SWI2 ABX ') > 0 Then DetAdd(CPU_6809, 4);
  If Pos(T, ' MOD EMOD FCB FCC FDB RMB NAM ') > 0 Then DetAdd(CPU_6809, 3);
  If (Pos(',X', Op) > 0) And ((Mn = 'LDA') Or (Mn = 'LDB') Or (Mn = 'STA') Or (Mn = 'STB')) Then DetAdd(CPU_6809, 2);
  If (Pos('F$', Op) = 1) Or (Pos('I$', Op) = 1) Then DetAdd(CPU_6809, 6);
  { Z8000 }
  If (Pos('RH', Op) > 0) Or (Pos('RL', Op) > 0) Or (Pos('RR', Op) > 0) Then
    If Pos(T, ' LD LDB LDL ADD ADDB SUB CP CPB INC DEC OUTB INB ') > 0 Then DetAdd(CPU_Z8K, 4);
  If Pos(T, ' LDB LDL LDK OUTB INB DJNZ DBJNZ CALR LDCTL ADDB SUBB CPB ') > 0 Then DetAdd(CPU_Z8K, 3);
  If (Copy(Op, 1, 1) = 'R') And (Length(Op) > 1) And IsDigit(Op[2]) And (Pos(',', Op) > 0) And
     Not ((Mn = 'LDR') Or (Mn = 'STR') Or (Mn = 'MOV') Or (Mn = 'ADD') Or (Mn = 'SUB')) Then DetAdd(CPU_Z8K, 2);
  { p-code }
  If Pos(T, ' SLDC CSP LDCI LSA CXP UJP FJP SLDL1 SLDO1 LDL STL LOD XIT ') > 0 Then DetAdd(CPU_PCODE, 4);
  { 8089 }
  If Pos(T, ' MOVI MOVBI LPD LPDI TSL WID XFER SINTR JBT JNBT HLT ADDBI ') > 0 Then DetAdd(CPU_8089, 4);
  If (Pos('GA', Op) > 0) Or (Pos('GB', Op) > 0) Or (Pos('GC', Op) > 0) Or (Pos('[GA', Op) > 0) Then DetAdd(CPU_8089, 2);
  { 80386 }
  If (Pos('EAX', Op) > 0) Or (Pos('EBX', Op) > 0) Or (Pos('ECX', Op) > 0) Or (Pos('EDX', Op) > 0) Or (Pos('ESI', Op) > 0) Or
     (Pos('DWORD PTR', Op) > 0) Then DetAdd(CPU_386, 5);
  If Pos('OFFSET ', Op) > 0 Then
  Begin
    DetAdd(CPU_386, 3);
    DetAdd(CPU_8086, 3);
  End;
  If Pos(T, ' .386 .486 INVOKE INCLUDELIB EXTERN PROTO ') > 0 Then DetAdd(CPU_386, 6);
  If (Mn = 'PROC') Or (Mn = 'ENDP') Or (Pos(' PROC', U) > 0) Then
  Begin
    DetAdd(CPU_386, 4);
    DetAdd(CPU_8086, 4);
  End;
  { 8086 sous MS-DOS : INT 21h, segments, @DATA, registres de 8 bits }
  If (Mn = 'INT') And ((Op = '21H') Or (Op = '10H') Or (Op = '16H') Or (Op = '20H') Or (Op = '33H')) Then DetAdd(CPU_8086, 6);
  If Pos('@DATA', Op) > 0 Then DetAdd(CPU_8086, 6);
  If (Mn = 'SEGMENT') Or (Mn = 'ASSUME') Or (Mn = 'ENDS') Or (Pos(' SEGMENT', U) > 0) Then DetAdd(CPU_8086, 4);
  If (Mn = 'MOV') And ((Copy(Op, 1, 3) = 'AH,') Or (Copy(Op, 1, 3) = 'DS,') Or (Copy(Op, 1, 3) = 'ES,')) Then DetAdd(CPU_8086, 3);
End;

{ processeur sans simulateur : le programme produit s'execute dans une
  fenetre OS/2 (80386 : PE32 de ML ; 8086 : programme MS-DOS de MASM) }
Function NativeCpu(C : LongInt) : Boolean;
Begin
  NativeCpu := (C = CPU_386) Or (C = CPU_8086);
End;

{ processeur d'apres l'extension (-1 : inconnue) }
Function CpuOfExt(E : String) : LongInt;
Begin
  E := UpStr(E);
  CpuOfExt := -1;
  If E = '.Z80' Then CpuOfExt := CPU_Z80
  Else If (E = '.A80') Or (E = '.8080') Or (E = '.I80') Or (E = '.80') Then CpuOfExt := CPU_8080
  Else If (E = '.A65') Or (E = '.65S') Or (E = '.65') Or (E = '.S65') Or (E = '.6502') Then CpuOfExt := CPU_6502
  Else If (E = '.S68') Or (E = '.X68') Or (E = '.A68') Or (E = '.68K') Or (E = '.68') Then CpuOfExt := CPU_68K
  Else If (E = '.ARM') Or (E = '.S') Or (E = '.THM') Then CpuOfExt := CPU_ARM
  Else If (E = '.S43') Or (E = '.430') Or (E = '.43') Then CpuOfExt := CPU_430
  Else If (E = '.A69') Or (E = '.OS9') Or (E = '.69') Or (E = '.S09') Or (E = '.A09') Or (E = '.6809') Then CpuOfExt := CPU_6809
  Else If (E = '.Z8K') Or (E = '.Z8') Or (E = '.Z8000') Then CpuOfExt := CPU_Z8K
  Else If (E = '.PCA') Or (E = '.PCD') Or (E = '.PCO') Or (E = '.UCS') Then CpuOfExt := CPU_PCODE
  Else If (E = '.A89') Or (E = '.89') Or (E = '.8089') Then CpuOfExt := CPU_8089
  Else If (E = '.ASM') Or (E = '.INC') Or (E = '.386') Then CpuOfExt := CPU_386
  Else If (E = '.A86') Or (E = '.86') Or (E = '.8086') Or (E = '.COM') Then CpuOfExt := CPU_8086;
End;

{ processeur d'un identificateur (Z80, 6502, 68000, MSP430...) ; -1 : inconnu }
Function CpuOfId(S : String) : LongInt;
Var K : LongInt;
Begin
  S := UpStr(Trim(S));
  CpuOfId := -1;
  For K := 0 To NCPU - 1 Do
    If S = CpuIds[K] Then
    Begin
      CpuOfId := K;
      Exit;
    End;
  If (S = '68K') Or (S = 'M68K') Or (S = '68000') Or (S = 'MC68000') Then CpuOfId := CPU_68K
  Else If (S = '430') Or (S = 'MSP') Then CpuOfId := CPU_430
  Else If (S = 'OS9') Or (S = 'OS-9') Or (S = 'M6809') Or (S = '6809') Then CpuOfId := CPU_6809
  Else If (S = 'Z8K') Or (S = 'Z8002') Then CpuOfId := CPU_Z8K
  Else If (S = 'P-CODE') Or (S = 'UCSD') Then CpuOfId := CPU_PCODE
  Else If (S = '80386') Or (S = 'I386') Or (S = 'X86') Or (S = 'ML') Or (S = 'WIN32') Then CpuOfId := CPU_386
  Else If (S = '8088') Or (S = 'I86') Or (S = 'MASM') Or (S = 'DOS') Or (S = 'MS-DOS') Then CpuOfId := CPU_8086
  Else If (S = 'I8080') Or (S = '8085') Then CpuOfId := CPU_8080
  Else If (S = 'THUMB') Or (S = 'ARM7') Then CpuOfId := CPU_ARM;
End;

{ ligne "ASMDEV: xxx" dans un commentaire ; -1 : aucune }
Function CpuOfTag(S : String) : LongInt;
Var K, J : LongInt; U : String;
Begin
  CpuOfTag := -1;
  U := UpStr(S);
  K := Pos('ASMDEV:', U);
  If K = 0 Then Exit;
  J := K + 7;
  While (J <= Length(U)) And (U[J] = ' ') Do Inc(J);
  K := J;
  While (J <= Length(U)) And Not (U[J] In [' ', #9, ';', '*']) Do Inc(J);
  CpuOfTag := CpuOfId(Copy(U, K, J - K));
End;

{ ligne sans son commentaire (pour la detection : ';' et '*' en colonne 1
  quel que soit le processeur ; '@' seulement s'il suit un blanc) }
Function StripCmt(S : String) : String;
Var K : LongInt; Q : Char;
Begin
  If (S <> '') And ((S[1] = '*') Or (S[1] = '#')) Then
  Begin
    StripCmt := '';
    Exit;
  End;
  Q := #0;
  For K := 1 To Length(S) Do
  Begin
    If Q <> #0 Then
    Begin
      If S[K] = Q Then Q := #0;
    End
    Else If ((S[K] = '''') Or (S[K] = '"')) And Not ((K > 2) And (UpStr(Copy(S, K - 2, 2)) = 'AF')) Then Q := S[K]
    Else If (S[K] = ';') Or ((S[K] = '@') And (K > 1) And (S[K - 1] = ' ')) Or
            ((S[K] = '/') And (K < Length(S)) And (S[K + 1] = '/')) Then
    Begin
      StripCmt := Copy(S, 1, K - 1);
      Exit;
    End;
  End;
  StripCmt := S;
End;

{ processeur d'apres le contenu de la fenetre W et l'extension E ; How :
  1 contenu, 0 extension }
Function DetectCpu(W : LongInt; E : String; Var How : LongInt) : LongInt;
Var K, N, Best, BestS, C, Ex : LongInt; S : String;
Begin
  For C := 0 To NCPU - 1 Do DetScore[C] := 0;
  N := MinI(Wins[W].NLines, 400);
  For K := 0 To N - 1 Do
  Begin
    S := GetLine(W, K);
    If K < 20 Then
    Begin
      C := CpuOfTag(S);
      If C >= 0 Then
      Begin
        How := 3;
        DetectCpu := C;
        Exit;
      End;
    End;
    DetLine(StripCmt(S));
  End;
  Ex := CpuOfExt(E);
  Best := -1; BestS := 0;
  For C := 0 To NCPU - 1 Do
    If (DetScore[C] > BestS) Or ((DetScore[C] = BestS) And (BestS > 0) And (C = Ex)) Then
    Begin
      Best := C;
      BestS := DetScore[C];
    End;
  { score faible : l'extension l'emporte si elle est connue }
  If (Best >= 0) And (BestS >= 4) And Not ((Ex >= 0) And (DetScore[Ex] * 2 >= BestS) And (Ex <> CPU_386)) Then
  Begin
    How := 1;
    DetectCpu := Best;
    Exit;
  End;
  How := 0;
  If Ex >= 0 Then DetectCpu := Ex
  Else If Best >= 0 Then
  Begin
    How := 1;
    DetectCpu := Best;
  End
  Else DetectCpu := DefCpu;
End;


{ ==================================================================== }
{ Dessin (coordonnees depuis le coin haut gauche de la zone client)     }
{ ==================================================================== }

{ haut et bas de la zone de travail (sous la barre d'outils, au-dessus
  de la barre d'etat) }
Function WorkTop : LongInt;
Begin
  If ShowTool Then WorkTop := TBH Else WorkTop := 0;
End;

Function WorkH : LongInt;
Begin
  If ShowStatus Then WorkH := MaxI(WorkTop, CH - STATH) Else WorkH := CH;
End;

Function AreaH : LongInt;
Begin
  AreaH := WorkH - WorkTop;
End;

{ rectangle plein (X1, Y1) - (X2, Y2) exclus }
Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DrawLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ relief : clair en haut a gauche, sombre en bas a droite (Up) ou l'inverse }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := CLR_WHITE; B := CLR_DARKGRAY; End
  Else Begin A := CLR_DARKGRAY; B := CLR_WHITE; End;
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, A);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, A);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

{ texte : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte centre dans (X1, Y1) - (X2, Y2) }
Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + ((X2 - X1) - Length(S) * CHW) Div 2;
  Y := Y1 + ((Y2 - Y1) - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ petits triangles des boutons de defilement : Dir 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK);
      1 : DrawLn(Hps, Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, CLR_BLACK);
      3 : DrawLn(Hps, Cx + 1 - K, Cy - K, Cx + 1 - K, Cy + K, CLR_BLACK);
    End;
End;

{ ==================================================================== }
{ Fenetres : geometrie                                                  }
{ ==================================================================== }

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

{ fenetre d'edition active (-1 : aucune, ou la fenetre Messages est devant) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then ActEdit := W Else ActEdit := -1;
End;

{ fenetre d'edition la plus haute (meme si Messages est devant) }
Function SrcWin : LongInt;
Var K : LongInt;
Begin
  SrcWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then
    Begin
      SrcWin := ZOrd[K];
      Exit;
    End;
End;

Procedure Geo(W : LongInt; Var X, Y, Wd, Ht : LongInt);
Begin
  If Wins[W].Max Then
  Begin
    X := 0; Y := WorkTop; Wd := CW; Ht := AreaH;
  End
  Else
  Begin
    X := Wins[W].X; Y := Wins[W].Y + WorkTop; Wd := Wins[W].W; Ht := Wins[W].H;
  End;
End;

{ zone du texte (X1, Y1) - (X2, Y2) exclus (avec les numeros de ligne) }
Procedure TextArea(W : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var X, Y, Wd, Ht : LongInt;
Begin
  Geo(W, X, Y, Wd, Ht);
  X1 := X + BRD; Y1 := Y + BRD + TTLH;
  X2 := X + Wd - BRD - SBW; Y2 := Y + Ht - BRD - SBW;
End;

{ largeur des numeros de ligne }
Function GutW(W : LongInt) : LongInt;
Begin
  If ShowLines And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then GutW := GUTC * CHW Else GutW := 0;
End;

{ abscisse du premier caractere affiche }
Function TextX0(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  TextX0 := X1 + GutW(W) + 4;
End;

Function Rows(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Rows := MaxI(1, (Y2 - Y1) Div CHH);
End;

Function Cols(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Cols := MaxI(1, (X2 - X1 - GutW(W) - 4) Div CHW);
End;

Function ContentLines(W : LongInt) : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount
  Else If Wins[W].Kind = WK_RUN Then ContentLines := 0
  Else ContentLines := Wins[W].NLines;
End;


Function CpuName(C : LongInt) : String;
Begin
  If (C >= 0) And (C < NCPU) Then CpuName := CpuNames[C] Else CpuName := '?';
End;

{ processeur de la fenetre de source la plus haute (DefCpu sans source) }
Function CurCpu : LongInt;
Var K : LongInt;
Begin
  CurCpu := DefCpu;
  For K := NZ - 1 DownTo 0 Do
    If (Wins[ZOrd[K]].Kind = WK_EDIT) And (Wins[ZOrd[K]].Caption = '') Then
    Begin
      CurCpu := Wins[ZOrd[K]].Cpu;
      Exit;
    End;
End;

Function HowName(H : LongInt) : String;
Begin
  Case H Of
    1 : HowName := Acc('d''apr^gs le contenu');
    2 : HowName := Acc('m^emoris^e (ASMDEV.INI)');
    3 : HowName := 'ligne ASMDEV: du source';
    4 : HowName := 'choisi dans le menu';
    5 : HowName := '/CPU: de la ligne de commande';
  Else
    HowName := Acc('d''apr^gs l''extension');
  End;
End;


Var ShownCpu : LongInt;                { processeur coche dans le menu (voir UpdateTitle) }

Function RunTitle : String; Forward;
Procedure PaintRun(Hps, W : LongInt; Active : Boolean); Forward;
Function GutMark(W, I : LongInt) : LongInt; Forward;
Procedure MenuStates; Forward;
Procedure AssignCpu(W : LongInt); Forward;

Function MsgCounts(Var E, Wn : LongInt) : LongInt;
Var K : LongInt;
Begin
  E := 0; Wn := 0;
  For K := 0 To MsgCount - 1 Do
    If MsgKind[K] = MK_ERR Then Inc(E) Else If MsgKind[K] = MK_WARN Then Inc(Wn);
  MsgCounts := E + Wn;
End;

{ nom affiche d'une fenetre, sans la marque de modification }
Function DocTitle(W : LongInt) : String;
Var T : String; E, Wn : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then
  Begin
    T := 'Messages';
    If MsgCounts(E, Wn) > 0 Then T := T + ' - ' + IStr(E) + ' erreur(s), ' + IStr(Wn) + ' avertissement(s)';
  End
  Else If Wins[W].Kind = WK_RUN Then T := RunTitle
  Else If Wins[W].Caption <> '' Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + CpuExt[Wins[W].Cpu]
  Else T := Wins[W].FileName;
  DocTitle := T;
End;

{ titre de la fenetre : " *" quand le source est modifie }
Function WinTitle(W : LongInt) : String;
Var T : String;
Begin
  T := DocTitle(W);
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified Then T := T + ' *';
  WinTitle := T;
End;

{ ==================================================================== }
{ Selection                                                             }
{ ==================================================================== }

{ debut (L1, C1) et fin (L2, C2) exclue de la selection, dans l'ordre }
Procedure SelRange(W : LongInt; Var L1, C1, L2, C2 : LongInt);
Begin
  If (Wins[W].SAY < Wins[W].CY) Or ((Wins[W].SAY = Wins[W].CY) And (Wins[W].SAX <= Wins[W].CX)) Then
  Begin
    L1 := Wins[W].SAY; C1 := Wins[W].SAX; L2 := Wins[W].CY; C2 := Wins[W].CX;
  End
  Else
  Begin
    L1 := Wins[W].CY; C1 := Wins[W].CX; L2 := Wins[W].SAY; C2 := Wins[W].SAX;
  End;
End;

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And Wins[W].SelOn And
            ((Wins[W].SAX <> Wins[W].CX) Or (Wins[W].SAY <> Wins[W].CY));
End;

{ le caractere (L, C) est-il selectionne ? }
Function InSel(W, L, C : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt;
Begin
  InSel := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L < L1) Or (L > L2) Then Exit;
  If (L = L1) And (C < C1) Then Exit;
  If (L = L2) And (C >= C2) Then Exit;
  InSel := True;
End;

{ ==================================================================== }
{ Parentheses correspondantes (au curseur)                             }
{ ==================================================================== }

Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

{ caractere de code (hors chaine et commentaire) en (L, C) ? Col doit
  contenir les couleurs de la ligne L }
Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (C >= 1) And (C <= Length(S)) And (Col[C] = C_TEXT);
End;

{ chercher la parenthese, le crochet ou l'accolade qui correspond a celui qui est au curseur (ou
  juste avant) ; au plus 2000 lignes }
Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Or HasSel(W) Then Exit;
  Op := '([{'; Cl := ')]}';
  L := Wins[W].CY;
  S := GetLine(W, L);
  ColorLine(W, L);
  C := Wins[W].CX + 1;
  If Not ((C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then
  Begin
    C := Wins[W].CX;
    If Not ((C >= 1) And (C <= Length(S)) And (Pos(S[C], Op + Cl) > 0) And CodeCh(S, C)) Then Exit;
  End;
  Ch := S[C];
  If Pos(Ch, Op) > 0 Then
  Begin
    Dir := 1; A := Ch; B := Cl[Pos(Ch, Op)];
  End
  Else
  Begin
    Dir := -1; A := Ch; B := Op[Pos(Ch, Cl)];
  End;
  MatchL1 := L; MatchC1 := C - 1;
  D := 0;
  K := C;
  Lim := 0;
  Repeat
    While (K >= 1) And (K <= Length(S)) Do
    Begin
      If CodeCh(S, K) Then
      Begin
        If S[K] = A Then Inc(D)
        Else If S[K] = B Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            MatchW := W; MatchL2 := L; MatchC2 := K - 1;
            ColorLine(W, Wins[W].CY);
            Exit;
          End;
        End;
      End;
      K := K + Dir;
    End;
    L := L + Dir;
    Inc(Lim);
    If (L < 0) Or (L >= Wins[W].NLines) Or (Lim > 2000) Then Break;
    S := GetLine(W, L);
    ColorLine(W, L);
    N := Length(S);
    If Dir > 0 Then K := 1 Else K := N;
  Until False;
  MatchW := -1;
End;

{ ==================================================================== }
{ Dessin des fenetres                                                   }
{ ==================================================================== }

Var PaintFIdx : LongInt;               { fichier de la fenetre peinte dans MsgFiles }

{ genre du message le plus grave qui vise la ligne I (1 = erreur, 2 =
  avertissement, 0 = aucun) et sa colonne }
Function LineMark(I : LongInt; Var C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0; C := 0;
  If PaintFIdx >= 0 Then
    For K := 0 To MsgCount - 1 Do
      If (MsgFile[K] = PaintFIdx) And (MsgLine[K] = I + 1) Then
      Begin
        If MsgKind[K] = MK_ERR Then
        Begin
          If R <> 1 Then C := MsgCol[K];
          R := 1;
        End
        Else If (MsgKind[K] = MK_WARN) And (R = 0) Then
        Begin
          R := 2;
          C := MsgCol[K];
        End;
      End;
  LineMark := R;
End;

{ une ligne de texte de la fenetre d'edition W }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E, Gm, LBg : LongInt;
  Sel : Boolean;
Begin
  G := GutW(W);
  Gm := 0;
  If I < Wins[W].NLines Then Gm := GutMark(W, I);
  LBg := CLR_WHITE;
  If (Gm And 1) <> 0 Then LBg := CLR_RED;
  If (Gm And 2) <> 0 Then LBg := CLR_CYAN;
  FillR(Hps, X1 + G, Y, X2, Y + CHH, LBg);
  Mk := 0; MC := 0;
  If I < Wins[W].NLines Then Mk := LineMark(I, MC);
  { numeros de ligne (erreur : fond rouge, avertissement : jaune fonce) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End
    Else If Mk = 2 Then Begin Fg := CLR_BLACK; Bg := CLR_BROWN; End;
    If (Gm And 1) <> 0 Then Begin Fg := CLR_WHITE; Bg := CLR_DARKRED; End;
    If (Gm And 2) <> 0 Then Begin Fg := CLR_BLACK; Bg := CLR_CYAN; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW, Y, X1 + G, S, Fg, Bg);
    End;
  End
  Else If Mk > 0 Then
  Begin
    If Mk = 1 Then FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_BROWN);
  End;
  If I >= Wins[W].NLines Then Exit;
  S := GetLine(W, I);
  ColorLine(W, I);
  NC := (X2 - X1 - G - 4) Div CHW;
  Lc := Wins[W].LeftC;
  X := X1 + G + 4;
  Run := '';
  Fg0 := 0; Bg0 := 0;
  For K := Lc + 1 To MinI(Length(S) + 1, Lc + NC) Do
  Begin
    Sel := InSel(W, I, K - 1);
    If K > Length(S) Then
    Begin
      { fin de ligne selectionnee : une case }
      If Not Sel Then Break;
      C0 := 32; Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      C0 := Ord(S[K]);
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else
      Begin
        Fg := Col[K]; Bg := LBg;
        If LBg = CLR_RED Then Fg := CLR_WHITE;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
          Bg := CLR_PALEGRAY;
      End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
  { colonne du diagnostic soulignee (jusqu'a la fin du mot) }
  If (Mk > 0) And (MC >= 1) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := X1 + G + 4 + (MC - 1 - Lc) * CHW;
    X := X1 + G + 4 + (E - Lc) * CHW;
    If K < X1 + G + 4 Then K := X1 + G + 4;
    If X > X2 Then X := X2;
    If X > K Then
    Begin
      If Mk = 1 Then C0 := CLR_RED Else C0 := CLR_BROWN;
      DrawLn(Hps, K, Y + CHH - 2, X - 1, Y + CHH - 2, C0);
      DrawLn(Hps, K, Y + CHH - 1, X - 1, Y + CHH - 1, C0);
    End;
  End;
  { curseur }
  If Active And (I = Wins[W].CY) And (Wins[W].CX >= Lc) And (Wins[W].CX < Lc + NC) Then
  Begin
    X := X1 + G + 4 + (Wins[W].CX - Lc) * CHW;
    If InsMode Then FillR(Hps, X, Y, X + 2, Y + CHH, CLR_BLACK)
    Else
    Begin
      If Wins[W].CX < Length(S) Then C0 := Ord(S[Wins[W].CX + 1]) Else C0 := 32;
      TextAt(Hps, X, Y, X2, Chr(C0), CLR_WHITE, CLR_BLACK);
    End;
  End;
End;

Function MsgColor(K : LongInt) : LongInt;
Begin
  Case MsgKind[K] Of
    MK_ERR, MK_FAIL : MsgColor := CLR_RED;
    MK_WARN : MsgColor := CLR_BROWN;
    MK_OK : MsgColor := CLR_DARKGREEN;
  Else
    MsgColor := CLR_BLACK;
  End;
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, Fg, Bg : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  If Wins[W].Kind = WK_RUN Then
  Begin
    PaintRun(Hps, W, Active);
    Exit;
  End;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  If Wins[W].Kind = WK_MSG Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      Bg := CLR_WHITE;
      If I < MsgCount Then Fg := MsgColor(I) Else Fg := CLR_BLACK;
      If (I < MsgCount) And (I = MsgSel) Then
      Begin
        If Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Bg := CLR_PALEGRAY;
      End;
      FillR(Hps, X1, Y1 + K * CHH, X2, MinI(Y2, Y1 + (K + 1) * CHH), Bg);
      If I < MsgCount Then
      Begin
        S := Copy(MsgText[I], Wins[W].LeftC + 1, 255);
        TextAt(Hps, X1 + 4, Y1 + K * CHH, X2, S, Fg, Bg);
      End;
    End;
    Exit;
  End;
  PaintFIdx := FileIdx(Wins[W].FileName);
  If Active Then FindMatch(W) Else MatchW := -1;
  For K := 0 To R - 1 Do
  Begin
    If Y1 + (K + 1) * CHH > Y2 Then
    Begin
      FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
      Break;
    End;
    PaintLine(Hps, W, Wins[W].TopL + K, X1, Y1 + K * CHH, X2, Active);
  End;
End;

{ position (0..Len) et taille du curseur d'une barre de defilement }
Procedure ThumbOf(Len, Total, Vis, Pos : LongInt; Var TPos, TSize : LongInt);
Begin
  If Total <= Vis Then
  Begin
    TPos := 0; TSize := Len;
    Exit;
  End;
  TSize := MaxI(12, (Len * Vis) Div Total);
  If TSize > Len Then TSize := Len;
  TPos := ((Len - TSize) * Pos) Div MaxI(1, Total - Vis);
  If TPos > Len - TSize Then TPos := Len - TSize;
  If TPos < 0 Then TPos := 0;
End;

Procedure PaintButton(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
  Bevel(Hps, X1, Y1, X2, Y2, True);
End;

Procedure PaintScrollBars(Hps, W : LongInt);
Var X1, Y1, X2, Y2, L, TP, TS : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  { verticale }
  FillR(Hps, X2, Y1, X2 + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X2, Y1, X2, Y2 - 1, CLR_DARKGRAY);
  PaintButton(Hps, X2, Y1, X2 + SBW, Y1 + SBW); Arrow(Hps, X2, Y1, X2 + SBW, Y1 + SBW, 0);
  PaintButton(Hps, X2, Y2 - SBW, X2 + SBW, Y2); Arrow(Hps, X2, Y2 - SBW, X2 + SBW, Y2, 1);
  L := Y2 - Y1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
    PaintButton(Hps, X2, Y1 + SBW + TP, X2 + SBW, Y1 + SBW + TP + TS);
  End;
  { horizontale }
  FillR(Hps, X1, Y2, X2, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2, X2 - 1, Y2, CLR_DARKGRAY);
  PaintButton(Hps, X1, Y2, X1 + SBW, Y2 + SBW); Arrow(Hps, X1, Y2, X1 + SBW, Y2 + SBW, 2);
  PaintButton(Hps, X2 - SBW, Y2, X2, Y2 + SBW); Arrow(Hps, X2 - SBW, Y2, X2, Y2 + SBW, 3);
  L := X2 - X1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
    PaintButton(Hps, X1 + SBW + TP, Y2, X1 + SBW + TP + TS, Y2 + SBW);
  End;
  { coin de redimensionnement }
  FillR(Hps, X2, Y2, X2 + SBW, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X2 + 4, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 4, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 8, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 8, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 12, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 12, CLR_DARKGRAY);
End;

Procedure PaintFrame(Hps, W : LongInt; Active : Boolean);
Var X, Y, Wd, Ht, Tb, Tf, B, K : LongInt; T : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  { bordure en relief }
  FillR(Hps, X, Y, X + Wd, Y + BRD, CLR_PALEGRAY);
  FillR(Hps, X, Y + Ht - BRD, X + Wd, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X, Y, X + BRD, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X + Wd - BRD, Y, X + Wd, Y + Ht, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + Wd, Y + Ht, True);
  DrawLn(Hps, X + BRD - 1, Y + BRD - 1, X + Wd - BRD, Y + BRD - 1, CLR_DARKGRAY);
  { barre de titre aux couleurs du systeme }
  If Active Then Begin Tb := SYSCLR_ACTIVETITLE; Tf := SYSCLR_ACTIVETITLETEXT; End
  Else Begin Tb := SYSCLR_INACTIVETITLE; Tf := SYSCLR_INACTIVETITLETEXT; End;
  FillR(Hps, X + BRD, Y + BRD, X + Wd - BRD, Y + BRD + TTLH, Tb);
  B := TTLH - 4;
  { case de fermeture (menu systeme) a gauche }
  PaintButton(Hps, X + BRD + 2, Y + BRD + 2, X + BRD + 2 + B, Y + BRD + 2 + B);
  FillR(Hps, X + BRD + 5, Y + BRD + 1 + B Div 2, X + BRD + B - 1, Y + BRD + 3 + B Div 2, CLR_BLACK);
  { case d'agrandissement a droite }
  PaintButton(Hps, X + Wd - BRD - 2 - B, Y + BRD + 2, X + Wd - BRD - 2, Y + BRD + 2 + B);
  K := X + Wd - BRD - 2 - B;
  If Wins[W].Max Then
  Begin
    { restaurer : deux petites fenetres }
    DrawLn(Hps, K + 6, Y + BRD + 5, K + B - 4, Y + BRD + 5, CLR_BLACK);
    DrawLn(Hps, K + B - 4, Y + BRD + 5, K + B - 4, Y + BRD + B - 7, CLR_BLACK);
    FillR(Hps, K + 4, Y + BRD + 8, K + B - 6, Y + BRD + 10, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 8, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 7, Y + BRD + 8, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
  End
  Else
  Begin
    FillR(Hps, K + 4, Y + BRD + 6, K + B - 4, Y + BRD + 8, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 6, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 5, Y + BRD + 6, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
  End;
  { titre : numero et nom }
  Wins[W].ShownMod := Wins[W].Modified;
  T := IStr(Wins[W].Num) + ' - ' + WinTitle(W);
  If Wins[W].ReadOnly Then T := T + ' (lecture seule)';
  TextCenter(Hps, X + BRD + B + 6, Y + BRD, X + Wd - BRD - B - 6, Y + BRD + TTLH, T, Tf, Tb);
End;

Procedure PaintWin(Hps, W : LongInt; Active : Boolean);
Begin
  PaintFrame(Hps, W, Active);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
End;

{ ==================================================================== }
{ Barre d'outils : icones de 16 x 16 dessinees une fois dans une image  }
{ de 8 bits par point, recopiees par GpiDrawBits                        }
{ ==================================================================== }

Const
  NICON = 14;
  { boutons : commande (0 : separateur) et icone }
  NTB = 17;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, 0, CM_COMPILE, CM_RUN, CM_STEP, CM_STOP, CM_VMSG);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, -1, 9, 10, 13, 11, 12);
  { couleurs des icones : . fond du bouton, k noir, w blanc, g gris fonce,
    l gris clair, b bleu fonce, B bleu, r rouge fonce, R rouge, y jaune,
    Y jaune fonce, n vert fonce, G vert, c cyan fonce }
  IcoChars = '.kwglbBrRyYnGc';
  IcoPal : Array[0..13] Of LongInt = ($CCCCCC, $000000, $FFFFFF, $808080, $AAAAAA, $000080, $0000FF,
    $800000, $FF0000, $FFFF00, $808000, $008000, $00C000, $008080);
  IcoRows : Array[0..NICON * 16 - 1] Of String[16] = (
    { 0 Nouveau }
    '................', '...kkkkkkk......', '...kwwwwwkk.....', '...kwwwwwkwk....',
    '...kwwwwwkkkk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kkkkkkkkkk...', '................',
    { 1 Ouvrir }
    '................', '................', '..........kkk...', '.........k...k.k',
    '..............kk', '.kkkk........kkk', 'kyyyykkkkkk.....', 'kyyyyyyyyyk.....',
    'kyyykkkkkkkkkkk.', 'kyykYYYYYYYYYYk.', 'kyykYYYYYYYYYk..', 'kykYYYYYYYYYYk..',
    'kykYYYYYYYYYk...', 'kkYYYYYYYYYYk...', 'kkkkkkkkkkkkk...', '................',
    { 2 Enregistrer }
    '................', '.kkkkkkkkkkkkk..', '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..',
    '.kbbkwwwwwwkbk..', '.kbbkwwwwwwkbk..', '.kbbbkkkkkkbbk..', '.kbbbbbbbbbbbk..',
    '.kbbkkkkkkkkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..', '.kbbklllkbbkbk..',
    '.kbbklllkbbkbk..', '.kkkkkkkkkkkkk..', '................', '................',
    { 3 Couper }
    '................', '...k.....k......', '...k.....k......', '...kk...kk......',
    '....k...k.......', '....kk.kk.......', '.....kkk........', '......k.........',
    '.....RkR........', '....R...RR......', '..RRR...R.R.....', '.R..R...R..R....',
    '.R..R...R..R....', '..RR.....RR.....', '................', '................',
    { 4 Copier }
    '................', 'kkkkkkk.........', 'kwwwwwk.........', 'kwkkkwk.........',
    'kwwwwwkkkkkkk...', 'kwkkkwkwwwwwkk..', 'kwwwwwkwkkkwkwk.', 'kwkkkwkwwwwwkkkk',
    'kwwwwwkwkkkkkwwk', 'kkkkkkkwwwwwwwwk', '......kwkkkkkkwk', '......kwwwwwwwwk',
    '......kwkkkkkkwk', '......kwwwwwwwwk', '......kkkkkkkkkk', '................',
    { 5 Coller }
    '................', '.....kkkkk......', '..kkkklllkkkk...', '.kYYkkkkkkkYYk..',
    '.kYYYYYYYYYYYk..', '.kYYYkkkkkkkkkk.', '.kYYYkwwwwwwwkk.', '.kYYYkwkkkkkwkwk',
    '.kYYYkwwwwwwwkkk', '.kYYYkwkkkkkkwwk', '.kYYYkwwwwwwwwwk', '.kYYYkwkkkkkkkwk',
    '.kYYYkwwwwwwwwwk', '.kkkkkkkkkkkkkkk', '................', '................',
    { 6 Annuler }
    '................', '................', '....b...........', '...bb...........',
    '..bbbbbbbbb.....', '.bbbbbbbbbbbb...', '..bbbbbbbbbbbb..', '...bb......bbb..',
    '....b.......bb..', '............bb..', '...........bbb..', '..........bbb...',
    '.....bbbbbbbb...', '.....bbbbbbb....', '................', '................',
    { 7 Retablir }
    '................', '................', '...........b....', '...........bb...',
    '.....bbbbbbbbb..', '...bbbbbbbbbbbb.', '..bbbbbbbbbbbb..', '..bbb......bb...',
    '..bb.......b....', '..bb............', '..bbb...........', '...bbb..........',
    '...bbbbbbbb.....', '....bbbbbbb.....', '................', '................',
    { 8 Rechercher }
    '................', '....kkkk........', '..kk....kk......', '.k..wwww..k.....',
    '.k.wwwwwww.k....', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...', 'k.wwwwwwwww.k...',
    '.k.wwwwwww.k....', '.k..wwww..k.....', '..kk....kkk.....', '....kkkk.kkk....',
    '..........kkk...', '...........kkk..', '............kk..', '................',
    { 9 Assembler : un engrenage (pieces) au-dessus d'une barre }
    '................', '.....bbbbbb.....', '...bbwwwwwwbb...', '..bwwbbbbbbwwb..',
    '..bwb......bwb..', '..bwwbbbbbbwwb..', '...bbwwwwwwbb...', '.....bbbbbb.....',
    '................', '................', '................', '.kkkkkkkkkkkkkk.',
    '.kGGGGGGGGkwwwk.', '.kGGGGGGGGkwwwk.', '.kkkkkkkkkkkkkk.', '................',
    { 10 Executer }
    '................', '....k...........', '....kk..........', '....kGk.........',
    '....kGGk........', '....kGGGk.......', '....kGGGGk......', '....kGGGGGk.....',
    '....kGGGGGGk....', '....kGGGGGk.....', '....kGGGGk......', '....kGGGk.......',
    '....kGGk........', '....kGk.........', '....kk..........', '....k...........',
    { 11 Arreter }
    '................', '................', '................', '...kkkkkkkkkk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...', '...kRRRRRRRRk...',
    '...kkkkkkkkkk...', '................', '................', '................',
    { 12 Messages }
    '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwYwkkkkkkwwwk.', '.kwwwwwwwwwwwwk.',
    '.kwRwkkkkkkkkwk.', '.kwwwwwwwwwwwwk.', '.kwkwkkkkkwwwwk.', '.kwwwwwwwwwwwwk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 13 Pas a pas : une fleche qui descend dans des lignes }
    '................', '.kkkkkk.........', '................', '.kkkkkkkkk......',
    '..........b.....', '.kkkkkk...b.....', '..........b.....', '.kkkkkk...b.....',
    '.........bbb....', '........bbbbb...', '.........bbb....', '..........b.....',
    '.kkkkkkkkkkkkk..', '................', '.kkkkkkkkk......', '................');
  TbBtnW = 24; TbBtnH = 22; TbSepW = 8;

Var
  IcoBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IcoBits : Array[0..NICON * 16 * 16 - 1] Of Byte;
  IcoReady : Boolean;
  TbHot : LongInt;                     { bouton survole (aide dans la barre d'etat) }
  TbSaved : String;                    { message d'etat remplace par cette aide }

Procedure IcoInit;
Var I, R, K, C, A : LongInt; S : String[16];
Begin
  FillChar(IcoBmi, SizeOf(IcoBmi), 0);
  WrL(LongInt(@IcoBmi), 16);
  WrL(LongInt(@IcoBmi) + 4, NICON * 16);
  WrL(LongInt(@IcoBmi) + 8, 16);
  WrW(LongInt(@IcoBmi) + 12, 1);
  WrW(LongInt(@IcoBmi) + 14, 8);
  For I := 0 To 13 Do
  Begin
    A := LongInt(@IcoBmi) + 16 + I * 4;
    WrB(A, IcoPal[I] And 255);
    WrB(A + 1, (IcoPal[I] Shr 8) And 255);
    WrB(A + 2, (IcoPal[I] Shr 16) And 255);
  End;
  For I := 0 To NICON - 1 Do
    For R := 0 To 15 Do
    Begin
      S := IcoRows[I * 16 + R];
      For K := 1 To 16 Do
      Begin
        If K <= Length(S) Then C := Pos(S[K], IcoChars) - 1 Else C := 0;
        If C < 0 Then C := 0;
        { rangees de bas en haut }
        IcoBits[(15 - R) * NICON * 16 + I * 16 + K - 1] := C;
      End;
    End;
  IcoReady := True;
End;

Procedure DrawIcon(Hps, I, X, Y : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Not IcoReady Then IcoInit;
  P[0] := X; P[1] := CH - Y - 16; P[2] := X + 16; P[3] := CH - Y;
  P[4] := I * 16; P[5] := 0; P[6] := I * 16 + 16; P[7] := 16;
  Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@IcoBmi), 4, LongInt(@P), $CC, 0);
End;

Var CompBusy : Boolean;                { compilation en cours (voir CompileStart) }

{ position du bouton K de la barre d'outils (X), -1 pour un separateur }
Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do
    If TbCmd[I] = 0 Then X := X + TbSepW Else X := X + TbBtnW + 2;
  TbX := X;
End;

Function TbHit(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbHit := -1;
  If Not ShowTool Or (Y < 3) Or (Y >= 3 + TbBtnH) Then Exit;
  For K := 0 To NTB - 1 Do
    If TbCmd[K] <> 0 Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + TbBtnW) Then
      Begin
        TbHit := K;
        Exit;
      End;
    End;
End;

Function TbHint(K : LongInt) : String;
Begin
  Case TbCmd[K] Of
    CM_NEW : TbHint := 'Nouveau source (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (F2)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_COMPILE : TbHint := 'Assembler (F9)';
    CM_RUN : TbHint := Acc('Ex^ecuter dans le simulateur (Ctrl+F9)');
    CM_STEP : TbHint := Acc('Pas ^a pas (F7)');
    CM_STOP : TbHint := Acc('Arr^xter l''assembleur ou le programme (^Echap)');
    CM_VMSG : TbHint := Acc('Fen^xtre Messages');
  Else
    TbHint := '';
  End;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X, I : LongInt;
Begin
  If Not ShowTool Then Exit;
  FillR(Hps, 0, 0, CW, TBH, CLR_PALEGRAY);
  DrawLn(Hps, 0, TBH - 1, CW - 1, TBH - 1, CLR_DARKGRAY);
  DrawLn(Hps, 0, 0, CW - 1, 0, CLR_WHITE);
  For K := 0 To NTB - 1 Do
  Begin
    X := TbX(K);
    If TbCmd[K] = 0 Then
    Begin
      DrawLn(Hps, X + 3, 4, X + 3, TBH - 5, CLR_DARKGRAY);
      DrawLn(Hps, X + 4, 4, X + 4, TBH - 5, CLR_WHITE);
      Continue;
    End;
    Bevel(Hps, X, 3, X + TbBtnW, 3 + TbBtnH, True);
    I := TbIco[K];
    If (TbCmd[K] = CM_STOP) And Not CompBusy And Not SimBusy Then
      FillR(Hps, X + 9, 10, X + 15, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else DrawIcon(Hps, I, X + 4, 6);
  End;
  { cible a droite de la barre }
  If CW > TbX(NTB) + 26 * CHW Then
    TextAt(Hps, CW - 4 - 24 * CHW, 6, CW - 4, CpuName(CurCpu), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ nom de l'encodage d'un source (sources UTF-8) }
Function EncName(E : LongInt) : String;
Begin
  Case E Of
    EN_UTF8 : EncName := 'UTF-8';
    EN_BOM : EncName := 'UTF-8 BOM';
  Else EncName := 'Page 850';
  End;
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, W, X, R : LongInt; S : String;
Begin
  If Not ShowStatus Then Exit;
  Y := WorkH;
  FillR(Hps, 0, Y, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y, CW - 1, Y, CLR_WHITE);
  W := ActEdit;
  R := CW - 4;
  { champs de droite : cible, insertion, modifie, ligne:colonne }
  S := CpuIds[CurCpu];
  X := R - 6 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If InsMode Then S := 'Ins' Else S := 'Refr';
  X := R - 4 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If (W >= 0) And Wins[W].Modified Then S := Acc('Modifi^e') Else S := '';
  X := R - 7 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKRED, CLR_PALEGRAY);
  R := X - 4;
  { encodage du source : UTF-8, UTF-8 BOM ou Page 850 }
  If W >= 0 Then S := EncName(Wins[W].Enc) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := IStr(Wins[W].CY + 1) + ':' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  { message ou rappel des touches }
  If StatusMsg <> '' Then S := StatusMsg
  Else If CompBusy Then S := Acc('Assemblage en cours (^Echap : arr^xter)...')
  Else S := Acc('F9 Assembler  Ctrl+F9 Ex^ecuter  F7 Pas ^a pas  F1 Aide');
  If (StatusMsg = '') And Not CompBusy And ((X - 14) Div CHW < Length(S)) Then
    S := Acc('F9 Assembler  Ctrl+F9 Ex^ecuter  F1 Aide');
  Bevel(Hps, 4, Y + 3, X - 4, CH - 2, False);
  TextAt(Hps, 8, Y + 4, X - 6, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure UpdateTitle; Forward;

Procedure PaintAll(H : LongInt);
Var Hps, K, W, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; Only : Boolean;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  { seulement la zone de texte de la fenetre active a mettre a jour ? }
  W := TopWin;
  Only := False;
  If W >= 0 Then
  Begin
    TextArea(W, X1, Y1, X2, Y2);
    Only := (Rc[2] > Rc[0]) And (Rc[0] >= X1) And (Rc[2] <= X2) And (CH - Rc[3] >= Y1) And (CH - Rc[1] <= Y2);
  End;
  If Only Then PaintText(Hps, W, True)
  Else If (Rc[2] > Rc[0]) And (CH - Rc[3] >= WorkH) Then PaintStatus(Hps)
  Else If (Rc[2] > Rc[0]) And ShowTool And (CH - Rc[1] <= TBH) Then PaintToolbar(Hps)
  Else
  Begin
    PaintToolbar(Hps);
    FillR(Hps, 0, WorkTop, CW, WorkH, CLR_DARKGRAY);
    For K := 0 To NZ - 1 Do PaintWin(Hps, ZOrd[K], K = NZ - 1);
    If NZ = 0 Then
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
  UpdateTitle;
End;

{ ==================================================================== }
{ Invalidation                                                          }
{ ==================================================================== }

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If TestMode Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If TestMode Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawStatus;
Begin
  If ShowStatus Then InvRect(0, WorkH, CW, CH);
End;

Procedure RedrawToolbar;
Begin
  If ShowTool Then InvRect(0, 0, CW, TBH);
End;

{ texte de la fenetre active seulement (frappe) ; barre d'etat a part }
Procedure RedrawText(W : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If (W <> TopWin) Or (Wins[W].ShownMod <> Wins[W].Modified) Then
  Begin
    Redraw;
    Exit;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  InvRect(X1, Y1, X2, Y2);
  RedrawStatus;
End;

{ titre de la fenetre principale : "Assembler Developer - FICHIER.Z80 [Z80]" }
Procedure UpdateTitle;
Var W : LongInt; T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  W := SrcWin;
  T := PRODUCT;
  If W >= 0 Then
  Begin
    If Wins[W].Caption <> '' Then T := T + ' - ' + Wins[W].Caption
    Else If Wins[W].FileName <> '' Then T := T + ' - ' + NameOf(Wins[W].FileName)
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + CpuExt[Wins[W].Cpu];
    If Wins[W].Caption = '' Then T := T + ' [' + CpuIds[Wins[W].Cpu] + ']';
  End;
  If (CurCpu <> ShownCpu) And (MenuHw <> 0) Then MenuStates;
  If T <> ShownTitle Then
  Begin
    ShownTitle := T;
    Dummy := WinSetWindowText(Frame, Z(T));
  End;
End;

{ ==================================================================== }
{ Fenetres : creation, activation, disposition                          }
{ ==================================================================== }

Procedure ZRemove(W : LongInt);
Var K, J : LongInt;
Begin
  J := 0;
  For K := 0 To NZ - 1 Do
    If ZOrd[K] <> W Then
    Begin
      ZOrd[J] := ZOrd[K];
      Inc(J);
    End;
  NZ := J;
End;

Procedure Activate(W : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  ZRemove(W);
  ZOrd[NZ] := W;
  Inc(NZ);
  Redraw;
End;

Function FreeWin : LongInt;
Var K : LongInt;
Begin
  FreeWin := -1;
  For K := 0 To MAXWIN - 1 Do
    If Not Wins[K].Used Then
    Begin
      FreeWin := K;
      Exit;
    End;
End;

{ position par defaut d'une nouvelle fenetre (en cascade) }
Procedure PlaceNew(W : LongInt);
Var N, K, J : LongInt;
Begin
  { la place de la cascade qui suit celle de la fenetre de source la plus
    haute (un document vide remplace ne decale pas la cascade) }
  N := NZ Mod 6;
  For K := NZ - 1 DownTo 0 Do
  Begin
    J := ZOrd[K];
    If (J <> W) And Wins[J].Used And (Wins[J].Kind = WK_EDIT) Then
    Begin
      If (Wins[J].X >= 6) And ((Wins[J].X - 6) Mod 22 = 0) And ((Wins[J].X - 6) Div 22 < 6) Then
        N := ((Wins[J].X - 6) Div 22 + 1) Mod 6;
      Break;
    End;
  End;
  Wins[W].X := 6 + N * 22;
  Wins[W].Y := 4 + N * 22;
  Wins[W].W := MaxI(220, CW - 40 - N * 22);
  Wins[W].H := MaxI(140, AreaH - 30 - N * 22);
  { la fenetre Messages ouverte en bas : les sources au-dessus }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[MsgWin].Max Then
    If Wins[MsgWin].Y > 160 Then Wins[W].H := MaxI(140, Wins[MsgWin].Y - Wins[W].Y - 2);
  If Wins[W].X + Wins[W].W > CW Then Wins[W].W := MaxI(120, CW - Wins[W].X);
  If Wins[W].Y + Wins[W].H > AreaH Then Wins[W].H := MaxI(100, AreaH - Wins[W].Y);
  Wins[W].Max := False;
End;

Procedure UpdateWinMenu; Forward;

Function NewWin(Kind : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := FreeWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Trop de fen^xtres ouvertes : fermez-en une.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].FileName := '';
  Wins[W].Caption := '';
  Wins[W].UTypeLine := -1;
  Inc(WinSeq);
  Wins[W].Num := WinSeq;
  PlaceNew(W);
  NewWin := W;
End;

{ fenetre d'edition vide (sans ligne) de capacite C }
Function NewFilledDoc(C : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewFilledDoc := -1;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  If Not DocInit(W, C) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  NewFilledDoc := W;
End;

{ document vide sans nom }
Function NewDoc : LongInt;
Var W : LongInt;
Begin
  NewDoc := -1;
  W := NewFilledDoc(512);
  If W < 0 Then Exit;
  UndoOff := True;
  If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Modified := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Wins[W].Cpu := DefCpu;
  Wins[W].CpuHow := 4;
  Activate(W);
  UpdateWinMenu;
  NewDoc := W;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  N := FullPath(N);
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

{ tabulations -> espaces (taquets toutes les 4 colonnes) }
Function ExpandTabs(S : String) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod TABSZ = 0) Or (Length(R) >= MAXLEN);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ ==================================================================== }
{ Page 850 et UTF-8 : sources UTF-8 dans l'editeur                     }
{ ==================================================================== }
{ point de code Unicode des octets 128..255 de la page 850 }
Const
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9,
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

{ octet de la page 850 d'un point de code ('?' s'il n'y est pas ;
  guillemets et tirets typographiques rapproches) }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniTo850 := U;
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := K + 128;
      Exit;
    End;
  Case U Of
    $2018, $2019 : UniTo850 := 39;
    $201C, $201D : UniTo850 := 34;
    $2013, $2014 : UniTo850 := 45;
    $2026 : UniTo850 := 46;
    { euro : E (l'octet D5h de la page 858 est un cadre dans la police de
      PM, comme dans C++ Developer) }
    $20AC : UniTo850 := 69;
  Else UniTo850 := 63;
  End;
End;

{ ligne UTF-8 -> page 850 (un octet qui n'est pas de l'UTF-8 valide est
  garde tel quel) }
Function Utf8To850(Const S : String) : String;
Var K, N, C, U : LongInt; R : String;
Begin
  R := '';
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    C := Ord(S[K]);
    If (C >= $C2) And (C <= $DF) And (K < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      U := ((C And $1F) Shl 6) Or (Ord(S[K + 1]) And $3F);
      R := R + Chr(UniTo850(U));
      K := K + 2;
    End
    Else If (C >= $E0) And (C <= $EF) And (K + 1 < N) And ((Ord(S[K + 1]) And $C0) = $80) And
            ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((Ord(S[K + 1]) And $3F) Shl 6) Or (Ord(S[K + 2]) And $3F);
      If U <> $FEFF Then R := R + Chr(UniTo850(U));
      K := K + 3;
    End
    Else If (C >= $F0) And (C <= $F4) And (K + 2 < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      R := R + '?';
      K := K + 4;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  Utf8To850 := R;
End;

{ --- sources UTF-8 dans l'editeur (methode de C++ Developer,
  APPS/CPPDEV.PAS, demande 381) ---

  L'editeur garde le texte d'un document en page 850 (la police de PM) :
  une ligne de MAXLEN caracteres au plus par case. A l'ouverture
  (LoadFile), le fichier entier est lu tel quel dans un bloc (RawMem).
  Il est de l'UTF-8 s'il commence par la marque EF BB BF (BOM), ou si
  toutes ses suites d'octets de 80h et plus sont de l'UTF-8 valide (sans
  forme trop longue ni substitut, U8Valid) et qu'il y en a au moins une ;
  sinon il est lu en page 850, octets tels quels, comme avant. Chaque
  ligne est decodee (RawUnits : UTF-8 -> page 850 par UniTo850,
  tabulations developpees) et sa case retient son origine : decalage et
  longueur dans RawMem, fin de ligne (LF, CR LF, CR ou aucune) et nombre
  de caracteres "a perte" : ceux qui ne se reecrivent pas a l'identique
  depuis la page 850 (cadres Unicode, symboles, emoji, lettres d'autres
  alphabets, montres par ? ou par un signe proche ; un ^Z, une marque
  FEFF au milieu du fichier ou un octet invalide d'un fichier force en
  UTF-8).

  A l'enregistrement (SaveFile), sans perte :
  - une ligne dont le texte est encore celui de son origine (meme apres
    une modification annulee) est recopiee octet par octet : accents,
    caracteres hors de la page 850, tabulations, espaces de fin, fin de
    ligne ;
  - une ligne modifiee garde les octets d'origine de son debut et de sa
    fin communs avec le nouveau texte (unites de RawUnits) : seul le
    milieu est converti de la page 850 en UTF-8 (ou laisse en 850) ; un
    caractere hors de la page 850 qu'on n'a pas touche survit ;
  - une ligne sans origine (inseree, collee, retablie par Annuler apres
    un effacement, deplacee) dont le texte est celui d'une ligne
    d'origine a perte reprend les octets de celle-ci (table LosMem, avec
    une cle de hachage du texte) ;
  - avant d'ecrire, SaveFile compte les caracteres a perte des lignes
    d'origine qui ne seraient pas reecrits (ligne effacee, modifiee a
    l'endroit du caractere, ou encodage change) : s'il y en a, une boite
    le dit et demande de confirmer.
  Le fichier est produit en memoire en deux passes (EmitLine : la taille
  et les pertes, puis les octets), ecrit par blocs de 32 Ko, puis devient
  le nouveau fichier d'origine (origines des lignes mises a jour).
  L'encodage (UTF-8, UTF-8 BOM, Page 850) est montre dans la ligne
  d'etat ; Fichier, Encodage choisit celui de l'enregistrement ou rouvre
  le fichier en forcant l'UTF-8 ou la page 850. Un nouveau document est
  en page 850 avec des fins de ligne CR LF, comme avant. Compiler
  enregistre les fichiers modifies dans leur encodage : l'assembleur lit les
  memes octets qu'avant (un source UTF-8 reste en UTF-8). }

{ octets UTF-8 d'un caractere de la page 850 }
Function Cp850ToU8(C : Char) : String;
Var U : LongInt;
Begin
  If Ord(C) < 128 Then
  Begin
    Cp850ToU8 := C;
    Exit;
  End;
  U := Cp850Uni[Ord(C) - 128];
  If U < $800 Then Cp850ToU8 := Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63))
  Else Cp850ToU8 := Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
End;

{ suite UTF-8 a l'adresse A (Rem octets disponibles) : sa longueur (2 a
  4) et son point de code U ; 0 : pas une suite valide (octet isole,
  forme trop longue, substitut, au-dela de 10FFFFh) }
Function U8Seq(A, Rem : LongInt; Var U : LongInt) : LongInt;
Var C, N, Lo, Hi, K, B : LongInt;
Begin
  U8Seq := 0;
  U := 0;
  C := RdB(A);
  Lo := $80; Hi := $BF;
  If (C >= $C2) And (C <= $DF) Then
  Begin
    N := 2;
    U := C And $1F;
  End
  Else If (C >= $E0) And (C <= $EF) Then
  Begin
    N := 3;
    U := C And $0F;
    If C = $E0 Then Lo := $A0;
    If C = $ED Then Hi := $9F;
  End
  Else If (C >= $F0) And (C <= $F4) Then
  Begin
    N := 4;
    U := C And $07;
    If C = $F0 Then Lo := $90;
    If C = $F4 Then Hi := $8F;
  End
  Else Exit;
  If Rem < N Then Exit;
  For K := 1 To N - 1 Do
  Begin
    B := RdB(A + K);
    If K > 1 Then
    Begin
      Lo := $80;
      Hi := $BF;
    End;
    If (B < Lo) Or (B > Hi) Then Exit;
    U := (U Shl 6) Or (B And $3F);
  End;
  U8Seq := N;
End;

{ le bloc (A, L) est-il de l'UTF-8 valide ? Hi : il contient au moins
  une suite de plusieurs octets }
Function U8Valid(A, L : LongInt; Var Hi : Boolean) : Boolean;
Var K, N, U : LongInt;
Begin
  U8Valid := False;
  Hi := False;
  K := 0;
  While K < L Do
  Begin
    If RdB(A + K) < $80 Then Inc(K)
    Else
    Begin
      N := U8Seq(A + K, L - K, U);
      If N = 0 Then Exit;
      Hi := True;
      K := K + N;
    End;
  End;
  U8Valid := True;
End;

{ ligne lue hors de l'editeur (premier commentaire d'un exemple, sortie
  du preprocesseur) : en page 850 si c'est de l'UTF-8 valide avec au
  moins une suite de plusieurs octets, sinon telle quelle }
Function U8Line(S : String) : String;
Var Hi : Boolean;
Begin
  U8Line := S;
  If Length(S) = 0 Then Exit;
  If U8Valid(LongInt(@S[1]), Length(S), Hi) Then
    If Hi Then U8Line := Utf8To850(S);
End;

{ unite (caractere) de la ligne d'origine a l'adresse A (Rem octets) :
  rend sa longueur en octets ; Ch : caractere de la page 850 montre (-1 :
  rien, -2 : tabulation) ; Lo : 1 si l'unite ne se reecrit pas a
  l'identique a partir de Ch (hors de la page 850, ^Z, FEFF, octet
  invalide d'un fichier force en UTF-8) }
Function RawUnit(A, Rem : LongInt; Utf : Boolean; Var Ch, Lo : LongInt) : LongInt;
Var C, N, U : LongInt;
Begin
  RawUnit := 1;
  Lo := 0;
  C := RdB(A);
  Ch := C;
  If C = 9 Then Ch := -2
  Else If C = 26 Then
  Begin
    Ch := -1;
    Lo := 1;
  End
  Else If Utf And (C >= $80) Then
  Begin
    N := U8Seq(A, Rem, U);
    If N = 0 Then Lo := 1
    Else
    Begin
      RawUnit := N;
      If U = $FEFF Then
      Begin
        Ch := -1;
        Lo := 1;
      End
      Else
      Begin
        Ch := UniTo850(U);
        If (Ch < 128) Or (Cp850Uni[Ch - 128] <> U) Then Lo := 1;
      End;
    End;
  End;
End;

{ unites de la derniere ligne analysee par RawUnits : decalage et
  longueur dans la ligne d'origine, colonne et largeur dans le texte
  montre, caracteres a perte }
Var
  UnOfs, UnLen, UnCol, UnW, UnLoss : Array[0..MAXUN] Of LongInt;

{ analyser la ligne d'origine (A, L) : S, le texte montre (page 850,
  tabulations developpees, MAXLEN caracteres au plus) ; rend le nombre
  d'unites ; la derniere peut etre la "queue" (de largeur nulle) : ce qui
  depasse la colonne MAXLEN ou MAXUN unites, garde tel quel par
  EmitLine ; Loss : caracteres a perte de la ligne }
Function RawUnits(A, L : LongInt; Utf : Boolean; Var S : String; Var Loss : LongInt) : LongInt;
Var K, N, Ch, Lo, Len, Wd, J : LongInt;
Begin
  S := '';
  Loss := 0;
  N := 0;
  K := 0;
  While K < L Do
  Begin
    If (Length(S) >= MAXLEN) Or (N >= MAXUN - 1) Then
    Begin
      UnOfs[N] := K; UnLen[N] := L - K; UnCol[N] := Length(S); UnW[N] := 0; UnLoss[N] := 0;
      While K < L Do
      Begin
        K := K + RawUnit(A + K, L - K, Utf, Ch, Lo);
        UnLoss[N] := UnLoss[N] + Lo;
      End;
      Loss := Loss + UnLoss[N];
      Inc(N);
      Break;
    End;
    Len := RawUnit(A + K, L - K, Utf, Ch, Lo);
    UnOfs[N] := K; UnLen[N] := Len; UnCol[N] := Length(S); UnLoss[N] := Lo;
    If Ch = -2 Then
    Begin
      Wd := TABSZ - Length(S) Mod TABSZ;
      If Length(S) + Wd > MAXLEN Then Wd := MAXLEN - Length(S);
      For J := 1 To Wd Do S := S + ' ';
    End
    Else If Ch = -1 Then Wd := 0
    Else
    Begin
      S := S + Chr(Ch);
      Wd := 1;
    End;
    UnW[N] := Wd;
    Loss := Loss + Lo;
    Inc(N);
    K := K + Len;
  End;
  RawUnits := N;
End;

{ cle de hachage d'un texte (positive) }
Function LineHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := Length(S);
  For K := 1 To Length(S) Do H := (((H And $03FFFFFF) Shl 5) Or (H Shr 26)) Xor Ord(S[K]);
  LineHash := H;
End;

{ --- origine de la ligne I (voir BlockSize) --- }
Function OrgAddr(W, I : LongInt) : LongInt;
Begin
  OrgAddr := Wins[W].Mem + Wins[W].OrgOfs + SlotOf(W, I) * ORGSZ;
End;

Procedure SetOrg(W, I, Ofs, Len, Eol, Loss : LongInt);
Var A : LongInt;
Begin
  A := OrgAddr(W, I);
  WrL(A, Ofs);
  WrL(A + 4, Len Or (Eol Shl 28));
  WrL(A + 8, Loss);
End;

{ fin de ligne des lignes sans origine }
Function DocEol(W : LongInt) : LongInt;
Begin
  If Wins[W].Eol = OE_NONE Then DocEol := OE_CRLF Else DocEol := Wins[W].Eol;
End;

{ --- table des lignes d'origine a perte, par decalage croissant (une
  entree de LOSSZ octets : decalage, longueur et fin, pertes, cle du
  texte montre, pertes gardees par l'enregistrement en cours) --- }
Const
  LOSSZ = 20;

Procedure LosBuild(W : LongInt);
Var K, N, A, Ofs, LE, Lo, P, Lo2 : LongInt; S : String;
Begin
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  If Wins[W].RawMem = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    If (RdL(A) >= 0) And (RdL(A + 8) > 0) Then Inc(N);
  End;
  If N = 0 Then Exit;
  P := AllocBlock(N * LOSSZ);
  If P = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    Ofs := RdL(A);
    Lo := RdL(A + 8);
    If (Ofs >= 0) And (Lo > 0) Then
    Begin
      LE := RdL(A + 4);
      If RawUnits(Wins[W].RawMem + Ofs, LE And $0FFFFFFF, Wins[W].OrgUtf, S, Lo2) > 0 Then ;
      WrL(P + N * LOSSZ, Ofs);
      WrL(P + N * LOSSZ + 4, LE);
      WrL(P + N * LOSSZ + 8, Lo);
      WrL(P + N * LOSSZ + 12, LineHash(S));
      WrL(P + N * LOSSZ + 16, 0);
      Wins[W].LosTot := Wins[W].LosTot + Lo;
      Inc(N);
    End;
  End;
  Wins[W].LosMem := P;
  Wins[W].LosN := N;
End;

{ l'enregistrement garde Kept caracteres a perte de l'origine Ofs }
Procedure LosKeep(W, Ofs, Kept : LongInt);
Var L, H, M, V, A : LongInt;
Begin
  If (Kept <= 0) Or (Wins[W].LosN = 0) Then Exit;
  L := 0; H := Wins[W].LosN - 1;
  While L <= H Do
  Begin
    M := (L + H) Div 2;
    A := Wins[W].LosMem + M * LOSSZ;
    V := RdL(A);
    If V = Ofs Then
    Begin
      If RdL(A + 16) < Kept Then WrL(A + 16, Kept);
      Exit;
    End;
    If V < Ofs Then L := M + 1 Else H := M - 1;
  End;
End;

{ --- sortie de SaveFile : EmA = 0 : compter seulement (EmPos) --- }
Var
  EmA, EmCap, EmPos : LongInt;

Procedure EmB(B : LongInt);
Begin
  If (EmA <> 0) And (EmPos < EmCap) Then WrB(EmA + EmPos, B);
  Inc(EmPos);
End;

Procedure EmRaw(A, L : LongInt);
Begin
  If L <= 0 Then Exit;
  If (EmA <> 0) And (EmPos + L <= EmCap) Then MemMove(A, EmA + EmPos, L);
  EmPos := EmPos + L;
End;

{ texte en page 850, ecrit en UTF-8 (Utf) ou tel quel }
Procedure EmText(Const S : String; Utf : Boolean);
Var K, J : LongInt; T : String;
Begin
  For K := 1 To Length(S) Do
    If Not Utf Or (Ord(S[K]) < 128) Then EmB(Ord(S[K]))
    Else
    Begin
      T := Cp850ToU8(S[K]);
      For J := 1 To Length(T) Do EmB(Ord(T[J]));
    End;
End;

Procedure EmEol(E : LongInt);
Begin
  If (E = OE_CRLF) Or (E = OE_CR) Then EmB(13);
  If (E = OE_CRLF) Or (E = OE_LF) Then EmB(10);
End;

{ ecrire la ligne K de W (Last : la derniere ecrite) ; Same : les octets
  d'origine sont dans l'encodage de l'enregistrement ; Rec (deuxieme
  passe) : la ligne ecrite devient l'origine de sa case }
Procedure EmitLine(W, K : LongInt; Last, Utf, Same, Rec : Boolean);
Var T, D : String; A, R, Ofs, LE, Ln, OwnEol, NLoss, Lo, N, I, J, P, Q, E, Start, H : LongInt;
    Done : Boolean;
Begin
  T := GetLine(W, K);
  Start := EmPos;
  OwnEol := OE_NONE; NLoss := 0; Done := False;
  A := OrgAddr(W, K);
  Ofs := RdL(A);
  If Same And (Ofs >= 0) Then
  Begin
    LE := RdL(A + 4);
    Ln := LE And $0FFFFFFF;
    OwnEol := (LE Shr 28) And 3;
    R := Wins[W].RawMem + Ofs;
    N := RawUnits(R, Ln, Utf, D, Lo);
    If D = T Then
    Begin
      { ligne inchangee : ses octets d'origine }
      EmRaw(R, Ln);
      NLoss := Lo;
    End
    Else
    Begin
      { ligne modifiee : le debut et la fin communs avec le texte gardent
        leurs octets d'origine, le milieu est converti }
      P := 0; I := 0;
      While (I < N) And (UnW[I] <= Length(T) - P) And
            (Copy(T, P + 1, UnW[I]) = Copy(D, UnCol[I] + 1, UnW[I])) Do
      Begin
        P := P + UnW[I];
        Inc(I);
      End;
      Q := Length(T); J := N - 1;
      While (J >= I) And (UnW[J] <= Q - P) And
            (Copy(T, Q - UnW[J] + 1, UnW[J]) = Copy(D, UnCol[J] + 1, UnW[J])) Do
      Begin
        Q := Q - UnW[J];
        Dec(J);
      End;
      D := Copy(T, P + 1, Q - P);
      If J = N - 1 Then
      Begin
        { rien de garde a la fin : espaces de fin retires, comme avant }
        D := TrimR(D);
        If D = '' Then
          While (I > 0) And (UnW[I - 1] > 0) And (UnLen[I - 1] = 1) And
                ((RdB(R + UnOfs[I - 1]) = 32) Or (RdB(R + UnOfs[I - 1]) = 9)) Do Dec(I);
      End;
      For E := 0 To I - 1 Do NLoss := NLoss + UnLoss[E];
      For E := J + 1 To N - 1 Do NLoss := NLoss + UnLoss[E];
      If I < N Then EmRaw(R, UnOfs[I]) Else EmRaw(R, Ln);
      EmText(D, Utf);
      If J + 1 < N Then EmRaw(R + UnOfs[J + 1], Ln - UnOfs[J + 1]);
    End;
    LosKeep(W, Ofs, NLoss);
    Done := True;
  End
  Else If Same And (Ofs < 0) And (Wins[W].LosN > 0) Then
  Begin
    { ligne sans origine : le texte d'une ligne d'origine a perte ? }
    H := LineHash(T);
    E := 0;
    While Not Done And (E < Wins[W].LosN) Do
    Begin
      A := Wins[W].LosMem + E * LOSSZ;
      If RdL(A + 12) = H Then
      Begin
        LE := RdL(A + 4);
        Ln := LE And $0FFFFFFF;
        R := Wins[W].RawMem + RdL(A);
        N := RawUnits(R, Ln, Utf, D, Lo);
        If D = T Then
        Begin
          EmRaw(R, Ln);
          OwnEol := (LE Shr 28) And 3;
          NLoss := Lo;
          If RdL(A + 16) < Lo Then WrL(A + 16, Lo);
          Done := True;
        End;
      End;
      Inc(E);
    End;
  End;
  If Not Done Then EmText(TrimR(T), Utf);
  Ln := EmPos - Start;
  { fin de ligne : celle de l'origine, sinon celle du document ; apres la
    derniere ligne, seulement si le fichier en avait une }
  E := OE_NONE;
  If Not Last Then
  Begin
    If OwnEol <> OE_NONE Then E := OwnEol Else E := DocEol(W);
  End
  Else If OwnEol <> OE_NONE Then E := OwnEol
  Else If Not Wins[W].NoFinalEol Then E := DocEol(W);
  EmEol(E);
  If Rec Then SetOrg(W, K, Start, Ln, E, NLoss);
End;

{ --- lecture et ecriture par blocs de 32 Ko : le runtime d'OS2PC
  n'a pas de tampon pour les fichiers texte (SetTextBuf est sans effet) et
  un programme PM n'est pas preempte : des milliers de petites entrees/
  sorties figeraient le bureau (voir le gel de Pascal/4, commit 45b289f) --- }
Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd : Boolean;

Function ROpen(N : String) : Boolean;
Begin
  Assign(RdF, N);
  {$I-} Reset(RdF, 1); {$I+}
  ROpen := IOResult = 0;
  RdPos := 0; RdLen := 0; RdEnd := False;
End;

Procedure RFill;
Var Got : LongInt;
Begin
  RdPos := 0; RdLen := 0;
  If RdEnd Then Exit;
  Got := 0;
  {$I-} BlockRead(RdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
  If (IOResult <> 0) Or (Got <= 0) Then
  Begin
    RdEnd := True;
    Got := 0;
  End;
  RdLen := Got;
End;

{ ligne suivante (CR LF, LF ou CR) ; faux a la fin du fichier }
Function RLine(Var S : String) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  Repeat
    If RdPos >= RdLen Then
    Begin
      RFill;
      If RdLen = 0 Then
      Begin
        RLine := Any;
        Exit;
      End;
    End;
    C := RdBuf[RdPos];
    Inc(RdPos);
    Any := True;
    If C = 10 Then Break;
    If C = 13 Then
    Begin
      If RdPos >= RdLen Then RFill;
      If (RdPos < RdLen) And (RdBuf[RdPos] = 10) Then Inc(RdPos);
      Break;
    End;
    If (C <> 26) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
  RLine := True;
End;

Procedure RClose;
Begin
  Close(RdF);
  If IOResult <> 0 Then ;
End;

Function WOpen(N : String) : Boolean;
Begin
  Assign(WrF, N);
  {$I-} Rewrite(WrF, 1); {$I+}
  WOpen := IOResult = 0;
  WrLen := 0;
End;

Function WFlush : Boolean;
Var Put : LongInt;
Begin
  WFlush := True;
  If WrLen = 0 Then Exit;
  Put := 0;
  {$I-} BlockWrite(WrF, WrBuf, WrLen, Put); {$I+}
  If (IOResult <> 0) Or (Put <> WrLen) Then WFlush := False;
  WrLen := 0;
End;

Function WLine(Const S : String) : Boolean;
Var K : LongInt;
Begin
  WLine := True;
  If WrLen + Length(S) + 2 > SizeOf(WrBuf) Then WLine := WFlush;
  For K := 1 To Length(S) Do WrBuf[WrLen + K - 1] := Ord(S[K]);
  WrLen := WrLen + Length(S);
  WrBuf[WrLen] := 13; WrBuf[WrLen + 1] := 10;
  WrLen := WrLen + 2;
End;

Function WClose : Boolean;
Var Ok : Boolean;
Begin
  Ok := WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := Ok And (IOResult = 0);
End;

{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu. Sources UTF-8 : le fichier entier est garde
  tel quel (RawMem), son encodage detecte (ForceEnc : Rouvrir en...) et
  chaque ligne retient son origine (voir RawUnits et SaveFile) }
Var
  ForceEnc : LongInt;                  { -1 : detecter ; EN_UTF8 ou EN_850 : force }
  SaveLost : LongInt;                  { caracteres perdus au dernier SaveFile (essais) }

Function LoadFile(W : LongInt; N : String) : Boolean;
Var Sz, Cap, A, L, C, St, P, E, Nx, Kind, Loss, NLf, NCrLf, NCr : LongInt;
    Utf, Hi, Bom : Boolean; S : String;
Begin
  LoadFile := False;
  Sz := FileSizeOf(N);
  If Sz < 0 Then Exit;
  If Not ROpen(N) Then Exit;
  Cap := Sz + 16;
  A := AllocBlock(Cap);
  If A = 0 Then
  Begin
    RClose;
    Exit;
  End;
  Wins[W].RawMem := A;
  L := 0;
  Repeat
    RFill;
    If RdLen = 0 Then Break;
    C := MinI(RdLen, Cap - L);
    MemMove(LongInt(@RdBuf), A + L, C);
    L := L + C;
  Until L >= Cap;
  RClose;
  Wins[W].RawLen := L;
  { encodage : marque EF BB BF, ou UTF-8 valide avec au moins une suite
    de plusieurs octets ; sinon la page 850, octets tels quels }
  Bom := (L >= 3) And (RdB(A) = $EF) And (RdB(A + 1) = $BB) And (RdB(A + 2) = $BF);
  If ForceEnc = EN_850 Then Utf := False
  Else If ForceEnc = EN_UTF8 Then Utf := True
  Else
  Begin
    Utf := Bom;
    If Not Utf Then
      If U8Valid(A, L, Hi) Then Utf := Hi;
  End;
  St := 0;
  If Utf And Bom Then St := 3;
  If Not Utf Then Wins[W].Enc := EN_850
  Else If Bom Then Wins[W].Enc := EN_BOM
  Else Wins[W].Enc := EN_UTF8;
  Wins[W].OrgUtf := Utf;
  { lignes (CR LF, LF ou CR) }
  NLf := 0; NCrLf := 0; NCr := 0;
  Wins[W].NoFinalEol := False;
  UndoOff := True;
  P := St;
  While P < L Do
  Begin
    E := P;
    While (E < L) And (RdB(A + E) <> 10) And (RdB(A + E) <> 13) Do Inc(E);
    Kind := OE_NONE;
    Nx := E;
    If E < L Then
    Begin
      If RdB(A + E) = 10 Then
      Begin
        Kind := OE_LF; Nx := E + 1; Inc(NLf);
      End
      Else If (E + 1 < L) And (RdB(A + E + 1) = 10) Then
      Begin
        Kind := OE_CRLF; Nx := E + 2; Inc(NCrLf);
      End
      Else
      Begin
        Kind := OE_CR; Nx := E + 1; Inc(NCr);
      End;
    End;
    If RawUnits(A + P, E - P, Utf, S, Loss) >= 0 Then ;
    If Not DocIns(W, Wins[W].NLines, S) Then Break;
    SetOrg(W, Wins[W].NLines - 1, P, E - P, Kind, Loss);
    Wins[W].NoFinalEol := Kind = OE_NONE;
    P := Nx;
  End;
  { fin de ligne des lignes ajoutees : celle du fichier (la plus
    frequente), CR LF pour un fichier d'une seule ligne }
  If (NLf > 0) And (NLf >= NCrLf) And (NLf >= NCr) Then Wins[W].Eol := OE_LF
  Else If (NCr > 0) And (NCr > NCrLf) Then Wins[W].Eol := OE_CR
  Else Wins[W].Eol := OE_CRLF;
  If Wins[W].NLines = 0 Then
  Begin
    If DocIns(W, 0, '') Then ;
    Wins[W].NoFinalEol := False;
  End;
  UndoOff := False;
  LosBuild(W);
  Wins[W].Modified := False;
  LoadFile := True;
End;

{ enregistrer W dans N (voir RawUnits : sans perte) }
Function SaveFile(W : LongInt; N : String) : Boolean;
Var K, Last, Lost, Total, NewMem, E, P, C : LongInt; Ok, Utf, Same : Boolean;
Begin
  SaveFile := False;
  SaveLost := 0;
  Utf := Wins[W].Enc <> EN_850;
  Same := (Wins[W].RawMem <> 0) And (Wins[W].OrgUtf = Utf);
  { sans les lignes vides ajoutees a la fin (celles du fichier restent) ;
    un document vide donne un fichier vide }
  Last := Wins[W].NLines - 1;
  While (Last >= 0) And (TrimR(GetLine(W, Last)) = '') And (RdL(OrgAddr(W, Last)) < 0) Do Dec(Last);
  { passe 1 : taille et caracteres perdus }
  For E := 0 To Wins[W].LosN - 1 Do WrL(Wins[W].LosMem + E * LOSSZ + 16, 0);
  EmA := 0; EmCap := 0; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then EmPos := 3;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  Total := EmPos;
  Lost := 0;
  For E := 0 To Wins[W].LosN - 1 Do
    Lost := Lost + RdL(Wins[W].LosMem + E * LOSSZ + 8) - RdL(Wins[W].LosMem + E * LOSSZ + 16);
  SaveLost := Lost;
  If (Lost > 0) And Not TestMode Then
  Begin
    LClr;
    LAdd(NameOf(N) + Acc(' contenait ') + IStr(Lost) + Acc(' caract^gre(s) absent(s) de la page de codes 850 '));
    LAdd(Acc('(cadres, symboles, emoji, autres alphabets...), que l''^editeur montre par ? ou par un signe proche. '));
    If Same Then LAdd(Acc('Des lignes qui les contenaient ont ^et^e effac^ees ou modifi^ees ^a leur place'))
    Else LAdd(Acc('L''encodage a chang^e (') + EncName(Wins[W].Enc) + ')');
    LAdd(Acc(' : ces caract^gres seront perdus (le fichier gardera ce que montre l''^editeur).'#10#10 +
             'Enregistrer quand m^xme ?'));
    If LMsgBox('Enregistrer', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  NewMem := AllocBlock(Total + 16);
  If NewMem = 0 Then
  Begin
    ShowMsg(Acc('M^emoire insuffisante pour enregistrer ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { passe 2 : les octets ; chaque ligne ecrite devient son origine }
  EmA := NewMem; EmCap := Total + 16; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then
  Begin
    EmB($EF); EmB($BB); EmB($BF);
  End;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, True);
  EmA := 0;
  For K := Last + 1 To Wins[W].NLines - 1 Do WrL(OrgAddr(W, K), -1);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  Wins[W].RawMem := NewMem;
  Wins[W].RawLen := Total;
  Wins[W].OrgUtf := Utf;
  LosBuild(W);
  { ecriture par blocs de 32 Ko }
  If Not WOpen(N) Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Ok := True;
  P := 0;
  While Ok And (P < Total) Do
  Begin
    C := MinI(Total - P, SizeOf(WrBuf));
    MemMove(NewMem + P, LongInt(@WrBuf), C);
    WrLen := C;
    If Not WFlush Then Ok := False;
    P := P + C;
  End;
  If Not WClose Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + Acc(' (disque plein ?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
  SaveFile := True;
End;

Procedure AddRecent(N : String); Forward;
Procedure IniSave; Forward;

{ ouvrir N (deja ouvert : l'activer) ; Quiet : sans message d'erreur }
Function OpenDoc(N : String; Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenDoc := -1;
  N := Trim(N);
  If N = '' Then Exit;
  If Not HasExt(N) And Not FileExists(N) Then N := N + CpuExt[DefCpu];
  N := FullPath(N);
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    Activate(W);
    OpenDoc := W;
    Exit;
  End;
  If Not FileExists(N) Then
  Begin
    If Not Quiet Then ShowMsg(Acc('Fichier introuvable : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  { capacite : environ une ligne par 20 octets du fichier }
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  W := NewFilledDoc(C);
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].FileName := N;
  AssignCpu(W);
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes, ' + CpuName(Wins[W].Cpu);
  AddRecent(N);
  UpdateWinMenu;
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Begin
  If W = MsgWin Then MsgWin := -1;
  If W = RunWin Then RunWin := -1;
  If Wins[W].Kind = WK_EDIT Then DocFree(W);
  Wins[W].Used := False;
  ZRemove(W);
  If MatchW = W Then MatchW := -1;
  UpdateWinMenu;
  Redraw;
End;

Function SaveDoc(W : LongInt) : Boolean; Forward;
Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String); Forward;

{ fermer W en demandant d'enregistrer ; Faux : annule }
Function CloseWin(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified And Not Wins[W].ReadOnly Then
  Begin
    Activate(W);
    R := AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e. Enregistrer les modifications ?'),
                  PRODUCT, MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_CANCEL Then Exit;
    If R = MBID_YES Then
      If Not SaveDoc(W) Then
      Begin
        { source sans nom : la boite Enregistrer sous est ouverte (non
          modale) ; la fermeture reprend quand elle a enregistre }
        If (DlgFr <> 0) And (DlgMode = DM_SAVEAS) Then PendCmd := CloseCmd;
        Exit;
      End;
  End;
  CloseWinNow(W);
  CloseWin := True;
End;

Function CloseAll : Boolean;
Var K : LongInt;
Begin
  CloseAll := False;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
      If Not CloseWin(K) Then Exit;
  CloseAll := True;
End;

Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AH : LongInt;
Begin
  If NZ = 0 Then Exit;
  { Messages en bas sur toute la largeur, les sources en grille au-dessus }
  AH := AreaH;
  If (RunWin >= 0) And Wins[RunWin].Used Then
  Begin
    { Execution en bas a droite (registres et console), Messages a gauche }
    Wins[RunWin].Max := False;
    Wins[RunWin].H := MaxI(160, (AreaH * 11) Div 20);
    Wins[RunWin].Y := AreaH - Wins[RunWin].H;
    AH := Wins[RunWin].Y;
    If (MsgWin >= 0) And Wins[MsgWin].Used Then
    Begin
      Wins[MsgWin].Max := False;
      Wins[MsgWin].X := 0; Wins[MsgWin].W := CW Div 3;
      Wins[MsgWin].Y := AH; Wins[MsgWin].H := Wins[RunWin].H;
      Wins[RunWin].X := CW Div 3; Wins[RunWin].W := CW - CW Div 3;
    End
    Else
    Begin
      Wins[RunWin].X := 0; Wins[RunWin].W := CW;
    End;
  End
  Else If (MsgWin >= 0) And Wins[MsgWin].Used Then
  Begin
    Wins[MsgWin].Max := False;
    Wins[MsgWin].H := MaxI(80, AreaH Div 4);
    Wins[MsgWin].X := 0; Wins[MsgWin].W := CW;
    Wins[MsgWin].Y := AreaH - Wins[MsgWin].H;
    AH := Wins[MsgWin].Y;
  End;
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then Inc(N);
  If N = 0 Then
  Begin
    Redraw;
    Exit;
  End;
  C := 1;
  While C * C < N Do Inc(C);
  R := (N + C - 1) Div C;
  Wd := CW Div C; Ht := AH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := (I Mod C) * Wd; Wins[W].Y := (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := CW Div (N Mod C);
        Wins[W].X := (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

Procedure Cascade;
Var K, W : LongInt;
Begin
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    Wins[W].Max := False;
    Wins[W].X := K * 22; Wins[W].Y := K * 22;
    Wins[W].W := MaxI(200, CW - (NZ - 1) * 22);
    Wins[W].H := MaxI(120, AreaH - (NZ - 1) * 22);
  End;
  Redraw;
End;

Procedure NextWin;
Var T : LongInt;
Begin
  If NZ < 2 Then Exit;
  { la fenetre active passe dessous }
  T := ZOrd[NZ - 1];
  MemMove(LongInt(@ZOrd[0]), LongInt(@ZOrd[1]), (NZ - 1) * 4);
  ZOrd[0] := T;
  Redraw;
End;

Procedure ToggleMax(W : LongInt);
Begin
  Wins[W].Max := Not Wins[W].Max;
  Redraw;
End;

{ ==================================================================== }

{ Curseur et defilement                                                 }
{ ==================================================================== }

{ rendre le curseur visible }
Procedure ShowCursor(W : LongInt);
Var R, C : LongInt;
Begin
  If TestMode Then Exit;
  R := Rows(W); C := Cols(W);
  If Wins[W].CY < Wins[W].TopL Then Wins[W].TopL := Wins[W].CY;
  If Wins[W].CY >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].CY - R + 1;
  If Wins[W].CX < Wins[W].LeftC Then Wins[W].LeftC := Wins[W].CX;
  If Wins[W].CX >= Wins[W].LeftC + C Then Wins[W].LeftC := Wins[W].CX - C + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

Procedure ClampCursor(W : LongInt);
Begin
  If Wins[W].CY >= Wins[W].NLines Then Wins[W].CY := Wins[W].NLines - 1;
  If Wins[W].CY < 0 Then Wins[W].CY := 0;
  If Wins[W].CX < 0 Then Wins[W].CX := 0;
  If Wins[W].CX > MAXLEN Then Wins[W].CX := MAXLEN;
End;

{ deplacement : Ext etend la selection (Maj) }
Procedure CurTo(W, X, Y : LongInt; Ext : Boolean);
Begin
  If Ext Then
  Begin
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := Wins[W].CX; Wins[W].SAY := Wins[W].CY;
    End;
  End
  Else Wins[W].SelOn := False;
  Wins[W].CX := X; Wins[W].CY := Y;
  ClampCursor(W);
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
End;

Procedure ScrollBy(W, DL, DC : LongInt);
Var MaxT : LongInt;
Begin
  MaxT := MaxI(0, ContentLines(W) - 1);
  Wins[W].TopL := Wins[W].TopL + DL;
  If Wins[W].TopL > MaxT Then Wins[W].TopL := MaxT;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  Wins[W].LeftC := Wins[W].LeftC + DC;
  If Wins[W].LeftC > MAXLEN Then Wins[W].LeftC := MAXLEN;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

{ ==================================================================== }
{ Edition                                                               }
{ ==================================================================== }

{ la fenetre W peut-elle etre modifiee ? (sinon : message dans la
  barre d'etat) }
Function CanEdit(W : LongInt) : Boolean;
Begin
  CanEdit := (W >= 0) And (Wins[W].Kind = WK_EDIT) And Not Wins[W].ReadOnly;
  If (W >= 0) And Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule (aide de Modula-2 Developer)');
    RedrawStatus;
  End;
End;

{ ligne completee d'espaces jusqu'a la colonne X }
Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

{ supprimer la selection ; Vrai si quelque chose a ete supprime }
Function DeleteSel(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S, T : String;
Begin
  DeleteSel := False;
  If Not HasSel(W) Then
  Begin
    Wins[W].SelOn := False;
    Exit;
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L1), C1);
  T := GetLine(W, L2);
  S := Copy(S, 1, C1) + Copy(T, C2 + 1, 255);
  For K := L2 DownTo L1 + 1 Do DocDel(W, K);
  SetLine(W, L1, S);
  Wins[W].CX := C1; Wins[W].CY := L1;
  Wins[W].SelOn := False;
  ShowCursor(W);
  DeleteSel := True;
End;


{ --- retrait de l'assembleur : Entree garde le retrait de la ligne ; apres
  une ligne qui commence par une etiquette en colonne 1 suivie d'une
  instruction, la nouvelle ligne commence a la colonne de l'instruction
  (champ des mnemoniques) ; apres une etiquette seule, au premier taquet. --- }

{ colonne (0 = premiere) du champ des mnemoniques de la ligne S ; -1 : aucun }
Function MnemCol(S : String) : LongInt;
Var K : LongInt;
Begin
  MnemCol := -1;
  If Trim(S) = '' Then Exit;
  K := 1;
  If (S[1] <> ' ') And (S[1] <> #9) Then
  Begin
    { etiquette ou commentaire en colonne 1 }
    If (S[1] = ';') Or (S[1] = '*') Or (S[1] = '@') Or (S[1] = '#') Then Exit;
    While (K <= Length(S)) And (S[K] <> ' ') And (S[K] <> #9) Do Inc(K);
    While (K <= Length(S)) And ((S[K] = ' ') Or (S[K] = #9)) Do Inc(K);
    If (K > Length(S)) Or (S[K] = ';') Then
    Begin
      MnemCol := TABSZ;
      Exit;
    End;
    MnemCol := K - 1;
    Exit;
  End;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  If (K <= Length(S)) And (S[K] <> ';') Then MnemCol := K - 1;
End;

{ frappe d'un caractere }
Procedure TypeChar(W : LongInt; C : Char);
Var S : String;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, Wins[W].CX + 1);
  End
  Else S[Wins[W].CX + 1] := C;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  ShowCursor(W);
End;

{ Entree : la ligne est coupee ; la nouvelle ligne prend le retrait du
  champ des mnemoniques (voir MnemCol) }
Procedure NewLine(W : LongInt);
Var S, Before, After : String; K, I : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  K := MnemCol(Before);
  If K < 0 Then
  Begin
    K := IndentOf(S);
    If K > Wins[W].CX Then K := Wins[W].CX;
    If Trim(Before) = '' Then K := Length(Before);
  End;
  { une ligne de commentaire en colonne 1 : la suivante aussi }
  If (Before <> '') And ((Before[1] = ';') Or (Before[1] = '*')) Then K := 0;
  I := Wins[W].CY + 1;
  If Not DocIns(W, I, Spaces(K) + After) Then Exit;
  SetLine(W, Wins[W].CY, Before);
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;


Procedure BackSpace(W : LongInt);
Var S, P : String; N : LongInt;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    { dans le retrait : revenir au taquet precedent }
    If (Wins[W].CX <= Length(S)) And (Trim(Copy(S, 1, Wins[W].CX)) = '') And (Wins[W].CX >= TABSZ) Then
    Begin
      N := ((Wins[W].CX - 1) Mod TABSZ) + 1;
      Delete(S, Wins[W].CX - N + 1, N);
      SetLine(W, Wins[W].CY, S);
      Wins[W].CX := Wins[W].CX - N;
    End
    Else
    Begin
      If Wins[W].CX <= Length(S) Then Delete(S, Wins[W].CX, 1);
      SetLine(W, Wins[W].CY, S);
      Dec(Wins[W].CX);
    End;
  End
  Else If Wins[W].CY > 0 Then
  Begin
    P := GetLine(W, Wins[W].CY - 1);
    S := GetLine(W, Wins[W].CY);
    If Length(P) + Length(S) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY - 1, P + S);
    DocDel(W, Wins[W].CY);
    Dec(Wins[W].CY);
    Wins[W].CX := Length(P);
  End;
  ShowCursor(W);
End;

Procedure DeleteChar(W : LongInt);
Var S, N : String;
Begin
  If DeleteSel(W) Then Exit;
  S := GetLine(W, Wins[W].CY);
  If Wins[W].CX < Length(S) Then
  Begin
    Delete(S, Wins[W].CX + 1, 1);
    SetLine(W, Wins[W].CY, S);
  End
  Else If Wins[W].CY < Wins[W].NLines - 1 Then
  Begin
    N := GetLine(W, Wins[W].CY + 1);
    S := PadTo(S, Wins[W].CX);
    If Length(S) + Length(N) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY, S + N);
    DocDel(W, Wins[W].CY + 1);
  End;
End;

Procedure DeleteLine(W : LongInt);
Begin
  Wins[W].SelOn := False;
  If Wins[W].NLines <= 1 Then SetLine(W, 0, '')
  Else DocDel(W, Wins[W].CY);
  ClampCursor(W);
  Wins[W].CX := 0;
  ShowCursor(W);
End;

Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TABSZ - (Wins[W].CX Mod TABSZ);
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

{ lignes touchees par la selection (L2 exclue si la selection s'arrete
  en colonne 0) ; sans selection : la ligne du curseur }
Procedure SelLines(W : LongInt; Var L1, L2 : LongInt);
Var C1, C2 : LongInt;
Begin
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L2 > L1) And (C2 = 0) Then Dec(L2);
  End
  Else
  Begin
    L1 := Wins[W].CY; L2 := L1;
  End;
End;

{ reselectionner les lignes L1..L2 entieres apres une operation de bloc }
Procedure SelectLines(W, L1, L2 : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAY := L1; Wins[W].SAX := 0;
  If L2 + 1 < Wins[W].NLines Then
  Begin
    Wins[W].CY := L2 + 1; Wins[W].CX := 0;
  End
  Else
  Begin
    Wins[W].CY := L2; Wins[W].CX := LineLen(W, L2);
  End;
  ShowCursor(W);
End;

{ indenter (D > 0) ou desindenter (D < 0) les lignes selectionnees }
Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N : LongInt; S : String;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If D > 0 Then
    Begin
      If (S <> '') And (Length(S) + TABSZ <= MAXLEN) Then SetLine(W, K, Spaces(TABSZ) + S);
    End
    Else
    Begin
      N := MinI(TABSZ, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TABSZ
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TABSZ);
  ClampCursor(W);
End;


{ commenter ou decommenter les lignes selectionnees : chaque ligne non
  vide recoit le caractere de commentaire du processeur ("; " en
  colonne 1, "* " pour le 6809, "@ " pour l'ARM) ; decommenter le retire }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, P : LongInt; S, C : String;
Begin
  SelLines(W, L1, L2);
  C := CpuCmt[Wins[W].Cpu];
  For K := L1 To L2 Do
  Begin
    S := TrimR(GetLine(W, K));
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + 2 <= MAXLEN) Then SetLine(W, K, C + ' ' + S);
    End
    Else
    Begin
      P := IndentOf(S);
      If (P < Length(S)) And ((S[P + 1] = ';') Or (S[P + 1] = '*') Or (S[P + 1] = '@')) Then
      Begin
        Delete(S, P + 1, 1);
        If (P < Length(S)) And (S[P + 1] = ' ') Then Delete(S, P + 1, 1);
        SetLine(W, K, S);
      End
      Else If (P < Length(S) - 1) And (Copy(S, P + 1, 2) = '//') Then
      Begin
        Delete(S, P + 1, 2);
        If (P < Length(S)) And (S[P + 1] = ' ') Then Delete(S, P + 1, 1);
        SetLine(W, K, S);
      End;
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;


{ mot sous le curseur ; Path : caracteres d'un nom de fichier admis }
Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-')));
End;

Function WordAt(W : LongInt; Path : Boolean) : String;
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
    If (A > 1) And (A - 1 <= Length(S)) And OkCh(S[A - 1], Path) Then Dec(A);
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
  Begin
    WordAt := '';
    Exit;
  End;
  B := A;
  While (A > 1) And OkCh(S[A - 1], Path) Do Dec(A);
  While (B < Length(S)) And OkCh(S[B + 1], Path) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

{ selectionner le mot sous le curseur (double clic) }
Procedure SelectWord(W : LongInt);
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Wins[W].SelOn := True;
  Wins[W].SAX := A - 1; Wins[W].SAY := Wins[W].CY;
  Wins[W].CX := B;
End;

Procedure SelectAll(W : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAX := 0; Wins[W].SAY := 0;
  Wins[W].CY := Wins[W].NLines - 1;
  Wins[W].CX := LineLen(W, Wins[W].CY);
  ShowCursor(W);
End;

{ mot suivant / precedent }
Procedure WordRight(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X >= Length(S) Then
  Begin
    If Y < Wins[W].NLines - 1 Then
    Begin
      Inc(Y);
      S := GetLine(W, Y);
      X := IndentOf(S);
    End;
  End
  Else
  Begin
    While (X < Length(S)) And IsIdCh(S[X + 1]) Do Inc(X);
    While (X < Length(S)) And Not IsIdCh(S[X + 1]) Do Inc(X);
  End;
  CurTo(W, X, Y, Ext);
End;

Procedure WordLeft(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Dec(Y);
      X := LineLen(W, Y);
    End;
  End
  Else
  Begin
    While (X > 0) And Not IsIdCh(S[X]) Do Dec(X);
    While (X > 0) And IsIdCh(S[X]) Do Dec(X);
  End;
  CurTo(W, X, Y, Ext);
End;

{ aller a la parenthese correspondante }
Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := Acc('Pas de parenth^gse au curseur');
    Exit;
  End;
  CurTo(W, MatchC2, MatchL2, False);
End;

{ ==================================================================== }
{ Presse-papiers (CF_TEXT, lignes separees par CR LF)                   }
{ ==================================================================== }

Var ClipN : LongInt;

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K, J : LongInt; S : String;
Begin
  SelText := False;
  ClipN := 0;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If K = L2 Then S := Copy(PadTo(S, C2), 1, C2);
    If K = L1 Then S := Copy(S, C1 + 1, 255);
    For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure CopySel(W : LongInt);
Begin
  If Not SelText(W) Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
  If ClipN >= SizeOf(ClipBuf) - 1 Then StatusMsg := Acc('S^election trop grande : 32 Ko copi^es');
End;

Procedure CutSel(W : LongInt);
Begin
  CopySel(W);
  If DeleteSel(W) Then ;
End;

{ inserer le texte ASCIIZ en A (CR LF, LF, tabulations) au curseur }
Procedure InsertText(W, A : LongInt);
Var S, Tail, Cur : String; C : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  Tail := Copy(S, Wins[W].CX + 1, 255);
  Cur := Copy(S, 1, Wins[W].CX);
  C := RdB(A);
  While C <> 0 Do
  Begin
    If C = 10 Then
    Begin
      SetLine(W, Wins[W].CY, Cur);
      If Not DocIns(W, Wins[W].CY + 1, '') Then Exit;
      Inc(Wins[W].CY);
      Cur := '';
    End
    Else If C = 9 Then
    Begin
      Repeat
        Cur := Cur + ' ';
      Until (Length(Cur) Mod TABSZ = 0) Or (Length(Cur) >= MAXLEN);
    End
    Else If (C <> 13) And (Length(Cur) < MAXLEN) Then Cur := Cur + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  Wins[W].CX := Length(Cur);
  SetLine(W, Wins[W].CY, Cur + Tail);
  ShowCursor(W);
End;

Procedure Paste(W : LongInt);
Var A : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then InsertText(W, A);
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Recherche et remplacement                                             }
{ ==================================================================== }

{ position de F dans S a partir de l'indice K selon les options (casse,
  mot entier) ; 0 : absente }
Function FindIn(F, S : String; K : LongInt) : LongInt;
Var P, Q : LongInt; T : String;
Begin
  FindIn := 0;
  If F = '' Then Exit;
  If Not FindCase Then
  Begin
    F := UpStr(F);
    S := UpStr(S);
  End;
  Q := K;
  While Q <= Length(S) - Length(F) + 1 Do
  Begin
    T := Copy(S, Q, 255);
    P := Pos(F, T);
    If P = 0 Then Exit;
    P := P + Q - 1;
    If Not FindWord Or (((P = 1) Or Not IsIdCh(S[P - 1])) And
       ((P + Length(F) > Length(S)) Or Not IsIdCh(S[P + Length(F)]))) Then
    Begin
      FindIn := P;
      Exit;
    End;
    Q := P + 1;
  End;
End;

{ occurrence suivante de FindText a partir du curseur ; vrai si trouvee }
Function FindAgain(W : LongInt) : Boolean;
Var K, Y, X, P : LongInt; S : String;
Begin
  FindAgain := False;
  If (W < 0) Or (FindText = '') Then Exit;
  Y := Wins[W].CY;
  X := Wins[W].CX;
  For K := 0 To Wins[W].NLines Do
  Begin
    S := GetLine(W, Y);
    If K = 0 Then P := FindIn(FindText, S, X + 1) Else P := FindIn(FindText, S, 1);
    If P > 0 Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAY := Y; Wins[W].SAX := P - 1;
      Wins[W].CY := Y; Wins[W].CX := P - 1 + Length(FindText);
      ShowCursor(W);
      { la ligne trouvee pas tout en bas de la fenetre }
      If Not TestMode And (Wins[W].CY - Wins[W].TopL > Rows(W) - 3) Then
        Wins[W].TopL := MaxI(0, Wins[W].CY - Rows(W) Div 3);
      StatusMsg := '';
      Redraw;
      FindAgain := True;
      Exit;
    End;
    Inc(Y);
    X := 0;
    If Y >= Wins[W].NLines Then Y := 0;
  End;
  StatusMsg := Acc('Cha^ine introuvable : ') + FindText;
  Redraw;
End;

{ la selection est-elle exactement le texte cherche ? }
Function SelIsFind(W : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  SelIsFind := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L1 <> L2) Or (C2 - C1 <> Length(FindText)) Then Exit;
  S := GetLine(W, L1);
  SelIsFind := FindIn(FindText, Copy(S, C1 + 1, C2 - C1), 1) = 1;
End;

{ Remplacer : la selection (si c'est le texte cherche), puis suivant }
Procedure ReplaceOne(W : LongInt);
Var L1, C1, L2, C2 : LongInt; S : String;
Begin
  If Not CanEdit(W) Then Exit;
  If SelIsFind(W) Then
  Begin
    UndoBegin(W, False);
    SelRange(W, L1, C1, L2, C2);
    S := GetLine(W, L1);
    S := Copy(S, 1, C1) + ReplText + Copy(S, C2 + 1, 255);
    If Length(S) <= MAXLEN Then
    Begin
      SetLine(W, L1, S);
      Wins[W].SelOn := False;
      Wins[W].CY := L1; Wins[W].CX := C1 + Length(ReplText);
    End;
  End;
  If FindAgain(W) Then ;
End;

{ Remplacer tout (une seule action pour Annuler) ; rend le nombre }
Function ReplaceAll(W : LongInt) : LongInt;
Var K, P, N : LongInt; S : String;
Begin
  ReplaceAll := 0;
  If Not CanEdit(W) Or (FindText = '') Then Exit;
  UndoBegin(W, False);
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    P := FindIn(FindText, S, 1);
    If P = 0 Then Continue;
    While P > 0 Do
    Begin
      If Length(S) - Length(FindText) + Length(ReplText) > MAXLEN Then Break;
      S := Copy(S, 1, P - 1) + ReplText + Copy(S, P + Length(FindText), 255);
      Inc(N);
      P := FindIn(FindText, S, P + Length(ReplText));
    End;
    SetLine(W, K, S);
  End;
  Wins[W].SelOn := False;
  ClampCursor(W);
  ShowCursor(W);
  ReplaceAll := N;
End;

Procedure GotoLineCol(W, N, C : LongInt);
Begin
  If W < 0 Then Exit;
  If N < 1 Then N := 1;
  If N > Wins[W].NLines Then N := Wins[W].NLines;
  Wins[W].SelOn := False;
  Wins[W].CY := N - 1;
  If C < 1 Then C := 1;
  Wins[W].CX := C - 1;
  ClampCursor(W);
  { la ligne au premier tiers de la fenetre }
  If Not TestMode Then
    Wins[W].TopL := MaxI(0, MinI(N - 1 - Rows(W) Div 3, Wins[W].NLines - Rows(W)));
  ShowCursor(W);
  Wins[W].UTypeLine := -1;
  Redraw;
End;


{ ==================================================================== }
{ Fenetre Messages et diagnostics de l'assembleur                               }
{ ==================================================================== }

Var DiagDir, DiagSrc : String;         { repertoire de l'assembleur (chemins relatifs), source assemble }

Procedure MsgClear;
Begin
  MsgCount := 0;
  MsgSel := -1;
  NMsgFiles := 0;
End;

Function AddMsgFile(N : String) : LongInt;
Var K : LongInt;
Begin
  K := FileIdx(N);
  If (K < 0) And (NMsgFiles < MAXMF) Then
  Begin
    MsgFiles[NMsgFiles] := N;
    K := NMsgFiles;
    Inc(NMsgFiles);
  End;
  AddMsgFile := K;
End;

Procedure MsgAdd(S : String; Kind, F, L, C : LongInt);
Begin
  If MsgCount >= MAXMSG Then Exit;
  MsgText[MsgCount] := S;
  MsgKind[MsgCount] := Kind;
  MsgFile[MsgCount] := F;
  MsgLine[MsgCount] := L;
  MsgCol[MsgCount] := C;
  Inc(MsgCount);
End;


{ Analyse d'une ligne de la sortie d'un assembleur. Formes reconnues :
    FICHIER(12) : erreur : texte          (portages, forme commune)
    FICHIER(12,5): erreur: texte          (colonne)
    FICHIER(12): Erreur col 5: texte      (ASM68)
    FICHIER(12) : error A2008: texte      (ML : code)
    FICHIER(12) : avertissement : texte   (ou warning)
    FICHIER(12): texte                    (OS9ASM : erreur sans le mot)
    FICHIER:12:5: error: texte            (style GNU)
    Erreur ligne 12: texte                (ASM89, ASM430, ASMZ8000)
    *** Erreur :  texte ***               (sans position)
    n erreur(s) ... / Erreurs : n / aucune erreur   (bilan)
  Rend le genre (MK_*) ; Fi, Ln, Cl : fichier, ligne, colonne (0 : aucune) ;
  Cd : code eventuel ; Tx : message. }

{ mot entier W (minuscules) dans U a partir de K ; 0 : absent }
Function WordPos(Const W, U : String) : LongInt;
Var K, P, E : LongInt;
Begin
  WordPos := 0;
  K := 1;
  While K <= Length(U) Do
  Begin
    P := Pos(W, Copy(U, K, 255));
    If P = 0 Then Exit;
    P := P + K - 1;
    E := P + Length(W);
    If ((P = 1) Or Not IsLetter(U[P - 1])) And ((E > Length(U)) Or Not (IsLetter(U[E]) Or (U[E] = '('))) Then
    Begin
      WordPos := P;
      Exit;
    End;
    K := P + 1;
  End;
End;

{ nombre decimal en K de S (rend la valeur, K apres le nombre ; -1 : aucun) }
Function NumAt(Const S : String; Var K : LongInt) : LongInt;
Var V : LongInt; Ok : Boolean;
Begin
  V := 0; Ok := False;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  While (K <= Length(S)) And IsDigit(S[K]) Do
  Begin
    If V < 100000000 Then V := V * 10 + Ord(S[K]) - 48;
    Ok := True;
    Inc(K);
  End;
  If Ok Then NumAt := V Else NumAt := -1;
End;

{ "NOM(l)" ou "NOM(l,c)" a la fin de Head : Fi, Ln, Cl ; Vrai si trouve }
Function HeadPos(Head : String; Var Fi : String; Var Ln, Cl : LongInt) : Boolean;
Var K, Q, V : LongInt;
Begin
  HeadPos := False;
  Head := TrimR(Head);
  While (Head <> '') And ((Head[Length(Head)] = ':') Or (Head[Length(Head)] = ' ')) Do Delete(Head, Length(Head), 1);
  If (Head = '') Or (Head[Length(Head)] <> ')') Then Exit;
  K := Length(Head);
  While (K > 0) And (Head[K] <> '(') Do Dec(K);
  If K < 2 Then Exit;
  Q := K + 1;
  V := NumAt(Head, Q);
  If V < 0 Then Exit;
  Ln := V;
  If (Q <= Length(Head)) And (Head[Q] = ',') Then
  Begin
    Inc(Q);
    V := NumAt(Head, Q);
    If V >= 0 Then Cl := V;
  End;
  Fi := Trim(Copy(Head, 1, K - 1));
  { "*** " ou autre prefixe devant le nom }
  While (Fi <> '') And (Fi[1] In ['*', ' ', '>']) Do Delete(Fi, 1, 1);
  HeadPos := True;
End;

Function ParseDiag(S : String; Var Fi : String; Var Ln, Cl : LongInt; Var Cd, Tx : String) : LongInt;
Var U, Head, Rest : String; K, Q, E, V, Kind, KE, KW, Best, BestL : LongInt;
Begin
  ParseDiag := MK_INFO;
  Fi := ''; Ln := 0; Cl := 0; Cd := ''; Tx := Trim(S);
  U := LowStr(S);
  If Trim(U) = '' Then Exit;
  { bilan : "0 erreur(s)", "3 Erreur total(s)", "Erreurs : 2", "aucune erreur" }
  K := Pos('erreur', U);
  If K = 0 Then K := Pos('error', U);
  If K > 0 Then
  Begin
    Q := K - 1;
    While (Q > 0) And (U[Q] = ' ') Do Dec(Q);
    E := Q;
    While (Q > 0) And IsDigit(U[Q]) Do Dec(Q);
    If (E > Q) And ((Q = 0) Or (U[Q] = ' ') Or (U[Q] = ',') Or (U[Q] = ':')) And
       ((Copy(U, K, 9) = 'erreur(s)') Or (Copy(U, K, 7) = 'erreurs') Or (Copy(U, K, 8) = 'error(s)') Or
        (Copy(U, K, 6) = 'errors') Or (Copy(U, K, 13) = 'erreur total(') Or (Copy(U, K, 14) = 'erreur(s) tota') Or
        ((Copy(U, K, 6) = 'erreur') And ((K + 6 > Length(U)) Or (U[K + 6] = ' ')))) Then
    Begin
      Q := Q + 1;
      V := NumAt(U, Q);
      If V = 0 Then ParseDiag := MK_OK Else ParseDiag := MK_FAIL;
      Exit;
    End;
    If (Copy(U, K, 7) = 'erreurs') Or (Copy(U, K, 6) = 'errors') Then
    Begin
      Q := K + 7;
      While (Q <= Length(U)) And (U[Q] In [' ', ':', 's']) Do Inc(Q);
      V := NumAt(U, Q);
      If V >= 0 Then
      Begin
        If V = 0 Then ParseDiag := MK_OK Else ParseDiag := MK_FAIL;
        Exit;
      End;
    End;
  End;
  If (Pos('aucune erreur', U) > 0) Or (Pos('no error', U) > 0) Or (Pos('0 error', U) > 0) Then
  Begin
    ParseDiag := MK_OK;
    Exit;
  End;
  { le mot qui donne le genre : erreur, error, fatal, avertissement, warning }
  Kind := MK_INFO;
  Best := 0; BestL := 0;
  KE := WordPos('erreur', U);
  If KE > 0 Then Begin Best := KE; BestL := 6; Kind := MK_ERR; End;
  KE := WordPos('error', U);
  If (KE > 0) And ((Best = 0) Or (KE < Best)) Then Begin Best := KE; BestL := 5; Kind := MK_ERR; End;
  KE := WordPos('fatal', U);
  If (KE > 0) And ((Best = 0) Or (KE < Best)) Then Begin Best := KE; BestL := 5; Kind := MK_ERR; End;
  KW := WordPos('avertissement', U);
  If (KW > 0) And ((Best = 0) Or (KW < Best)) Then Begin Best := KW; BestL := 13; Kind := MK_WARN; End;
  KW := WordPos('warning', U);
  If (KW > 0) And ((Best = 0) Or (KW < Best)) Then Begin Best := KW; BestL := 7; Kind := MK_WARN; End;
  If Kind = MK_INFO Then
  Begin
    { OS9ASM : "FICHIER(12): texte" sans le mot erreur }
    K := Pos('):', S);
    If K = 0 Then K := Pos(') :', S);
    If (K > 2) And HeadPos(Copy(S, 1, K), Fi, Ln, Cl) And (Pos(' ', Fi) = 0) And (Fi <> '') Then
    Begin
      Q := K + 1;
      While (Q <= Length(S)) And (S[Q] In [' ', ':']) Do Inc(Q);
      Tx := Trim(Copy(S, Q, 255));
      ParseDiag := MK_ERR;
      Exit;
    End;
    { style GNU : FICHIER:12: texte }
    Exit;
  End;
  Head := Copy(S, 1, Best - 1);
  Rest := Copy(S, Best + BestL, 255);
  { "erreur fatale" }
  If (LowStr(Copy(Rest, 1, 7)) = ' fatale') Then Delete(Rest, 1, 7);
  { la position dans la tete : NOM(l[,c]) ou NOM:l:c }
  If Not HeadPos(Head, Fi, Ln, Cl) Then
  Begin
    Head := TrimR(Head);
    While (Head <> '') And (Head[Length(Head)] In [':', ' ', '*']) Do Delete(Head, Length(Head), 1);
    K := Length(Head);
    While (K > 0) And (IsDigit(Head[K]) Or (Head[K] = ':')) Do Dec(K);
    If (K > 1) And (K < Length(Head)) And (Head[K + 1] = ':') Then
    Begin
      Q := K + 2;
      V := NumAt(Head, Q);
      If V > 0 Then
      Begin
        Ln := V;
        If (Q <= Length(Head)) And (Head[Q] = ':') Then
        Begin
          Inc(Q);
          V := NumAt(Head, Q);
          If V > 0 Then Cl := V;
        End;
        Fi := Trim(Copy(Head, 1, K));
        While (Fi <> '') And (Fi[1] In ['*', ' ']) Do Delete(Fi, 1, 1);
      End;
    End;
  End;
  { apres le mot : code (A2008:), "ligne 12", "line 12", "col 5" }
  Rest := Trim(Rest);
  K := 1;
  If (Rest <> '') And Not (Rest[1] In [':', '(']) Then
  Begin
    E := 1;
    While (E <= Length(Rest)) And Not (Rest[E] In [' ', ':']) Do Inc(E);
    If (E <= Length(Rest)) And (Rest[E] = ':') And (E > 1) And IsLetter(Rest[1]) And IsDigit(Rest[E - 1]) Then
    Begin
      Cd := UpStr(Copy(Rest, 1, E - 1));
      Rest := Trim(Copy(Rest, E, 255));
    End;
  End;
  { "ligne 12" / "line 12" / "col 5" (dans le desordre, avant le texte) }
  Repeat
    U := LowStr(Rest);
    If (Copy(U, 1, 5) = 'ligne') Or (Copy(U, 1, 4) = 'line') Then
    Begin
      If Copy(U, 1, 5) = 'ligne' Then Q := 6 Else Q := 5;
      V := NumAt(Rest, Q);
      If V >= 0 Then
      Begin
        Ln := V;
        Rest := Trim(Copy(Rest, Q, 255));
        Continue;
      End;
    End;
    If (Copy(U, 1, 3) = 'col') Then
    Begin
      Q := 4;
      If Copy(U, 1, 7) = 'colonne' Then Q := 8;
      V := NumAt(Rest, Q);
      If V >= 0 Then
      Begin
        Cl := V;
        Rest := Trim(Copy(Rest, Q, 255));
        Continue;
      End;
    End;
    If (Rest <> '') And (Rest[1] = ',') Then
    Begin
      Rest := Trim(Copy(Rest, 2, 255));
      Continue;
    End;
    Break;
  Until False;
  While (Rest <> '') And (Rest[1] In [':', ' ']) Do Delete(Rest, 1, 1);
  { "*** Erreur : texte ***" }
  Rest := TrimR(Rest);
  While (Length(Rest) > 0) And (Rest[Length(Rest)] = '*') Do Delete(Rest, Length(Rest), 1);
  { "(colonne c)" en fin de ligne (ASM68) }
  U := LowStr(Rest);
  Q := Length(U);
  If (Q > 10) And (U[Q] = ')') Then
  Begin
    K := Q;
    While (K > 1) And (U[K] <> '(') Do Dec(K);
    If (Copy(U, K, 9) = '(colonne ') Or (Copy(U, K, 8) = '(column ') Then
    Begin
      E := K + 8;
      V := NumAt(Rest, E);
      If V >= 0 Then
      Begin
        Cl := V;
        Rest := TrimR(Copy(Rest, 1, K - 1));
      End;
    End;
  End;
  Tx := Trim(Rest);
  If Tx = '' Then Tx := Trim(S);
  ParseDiag := Kind;
End;

{ ajouter une ligne de l'assembleur a la fenetre Messages ; rend le genre }
Function AddCompilerLine(S : String) : LongInt;
Var Kind, Ln, Cl, F : LongInt; Fi, Cd, Tx, T : String;
Begin
  Kind := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  AddCompilerLine := Kind;
  If (Kind = MK_ERR) Or (Kind = MK_WARN) Then
  Begin
    F := -1;
    If Kind = MK_ERR Then T := 'erreur' Else T := 'avertissement';
    If Cd <> '' Then T := T + ' ' + Cd;
    { sans fichier : le source assemble ; chemin relatif : repertoire de l'assembleur }
    If (Fi = '') And (Ln > 0) Then Fi := DiagSrc;
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If (Fi <> '') And Not FileExists(Fi) And FileExists(Fi + '.ASM') Then Fi := Fi + '.ASM';
    If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
    If Fi = '' Then T := T + ' : ' + Tx
    Else If Ln > 0 Then
    Begin
      If Cl > 0 Then T := NameOf(Fi) + '(' + IStr(Ln) + ',' + IStr(Cl) + ') : ' + T + ' : ' + Tx
      Else T := NameOf(Fi) + '(' + IStr(Ln) + ') : ' + T + ' : ' + Tx;
    End
    Else T := NameOf(Fi) + ' : ' + T + ' : ' + Tx;
    If Ln <= 0 Then Ln := -1;
    MsgAdd(T, Kind, F, Ln, Cl);
  End
  Else If Trim(S) <> '' Then MsgAdd(TrimR(S), Kind, -1, -1, 0);
End;



Procedure ShowMessages;
Var W : LongInt;
Begin
  If TestMode Then Exit;
  If MsgWin < 0 Then
  Begin
    W := NewWin(WK_MSG);
    If W < 0 Then Exit;
    MsgWin := W;
    Wins[W].X := 0; Wins[W].W := CW;
    Wins[W].H := MaxI(100, AreaH Div 3);
    Wins[W].Y := MaxI(0, AreaH - Wins[W].H);
    UpdateWinMenu;
  End;
  Wins[MsgWin].TopL := 0;
  Activate(MsgWin);
End;

{ faire voir la ligne selectionnee de la fenetre Messages }
Procedure MsgScroll;
Begin
  If (MsgWin >= 0) And (MsgSel >= 0) Then
  Begin
    If MsgSel < Wins[MsgWin].TopL Then Wins[MsgWin].TopL := MsgSel;
    If MsgSel >= Wins[MsgWin].TopL + Rows(MsgWin) Then Wins[MsgWin].TopL := MsgSel - Rows(MsgWin) + 1;
  End;
End;

{ aller au fichier, a la ligne et a la colonne du message I }
Procedure MsgGo(I : LongInt);
Var W : LongInt; N : String;
Begin
  If (I < 0) Or (I >= MsgCount) Then Exit;
  StatusMsg := MsgText[I];
  If (MsgFile[I] < 0) Or (MsgLine[I] < 1) Then
  Begin
    RedrawStatus;
    Exit;
  End;
  N := MsgFiles[MsgFile[I]];
  W := FindDoc(N);
  If W < 0 Then W := OpenDoc(N, False);
  If W < 0 Then Exit;
  { la fenetre du source s'arrete au-dessus de la fenetre Messages, qui
    reste visible (erreur suivante : F8 ou double-clic) }
  If (MsgWin >= 0) And Wins[MsgWin].Used And Not Wins[W].Max And Not Wins[MsgWin].Max Then
    If (Wins[W].Y < Wins[MsgWin].Y + Wins[MsgWin].H) And (Wins[W].Y + Wins[W].H > Wins[MsgWin].Y) And
       (Wins[MsgWin].Y >= 120) Then
    Begin
      { trop bas (mosaique) : la fenetre remonte pour garder au moins 150
        points de haut au-dessus des messages }
      If Wins[MsgWin].Y - Wins[W].Y < 150 Then Wins[W].Y := MaxI(0, Wins[MsgWin].Y - 150);
      Wins[W].H := Wins[MsgWin].Y - Wins[W].Y;
    End;
  Activate(W);
  GotoLineCol(W, MsgLine[I], MsgCol[I]);
  StatusMsg := MsgText[I];
End;

{ F8 / Maj+F8 : diagnostic suivant ou precedent qui a une position }
Procedure NextDiag(Dir : LongInt);
Var K, I : LongInt;
Begin
  If MsgCount = 0 Then
  Begin
    StatusMsg := Acc('Aucun message : assemblez d''abord (F9)');
    RedrawStatus;
    Exit;
  End;
  I := MsgSel;
  For K := 1 To MsgCount Do
  Begin
    I := I + Dir;
    If I >= MsgCount Then I := 0;
    If I < 0 Then I := MsgCount - 1;
    If (MsgLine[I] >= 1) And ((MsgKind[I] = MK_ERR) Or (MsgKind[I] = MK_WARN)) Then
    Begin
      MsgSel := I;
      MsgScroll;
      MsgGo(I);
      Exit;
    End;
  End;
  StatusMsg := Acc('Aucune erreur ni aucun avertissement ^a atteindre');
  RedrawStatus;
End;



{ ==================================================================== }
{ Reglages (ASMDEV.INI), fichiers recents, processeur par fichier       }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }

Procedure BuildRecentMenu; Forward;

Procedure AddRecent(N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If Recent[K] = N Then J := K;
  For K := J DownTo 2 Do Recent[K] := Recent[K - 1];
  Recent[1] := N;
  BuildRecentMenu;
End;

Function BoolStr(B : Boolean) : String;
Begin
  If B Then BoolStr := '1' Else BoolStr := '0';
End;

{ processeur memorise pour le fichier N (-1 : aucun) }
Function ProcOf(N : String) : LongInt;
Var K : LongInt;
Begin
  ProcOf := -1;
  For K := 1 To ProcN Do
    If ProcFile[K] = N Then
    Begin
      ProcOf := ProcCpu[K];
      Exit;
    End;
End;

{ memoriser le choix C pour le fichier N (le plus recent en tete) }
Procedure ProcSet(N : String; C : LongInt);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := 0;
  For K := 1 To ProcN Do
    If ProcFile[K] = N Then J := K;
  If J = 0 Then
  Begin
    If ProcN < MAXPROC Then Inc(ProcN);
    J := ProcN;
  End;
  For K := J DownTo 2 Do
  Begin
    ProcFile[K] := ProcFile[K - 1];
    ProcCpu[K] := ProcCpu[K - 1];
  End;
  ProcFile[1] := N;
  ProcCpu[1] := C;
End;

Procedure IniSave;
Var F : Text; K : LongInt; Swp : Array[0..8] Of LongInt;
Begin
  If TestMode Or (IniPath = '') Then Exit;
  If (Frame <> 0) And (WinQueryWindowPos(Frame, LongInt(@Swp)) <> 0) Then
    If (Swp[0] And $400) = 0 Then
    Begin
      { pas pendant la reduction en icone }
      WinPosX := Swp[4]; WinPosY := Swp[3]; WinPosW := Swp[2]; WinPosH := Swp[1];
    End;
  Assign(F, IniPath);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    { repertoire du programme en lecture seule : repertoire de travail }
    IniPath := WorkDir + 'ASMDEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Assembler Developer - reglages');
  WriteLn(F, 'Processeur=', CpuIds[DefCpu]);
  WriteLn(F, 'LimiteInstructions=', OptMaxIns);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  For K := 0 To NCPU - 1 Do
    If CpuCmd[K] <> CpuCmdDef[K] Then WriteLn(F, 'Commande', CpuIds[K], '=', CpuCmd[K]);
  WriteLn(F, 'Outils=', BoolStr(ShowTool));
  WriteLn(F, 'Etat=', BoolStr(ShowStatus));
  WriteLn(F, 'Numeros=', BoolStr(ShowLines));
  WriteLn(F, 'Fenetre=', WinPosX, ',', WinPosY, ',', WinPosW, ',', WinPosH);
  WriteLn(F, 'Dossier=', DlgDir);
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then WriteLn(F, 'Recent', K, '=', Recent[K]);
  For K := 1 To ProcN Do
    If (ProcCpu[K] >= 0) And (ProcCpu[K] < NCPU) Then WriteLn(F, 'Proc=', CpuIds[ProcCpu[K]], '|', ProcFile[K]);
  Close(F);
End;

Procedure IniLoad;
Var F : Text; S, Key, V : String; P, N, E, K, C : LongInt; A : Array[0..3] Of LongInt;
Begin
  IniPath := ExeDir + 'ASMDEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'ASMDEV.INI') Then IniPath := WorkDir + 'ASMDEV.INI';
  If Not FileExists(IniPath) Then Exit;
  Assign(F, IniPath);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    Val(V, N, E);
    If E <> 0 Then N := 0;
    If Key = 'PROCESSEUR' Then
    Begin
      C := CpuOfId(V);
      If C >= 0 Then DefCpu := C;
    End
    Else If Key = 'LIMITEINSTRUCTIONS' Then
    Begin
      If (N >= 1000) And (N <= 2000000000) Then OptMaxIns := N;
    End
    Else If Key = 'PAUSE' Then OptPause := N <> 0
    Else If Key = 'PARAMETRES' Then RunParams := V
    Else If Copy(Key, 1, 8) = 'COMMANDE' Then
    Begin
      C := CpuOfId(Copy(Key, 9, 20));
      If (C >= 0) And (V <> '') Then CpuCmd[C] := V;
    End
    Else If Key = 'OUTILS' Then ShowTool := N <> 0
    Else If Key = 'ETAT' Then ShowStatus := N <> 0
    Else If Key = 'NUMEROS' Then ShowLines := N <> 0
    Else If Key = 'DOSSIER' Then DlgDir := V
    Else If Key = 'FENETRE' Then
    Begin
      For K := 0 To 3 Do
      Begin
        P := Pos(',', V);
        If P = 0 Then P := Length(V) + 1;
        Val(Trim(Copy(V, 1, P - 1)), A[K], E);
        If E <> 0 Then A[K] := -1;
        V := Copy(V, P + 1, 255);
      End;
      WinPosX := A[0]; WinPosY := A[1]; WinPosW := A[2]; WinPosH := A[3];
    End
    Else If (Copy(Key, 1, 6) = 'RECENT') And (Length(Key) = 7) Then
    Begin
      K := Ord(Key[7]) - 48;
      If (K >= 1) And (K <= MAXREC) Then Recent[K] := UpStr(V);
    End
    Else If Key = 'PROC' Then
    Begin
      P := Pos('|', V);
      If (P > 1) And (ProcN < MAXPROC) Then
      Begin
        C := CpuOfId(Copy(V, 1, P - 1));
        If C >= 0 Then
        Begin
          Inc(ProcN);
          ProcCpu[ProcN] := C;
          ProcFile[ProcN] := UpStr(Copy(V, P + 1, 255));
        End;
      End;
    End;
  End;
  Close(F);
End;


{ ==================================================================== }
{ Assemblage (assembleur en asynchrone) et execution d'un programme     }
{ ==================================================================== }

Var
  RunKind : LongInt;                   { travail en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun, PendStep : Boolean;
  CompOutN : String;                   { sortie de l'assembleur (ASMDEVOU.TXT) }
  CompOut2N : String;                  { sortie du second programme (ASMDEVO2.TXT) }
  CompNext : String;                   { second programme du gabarit ("A & B") }
  CompHas2 : Boolean;                  { le second programme a tourne }
  CompMissing : String;                { second programme introuvable }
  CompOutF, CompLstF : File;
  CompLstOn : Boolean;                 { sortie standard -> listing (">%L") }
  CompSrc : String;                    { source assemble (chemin d'origine) }
  CompDir : String;                    { repertoire de travail de l'assembleur }
  CompCpu, CompWin : LongInt;
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastCpu, LastLines, LastSize : LongInt;
  LastSrc, LastLst, LastObj, LastBin, LastExe, LastOut, LastCmd, LastBilan, LastAsm : String;

{ --- ligne de commande : ArgBuf = "programme#0arguments#0#0" --- }
Procedure ArgBegin(Prog : String);
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  ArgStart0 := Length(Prog) + 1;
  ArgLen := ArgStart0;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Procedure ArgAdd(S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If ArgLen > ArgStart0 Then S := ' ' + S;
  For K := 1 To Length(S) Do
    If ArgLen < SizeOf(ArgBuf) - 3 Then
    Begin
      ArgBuf[ArgLen] := Ord(S[K]);
      Inc(ArgLen);
    End;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Function ArgText : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := ArgStart0;
  While (K < ArgLen) And (Length(S) < 255) Do
  Begin
    S := S + Chr(ArgBuf[K]);
    Inc(K);
  End;
  ArgText := S;
End;

Function QuoteArg(S : String) : String;
Begin
  If Pos(' ', S) > 0 Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

Procedure SetWait(On : Boolean);
Begin
  If TestMode Then Exit;
  If On Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0))
  Else Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

{ chemin du programme N (N.EXE) : a cote de l'EDI, dans C:\, dans le
  repertoire de travail ou dans un repertoire du PATH ; '' : introuvable }
Function FindTool(N : String) : String;
Var P, D : String; K : LongInt;
Begin
  FindTool := '';
  If Not HasExt(N) Then N := N + '.EXE';
  If Pos('\', N) > 0 Then
  Begin
    If FileExists(N) Then FindTool := UpStr(N);
    Exit;
  End;
  If FileExists(ExeDir + N) Then FindTool := ExeDir + N
  Else If FileExists('C:\' + N) Then FindTool := 'C:\' + N
  Else
  Begin
    P := GetEnv('PATH');
    While P <> '' Do
    Begin
      K := Pos(';', P);
      If K = 0 Then K := Length(P) + 1;
      D := Trim(Copy(P, 1, K - 1));
      Delete(P, 1, K);
      If D = '' Then Continue;
      If D[Length(D)] <> '\' Then D := D + '\';
      If FileExists(D + N) Then
      Begin
        FindTool := UpStr(D) + N;
        Exit;
      End;
    End;
  End;
End;

{ premier mot d'un gabarit (le programme) et le reste }
Procedure SplitCmd(T : String; Var Prog, Rest : String);
Var K : LongInt;
Begin
  T := Trim(T);
  K := Pos(' ', T);
  If K = 0 Then K := Length(T) + 1;
  Prog := Copy(T, 1, K - 1);
  Rest := Trim(Copy(T, K + 1, 255));
End;

{ remplacer les %X du gabarit }
Function ExpandArgs(T, Src, Base : String) : String;
Var R : String; K : LongInt; C : Char;
Begin
  R := '';
  K := 1;
  While K <= Length(T) Do
  Begin
    If (T[K] = '%') And (K < Length(T)) Then
    Begin
      C := UpCase(T[K + 1]);
      Case C Of
        'S' : R := R + QuoteArg(Src);
        'L' : R := R + QuoteArg(Base + '.LIS');
        'O' : R := R + QuoteArg(Base + '.OBJ');
        'B' : R := R + QuoteArg(Base + '.BIN');
        'E' : R := R + QuoteArg(Base + '.EXE');
        'N' : R := R + QuoteArg(Base);
        '%' : R := R + '%';
      Else
        R := R + '%' + T[K + 1];
      End;
      K := K + 2;
    End
    Else
    Begin
      R := R + T[K];
      Inc(K);
    End;
  End;
  ExpandArgs := R;
End;

{ ecrire le texte de la fenetre W dans le fichier N (copie pour
  l'assembleur ; l'etat Modifie ne change pas). Sources UTF-8 : les
  octets que SaveFile ecrirait (encodage du source, lignes non
  modifiees recopiees), sans boite ni changement des origines }
Function WriteDocTo(W : LongInt; N : String) : Boolean;
Var K, Last, Total, Mem, P, C : LongInt; Ok, Utf, Same : Boolean;
Begin
  WriteDocTo := False;
  Utf := Wins[W].Enc <> EN_850;
  Same := (Wins[W].RawMem <> 0) And (Wins[W].OrgUtf = Utf);
  Last := Wins[W].NLines - 1;
  { passe 1 : la taille }
  EmA := 0; EmCap := 0; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then EmPos := 3;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  Total := EmPos;
  Mem := AllocBlock(Total + 16);
  If Mem = 0 Then Exit;
  { passe 2 : les octets }
  EmA := Mem; EmCap := Total + 16; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then
  Begin
    EmB($EF); EmB($BB); EmB($BF);
  End;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  EmA := 0;
  Ok := WOpen(N);
  P := 0;
  While Ok And (P < Total) Do
  Begin
    C := MinI(Total - P, SizeOf(WrBuf));
    MemMove(Mem + P, LongInt(@WrBuf), C);
    WrLen := C;
    If Not WFlush Then Ok := False;
    P := P + C;
  End;
  If Ok Then If Not WClose Then Ok := False;
  Dummy := DosFreeMem(Mem);
  WriteDocTo := Ok;
End;

Procedure CompileDone(Code, Term : LongInt); Forward;
Procedure SimFromBuild; Forward;
Procedure SimStop; Forward;

{ l'assembleur de CPU introuvable : la fenetre Messages le dit }
Procedure NoAssembler(C : LongInt; Prog : String);
Begin
  MsgClear;
  MsgAdd(Acc('L''assembleur ') + UpStr(Prog) + ' (' + CpuName(C) + ') est introuvable.', MK_FAIL, -1, -1, 0);
  MsgAdd(Acc('Cherch^e : ') + ExeDir + ', C:\, puis les r^epertoires du PATH.', MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Ligne de commande (Options, Assembleurs) : ') + CpuCmd[C], MK_INFO, -1, -1, 0);
  StatusMsg := UpStr(Prog) + Acc(' introuvable : voir la fen^xtre Messages');
  PendRun := False;
  ShowMessages;
  Redraw;
End;

{ assembler le source de la fenetre W (enregistre ou copie au besoin) }
{ gabarit "A & B" : A d'abord, puis B si A a reussi }
Procedure SplitChain(T : String; Var First, Next : String);
Var K : LongInt;
Begin
  K := Pos(' & ', T);
  If K > 0 Then
  Begin
    First := Trim(Copy(T, 1, K - 1));
    Next := Trim(Copy(T, K + 3, 255));
  End
  Else
  Begin
    First := Trim(T);
    Next := '';
  End;
End;

{ source 8086 au modele TINY (.MODEL TINY ou ORG 100h) : un .COM, que
  seul LINK /TINY produit }
Function IsTinySrc(W : LongInt) : Boolean;
Var K : LongInt; U, T : String;
Begin
  IsTinySrc := False;
  For K := 0 To MinI(Wins[W].NLines, 400) - 1 Do
  Begin
    U := UpStr(StripCmt(GetLine(W, K)));
    T := Trim(U);
    If ((Copy(T, 1, 6) = '.MODEL') And (Pos('TINY', T) > 0)) Or
       ((Copy(T, 1, 4) = 'ORG ') And (Trim(Copy(T, 5, 255)) = '100H')) Then
    Begin
      IsTinySrc := True;
      Exit;
    End;
  End;
End;

Function CompileStart : Boolean;
Var W, R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
    Prog, Rest, Exe, D, Src, Base, Args, LstN, T : String;
Begin
  CompileStart := False;
  If CompBusy Then
  Begin
    StatusMsg := Acc('L''assembleur travaille d^ej^a (^Echap pour l''arr^xter)...');
    RedrawStatus;
    Exit;
  End;
  W := SrcWin;
  If W < 0 Then
  Begin
    StatusMsg := Acc('Aucun source ^a assembler');
    RedrawStatus;
    Exit;
  End;
  If (Wins[W].FileName = '') Then
  Begin
    { document sans nom : Enregistrer sous, puis la commande reprend }
    If PendRun Then PendCmd := CM_RUN Else PendCmd := CM_COMPILE;
    If PendStep Then PendCmd := CM_STEP;
    If SaveDoc(W) Then ;
    Exit;
  End;
  { enregistrer le source modifie (repertoire en lecture seule : la copie
    de travail suffit, le source garde son nom) }
  If Wins[W].Modified And DirWritable(DirOf(Wins[W].FileName)) Then
    If Not SaveFile(W, Wins[W].FileName) Then Exit;
  CompWin := W;
  CompCpu := Wins[W].Cpu;
  CompSrc := Wins[W].FileName;
  T := CpuCmd[CompCpu];
  If (CompCpu = CPU_8086) And IsTinySrc(W) Then T := CMD_TINY86;
  SplitChain(T, T, CompNext);
  CompHas2 := False; CompMissing := '';
  SplitCmd(T, Prog, Rest);
  Exe := FindTool(Prog);
  If Exe = '' Then
  Begin
    NoAssembler(CompCpu, Prog);
    Exit;
  End;
  { repertoire de travail : celui du source, ou le repertoire de travail
    de l'EDI (copie du source) si celui-ci est en lecture seule }
  D := DirOf(CompSrc);
  Src := NameOf(CompSrc);
  If Wins[W].Modified Or Not DirWritable(D) Then
  Begin
    If Not DirWritable(D) Then D := WorkDir;
    If Not WriteDocTo(W, D + Src) Then
    Begin
      ShowMsg(Acc('Impossible d''^ecrire la copie de travail ') + D + Src + '.', 'Assembler', MB_OK Or MB_ERROR);
      Exit;
    End;
  End;
  CompDir := D;
  DiagDir := D;
  DiagSrc := CompSrc;
  Base := ChangeExt(Src, '');
  { anciens fichiers produits : effaces (un echec ne laisse pas un vieux
    binaire que le simulateur chargerait) }
  LastLst := D + Base + '.LIS'; LastObj := D + Base + '.OBJ'; LastBin := D + Base + '.BIN';
  LastExe := D + Base + '.EXE';
  If Not CanReplace(LastObj) Or Not CanReplace(LastBin) Or Not CanReplace(LastLst) Then ;
  If (CompCpu = CPU_PCODE) And Not CanReplace(D + Base + '.COD') Then ;
  If (CompCpu = CPU_8086) And Not CanReplace(D + Base + '.COM') Then ;
  If NativeCpu(CompCpu) And Not CanReplace(LastExe) Then
  Begin
    ShowMsg(LastExe + Acc(' est utilis^e (programme en cours d''ex^ecution ?).'), 'Assembler', MB_OK Or MB_WARNING);
    Exit;
  End;
  { ">%L" : la sortie standard va dans le listing }
  CompLstOn := Pos('>%L', UpStr(Rest)) > 0;
  If CompLstOn Then
  Begin
    K := Pos('>%L', UpStr(Rest));
    Delete(Rest, K, 3);
  End;
  Args := ExpandArgs(Rest, Src, Base);
  ArgBegin(Exe);
  ArgAdd(Args);
  LastCmd := Prog + ' ' + Args;
  If CompLstOn Then LastCmd := LastCmd + ' >' + Base + '.LIS';
  LastAsm := Exe;
  CompOutN := WorkDir + 'ASMDEVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', 'Assembler', MB_OK Or MB_ERROR);
    Exit;
  End;
  If CompLstOn Then
  Begin
    Assign(CompLstF, LastLst);
    {$I-} Rewrite(CompLstF, 1); {$I+}
    If IOResult <> 0 Then CompLstOn := False;
  End;
  LastKind := RK_COMPILE; LastCpu := CompCpu; LastSrc := CompSrc;
  LastLines := Wins[W].NLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := ''; LastOut := '';
  RunKind := RK_COMPILE;
  CompCancel := False; CompKilled := False;
  GoDir(CompDir);
  { sorties standard et d'erreur de l'assembleur -> fichiers (heritees) }
  PL := @CompOutF;
  H := PL^;
  If CompLstOn Then
  Begin
    PL := @CompLstF;
    Dummy := SetStdHandle(-11, PL^);
  End
  Else Dummy := SetStdHandle(-11, H);
  Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Exe));
  Dummy := SetStdHandle(-11, 0);
  Dummy := SetStdHandle(-12, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    If CompLstOn Then Close(CompLstF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(R) + ').', 'Assembler', MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  SetWait(True);
  StatusMsg := 'Assemblage de ' + Src + ' (' + CpuName(CompCpu) + ') par ' + UpStr(Prog) + '...';
  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawToolbar;
  RedrawStatus;
  CompileStart := True;
End;

{ fenetre de texte en lecture seule deja ouverte sous ce titre ? }
Function FindCaption(C : String) : LongInt;
Var K : LongInt;
Begin
  FindCaption := -1;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = C) Then FindCaption := K;
End;

{ minuterie 7 : l'assembleur a-t-il fini ? (DosWaitChild sans attente) }
Procedure CompilePoll;
Var Res : Array[0..1] Of LongInt; Pid, R : LongInt;
Begin
  If Not CompBusy Then Exit;
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
  If (R = 129) And Not (CompKilled And (KTicks - CompKillT > 3000)) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 7);
  CompBusy := False;
  If R <> 0 Then
  Begin
    Res[0] := 0; Res[1] := -1;
  End;
  CompileDone(Res[1], Res[0]);
End;

Procedure CompileAbort;
Begin
  If Not CompBusy Or CompKilled Then Exit;
  CompCancel := True;
  CompKilled := True;
  CompKillT := KTicks;
  Dummy := DosKillProcess(1, CompPid);
  StatusMsg := Acc('Arr^xt de l''assembleur...');
  RedrawStatus;
End;

Procedure MapListing; Forward;
Procedure RunProgram; Forward;

{ fichier produit le plus utile au simulateur (objet, binaire ou .EXE) }
Function BuiltFile : String;
Begin
  BuiltFile := '';
  If NativeCpu(LastCpu) Then
  Begin
    { 8086 au modele TINY : LINK /TINY ecrit un .COM }
    If (LastCpu = CPU_8086) And Not FileExists(LastExe) And FileExists(ChangeExt(LastExe, '.COM')) Then
      LastExe := ChangeExt(LastExe, '.COM');
    If FileExists(LastExe) Then BuiltFile := LastExe;
    Exit;
  End;
  If (LastCpu = CPU_PCODE) And FileExists(ChangeExt(LastObj, '.COD')) Then BuiltFile := ChangeExt(LastObj, '.COD')
  Else If FileExists(LastObj) And (FileSizeOf(LastObj) > 0) Then BuiltFile := LastObj
  Else If FileExists(LastBin) And (FileSizeOf(LastBin) > 0) Then BuiltFile := LastBin
  Else If FileExists(LastExe) Then BuiltFile := LastExe;
End;

{ gabarit "A & B" : A a reussi, lancer B (par exemple LINK /TINY apres
  MASM) ; sa sortie va dans ASMDEVO2.TXT, lue apres celle de A }
Function CompileChain : Boolean;
Var Prog, Rest, Exe, Base, Args : String; R, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  CompileChain := False;
  SplitCmd(CompNext, Prog, Rest);
  CompNext := '';
  Exe := FindTool(Prog);
  If Exe = '' Then
  Begin
    CompMissing := UpStr(Prog);
    Exit;
  End;
  Close(CompOutF);
  If IOResult <> 0 Then ;
  If CompLstOn Then
  Begin
    Close(CompLstF);
    If IOResult <> 0 Then ;
    CompLstOn := False;
  End;
  Base := ChangeExt(NameOf(CompSrc), '');
  Args := ExpandArgs(Rest, NameOf(CompSrc), Base);
  ArgBegin(Exe);
  ArgAdd(Args);
  LastCmd := LastCmd + ' & ' + Prog + ' ' + Args;
  CompOut2N := WorkDir + 'ASMDEVO2.TXT';
  Assign(CompOutF, CompOut2N);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    { rouvrir la premiere sortie pour que CompileDone la ferme }
    Assign(CompOutF, CompOutN);
    {$I-} Reset(CompOutF, 1); {$I+}
    If IOResult <> 0 Then ;
    CompMissing := UpStr(Prog);
    Exit;
  End;
  CompHas2 := True;
  GoDir(CompDir);
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Exe));
  Dummy := SetStdHandle(-11, 0);
  Dummy := SetStdHandle(-12, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    CompMissing := UpStr(Prog);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  RunKind := RK_COMPILE;
  StatusMsg := UpStr(Prog) + ' : ' + NameOf(CompSrc) + '...';
  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawStatus;
  CompileChain := True;
End;

{ fin de l'assembleur : sa sortie va dans la fenetre Messages }
Procedure CompileDone(Code, Term : LongInt);
Var K, E, Wn : LongInt; S : String; Ok : Boolean;
Begin
  { second programme du gabarit ("MASM %S & LINK /TINY %N;") }
  If (CompNext <> '') And Not CompCancel And (Code = 0) And (Term = 0) Then
    If CompileChain Then Exit;
  CompNext := '';
  LastTime := KTicks - CompT0;
  LastCode := Code;
  RunKind := RK_NONE;
  Close(CompOutF);
  If IOResult <> 0 Then ;
  If CompLstOn Then
  Begin
    Close(CompLstF);
    If IOResult <> 0 Then ;
  End;
  SetWait(False);
  RedrawToolbar;
  MsgClear;
  MsgAdd('Assemblage : ' + NameOf(CompSrc) + ' (' + CpuName(CompCpu) + ') : ' + LastCmd, MK_INFO, -1, -1, 0);
  If CompCancel Then
  Begin
    MsgAdd(Acc('Assemblage interrompu (^Echap).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Assemblage interrompu.';
    PendRun := False; PendStep := False;
    LastOk := False;
    ShowMessages;
    Redraw;
    Exit;
  End;
  If ROpen(CompOutN) Then
  Begin
    While RLine(S) Do
    Begin
      K := AddCompilerLine(S);
      If (K = MK_OK) Or (K = MK_FAIL) Then LastBilan := Trim(S);
    End;
    RClose;
  End;
  If CompHas2 And ROpen(CompOut2N) Then
  Begin
    While RLine(S) Do
    Begin
      K := AddCompilerLine(S);
      If (K = MK_OK) Or (K = MK_FAIL) Then LastBilan := Trim(S);
    End;
    RClose;
  End;
  If CompMissing <> '' Then
    MsgAdd(CompMissing + Acc(' est introuvable ou n''a pas pu ^xtre lanc^e (second programme du gabarit).'),
           MK_FAIL, -1, -1, 0);
  Dummy := MsgCounts(E, Wn);
  If CompMissing <> '' Then Inc(E);
  CompMissing := '';
  LastErrs := E; LastWarns := Wn;
  If Term <> 0 Then
  Begin
    MsgAdd(Acc('L''assembleur s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('L''assembleur s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  LastOut := BuiltFile;
  Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And (LastOut <> '');
  If (Code = 0) And (Term = 0) And (LastErrs = 0) And (LastOut = '') Then
  Begin
    MsgAdd(Acc('L''assembleur a r^eussi mais aucun fichier produit n''a ^et^e trouv^e (') + NameOf(LastObj) + ', ' +
           NameOf(LastBin) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  LastOk := Ok;
  If Ok Then LastSize := FileSizeOf(LastOut);
  If Ok Then
  Begin
    MapListing;
    S := Acc('Assemblage r^eussi : ') + NStr(LastLines) + ' lignes, code de retour ' + IStr(Code) + ', ' +
         SecStr(LastTime) + ' -> ' + NameOf(LastOut) + ' (' + NStr(LastSize) + ' octets)';
    MsgAdd(S, MK_OK, -1, -1, 0);
    StatusMsg := S;
  End
  Else
  Begin
    MsgAdd(Acc('Assemblage ^echou^e : ') + IStr(LastErrs) + ' erreur(s), code de retour ' + IStr(Code) + '.', MK_FAIL,
           -1, -1, 0);
    StatusMsg := Acc('Assemblage ^echou^e : ') + IStr(LastErrs) + Acc(' erreur(s) (Alt+F8 : erreur suivante)');
    PendRun := False; PendStep := False;
  End;
  If (Not Ok) Or (LastWarns > 0) Then
  Begin
    ShowMessages;
    For K := 0 To MsgCount - 1 Do
      If (MsgKind[K] = MK_ERR) And (MsgLine[K] >= 1) Then
      Begin
        MsgSel := K;
        MsgScroll;
        MsgGo(K);
        Break;
      End;
  End
  Else If MsgWin >= 0 Then
  Begin
    Wins[MsgWin].TopL := 0;
    MsgSel := -1;
  End;
  Redraw;
  If (PendRun Or PendStep) And Ok Then
  Begin
    If NativeCpu(CompCpu) Then
    Begin
      PendRun := False; PendStep := False;
      RunProgram;
    End
    Else SimFromBuild;
  End;
  PendRun := False; PendStep := False;
End;

{ faut-il assembler avant d'executer le source W ? }
Function NeedCompile(W : LongInt) : Boolean;
Begin
  NeedCompile := True;
  If (W < 0) Or Not LastOk Or (LastSeq <> EditSeq) Or (LastCpu <> Wins[W].Cpu) Then Exit;
  If LastSrc <> Wins[W].FileName Then Exit;
  If Not FileExists(LastOut) Then Exit;
  NeedCompile := False;
End;

Var RunSes : LongInt;                  { session du programme lance (-1 : aucune) }
    ShieldOk : Boolean;

{ minuterie 8 : la session du programme lance est-elle finie ? }
Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinInvalidateRect(Frame, 0, 1);
  StatusMsg := Acc('Programme termin^e.');
  RedrawStatus;
End;

{ lancer la ligne Line (programme et arguments) dans une nouvelle session
  OS/2 en fenetre ; avec la pause, CMD.EXE execute ASMRUN.CMD (le
  programme, son code de retour, puis PAUSE) }
Procedure RunInSession(Exe, Line, Title : String);
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Cmd, Bat, D : String; BatF : Text;
Begin
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  If OptPause Then
  Begin
    Cmd := GetEnv('COMSPEC');
    If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
    If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'ASMRUN.CMD';
    Assign(BatF, Bat);
    {$I-} Rewrite(BatF); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(BatF, '@ECHO OFF');
      WriteLn(BatF, Line);
      WriteLn(BatF, 'ECHO.');
      WriteLn(BatF, 'ECHO *** ', NameOf(Exe), ' termine ***');
      WriteLn(BatF, 'PAUSE');
      Close(BatF);
      ArgBegin(Cmd);
      ArgAdd('/C ' + Bat);
    End
    Else
    Begin
      ArgBegin(Cmd);
      ArgAdd('/C ' + Line);
    End;
  End
  Else
  Begin
    Cmd := Exe;
    ArgBegin(Exe);
    ArgAdd(Trim(Copy(Line, Length(Exe) + 1, 255)));
  End;
  S := KSes(4, Z(Title), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  GoDir(DirOf(Exe));
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(Rc) + ').', Acc('Ex^ecuter'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + Acc(' (session OS/2 en fen^xtre)');
  RedrawStatus;
End;

{ 80386 : le .EXE Win32 produit par ML dans une fenetre OS/2 }
Procedure RunProgram;
Var Line : String;
Begin
  If Not FileExists(LastExe) Then
  Begin
    ShowMsg(Acc('Aucun programme ^a ex^ecuter : assemblez d''abord (F9).'), Acc('Ex^ecuter'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  Line := LastExe;
  If RunParams <> '' Then Line := Line + ' ' + RunParams;
  RunInSession(LastExe, Line, NameOf(LastExe));
End;

Function MakePrg(N : String; Var P : String) : Boolean; Forward;

{ 68000 : un .PRG/.TOS de l'Atari ST dans l'emulateur ATARIST.EXE (programme
  PM : il ouvre sa fenetre, le bureau GEM puis le programme) }
Procedure RunAtari;
Var Ex, P, F : String; Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  Ex := FindTool('ATARIST');
  If Ex = '' Then
  Begin
    ShowMsg(Acc('L''^emulateur Atari ST (ATARIST.EXE) est introuvable.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  F := '';
  P := ChangeExt(LastOut, '.PRG');
  If FileExists(P) Then F := P;
  If (F = '') And FileExists(ChangeExt(LastOut, '.TOS')) Then F := ChangeExt(LastOut, '.TOS');
  { sinon : un .PRG fait du S-record de ASM68 }
  If (F = '') And (LastCpu = CPU_68K) And FileExists(LastOut) Then
    If Not MakePrg(LastOut, F) Then F := '';
  If F = '' Then
  Begin
    ShowMsg(Acc('Aucun programme .PRG ou .TOS : assemblez d''abord un source 68000 (F9).'), PRODUCT,
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { chemin complet : l'emulateur ne demarre pas dans notre repertoire }
  F := FullPath(F);
  ArgBegin(Ex);
  ArgAdd(QuoteArg(F));
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Ex));
  If Rc <> 0 Then ShowMsg(Acc('Impossible de lancer ') + Ex + ' (erreur ' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR)
  Else
  Begin
    StatusMsg := Acc('Atari ST : ') + NameOf(F);
    RedrawStatus;
  End;
End;


{ ==================================================================== }
{ Simulateurs : memoire, console, chargement du fichier produit         }
{ ==================================================================== }
{ Une seule memoire de 1 Mo (bloc DosAllocMem) sert a tous les
  processeurs ; chaque coeur masque l'adresse a sa largeur (64 Ko pour
  les 8 et 16 bits, 1 Mo pour le 68000 et l'ARM : au-dela, une lecture
  rend 0 et une ecriture est perdue). Les coeurs n'ecrivent l'ecran que
  par ConOut et ne lisent le clavier que par ConIn (file InQ remplie par
  les touches tapees dans la fenetre Execution) ; quand la file est vide
  et qu'un programme doit lire, le coeur remet son PC sur l'instruction
  et appelle SimWaitInput : l'etat passe a SS_INPUT et la minuterie
  reprend des qu'une touche arrive. }

Const
  SIMMEM = $100000;
  MAXMAP = 8000;                       { lignes de source associees a une adresse }

Type
  TSimBytes = Array[0..SIMMEM + 15] Of Byte;
  PSimBytes = ^TSimBytes;

Var
  SMem : PSimBytes;
  SimCpu, SimState, SimIns, SimExit : LongInt;
  SimMsg, SimFile, SimFmt : String;
  SimEntry, SimLo, SimHi, SimSize : LongInt;
  SimLoaded : Boolean;
  SimBusy : Boolean;                   { minuterie 9 active }
  SimStopAt : LongInt;                 { adresse de retour du pas principal / jusqu'au curseur (-1) }
  SimStopSP : LongInt;
  MemView : LongInt;                   { adresse du vidage de memoire }
  { points d'arret : lignes du source (>= 0) ou adresses (BrkLn = -1) }
  BrkAdr, BrkLn : Array[1..MAXBRK] Of LongInt;
  NBrk : LongInt;
  BrkFile : String;                    { source des points d'arret par ligne }
  { correspondance ligne du source <-> adresse (lue dans le listing) }
  MapAdr : Array[0..MAXMAP] Of LongInt;   { adresse de la ligne (-1 : aucune) }
  MapN : LongInt;
  MapSrc : String;
  { console }
  ConL : Array[0..CONLINES - 1] Of String[CONW];
  ConN : LongInt;                      { lignes completes gardees (tampon circulaire) }
  ConCur : String[CONW];               { ligne en cours }
  ConTop : LongInt;                    { defilement de la console (0 = bas) }
  ConChars : LongInt;
  InQ : Array[0..255] Of Byte;
  InH, InT : LongInt;
  InEcho : Boolean;
  RunStart : LongInt;
  LastRunPC : LongInt;

Function HexN(V, N : LongInt) : String;
Const D : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := D[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexN := S;
End;

Function H2(V : LongInt) : String; Begin H2 := HexN(V, 2); End;
Function H4(V : LongInt) : String; Begin H4 := HexN(V, 4); End;
Function H8(V : LongInt) : String; Begin H8 := HexN(V, 8); End;

{ chiffres d'une adresse du processeur courant }
Function AdrDigits : LongInt;
Begin
  Case SimCpu Of
    CPU_68K : AdrDigits := 6;
    CPU_ARM : AdrDigits := 8;
  Else
    AdrDigits := 4;
  End;
End;

Function HA(V : LongInt) : String;
Begin
  HA := HexN(V, AdrDigits);
End;

Function SimAlloc : Boolean;
Begin
  If SMem = Nil Then
    If DosAllocMem(LongInt(@SMem), SIMMEM + 16, $13) <> 0 Then SMem := Nil;
  SimAlloc := SMem <> Nil;
End;

{ --- acces bruts (sans entree-sortie), adresse sur 20 bits --- }
Function MB(A : LongInt) : LongInt;
Begin
  MB := SMem^[A And (SIMMEM - 1)];
End;

Procedure MBw(A, V : LongInt);
Begin
  SMem^[A And (SIMMEM - 1)] := V And $FF;
End;

{ --- console --- }
Procedure ConNewLine;
Begin
  ConL[ConN Mod CONLINES] := ConCur;
  Inc(ConN);
  ConCur := '';
End;

Procedure ConClear;
Begin
  ConN := 0;
  ConCur := '';
  ConTop := 0;
  ConChars := 0;
End;

Procedure ConOut(C : LongInt);
Begin
  C := C And $FF;
  Inc(ConChars);
  Case C Of
    10 : ConNewLine;
    13 : ;
    8 : If ConCur <> '' Then Delete(ConCur, Length(ConCur), 1);
    9 : Repeat
          If Length(ConCur) >= CONW Then ConNewLine;
          ConCur := ConCur + ' ';
        Until (Length(ConCur) Mod 8) = 0;
    7, 0 : ;
    12 : ConClear;
  Else
    If Length(ConCur) >= CONW Then ConNewLine;
    If C < 32 Then ConCur := ConCur + '.' Else ConCur := ConCur + Chr(C);
  End;
  If TestMode Then
  Begin
    If C = 10 Then Log('  [console] ' + ConL[(ConN - 1) Mod CONLINES]);
  End;
End;

Procedure ConStr(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ConOut(Ord(S[K]));
End;

{ texte de la ligne K de la console (0 = la plus ancienne gardee) }
Function ConLine(K : LongInt) : String;
Var First : LongInt;
Begin
  First := MaxI(0, ConN - CONLINES);
  If First + K < ConN Then ConLine := ConL[(First + K) Mod CONLINES]
  Else ConLine := ConCur;
End;

Function ConCount : LongInt;
Begin
  ConCount := MinI(ConN, CONLINES) + 1;
End;

Function InAvail : Boolean;
Begin
  InAvail := InH <> InT;
End;

{ touche suivante (-1 : aucune) ; l'echo suit le modele CP/M (le
  programme l'affiche lui-meme sauf pour les lectures en ligne) }
Function ConIn : LongInt;
Begin
  If InH = InT Then ConIn := -1
  Else
  Begin
    ConIn := InQ[InH];
    InH := (InH + 1) And 255;
  End;
End;

Function InPeek : LongInt;
Begin
  If InH = InT Then InPeek := -1 Else InPeek := InQ[InH];
End;

Procedure InPut(C : LongInt);
Begin
  If ((InT + 1) And 255) = InH Then Exit;
  InQ[InT] := C And $FF;
  InT := (InT + 1) And 255;
End;

{ la file contient-elle une ligne complete (CR) ? }
Function InHasLine : Boolean;
Var K : LongInt;
Begin
  InHasLine := False;
  K := InH;
  While K <> InT Do
  Begin
    If (InQ[K] = 13) Or (InQ[K] = 10) Then
    Begin
      InHasLine := True;
      Exit;
    End;
    K := (K + 1) And 255;
  End;
End;

{ --- arrets demandes par les coeurs --- }
Procedure SimHalt(S : String);
Begin
  If SimState <> SS_ERROR Then
  Begin
    SimState := SS_HALT;
    SimMsg := S;
  End;
End;

Procedure SimError(S : String);
Begin
  SimState := SS_ERROR;
  SimMsg := S;
End;

Procedure SimWaitInput;
Begin
  SimState := SS_INPUT;
  SimMsg := Acc('attend une entr^ee au clavier');
End;

{ --- chargement du fichier produit --- }

Var LdF : File; LdBuf : Array[0..4095] Of Byte; LdN, LdP : LongInt; LdEof : Boolean;

Function LdOpen(N : String) : Boolean;
Begin
  Assign(LdF, N);
  {$I-} Reset(LdF, 1); {$I+}
  LdOpen := IOResult = 0;
  LdN := 0; LdP := 0; LdEof := False;
End;

Function LdByte : LongInt;
Var R : LongInt;
Begin
  If LdP >= LdN Then
  Begin
    R := 0;
    If Not LdEof Then
    Begin
      {$I-} BlockRead(LdF, LdBuf, SizeOf(LdBuf), R); {$I+}
      If IOResult <> 0 Then R := 0;
    End;
    LdN := R; LdP := 0;
    If R <= 0 Then
    Begin
      LdEof := True;
      LdByte := -1;
      Exit;
    End;
  End;
  LdByte := LdBuf[LdP];
  Inc(LdP);
End;

Function LdLine(Var S : String) : Boolean;
Var C : LongInt;
Begin
  S := '';
  C := LdByte;
  If C < 0 Then
  Begin
    LdLine := False;
    Exit;
  End;
  While (C >= 0) And (C <> 10) Do
  Begin
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
    C := LdByte;
  End;
  LdLine := True;
End;

Procedure LdClose;
Begin
  Close(LdF);
  If IOResult <> 0 Then ;
End;

Function HexVal(S : String; Var V : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  HexVal := False;
  V := 0;
  If (S = '') Or (Length(S) > 8) Then Exit;
  For K := 1 To Length(S) Do
  Begin
    Case UpCase(S[K]) Of
      '0'..'9' : D := Ord(S[K]) - 48;
      'A'..'F' : D := Ord(UpCase(S[K])) - 55;
    Else
      Exit;
    End;
    V := (V Shl 4) Or D;
  End;
  HexVal := True;
End;

Procedure LdMark(A : LongInt);
Begin
  If A < SimLo Then SimLo := A;
  If A > SimHi Then SimHi := A;
  Inc(SimSize);
End;

{ S-records (S1/S2/S3 donnees, S7/S8/S9 entree) }
Function LoadSRec(N : String) : Boolean;
Var S : String; T, Cnt, A, AL, K, V : LongInt;
Begin
  LoadSRec := False;
  If Not LdOpen(N) Then Exit;
  While LdLine(S) Do
  Begin
    S := Trim(S);
    If (Length(S) < 4) Or (UpCase(S[1]) <> 'S') Then Continue;
    T := Ord(S[2]) - 48;
    If Not HexVal(Copy(S, 3, 2), Cnt) Then Continue;
    Case T Of
      1, 9 : AL := 2;
      2, 8 : AL := 3;
      3, 7 : AL := 4;
    Else
      Continue;
    End;
    If Not HexVal(Copy(S, 5, AL * 2), A) Then Continue;
    If T <= 3 Then
      For K := 0 To Cnt - AL - 2 Do
        If HexVal(Copy(S, 5 + AL * 2 + K * 2, 2), V) Then
        Begin
          MBw(A + K, V);
          LdMark(A + K);
        End;
    If T >= 7 Then SimEntry := A;
  End;
  LdClose;
  LoadSRec := SimSize > 0;
End;

{ Intel HEX }
Function LoadIHex(N : String) : Boolean;
Var S : String; Cnt, A, T, K, V, Base : LongInt;
Begin
  LoadIHex := False;
  If Not LdOpen(N) Then Exit;
  Base := 0;
  While LdLine(S) Do
  Begin
    S := Trim(S);
    If (Length(S) < 11) Or (S[1] <> ':') Then Continue;
    If Not HexVal(Copy(S, 2, 2), Cnt) Or Not HexVal(Copy(S, 4, 4), A) Or Not HexVal(Copy(S, 8, 2), T) Then Continue;
    Case T Of
      0 : For K := 0 To Cnt - 1 Do
            If HexVal(Copy(S, 10 + K * 2, 2), V) Then
            Begin
              MBw(Base + A + K, V);
              LdMark(Base + A + K);
            End;
      2 : If HexVal(Copy(S, 10, 4), V) Then Base := V Shl 4;
      4 : If HexVal(Copy(S, 10, 4), V) Then Base := V Shl 16;
      3, 5 : If HexVal(Copy(S, 10, 8), V) Then SimEntry := V;
    End;
  End;
  LdClose;
  LoadIHex := SimSize > 0;
End;

{ objet texte de DEV-COOLS : ":AAAA" (adresse), un octet hexadecimal par
  ligne, "$AAAA" (adresse de depart) }
Function LoadDevObj(N : String) : Boolean;
Var S : String; A, V, Bad : LongInt;
Begin
  LoadDevObj := False;
  If Not LdOpen(N) Then Exit;
  A := 0;
  Bad := 0;
  While LdLine(S) Do
  Begin
    S := Trim(S);
    If S = '' Then Continue;
    If S[1] = ':' Then
    Begin
      If HexVal(Copy(S, 2, 8), V) Then A := V;
    End
    Else If S[1] = '$' Then
    Begin
      If HexVal(Copy(S, 2, 8), V) Then SimEntry := V;
    End
    Else If HexVal(S, V) And (Length(S) = 2) Then
    Begin
      MBw(A, V);
      LdMark(A);
      Inc(A);
    End
    Else Inc(Bad);
  End;
  LdClose;
  { une ligne qui n'est ni une adresse ni un octet : objet abime }
  If Bad > 0 Then
  Begin
    SimMsg := 'objet DEV-COOLS illisible (' + IStr(Bad) + ' ligne(s) invalide(s)) : ' + NameOf(N);
    Exit;
  End;
  LoadDevObj := SimSize > 0;
End;

{ binaire brut place en Org }
Function LoadRaw(N : String; Org : LongInt) : Boolean;
Var C, A : LongInt;
Begin
  LoadRaw := False;
  If Not LdOpen(N) Then Exit;
  A := Org;
  C := LdByte;
  While (C >= 0) And (A < SIMMEM) Do
  Begin
    MBw(A, C);
    LdMark(A);
    Inc(A);
    C := LdByte;
  End;
  LdClose;
  LoadRaw := SimSize > 0;
End;

Function LE16(A : LongInt) : LongInt; Begin LE16 := MB(A) Or (MB(A + 1) Shl 8); End;
Function LE32(A : LongInt) : LongInt; Begin LE32 := LE16(A) Or (LE16(A + 2) Shl 16); End;

{ ELF32 petit-boutiste : segments PT_LOAD (lus dans une zone tampon en
  haut de la memoire, puis recopies a leur adresse) }
Function LoadElf(N : String) : Boolean;
Const TMP = $C0000;
Var C, A, K, Ph, PhN, PhSz, Off, VA, FSz, MSz, J : LongInt;
Begin
  LoadElf := False;
  If Not LdOpen(N) Then Exit;
  A := TMP;
  C := LdByte;
  While (C >= 0) And (A < SIMMEM) Do
  Begin
    MBw(A, C);
    Inc(A);
    C := LdByte;
  End;
  LdClose;
  SimEntry := LE32(TMP + 24);
  Ph := LE32(TMP + 28);
  PhSz := LE16(TMP + 42);
  PhN := LE16(TMP + 44);
  For K := 0 To PhN - 1 Do
  Begin
    J := TMP + Ph + K * PhSz;
    If LE32(J) <> 1 Then Continue;
    Off := LE32(J + 4); VA := LE32(J + 8); FSz := LE32(J + 16); MSz := LE32(J + 20);
    If (VA < 0) Or (VA + MSz > TMP) Then Continue;
    For J := 0 To MSz - 1 Do
    Begin
      If J < FSz Then MBw(VA + J, MB(TMP + Off + J)) Else MBw(VA + J, 0);
      LdMark(VA + J);
    End;
  End;
  For J := TMP To SIMMEM - 1 Do SMem^[J] := 0;
  LoadElf := SimSize > 0;
End;

{ la ligne du listing produit-elle du code ? (adresse et au moins un
  octet en hexadecimal avant le texte du source) }
Function LstAddr(S : String; Var A : LongInt) : Boolean;
Var K, J, N : LongInt; W : String;
Begin
  LstAddr := False;
  N := 0;
  K := 1;
  A := -1;
  While (K <= Length(S)) And (N < 4) Do
  Begin
    While (K <= Length(S)) And ((S[K] = ' ') Or (S[K] = #9)) Do Inc(K);
    J := K;
    While (J <= Length(S)) And (S[J] <> ' ') And (S[J] <> #9) Do Inc(J);
    W := Copy(S, K, J - K);
    If W = '' Then Exit;
    If (Length(W) >= 4) And (Length(W) <= 8) And HexVal(W, A) Then
    Begin
      { l'adresse doit etre suivie d'octets hexadecimaux }
      K := J;
      While (K <= Length(S)) And ((S[K] = ' ') Or (S[K] = #9)) Do Inc(K);
      J := K;
      While (J <= Length(S)) And (S[J] <> ' ') And (S[J] <> #9) Do Inc(J);
      W := Copy(S, K, J - K);
      If (Length(W) >= 2) And (Length(W) <= 8) And ((Length(W) And 1) = 0) And HexVal(W, J) Then LstAddr := True;
      Exit;
    End;
    { numero de ligne decimal : on passe }
    If Not ((W[1] >= '0') And (W[1] <= '9')) Then Exit;
    K := J;
    Inc(N);
  End;
End;

{ origine d'un binaire brut : premiere adresse du listing (si connu) }
Function ListingOrg(N : String) : LongInt;
Var S : String; V, Cnt : LongInt;
Begin
  ListingOrg := -1;
  If Not FileExists(N) Or Not LdOpen(N) Then Exit;
  Cnt := 0;
  While LdLine(S) And (Cnt < 2000) Do
  Begin
    Inc(Cnt);
    If LstAddr(S, V) Then
    Begin
      ListingOrg := V;
      Break;
    End;
  End;
  LdClose;
End;

Procedure SimClearMem;
Var K : LongInt;
Begin
  For K := 0 To SIMMEM + 15 Do SMem^[K] := 0;
End;

{ charge N pour le processeur Cpu ; rend False avec SimMsg en cas d'echec }
Function LoadImage(N : String; Cpu : LongInt; Lst : String) : Boolean;
Var B0, B1, B2, B3, Org : LongInt; Ok : Boolean;
Begin
  LoadImage := False;
  If Not SimAlloc Then
  Begin
    SimMsg := Acc('m^emoire insuffisante pour le simulateur');
    Exit;
  End;
  SimClearMem;
  SimLo := SIMMEM; SimHi := -1; SimSize := 0; SimEntry := -1;
  If Not LdOpen(N) Then
  Begin
    SimMsg := 'fichier introuvable : ' + N;
    Exit;
  End;
  B0 := LdByte; B1 := LdByte; B2 := LdByte; B3 := LdByte;
  LdClose;
  Ok := False;
  If (B0 = Ord('S')) And (B1 >= Ord('0')) And (B1 <= Ord('9')) And (Cpu <> CPU_PCODE) Then
  Begin
    SimFmt := 'S-records';
    Ok := LoadSRec(N);
  End
  Else If (B0 = $7F) And (B1 = Ord('E')) And (B2 = Ord('L')) And (B3 = Ord('F')) Then
  Begin
    SimFmt := 'ELF32';
    Ok := LoadElf(N);
  End
  Else If (B0 = Ord('M')) And (B1 = Ord('Z')) Then
  Begin
    SimMsg := Acc('programme MZ/PE : utilisez Ex^ecuter (fen^xtre OS/2)');
    Exit;
  End
  Else If (B0 = Ord(':')) And (Cpu <> CPU_PCODE) And (HexVal(Chr(B1) + Chr(B2), Org) Or (B1 = 13) Or (B1 = 10)) Then
  Begin
    { Intel HEX (":10...") ou objet DEV-COOLS (":0100" sur sa ligne) }
    If (B3 = 13) Or (B3 = 10) Or (B3 = Ord('0')) Or (B3 >= Ord('0')) Then
    Begin
      LdOpen(N);
      Ok := LdLine(SimFmt);
      LdClose;
      If Length(Trim(SimFmt)) <= 9 Then
      Begin
        SimFmt := 'objet DEV-COOLS';
        Ok := LoadDevObj(N);
        { objet illisible : le binaire produit avec lui (-B), a l'origine du listing }
        If Not Ok And FileExists(ChangeExt(N, '.BIN')) Then
        Begin
          SimClearMem;
          SimLo := SIMMEM; SimHi := -1; SimSize := 0; SimEntry := -1;
          N := ChangeExt(N, '.BIN');
          SimFmt := 'binaire (objet illisible)';
          Org := ListingOrg(Lst);
          If Org < 0 Then Org := CpuOrg[Cpu];
          Ok := LoadRaw(N, Org);
        End;
      End
      Else
      Begin
        SimFmt := 'Intel HEX';
        Ok := LoadIHex(N);
      End;
    End;
  End
  Else If (B0 = $87) And (B1 = $CD) And (Cpu = CPU_6809) Then
  Begin
    SimFmt := 'module OS-9';
    Ok := LoadRaw(N, $2000);
    SimEntry := $2000 + ((MB($2009) Shl 8) Or MB($200A));
  End
  Else
  Begin
    SimFmt := 'binaire';
    Org := ListingOrg(Lst);
    If (Org < 0) Or (Cpu = CPU_PCODE) Then Org := CpuOrg[Cpu];
    If Cpu = CPU_PCODE Then Org := 0;
    Ok := LoadRaw(N, Org);
  End;
  If Not Ok Then
  Begin
    SimMsg := 'fichier vide ou illisible : ' + N;
    Exit;
  End;
  SimFile := N;
  LoadImage := True;
End;

{ --- correspondance des lignes du source et des adresses ---
  Chaque ligne du listing qui se termine par le texte d'une ligne du
  source (lue dans l'ordre) donne l'adresse de cette ligne : premier mot
  hexadecimal de 4 a 8 chiffres apres un numero de ligne eventuel. Les
  lignes sans code (commentaires, EQU) ne recoivent pas d'adresse. }
Procedure MapClear;
Var K : LongInt;
Begin
  For K := 0 To MAXMAP Do MapAdr[K] := -1;
  MapN := 0;
  MapSrc := '';
End;

Procedure MapListing;
Var W, L, K, A, Lim : LongInt; S, T : String;
Begin
  MapClear;
  W := CompWin;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If Not FileExists(LastLst) Then Exit;
  If Not LdOpen(LastLst) Then Exit;
  MapSrc := Wins[W].FileName;
  MapN := MinI(Wins[W].NLines, MAXMAP);
  L := 0;
  Lim := 0;
  While LdLine(S) And (L < MapN) And (Lim < 60000) Do
  Begin
    Inc(Lim);
    If Not LstAddr(S, A) Then Continue;
    { la ligne du source qui termine cette ligne du listing (cherchee a
      partir de la derniere trouvee) }
    S := TrimR(S);
    For K := L To MinI(MapN - 1, L + 200) Do
    Begin
      T := Trim(GetLine(W, K));
      If (T <> '') And (Length(S) >= Length(T)) And (Copy(S, Length(S) - Length(T) + 1, 255) = T) Then
      Begin
        If MapAdr[K] < 0 Then MapAdr[K] := A;
        L := K + 1;
        Break;
      End;
    End;
  End;
  LdClose;
End;

{ ligne du source a l'adresse A (-1 : inconnue) }
Function LineOfAdr(A : LongInt) : LongInt;
Var K : LongInt;
Begin
  LineOfAdr := -1;
  For K := 0 To MapN - 1 Do
    If MapAdr[K] = A Then
    Begin
      LineOfAdr := K;
      Exit;
    End;
End;

Function MapOk : Boolean;
Var K : LongInt;
Begin
  MapOk := False;
  For K := 0 To MapN - 1 Do
    If MapAdr[K] >= 0 Then
    Begin
      MapOk := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Coeur Zilog Z80 (et Intel 8080) avec un BDOS CP/M minimal            }
{ ==================================================================== }
{ Ecrit pour Assembler Developer (le depot n'avait pas de Z80). Le
  decodage suit la decomposition classique de l'octet d'operation en
  champs x (bits 7-6), y (5-3), z (2-0), p (5-4), q (3). Les prefixes
  DD et FD remplacent HL par IX ou IY (et H, L par IXH, IXL...), CB
  donne les rotations et les bits, ED les instructions etendues. Les
  indicateurs S Z H P/V N C sont calcules exactement ; les bits 3 et 5
  copient le resultat. En mode 8080 (Z8080) : les codes 08h, 10h, 18h,
  20h, 28h, 30h, 38h sont des NOP, D9h est RET, CBh est JMP, DDh, EDh
  et FDh sont CALL, et P/V donne toujours la parite.
  CP/M : la memoire 0000h-00FFh est la page zero (0005h : JP vers le
  BDOS en FE00h, 0006h : haut de la memoire) ; quand le PC atteint
  0005h, la fonction C du BDOS est executee puis RET ; le PC a 0000h
  termine le programme (JP 0, RET de la pile initiale). }

Const
  ZFC = 1; ZFN = 2; ZFP = 4; ZF3 = 8; ZFH = 16; ZF5 = 32; ZFZ = 64; ZFS = 128;

Var
  ZA, ZF, ZB, ZC, ZD, ZE, ZH, ZL : LongInt;
  ZA2, ZF2, ZB2, ZC2, ZD2, ZE2, ZH2, ZL2 : LongInt;
  ZIX, ZIY, ZSP, ZPC, ZI, ZR, ZIFF, ZIM : LongInt;
  Z8080 : Boolean;
  ZXY : LongInt;                       { prefixe : 0 HL, 1 IX, 2 IY }
  ZEA : LongInt;                       { adresse de (HL), (IX+d), (IY+d) }
  ZOp0 : LongInt;                      { PC au debut de l'instruction }
  ZPar : Array[0..255] Of Byte;        { 1 : parite paire }
  ZParOk : Boolean;

Function ZRd(A : LongInt) : LongInt;
Begin
  ZRd := SMem^[A And $FFFF];
End;

Procedure ZWr(A, V : LongInt);
Begin
  SMem^[A And $FFFF] := V And $FF;
End;

Function ZRdW(A : LongInt) : LongInt;
Begin
  ZRdW := ZRd(A) Or (ZRd(A + 1) Shl 8);
End;

Procedure ZWrW(A, V : LongInt);
Begin
  ZWr(A, V);
  ZWr(A + 1, V Shr 8);
End;

Function ZFetch : LongInt;
Begin
  ZFetch := ZRd(ZPC);
  ZPC := (ZPC + 1) And $FFFF;
End;

Function ZFetchW : LongInt;
Var L : LongInt;
Begin
  L := ZFetch;
  ZFetchW := L Or (ZFetch Shl 8);
End;

Procedure ZPush(V : LongInt);
Begin
  ZSP := (ZSP - 2) And $FFFF;
  ZWrW(ZSP, V);
End;

Function ZPop : LongInt;
Begin
  ZPop := ZRdW(ZSP);
  ZSP := (ZSP + 2) And $FFFF;
End;

Function SZP(V : LongInt) : LongInt;
Var F : LongInt;
Begin
  V := V And $FF;
  F := V And (ZFS Or ZF3 Or ZF5);
  If V = 0 Then F := F Or ZFZ;
  If ZPar[V] <> 0 Then F := F Or ZFP;
  SZP := F;
End;

Function ZHL : LongInt;
Begin
  Case ZXY Of
    1 : ZHL := ZIX;
    2 : ZHL := ZIY;
  Else
    ZHL := (ZH Shl 8) Or ZL;
  End;
End;

Procedure ZSetHL(V : LongInt);
Begin
  V := V And $FFFF;
  Case ZXY Of
    1 : ZIX := V;
    2 : ZIY := V;
  Else
    Begin
      ZH := V Shr 8;
      ZL := V And $FF;
    End;
  End;
End;

{ paires rp : 0 BC, 1 DE, 2 HL, 3 SP ; rp2 : 3 AF }
Function ZGetRP(P : LongInt; Af : Boolean) : LongInt;
Begin
  Case P Of
    0 : ZGetRP := (ZB Shl 8) Or ZC;
    1 : ZGetRP := (ZD Shl 8) Or ZE;
    2 : ZGetRP := ZHL;
  Else
    If Af Then ZGetRP := (ZA Shl 8) Or ZF Else ZGetRP := ZSP;
  End;
End;

Procedure ZSetRP(P, V : LongInt; Af : Boolean);
Begin
  V := V And $FFFF;
  Case P Of
    0 : Begin ZB := V Shr 8; ZC := V And $FF; End;
    1 : Begin ZD := V Shr 8; ZE := V And $FF; End;
    2 : ZSetHL(V);
  Else
    If Af Then
    Begin
      ZA := V Shr 8;
      ZF := V And $FF;
    End
    Else ZSP := V;
  End;
End;

{ adresse de (HL) / (IX+d) : le deplacement est lu ici }
Procedure ZCalcEA;
Var D : LongInt;
Begin
  If ZXY = 0 Then ZEA := (ZH Shl 8) Or ZL
  Else
  Begin
    D := ZFetch;
    If D >= 128 Then D := D - 256;
    ZEA := (ZHL + D) And $FFFF;
  End;
End;

{ registre r : 0 B, 1 C, 2 D, 3 E, 4 H, 5 L, 6 (HL), 7 A ; Xy : H et L
  remplaces par IXH/IXL (faux quand (IX+d) est aussi dans l'instruction) }
Function ZGetR(R : LongInt; Xy : Boolean) : LongInt;
Begin
  Case R Of
    0 : ZGetR := ZB;
    1 : ZGetR := ZC;
    2 : ZGetR := ZD;
    3 : ZGetR := ZE;
    4 : If Xy And (ZXY = 1) Then ZGetR := ZIX Shr 8 Else If Xy And (ZXY = 2) Then ZGetR := ZIY Shr 8 Else ZGetR := ZH;
    5 : If Xy And (ZXY = 1) Then ZGetR := ZIX And $FF Else If Xy And (ZXY = 2) Then ZGetR := ZIY And $FF Else ZGetR := ZL;
    6 : ZGetR := ZRd(ZEA);
  Else
    ZGetR := ZA;
  End;
End;

Procedure ZSetR(R, V : LongInt; Xy : Boolean);
Begin
  V := V And $FF;
  Case R Of
    0 : ZB := V;
    1 : ZC := V;
    2 : ZD := V;
    3 : ZE := V;
    4 : If Xy And (ZXY = 1) Then ZIX := (ZIX And $FF) Or (V Shl 8)
        Else If Xy And (ZXY = 2) Then ZIY := (ZIY And $FF) Or (V Shl 8) Else ZH := V;
    5 : If Xy And (ZXY = 1) Then ZIX := (ZIX And $FF00) Or V
        Else If Xy And (ZXY = 2) Then ZIY := (ZIY And $FF00) Or V Else ZL := V;
    6 : ZWr(ZEA, V);
  Else
    ZA := V;
  End;
End;

Function ZCond(Y : LongInt) : Boolean;
Begin
  Case Y Of
    0 : ZCond := (ZF And ZFZ) = 0;
    1 : ZCond := (ZF And ZFZ) <> 0;
    2 : ZCond := (ZF And ZFC) = 0;
    3 : ZCond := (ZF And ZFC) <> 0;
    4 : ZCond := (ZF And ZFP) = 0;
    5 : ZCond := (ZF And ZFP) <> 0;
    6 : ZCond := (ZF And ZFS) = 0;
  Else
    ZCond := (ZF And ZFS) <> 0;
  End;
End;

{ operations de l'UAL : 0 ADD 1 ADC 2 SUB 3 SBC 4 AND 5 XOR 6 OR 7 CP }
Procedure ZAlu(Op, V : LongInt);
Var R, C, F : LongInt;
Begin
  V := V And $FF;
  Case Op Of
    0, 1 :
      Begin
        If (Op = 1) And ((ZF And ZFC) <> 0) Then C := 1 Else C := 0;
        R := ZA + V + C;
        F := (R And (ZFS Or ZF3 Or ZF5));
        If (R And $FF) = 0 Then F := F Or ZFZ;
        If R > $FF Then F := F Or ZFC;
        If ((ZA And 15) + (V And 15) + C) > 15 Then F := F Or ZFH;
        If Z8080 Then
        Begin
          If ZPar[R And $FF] <> 0 Then F := F Or ZFP;
        End
        Else If (((ZA Xor V) And $80) = 0) And (((ZA Xor R) And $80) <> 0) Then F := F Or ZFP;
        ZA := R And $FF;
        ZF := F;
      End;
    2, 3, 7 :
      Begin
        If (Op = 3) And ((ZF And ZFC) <> 0) Then C := 1 Else C := 0;
        R := ZA - V - C;
        F := (R And ZFS) Or ZFN;
        If Op = 7 Then F := F Or (V And (ZF3 Or ZF5)) Else F := F Or (R And (ZF3 Or ZF5));
        If (R And $FF) = 0 Then F := F Or ZFZ;
        If R < 0 Then F := F Or ZFC;
        If ((ZA And 15) - (V And 15) - C) < 0 Then F := F Or ZFH;
        If Z8080 Then
        Begin
          If ZPar[R And $FF] <> 0 Then F := F Or ZFP;
        End
        Else If (((ZA Xor V) And $80) <> 0) And (((ZA Xor R) And $80) <> 0) Then F := F Or ZFP;
        If Op <> 7 Then ZA := R And $FF;
        ZF := F;
      End;
    4 : Begin ZA := ZA And V; ZF := SZP(ZA) Or ZFH; End;
    5 : Begin ZA := ZA Xor V; ZF := SZP(ZA); End;
    6 : Begin ZA := ZA Or V; ZF := SZP(ZA); End;
  End;
End;

Function ZInc8(V : LongInt) : LongInt;
Var R, F : LongInt;
Begin
  R := (V + 1) And $FF;
  F := (ZF And ZFC) Or (R And (ZFS Or ZF3 Or ZF5));
  If R = 0 Then F := F Or ZFZ;
  If (R And 15) = 0 Then F := F Or ZFH;
  If Z8080 Then
  Begin
    If ZPar[R] <> 0 Then F := F Or ZFP;
  End
  Else If R = $80 Then F := F Or ZFP;
  ZF := F;
  ZInc8 := R;
End;

Function ZDec8(V : LongInt) : LongInt;
Var R, F : LongInt;
Begin
  R := (V - 1) And $FF;
  F := (ZF And ZFC) Or ZFN Or (R And (ZFS Or ZF3 Or ZF5));
  If R = 0 Then F := F Or ZFZ;
  If (R And 15) = 15 Then F := F Or ZFH;
  If Z8080 Then
  Begin
    If ZPar[R] <> 0 Then F := F Or ZFP;
  End
  Else If R = $7F Then F := F Or ZFP;
  ZF := F;
  ZDec8 := R;
End;

{ rotations et decalages du prefixe CB : 0 RLC 1 RRC 2 RL 3 RR 4 SLA
  5 SRA 6 SLL 7 SRL }
Function ZRot(Op, V : LongInt) : LongInt;
Var C, R : LongInt;
Begin
  C := 0;
  Case Op Of
    0 : Begin C := V Shr 7; R := ((V Shl 1) Or C) And $FF; End;
    1 : Begin C := V And 1; R := (V Shr 1) Or (C Shl 7); End;
    2 : Begin C := V Shr 7; R := ((V Shl 1) Or (ZF And ZFC)) And $FF; End;
    3 : Begin C := V And 1; R := (V Shr 1) Or ((ZF And ZFC) Shl 7); End;
    4 : Begin C := V Shr 7; R := (V Shl 1) And $FF; End;
    5 : Begin C := V And 1; R := (V Shr 1) Or (V And $80); End;
    6 : Begin C := V Shr 7; R := ((V Shl 1) Or 1) And $FF; End;
  Else
    Begin C := V And 1; R := V Shr 1; End;
  End;
  ZF := SZP(R) Or C;
  ZRot := R;
End;

Function ZAdd16(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := A + B;
  ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or ((R Shr 8) And (ZF3 Or ZF5));
  If R > $FFFF Then ZF := ZF Or ZFC;
  If ((A And $FFF) + (B And $FFF)) > $FFF Then ZF := ZF Or ZFH;
  ZAdd16 := R And $FFFF;
End;

Function ZAdc16(A, B : LongInt; Sub : Boolean) : LongInt;
Var R, C, F : LongInt;
Begin
  C := ZF And ZFC;
  If Sub Then R := A - B - C Else R := A + B + C;
  F := (R Shr 8) And (ZFS Or ZF3 Or ZF5);
  If (R And $FFFF) = 0 Then F := F Or ZFZ;
  If Sub Then
  Begin
    F := F Or ZFN;
    If R < 0 Then F := F Or ZFC;
    If ((A And $FFF) - (B And $FFF) - C) < 0 Then F := F Or ZFH;
    If (((A Xor B) And $8000) <> 0) And (((A Xor R) And $8000) <> 0) Then F := F Or ZFP;
  End
  Else
  Begin
    If R > $FFFF Then F := F Or ZFC;
    If ((A And $FFF) + (B And $FFF) + C) > $FFF Then F := F Or ZFH;
    If (((A Xor B) And $8000) = 0) And (((A Xor R) And $8000) <> 0) Then F := F Or ZFP;
  End;
  ZF := F;
  ZAdc16 := R And $FFFF;
End;

Procedure ZDaa;
Var Cor, C, R : LongInt;
Begin
  Cor := 0;
  C := ZF And ZFC;
  If ((ZF And ZFH) <> 0) Or ((ZA And 15) > 9) Then Cor := 6;
  If (C <> 0) Or (ZA > $99) Then
  Begin
    Cor := Cor Or $60;
    C := ZFC;
  End;
  If (ZF And ZFN) <> 0 Then
  Begin
    R := (ZA - Cor) And $FF;
    If ((ZF And ZFH) <> 0) And ((ZA And 15) < 6) Then ZF := ZFH Else ZF := 0;
    ZF := ZF Or ZFN;
  End
  Else
  Begin
    R := (ZA + Cor) And $FF;
    If (ZA And 15) > 9 Then ZF := ZFH Else ZF := 0;
  End;
  ZA := R;
  ZF := ZF Or C Or SZP(R);
End;

Procedure ZInit(Entry : LongInt; I8080 : Boolean);
Var K, N, V : LongInt;
Begin
  If Not ZParOk Then
  Begin
    For K := 0 To 255 Do
    Begin
      N := 0; V := K;
      While V <> 0 Do
      Begin
        N := N + (V And 1);
        V := V Shr 1;
      End;
      If (N And 1) = 0 Then ZPar[K] := 1 Else ZPar[K] := 0;
    End;
    ZParOk := True;
  End;
  Z8080 := I8080;
  ZA := 0; ZF := 0; ZB := 0; ZC := 0; ZD := 0; ZE := 0; ZH := 0; ZL := 0;
  ZA2 := 0; ZF2 := 0; ZB2 := 0; ZC2 := 0; ZD2 := 0; ZE2 := 0; ZH2 := 0; ZL2 := 0;
  ZIX := 0; ZIY := 0; ZI := 0; ZR := 0; ZIFF := 0; ZIM := 0;
  { page zero de CP/M : JP 0 en 0000h (fin), JP FE00h en 0005h }
  ZWr(0, $C3); ZWrW(1, 0);
  ZWr(5, $C3); ZWrW(6, $FE00);
  ZWr($FE00, $C9);
  ZSP := $FE00;
  ZPush(0);                            { RET final : retour en 0000h }
  If Entry < 0 Then Entry := $100;
  ZPC := Entry And $FFFF;
End;

{ appel du BDOS (PC = 0005h) ; rend False si le programme doit attendre }
Function ZBdos : Boolean;
Var Fn, A, K, Mx, Ch : LongInt;
Begin
  ZBdos := True;
  Fn := ZC;
  Case Fn Of
    0 : Begin SimExit := 0; SimHalt(Acc('fin du programme (BDOS 0)')); Exit; End;
    1 : Begin
          Ch := ConIn;
          If Ch < 0 Then
          Begin
            ZBdos := False;
            Exit;
          End;
          If Ch = 10 Then Ch := 13;
          If Ch = 13 Then ConOut(13) Else ConOut(Ch);
          If Ch = 13 Then ConOut(10);
          ZA := Ch; ZL := Ch;
        End;
    2 : ConOut(ZE);
    6 : If ZE = $FF Then
        Begin
          Ch := ConIn;
          If Ch < 0 Then Ch := 0;
          If Ch = 10 Then Ch := 13;
          ZA := Ch; ZL := Ch;
        End
        Else ConOut(ZE);
    9 : Begin
          A := (ZD Shl 8) Or ZE;
          K := 0;
          While (ZRd(A) <> Ord('$')) And (K < 65535) Do
          Begin
            ConOut(ZRd(A));
            A := (A + 1) And $FFFF;
            Inc(K);
          End;
        End;
    10 : Begin
          If Not InHasLine Then
          Begin
            ZBdos := False;
            Exit;
          End;
          A := (ZD Shl 8) Or ZE;
          Mx := ZRd(A);
          K := 0;
          Repeat
            Ch := ConIn;
            If (Ch = 13) Or (Ch = 10) Or (Ch < 0) Then Break;
            If (Ch = 8) And (K > 0) Then
            Begin
              Dec(K);
              ConOut(8);
            End
            Else If (K < Mx) And (Ch >= 32) Then
            Begin
              ZWr(A + 2 + K, Ch);
              ConOut(Ch);
              Inc(K);
            End;
          Until False;
          ZWr(A + 1, K);
          ConOut(13); ConOut(10);
        End;
    11 : Begin If InAvail Then ZA := $FF Else ZA := 0; ZL := ZA; End;
    12 : Begin ZH := 0; ZL := $22; ZA := $22; ZB := 0; End;
  Else
    Begin ZA := 0; ZL := 0; ZH := 0; ZB := 0; End;
  End;
  ZPC := ZPop;
End;

Procedure ZExecCB;
Var Op, X, Y, Zz, V : LongInt;
Begin
  If ZXY <> 0 Then
  Begin
    ZCalcEA;
    Op := ZFetch;
  End
  Else
  Begin
    Op := ZFetch;
    ZR := (ZR And $80) Or ((ZR + 1) And $7F);
    If (Op And 7) = 6 Then ZCalcEA;
  End;
  X := Op Shr 6; Y := (Op Shr 3) And 7; Zz := Op And 7;
  If ZXY <> 0 Then V := ZRd(ZEA) Else V := ZGetR(Zz, False);
  Case X Of
    0 : V := ZRot(Y, V);
    1 : Begin
          ZF := (ZF And ZFC) Or ZFH Or (V And (ZF3 Or ZF5));
          If (V And (1 Shl Y)) = 0 Then ZF := ZF Or ZFZ Or ZFP;
          If (Y = 7) And ((V And $80) <> 0) Then ZF := ZF Or ZFS;
          Exit;
        End;
    2 : V := V And Not (1 Shl Y);
    3 : V := V Or (1 Shl Y);
  End;
  If ZXY <> 0 Then
  Begin
    ZWr(ZEA, V);
    If Zz <> 6 Then ZSetR(Zz, V, False);
  End
  Else ZSetR(Zz, V, False);
End;

Procedure ZBlock(Y, Zz : LongInt);
Var V, BC, HL, DE, N : LongInt; Rep, Dn : Boolean;
Begin
  Dn := (Y And 1) <> 0;
  Rep := Y >= 6;
  HL := (ZH Shl 8) Or ZL;
  BC := (ZB Shl 8) Or ZC;
  DE := (ZD Shl 8) Or ZE;
  Case Zz Of
    0 : Begin                          { LDI LDD LDIR LDDR }
          V := ZRd(HL);
          ZWr(DE, V);
          If Dn Then Begin HL := HL - 1; DE := DE - 1; End Else Begin HL := HL + 1; DE := DE + 1; End;
          BC := (BC - 1) And $FFFF;
          ZF := ZF And (ZFS Or ZFZ Or ZFC);
          N := (V + ZA) And $FF;
          ZF := ZF Or (N And ZF3) Or ((N Shl 4) And ZF5);
          If BC <> 0 Then ZF := ZF Or ZFP;
          If Rep And (BC <> 0) Then ZPC := (ZPC - 2) And $FFFF;
        End;
    1 : Begin                          { CPI CPD CPIR CPDR }
          V := ZRd(HL);
          N := (ZA - V) And $FF;
          If Dn Then HL := HL - 1 Else HL := HL + 1;
          BC := (BC - 1) And $FFFF;
          ZF := (ZF And ZFC) Or ZFN Or (N And ZFS);
          If N = 0 Then ZF := ZF Or ZFZ;
          If ((ZA And 15) - (V And 15)) < 0 Then ZF := ZF Or ZFH;
          If BC <> 0 Then ZF := ZF Or ZFP;
          If Rep And (BC <> 0) And (N <> 0) Then ZPC := (ZPC - 2) And $FFFF;
        End;
    2 : Begin                          { INI... : port lu = FFh }
          ZWr(HL, $FF);
          If Dn Then HL := HL - 1 Else HL := HL + 1;
          ZB := (ZB - 1) And $FF;
          ZF := ZFN;
          If ZB = 0 Then ZF := ZF Or ZFZ;
          BC := (ZB Shl 8) Or ZC;
          If Rep And (ZB <> 0) Then ZPC := (ZPC - 2) And $FFFF;
        End;
    3 : Begin                          { OUTI... : port $FF = console }
          V := ZRd(HL);
          If ZC = $FF Then ConOut(V);
          If Dn Then HL := HL - 1 Else HL := HL + 1;
          ZB := (ZB - 1) And $FF;
          ZF := ZFN;
          If ZB = 0 Then ZF := ZF Or ZFZ;
          BC := (ZB Shl 8) Or ZC;
          If Rep And (ZB <> 0) Then ZPC := (ZPC - 2) And $FFFF;
        End;
  End;
  HL := HL And $FFFF; DE := DE And $FFFF;
  ZH := HL Shr 8; ZL := HL And $FF;
  ZD := DE Shr 8; ZE := DE And $FF;
  ZB := BC Shr 8; ZC := BC And $FF;
End;

Procedure ZExecED;
Var Op, X, Y, Zz, P, Q, V, A : LongInt;
Begin
  Op := ZFetch;
  X := Op Shr 6; Y := (Op Shr 3) And 7; Zz := Op And 7; P := Y Shr 1; Q := Y And 1;
  ZXY := 0;
  If X = 1 Then
  Begin
    Case Zz Of
      0 : Begin                        { IN r,(C) : FFh }
            V := $FF;
            If Y <> 6 Then ZSetR(Y, V, False);
            ZF := (ZF And ZFC) Or SZP(V);
          End;
      1 : If (ZC = $FF) And (Y <> 6) Then ConOut(ZGetR(Y, False));
      2 : If Q = 0 Then ZSetHL(ZAdc16(ZHL, ZGetRP(P, False), True))
          Else ZSetHL(ZAdc16(ZHL, ZGetRP(P, False), False));
      3 : Begin
            A := ZFetchW;
            If Q = 0 Then ZWrW(A, ZGetRP(P, False)) Else ZSetRP(P, ZRdW(A), False);
          End;
      4 : Begin
            V := ZA;
            ZA := 0;
            ZAlu(2, V);
          End;
      5 : Begin ZPC := ZPop; End;
      6 : Case Y And 3 Of 0, 1 : ZIM := 0; 2 : ZIM := 1; 3 : ZIM := 2; End;
      7 : Case Y Of
            0 : ZI := ZA;
            1 : ZR := ZA;
            2 : Begin ZA := ZI; ZF := (ZF And ZFC) Or (SZP(ZA) And Not ZFP); If ZIFF <> 0 Then ZF := ZF Or ZFP; End;
            3 : Begin ZA := ZR And $FF; ZF := (ZF And ZFC) Or (SZP(ZA) And Not ZFP); If ZIFF <> 0 Then ZF := ZF Or ZFP; End;
            4 : Begin                  { RRD }
                  A := (ZH Shl 8) Or ZL;
                  V := ZRd(A);
                  ZWr(A, ((ZA Shl 4) Or (V Shr 4)) And $FF);
                  ZA := (ZA And $F0) Or (V And 15);
                  ZF := (ZF And ZFC) Or SZP(ZA);
                End;
            5 : Begin                  { RLD }
                  A := (ZH Shl 8) Or ZL;
                  V := ZRd(A);
                  ZWr(A, ((V Shl 4) Or (ZA And 15)) And $FF);
                  ZA := (ZA And $F0) Or (V Shr 4);
                  ZF := (ZF And ZFC) Or SZP(ZA);
                End;
          End;
    End;
  End
  Else If (X = 2) And (Zz <= 3) And (Y >= 4) Then ZBlock(Y, Zz);
End;

{ une instruction }
Procedure ZStep;
Var Op, X, Y, Zz, P, Q, V, A, D : LongInt;
Begin
  If ZPC = 5 Then
  Begin
    If Not ZBdos Then SimWaitInput;
    Exit;
  End;
  If ZPC = 0 Then
  Begin
    SimExit := 0;
    SimHalt(Acc('fin du programme (retour ^a CP/M en 0000h)'));
    Exit;
  End;
  ZOp0 := ZPC;
  ZXY := 0;
  Op := ZFetch;
  ZR := (ZR And $80) Or ((ZR + 1) And $7F);
  If Not Z8080 Then
    While (Op = $DD) Or (Op = $FD) Do
    Begin
      If Op = $DD Then ZXY := 1 Else ZXY := 2;
      Op := ZFetch;
    End;
  X := Op Shr 6; Y := (Op Shr 3) And 7; Zz := Op And 7; P := Y Shr 1; Q := Y And 1;
  Case X Of
    0 : Case Zz Of
          0 : If Z8080 And (Y <> 0) Then
              Else Case Y Of
                0 : ;
                1 : Begin V := ZA; ZA := ZA2; ZA2 := V; V := ZF; ZF := ZF2; ZF2 := V; End;
                2 : Begin
                      D := ZFetch;
                      ZB := (ZB - 1) And $FF;
                      If ZB <> 0 Then
                      Begin
                        If D >= 128 Then D := D - 256;
                        ZPC := (ZPC + D) And $FFFF;
                      End;
                    End;
              Else
                Begin
                  D := ZFetch;
                  If (Y = 3) Or ZCond(Y - 4) Then
                  Begin
                    If D >= 128 Then D := D - 256;
                    ZPC := (ZPC + D) And $FFFF;
                  End;
                End;
              End;
          1 : If Q = 0 Then ZSetRP(P, ZFetchW, False) Else ZSetHL(ZAdd16(ZHL, ZGetRP(P, False)));
          2 : Case Y Of
                0 : ZWr((ZB Shl 8) Or ZC, ZA);
                1 : ZA := ZRd((ZB Shl 8) Or ZC);
                2 : ZWr((ZD Shl 8) Or ZE, ZA);
                3 : ZA := ZRd((ZD Shl 8) Or ZE);
                4 : ZWrW(ZFetchW, ZHL);
                5 : ZSetHL(ZRdW(ZFetchW));
                6 : ZWr(ZFetchW, ZA);
                7 : ZA := ZRd(ZFetchW);
              End;
          3 : If Q = 0 Then ZSetRP(P, ZGetRP(P, False) + 1, False) Else ZSetRP(P, ZGetRP(P, False) - 1, False);
          4 : Begin If Y = 6 Then ZCalcEA; ZSetR(Y, ZInc8(ZGetR(Y, True)), True); End;
          5 : Begin If Y = 6 Then ZCalcEA; ZSetR(Y, ZDec8(ZGetR(Y, True)), True); End;
          6 : Begin If Y = 6 Then ZCalcEA; ZSetR(Y, ZFetch, True); End;
          7 : Case Y Of
                0 : Begin V := ZA Shr 7; ZA := ((ZA Shl 1) Or V) And $FF; ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or V Or (ZA And (ZF3 Or ZF5)); End;
                1 : Begin V := ZA And 1; ZA := (ZA Shr 1) Or (V Shl 7); ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or V Or (ZA And (ZF3 Or ZF5)); End;
                2 : Begin V := ZA Shr 7; ZA := ((ZA Shl 1) Or (ZF And ZFC)) And $FF; ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or V Or (ZA And (ZF3 Or ZF5)); End;
                3 : Begin V := ZA And 1; ZA := (ZA Shr 1) Or ((ZF And ZFC) Shl 7); ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or V Or (ZA And (ZF3 Or ZF5)); End;
                4 : ZDaa;
                5 : Begin ZA := (Not ZA) And $FF; ZF := (ZF And (ZFS Or ZFZ Or ZFP Or ZFC)) Or ZFH Or ZFN Or (ZA And (ZF3 Or ZF5)); End;
                6 : ZF := (ZF And (ZFS Or ZFZ Or ZFP)) Or ZFC Or (ZA And (ZF3 Or ZF5));
                7 : Begin
                      V := (ZF And ZFC) Shl 4;
                      ZF := ((ZF And (ZFS Or ZFZ Or ZFP Or ZFC)) Xor ZFC) Or V Or (ZA And (ZF3 Or ZF5));
                    End;
              End;
        End;
    1 : If (Y = 6) And (Zz = 6) Then
        Begin
          ZPC := ZOp0;
          SimHalt('HALT');
        End
        Else If (Y = 6) Or (Zz = 6) Then
        Begin
          ZCalcEA;
          ZSetR(Y, ZGetR(Zz, False), False);
        End
        Else ZSetR(Y, ZGetR(Zz, True), True);
    2 : Begin
          If Zz = 6 Then ZCalcEA;
          ZAlu(Y, ZGetR(Zz, True));
        End;
    3 : Case Zz Of
          0 : If ZCond(Y) Then ZPC := ZPop;
          1 : If Q = 0 Then
              Begin
                If P = 3 Then ZSetRP(3, ZPop, True) Else ZSetRP(P, ZPop, False);
              End
              Else Case P Of
                0 : ZPC := ZPop;
                1 : If Z8080 Then ZPC := ZPop
                    Else
                    Begin
                      V := ZB; ZB := ZB2; ZB2 := V; V := ZC; ZC := ZC2; ZC2 := V;
                      V := ZD; ZD := ZD2; ZD2 := V; V := ZE; ZE := ZE2; ZE2 := V;
                      V := ZH; ZH := ZH2; ZH2 := V; V := ZL; ZL := ZL2; ZL2 := V;
                    End;
                2 : ZPC := ZHL;
                3 : ZSP := ZHL;
              End;
          2 : Begin A := ZFetchW; If ZCond(Y) Then ZPC := A; End;
          3 : Case Y Of
                0 : ZPC := ZFetchW;
                1 : If Z8080 Then ZPC := ZFetchW Else ZExecCB;
                2 : Begin V := ZFetch; If V = $FF Then ConOut(ZA); End;
                3 : Begin V := ZFetch; ZA := $FF; End;
                4 : Begin V := ZRdW(ZSP); ZWrW(ZSP, ZHL); ZSetHL(V); End;
                5 : Begin V := (ZD Shl 8) Or ZE; ZD := ZH; ZE := ZL; ZH := V Shr 8; ZL := V And $FF; End;
                6 : ZIFF := 0;
                7 : ZIFF := 1;
              End;
          4 : Begin A := ZFetchW; If ZCond(Y) Then Begin ZPush(ZPC); ZPC := A; End; End;
          5 : If Q = 0 Then
              Begin
                If P = 3 Then ZPush(ZGetRP(3, True)) Else ZPush(ZGetRP(P, False));
              End
              Else If (P = 0) Or Z8080 Then
              Begin
                A := ZFetchW;
                ZPush(ZPC);
                ZPC := A;
              End
              Else If P = 2 Then ZExecED;
          6 : ZAlu(Y, ZFetch);
          7 : Begin ZPush(ZPC); ZPC := Y * 8; End;
        End;
  End;
End;

Function ZRegs(N : LongInt) : String;
Begin
  ZXY := 0;
  Case N Of
    0 : ZRegs := 'A=' + H2(ZA) + ' BC=' + H2(ZB) + H2(ZC) + ' DE=' + H2(ZD) + H2(ZE) + ' HL=' + H2(ZH) + H2(ZL) +
                 ' SP=' + H4(ZSP) + ' PC=' + H4(ZPC);
    1 : If Z8080 Then ZRegs := '(HL)=' + H2(ZRd((ZH Shl 8) Or ZL)) + ' (SP)=' + H4(ZRdW(ZSP)) + ' PSW=' + H2(ZA) + H2(ZF)
        Else ZRegs := 'IX=' + H4(ZIX) + ' IY=' + H4(ZIY) + ' AF''=' + H2(ZA2) + H2(ZF2) + ' BC''=' + H2(ZB2) + H2(ZC2) +
                      ' DE''=' + H2(ZD2) + H2(ZE2) + ' HL''=' + H2(ZH2) + H2(ZL2) + ' I=' + H2(ZI);
  Else
    ZRegs := '';
  End;
End;

Function ZFlags : String;
Const N : String[8] = 'SZ5H3PNC';
Const N80 : String[8] = 'SZ-A-P-C';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do
  Begin
    If Z8080 Then
    Begin
      If (ZF And (1 Shl K)) <> 0 Then S := S + N80[8 - K] Else S := S + '-';
    End
    Else If (ZF And (1 Shl K)) <> 0 Then S := S + N[8 - K] Else S := S + '-';
  End;
  ZFlags := S;
End;

{ ==================================================================== }
{ Coeur MOS 6502                                                        }
{ ==================================================================== }
{ Les operations (ADC, SBC, CMP, BIT, rotations, branchements) et la
  representation des indicateurs suivent le coeur de NES.PAS (dossier
  Jeux d'OS2-Zero) ; le decodage est ici un Case sur l'octet d'operation
  (56 instructions documentees, modes d'adressage du 6502 NMOS) et le
  mode decimal de ADC et SBC est ajoute (la NES ne l'a pas). Memoire :
  64 Ko ; $F001 en ecriture affiche un caractere, $F004 en lecture rend
  la touche suivante (0 : aucune). BRK termine le programme. }

Var
  PA, PX, PY, PS, PPC : LongInt;
  PFC, PFZ, PFI, PFD, PFV, PFN : LongInt;   { PFZ : valeur (0 = Z), PFN : valeur (bit 7) }
  POp0 : LongInt;

Function PRd(A : LongInt) : LongInt;
Var C : LongInt;
Begin
  A := A And $FFFF;
  If A = $F004 Then
  Begin
    C := ConIn;
    If C < 0 Then C := 0;
    If C = 10 Then C := 13;
    PRd := C;
  End
  Else PRd := SMem^[A];
End;

Procedure PWr(A, V : LongInt);
Begin
  A := A And $FFFF;
  If A = $F001 Then ConOut(V)
  Else SMem^[A] := V And $FF;
End;

Function PFetch : LongInt;
Begin
  PFetch := SMem^[PPC];
  PPC := (PPC + 1) And $FFFF;
End;

Function PFetchW : LongInt;
Var L : LongInt;
Begin
  L := PFetch;
  PFetchW := L Or (PFetch Shl 8);
End;

Function PGetP : LongInt;
Var P : LongInt;
Begin
  P := $20 Or PFC Or (PFI Shl 2) Or (PFD Shl 3);
  If PFZ = 0 Then P := P Or 2;
  If PFV <> 0 Then P := P Or $40;
  If (PFN And $80) <> 0 Then P := P Or $80;
  PGetP := P;
End;

Procedure PSetP(P : LongInt);
Begin
  PFC := P And 1;
  If (P And 2) <> 0 Then PFZ := 0 Else PFZ := 1;
  PFI := (P Shr 2) And 1;
  PFD := (P Shr 3) And 1;
  PFV := (P Shr 6) And 1;
  PFN := P And $80;
End;

Procedure PPush(V : LongInt);
Begin
  SMem^[$100 + PS] := V And $FF;
  PS := (PS - 1) And $FF;
End;

Function PPull : LongInt;
Begin
  PS := (PS + 1) And $FF;
  PPull := SMem^[$100 + PS];
End;

Procedure PNZ(V : LongInt);
Begin
  PFN := V And $FF;
  PFZ := V And $FF;
End;

Procedure PAdc(M : LongInt);
Var S, Lo, Hi : LongInt;
Begin
  If PFD = 0 Then
  Begin
    S := PA + M + PFC;
    PFV := ((Not (PA Xor M)) And (PA Xor S)) And $80;
    PFC := (S Shr 8) And 1;
    PA := S And $FF;
    PNZ(PA);
  End
  Else
  Begin
    Lo := (PA And 15) + (M And 15) + PFC;
    If Lo > 9 Then Lo := Lo + 6;
    Hi := (PA Shr 4) + (M Shr 4);
    If Lo > 15 Then Inc(Hi);
    PFZ := (PA + M + PFC) And $FF;
    PFN := (Hi Shl 4) And $80;
    PFV := ((Not (PA Xor M)) And (PA Xor (Hi Shl 4))) And $80;
    If Hi > 9 Then Hi := Hi + 6;
    If Hi > 15 Then PFC := 1 Else PFC := 0;
    PA := ((Hi Shl 4) Or (Lo And 15)) And $FF;
  End;
End;

Procedure PSbc(M : LongInt);
Var S, Lo, Hi, B : LongInt;
Begin
  B := 1 - PFC;
  S := PA - M - B;
  If PFD = 0 Then
  Begin
    PFV := ((PA Xor M) And (PA Xor S)) And $80;
    If S >= 0 Then PFC := 1 Else PFC := 0;
    PA := S And $FF;
    PNZ(PA);
  End
  Else
  Begin
    Lo := (PA And 15) - (M And 15) - B;
    Hi := (PA Shr 4) - (M Shr 4);
    If Lo < 0 Then
    Begin
      Lo := Lo - 6;
      Dec(Hi);
    End;
    If Hi < 0 Then Hi := Hi - 6;
    PFV := ((PA Xor M) And (PA Xor S)) And $80;
    If S >= 0 Then PFC := 1 Else PFC := 0;
    PNZ(S);
    PA := ((Hi Shl 4) Or (Lo And 15)) And $FF;
  End;
End;

Procedure PCmp(R, M : LongInt);
Var T : LongInt;
Begin
  T := R - M;
  If T >= 0 Then PFC := 1 Else PFC := 0;
  PNZ(T);
End;

Procedure PBranch(Cond : Boolean);
Var D : LongInt;
Begin
  D := PFetch;
  If Cond Then
  Begin
    If D >= 128 Then D := D - 256;
    PPC := (PPC + D) And $FFFF;
  End;
End;

{ adresse effective du mode M : 0 imm, 1 zp, 2 zp,X, 3 zp,Y, 4 abs,
  5 abs,X, 6 abs,Y, 7 (zp,X), 8 (zp),Y }
Function PEA(M : LongInt) : LongInt;
Var Z : LongInt;
Begin
  Case M Of
    0 : Begin PEA := PPC; PPC := (PPC + 1) And $FFFF; End;
    1 : PEA := PFetch;
    2 : PEA := (PFetch + PX) And $FF;
    3 : PEA := (PFetch + PY) And $FF;
    4 : PEA := PFetchW;
    5 : PEA := (PFetchW + PX) And $FFFF;
    6 : PEA := (PFetchW + PY) And $FFFF;
    7 : Begin Z := (PFetch + PX) And $FF; PEA := SMem^[Z] Or (SMem^[(Z + 1) And $FF] Shl 8); End;
  Else
    Begin Z := PFetch; PEA := ((SMem^[Z] Or (SMem^[(Z + 1) And $FF] Shl 8)) + PY) And $FFFF; End;
  End;
End;

{ lecture-modification-ecriture : F = 0 ASL 1 ROL 2 LSR 3 ROR 4 INC 5 DEC }
Function PShift(F, M : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := PFC;
  Case F Of
    0 : Begin PFC := (M Shr 7) And 1; M := (M Shl 1) And $FF; End;
    1 : Begin PFC := (M Shr 7) And 1; M := ((M Shl 1) Or C) And $FF; End;
    2 : Begin PFC := M And 1; M := M Shr 1; End;
    3 : Begin PFC := M And 1; M := (M Shr 1) Or (C Shl 7); End;
    4 : M := (M + 1) And $FF;
    5 : M := (M - 1) And $FF;
  End;
  PNZ(M);
  PShift := M;
End;

Procedure PRmw(F, Md : LongInt);
Var A : LongInt;
Begin
  A := PEA(Md);
  PWr(A, PShift(F, PRd(A)));
End;

Procedure PInit(Entry : LongInt);
Begin
  PA := 0; PX := 0; PY := 0; PS := $FF;
  PSetP($24);
  If Entry < 0 Then Entry := $0200;
  PPC := Entry And $FFFF;
End;

{ modes des groupes ORA/AND/EOR/ADC/STA/LDA/CMP/SBC selon bbb (bits 4-2) }
Const PModeCC1 : Array[0..7] Of Byte = (7, 1, 0, 4, 8, 2, 6, 5);

Procedure PStep;
Var Op, M, A, Aaa, Bbb, V : LongInt;
Begin
  POp0 := PPC;
  Op := PFetch;
  Aaa := Op Shr 5; Bbb := (Op Shr 2) And 7;
  { groupe cc = 01 : ORA AND EOR ADC STA LDA CMP SBC }
  If (Op And 3) = 1 Then
  Begin
    M := PModeCC1[Bbb];
    If (Aaa = 4) And (M = 0) Then
    Begin
      SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(POp0));
      PPC := POp0;
      Exit;
    End;
    A := PEA(M);
    Case Aaa Of
      0 : Begin PA := PA Or PRd(A); PNZ(PA); End;
      1 : Begin PA := PA And PRd(A); PNZ(PA); End;
      2 : Begin PA := PA Xor PRd(A); PNZ(PA); End;
      3 : PAdc(PRd(A));
      4 : PWr(A, PA);
      5 : Begin PA := PRd(A); PNZ(PA); End;
      6 : PCmp(PA, PRd(A));
      7 : PSbc(PRd(A));
    End;
    Exit;
  End;
  Case Op Of
    $00 : Begin PPC := POp0; SimExit := PA; SimHalt('BRK'); End;
    $10 : PBranch((PFN And $80) = 0);
    $30 : PBranch((PFN And $80) <> 0);
    $50 : PBranch(PFV = 0);
    $70 : PBranch(PFV <> 0);
    $90 : PBranch(PFC = 0);
    $B0 : PBranch(PFC <> 0);
    $D0 : PBranch(PFZ <> 0);
    $F0 : PBranch(PFZ = 0);
    $20 : Begin
            A := PFetchW;
            V := (PPC - 1) And $FFFF;
            PPush(V Shr 8);
            PPush(V And $FF);
            PPC := A;
          End;
    $40 : Begin PSetP(PPull); A := PPull; PPC := A Or (PPull Shl 8); End;
    $60 : Begin A := PPull; PPC := ((A Or (PPull Shl 8)) + 1) And $FFFF; End;
    $4C : PPC := PFetchW;
    $6C : Begin
            A := PFetchW;
            PPC := SMem^[A] Or (SMem^[(A And $FF00) Or ((A + 1) And $FF)] Shl 8);
          End;
    $08 : PPush(PGetP Or $10);
    $28 : PSetP(PPull);
    $48 : PPush(PA);
    $68 : Begin PA := PPull; PNZ(PA); End;
    $18 : PFC := 0;
    $38 : PFC := 1;
    $58 : PFI := 0;
    $78 : PFI := 1;
    $B8 : PFV := 0;
    $D8 : PFD := 0;
    $F8 : PFD := 1;
    $88 : Begin PY := (PY - 1) And $FF; PNZ(PY); End;
    $C8 : Begin PY := (PY + 1) And $FF; PNZ(PY); End;
    $CA : Begin PX := (PX - 1) And $FF; PNZ(PX); End;
    $E8 : Begin PX := (PX + 1) And $FF; PNZ(PX); End;
    $8A : Begin PA := PX; PNZ(PA); End;
    $98 : Begin PA := PY; PNZ(PA); End;
    $9A : PS := PX;
    $A8 : Begin PY := PA; PNZ(PY); End;
    $AA : Begin PX := PA; PNZ(PX); End;
    $BA : Begin PX := PS; PNZ(PX); End;
    $EA : ;
    $0A : PA := PShift(0, PA);
    $2A : PA := PShift(1, PA);
    $4A : PA := PShift(2, PA);
    $6A : PA := PShift(3, PA);
    $06 : PRmw(0, 1); $16 : PRmw(0, 2); $0E : PRmw(0, 4); $1E : PRmw(0, 5);
    $26 : PRmw(1, 1); $36 : PRmw(1, 2); $2E : PRmw(1, 4); $3E : PRmw(1, 5);
    $46 : PRmw(2, 1); $56 : PRmw(2, 2); $4E : PRmw(2, 4); $5E : PRmw(2, 5);
    $66 : PRmw(3, 1); $76 : PRmw(3, 2); $6E : PRmw(3, 4); $7E : PRmw(3, 5);
    $E6 : PRmw(4, 1); $F6 : PRmw(4, 2); $EE : PRmw(4, 4); $FE : PRmw(4, 5);
    $C6 : PRmw(5, 1); $D6 : PRmw(5, 2); $CE : PRmw(5, 4); $DE : PRmw(5, 5);
    $24, $2C : Begin
                 If Op = $24 Then V := PRd(PEA(1)) Else V := PRd(PEA(4));
                 PFN := V; PFV := V And $40; PFZ := PA And V;
               End;
    $A2 : Begin PX := PRd(PEA(0)); PNZ(PX); End;
    $A6 : Begin PX := PRd(PEA(1)); PNZ(PX); End;
    $B6 : Begin PX := PRd(PEA(3)); PNZ(PX); End;
    $AE : Begin PX := PRd(PEA(4)); PNZ(PX); End;
    $BE : Begin PX := PRd(PEA(6)); PNZ(PX); End;
    $A0 : Begin PY := PRd(PEA(0)); PNZ(PY); End;
    $A4 : Begin PY := PRd(PEA(1)); PNZ(PY); End;
    $B4 : Begin PY := PRd(PEA(2)); PNZ(PY); End;
    $AC : Begin PY := PRd(PEA(4)); PNZ(PY); End;
    $BC : Begin PY := PRd(PEA(5)); PNZ(PY); End;
    $86 : PWr(PEA(1), PX);
    $96 : PWr(PEA(3), PX);
    $8E : PWr(PEA(4), PX);
    $84 : PWr(PEA(1), PY);
    $94 : PWr(PEA(2), PY);
    $8C : PWr(PEA(4), PY);
    $E0 : PCmp(PX, PRd(PEA(0)));
    $E4 : PCmp(PX, PRd(PEA(1)));
    $EC : PCmp(PX, PRd(PEA(4)));
    $C0 : PCmp(PY, PRd(PEA(0)));
    $C4 : PCmp(PY, PRd(PEA(1)));
    $CC : PCmp(PY, PRd(PEA(4)));
  Else
    Begin
      PPC := POp0;
      SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(POp0));
    End;
  End;
End;

Function PRegs(N : LongInt) : String;
Begin
  If N = 0 Then
    PRegs := 'A=' + H2(PA) + ' X=' + H2(PX) + ' Y=' + H2(PY) + ' S=' + H2(PS) + ' P=' + H2(PGetP) + ' PC=' + H4(PPC)
  Else If N = 1 Then
    PRegs := 'Pile : ' + H2(SMem^[$100 + ((PS + 1) And $FF)]) + ' ' + H2(SMem^[$100 + ((PS + 2) And $FF)]) + ' ' +
             H2(SMem^[$100 + ((PS + 3) And $FF)]) + ' ' + H2(SMem^[$100 + ((PS + 4) And $FF)])
  Else PRegs := '';
End;

Function PFlags : String;
Const N : String[8] = 'NV-BDIZC';
Var S : String; K, P : LongInt;
Begin
  P := PGetP;
  S := '';
  For K := 7 DownTo 0 Do
    If (P And (1 Shl K)) <> 0 Then S := S + N[8 - K] Else S := S + '-';
  PFlags := S;
End;

{ ==================================================================== }
{ Coeur Motorola 68000                                                  }
{ ==================================================================== }
{ Repris de l'emulateur Atari ST d'OS2-Zero (APPS/ATARIST.PAS : CalcEA,
  Decode, CpuStep et les procedures des instructions), avec les noms
  prefixes de K pour cohabiter avec les autres coeurs. La table de
  65536 procedures est construite au premier usage. La memoire est
  celle du simulateur (1 Mo, au-dela : lecture 0, ecriture perdue) ;
  les erreurs d'adresse (mot a une adresse impaire) restent celles du
  68000. Le programme demarre en mode superviseur, A7 = $FFFF0 ; les
  vecteurs d'exception sont nuls : une exception non prevue arrete le
  simulateur avec son numero. TRAP #15 : appels d'Easy68K (KTrap15) ;
  TRAP #1 : quelques appels GEMDOS de l'Atari ST (Cconout, Cconws,
  Cconin, Pterm0, Pterm) ; TRAP #13 : Bconout. }

Const
  KFLT_BUS = 2;
  KFLT_ADR = 3;

Var
  KR : Array[0..15] Of LongInt;
  KPC, KOpPC, KOp : LongInt;
  KFC, KFV, KFZ, KFN, KFX : LongInt;
  KSrT, KSrS, KSrIpl : LongInt;
  KOSP : LongInt;
  KCyc : LongInt;
  KFault, KFaultAdr, KFaultWr : LongInt;
  KCpuStop, KCpuHalt : Boolean;
  KCpuMsg : String;
  KEaK, KEaA : LongInt;
  KInstrCount : LongInt;
  KEcho : Boolean;

Procedure KBusErr(A, Wr : LongInt);
Begin
  If KFault = 0 Then
  Begin
    KFault := KFLT_BUS; KFaultAdr := A; KFaultWr := Wr;
  End;
End;

Procedure KAdrErr(A, Wr : LongInt);
Begin
  If KFault = 0 Then
  Begin
    KFault := KFLT_ADR; KFaultAdr := A; KFaultWr := Wr;
  End;
End;

Function KMRB(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  If A < SIMMEM Then KMRB := SMem^[A] Else KMRB := 0;
End;

Function KMRW(A : LongInt) : LongInt;
Begin
  A := A And $FFFFFF;
  If (A And 1) <> 0 Then
  Begin
    KAdrErr(A, 0);
    KMRW := 0;
  End
  Else If A < SIMMEM Then KMRW := (LongInt(SMem^[A]) Shl 8) Or SMem^[A + 1]
  Else KMRW := 0;
End;

Function KMRL(A : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := KMRW(A);
  KMRL := (H Shl 16) Or KMRW(A + 2);
End;

Procedure KMWB(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  If KFault <> 0 Then Exit;
  If A < SIMMEM Then SMem^[A] := V And $FF;
End;

Procedure KMWW(A, V : LongInt);
Begin
  A := A And $FFFFFF;
  If KFault <> 0 Then Exit;
  If (A And 1) <> 0 Then KAdrErr(A, 1)
  Else If A < SIMMEM Then
  Begin
    SMem^[A] := (V Shr 8) And $FF;
    SMem^[A + 1] := V And $FF;
  End;
End;

Procedure KMWL(A, V : LongInt);
Begin
  KMWW(A, (V Shr 16) And $FFFF);
  KMWW(A + 2, V And $FFFF);
End;

Function KBigMem(N : LongInt) : Pointer;
Var P : Pointer;
Begin
  P := Nil;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := Nil;
  KBigMem := P;
End;

Procedure KException(Vec, RetPC : LongInt); Forward;

{ chaine terminee par 0 en A }
Procedure KPutZ(A : LongInt);
Var K, C : LongInt;
Begin
  K := 0;
  C := KMRB(A);
  While (C <> 0) And (K < 4096) Do
  Begin
    ConOut(C);
    Inc(K);
    C := KMRB(A + K);
  End;
End;

Function KDec(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  KDec := S;
End;

{ nombre non signe V dans la base B (2 a 36) }
Function KBase(V, B : LongInt) : String;
Const D : String[36] = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
Var S : String; Q, Rr, H : LongInt;
Begin
  If (B < 2) Or (B > 36) Then B := 10;
  S := '';
  If V < 0 Then
  Begin
    { premier chiffre : division non signee par moitie }
    H := (V Shr 1) And $7FFFFFFF;
    Q := (H Div B) Shl 1;
    Rr := V - Q * B;
    While (Rr < 0) Or (Rr >= B) Do
      If Rr < 0 Then Begin Dec(Q); Rr := Rr + B; End
      Else Begin Inc(Q); Rr := Rr - B; End;
    S := D[Rr + 1];
    V := Q;
    If V = 0 Then Begin KBase := S; Exit; End;
  End;
  Repeat
    S := D[(V Mod B) + 1] + S;
    V := V Div B;
  Until V = 0;
  KBase := S;
End;

{ une ligne de la file d'entree (avec echo) dans S ; False : pas encore }
Function KReadLine(Var S : String) : Boolean;
Var C : LongInt;
Begin
  KReadLine := False;
  S := '';
  If Not InHasLine Then Exit;
  Repeat
    C := ConIn;
    If (C < 0) Or (C = 13) Or (C = 10) Then Break;
    If C = 8 Then
    Begin
      If S <> '' Then Delete(S, Length(S), 1);
    End
    Else If Length(S) < 80 Then S := S + Chr(C);
  Until False;
  If KEcho Then
  Begin
    ConStr(S);
    ConOut(13); ConOut(10);
  End;
  KReadLine := True;
End;

Function KNumOf(S : String) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(S), V, E);
  If E <> 0 Then V := 0;
  KNumOf := V;
End;

{ TRAP #15 a la Easy68K (tache dans D0.B) ; False : attendre une entree }
Function KTrap15 : Boolean;
Var T, K, N, C : LongInt; S : String;
Begin
  KTrap15 := True;
  T := KR[0] And $FF;
  Case T Of
    0, 1 : Begin
             N := KR[1] And $FFFF;
             For K := 0 To N - 1 Do
             Begin
               C := KMRB(KR[9] + K);
               If C = 0 Then Break;
               ConOut(C);
             End;
             If T = 0 Then Begin ConOut(13); ConOut(10); End;
           End;
    2 : Begin
          If Not KReadLine(S) Then
          Begin
            KTrap15 := False;
            Exit;
          End;
          For K := 1 To Length(S) Do KMWB(KR[9] + K - 1, Ord(S[K]));
          KMWB(KR[9] + Length(S), 0);
          KR[1] := (KR[1] And $FFFF0000) Or Length(S);
        End;
    3 : ConStr(KDec(KR[1]));
    4 : Begin
          If Not KReadLine(S) Then
          Begin
            KTrap15 := False;
            Exit;
          End;
          KR[1] := KNumOf(S);
        End;
    5 : Begin
          C := ConIn;
          If C < 0 Then
          Begin
            KTrap15 := False;
            Exit;
          End;
          If C = 10 Then C := 13;
          If KEcho Then
          Begin
            ConOut(C);
            If C = 13 Then ConOut(10);
          End;
          KR[1] := (KR[1] And $FFFFFF00) Or C;
        End;
    6 : ConOut(KR[1]);
    7 : If InAvail Then KR[1] := (KR[1] And $FFFFFF00) Or 1 Else KR[1] := KR[1] And $FFFFFF00;
    8 : KR[1] := (KTicks Div 10) Mod 8640000;
    9 : Begin SimExit := 0; SimHalt(Acc('fin du programme (TRAP #15, t^ache 9)')); End;
    11 : If (KR[1] And $FFFF) = $FF00 Then ConClear;
    12 : KEcho := (KR[1] And $FF) <> 0;
    13 : Begin KPutZ(KR[9]); ConOut(13); ConOut(10); End;
    14 : KPutZ(KR[9]);
    15 : ConStr(KBase(KR[1], KR[2] And $FF));
    17 : Begin KPutZ(KR[9]); ConStr(KDec(KR[1])); End;
    18 : Begin
           If Not InHasLine Then
           Begin
             KTrap15 := False;
             Exit;
           End;
           KPutZ(KR[9]);
           If KReadLine(S) Then KR[1] := KNumOf(S);
         End;
  Else
    SimError(Acc('TRAP #15 : t^ache ') + IStr(T) + Acc(' non simul^ee'));
  End;
End;

{ TRAP #1 (GEMDOS) et #13 (BIOS) de l'Atari ST ; False : attendre }
Function KTrapTos(N : LongInt) : Boolean;
Var F, C : LongInt;
Begin
  KTrapTos := True;
  F := KMRW(KR[15]);
  If N = 13 Then
  Begin
    If F = 3 Then ConOut(KMRW(KR[15] + 4))
    Else If F = 2 Then
    Begin
      C := ConIn;
      If C < 0 Then Begin KTrapTos := False; Exit; End;
      KR[0] := C;
    End
    Else If F = 1 Then
    Begin
      If InAvail Then KR[0] := -1 Else KR[0] := 0;
    End;
    Exit;
  End;
  Case F Of
    0 : Begin SimExit := 0; SimHalt('fin du programme (Pterm0)'); End;
    1 : Begin
          C := ConIn;
          If C < 0 Then Begin KTrapTos := False; Exit; End;
          If C = 10 Then C := 13;
          ConOut(C);
          If C = 13 Then ConOut(10);
          KR[0] := C;
        End;
    2 : ConOut(KMRW(KR[15] + 2));
    9 : KPutZ(KMRL(KR[15] + 2));
    11 : If InAvail Then KR[0] := -1 Else KR[0] := 0;
    $4C : Begin SimExit := KMRW(KR[15] + 2); SimHalt('fin du programme (Pterm ' + IStr(SimExit) + ')'); End;
  Else
    KR[0] := 0;
  End;
End;

Procedure KTrap;
Var N : LongInt; Ok : Boolean;
Begin
  N := KOp And 15;
  If N = 15 Then Ok := KTrap15
  Else If (N = 1) Or (N = 13) Then Ok := KTrapTos(N)
  Else
  Begin
    KException(32 + N, KPC);
    Exit;
  End;
  If Not Ok Then
  Begin
    KPC := KOpPC;
    SimWaitInput;
  End;
End;

Function KSx8(V : LongInt) : LongInt;
Begin
  V := V And $FF;
  If V >= $80 Then V := V - $100;
  KSx8 := V;
End;

Function KSx16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  KSx16 := V;
End;

Type
  KTOpProc = Procedure;
  KTOpTab = Array[0..65535] Of KTOpProc;
  KPOpTab = ^KTOpTab;

Var
  KOpTab : KPOpTab;

Const
  KShTab : Array[0..4] Of LongInt = (0, 24, 16, 0, 0);
  KMskTab : Array[0..4] Of LongInt = (0, $FF, $FFFF, 0, -1);

Function KGetSR : LongInt;
Begin
  KGetSR := (KSrT Shl 15) Or (KSrS Shl 13) Or (KSrIpl Shl 8) Or (KFX Shl 4) Or (KFN Shl 3) Or (KFZ Shl 2) Or (KFV Shl 1) Or KFC;
End;

Procedure KSetCCR(V : LongInt);
Begin
  KFX := (V Shr 4) And 1; KFN := (V Shr 3) And 1; KFZ := (V Shr 2) And 1;
  KFV := (V Shr 1) And 1; KFC := V And 1;
End;

Procedure KSetSR(V : LongInt);
Var S, T : LongInt;
Begin
  KSetCCR(V);
  KSrT := (V Shr 15) And 1;
  KSrIpl := (V Shr 8) And 7;
  S := (V Shr 13) And 1;
  If S <> KSrS Then
  Begin
    T := KR[15]; KR[15] := KOSP; KOSP := T;
    KSrS := S;
  End;
End;

Function KGetUSP : LongInt;
Begin
  If KSrS <> 0 Then KGetUSP := KOSP Else KGetUSP := KR[15];
End;

Function KGetSSP : LongInt;
Begin
  If KSrS <> 0 Then KGetSSP := KR[15] Else KGetSSP := KOSP;
End;

Procedure KSetUSP(V : LongInt);
Begin
  If KSrS <> 0 Then KOSP := V Else KR[15] := V;
End;

Procedure KSetSSP(V : LongInt);
Begin
  If KSrS <> 0 Then KR[15] := V Else KOSP := V;
End;

Function KFetch16 : LongInt;
Begin
  KFetch16 := KMRW(KPC);
  KPC := KPC + 2;
End;

Function KFetch32 : LongInt;
Var H : LongInt;
Begin
  H := KMRW(KPC);
  KFetch32 := (H Shl 16) Or KMRW(KPC + 2);
  KPC := KPC + 4;
End;

Procedure KPush32(V : LongInt);
Begin
  KR[15] := KR[15] - 4;
  KMWL(KR[15], V);
End;

Procedure KPush16(V : LongInt);
Begin
  KR[15] := KR[15] - 2;
  KMWW(KR[15], V);
End;

Function KPop32 : LongInt;
Begin
  KPop32 := KMRL(KR[15]);
  KR[15] := KR[15] + 4;
End;

Function KPop16 : LongInt;
Begin
  KPop16 := KMRW(KR[15]);
  KR[15] := KR[15] + 2;
End;

{ ---- exceptions ---- }

Procedure KCpuError(S : String);
Begin
  If Not KCpuHalt Then KCpuMsg := S;
  KCpuHalt := True;
  SimError(S);
End;

Procedure KException(Vec, RetPC : LongInt);
Var Old, T : LongInt;
Begin
  If KMRL(Vec * 4) = 0 Then
  Begin
    KPC := KOpPC;
    Case Vec Of
      2 : KCpuError('erreur de bus');
      3 : KCpuError('erreur d''adresse');
      4 : KCpuError(Acc('instruction ill^egale $') + H4(KOp));
      5 : KCpuError(Acc('division par z^ero'));
      6 : KCpuError('CHK : hors des bornes');
      7 : KCpuError('TRAPV : d' + #130 + 'bordement');
      8 : KCpuError(Acc('instruction privil^egi^ee'));
      10, 11 : KCpuError('code de ligne A/F $' + H4(KOp));
    Else
      KCpuError('exception ' + IStr(Vec) + Acc(' (vecteur non initialis^e)'));
    End;
    Exit;
  End;
  Old := KGetSR;
  If KSrS = 0 Then
  Begin
    T := KR[15]; KR[15] := KOSP; KOSP := T;
    KSrS := 1;
  End;
  KSrT := 0;
  KPush32(RetPC);
  KPush16(Old);
  KPC := KMRL(Vec * 4);
  Inc(KCyc, 26);
  If KFault <> 0 Then
  Begin
    KCpuError('Double erreur de bus (exception ' + IStr(Vec) + ')');
    KFault := 0;
  End;
  KCpuStop := False;
End;

{ groupe 0 : erreur de bus ou d'adresse }
Procedure KFaultException;
Var Old, T, Vec, Adr, Wr : LongInt;
Begin
  If KMRL(KFault * 4) = 0 Then
  Begin
    If KFault = KFLT_ADR Then KCpuError(Acc('erreur d''adresse ^a $') + H8(KFaultAdr) + ' (PC $' + H8(KOpPC) + ')')
    Else KCpuError(Acc('erreur de bus ^a $') + H8(KFaultAdr) + ' (PC $' + H8(KOpPC) + ')');
    KFault := 0;
    KPC := KOpPC;
    Exit;
  End;
  Vec := KFault; Adr := KFaultAdr; Wr := KFaultWr;
  KFault := 0;
  Old := KGetSR;
  If KSrS = 0 Then
  Begin
    T := KR[15]; KR[15] := KOSP; KOSP := T;
    KSrS := 1;
  End;
  KSrT := 0;
  KPush32(KOpPC + 2);
  KPush16(Old);
  KPush16(KOp);
  KPush32(Adr);
  If Wr <> 0 Then KPush16($05) Else KPush16($15);
  KPC := KMRL(Vec * 4);
  Inc(KCyc, 50);
  If KFault <> 0 Then
  Begin
    KCpuError('Double erreur de bus a $' + H8(Adr) + ' (PC $' + H8(KOpPC) + ')');
    KFault := 0;
  End;
End;

Procedure KIllegal;
Begin
  KPC := KOpPC;
  If (KOp And $F000) = $A000 Then KException(10, KOpPC)
  Else If (KOp And $F000) = $F000 Then KException(11, KOpPC)
  Else KException(4, KOpPC);
End;

Procedure KPrivilege;
Begin
  KException(8, KOpPC);
End;

{ ---- adresses effectives ---- }

Function KIndexEA(Base : LongInt) : LongInt;
Var E, X : LongInt;
Begin
  E := KFetch16;
  X := KR[(E Shr 12) And 15];
  If (E And $800) = 0 Then X := KSx16(X);
  KIndexEA := Base + KSx8(E) + X;
  Inc(KCyc, 2);
End;

Procedure KCalcEA(M, Rg, Sz : LongInt);
Var B : LongInt;
Begin
  Case M Of
    0 : Begin KEaK := 0; KEaA := Rg; End;
    1 : Begin KEaK := 1; KEaA := Rg; End;
    2 : Begin KEaK := 2; KEaA := KR[8 + Rg]; End;
    3 : Begin
          KEaK := 2; KEaA := KR[8 + Rg];
          If (Rg = 7) And (Sz = 1) Then KR[15] := KR[15] + 2 Else KR[8 + Rg] := KR[8 + Rg] + Sz;
        End;
    4 : Begin
          KEaK := 2;
          If (Rg = 7) And (Sz = 1) Then KR[15] := KR[15] - 2 Else KR[8 + Rg] := KR[8 + Rg] - Sz;
          KEaA := KR[8 + Rg];
          Inc(KCyc, 2);
        End;
    5 : Begin KEaK := 2; KEaA := KR[8 + Rg] + KSx16(KFetch16); End;
    6 : Begin KEaK := 2; KEaA := KIndexEA(KR[8 + Rg]); End;
  Else
    KEaK := 2;
    Case Rg Of
      0 : KEaA := KSx16(KFetch16);
      1 : KEaA := KFetch32;
      2 : Begin B := KPC; KEaA := B + KSx16(KFetch16); End;
      3 : Begin B := KPC; KEaA := KIndexEA(B); End;
    Else
      KEaK := 3;
      If Sz = 4 Then KEaA := KFetch32
      Else If Sz = 2 Then KEaA := KFetch16
      Else KEaA := KFetch16 And $FF;
    End;
  End;
End;

Function KLoadEA(Sz : LongInt) : LongInt;
Begin
  Case KEaK Of
    0 : If Sz = 4 Then KLoadEA := KR[KEaA] Else KLoadEA := KR[KEaA] And KMskTab[Sz];
    1 : If Sz = 4 Then KLoadEA := KR[8 + KEaA] Else KLoadEA := KR[8 + KEaA] And KMskTab[Sz];
    2 : If Sz = 1 Then KLoadEA := KMRB(KEaA) Else If Sz = 2 Then KLoadEA := KMRW(KEaA) Else KLoadEA := KMRL(KEaA);
  Else
    KLoadEA := KEaA;
  End;
End;

Procedure KStoreEA(Sz, V : LongInt);
Begin
  Case KEaK Of
    0 : If Sz = 4 Then KR[KEaA] := V
        Else If Sz = 2 Then KR[KEaA] := (KR[KEaA] And LongInt($FFFF0000)) Or (V And $FFFF)
        Else KR[KEaA] := (KR[KEaA] And LongInt($FFFFFF00)) Or (V And $FF);
    1 : KR[8 + KEaA] := V;
    2 : If Sz = 1 Then KMWB(KEaA, V) Else If Sz = 2 Then KMWW(KEaA, V) Else KMWL(KEaA, V);
  End;
End;

Function KReadEA(M, Rg, Sz : LongInt) : LongInt;
Begin
  KCalcEA(M, Rg, Sz);
  KReadEA := KLoadEA(Sz);
End;

Procedure KSetDn(N, Sz, V : LongInt);
Begin
  If Sz = 4 Then KR[N] := V
  Else If Sz = 2 Then KR[N] := (KR[N] And LongInt($FFFF0000)) Or (V And $FFFF)
  Else KR[N] := (KR[N] And LongInt($FFFFFF00)) Or (V And $FF);
End;

{ ---- unite arithmetique ---- }

Procedure KFlagsLogic(V, Sz : LongInt);
Var T : LongInt;
Begin
  T := V Shl KShTab[Sz];
  KFN := (T Shr 31) And 1;
  If T = 0 Then KFZ := 1 Else KFZ := 0;
  KFV := 0; KFC := 0;
End;

Function KDoAdd(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := KShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := A + B;
  KFC := (((A And B) Or ((Not X) And (A Or B))) Shr 31) And 1;
  KFV := (((A Xor X) And (B Xor X)) Shr 31) And 1;
  KFN := (X Shr 31) And 1;
  If X = 0 Then KFZ := 1 Else KFZ := 0;
  KFX := KFC;
  KDoAdd := X Shr Sh;
End;

Function KDoSub(S, D, Sz : LongInt) : LongInt;       { D - S }
Var Sh, A, B, X : LongInt;
Begin
  Sh := KShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A;
  KFC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  KFV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  KFN := (X Shr 31) And 1;
  If X = 0 Then KFZ := 1 Else KFZ := 0;
  KFX := KFC;
  KDoSub := X Shr Sh;
End;

Procedure KDoCmp(S, D, Sz : LongInt);
Var Sh, A, B, X : LongInt;
Begin
  Sh := KShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A;
  KFC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  KFV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  KFN := (X Shr 31) And 1;
  If X = 0 Then KFZ := 1 Else KFZ := 0;
End;

Function KDoAddX(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := KShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := A + B + (KFX Shl Sh);
  KFC := (((A And B) Or ((Not X) And (A Or B))) Shr 31) And 1;
  KFV := (((A Xor X) And (B Xor X)) Shr 31) And 1;
  KFN := (X Shr 31) And 1;
  If X <> 0 Then KFZ := 0;
  KFX := KFC;
  KDoAddX := X Shr Sh;
End;

Function KDoSubX(S, D, Sz : LongInt) : LongInt;
Var Sh, A, B, X : LongInt;
Begin
  Sh := KShTab[Sz];
  A := S Shl Sh; B := D Shl Sh; X := B - A - (KFX Shl Sh);
  KFC := (((A And (Not B)) Or (X And (Not B)) Or (A And X)) Shr 31) And 1;
  KFV := (((A Xor B) And (X Xor B)) Shr 31) And 1;
  KFN := (X Shr 31) And 1;
  If X <> 0 Then KFZ := 0;
  KFX := KFC;
  KDoSubX := X Shr Sh;
End;

Function KCondOk(C : LongInt) : Boolean;
Begin
  Case C Of
    0 : KCondOk := True;
    1 : KCondOk := False;
    2 : KCondOk := (KFC = 0) And (KFZ = 0);
    3 : KCondOk := (KFC <> 0) Or (KFZ <> 0);
    4 : KCondOk := KFC = 0;
    5 : KCondOk := KFC <> 0;
    6 : KCondOk := KFZ = 0;
    7 : KCondOk := KFZ <> 0;
    8 : KCondOk := KFV = 0;
    9 : KCondOk := KFV <> 0;
    10 : KCondOk := KFN = 0;
    11 : KCondOk := KFN <> 0;
    12 : KCondOk := KFN = KFV;
    13 : KCondOk := KFN <> KFV;
    14 : KCondOk := (KFZ = 0) And (KFN = KFV);
  Else
    KCondOk := (KFZ <> 0) Or (KFN <> KFV);
  End;
End;

{ ---- champs du code d'operation ---- }

Function KOpSz : LongInt;          { bits 7-6 : 00 octet, 01 mot, 10 long }
Begin
  Case (KOp Shr 6) And 3 Of
    0 : KOpSz := 1;
    1 : KOpSz := 2;
  Else
    KOpSz := 4;
  End;
End;

{ ==================================================================== }
{ Instructions                                                          }
{ ==================================================================== }

Procedure KIIllegal;
Begin
  KIllegal;
End;

{ ORI, ANDI, SUBI, ADDI, EORI, CMPI }
Procedure KIImm;
Var Sz, S, D, V, K : LongInt;
Begin
  Sz := KOpSz;
  If Sz = 4 Then S := KFetch32 Else If Sz = 2 Then S := KFetch16 Else S := KFetch16 And $FF;
  KCalcEA((KOp Shr 3) And 7, KOp And 7, Sz);
  D := KLoadEA(Sz);
  K := (KOp Shr 9) And 7;
  Case K Of
    0 : Begin V := D Or S; KFlagsLogic(V, Sz); KStoreEA(Sz, V); End;
    1 : Begin V := D And S; KFlagsLogic(V, Sz); KStoreEA(Sz, V); End;
    2 : KStoreEA(Sz, KDoSub(S, D, Sz));
    3 : KStoreEA(Sz, KDoAdd(S, D, Sz));
    5 : Begin V := D Xor S; KFlagsLogic(V, Sz); KStoreEA(Sz, V); End;
    6 : KDoCmp(S, D, Sz);
  End;
  If (Sz = 4) And (KEaK = 0) Then Inc(KCyc, 4);
End;

{ ORI/ANDI/EORI vers CCR et SR }
Procedure KIImmSR;
Var V, K : LongInt;
Begin
  V := KFetch16;
  K := (KOp Shr 9) And 7;
  If (KOp And $40) <> 0 Then
  Begin
    If KSrS = 0 Then
    Begin
      KPrivilege;
      Exit;
    End;
    Case K Of
      0 : KSetSR(KGetSR Or V);
      1 : KSetSR(KGetSR And V);
      5 : KSetSR(KGetSR Xor V);
    End;
  End
  Else
    Case K Of
      0 : KSetCCR(KGetSR Or (V And $1F));
      1 : KSetCCR(KGetSR And (V Or $FF00));
      5 : KSetCCR(KGetSR Xor (V And $1F));
    End;
  Inc(KCyc, 12);
End;

{ BTST/BCHG/BCLR/BSET : bit dans Dn (dynamique) ou immediat }
Procedure KIBit;
Var B, M, V, Kind : LongInt;
Begin
  If (KOp And $100) <> 0 Then B := KR[(KOp Shr 9) And 7] Else B := KFetch16;
  Kind := (KOp Shr 6) And 3;
  If ((KOp Shr 3) And 7) = 0 Then
  Begin
    B := B And 31;
    M := LongInt(1) Shl B;
    V := KR[KOp And 7];
    If (V And M) = 0 Then KFZ := 1 Else KFZ := 0;
    Case Kind Of
      1 : KR[KOp And 7] := V Xor M;
      2 : KR[KOp And 7] := V And Not M;
      3 : KR[KOp And 7] := V Or M;
    End;
    Inc(KCyc, 2);
  End
  Else
  Begin
    B := B And 7;
    M := 1 Shl B;
    KCalcEA((KOp Shr 3) And 7, KOp And 7, 1);
    V := KLoadEA(1);
    If (V And M) = 0 Then KFZ := 1 Else KFZ := 0;
    Case Kind Of
      1 : KStoreEA(1, V Xor M);
      2 : KStoreEA(1, V And Not M);
      3 : KStoreEA(1, V Or M);
    End;
  End;
End;

Procedure KIMovep;
Var A, Dn, V : LongInt;
Begin
  A := KR[8 + (KOp And 7)] + KSx16(KFetch16);
  Dn := (KOp Shr 9) And 7;
  Case (KOp Shr 6) And 3 Of
    0 : KR[Dn] := (KR[Dn] And LongInt($FFFF0000)) Or (KMRB(A) Shl 8) Or KMRB(A + 2);
    1 : KR[Dn] := (KMRB(A) Shl 24) Or (KMRB(A + 2) Shl 16) Or (KMRB(A + 4) Shl 8) Or KMRB(A + 6);
    2 : Begin
          V := KR[Dn];
          KMWB(A, V Shr 8); KMWB(A + 2, V);
        End;
    3 : Begin
          V := KR[Dn];
          KMWB(A, V Shr 24); KMWB(A + 2, V Shr 16); KMWB(A + 4, V Shr 8); KMWB(A + 6, V);
        End;
  End;
End;

{ MOVE.B/.W/.L }
Procedure KIMove;
Var Sz, V : LongInt;
Begin
  Case (KOp Shr 12) And 3 Of
    1 : Sz := 1;
    3 : Sz := 2;
  Else
    Sz := 4;
  End;
  V := KReadEA((KOp Shr 3) And 7, KOp And 7, Sz);
  KCalcEA((KOp Shr 6) And 7, (KOp Shr 9) And 7, Sz);
  KStoreEA(Sz, V);
  KFlagsLogic(V, Sz);
End;

Procedure KIMovea;
Var V : LongInt;
Begin
  If (KOp And $1000) <> 0 Then V := KSx16(KReadEA((KOp Shr 3) And 7, KOp And 7, 2))
  Else V := KReadEA((KOp Shr 3) And 7, KOp And 7, 4);
  KR[8 + ((KOp Shr 9) And 7)] := V;
End;

{ NEGX, CLR, NEG, NOT }
Procedure KIUnary;
Var Sz, V : LongInt;
Begin
  Sz := KOpSz;
  KCalcEA((KOp Shr 3) And 7, KOp And 7, Sz);
  Case (KOp Shr 9) And 7 Of
    0 : Begin V := KLoadEA(Sz); KStoreEA(Sz, KDoSubX(V, 0, Sz)); End;
    1 : Begin
          If KEaK = 2 Then V := KLoadEA(Sz);
          KStoreEA(Sz, 0);
          KFN := 0; KFZ := 1; KFV := 0; KFC := 0;
        End;
    2 : Begin V := KLoadEA(Sz); KStoreEA(Sz, KDoSub(V, 0, Sz)); End;
    3 : Begin V := Not KLoadEA(Sz); KFlagsLogic(V, Sz); KStoreEA(Sz, V); End;
  End;
  If (Sz = 4) And (KEaK = 0) Then Inc(KCyc, 2);
End;

Procedure KIMoveFromSR;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 2);
  If KEaK = 2 Then KMRW(KEaA);
  KStoreEA(2, KGetSR);
End;

Procedure KIMoveToCCR;
Begin
  KSetCCR(KReadEA((KOp Shr 3) And 7, KOp And 7, 2));
  Inc(KCyc, 8);
End;

Procedure KIMoveToSR;
Var V : LongInt;
Begin
  If KSrS = 0 Then
  Begin
    KPrivilege;
    Exit;
  End;
  V := KReadEA((KOp Shr 3) And 7, KOp And 7, 2);
  KSetSR(V);
  Inc(KCyc, 8);
End;

Procedure KINbcd;
Var D, Res, Vv : LongInt;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 1);
  D := KLoadEA(1);
  Res := ($9A - D - KFX) And $FF;
  If Res <> $9A Then
  Begin
    Vv := Not Res;
    If (Res And $0F) = $0A Then Res := (Res And $F0) + $10;
    Res := Res And $FF;
    KFV := ((Vv And Res) Shr 7) And 1;
    KStoreEA(1, Res);
    If Res <> 0 Then KFZ := 0;
    KFC := 1; KFX := 1;
  End
  Else
  Begin
    KFV := 0; KFC := 0; KFX := 0;
  End;
  KFN := (Res Shr 7) And 1;
End;

Procedure KISwap;
Var V, N : LongInt;
Begin
  N := KOp And 7;
  V := KR[N];
  V := ((V Shr 16) And $FFFF) Or (V Shl 16);
  KR[N] := V;
  KFlagsLogic(V, 4);
End;

Procedure KIPea;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 4);
  KPush32(KEaA);
End;

Procedure KIExt;
Var N, V : LongInt;
Begin
  N := KOp And 7;
  If (KOp And $40) = 0 Then
  Begin
    V := KSx8(KR[N]) And $FFFF;
    KR[N] := (KR[N] And LongInt($FFFF0000)) Or V;
    KFlagsLogic(V, 2);
  End
  Else
  Begin
    V := KSx16(KR[N]);
    KR[N] := V;
    KFlagsLogic(V, 4);
  End;
End;

Procedure KIMovemToMem;
Var Mask, Sz, M, Rg, A, I : LongInt;
Begin
  Mask := KFetch16;
  If (KOp And $40) <> 0 Then Sz := 4 Else Sz := 2;
  M := (KOp Shr 3) And 7; Rg := KOp And 7;
  If M = 4 Then
  Begin
    A := KR[8 + Rg];
    For I := 0 To 15 Do
      If (Mask And (1 Shl I)) <> 0 Then
      Begin
        A := A - Sz;
        If Sz = 4 Then KMWL(A, KR[15 - I]) Else KMWW(A, KR[15 - I]);
      End;
    KR[8 + Rg] := A;
  End
  Else
  Begin
    KCalcEA(M, Rg, Sz);
    A := KEaA;
    For I := 0 To 15 Do
      If (Mask And (1 Shl I)) <> 0 Then
      Begin
        If Sz = 4 Then KMWL(A, KR[I]) Else KMWW(A, KR[I]);
        A := A + Sz;
      End;
  End;
End;

Procedure KIMovemToReg;
Var Mask, Sz, M, Rg, A, I : LongInt;
Begin
  Mask := KFetch16;
  If (KOp And $40) <> 0 Then Sz := 4 Else Sz := 2;
  M := (KOp Shr 3) And 7; Rg := KOp And 7;
  If M = 3 Then A := KR[8 + Rg]
  Else
  Begin
    KCalcEA(M, Rg, Sz);
    A := KEaA;
  End;
  For I := 0 To 15 Do
    If (Mask And (1 Shl I)) <> 0 Then
    Begin
      If Sz = 4 Then KR[I] := KMRL(A) Else KR[I] := KSx16(KMRW(A));
      A := A + Sz;
    End;
  If M = 3 Then KR[8 + Rg] := A;
End;

Procedure KITst;
Var Sz : LongInt;
Begin
  Sz := KOpSz;
  KFlagsLogic(KReadEA((KOp Shr 3) And 7, KOp And 7, Sz), Sz);
End;

Procedure KITas;
Var V : LongInt;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 1);
  V := KLoadEA(1);
  KFlagsLogic(V, 1);
  KStoreEA(1, V Or $80);
End;


Procedure KITrap;
Begin
  KTrap;
End;

Procedure KILink;
Var Rg, D : LongInt;
Begin
  Rg := KOp And 7;
  D := KSx16(KFetch16);
  KPush32(KR[8 + Rg]);
  KR[8 + Rg] := KR[15];
  KR[15] := KR[15] + D;
End;

Procedure KIUnlk;
Var Rg : LongInt;
Begin
  Rg := KOp And 7;
  KR[15] := KR[8 + Rg];
  KR[8 + Rg] := KPop32;
End;

Procedure KIMoveUsp;
Begin
  If KSrS = 0 Then
  Begin
    KPrivilege;
    Exit;
  End;
  If (KOp And 8) = 0 Then KOSP := KR[8 + (KOp And 7)]
  Else KR[8 + (KOp And 7)] := KOSP;
End;

Procedure KIMisc4E7;
Var V, N : LongInt;
Begin
  Case KOp And 7 Of
    0 : If KSrS = 0 Then KPrivilege Else Inc(KCyc, 128);   { RESET }
    1 : ;                                               { NOP }
    2 : Begin                                           { STOP }
          If KSrS = 0 Then KPrivilege
          Else
          Begin
            V := KFetch16;
            KSetSR(V);
            KCpuStop := True;
          End;
        End;
    3 : Begin                                           { RTE }
          If KSrS = 0 Then KPrivilege
          Else
          Begin
            V := KPop16;
            N := KPop32;
            KPC := N;
            KSetSR(V);
          End;
        End;
    5 : KPC := KPop32;                                    { RTS }
    6 : If KFV <> 0 Then KException(7, KPC);               { TRAPV }
    7 : Begin                                           { RTR }
          V := KPop16;
          KSetCCR(V);
          KPC := KPop32;
        End;
  Else
    KIllegal;
  End;
End;

Procedure KIJsr;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 4);
  KPush32(KPC);
  KPC := KEaA;
End;

Procedure KIJmp;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 4);
  KPC := KEaA;
End;

Procedure KIChk;
Var B, V : LongInt;
Begin
  B := KSx16(KReadEA((KOp Shr 3) And 7, KOp And 7, 2));
  V := KSx16(KR[(KOp Shr 9) And 7]);
  If V < 0 Then
  Begin
    KFN := 1;
    KException(6, KPC);
  End
  Else If V > B Then
  Begin
    KFN := 0;
    KException(6, KPC);
  End;
  Inc(KCyc, 6);
End;

Procedure KILea;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 4);
  KR[8 + ((KOp Shr 9) And 7)] := KEaA;
End;

{ ADDQ, SUBQ }
Procedure KIAddq;
Var Sz, K, V : LongInt;
Begin
  K := (KOp Shr 9) And 7;
  If K = 0 Then K := 8;
  Sz := KOpSz;
  If ((KOp Shr 3) And 7) = 1 Then
  Begin
    If (KOp And $100) <> 0 Then KR[8 + (KOp And 7)] := KR[8 + (KOp And 7)] - K
    Else KR[8 + (KOp And 7)] := KR[8 + (KOp And 7)] + K;
    Inc(KCyc, 4);
    Exit;
  End;
  KCalcEA((KOp Shr 3) And 7, KOp And 7, Sz);
  V := KLoadEA(Sz);
  If (KOp And $100) <> 0 Then KStoreEA(Sz, KDoSub(K, V, Sz)) Else KStoreEA(Sz, KDoAdd(K, V, Sz));
  If (Sz = 4) And (KEaK = 0) Then Inc(KCyc, 4);
End;

Procedure KIScc;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 1);
  If KEaK = 2 Then KMRB(KEaA);
  If KCondOk((KOp Shr 8) And 15) Then KStoreEA(1, $FF) Else KStoreEA(1, 0);
End;

Procedure KIDbcc;
Var D, N, V : LongInt;
Begin
  D := KSx16(KFetch16);
  If Not KCondOk((KOp Shr 8) And 15) Then
  Begin
    N := KOp And 7;
    V := (KR[N] - 1) And $FFFF;
    KR[N] := (KR[N] And LongInt($FFFF0000)) Or V;
    If V <> $FFFF Then
    Begin
      KPC := KOpPC + 2 + D;
      Inc(KCyc, 2);
    End;
  End;
End;

Procedure KIBcc;
Var D, C : LongInt;
Begin
  D := KOp And $FF;
  If D = 0 Then D := KSx16(KFetch16) Else D := KSx8(D);
  C := (KOp Shr 8) And 15;
  If C = 1 Then
  Begin
    KPush32(KPC);
    KPC := KOpPC + 2 + D;
  End
  Else If KCondOk(C) Then
  Begin
    KPC := KOpPC + 2 + D;
    Inc(KCyc, 2);
  End;
End;

Procedure KIMoveq;
Var V : LongInt;
Begin
  V := KSx8(KOp);
  KR[(KOp Shr 9) And 7] := V;
  KFlagsLogic(V, 4);
End;

{ OR, AND, EOR (Dn <op> <ea>) }
Procedure KILogic;
Var Sz, S, D, V, K : LongInt;
Begin
  Sz := KOpSz;
  K := (KOp Shr 12) And 15;
  KCalcEA((KOp Shr 3) And 7, KOp And 7, Sz);
  If ((KOp And $100) <> 0) Or (K = $B) Then
  Begin
    S := KR[(KOp Shr 9) And 7];
    D := KLoadEA(Sz);
    Case K Of
      8 : V := D Or S;
      $C : V := D And S;
    Else
      V := D Xor S;
    End;
    KFlagsLogic(V, Sz);
    KStoreEA(Sz, V);
  End
  Else
  Begin
    S := KLoadEA(Sz);
    D := KR[(KOp Shr 9) And 7];
    If K = 8 Then V := D Or S Else V := D And S;
    KFlagsLogic(V, Sz);
    KSetDn((KOp Shr 9) And 7, Sz, V);
    If Sz = 4 Then Inc(KCyc, 2);
  End;
End;

{ ADD, SUB (forme <ea>,Dn ou Dn,<ea>) }
Procedure KIAddSub;
Var Sz, S, D, N : LongInt; IsSub : Boolean;
Begin
  Sz := KOpSz;
  IsSub := ((KOp Shr 12) And 15) = 9;
  N := (KOp Shr 9) And 7;
  KCalcEA((KOp Shr 3) And 7, KOp And 7, Sz);
  If (KOp And $100) <> 0 Then
  Begin
    S := KR[N];
    D := KLoadEA(Sz);
    If IsSub Then KStoreEA(Sz, KDoSub(S, D, Sz)) Else KStoreEA(Sz, KDoAdd(S, D, Sz));
  End
  Else
  Begin
    S := KLoadEA(Sz);
    D := KR[N];
    If IsSub Then KSetDn(N, Sz, KDoSub(S, D, Sz)) Else KSetDn(N, Sz, KDoAdd(S, D, Sz));
    If Sz = 4 Then Inc(KCyc, 2);
  End;
End;

Procedure KIAddaSuba;
Var S, N : LongInt;
Begin
  If (KOp And $100) <> 0 Then S := KReadEA((KOp Shr 3) And 7, KOp And 7, 4)
  Else S := KSx16(KReadEA((KOp Shr 3) And 7, KOp And 7, 2));
  N := 8 + ((KOp Shr 9) And 7);
  If ((KOp Shr 12) And 15) = 9 Then KR[N] := KR[N] - S Else KR[N] := KR[N] + S;
  Inc(KCyc, 4);
End;

Procedure KIAddxSubx;
Var Sz, S, D, Rx, Ry, A : LongInt;
Begin
  Sz := KOpSz;
  Rx := KOp And 7; Ry := (KOp Shr 9) And 7;
  If (KOp And 8) = 0 Then
  Begin
    S := KR[Rx]; D := KR[Ry];
    If ((KOp Shr 12) And 15) = 9 Then KSetDn(Ry, Sz, KDoSubX(S, D, Sz)) Else KSetDn(Ry, Sz, KDoAddX(S, D, Sz));
  End
  Else
  Begin
    KCalcEA(4, Rx, Sz); S := KLoadEA(Sz);
    KCalcEA(4, Ry, Sz); D := KLoadEA(Sz);
    A := KEaA;
    If ((KOp Shr 12) And 15) = 9 Then KStoreEA(Sz, KDoSubX(S, D, Sz)) Else KStoreEA(Sz, KDoAddX(S, D, Sz));
  End;
End;

Procedure KICmp;
Var Sz, S : LongInt;
Begin
  Sz := KOpSz;
  S := KReadEA((KOp Shr 3) And 7, KOp And 7, Sz);
  KDoCmp(S, KR[(KOp Shr 9) And 7], Sz);
End;

Procedure KICmpa;
Var S : LongInt;
Begin
  If (KOp And $100) <> 0 Then S := KReadEA((KOp Shr 3) And 7, KOp And 7, 4)
  Else S := KSx16(KReadEA((KOp Shr 3) And 7, KOp And 7, 2));
  KDoCmp(S, KR[8 + ((KOp Shr 9) And 7)], 4);
  Inc(KCyc, 2);
End;

Procedure KICmpm;
Var Sz, S, D : LongInt;
Begin
  Sz := KOpSz;
  S := KReadEA(3, KOp And 7, Sz);
  D := KReadEA(3, (KOp Shr 9) And 7, Sz);
  KDoCmp(S, D, Sz);
End;

Procedure KIMul;
Var S, D, V : LongInt;
Begin
  S := KReadEA((KOp Shr 3) And 7, KOp And 7, 2);
  D := KR[(KOp Shr 9) And 7];
  If (KOp And $100) = 0 Then V := (D And $FFFF) * (S And $FFFF)
  Else V := KSx16(D) * KSx16(S);
  KR[(KOp Shr 9) And 7] := V;
  KFlagsLogic(V, 4);
  Inc(KCyc, 50);
End;

Procedure KIDiv;
Var S, D, Q, Rm, N : LongInt; Dd, Qq : Int64;
Begin
  S := KReadEA((KOp Shr 3) And 7, KOp And 7, 2);
  N := (KOp Shr 9) And 7;
  D := KR[N];
  If (S And $FFFF) = 0 Then
  Begin
    KFC := 0;
    KException(5, KPC);
    Exit;
  End;
  If (KOp And $100) = 0 Then
  Begin
    S := S And $FFFF;
    If D >= 0 Then
    Begin
      Q := D Div S; Rm := D Mod S;
    End
    Else
    Begin
      Dd := D And $7FFFFFFF;
      Dd := Dd + 2147483647; Dd := Dd + 1;
      Qq := Dd Div S;
      If Qq > $FFFF Then Q := $10000 Else Q := Qq;
      Rm := Dd - Qq * S;
    End;
    If (Q > $FFFF) Or (Q < 0) Then
    Begin
      KFV := 1; KFC := 0; KFN := 1;
    End
    Else
    Begin
      KR[N] := (Rm Shl 16) Or Q;
      KFN := (Q Shr 15) And 1;
      If Q = 0 Then KFZ := 1 Else KFZ := 0;
      KFV := 0; KFC := 0;
    End;
    Inc(KCyc, 136);
  End
  Else
  Begin
    S := KSx16(S);
    If (D = LongInt($80000000)) And (S = -1) Then
    Begin
      KFV := 1; KFC := 0; KFN := 1;
    End
    Else
    Begin
      Q := D Div S; Rm := D Mod S;
      If (Q > 32767) Or (Q < -32768) Then
      Begin
        KFV := 1; KFC := 0; KFN := 1;
      End
      Else
      Begin
        KR[N] := ((Rm And $FFFF) Shl 16) Or (Q And $FFFF);
        KFN := (Q Shr 15) And 1;
        If Q = 0 Then KFZ := 1 Else KFZ := 0;
        KFV := 0; KFC := 0;
      End;
    End;
    Inc(KCyc, 154);
  End;
End;

{ ABCD, SBCD }
Procedure KIBcd;
Var S, D, Res, Vv, Rx, Ry : LongInt; Mem : Boolean;
Begin
  Rx := KOp And 7; Ry := (KOp Shr 9) And 7;
  Mem := (KOp And 8) <> 0;
  If Mem Then
  Begin
    KCalcEA(4, Rx, 1); S := KLoadEA(1);
    KCalcEA(4, Ry, 1); D := KLoadEA(1);
  End
  Else
  Begin
    S := KR[Rx] And $FF; D := KR[Ry] And $FF;
  End;
  If ((KOp Shr 12) And 15) = $C Then
  Begin
    Res := (S And $0F) + (D And $0F) + KFX;
    Vv := Not Res;
    If Res > 9 Then Res := Res + 6;
    Res := Res + (S And $F0) + (D And $F0);
    If Res > $99 Then KFC := 1 Else KFC := 0;
    If KFC <> 0 Then Res := Res - $A0;
    KFV := ((Vv And Res) Shr 7) And 1;
  End
  Else
  Begin
    Res := (D And $0F) - (S And $0F) - KFX;
    Vv := Not Res;
    If (Res > 9) Or (Res < 0) Then Res := Res - 6;
    Res := Res + (D And $F0) - (S And $F0);
    If (Res > $99) Or (Res < 0) Then KFC := 1 Else KFC := 0;
    If KFC <> 0 Then Res := Res + $A0;
    KFV := ((Vv And Res) Shr 7) And 1;
  End;
  KFX := KFC;
  Res := Res And $FF;
  KFN := (Res Shr 7) And 1;
  If Res <> 0 Then KFZ := 0;
  If Mem Then KStoreEA(1, Res) Else KSetDn(Ry, 1, Res);
End;

Procedure KIExg;
Var Rx, Ry, T : LongInt;
Begin
  Rx := (KOp Shr 9) And 7; Ry := KOp And 7;
  Case (KOp Shr 3) And $1F Of
    8 : Begin T := KR[Rx]; KR[Rx] := KR[Ry]; KR[Ry] := T; End;
    9 : Begin T := KR[8 + Rx]; KR[8 + Rx] := KR[8 + Ry]; KR[8 + Ry] := T; End;
  Else
    T := KR[Rx]; KR[Rx] := KR[8 + Ry]; KR[8 + Ry] := T;
  End;
  Inc(KCyc, 2);
End;

{ decalages et rotations ; Kind : 0 AS, 1 LS, 2 ROX, 3 RO }
Function KShift(Kind : LongInt; Left : Boolean; V, Cnt, Sz : LongInt) : LongInt;
Var Sh, X, I, Msb, Cy : LongInt;
Begin
  Sh := KShTab[Sz];
  X := V Shl Sh;
  KFV := 0;
  If Cnt = 0 Then
  Begin
    If Kind = 2 Then KFC := KFX Else KFC := 0;
  End
  Else
  Begin
    Inc(KCyc, 2 * Cnt);
    For I := 1 To Cnt Do
    Begin
      If Left Then
      Begin
        Cy := (X Shr 31) And 1;
        Case Kind Of
          0 : Begin
                X := X Shl 1;
                If ((X Shr 31) And 1) <> Cy Then KFV := 1;
              End;
          1 : X := X Shl 1;
          2 : Begin X := (X Shl 1) Or (KFX Shl Sh); KFX := Cy; End;
        Else
          X := (X Shl 1) Or (Cy Shl Sh);
        End;
      End
      Else
      Begin
        Cy := (X Shr Sh) And 1;
        Case Kind Of
          0 : Begin
                Msb := X And LongInt($80000000);
                X := ((X Shr 1) Or Msb) And (KMskTab[Sz] Shl Sh);
              End;
          1 : X := (X Shr 1) And (KMskTab[Sz] Shl Sh);
          2 : Begin X := ((X Shr 1) Or (KFX Shl 31)) And (KMskTab[Sz] Shl Sh); KFX := Cy; End;
        Else
          X := ((X Shr 1) Or (Cy Shl 31)) And (KMskTab[Sz] Shl Sh);
        End;
      End;
      KFC := Cy;
    End;
    If Kind < 2 Then KFX := KFC;
    If Kind = 2 Then KFC := KFX;
  End;
  KFN := (X Shr 31) And 1;
  If X = 0 Then KFZ := 1 Else KFZ := 0;
  KShift := X Shr Sh;
End;

Procedure KIShiftReg;
Var Sz, Cnt, N : LongInt;
Begin
  Sz := KOpSz;
  If (KOp And $20) <> 0 Then Cnt := KR[(KOp Shr 9) And 7] And 63
  Else
  Begin
    Cnt := (KOp Shr 9) And 7;
    If Cnt = 0 Then Cnt := 8;
  End;
  N := KOp And 7;
  KSetDn(N, Sz, KShift((KOp Shr 3) And 3, (KOp And $100) <> 0, KR[N] And KMskTab[Sz], Cnt, Sz));
  Inc(KCyc, 2);
  If Sz = 4 Then Inc(KCyc, 2);
End;

Procedure KIShiftMem;
Var V : LongInt;
Begin
  KCalcEA((KOp Shr 3) And 7, KOp And 7, 2);
  V := KLoadEA(2);
  KStoreEA(2, KShift((KOp Shr 9) And 3, (KOp And $100) <> 0, V, 1, 2));
End;

Procedure KILineA;
Begin
  KException(10, KOpPC);
End;

Procedure KILineF;
Begin
  KException(11, KOpPC);
End;

{ ==================================================================== }
{ Construction de la table de decodage                                  }
{ ==================================================================== }

Function KEaOk(M, Rg : LongInt) : Boolean;
Begin
  KEaOk := (M < 7) Or (Rg <= 4);
End;

Function KEaData(M, Rg : LongInt) : Boolean;
Begin
  KEaData := KEaOk(M, Rg) And (M <> 1);
End;

Function KEaAlt(M, Rg : LongInt) : Boolean;
Begin
  KEaAlt := (M < 7) Or (Rg <= 1);
End;

Function KEaDataAlt(M, Rg : LongInt) : Boolean;
Begin
  KEaDataAlt := (M <> 1) And KEaAlt(M, Rg);
End;

Function KEaMemAlt(M, Rg : LongInt) : Boolean;
Begin
  KEaMemAlt := (M >= 2) And KEaAlt(M, Rg);
End;

Function KEaCtrl(M, Rg : LongInt) : Boolean;
Begin
  KEaCtrl := (M = 2) Or (M = 5) Or (M = 6) Or ((M = 7) And (Rg <= 3));
End;

Procedure KDecode(O : LongInt; Var P : KTOpProc);
Var M, Rg, Sz, Hi, Dn, Sm, K : LongInt;
Begin
  P := KIIllegal;
  M := (O Shr 3) And 7; Rg := O And 7; Sm := (O Shr 6) And 3; Dn := (O Shr 9) And 7;
  Hi := (O Shr 12) And 15;
  Case Hi Of
    0 :
      Begin
        If ((O And $100) <> 0) And (M = 1) Then P := KIMovep
        Else If (O And $100) <> 0 Then
        Begin
          If Sm = 0 Then
          Begin
            If KEaData(M, Rg) Then P := KIBit;
          End
          Else If KEaDataAlt(M, Rg) Then P := KIBit;
        End
        Else
        Begin
          K := (O Shr 9) And 7;
          If (K = 4) Then
          Begin
            If Sm = 0 Then
            Begin
              If KEaData(M, Rg) And Not ((M = 7) And (Rg = 4)) Then P := KIBit;
            End
            Else If KEaDataAlt(M, Rg) Then P := KIBit;
          End
          Else If (K = 0) Or (K = 1) Or (K = 5) Then
          Begin
            If (O And $FF) = $3C Then P := KIImmSR
            Else If (O And $FF) = $7C Then P := KIImmSR
            Else If (Sm < 3) And KEaDataAlt(M, Rg) Then P := KIImm;
          End
          Else If (K = 2) Or (K = 3) Or (K = 6) Then
          Begin
            If (Sm < 3) And KEaDataAlt(M, Rg) Then P := KIImm;
          End;
        End;
      End;
    1, 2, 3 :
      Begin
        If Hi = 1 Then Sz := 1 Else Sz := 2;
        If KEaOk(M, Rg) And Not ((Sz = 1) And (M = 1)) Then
        Begin
          K := (O Shr 6) And 7;
          If K = 1 Then
          Begin
            If Hi <> 1 Then P := KIMovea;
          End
          Else If KEaDataAlt(K, Dn) Then P := KIMove;
        End;
      End;
    4 :
      Begin
        If (O And $1C0) = $1C0 Then
        Begin
          If KEaCtrl(M, Rg) Then P := KILea;
        End
        Else If (O And $1C0) = $180 Then
        Begin
          If KEaData(M, Rg) Then P := KIChk;
        End
        Else
          Case (O Shr 8) And 15 Of
            0, 2, 4, 6 :
              Begin
                If Sm < 3 Then
                Begin
                  If KEaDataAlt(M, Rg) Then P := KIUnary;
                End
                Else
                  Case (O Shr 8) And 15 Of
                    0 : If KEaDataAlt(M, Rg) Then P := KIMoveFromSR;
                    4 : If KEaData(M, Rg) Then P := KIMoveToCCR;
                    6 : If KEaData(M, Rg) Then P := KIMoveToSR;
                  End;
              End;
            8 :
              Case Sm Of
                0 : If KEaDataAlt(M, Rg) Then P := KINbcd;
                1 : If M = 0 Then P := KISwap Else If KEaCtrl(M, Rg) Then P := KIPea;
                2, 3 : If M = 0 Then P := KIExt
                       Else If KEaCtrl(M, Rg) And KEaAlt(M, Rg) Then P := KIMovemToMem
                       Else If M = 4 Then P := KIMovemToMem;
              End;
            $A :
              Begin
                If O = $4AFC Then P := KIIllegal
                Else If Sm = 3 Then
                Begin
                  If KEaDataAlt(M, Rg) Then P := KITas;
                End
                Else If KEaDataAlt(M, Rg) Then P := KITst;
              End;
            $C :
              If (Sm >= 2) And ((KEaCtrl(M, Rg)) Or (M = 3)) Then P := KIMovemToReg;
            $E :
              Begin
                If (O And $FFF0) = $4E40 Then P := KITrap
                Else If (O And $FFF8) = $4E50 Then P := KILink
                Else If (O And $FFF8) = $4E58 Then P := KIUnlk
                Else If (O And $FFF0) = $4E60 Then P := KIMoveUsp
                Else If (O And $FFF8) = $4E70 Then
                Begin
                  If (O And 7) <> 4 Then P := KIMisc4E7;
                End
                Else If Sm = 2 Then
                Begin
                  If KEaCtrl(M, Rg) Then P := KIJsr;
                End
                Else If Sm = 3 Then
                Begin
                  If KEaCtrl(M, Rg) Then P := KIJmp;
                End;
              End;
          End;
      End;
    5 :
      Begin
        If Sm = 3 Then
        Begin
          If M = 1 Then P := KIDbcc
          Else If KEaDataAlt(M, Rg) Then P := KIScc;
        End
        Else If KEaAlt(M, Rg) And Not ((M = 1) And (Sm = 0)) Then P := KIAddq;
      End;
    6 : P := KIBcc;
    7 : If (O And $100) = 0 Then P := KIMoveq;
    8, $C :
      Begin
        If Sm = 3 Then
        Begin
          If KEaData(M, Rg) Then
          Begin
            If Hi = 8 Then P := KIDiv Else P := KIMul;
          End;
        End
        Else If ((O And $1F0) = $100) Then P := KIBcd
        Else If (Hi = $C) And (((O And $1F8) = $140) Or ((O And $1F8) = $148) Or ((O And $1F8) = $188)) Then P := KIExg
        Else If (O And $100) = 0 Then
        Begin
          If KEaData(M, Rg) Then P := KILogic;
        End
        Else If KEaMemAlt(M, Rg) Then P := KILogic;
      End;
    9, $D :
      Begin
        If Sm = 3 Then
        Begin
          If KEaOk(M, Rg) Then P := KIAddaSuba;
        End
        Else If ((O And $130) = $100) Then P := KIAddxSubx
        Else If (O And $100) = 0 Then
        Begin
          If KEaOk(M, Rg) And Not ((Sm = 0) And (M = 1)) Then P := KIAddSub;
        End
        Else If KEaMemAlt(M, Rg) Then P := KIAddSub;
      End;
    $A : P := KILineA;
    $B :
      Begin
        If Sm = 3 Then
        Begin
          If KEaOk(M, Rg) Then P := KICmpa;
        End
        Else If (O And $100) = 0 Then
        Begin
          If KEaOk(M, Rg) And Not ((Sm = 0) And (M = 1)) Then P := KICmp;
        End
        Else If M = 1 Then P := KICmpm
        Else If KEaDataAlt(M, Rg) Then P := KILogic;
      End;
    $E :
      Begin
        If Sm = 3 Then
        Begin
          If ((O And $800) = 0) And KEaMemAlt(M, Rg) Then P := KIShiftMem;
        End
        Else P := KIShiftReg;
      End;
    $F : P := KILineF;
  End;
End;

Procedure KCpuInitTable;
Var I : LongInt; P : KTOpProc;
Begin
  If KOpTab = Nil Then KOpTab := KBigMem(SizeOf(KTOpTab));
  For I := 0 To 65535 Do
  Begin
    KDecode(I, P);
    KOpTab^[I] := P;
  End;
End;

{ une instruction }
Procedure KCpuStep;
Var P : KTOpProc; Tr : LongInt;
Begin
  Tr := KSrT;
  KOpPC := KPC;
  KOp := KMRW(KPC);
  KPC := KPC + 2;
  If KFault = 0 Then
  Begin
    P := KOpTab^[KOp];
    P;
  End;
  If KFault <> 0 Then KFaultException
  Else If Tr <> 0 Then KException(9, KPC);
  Inc(KInstrCount);
End;

Procedure KInit(Entry : LongInt);
Var K : LongInt;
Begin
  If KOpTab = Nil Then KCpuInitTable;
  For K := 0 To 15 Do KR[K] := 0;
  KR[15] := $FFFF0;
  KOSP := $FFE00;
  KSrS := 1; KSrT := 0; KSrIpl := 7;
  KFC := 0; KFV := 0; KFZ := 0; KFN := 0; KFX := 0;
  KFault := 0; KCpuStop := False; KCpuHalt := False; KCpuMsg := '';
  KEcho := True;
  If Entry < 0 Then Entry := $1000;
  KPC := Entry;
End;

Procedure KStep;
Begin
  If KOpTab = Nil Then
  Begin
    SimError(Acc('m^emoire insuffisante (table du 68000)'));
    Exit;
  End;
  KCpuStep;
  If KCpuStop Then
  Begin
    KCpuStop := False;
    SimHalt('STOP');
  End;
End;

Function KRegs(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  Case N Of
    0 : For K := 0 To 3 Do S := S + 'D' + Chr(48 + K) + '=' + H8(KR[K]) + ' ';
    1 : For K := 4 To 7 Do S := S + 'D' + Chr(48 + K) + '=' + H8(KR[K]) + ' ';
    2 : For K := 8 To 11 Do S := S + 'A' + Chr(40 + K) + '=' + H8(KR[K]) + ' ';
    3 : Begin
          For K := 12 To 15 Do S := S + 'A' + Chr(40 + K) + '=' + H8(KR[K]) + ' ';
          S := S + 'PC=' + HexN(KPC, 6);
        End;
  End;
  KRegs := S;
End;

Function KFlags : String;
Var S : String;
Begin
  S := 'SR=' + H4(KGetSR) + ' ';
  If KSrS <> 0 Then S := S + 'S' Else S := S + 'U';
  If KFX <> 0 Then S := S + ' X' Else S := S + ' -';
  If KFN <> 0 Then S := S + 'N' Else S := S + '-';
  If KFZ <> 0 Then S := S + 'Z' Else S := S + '-';
  If KFV <> 0 Then S := S + 'V' Else S := S + '-';
  If KFC <> 0 Then S := S + 'C' Else S := S + '-';
  KFlags := S;
End;

{ ==================================================================== }
{ Coeur ARM (ARMv5TE : jeu A32 et Thumb)                                }
{ ==================================================================== }
{ Ecrit pour Assembler Developer. Mode utilisateur seulement (pas de
  banques de registres, pas d'interruptions) ; memoire petit-boutiste de
  1 Mo. A32 : conditions, traitement de donnees avec le decaleur (immediat
  tourne, registre decale par une constante ou un registre), MRS/MSR
  (indicateurs), MUL/MLA, multiplications longues, CLZ, SWP, LDR/STR
  (octet, mot, demi-mot, signes, doubles ; pre/post-indexe, ecriture en
  retour), LDM/STM, B/BL/BLX/BX. Thumb : les 19 formats de l'ARMv4T, BLX
  et BKPT. Appels au systeme : semihosting Angel (SVC 0x123456 en A32,
  0xAB en Thumb) et Linux EABI (SVC 0, numero dans R7). Le PC a 0 (LR
  initial) termine le programme. }

Var
  AR : Array[0..15] Of LongInt;
  AN, AZ, AC, AV, AQ, AT : LongInt;    { indicateurs (0/1) et mode Thumb }
  AOp0 : LongInt;                      { adresse de l'instruction en cours }
  AShC : LongInt;                      { retenue du decaleur }

Function ARd8(A : LongInt) : LongInt;
Begin
  ARd8 := SMem^[A And (SIMMEM - 1)];
End;

Function ARd16(A : LongInt) : LongInt;
Begin
  A := A And (SIMMEM - 2);
  ARd16 := SMem^[A] Or (SMem^[A + 1] Shl 8);
End;

Function ARd32(A : LongInt) : LongInt;
Var B, R : LongInt;
Begin
  B := A And (SIMMEM - 4);
  R := SMem^[B] Or (SMem^[B + 1] Shl 8) Or (SMem^[B + 2] Shl 16) Or (SMem^[B + 3] Shl 24);
  { mot non aligne : rotation (comportement de l'ARMv5) }
  Case A And 3 Of
    1 : R := ((R Shr 8) And $FFFFFF) Or (R Shl 24);
    2 : R := ((R Shr 16) And $FFFF) Or (R Shl 16);
    3 : R := ((R Shr 24) And $FF) Or (R Shl 8);
  End;
  ARd32 := R;
End;

Procedure AWr8(A, V : LongInt);
Begin
  SMem^[A And (SIMMEM - 1)] := V And $FF;
End;

Procedure AWr16(A, V : LongInt);
Begin
  A := A And (SIMMEM - 2);
  SMem^[A] := V And $FF;
  SMem^[A + 1] := (V Shr 8) And $FF;
End;

Procedure AWr32(A, V : LongInt);
Begin
  A := A And (SIMMEM - 4);
  SMem^[A] := V And $FF;
  SMem^[A + 1] := (V Shr 8) And $FF;
  SMem^[A + 2] := (V Shr 16) And $FF;
  SMem^[A + 3] := (V Shr 24) And $FF;
End;

Function AGetCPSR : LongInt;
Begin
  AGetCPSR := (AN Shl 31) Or (AZ Shl 30) Or (AC Shl 29) Or (AV Shl 28) Or (AQ Shl 27) Or (AT Shl 5) Or $10;
End;

Procedure ASetFlags(V : LongInt);
Begin
  AN := (V Shr 31) And 1; AZ := (V Shr 30) And 1; AC := (V Shr 29) And 1; AV := (V Shr 28) And 1;
  AQ := (V Shr 27) And 1;
End;

Function ACond(C : LongInt) : Boolean;
Begin
  Case C Of
    0 : ACond := AZ <> 0;
    1 : ACond := AZ = 0;
    2 : ACond := AC <> 0;
    3 : ACond := AC = 0;
    4 : ACond := AN <> 0;
    5 : ACond := AN = 0;
    6 : ACond := AV <> 0;
    7 : ACond := AV = 0;
    8 : ACond := (AC <> 0) And (AZ = 0);
    9 : ACond := (AC = 0) Or (AZ <> 0);
    10 : ACond := AN = AV;
    11 : ACond := AN <> AV;
    12 : ACond := (AZ = 0) And (AN = AV);
    13 : ACond := (AZ <> 0) Or (AN <> AV);
  Else
    ACond := True;
  End;
End;

{ valeur d'un registre comme operande (PC = instruction + 8 ou + 4) }
Function AReg(N : LongInt) : LongInt;
Begin
  If N = 15 Then
  Begin
    If AT <> 0 Then AReg := AOp0 + 4 Else AReg := AOp0 + 8;
  End
  Else AReg := AR[N];
End;

Procedure ASetPC(V : LongInt);
Begin
  If AT <> 0 Then AR[15] := V And Not 1 Else AR[15] := V And Not 3;
End;

{ decalage : T 0 LSL 1 LSR 2 ASR 3 ROR ; N = nombre ; Imm : forme
  immediate (LSR #0 = LSR #32, ROR #0 = RRX) }
Function AShift(V, T, N : LongInt; Imm : Boolean) : LongInt;
Begin
  AShC := AC;
  If Imm And (N = 0) Then
  Begin
    Case T Of
      0 : Begin AShift := V; Exit; End;
      1, 2 : N := 32;
      3 : Begin
            AShC := V And 1;
            AShift := ((V Shr 1) And $7FFFFFFF) Or (AC Shl 31);
            Exit;
          End;
    End;
  End;
  If N = 0 Then
  Begin
    AShift := V;
    Exit;
  End;
  Case T Of
    0 : If N < 32 Then Begin AShC := (V Shr (32 - N)) And 1; AShift := V Shl N; End
        Else If N = 32 Then Begin AShC := V And 1; AShift := 0; End
        Else Begin AShC := 0; AShift := 0; End;
    1 : If N < 32 Then Begin AShC := (V Shr (N - 1)) And 1; AShift := (V Shr N) And ($7FFFFFFF Shr (N - 1)); End
        Else If N = 32 Then Begin AShC := (V Shr 31) And 1; AShift := 0; End
        Else Begin AShC := 0; AShift := 0; End;
    2 : If N < 32 Then
        Begin
          AShC := (V Shr (N - 1)) And 1;
          If V < 0 Then AShift := Not ((Not V) Shr N) Else AShift := V Shr N;
        End
        Else
        Begin
          AShC := (V Shr 31) And 1;
          If V < 0 Then AShift := -1 Else AShift := 0;
        End;
  Else
    Begin
      N := N And 31;
      If N = 0 Then AShC := (V Shr 31) And 1
      Else
      Begin
        AShC := (V Shr (N - 1)) And 1;
        V := ((V Shr N) And ($7FFFFFFF Shr (N - 1))) Or (V Shl (32 - N));
      End;
      AShift := V;
    End;
  End;
End;

{ addition A + B + C avec les indicateurs }
Function AAddC(A, B, C : LongInt; SetF : Boolean) : LongInt;
Var R, Lo, Hi : LongInt;
Begin
  R := A + B + C;
  If SetF Then
  Begin
    Lo := (A And $FFFF) + (B And $FFFF) + C;
    Hi := ((A Shr 16) And $FFFF) + ((B Shr 16) And $FFFF) + (Lo Shr 16);
    AC := (Hi Shr 16) And 1;
    If (((A Xor B) And $80000000) = 0) And (((A Xor R) And $80000000) <> 0) Then AV := 1 Else AV := 0;
    AN := (R Shr 31) And 1;
    If R = 0 Then AZ := 1 Else AZ := 0;
  End;
  AAddC := R;
End;

Procedure ANZ(R : LongInt);
Begin
  AN := (R Shr 31) And 1;
  If R = 0 Then AZ := 1 Else AZ := 0;
End;

{ operation de traitement de donnees Op (0 AND ... 15 MVN) ; rend False
  si le resultat ne s'ecrit pas (TST TEQ CMP CMN) }
Function ADataOp(Op, A, B, Rd : LongInt; SetF : Boolean; Var Res : LongInt) : Boolean;
Begin
  ADataOp := True;
  Case Op Of
    0, 8 : Res := A And B;
    1, 9 : Res := A Xor B;
    2, 10 : Res := AAddC(A, Not B, 1, SetF);
    3 : Res := AAddC(B, Not A, 1, SetF);
    4, 11 : Res := AAddC(A, B, 0, SetF);
    5 : Res := AAddC(A, B, AC, SetF);
    6 : Res := AAddC(A, Not B, AC, SetF);
    7 : Res := AAddC(B, Not A, AC, SetF);
    12 : Res := A Or B;
    13 : Res := B;
    14 : Res := A And Not B;
    15 : Res := Not B;
  End;
  If SetF And (Op In [0, 1, 8, 9, 12, 13, 14, 15]) Then
  Begin
    ANZ(Res);
    AC := AShC;
  End;
  If (Op >= 8) And (Op <= 11) Then ADataOp := False;
End;

{ multiplication non signee 32 x 32 -> 64 (Hi:Lo) }
Procedure AMulU(A, B : LongInt; Var Hi, Lo : LongInt);
Var A0, A1, B0, B1, P0, P1, P2, P3, M, C : LongInt;
Begin
  A0 := A And $FFFF; A1 := (A Shr 16) And $FFFF;
  B0 := B And $FFFF; B1 := (B Shr 16) And $FFFF;
  P0 := A0 * B0;                       { peut depasser 31 bits : traite en deux moities }
  P1 := A1 * B0;
  P2 := A0 * B1;
  P3 := A1 * B1;
  { Lo = P0 + (P1 + P2) << 16 ; on additionne par moities de 16 bits }
  M := ((P0 Shr 16) And $FFFF) + (P1 And $FFFF) + (P2 And $FFFF);
  Lo := (P0 And $FFFF) Or (M Shl 16);
  C := (M Shr 16) And $FFFF;
  Hi := P3 + ((P1 Shr 16) And $FFFF) + ((P2 Shr 16) And $FFFF) + C;
End;

Procedure AMulS(A, B : LongInt; Var Hi, Lo : LongInt);
Begin
  AMulU(A, B, Hi, Lo);
  If A < 0 Then Hi := Hi - B;
  If B < 0 Then Hi := Hi - A;
End;

{ addition 64 bits Hi:Lo += H2:L2 }
Procedure AAdd64(Var Hi, Lo : LongInt; H2, L2 : LongInt);
Var Lw, C : LongInt;
Begin
  Lw := ((Lo And $FFFF) + (L2 And $FFFF));
  C := (((Lo Shr 16) And $FFFF) + ((L2 Shr 16) And $FFFF) + (Lw Shr 16)) Shr 16;
  Lo := Lo + L2;
  Hi := Hi + H2 + C;
End;

{ --- appels au systeme --- }
Procedure AWriteBuf(A, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do ConOut(ARd8(A + K));
End;

{ lecture d'au plus N octets en A (une ligne) ; -1 : attendre }
Function AReadBuf(A, N : LongInt) : LongInt;
Var K, C : LongInt;
Begin
  If Not InHasLine Then
  Begin
    AReadBuf := -1;
    Exit;
  End;
  K := 0;
  Repeat
    C := ConIn;
    If C < 0 Then Break;
    If C = 13 Then C := 10;
    ConOut(C);
    If K < N Then
    Begin
      AWr8(A + K, C);
      Inc(K);
    End;
  Until C = 10;
  AReadBuf := K;
End;

{ semihosting (R0 = operation, R1 = parametre) ; False : attendre }
Function ASemi : Boolean;
Var Op, P, C, N : LongInt;
Begin
  ASemi := True;
  Op := AR[0];
  P := AR[1];
  Case Op Of
    $01 : AR[0] := 1;
    $02 : AR[0] := 0;
    $03 : ConOut(ARd8(P));
    $04 : Begin
            N := 0;
            C := ARd8(P);
            While (C <> 0) And (N < 65536) Do
            Begin
              ConOut(C);
              Inc(N);
              C := ARd8(P + N);
            End;
          End;
    $05 : Begin AWriteBuf(ARd32(P + 4), ARd32(P + 8)); AR[0] := 0; End;
    $06 : Begin
            N := AReadBuf(ARd32(P + 4), ARd32(P + 8));
            If N < 0 Then Begin ASemi := False; Exit; End;
            AR[0] := ARd32(P + 8) - N;
          End;
    $07 : Begin
            C := ConIn;
            If C < 0 Then Begin ASemi := False; Exit; End;
            If C = 13 Then C := 10;
            AR[0] := C;
          End;
    $09 : AR[0] := 1;
    $0C : AR[0] := 0;
    $10 : AR[0] := KTicks Div 10;
    $11 : AR[0] := 0;
    $18, $20 : Begin
                 If (Op = $20) Or (P = $20026) Then SimExit := 0 Else SimExit := 1;
                 If Op = $20 Then SimExit := ARd32(P + 4);
                 SimHalt(Acc('fin du programme (semihosting)'));
               End;
  Else
    SimError('semihosting : op' + #130 + 'ration $' + H2(Op) + Acc(' non simul^ee'));
  End;
End;

{ Linux EABI : R7 = numero de l'appel }
Function ALinux : Boolean;
Var N : LongInt;
Begin
  ALinux := True;
  Case AR[7] Of
    1, 248 : Begin SimExit := AR[0]; SimHalt('fin du programme (exit ' + IStr(AR[0]) + ')'); End;
    3 : Begin
          N := AReadBuf(AR[1], AR[2]);
          If N < 0 Then Begin ALinux := False; Exit; End;
          AR[0] := N;
        End;
    4 : Begin AWriteBuf(AR[1], AR[2]); AR[0] := AR[2]; End;
  Else
    AR[0] := -38;
  End;
End;

Procedure ASvc(N : LongInt);
Var Ok : Boolean;
Begin
  If (N = $123456) Or (N = $AB) Then Ok := ASemi
  Else If N = 0 Then Ok := ALinux
  Else If (N = $11) Or (N = $900001) Then
  Begin
    SimExit := 0;
    SimHalt(Acc('fin du programme (SWI ') + '$' + H2(N) + ')');
    Ok := True;
  End
  Else
  Begin
    SimError('SVC $' + H8(N) + Acc(' non simul^e'));
    Ok := True;
  End;
  If Not Ok Then
  Begin
    AR[15] := AOp0;
    SimWaitInput;
  End;
End;

{ LDM/STM : Base, liste, P U W L }
Procedure ABlock(Rn, List : LongInt; P, U, W, L : Boolean);
Var K, N, A, Start, NewB : LongInt;
Begin
  N := 0;
  For K := 0 To 15 Do
    If (List And (1 Shl K)) <> 0 Then Inc(N);
  A := AR[Rn];
  If U Then
  Begin
    Start := A;
    If P Then Start := Start + 4;
    NewB := A + N * 4;
  End
  Else
  Begin
    Start := A - N * 4;
    If Not P Then Start := Start + 4;
    NewB := A - N * 4;
  End;
  For K := 0 To 15 Do
    If (List And (1 Shl K)) <> 0 Then
    Begin
      If L Then
      Begin
        If K = 15 Then
        Begin
          A := ARd32(Start);
          { ARMv5 : bit 0 du PC charge -> Thumb }
          AT := A And 1;
          ASetPC(A);
        End
        Else AR[K] := ARd32(Start);
      End
      Else AWr32(Start, AReg(K) + Ord(K = 15) * 4 * Ord(AT = 0));
      Start := Start + 4;
    End;
  If W And Not (L And ((List And (1 Shl Rn)) <> 0)) Then AR[Rn] := NewB;
End;

Procedure AExecArm(I : LongInt);
Var Cond, Op, Rn, Rd, Rs, Rm, A, B, R, Off, Hi, Lo, T : LongInt; P, U, W, L, SetF : Boolean;
Begin
  Cond := (I Shr 28) And 15;
  If Cond = 15 Then
  Begin
    { BLX etiquette (ARMv5) }
    If ((I Shr 25) And 7) = 5 Then
    Begin
      Off := I And $FFFFFF;
      If (Off And $800000) <> 0 Then Off := Off Or $FF000000;
      AR[14] := AOp0 + 4;
      AT := 1;
      ASetPC(AOp0 + 8 + (Off Shl 2) + ((I Shr 23) And 2));
    End
    Else If (I And $0D70F000) = $0550F000 Then          { PLD : rien }
    Else SimError(Acc('instruction non simul^ee $') + H8(I));
    Exit;
  End;
  If Not ACond(Cond) Then Exit;
  Rn := (I Shr 16) And 15; Rd := (I Shr 12) And 15; Rs := (I Shr 8) And 15; Rm := I And 15;
  Case (I Shr 25) And 7 Of
    0, 1 :
      Begin
        If ((I Shr 25) And 7) = 0 Then
        Begin
          If (I And $0FFFFFF0) = $012FFF10 Then          { BX }
          Begin
            A := AReg(Rm);
            AT := A And 1;
            ASetPC(A);
            Exit;
          End;
          If (I And $0FFFFFF0) = $012FFF30 Then          { BLX registre }
          Begin
            A := AReg(Rm);
            AR[14] := AOp0 + 4;
            AT := A And 1;
            ASetPC(A);
            Exit;
          End;
          If (I And $0FFF0FF0) = $016F0F10 Then          { CLZ }
          Begin
            A := AReg(Rm);
            R := 32;
            While A <> 0 Do
            Begin
              Dec(R);
              A := (A Shr 1) And $7FFFFFFF;
            End;
            AR[Rd] := R;
            Exit;
          End;
          If (I And $0FC000F0) = $00000090 Then          { MUL MLA }
          Begin
            R := AReg(Rm) * AReg(Rs);
            If (I And $200000) <> 0 Then R := R + AReg(Rd);
            AR[Rn] := R;
            If (I And $100000) <> 0 Then ANZ(R);
            Exit;
          End;
          If (I And $0F8000F0) = $00800090 Then          { UMULL UMLAL SMULL SMLAL }
          Begin
            If (I And $400000) <> 0 Then AMulS(AReg(Rm), AReg(Rs), Hi, Lo) Else AMulU(AReg(Rm), AReg(Rs), Hi, Lo);
            If (I And $200000) <> 0 Then AAdd64(Hi, Lo, AR[Rn], AR[Rd]);
            AR[Rd] := Lo; AR[Rn] := Hi;
            If (I And $100000) <> 0 Then
            Begin
              AN := (Hi Shr 31) And 1;
              If (Hi = 0) And (Lo = 0) Then AZ := 1 Else AZ := 0;
            End;
            Exit;
          End;
          If (I And $0FB00FF0) = $01000090 Then          { SWP SWPB }
          Begin
            A := AReg(Rn);
            If (I And $400000) <> 0 Then
            Begin
              R := ARd8(A); AWr8(A, AReg(Rm)); AR[Rd] := R;
            End
            Else
            Begin
              R := ARd32(A); AWr32(A, AReg(Rm)); AR[Rd] := R;
            End;
            Exit;
          End;
          If ((I And $90) = $90) And ((I And $60) <> 0) Then  { demi-mots, octets signes, doubles }
          Begin
            P := (I And $1000000) <> 0; U := (I And $800000) <> 0;
            W := (I And $200000) <> 0; L := (I And $100000) <> 0;
            If (I And $400000) <> 0 Then Off := ((I Shr 4) And $F0) Or (I And 15) Else Off := AReg(Rm);
            If Not U Then Off := -Off;
            A := AReg(Rn);
            If P Then A := A + Off;
            T := (I Shr 5) And 3;
            If L Then
            Begin
              Case T Of
                1 : R := ARd16(A);
                2 : Begin R := ARd8(A); If R >= $80 Then R := R - $100; End;
              Else
                Begin R := ARd16(A); If R >= $8000 Then R := R - $10000; End;
              End;
            End
            Else If T = 1 Then AWr16(A, AReg(Rd));
            If (Not P) Or W Then
            Begin
              If Not P Then AR[Rn] := A + Off Else AR[Rn] := A;
            End;
            If L Then
            Begin
              If Rd = 15 Then ASetPC(R) Else AR[Rd] := R;
            End
            Else If T = 2 Then                          { LDRD }
            Begin
              AR[Rd] := ARd32(A);
              AR[Rd + 1] := ARd32(A + 4);
            End
            Else If T = 3 Then                          { STRD }
            Begin
              AWr32(A, AR[Rd]);
              AWr32(A + 4, AR[Rd + 1]);
            End;
            Exit;
          End;
          If (I And $0FBF0FFF) = $010F0000 Then          { MRS }
          Begin
            AR[Rd] := AGetCPSR;
            Exit;
          End;
          If (I And $0FB0FFF0) = $0120F000 Then          { MSR registre }
          Begin
            If (I And $80000) <> 0 Then ASetFlags(AReg(Rm));
            Exit;
          End;
          { operande : registre decale }
          If (I And $10) <> 0 Then B := AShift(AReg(Rm) + Ord(Rm = 15) * 4, (I Shr 5) And 3, AReg(Rs) And $FF, False)
          Else B := AShift(AReg(Rm), (I Shr 5) And 3, (I Shr 7) And 31, True);
        End
        Else
        Begin
          If (I And $0FB0F000) = $0320F000 Then          { MSR immediat }
          Begin
            R := I And $FF;
            T := ((I Shr 8) And 15) * 2;
            If T > 0 Then R := ((R Shr T) And ($7FFFFFFF Shr (T - 1))) Or (R Shl (32 - T));
            If (I And $80000) <> 0 Then ASetFlags(R);
            Exit;
          End;
          B := I And $FF;
          T := ((I Shr 8) And 15) * 2;
          AShC := AC;
          If T > 0 Then
          Begin
            B := ((B Shr T) And ($7FFFFFFF Shr (T - 1))) Or (B Shl (32 - T));
            AShC := (B Shr 31) And 1;
          End;
        End;
        Op := (I Shr 21) And 15;
        SetF := (I And $100000) <> 0;
        A := AReg(Rn);
        If ((I And $10) <> 0) And (((I Shr 25) And 7) = 0) And (Rn = 15) Then A := A + 4;
        If ADataOp(Op, A, B, Rd, SetF And (Rd <> 15), R) Then
        Begin
          If Rd = 15 Then
          Begin
            ASetPC(R);
          End
          Else AR[Rd] := R;
        End;
      End;
    2, 3 :
      Begin
        If (((I Shr 25) And 7) = 3) And ((I And $10) <> 0) Then
        Begin
          SimError(Acc('instruction ind^efinie $') + H8(I) + ' en $' + H8(AOp0));
          AR[15] := AOp0;
          Exit;
        End;
        P := (I And $1000000) <> 0; U := (I And $800000) <> 0;
        W := (I And $200000) <> 0; L := (I And $100000) <> 0;
        If ((I Shr 25) And 7) = 2 Then Off := I And $FFF
        Else Off := AShift(AReg(Rm), (I Shr 5) And 3, (I Shr 7) And 31, True);
        If Not U Then Off := -Off;
        A := AReg(Rn);
        If P Then A := A + Off;
        If L Then
        Begin
          If (I And $400000) <> 0 Then R := ARd8(A) Else R := ARd32(A);
        End
        Else
        Begin
          B := AReg(Rd);
          If Rd = 15 Then B := B + 4;
          If (I And $400000) <> 0 Then AWr8(A, B) Else AWr32(A, B);
        End;
        If Not P Then AR[Rn] := A + Off
        Else If W Then AR[Rn] := A;
        If L Then
        Begin
          If Rd = 15 Then
          Begin
            AT := R And 1;
            ASetPC(R);
          End
          Else AR[Rd] := R;
        End;
      End;
    4 : ABlock(Rn, I And $FFFF, (I And $1000000) <> 0, (I And $800000) <> 0, (I And $200000) <> 0, (I And $100000) <> 0);
    5 : Begin
          Off := I And $FFFFFF;
          If (Off And $800000) <> 0 Then Off := Off Or $FF000000;
          If (I And $1000000) <> 0 Then AR[14] := AOp0 + 4;
          ASetPC(AOp0 + 8 + (Off Shl 2));
        End;
    7 : If (I And $1000000) <> 0 Then ASvc(I And $FFFFFF)
        Else SimError(Acc('coprocesseur non simul^e : $') + H8(I));
  Else
    SimError(Acc('coprocesseur non simul^e : $') + H8(I));
  End;
End;

{ --- Thumb --- }
Procedure AExecThumb(I : LongInt);
Var Rd, Rs, Rn, Op, A, B, R, Off, Hi : LongInt; L : Boolean;
Begin
  Rd := I And 7; Rs := (I Shr 3) And 7; Rn := (I Shr 6) And 7;
  Case (I Shr 13) And 7 Of
    0 : If ((I Shr 11) And 3) = 3 Then
        Begin                                          { ADD/SUB }
          If (I And $400) <> 0 Then B := Rn Else B := AR[Rn];
          If (I And $200) <> 0 Then AR[Rd] := AAddC(AR[Rs], Not B, 1, True)
          Else AR[Rd] := AAddC(AR[Rs], B, 0, True);
        End
        Else
        Begin                                          { LSL LSR ASR immediat }
          R := AShift(AR[Rs], (I Shr 11) And 3, (I Shr 6) And 31, True);
          AR[Rd] := R;
          ANZ(R);
          AC := AShC;
        End;
    1 : Begin                                          { MOV CMP ADD SUB #imm8 }
          Rd := (I Shr 8) And 7;
          B := I And $FF;
          Case (I Shr 11) And 3 Of
            0 : Begin AR[Rd] := B; ANZ(B); End;
            1 : R := AAddC(AR[Rd], Not B, 1, True);
            2 : AR[Rd] := AAddC(AR[Rd], B, 0, True);
            3 : AR[Rd] := AAddC(AR[Rd], Not B, 1, True);
          End;
        End;
    2 : If (I And $F800) = $4800 Then                 { LDR Rd,[PC,#imm] }
          AR[(I Shr 8) And 7] := ARd32(((AOp0 + 4) And Not 3) + (I And $FF) * 4)
        Else If (I And $FC00) = $4000 Then
        Begin                                          { operations de l'UAL }
          Op := (I Shr 6) And 15;
          A := AR[Rd]; B := AR[Rs];
          AShC := AC;
          Case Op Of
            0 : R := A And B;
            1 : R := A Xor B;
            2 : R := AShift(A, 0, B And $FF, False);
            3 : R := AShift(A, 1, B And $FF, False);
            4 : R := AShift(A, 2, B And $FF, False);
            5 : R := AAddC(A, B, AC, True);
            6 : R := AAddC(A, Not B, AC, True);
            7 : R := AShift(A, 3, B And $FF, False);
            8 : R := A And B;
            9 : R := AAddC(0, Not B, 1, True);
            10 : R := AAddC(A, Not B, 1, True);
            11 : R := AAddC(A, B, 0, True);
            12 : R := A Or B;
            13 : R := A * B;
            14 : R := A And Not B;
            15 : R := Not B;
          End;
          If Not (Op In [5, 6, 9, 10, 11]) Then
          Begin
            ANZ(R);
            If Op In [2, 3, 4, 7] Then AC := AShC;
          End;
          If Not (Op In [8, 10, 11]) Then AR[Rd] := R;
        End
        Else If (I And $FC00) = $4400 Then
        Begin                                          { registres hauts, BX, BLX }
          Rd := (I And 7) Or ((I Shr 4) And 8);
          Rs := (I Shr 3) And 15;
          Case (I Shr 8) And 3 Of
            0 : If Rd = 15 Then ASetPC(AReg(15) + AReg(Rs)) Else AR[Rd] := AReg(Rd) + AReg(Rs);
            1 : R := AAddC(AReg(Rd), Not AReg(Rs), 1, True);
            2 : If Rd = 15 Then ASetPC(AReg(Rs)) Else AR[Rd] := AReg(Rs);
            3 : Begin
                  A := AReg(Rs);
                  If (I And $80) <> 0 Then AR[14] := (AOp0 + 2) Or 1;
                  AT := A And 1;
                  ASetPC(A);
                End;
          End;
        End
        Else
        Begin                                          { charger/ranger, registre de deplacement }
          A := AR[Rs] + AR[Rn];
          If (I And $200) = 0 Then
            Case (I Shr 10) And 3 Of
              0 : AWr32(A, AR[Rd]);
              1 : AWr8(A, AR[Rd]);
              2 : AR[Rd] := ARd32(A);
              3 : AR[Rd] := ARd8(A);
            End
          Else
            Case (I Shr 10) And 3 Of
              0 : AWr16(A, AR[Rd]);
              1 : Begin R := ARd8(A); If R >= $80 Then R := R - $100; AR[Rd] := R; End;
              2 : AR[Rd] := ARd16(A);
              3 : Begin R := ARd16(A); If R >= $8000 Then R := R - $10000; AR[Rd] := R; End;
            End;
        End;
    3 : Begin                                          { charger/ranger, deplacement immediat }
          Off := (I Shr 6) And 31;
          If (I And $1000) <> 0 Then
          Begin
            A := AR[Rs] + Off;
            If (I And $800) <> 0 Then AR[Rd] := ARd8(A) Else AWr8(A, AR[Rd]);
          End
          Else
          Begin
            A := AR[Rs] + Off * 4;
            If (I And $800) <> 0 Then AR[Rd] := ARd32(A) Else AWr32(A, AR[Rd]);
          End;
        End;
    4 : If (I And $1000) = 0 Then
        Begin                                          { LDRH/STRH immediat }
          A := AR[Rs] + ((I Shr 6) And 31) * 2;
          If (I And $800) <> 0 Then AR[Rd] := ARd16(A) Else AWr16(A, AR[Rd]);
        End
        Else
        Begin                                          { relatif a SP }
          Rd := (I Shr 8) And 7;
          A := AR[13] + (I And $FF) * 4;
          If (I And $800) <> 0 Then AR[Rd] := ARd32(A) Else AWr32(A, AR[Rd]);
        End;
    5 : If (I And $1000) = 0 Then
        Begin                                          { ADD Rd, PC/SP, #imm }
          Rd := (I Shr 8) And 7;
          If (I And $800) <> 0 Then AR[Rd] := AR[13] + (I And $FF) * 4
          Else AR[Rd] := ((AOp0 + 4) And Not 3) + (I And $FF) * 4;
        End
        Else If (I And $FF00) = $B000 Then
        Begin                                          { ADD SP, #imm7 }
          If (I And $80) <> 0 Then AR[13] := AR[13] - (I And $7F) * 4 Else AR[13] := AR[13] + (I And $7F) * 4;
        End
        Else If (I And $F600) = $B400 Then
        Begin                                          { PUSH / POP }
          L := (I And $800) <> 0;
          If L Then
          Begin
            For Rd := 0 To 7 Do
              If (I And (1 Shl Rd)) <> 0 Then
              Begin
                AR[Rd] := ARd32(AR[13]);
                AR[13] := AR[13] + 4;
              End;
            If (I And $100) <> 0 Then
            Begin
              A := ARd32(AR[13]);
              AR[13] := AR[13] + 4;
              AT := A And 1;
              ASetPC(A);
            End;
          End
          Else
          Begin
            If (I And $100) <> 0 Then
            Begin
              AR[13] := AR[13] - 4;
              AWr32(AR[13], AR[14]);
            End;
            For Rd := 7 DownTo 0 Do
              If (I And (1 Shl Rd)) <> 0 Then
              Begin
                AR[13] := AR[13] - 4;
                AWr32(AR[13], AR[Rd]);
              End;
          End;
        End
        Else If (I And $FF00) = $BE00 Then
        Begin
          AR[15] := AOp0;
          SimHalt('BKPT #' + IStr(I And $FF));
        End
        Else SimError(Acc('instruction Thumb non simul^ee $') + H4(I));
    6 : If (I And $1000) = 0 Then
        Begin                                          { LDMIA/STMIA }
          Rn := (I Shr 8) And 7;
          ABlock(Rn, I And $FF, False, True, True, (I And $800) <> 0);
        End
        Else If (I And $FF00) = $DF00 Then ASvc(I And $FF)
        Else If (I And $0F00) = $0E00 Then SimError(Acc('instruction Thumb ind^efinie $') + H4(I))
        Else
        Begin                                          { Bcond }
          If ACond((I Shr 8) And 15) Then
          Begin
            Off := I And $FF;
            If Off >= $80 Then Off := Off - $100;
            ASetPC(AOp0 + 4 + Off * 2);
          End;
        End;
    7 : Case (I Shr 11) And 3 Of
          0 : Begin                                    { B }
                Off := I And $7FF;
                If Off >= $400 Then Off := Off - $800;
                ASetPC(AOp0 + 4 + Off * 2);
              End;
          2 : Begin                                    { BL/BLX, premiere moitie }
                Off := I And $7FF;
                If Off >= $400 Then Off := Off - $800;
                AR[14] := AOp0 + 4 + (Off Shl 12);
              End;
          3, 1 : Begin                                 { BL (3) ou BLX (1), seconde moitie }
                Hi := AR[14] + ((I And $7FF) Shl 1);
                AR[14] := (AOp0 + 2) Or 1;
                If ((I Shr 11) And 3) = 1 Then
                Begin
                  AT := 0;
                  AR[15] := Hi And Not 3;
                End
                Else AR[15] := Hi And Not 1;
              End;
        End;
  End;
End;

Procedure AInit(Entry : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do AR[K] := 0;
  AR[13] := $FFFF0;
  AR[14] := 0;
  AN := 0; AZ := 0; AC := 0; AV := 0; AQ := 0;
  If Entry < 0 Then Entry := $8000;
  AT := Entry And 1;
  AR[15] := Entry And Not 1;
End;

Procedure AStep;
Var I : LongInt;
Begin
  If (AR[15] = 0) And (SimLo > 0) Then
  Begin
    SimExit := AR[0];
    SimHalt(Acc('fin du programme (retour ^a l''adresse 0)'));
    Exit;
  End;
  AOp0 := AR[15];
  If AT <> 0 Then
  Begin
    I := ARd16(AOp0);
    AR[15] := AOp0 + 2;
    AExecThumb(I);
  End
  Else
  Begin
    I := ARd32(AOp0);
    AR[15] := AOp0 + 4;
    AExecArm(I);
  End;
End;

Function ARegs(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  Case N Of
    0 : For K := 0 To 4 Do S := S + 'R' + IStr(K) + '=' + H8(AR[K]) + ' ';
    1 : For K := 5 To 9 Do S := S + 'R' + IStr(K) + '=' + H8(AR[K]) + ' ';
    2 : Begin
          For K := 10 To 12 Do S := S + 'R' + IStr(K) + '=' + H8(AR[K]) + ' ';
          S := S + 'SP=' + H8(AR[13]) + ' ';
        End;
    3 : S := 'LR=' + H8(AR[14]) + ' PC=' + H8(AR[15]) + ' CPSR=' + H8(AGetCPSR);
  End;
  ARegs := S;
End;

Function AFlags : String;
Var S : String;
Begin
  S := '';
  If AN <> 0 Then S := S + 'N' Else S := S + '-';
  If AZ <> 0 Then S := S + 'Z' Else S := S + '-';
  If AC <> 0 Then S := S + 'C' Else S := S + '-';
  If AV <> 0 Then S := S + 'V' Else S := S + '-';
  If AT <> 0 Then S := S + ' Thumb' Else S := S + ' ARM';
  AFlags := S;
End;

{ ==================================================================== }
{ Coeur Texas Instruments MSP430                                        }
{ ==================================================================== }
{ Ecrit pour Assembler Developer : les 27 instructions du jeu de base
  (les instructions emulees de l'assembleur en sont des formes), les 7
  modes d'adressage et le generateur de constantes (R2 et R3). Memoire
  de 64 Ko petit-boutiste. E/S : un octet ecrit en $00FF ou en
  UCA0TXBUF ($0067) est affiche ; $00FE en lecture rend la touche
  suivante (0 : aucune). Le programme demarre au vecteur de reset
  ($FFFE) s'il est ecrit, sinon a l'origine. Fin : CPUOFF (bit 4 de SR)
  mis, ou JMP $ (saut sur lui-meme). }

Var
  MR : Array[0..15] Of LongInt;        { R0 = PC, R1 = SP, R2 = SR, R3 = CG2 }
  MOp0 : LongInt;
  MEA : LongInt;                       { adresse de l'operande memoire (-1 : registre) }

Function MRd8(A : LongInt) : LongInt;
Var C : LongInt;
Begin
  A := A And $FFFF;
  If A = $FE Then
  Begin
    C := ConIn;
    If C < 0 Then C := 0;
    MRd8 := C;
  End
  Else MRd8 := SMem^[A];
End;

Function MRd16(A : LongInt) : LongInt;
Begin
  A := A And $FFFE;
  MRd16 := SMem^[A] Or (SMem^[A + 1] Shl 8);
End;

Procedure MWr8(A, V : LongInt);
Begin
  A := A And $FFFF;
  If (A = $FF) Or (A = $67) Then ConOut(V);
  SMem^[A] := V And $FF;
End;

Procedure MWr16(A, V : LongInt);
Begin
  A := A And $FFFE;
  If (A = $FE) Or (A = $66) Then ConOut(V);
  SMem^[A] := V And $FF;
  SMem^[A + 1] := (V Shr 8) And $FF;
End;

Function MFetch : LongInt;
Begin
  MFetch := MRd16(MR[0]);
  MR[0] := (MR[0] + 2) And $FFFF;
End;

{ lecture de la source : registre Rs, mode As ; Bw : octet }
Function MSrc(Rs, Am : LongInt; Bw : Boolean) : LongInt;
Var V, A : LongInt;
Begin
  { generateur de constantes }
  If Rs = 3 Then
  Begin
    Case Am Of
      0 : V := 0;
      1 : V := 1;
      2 : V := 2;
    Else
      V := $FFFF;
    End;
    If Bw Then V := V And $FF;
    MSrc := V;
    Exit;
  End;
  If (Rs = 2) And (Am >= 2) Then
  Begin
    If Am = 2 Then V := 4 Else V := 8;
    MSrc := V;
    Exit;
  End;
  Case Am Of
    0 : Begin
          V := MR[Rs];
          If Bw Then V := V And $FF;
          MSrc := V;
          Exit;
        End;
    1 : Begin
          A := MFetch;
          If Rs = 2 Then A := A And $FFFF
          Else If Rs = 0 Then A := (A + MR[0] - 2) And $FFFF
          Else A := (A + MR[Rs]) And $FFFF;
        End;
    2 : A := MR[Rs];
  Else
    Begin
      If Rs = 0 Then
      Begin
        V := MFetch;
        If Bw Then V := V And $FF;
        MSrc := V;
        Exit;
      End;
      A := MR[Rs];
      If Bw And (Rs <> 1) Then MR[Rs] := (MR[Rs] + 1) And $FFFF Else MR[Rs] := (MR[Rs] + 2) And $FFFF;
    End;
  End;
  If Bw Then MSrc := MRd8(A) Else MSrc := MRd16(A);
End;

{ adresse de la destination (mode Ad 1 : indexe/symbolique/absolu) }
Function MDstAdr(Rd : LongInt) : LongInt;
Var X : LongInt;
Begin
  X := MFetch;
  If Rd = 2 Then MDstAdr := X And $FFFF
  Else If Rd = 0 Then MDstAdr := (X + MR[0] - 2) And $FFFF
  Else MDstAdr := (X + MR[Rd]) And $FFFF;
End;

Procedure MSetNZ(R : LongInt; Bw : Boolean);
Var Sr : LongInt;
Begin
  Sr := MR[2] And Not 6;
  If Bw Then
  Begin
    If (R And $FF) = 0 Then Sr := Sr Or 2;
    If (R And $80) <> 0 Then Sr := Sr Or 4;
  End
  Else
  Begin
    If (R And $FFFF) = 0 Then Sr := Sr Or 2;
    If (R And $8000) <> 0 Then Sr := Sr Or 4;
  End;
  MR[2] := Sr;
End;

Procedure MSetCV(C, V : Boolean);
Begin
  MR[2] := MR[2] And Not $101;
  If C Then MR[2] := MR[2] Or 1;
  If V Then MR[2] := MR[2] Or $100;
End;

{ S + D + C (soustraction : S complemente) }
Function MAdd(S, D, C : LongInt; Bw : Boolean) : LongInt;
Var R, M, Sg : LongInt;
Begin
  If Bw Then Begin M := $FF; Sg := $80; End Else Begin M := $FFFF; Sg := $8000; End;
  S := S And M; D := D And M;
  R := S + D + C;
  MSetNZ(R, Bw);
  MSetCV(R > M, (((S Xor D) And Sg) = 0) And (((S Xor R) And Sg) <> 0));
  MAdd := R And M;
End;

Function MDadd(S, D, C : LongInt; Bw : Boolean) : LongInt;
Var R, K, N, Dg, Cy : LongInt;
Begin
  If Bw Then N := 2 Else N := 4;
  R := 0; Cy := C;
  For K := 0 To N - 1 Do
  Begin
    Dg := ((S Shr (K * 4)) And 15) + ((D Shr (K * 4)) And 15) + Cy;
    If Dg > 9 Then
    Begin
      Dg := Dg - 10;
      Cy := 1;
    End
    Else Cy := 0;
    R := R Or (Dg Shl (K * 4));
  End;
  MSetNZ(R, Bw);
  MR[2] := MR[2] And Not 1;
  If Cy <> 0 Then MR[2] := MR[2] Or 1;
  MDadd := R;
End;

Procedure MInit(Entry : LongInt);
Var K, V : LongInt;
Begin
  For K := 0 To 15 Do MR[K] := 0;
  V := SMem^[$FFFE] Or (SMem^[$FFFF] Shl 8);
  If (V <> 0) And (V <> $FFFF) Then Entry := V;
  If Entry < 0 Then Entry := $F800;
  MR[0] := Entry And $FFFE;
  MR[1] := $0400;
End;

Procedure MStep;
Var I, Op, Rs, Rd, Am, Ad, S, D, R, A, Off : LongInt; Bw, Wr : Boolean;
Begin
  If (MR[2] And $10) <> 0 Then
  Begin
    SimExit := 0;
    SimHalt(Acc('fin du programme (CPUOFF)'));
    Exit;
  End;
  MOp0 := MR[0];
  I := MFetch;
  If (I And $E000) = $2000 Then
  Begin                                                { sauts }
    Off := I And $3FF;
    If Off >= $200 Then Off := Off - $400;
    Case (I Shr 10) And 7 Of
      0 : Wr := (MR[2] And 2) = 0;
      1 : Wr := (MR[2] And 2) <> 0;
      2 : Wr := (MR[2] And 1) = 0;
      3 : Wr := (MR[2] And 1) <> 0;
      4 : Wr := (MR[2] And 4) <> 0;
      5 : Wr := ((MR[2] Shr 2) And 1) = ((MR[2] Shr 8) And 1);
      6 : Wr := ((MR[2] Shr 2) And 1) <> ((MR[2] Shr 8) And 1);
    Else
      Wr := True;
    End;
    If Wr Then
    Begin
      If (Off = -1) Then
      Begin
        MR[0] := MOp0;
        SimExit := 0;
        SimHalt(Acc('fin du programme (JMP $)'));
        Exit;
      End;
      MR[0] := (MR[0] + Off * 2) And $FFFF;
    End;
    Exit;
  End;
  If (I And $FC00) = $1000 Then
  Begin                                                { format II }
    Op := (I Shr 7) And 7;
    Bw := (I And $40) <> 0;
    Am := (I Shr 4) And 3;
    Rd := I And 15;
    If Op = 6 Then
    Begin                                              { RETI }
      MR[2] := MRd16(MR[1]); MR[1] := (MR[1] + 2) And $FFFF;
      MR[0] := MRd16(MR[1]); MR[1] := (MR[1] + 2) And $FFFF;
      Exit;
    End;
    { adresse de l'operande }
    A := -1;
    If (Rd = 3) Or ((Rd = 2) And (Am >= 2)) Or ((Rd = 0) And (Am = 3)) Then
      D := MSrc(Rd, Am, Bw)
    Else
    Begin
      Case Am Of
        0 : A := -1;
        1 : A := MDstAdr(Rd);
        2 : A := MR[Rd];
        3 : Begin
              A := MR[Rd];
              If Bw And (Rd <> 1) Then MR[Rd] := MR[Rd] + 1 Else MR[Rd] := MR[Rd] + 2;
            End;
      End;
      If A < 0 Then
      Begin
        D := MR[Rd];
        If Bw Then D := D And $FF;
      End
      Else If Bw Then D := MRd8(A) Else D := MRd16(A);
    End;
    Wr := True;
    Case Op Of
      0 : Begin                                        { RRC }
            If Bw Then R := ((D Shr 1) Or ((MR[2] And 1) Shl 7)) And $FF
            Else R := ((D Shr 1) Or ((MR[2] And 1) Shl 15)) And $FFFF;
            MSetNZ(R, Bw);
            MSetCV((D And 1) <> 0, False);
          End;
      1 : R := ((D Shr 8) And $FF) Or ((D And $FF) Shl 8);   { SWPB }
      2 : Begin                                        { RRA }
            If Bw Then R := (D Shr 1) Or (D And $80) Else R := (D Shr 1) Or (D And $8000);
            MSetNZ(R, Bw);
            MSetCV((D And 1) <> 0, False);
          End;
      3 : Begin                                        { SXT }
            R := D And $FF;
            If R >= $80 Then R := R Or $FF00;
            MSetNZ(R, False);
            MSetCV(R <> 0, False);
            Bw := False;
          End;
      4 : Begin                                        { PUSH }
            MR[1] := (MR[1] - 2) And $FFFF;
            If Bw Then MWr8(MR[1], D) Else MWr16(MR[1], D);
            Wr := False;
          End;
      5 : Begin                                        { CALL }
            MR[1] := (MR[1] - 2) And $FFFF;
            MWr16(MR[1], MR[0]);
            MR[0] := D And $FFFE;
            Wr := False;
          End;
    Else
      Begin
        SimError(Acc('instruction ill^egale $') + H4(I) + ' en $' + H4(MOp0));
        Exit;
      End;
    End;
    If Wr Then
    Begin
      If A < 0 Then
      Begin
        If Bw Then MR[Rd] := R And $FF Else MR[Rd] := R And $FFFF;
      End
      Else If Bw Then MWr8(A, R) Else MWr16(A, R);
    End;
    Exit;
  End;
  If (I And $F000) < $4000 Then
  Begin
    SimError(Acc('instruction ill^egale $') + H4(I) + ' en $' + H4(MOp0));
    MR[0] := MOp0;
    Exit;
  End;
  { format I }
  Op := (I Shr 12) And 15;
  Rs := (I Shr 8) And 15;
  Ad := (I Shr 7) And 1;
  Bw := (I And $40) <> 0;
  Am := (I Shr 4) And 3;
  Rd := I And 15;
  S := MSrc(Rs, Am, Bw);
  If Ad = 0 Then
  Begin
    A := -1;
    D := MR[Rd];
    If Bw Then D := D And $FF;
  End
  Else
  Begin
    A := MDstAdr(Rd);
    If Op <> 4 Then
    Begin
      If Bw Then D := MRd8(A) Else D := MRd16(A);
    End;
  End;
  Wr := True;
  Case Op Of
    4 : R := S;                                        { MOV }
    5 : R := MAdd(S, D, 0, Bw);                        { ADD }
    6 : R := MAdd(S, D, MR[2] And 1, Bw);              { ADDC }
    7 : R := MAdd(Not S, D, MR[2] And 1, Bw);          { SUBC }
    8 : R := MAdd(Not S, D, 1, Bw);                    { SUB }
    9 : Begin R := MAdd(Not S, D, 1, Bw); Wr := False; End;   { CMP }
    10 : R := MDadd(S, D, MR[2] And 1, Bw);            { DADD }
    11 : Begin                                         { BIT }
           R := S And D;
           MSetNZ(R, Bw);
           MSetCV(R <> 0, False);
           Wr := False;
         End;
    12 : R := D And Not S;                             { BIC }
    13 : R := D Or S;                                  { BIS }
    14 : Begin                                         { XOR }
           R := S Xor D;
           MSetNZ(R, Bw);
           If Bw Then MSetCV(R <> 0, ((S And D And $80) <> 0))
           Else MSetCV(R <> 0, ((S And D And $8000) <> 0));
         End;
    15 : Begin                                         { AND }
           R := S And D;
           MSetNZ(R, Bw);
           MSetCV(R <> 0, False);
         End;
  End;
  If Not Wr Then Exit;
  If A < 0 Then
  Begin
    If Bw Then R := R And $FF Else R := R And $FFFF;
    If Rd = 0 Then R := R And $FFFE;
    If (Rd = 3) Then Exit;
    MR[Rd] := R;
  End
  Else If Bw Then MWr8(A, R) Else MWr16(A, R);
End;

Function MRegs(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  Case N Of
    0 : S := 'PC=' + H4(MR[0]) + ' SP=' + H4(MR[1]) + ' SR=' + H4(MR[2]) + ' R4=' + H4(MR[4]) + ' R5=' + H4(MR[5]) +
             ' R6=' + H4(MR[6]);
    1 : For K := 7 To 11 Do S := S + 'R' + IStr(K) + '=' + H4(MR[K]) + ' ';
    2 : For K := 12 To 15 Do S := S + 'R' + IStr(K) + '=' + H4(MR[K]) + ' ';
  End;
  MRegs := S;
End;

Function MFlags : String;
Var S : String;
Begin
  S := '';
  If (MR[2] And $100) <> 0 Then S := S + 'V' Else S := S + '-';
  If (MR[2] And $10) <> 0 Then S := S + ' CPUOFF ' Else S := S + ' ';
  If (MR[2] And 8) <> 0 Then S := S + 'GIE ';
  If (MR[2] And 4) <> 0 Then S := S + 'N' Else S := S + '-';
  If (MR[2] And 2) <> 0 Then S := S + 'Z' Else S := S + '-';
  If (MR[2] And 1) <> 0 Then S := S + 'C' Else S := S + '-';
  MFlags := S;
End;

{ ==================================================================== }
{ Coeur Motorola 6809 et appels OS-9                                    }
{ ==================================================================== }
{ Ecrit pour Assembler Developer : les instructions documentees du 6809
  (pages 1, 2 et 3), tous les modes d'adressage (immediat, direct,
  etendu, indexe avec ses 16 formes et l'indirection, relatif court et
  long). Memoire de 64 Ko gros-boutiste. Programme OS-9 : le module est
  charge en $2000, l'entree est le debut du module plus l'offset
  d'execution ; U = $8000 (donnees), DP = $80, S = Y = haut des donnees,
  X = parametres (un CR). SWI2 suivi d'un octet : appel OS-9 (F$Exit
  $06, I$Read $89, I$Write $8A, I$ReadLn $8B, I$WritLn $8C, F$PErr $0F ;
  les autres rendent C = 0). Un binaire brut demarre a son origine et
  finit par SWI ou par un RTS avec la pile vide. }

Var
  EA, EB, EX, EY, EU, ES, EPC, EDP, ECC : LongInt;
  EOp0 : LongInt;
  ES0 : LongInt;                       { pile au depart (RTS final) }

Function ERd(A : LongInt) : LongInt;
Begin
  ERd := SMem^[A And $FFFF];
End;

Procedure EWr(A, V : LongInt);
Begin
  SMem^[A And $FFFF] := V And $FF;
End;

Function ERdW(A : LongInt) : LongInt;
Begin
  ERdW := (ERd(A) Shl 8) Or ERd(A + 1);
End;

Procedure EWrW(A, V : LongInt);
Begin
  EWr(A, V Shr 8);
  EWr(A + 1, V);
End;

Function EFetch : LongInt;
Begin
  EFetch := SMem^[EPC];
  EPC := (EPC + 1) And $FFFF;
End;

Function EFetchW : LongInt;
Var H : LongInt;
Begin
  H := EFetch;
  EFetchW := (H Shl 8) Or EFetch;
End;

Function ED : LongInt;
Begin
  ED := (EA Shl 8) Or EB;
End;

Procedure ESetD(V : LongInt);
Begin
  EA := (V Shr 8) And $FF;
  EB := V And $FF;
End;

Procedure ENZ8(V : LongInt);
Begin
  ECC := ECC And Not $0E;
  If (V And $FF) = 0 Then ECC := ECC Or 4;
  If (V And $80) <> 0 Then ECC := ECC Or 8;
End;

Procedure ENZ16(V : LongInt);
Begin
  ECC := ECC And Not $0E;
  If (V And $FFFF) = 0 Then ECC := ECC Or 4;
  If (V And $8000) <> 0 Then ECC := ECC Or 8;
End;

Function S8(V : LongInt) : LongInt;
Begin
  V := V And $FF;
  If V >= $80 Then V := V - $100;
  S8 := V;
End;

{ registre d'index : 0 X 1 Y 2 U 3 S }
Function EGetIx(R : LongInt) : LongInt;
Begin
  Case R Of
    0 : EGetIx := EX;
    1 : EGetIx := EY;
    2 : EGetIx := EU;
  Else
    EGetIx := ES;
  End;
End;

Procedure ESetIx(R, V : LongInt);
Begin
  V := V And $FFFF;
  Case R Of
    0 : EX := V;
    1 : EY := V;
    2 : EU := V;
  Else
    ES := V;
  End;
End;

{ adresse indexee (octet suivant) }
Function EIndexed : LongInt;
Var P, R, A, Ind : LongInt;
Begin
  P := EFetch;
  R := (P Shr 5) And 3;
  If (P And $80) = 0 Then
  Begin
    A := P And $1F;
    If A >= 16 Then A := A - 32;
    EIndexed := (EGetIx(R) + A) And $FFFF;
    Exit;
  End;
  Ind := P And $10;
  Case P And 15 Of
    0 : Begin A := EGetIx(R); ESetIx(R, A + 1); End;
    1 : Begin A := EGetIx(R); ESetIx(R, A + 2); End;
    2 : Begin ESetIx(R, EGetIx(R) - 1); A := EGetIx(R); End;
    3 : Begin ESetIx(R, EGetIx(R) - 2); A := EGetIx(R); End;
    4 : A := EGetIx(R);
    5 : A := EGetIx(R) + S8(EB);
    6 : A := EGetIx(R) + S8(EA);
    8 : Begin A := S8(EFetch); A := EGetIx(R) + A; End;
    9 : Begin A := EFetchW; A := EGetIx(R) + A; End;
    11 : A := EGetIx(R) + ED;
    12 : Begin A := S8(EFetch); A := EPC + A; End;
    13 : Begin A := EFetchW; A := EPC + A; End;
    15 : A := EFetchW;
  Else
    A := 0;
  End;
  A := A And $FFFF;
  If Ind <> 0 Then A := ERdW(A);
  EIndexed := A;
End;

{ adresse du mode M (0 immediat 8, 1 direct, 2 indexe, 3 etendu, 4 immediat 16) }
Function EAdr(M : LongInt) : LongInt;
Begin
  Case M Of
    0 : Begin EAdr := EPC; EPC := (EPC + 1) And $FFFF; End;
    1 : EAdr := (EDP Shl 8) Or EFetch;
    2 : EAdr := EIndexed;
    3 : EAdr := EFetchW;
  Else
    Begin EAdr := EPC; EPC := (EPC + 2) And $FFFF; End;
  End;
End;

Function ESub8(R, M, C : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := R - M - C;
  ECC := ECC And Not $0F;
  If (T And $FF) = 0 Then ECC := ECC Or 4;
  If (T And $80) <> 0 Then ECC := ECC Or 8;
  If T < 0 Then ECC := ECC Or 1;
  If (((R Xor M) And (R Xor T)) And $80) <> 0 Then ECC := ECC Or 2;
  ESub8 := T And $FF;
End;

Function EAdd8(R, M, C : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := R + M + C;
  ECC := ECC And Not $2F;
  If (T And $FF) = 0 Then ECC := ECC Or 4;
  If (T And $80) <> 0 Then ECC := ECC Or 8;
  If T > $FF Then ECC := ECC Or 1;
  If ((R And 15) + (M And 15) + C) > 15 Then ECC := ECC Or $20;
  If (((Not (R Xor M)) And (R Xor T)) And $80) <> 0 Then ECC := ECC Or 2;
  EAdd8 := T And $FF;
End;

Function ESub16(R, M : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := R - M;
  ECC := ECC And Not $0F;
  If (T And $FFFF) = 0 Then ECC := ECC Or 4;
  If (T And $8000) <> 0 Then ECC := ECC Or 8;
  If T < 0 Then ECC := ECC Or 1;
  If (((R Xor M) And (R Xor T)) And $8000) <> 0 Then ECC := ECC Or 2;
  ESub16 := T And $FFFF;
End;

Function EAdd16(R, M : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := R + M;
  ECC := ECC And Not $0F;
  If (T And $FFFF) = 0 Then ECC := ECC Or 4;
  If (T And $8000) <> 0 Then ECC := ECC Or 8;
  If T > $FFFF Then ECC := ECC Or 1;
  If (((Not (R Xor M)) And (R Xor T)) And $8000) <> 0 Then ECC := ECC Or 2;
  EAdd16 := T And $FFFF;
End;

{ operations a un operande : 0 NEG 3 COM 4 LSR 6 ROR 7 ASR 8 ASL 9 ROL
  A DEC C INC D TST F CLR ; rend le resultat }
Function EUnary(Op, V : LongInt) : LongInt;
Var R, C : LongInt;
Begin
  R := V;
  Case Op Of
    0 : R := ESub8(0, V, 0);
    3 : Begin R := (Not V) And $FF; ENZ8(R); ECC := ECC Or 1; End;
    4 : Begin C := V And 1; R := V Shr 1; ENZ8(R); ECC := (ECC And Not 1) Or C; End;
    6 : Begin C := V And 1; R := (V Shr 1) Or ((ECC And 1) Shl 7); ENZ8(R); ECC := (ECC And Not 1) Or C; End;
    7 : Begin C := V And 1; R := (V Shr 1) Or (V And $80); ENZ8(R); ECC := (ECC And Not 1) Or C; End;
    8 : Begin
          C := (V Shr 7) And 1;
          R := (V Shl 1) And $FF;
          ENZ8(R);
          ECC := (ECC And Not 1) Or C;
          If (((V Shr 7) Xor (V Shr 6)) And 1) <> 0 Then ECC := ECC Or 2;
        End;
    9 : Begin
          C := (V Shr 7) And 1;
          R := ((V Shl 1) Or (ECC And 1)) And $FF;
          ENZ8(R);
          ECC := (ECC And Not 1) Or C;
          If (((V Shr 7) Xor (V Shr 6)) And 1) <> 0 Then ECC := ECC Or 2;
        End;
    10 : Begin R := (V - 1) And $FF; C := ECC And 1; ENZ8(R); ECC := ECC Or C; If V = $80 Then ECC := ECC Or 2; End;
    12 : Begin R := (V + 1) And $FF; C := ECC And 1; ENZ8(R); ECC := ECC Or C; If V = $7F Then ECC := ECC Or 2; End;
    13 : Begin C := ECC And 1; ENZ8(V); ECC := ECC Or C; End;
    15 : Begin R := 0; ECC := (ECC And Not $0F) Or 4; End;
  End;
  EUnary := R And $FF;
End;

Function EBranch(C : LongInt) : Boolean;
Var N, Z, V, Cy : Boolean;
Begin
  N := (ECC And 8) <> 0; Z := (ECC And 4) <> 0; V := (ECC And 2) <> 0; Cy := (ECC And 1) <> 0;
  Case C Of
    0 : EBranch := True;
    1 : EBranch := False;
    2 : EBranch := Not (Cy Or Z);
    3 : EBranch := Cy Or Z;
    4 : EBranch := Not Cy;
    5 : EBranch := Cy;
    6 : EBranch := Not Z;
    7 : EBranch := Z;
    8 : EBranch := Not V;
    9 : EBranch := V;
    10 : EBranch := Not N;
    11 : EBranch := N;
    12 : EBranch := N = V;
    13 : EBranch := N <> V;
    14 : EBranch := (Not Z) And (N = V);
  Else
    EBranch := Z Or (N <> V);
  End;
End;

{ registres de TFR/EXG }
Function EGetTR(N : LongInt) : LongInt;
Begin
  Case N Of
    0 : EGetTR := ED;
    1 : EGetTR := EX;
    2 : EGetTR := EY;
    3 : EGetTR := EU;
    4 : EGetTR := ES;
    5 : EGetTR := EPC;
    8 : EGetTR := EA;
    9 : EGetTR := EB;
    10 : EGetTR := ECC;
    11 : EGetTR := EDP;
  Else
    EGetTR := $FF;
  End;
End;

Procedure ESetTR(N, V : LongInt);
Begin
  Case N Of
    0 : ESetD(V);
    1 : EX := V And $FFFF;
    2 : EY := V And $FFFF;
    3 : EU := V And $FFFF;
    4 : ES := V And $FFFF;
    5 : EPC := V And $FFFF;
    8 : EA := V And $FF;
    9 : EB := V And $FF;
    10 : ECC := V And $FF;
    11 : EDP := V And $FF;
  End;
End;

Procedure EPush(Var Sp : LongInt; V : LongInt);
Begin
  Sp := (Sp - 1) And $FFFF;
  EWr(Sp, V);
End;

Function EPull(Var Sp : LongInt) : LongInt;
Begin
  EPull := ERd(Sp);
  Sp := (Sp + 1) And $FFFF;
End;

{ PSHS/PSHU (Other : U ou S selon la pile) }
Procedure EPushRegs(Var Sp : LongInt; M, Other : LongInt);
Begin
  If (M And $80) <> 0 Then Begin EPush(Sp, EPC); EPush(Sp, EPC Shr 8); End;
  If (M And $40) <> 0 Then Begin EPush(Sp, Other); EPush(Sp, Other Shr 8); End;
  If (M And $20) <> 0 Then Begin EPush(Sp, EY); EPush(Sp, EY Shr 8); End;
  If (M And $10) <> 0 Then Begin EPush(Sp, EX); EPush(Sp, EX Shr 8); End;
  If (M And 8) <> 0 Then EPush(Sp, EDP);
  If (M And 4) <> 0 Then EPush(Sp, EB);
  If (M And 2) <> 0 Then EPush(Sp, EA);
  If (M And 1) <> 0 Then EPush(Sp, ECC);
End;

Procedure EPullRegs(Var Sp : LongInt; M : LongInt; Var Other : LongInt);
Var H : LongInt;
Begin
  If (M And 1) <> 0 Then ECC := EPull(Sp);
  If (M And 2) <> 0 Then EA := EPull(Sp);
  If (M And 4) <> 0 Then EB := EPull(Sp);
  If (M And 8) <> 0 Then EDP := EPull(Sp);
  If (M And $10) <> 0 Then Begin H := EPull(Sp); EX := (H Shl 8) Or EPull(Sp); End;
  If (M And $20) <> 0 Then Begin H := EPull(Sp); EY := (H Shl 8) Or EPull(Sp); End;
  If (M And $40) <> 0 Then Begin H := EPull(Sp); Other := (H Shl 8) Or EPull(Sp); End;
  If (M And $80) <> 0 Then Begin H := EPull(Sp); EPC := (H Shl 8) Or EPull(Sp); End;
End;

{ appel OS-9 (SWI2 + code) ; False : attendre une entree }
Function EOs9(Fn : LongInt) : Boolean;
Var K, N, C : LongInt;
Begin
  EOs9 := True;
  ECC := ECC And Not 1;
  Case Fn Of
    $06 : Begin SimExit := EB; SimHalt('fin du programme (F$Exit ' + IStr(EB) + ')'); End;
    $0F : ConStr('Erreur #' + IStr(EB) + #13#10);
    $8A, $8C : Begin
                 N := 0;
                 While N < EY Do
                 Begin
                   C := ERd(EX + N);
                   Inc(N);
                   If C = 13 Then
                   Begin
                     ConOut(13);
                     ConOut(10);
                     If Fn = $8C Then Break;
                   End
                   Else ConOut(C);
                 End;
                 EY := N;
               End;
    $89, $8B : Begin
                 If Not InHasLine Then
                 Begin
                   EOs9 := False;
                   Exit;
                 End;
                 K := 0;
                 Repeat
                   C := ConIn;
                   If C < 0 Then Break;
                   If C = 10 Then C := 13;
                   If K < EY Then
                   Begin
                     EWr(EX + K, C);
                     Inc(K);
                   End;
                   If C = 13 Then Begin ConOut(13); ConOut(10); End Else ConOut(C);
                 Until C = 13;
                 EY := K;
               End;
  End;
End;

Procedure EInit(Entry : LongInt);
Var Mem : LongInt;
Begin
  EA := 0; EB := 0; EX := 0; EY := 0; ECC := $50; EDP := 0;
  If (MB($2000) = $87) And (MB($2001) = $CD) Then
  Begin
    { module OS-9 : zone de donnees en $8000 }
    Mem := (MB($200B) Shl 8) Or MB($200C);
    If Mem < $100 Then Mem := $100;
    If Mem > $6000 Then Mem := $6000;
    EU := $8000;
    EDP := $80;
    EY := ($8000 + Mem + 255) And $FF00;
    ES := EY;
    EX := EY;
    EWr(EX, 13);
    EB := 1; EA := 0;
  End
  Else
  Begin
    EU := $7000;
    ES := $7F00;
  End;
  If Entry < 0 Then Entry := $1000;
  EPC := Entry And $FFFF;
  ES0 := ES;
End;

Procedure EStep;
Var Op, Pg, Lo, Hi, M, A, V, T, Reg16 : LongInt; Ok : Boolean;
Begin
  EOp0 := EPC;
  Op := EFetch;
  Pg := 0;
  If (Op = $10) Or (Op = $11) Then
  Begin
    Pg := Op - $0F;
    Op := EFetch;
  End;
  Hi := Op Shr 4; Lo := Op And 15;
  If Pg = 0 Then
  Begin
    { operations a un operande : 0x, 4x, 5x, 6x, 7x }
    If (Hi = 0) Or (Hi >= 4) And (Hi <= 7) Then
    Begin
      If (Lo = 1) Or (Lo = 2) Or (Lo = 5) Or (Lo = 11) Then
      Begin
        SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(EOp0));
        EPC := EOp0;
        Exit;
      End;
      Case Hi Of
        4 : EA := EUnary(Lo, EA);
        5 : EB := EUnary(Lo, EB);
      Else
        Begin
          Case Hi Of
            0 : A := (EDP Shl 8) Or EFetch;
            6 : A := EIndexed;
          Else
            A := EFetchW;
          End;
          If Lo = 14 Then EPC := A
          Else If Lo = 13 Then V := EUnary(13, ERd(A))
          Else EWr(A, EUnary(Lo, ERd(A)));
        End;
      End;
      Exit;
    End;
    If Hi = 2 Then
    Begin
      A := S8(EFetch);
      If EBranch(Lo) Then EPC := (EPC + A) And $FFFF;
      Exit;
    End;
    If Hi >= 8 Then
    Begin
      M := (Hi - 8) And 3;                             { 0 imm 1 dir 2 idx 3 ext }
      If Hi >= $C Then Reg16 := 1 Else Reg16 := 0;
      { instructions 16 bits : 3 SUBD/ADDD, C CMPX/LDD, E LDX/LDU, F STX/STU, D JSR/STD }
      If (Lo = 3) Or (Lo = 12) Or (Lo = 14) Or (Lo = 15) Or ((Lo = 13) And (Hi >= $C)) Then
      Begin
        If (M = 0) And ((Lo = 15) Or (Lo = 13)) Then
        Begin
          SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(EOp0));
          EPC := EOp0;
          Exit;
        End;
        If M = 0 Then A := EAdr(4) Else A := EAdr(M);
        Case Lo Of
          3 : If Reg16 = 0 Then ESetD(ESub16(ED, ERdW(A))) Else ESetD(EAdd16(ED, ERdW(A)));
          12 : If Reg16 = 0 Then V := ESub16(EX, ERdW(A)) Else Begin ESetD(ERdW(A)); ENZ16(ED); End;
          14 : Begin V := ERdW(A); If Reg16 = 0 Then EX := V Else EU := V; ENZ16(V); End;
          15 : Begin If Reg16 = 0 Then V := EX Else V := EU; EWrW(A, V); ENZ16(V); End;
          13 : Begin EWrW(A, ED); ENZ16(ED); End;
        End;
        Exit;
      End;
      If Lo = 13 Then
      Begin                                            { BSR, JSR }
        If M = 0 Then
        Begin
          A := S8(EFetch);
          A := (EPC + A) And $FFFF;
        End
        Else A := EAdr(M);
        EPush(ES, EPC); EPush(ES, EPC Shr 8);
        EPC := A;
        Exit;
      End;
      If (Lo = 7) And (M = 0) Then
      Begin
        SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(EOp0));
        EPC := EOp0;
        Exit;
      End;
      A := EAdr(M);
      If Reg16 = 0 Then V := EA Else V := EB;
      Case Lo Of
        0 : V := ESub8(V, ERd(A), 0);
        1 : T := ESub8(V, ERd(A), 0);
        2 : V := ESub8(V, ERd(A), ECC And 1);
        4 : Begin V := V And ERd(A); ENZ8(V); End;
        5 : ENZ8(V And ERd(A));
        6 : Begin V := ERd(A); ENZ8(V); End;
        7 : Begin EWr(A, V); ENZ8(V); End;
        8 : Begin V := V Xor ERd(A); ENZ8(V); End;
        9 : V := EAdd8(V, ERd(A), ECC And 1);
        10 : Begin V := V Or ERd(A); ENZ8(V); End;
        11 : V := EAdd8(V, ERd(A), 0);
      End;
      If Reg16 = 0 Then EA := V And $FF Else EB := V And $FF;
      Exit;
    End;
    Case Op Of
      $12 : ;
      $13 : ;
      $16 : Begin A := EFetchW; EPC := (EPC + A) And $FFFF; End;
      $17 : Begin A := EFetchW; EPush(ES, EPC); EPush(ES, EPC Shr 8); EPC := (EPC + A) And $FFFF; End;
      $19 : Begin
              T := 0;
              If ((ECC And $20) <> 0) Or ((EA And 15) > 9) Then T := 6;
              If ((ECC And 1) <> 0) Or (EA > $99) Or ((EA > $8F) And ((EA And 15) > 9)) Then T := T Or $60;
              V := EA + T;
              EA := V And $FF;
              ENZ8(EA);
              If (T And $60) <> 0 Then ECC := ECC Or 1;
            End;
      $1A : ECC := ECC Or EFetch;
      $1C : ECC := ECC And EFetch;
      $1D : Begin If EB >= $80 Then EA := $FF Else EA := 0; ENZ16(ED); End;
      $1E : Begin
              V := EFetch;
              T := EGetTR(V Shr 4);
              ESetTR(V Shr 4, EGetTR(V And 15));
              ESetTR(V And 15, T);
            End;
      $1F : Begin V := EFetch; ESetTR(V And 15, EGetTR(V Shr 4)); End;
      $30 : Begin EX := EIndexed; If EX = 0 Then ECC := ECC Or 4 Else ECC := ECC And Not 4; End;
      $31 : Begin EY := EIndexed; If EY = 0 Then ECC := ECC Or 4 Else ECC := ECC And Not 4; End;
      $32 : ES := EIndexed;
      $33 : EU := EIndexed;
      $34 : EPushRegs(ES, EFetch, EU);
      $35 : EPullRegs(ES, EFetch, EU);
      $36 : EPushRegs(EU, EFetch, ES);
      $37 : EPullRegs(EU, EFetch, ES);
      $39 : Begin
              If ES >= ES0 Then
              Begin
                SimExit := EB;
                SimHalt(Acc('fin du programme (RTS final)'));
                EPC := EOp0;
                Exit;
              End;
              A := EPull(ES);
              EPC := (A Shl 8) Or EPull(ES);
            End;
      $3A : EX := (EX + EB) And $FFFF;
      $3B : Begin
              ECC := EPull(ES);
              If (ECC And $80) <> 0 Then EPullRegs(ES, $7E, EU);
              A := EPull(ES);
              EPC := (A Shl 8) Or EPull(ES);
            End;
      $3C : Begin ECC := ECC And EFetch; EPC := EOp0; SimHalt('CWAI'); End;
      $3D : Begin
              V := EA * EB;
              ESetD(V);
              ECC := ECC And Not 5;
              If V = 0 Then ECC := ECC Or 4;
              If (V And $80) <> 0 Then ECC := ECC Or 1;
            End;
      $3F : Begin EPC := EOp0; SimExit := EB; SimHalt('SWI'); End;
    Else
      Begin
        SimError(Acc('instruction ill^egale $') + H2(Op) + ' en $' + H4(EOp0));
        EPC := EOp0;
      End;
    End;
    Exit;
  End;
  { pages 2 ($10) et 3 ($11) }
  If (Pg = 1) And (Hi = 2) Then
  Begin
    A := EFetchW;
    If EBranch(Lo) Then EPC := (EPC + A) And $FFFF;
    Exit;
  End;
  If Op = $3F Then
  Begin
    If Pg = 1 Then
    Begin
      V := EFetch;
      Ok := EOs9(V);
      If Not Ok Then
      Begin
        EPC := EOp0;
        SimWaitInput;
      End;
    End
    Else
    Begin
      EPC := EOp0;
      SimHalt('SWI3');
    End;
    Exit;
  End;
  If Hi >= 8 Then
  Begin
    M := (Hi - 8) And 3;
    If M = 0 Then A := EAdr(4) Else A := EAdr(M);
    If Pg = 1 Then
      Case Op And $CF Of
        $83 : V := ESub16(ED, ERdW(A));
        $8C : V := ESub16(EY, ERdW(A));
        $8E : Begin EY := ERdW(A); ENZ16(EY); End;
        $8F : Begin EWrW(A, EY); ENZ16(EY); End;
        $CE : Begin ES := ERdW(A); ENZ16(ES); End;
        $CF : Begin EWrW(A, ES); ENZ16(ES); End;
      Else
        Begin
          SimError(Acc('instruction ill^egale $10') + H2(Op) + ' en $' + H4(EOp0));
          EPC := EOp0;
        End;
      End
    Else
      Case Op And $CF Of
        $83 : V := ESub16(EU, ERdW(A));
        $8C : V := ESub16(ES, ERdW(A));
      Else
        Begin
          SimError(Acc('instruction ill^egale $11') + H2(Op) + ' en $' + H4(EOp0));
          EPC := EOp0;
        End;
      End;
    Exit;
  End;
  SimError(Acc('instruction ill^egale $') + H2(Pg + $0F) + H2(Op) + ' en $' + H4(EOp0));
  EPC := EOp0;
End;

Function ERegs(N : LongInt) : String;
Begin
  Case N Of
    0 : ERegs := 'A=' + H2(EA) + ' B=' + H2(EB) + ' X=' + H4(EX) + ' Y=' + H4(EY) + ' U=' + H4(EU) + ' S=' + H4(ES) +
                 ' PC=' + H4(EPC);
    1 : ERegs := 'DP=' + H2(EDP) + ' CC=' + H2(ECC) + ' D=' + H4(ED);
  Else
    ERegs := '';
  End;
End;

Function EFlags : String;
Const N : String[8] = 'EFHINZVC';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do
    If (ECC And (1 Shl K)) <> 0 Then S := S + N[8 - K] Else S := S + '-';
  EFlags := S;
End;

{ ==================================================================== }
{ Coeur Zilog Z8000 (Z8002, non segmente)                               }
{ ==================================================================== }
{ Ecrit pour Assembler Developer d'apres les encodages que produit
  ASMZ8000 (meme depot) : instructions a deux operandes (ADD SUB OR AND
  XOR CP en octet, mot et long ; MULT DIV), LD LDB LDL LDK, CLR COM NEG
  TEST, INC DEC, BIT SET RES, PUSH POP, ADC, JP JR CALL CALR RET, DJNZ
  DBJNZ, IN OUT (direct et indirect), DI EI SC NOP HALT IRET. Modes : R,
  IM, IR (@Rn), DA, X. Registres : R0-R15 (mots), RH0-RH7 et RL0-RL7
  (octets, numeros 0-7 et 8-15), RR0-RR14 (longs). Memoire de 64 Ko
  gros-boutiste ; R15 = pile ($FFF0). E/S : OUTB/OUT vers le port $FF
  affiche, INB/IN du port $FE lit une touche (0 : aucune). HALT termine. }

Var
  QR : Array[0..15] Of LongInt;
  QPC, QFCW, QOp0 : LongInt;

Const
  QFC = $80; QFZ = $40; QFS = $20; QFV = $10; QFD = $08; QFH = $04;

Function QRdB(A : LongInt) : LongInt;
Begin
  QRdB := SMem^[A And $FFFF];
End;

Function QRdW(A : LongInt) : LongInt;
Begin
  A := A And $FFFE;
  QRdW := (SMem^[A] Shl 8) Or SMem^[A + 1];
End;

Procedure QWrB(A, V : LongInt);
Begin
  SMem^[A And $FFFF] := V And $FF;
End;

Procedure QWrW(A, V : LongInt);
Begin
  A := A And $FFFE;
  SMem^[A] := (V Shr 8) And $FF;
  SMem^[A + 1] := V And $FF;
End;

Function QRdL(A : LongInt) : LongInt;
Begin
  QRdL := (QRdW(A) Shl 16) Or QRdW(A + 2);
End;

Procedure QWrL(A, V : LongInt);
Begin
  QWrW(A, V Shr 16);
  QWrW(A + 2, V);
End;

Function QFetch : LongInt;
Begin
  QFetch := QRdW(QPC);
  QPC := (QPC + 2) And $FFFF;
End;

{ registres octets : 0-7 RH0-RH7, 8-15 RL0-RL7 }
Function QGetB(N : LongInt) : LongInt;
Begin
  If N < 8 Then QGetB := (QR[N] Shr 8) And $FF Else QGetB := QR[N - 8] And $FF;
End;

Procedure QSetB(N, V : LongInt);
Begin
  V := V And $FF;
  If N < 8 Then QR[N] := (QR[N] And $FF) Or (V Shl 8) Else QR[N - 8] := (QR[N - 8] And $FF00) Or V;
End;

Function QGetL(N : LongInt) : LongInt;
Begin
  N := N And 14;
  QGetL := (QR[N] Shl 16) Or (QR[N + 1] And $FFFF);
End;

Procedure QSetL(N, V : LongInt);
Begin
  N := N And 14;
  QR[N] := (V Shr 16) And $FFFF;
  QR[N + 1] := V And $FFFF;
End;

{ lecture/ecriture d'un registre de taille Sz (1, 2, 4) }
Function QGetR(N, Sz : LongInt) : LongInt;
Begin
  Case Sz Of
    1 : QGetR := QGetB(N);
    2 : QGetR := QR[N] And $FFFF;
  Else
    QGetR := QGetL(N);
  End;
End;

Procedure QSetR(N, Sz, V : LongInt);
Begin
  Case Sz Of
    1 : QSetB(N, V);
    2 : QR[N] := V And $FFFF;
  Else
    QSetL(N, V);
  End;
End;

Function QRdM(A, Sz : LongInt) : LongInt;
Begin
  Case Sz Of
    1 : QRdM := QRdB(A);
    2 : QRdM := QRdW(A);
  Else
    QRdM := QRdL(A);
  End;
End;

Procedure QWrM(A, Sz, V : LongInt);
Begin
  Case Sz Of
    1 : QWrB(A, V);
    2 : QWrW(A, V);
  Else
    QWrL(A, V);
  End;
End;

{ adresse memoire selon le mode (0 IR, 1 DA/X) et le registre R du champ }
Function QAdr(Md, R : LongInt) : LongInt;
Var A : LongInt;
Begin
  If Md = 0 Then QAdr := QR[R] And $FFFF
  Else
  Begin
    A := QFetch;
    If R <> 0 Then A := A + QR[R];
    QAdr := A And $FFFF;
  End;
End;

{ operande source d'une instruction "registre <- source" (modes R, IM,
  IR, DA, X) }
Function QSrc(Md, R, Sz : LongInt) : LongInt;
Var V : LongInt;
Begin
  If Md = 2 Then QSrc := QGetR(R, Sz)
  Else If (Md = 0) And (R = 0) Then
  Begin
    { immediat : un octet est repete dans le mot, un long prend deux mots }
    V := QFetch;
    If Sz = 1 Then V := V And $FF
    Else If Sz = 4 Then V := (V Shl 16) Or QFetch;
    QSrc := V;
  End
  Else QSrc := QRdM(QAdr(Md, R), Sz);
End;

Procedure QFlagsLogic(V, Sz : LongInt);
Var Sg, M : LongInt;
Begin
  Case Sz Of
    1 : Begin Sg := $80; M := $FF; End;
    2 : Begin Sg := $8000; M := $FFFF; End;
  Else
    Begin Sg := $80000000; M := -1; End;
  End;
  QFCW := QFCW And Not (QFZ Or QFS);
  If (V And M) = 0 Then QFCW := QFCW Or QFZ;
  If (V And Sg) <> 0 Then QFCW := QFCW Or QFS;
End;

{ addition (Sub : soustraction D - S) avec les indicateurs }
Function QArith(D, S, Sz, C : LongInt; Sub : Boolean) : LongInt;
Var R, Sg, M, Cy, DL, SL, RL : LongInt;
Begin
  Case Sz Of
    1 : Begin Sg := $80; M := $FF; End;
    2 : Begin Sg := $8000; M := $FFFF; End;
  Else
    Begin Sg := $80000000; M := -1; End;
  End;
  If Sz < 4 Then
  Begin
    D := D And M; S := S And M;
    If Sub Then R := D - S - C Else R := D + S + C;
    Cy := Ord((R < 0) Or (R > M));
  End
  Else
  Begin
    If Sub Then R := D - S - C Else R := D + S + C;
    { retenue sur 32 bits : par moities }
    DL := D And $FFFF; SL := S And $FFFF;
    If Sub Then
    Begin
      RL := DL - SL - C;
      If RL < 0 Then RL := -1 Else RL := 0;
      Cy := Ord((((D Shr 16) And $FFFF) - ((S Shr 16) And $FFFF) + RL) < 0);
    End
    Else
    Begin
      RL := (DL + SL + C) Shr 16;
      Cy := Ord((((D Shr 16) And $FFFF) + ((S Shr 16) And $FFFF) + RL) > $FFFF);
    End;
  End;
  QFCW := QFCW And Not (QFC Or QFZ Or QFS Or QFV Or QFD Or QFH);
  If Cy <> 0 Then QFCW := QFCW Or QFC;
  If (R And M) = 0 Then QFCW := QFCW Or QFZ;
  If (R And Sg) <> 0 Then QFCW := QFCW Or QFS;
  If Sub Then
  Begin
    QFCW := QFCW Or QFD;
    If (((D Xor S) And (D Xor R)) And Sg) <> 0 Then QFCW := QFCW Or QFV;
  End
  Else If (((Not (D Xor S)) And (D Xor R)) And Sg) <> 0 Then QFCW := QFCW Or QFV;
  QArith := R And M;
End;

Function QCond(C : LongInt) : Boolean;
Var Cy, Z, S, V : Boolean;
Begin
  Cy := (QFCW And QFC) <> 0; Z := (QFCW And QFZ) <> 0; S := (QFCW And QFS) <> 0; V := (QFCW And QFV) <> 0;
  Case C Of
    0 : QCond := False;
    1 : QCond := S <> V;
    2 : QCond := Z Or (S <> V);
    3 : QCond := Cy Or Z;
    4 : QCond := V;
    5 : QCond := S;
    6 : QCond := Z;
    7 : QCond := Cy;
    8 : QCond := True;
    9 : QCond := S = V;
    10 : QCond := (Not Z) And (S = V);
    11 : QCond := (Not Cy) And (Not Z);
    12 : QCond := Not V;
    13 : QCond := Not S;
    14 : QCond := Not Z;
  Else
    QCond := Not Cy;
  End;
End;

Procedure QPush(V : LongInt);
Begin
  QR[15] := (QR[15] - 2) And $FFFF;
  QWrW(QR[15], V);
End;

Function QPop : LongInt;
Begin
  QPop := QRdW(QR[15]);
  QR[15] := (QR[15] + 2) And $FFFF;
End;

Procedure QOut(Port, V : LongInt);
Begin
  If (Port And $FF) = $FF Then ConOut(V);
End;

Function QIn(Port : LongInt) : LongInt;
Var C : LongInt;
Begin
  QIn := 0;
  If (Port And $FF) = $FE Then
  Begin
    C := ConIn;
    If C < 0 Then C := 0;
    QIn := C;
  End;
End;

Procedure QInit(Entry : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do QR[K] := 0;
  QR[15] := $FFF0;
  QFCW := $4000;
  If Entry < 0 Then Entry := 0;
  QPC := Entry And $FFFE;
End;

Procedure QIllegal(W : LongInt);
Begin
  QPC := QOp0;
  SimError(Acc('instruction non simul^ee $') + H4(W) + ' en $' + H4(QOp0));
End;

Procedure QStep;
Var W, Md, Op, Rs, Rd, Sz, A, V, S, R, N, Hi, Lo : LongInt;
Begin
  QOp0 := QPC;
  W := QFetch;
  Md := (W Shr 14) And 3;
  Op := (W Shr 8) And $3F;
  Rs := (W Shr 4) And 15;
  Rd := W And 15;
  { formats courts (bits 15-12) }
  Case W Shr 12 Of
    $C : Begin QSetB((W Shr 8) And 15, W And $FF); Exit; End;          { LDB Rbd,#n }
    $D : Begin                                                          { CALR }
           V := W And $FFF;
           QPush(QPC);
           QPC := (QPC - V * 2) And $FFFF;
           Exit;
         End;
    $E : Begin                                                          { JR cc }
           If QCond((W Shr 8) And 15) Then
           Begin
             V := W And $FF;
             If V >= $80 Then V := V - $100;
             QPC := (QPC + V * 2) And $FFFF;
           End;
           Exit;
         End;
    $F : Begin                                                          { DJNZ / DBJNZ }
           N := (W Shr 8) And 15;
           If (W And $80) <> 0 Then
           Begin
             QR[N] := (QR[N] - 1) And $FFFF;
             V := QR[N];
           End
           Else
           Begin
             V := (QGetB(N) - 1) And $FF;
             QSetB(N, V);
           End;
           If V <> 0 Then QPC := (QPC - (W And $7F) * 2) And $FFFF;
           Exit;
         End;
  End;
  If Md = 3 Then
  Begin
    QIllegal(W);
    Exit;
  End;
  Hi := W Shr 8;
  Lo := W And $FF;
  Case Hi Of
    $7A : Begin QPC := QOp0; SimExit := 0; SimHalt('HALT'); Exit; End;
    $7B : Begin V := QPop; QFCW := V; QPC := QPop; Exit; End;
    $7C : Exit;
    $7F : Begin QPC := QOp0; SimExit := Lo; SimHalt('SC ' + IStr(Lo)); Exit; End;
    $BD : Begin QR[Rs] := Rd; Exit; End;
    $B4..$B7 :
      Begin
        If (Hi And 1) = 0 Then Sz := 1 Else Sz := 2;
        N := Ord((QFCW And QFC) <> 0);
        If Hi <= $B5 Then QSetR(Rd, Sz, QArith(QGetR(Rd, Sz), QGetR(Rs, Sz), Sz, N, False))
        Else QSetR(Rd, Sz, QArith(QGetR(Rd, Sz), QGetR(Rs, Sz), Sz, N, True));
        Exit;
      End;
  End;
  If (Md <> 0) And (Op >= $34) And (Op <= $3F) Then
  Begin
    QIllegal(W);
    Exit;
  End;
  { instructions a deux operandes : registre <- source }
  If (Op <= $0B) Or (Op In [$10, $12, $16]) Then
  Begin
    If Op <= $0B Then
    Begin
      If (Op And 1) = 0 Then Sz := 1 Else Sz := 2;
      N := Op Shr 1;                                   { 0 ADD 1 SUB 2 OR 3 AND 4 XOR 5 CP }
    End
    Else
    Begin
      Sz := 4;
      Case Op Of
        $10 : N := 5;
        $12 : N := 1;
      Else
        N := 0;
      End;
    End;
    S := QSrc(Md, Rs, Sz);
    V := QGetR(Rd, Sz);
    Case N Of
      0 : QSetR(Rd, Sz, QArith(V, S, Sz, 0, False));
      1 : QSetR(Rd, Sz, QArith(V, S, Sz, 0, True));
      2 : Begin R := V Or S; QFlagsLogic(R, Sz); QSetR(Rd, Sz, R); End;
      3 : Begin R := V And S; QFlagsLogic(R, Sz); QSetR(Rd, Sz, R); End;
      4 : Begin R := V Xor S; QFlagsLogic(R, Sz); QSetR(Rd, Sz, R); End;
      5 : R := QArith(V, S, Sz, 0, True);
    End;
    Exit;
  End;
  Case Op Of
    $19, $1B :                                         { MULT, DIV (RRd, source mot) }
      Begin
        S := QSrc(Md, Rs, 2);
        If S >= $8000 Then S := S - $10000;
        If Op = $19 Then
        Begin
          V := QR[Rd Or 1] And $FFFF;
          If V >= $8000 Then V := V - $10000;
          R := V * S;
          QSetL(Rd, R);
          QFlagsLogic(R, 4);
        End
        Else
        Begin
          If S = 0 Then
          Begin
            QPC := QOp0;
            SimError(Acc('DIV : division par z^ero'));
            Exit;
          End;
          V := QGetL(Rd);
          QR[(Rd And 14) + 1] := (V Div S) And $FFFF;
          QR[Rd And 14] := (V Mod S) And $FFFF;
          QFlagsLogic(V Div S, 2);
        End;
      End;
    $14 : QSetL(Rd, QSrc(Md, Rs, 4));                 { LDL RRd, source }
    $1D : QWrL(QAdr(Md, Rs), QGetL(Rd));               { LDL dst, RRs }
    $20, $21 :                                         { LDB/LD Rd, source }
      Begin
        If Op = $20 Then Sz := 1 Else Sz := 2;
        QSetR(Rd, Sz, QSrc(Md, Rs, Sz));
      End;
    $2E, $2F :                                         { LDB/LD dst, Rs (Rs dans le champ bas) }
      Begin
        If Op = $2E Then Sz := 1 Else Sz := 2;
        QWrM(QAdr(Md, Rs), Sz, QGetR(Rd, Sz));
      End;
    $0C, $0D :                                         { COM NEG TEST CLR LD #, PUSH # }
      Begin
        If Op = $0C Then Sz := 1 Else Sz := 2;
        If Md = 2 Then A := -1 Else A := QAdr(Md, Rs);
        If A < 0 Then V := QGetR(Rs, Sz) Else If Rd <> 5 Then V := QRdM(A, Sz) Else V := 0;
        Case Rd Of
          0 : Begin R := Not V; QFlagsLogic(R, Sz); End;
          2 : R := QArith(0, V, Sz, 0, True);
          4 : Begin QFlagsLogic(V, Sz); Exit; End;
          5 : Begin R := QFetch; If Sz = 1 Then R := R And $FF; End;
          8 : R := 0;
          9 : Begin
                QR[Rs] := (QR[Rs] - 2) And $FFFF;
                QWrW(QR[Rs], QFetch);
                Exit;
              End;
          7 : Begin Exit; End;
        Else
          Begin QIllegal(W); Exit; End;
        End;
        If A < 0 Then QSetR(Rs, Sz, R) Else QWrM(A, Sz, R);
      End;
    $22..$27 :                                         { RESB RES SETB SET BITB BIT }
      Begin
        If (Op And 1) = 0 Then Sz := 1 Else Sz := 2;
        If Md = 2 Then A := -1 Else A := QAdr(Md, Rs);
        If A < 0 Then V := QGetR(Rs, Sz) Else V := QRdM(A, Sz);
        N := 1 Shl Rd;
        Case (Op - $22) Shr 1 Of
          0 : V := V And Not N;
          1 : V := V Or N;
          2 : Begin
                If (V And N) = 0 Then QFCW := QFCW Or QFZ Else QFCW := QFCW And Not QFZ;
                Exit;
              End;
        End;
        If A < 0 Then QSetR(Rs, Sz, V) Else QWrM(A, Sz, V);
      End;
    $28..$2B :                                         { INCB INC DECB DEC }
      Begin
        If (Op And 1) = 0 Then Sz := 1 Else Sz := 2;
        If Md = 2 Then A := -1 Else A := QAdr(Md, Rs);
        If A < 0 Then V := QGetR(Rs, Sz) Else V := QRdM(A, Sz);
        N := QFCW And QFC;
        If Op <= $29 Then R := QArith(V, Rd + 1, Sz, 0, False) Else R := QArith(V, Rd + 1, Sz, 0, True);
        QFCW := (QFCW And Not QFC) Or N;
        If A < 0 Then QSetR(Rs, Sz, R) Else QWrM(A, Sz, R);
      End;
    $13 : If Md = 2 Then                              { PUSH @Rd, Rs }
          Begin
            QR[Rs] := (QR[Rs] - 2) And $FFFF;
            QWrW(QR[Rs], QR[Rd]);
          End
          Else
          Begin
            V := QSrc(Md, Rd, 2);
            QR[Rs] := (QR[Rs] - 2) And $FFFF;
            QWrW(QR[Rs], V);
          End;
    $17 : Begin                                        { POP dst, @Rs }
            V := QRdW(QR[Rs]);
            QR[Rs] := (QR[Rs] + 2) And $FFFF;
            If Md = 2 Then QR[Rd] := V Else QWrW(QAdr(Md, Rd), V);
          End;
    $1E : Begin                                        { JP cc, dst }
            If Md = 2 Then
            Begin
              { RET cc ($9E) }
              If QCond(Rd) Then QPC := QPop;
            End
            Else
            Begin
              A := QAdr(Md, Rs);
              If QCond(Rd) Then QPC := A;
            End;
          End;
    $1F : Begin                                        { CALL }
            A := QAdr(Md, Rs);
            QPush(QPC);
            QPC := A;
          End;
    $3A, $3B :                                         { IN/OUT direct }
      Begin
        If Op = $3A Then Sz := 1 Else Sz := 2;
        A := QFetch;
        If Rd = 4 Then QSetR(Rs, Sz, QIn(A))
        Else If Rd = 6 Then QOut(A, QGetR(Rs, Sz))
        Else QIllegal(W);
      End;
    $3C, $3D :                                         { IN Rd, @Rp }
      Begin
        If Op = $3C Then Sz := 1 Else Sz := 2;
        QSetR(Rd, Sz, QIn(QR[Rs]));
      End;
    $3E, $3F :                                         { OUT @Rp, Rs }
      Begin
        If Op = $3E Then Sz := 1 Else Sz := 2;
        QOut(QR[Rs], QGetR(Rd, Sz));
      End;
  Else
    QIllegal(W);
  End;
End;

Function QRegs(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  Case N Of
    0 : For K := 0 To 7 Do S := S + 'R' + IStr(K) + '=' + H4(QR[K]) + ' ';
    1 : For K := 8 To 15 Do S := S + 'R' + IStr(K) + '=' + H4(QR[K]) + ' ';
    2 : S := 'PC=' + H4(QPC) + ' FCW=' + H4(QFCW);
  End;
  QRegs := S;
End;

Function QFlags : String;
Const N : String[6] = 'CZSVDH';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To 5 Do
    If (QFCW And ($80 Shr K)) <> 0 Then S := S + N[K + 1] Else S := S + '-';
  QFlags := S;
End;

{ ==================================================================== }
{ Interpreteur de p-Code UCSD (II.0/II.1)                               }
{ ==================================================================== }
{ Ecrit pour Assembler Developer d'apres les encodages d'ASMPCODE (meme
  depot) et sa convention d'execution : le fichier .COD est du p-Code
  brut charge a l'adresse 0 et execute depuis son premier octet ; pile
  d'evaluation de mots de 16 bits ; zone globale (LDO, SRO, SLDOn, LAO)
  en $8000 + 2 x n, variables locales (LDL, STL, SLDLn, LLA, et LOD,
  STR, LDA quel que soit le niveau) en $9000 + 2 x n. Entrees-sorties
  par les procedures du segment 0 (CXP 0,n) : 13 ecrire un entier, 17
  un caractere, 19 une chaine (adresse poussee par LSA, puis longueur),
  22 fin de ligne, 7 lire un caractere, 8 lire un entier. Sauts FJP,
  UJP, EFJ, NFJ relatifs a l'instruction suivante. Fin : CSP 4 (EXIT,
  code depile), XIT ou RNP. Les reels, les ensembles et les appels de
  procedures (CIP, CLP, CGP, CXP hors segment 0) ne sont pas simules. }

Const
  PCGLOB = $8000;
  PCLOC = $9000;
  PCSTK = 512;

Var
  CIpc, COp0, CSp : LongInt;
  CStk : Array[0..PCSTK - 1] Of LongInt;

Function CRdW(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  A := A And $FFFF;
  V := SMem^[A] Or (SMem^[(A + 1) And $FFFF] Shl 8);
  If V >= $8000 Then V := V - $10000;
  CRdW := V;
End;

Procedure CWrW(A, V : LongInt);
Begin
  A := A And $FFFF;
  SMem^[A] := V And $FF;
  SMem^[(A + 1) And $FFFF] := (V Shr 8) And $FF;
End;

Function CByte : LongInt;
Begin
  CByte := SMem^[CIpc And $FFFF];
  CIpc := (CIpc + 1) And $FFFF;
End;

Function CSByte : LongInt;
Var V : LongInt;
Begin
  V := CByte;
  If V >= 128 Then V := V - 256;
  CSByte := V;
End;

Function CBig : LongInt;
Var V : LongInt;
Begin
  V := CByte;
  If V >= 128 Then V := ((V And $7F) Shl 8) Or CByte;
  CBig := V;
End;

Function CWord : LongInt;
Var L : LongInt;
Begin
  L := CByte;
  L := L Or (CByte Shl 8);
  If L >= $8000 Then L := L - $10000;
  CWord := L;
End;

Procedure CPush(V : LongInt);
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  If CSp >= PCSTK Then
  Begin
    SimError(Acc('d^ebordement de la pile d''^evaluation'));
    Exit;
  End;
  CStk[CSp] := V;
  Inc(CSp);
End;

Function CPop : LongInt;
Begin
  If CSp <= 0 Then
  Begin
    SimError(Acc('pile d''^evaluation vide (PC $') + H4(COp0) + ')');
    CPop := 0;
    Exit;
  End;
  Dec(CSp);
  CPop := CStk[CSp];
End;

Function CBool(B : Boolean) : LongInt;
Begin
  If B Then CBool := 1 Else CBool := 0;
End;

Procedure CJump(D : LongInt);
Begin
  CIpc := (CIpc + D) And $FFFF;
End;

{ CXP 0,n : runtime SYSTEM ; False : attendre une entree }
Function CSys(N : LongInt) : Boolean;
Var A, L, K, C : LongInt; S : String;
Begin
  CSys := True;
  Case N Of
    13 : ConStr(IStr(CPop));
    17 : ConOut(CPop);
    19 : Begin
           L := CPop;
           A := CPop;
           For K := 1 To L Do ConOut(SMem^[(A + K) And $FFFF]);
         End;
    22 : Begin ConOut(13); ConOut(10); End;
    7 : Begin
          C := ConIn;
          If C < 0 Then Begin CSys := False; Exit; End;
          If C = 10 Then C := 13;
          ConOut(C);
          If C = 13 Then ConOut(10);
          CPush(C);
        End;
    8 : Begin
          If Not KReadLine(S) Then Begin CSys := False; Exit; End;
          CPush(KNumOf(S));
        End;
  Else
    SimError('CXP 0,' + IStr(N) + Acc(' : proc^edure du syst^eme non simul^ee'));
  End;
End;

Procedure CInit(Entry : LongInt);
Begin
  CSp := 0;
  If Entry < 0 Then Entry := 0;
  CIpc := Entry And $FFFF;
  KEcho := True;
End;

Procedure CStep;
Var Op, A, B, V, N : LongInt;
Begin
  COp0 := CIpc;
  Op := CByte;
  If Op < 128 Then
  Begin
    CPush(Op);                                         { SLDC }
    Exit;
  End;
  If (Op >= 216) And (Op <= 231) Then
  Begin
    CPush(CRdW(PCLOC + (Op - 215) * 2));               { SLDLn }
    Exit;
  End;
  If (Op >= 232) And (Op <= 247) Then
  Begin
    CPush(CRdW(PCGLOB + (Op - 231) * 2));              { SLDOn }
    Exit;
  End;
  If Op >= 248 Then
  Begin
    A := CPop;                                         { SINDn }
    CPush(CRdW(A + (Op - 248) * 2));
    Exit;
  End;
  Case Op Of
    128 : CPush(Abs(CPop));                            { ABI }
    130 : Begin B := CPop; A := CPop; CPush(A + B); End;   { ADI }
    132 : Begin B := CPop; A := CPop; CPush(A And B); End; { LAND }
    134 : Begin
            B := CPop; A := CPop;                      { DVI }
            If B = 0 Then Begin SimError(Acc('DVI : division par z^ero')); Exit; End;
            CPush(A Div B);
          End;
    136 : Begin B := CPop; A := CPop; V := CPop; CPush(V); End;   { CHK (bornes non verifiees) }
    141 : Begin B := CPop; A := CPop; CPush(A Or B); End;  { IOR }
    142 : Begin
            B := CPop; A := CPop;                      { MODI }
            If B = 0 Then Begin SimError(Acc('MODI : division par z^ero')); Exit; End;
            CPush(A Mod B);
          End;
    143 : Begin B := CPop; A := CPop; CPush(A * B); End;   { MPI }
    145 : CPush(-CPop);                                { NGI }
    147 : CPush(CBool(CPop = 0));                      { LNOT }
    149 : Begin B := CPop; A := CPop; CPush(A - B); End;   { SBI }
    152 : Begin A := CPop; CPush(A * A); End;          { SQI }
    154 : Begin V := CPop; A := CPop; CWrW(A, V); End;    { STO }
    158 : Begin                                        { CSP }
            N := CByte;
            If N = 4 Then
            Begin
              If CSp > 0 Then SimExit := CPop Else SimExit := 0;
              SimHalt('fin du programme (CSP 4, EXIT ' + IStr(SimExit) + ')');
            End
            Else If N = 0 Then
            Else SimError('CSP ' + IStr(N) + Acc(' non simul^e'));
          End;
    159 : CPush(0);                                    { LDCN }
    160 : N := CByte;                                  { ADJ }
    161 : Begin V := CSByte; If CPop = 0 Then CJump(V); End;   { FJP }
    162 : Begin V := CBig; CPush(CPop + V * 2); End;   { INC }
    163 : Begin V := CBig; A := CPop; CPush(CRdW(A + V * 2)); End;  { IND }
    164 : Begin V := CBig; B := CPop; A := CPop; CPush(A + B * V * 2); End;  { IXA }
    165 : CPush(PCGLOB + CBig * 2);                    { LAO }
    166 : Begin                                        { LSA : adresse de l'octet de longueur }
            CPush(CIpc);
            N := CByte;
            CIpc := (CIpc + N) And $FFFF;
          End;
    169 : CPush(CRdW(PCGLOB + CBig * 2));              { LDO }
    171 : Begin V := CBig; CWrW(PCGLOB + V * 2, CPop); End;  { SRO }
    173, 214 : Begin                                   { RNP, XIT }
                 SimExit := 0;
                 SimHalt(Acc('fin du programme (retour de la proc^edure principale)'));
               End;
    178 : Begin N := CByte; CPush(PCLOC + CBig * 2); End;    { LDA }
    182 : Begin N := CByte; CPush(CRdW(PCLOC + CBig * 2)); End;  { LOD }
    184 : Begin N := CByte; V := CBig; CWrW(PCLOC + V * 2, CPop); End;  { STR }
    185 : CJump(CSByte);                               { UJP }
    195 : Begin B := CPop; A := CPop; CPush(CBool(A = B)); End;   { EQUI }
    196 : Begin B := CPop; A := CPop; CPush(CBool(A >= B)); End;  { GEQI }
    197 : Begin B := CPop; A := CPop; CPush(CBool(A > B)); End;   { GRTI }
    198 : CPush(PCLOC + CBig * 2);                     { LLA }
    199 : CPush(CWord);                                { LDCI }
    200 : Begin B := CPop; A := CPop; CPush(CBool(A <= B)); End;  { LEQI }
    201 : Begin B := CPop; A := CPop; CPush(CBool(A < B)); End;   { LESI }
    202 : CPush(CRdW(PCLOC + CBig * 2));               { LDL }
    203 : Begin B := CPop; A := CPop; CPush(CBool(A <> B)); End;  { NEQI }
    204 : Begin V := CBig; CWrW(PCLOC + V * 2, CPop); End;   { STL }
    205 : Begin                                        { CXP }
            N := CByte;
            V := CByte;
            If N <> 0 Then
            Begin
              SimError('CXP ' + IStr(N) + ',' + IStr(V) + Acc(' : segment non simul^e'));
              Exit;
            End;
            If Not CSys(V) Then
            Begin
              CIpc := COp0;
              SimWaitInput;
            End;
          End;
    211 : Begin V := CSByte; B := CPop; A := CPop; If A <> B Then CJump(V); End;  { EFJ }
    212 : Begin V := CSByte; B := CPop; A := CPop; If A = B Then CJump(V); End;   { NFJ }
    213 : Begin CIpc := COp0 + 1; SimHalt('BPT'); End;  { BPT }
    215 : ;                                            { NOP }
  Else
    Begin
      CIpc := COp0;
      SimError('p-Code ' + IStr(Op) + Acc(' non simul^e (r^eels, ensembles, appels)'));
    End;
  End;
End;

Function CRegs(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  Case N Of
    0 : CRegs := 'IPC=' + H4(CIpc) + ' pile : ' + IStr(CSp) + ' mot(s)';
    1 : Begin
          S := 'sommet :';
          For K := CSp - 1 DownTo MaxI(0, CSp - 6) Do S := S + ' ' + IStr(CStk[K]);
          CRegs := S;
        End;
    2 : Begin
          S := 'globales :';
          For K := 1 To 6 Do S := S + ' ' + IStr(CRdW(PCGLOB + K * 2));
          CRegs := S;
        End;
  Else
    CRegs := '';
  End;
End;

{ ==================================================================== }
{ Coeur Intel 8089 (processeur d'entrees-sorties, un canal)             }
{ ==================================================================== }
{ Ecrit pour Assembler Developer d'apres les encodages que produit
  ASM89 (meme depot). Un seul canal execute son programme ; les
  registres GA GB GC BC TP IX CC MC et PP sont des mots de 16 bits
  (adresses de 64 Ko). Format : octet 0 = registre, bit ou pointeur
  (bits 7-5), taille du deplacement ou de l'immediat (bits 4-3), mode
  d'adressage (bits 2-1 : [P], [P].d, [P+IX], [P+IX+]), largeur (bit 0) ;
  octet 1 = operation (bits 7-2) et pointeur de base (bits 1-0 : GA GB
  GC PP). Instructions : MOV MOVB MOVI MOVBI MOVP LPD LPDI ADD(B)(I)
  AND(B)(I) OR(B)(I) INC(B) DEC(B) NOT(B) SETB CLR CALL JMP JZ JNZ
  JZB JNZB JMCE JMCNE JBT JNBT TSL WID XFER SINTR HLT NOP (et les
  formes longues). Un octet ecrit en $FF00 est affiche ; HLT termine. }

Var
  GR : Array[0..8] Of LongInt;         { 0 GA 1 GB 2 GC 3 BC 4 TP 5 IX 6 CC 7 MC 8 PP }
  GOp0 : LongInt;

Function GRd8(A : LongInt) : LongInt;
Begin
  GRd8 := SMem^[A And $FFFF];
End;

Function GRd16(A : LongInt) : LongInt;
Begin
  GRd16 := GRd8(A) Or (GRd8(A + 1) Shl 8);
End;

Procedure GWr8(A, V : LongInt);
Begin
  A := A And $FFFF;
  If A = $FF00 Then ConOut(V);
  SMem^[A] := V And $FF;
End;

Procedure GWr16(A, V : LongInt);
Begin
  GWr8(A, V);
  If (A And $FFFF) <> $FF00 Then GWr8(A + 1, V Shr 8) Else SMem^[$FF01] := (V Shr 8) And $FF;
End;

Function GFetch : LongInt;
Begin
  GFetch := SMem^[GR[4] And $FFFF];
  GR[4] := (GR[4] + 1) And $FFFF;
End;

{ adresse de l'operande memoire (mode et base de l'instruction) }
Function GMem(Md, Base : LongInt) : LongInt;
Var A : LongInt;
Begin
  If Base = 3 Then A := GR[8] Else A := GR[Base];
  Case Md Of
    1 : A := A + GFetch;
    2 : A := A + GR[5];
    3 : Begin A := A + GR[5]; GR[5] := (GR[5] + 1) And $FFFF; End;
  End;
  GMem := A And $FFFF;
End;

{ immediat ou deplacement de N octets (signe) }
Function GImm(N : LongInt; Sgn : Boolean) : LongInt;
Var V : LongInt;
Begin
  If N = 2 Then
  Begin
    V := GFetch;
    V := V Or (GFetch Shl 8);
    If Sgn And (V >= $8000) Then V := V - $10000;
  End
  Else If N = 1 Then
  Begin
    V := GFetch;
    If Sgn And (V >= $80) Then V := V - $100;
  End
  Else V := 0;
  GImm := V;
End;

Procedure GInit(Entry : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 8 Do GR[K] := 0;
  GR[8] := $FE00;
  If Entry < 0 Then Entry := 0;
  GR[4] := Entry And $FFFF;
End;

Procedure GStep;
Var B0, B1, R, Wb, Md, W, Op, Base, A, V, D, N : LongInt; Wd : Boolean;
Begin
  GOp0 := GR[4];
  B0 := GFetch;
  B1 := GFetch;
  R := (B0 Shr 5) And 7;
  Wb := (B0 Shr 3) And 3;
  Md := (B0 Shr 1) And 3;
  W := B0 And 1;
  Wd := W <> 0;
  Op := B1 And $FC;
  Base := B1 And 3;
  { formes sans operande }
  If (B0 = 0) And (B1 = 0) Then Exit;                       { NOP }
  If (B0 = $20) And (B1 = $48) Then
  Begin
    GR[4] := GOp0;
    SimExit := 0;
    SimHalt('HLT');
    Exit;
  End;
  If ((B0 = $40) Or (B0 = $60)) And (B1 = 0) Then Exit;     { SINTR, XFER }
  If ((B0 And $9F) = $80) And (B1 = 0) Then Exit;           { WID }
  Case Op Of
    $30, $20, $28, $24, $38, $3C, $2C :                     { operations registre (immediat) }
      If (Op = $38) Or (Op = $3C) Or (Op = $2C) Then
      Begin
        Case Op Of
          $38 : GR[R] := (GR[R] + 1) And $FFFF;
          $3C : GR[R] := (GR[R] - 1) And $FFFF;
        Else
          GR[R] := (Not GR[R]) And $FFFF;
        End;
      End
      Else
      Begin
        If Wb = 2 Then V := GImm(2, R = 4) Else V := GImm(1, True);
        Case Op Of
          $30 : GR[R] := V And $FFFF;
          $20 : GR[R] := (GR[R] + V) And $FFFF;
          $28 : GR[R] := GR[R] And V And $FFFF;
          $24 : GR[R] := (GR[R] Or V) And $FFFF;
        End;
      End;
    $08 : Begin                                             { LPDI }
            V := GImm(2, False);
            D := GImm(2, False);
            GR[R] := (V + D * 16) And $FFFF;
          End;
    $80, $A0, $A8, $A4, $AC, $8C, $88 :                     { registre <- memoire }
      Begin
        A := GMem(Md, Base);
        If Wd Or (Op = $8C) Or (Op = $88) Then V := GRd16(A) Else V := GRd8(A);
        Case Op Of
          $80, $8C, $88 : GR[R] := V;
          $A0 : GR[R] := (GR[R] + V) And $FFFF;
          $A8 : GR[R] := GR[R] And V;
          $A4 : GR[R] := GR[R] Or V;
          $AC : GR[R] := (Not V) And $FFFF;
        End;
      End;
    $84, $D0, $D8, $D4, $98 :                               { memoire <- registre }
      Begin
        A := GMem(Md, Base);
        If Wd Or (Op = $98) Then V := GRd16(A) Else V := GRd8(A);
        Case Op Of
          $84, $98 : V := GR[R];
          $D0 : V := V + GR[R];
          $D8 : V := V And GR[R];
          $D4 : V := V Or GR[R];
        End;
        If Wd Or (Op = $98) Then GWr16(A, V) Else GWr8(A, V);
      End;
    $90 : Begin                                             { MOV memoire -> memoire }
            A := GMem(Md, Base);
            If Wd Then V := GRd16(A) Else V := GRd8(A);
            B0 := GFetch;
            B1 := GFetch;
            A := GMem((B0 Shr 1) And 3, B1 And 3);
            If (B0 And 1) <> 0 Then GWr16(A, V) Else GWr8(A, V);
          End;
    $4C, $C0, $C8, $C4 :                                    { memoire <- immediat }
      Begin
        A := GMem(Md, Base);
        If Wd Then V := GImm(2, False) Else V := GImm(1, False);
        If Op <> $4C Then
        Begin
          If Wd Then D := GRd16(A) Else D := GRd8(A);
          Case Op Of
            $C0 : V := D + V;
            $C8 : V := D And V;
            $C4 : V := D Or V;
          End;
        End;
        If Wd Then GWr16(A, V) Else GWr8(A, V);
      End;
    $E8, $EC, $DC :                                         { INC DEC NOT memoire }
      Begin
        A := GMem(Md, Base);
        If Wd Then V := GRd16(A) Else V := GRd8(A);
        Case Op Of
          $E8 : V := V + 1;
          $EC : V := V - 1;
        Else
          V := Not V;
        End;
        If Wd Then GWr16(A, V) Else GWr8(A, V);
      End;
    $F4, $F8 :                                              { SETB, CLR bit }
      Begin
        A := GMem(Md, Base);
        V := GRd8(A);
        If Op = $F4 Then V := V Or (1 Shl R) Else V := V And Not (1 Shl R);
        GWr8(A, V);
      End;
    $E0, $E4, $B0, $B4, $B8, $BC :                          { sauts conditionnels }
      Begin
        If ((Op = $E0) Or (Op = $E4)) And (W = 0) And (R <> 0) Then
        Begin
          { forme registre : JZ R / JNZ R }
          V := GR[R];
          A := -1;
        End
        Else A := GMem(Md, Base);
        If A >= 0 Then
        Begin
          If Wd Then V := GRd16(A) Else V := GRd8(A);
        End;
        If Wb = 2 Then D := GImm(2, True) Else D := GImm(1, True);
        Case Op Of
          $E0 : N := Ord(V <> 0);
          $E4 : N := Ord(V = 0);
          $B0 : N := Ord(((V And (GR[7] Shr 8)) And $FF) = (GR[7] And $FF));
          $B4 : N := Ord(((V And (GR[7] Shr 8)) And $FF) <> (GR[7] And $FF));
          $BC : N := Ord((V And (1 Shl R)) <> 0);
        Else
          N := Ord((V And (1 Shl R)) = 0);
        End;
        If N <> 0 Then GR[4] := (GR[4] + D) And $FFFF;
      End;
    $9C : Begin                                             { CALL : TP de retour en memoire }
            A := GMem(Md, Base);
            If Wb = 2 Then D := GImm(2, True) Else D := GImm(1, True);
            GWr16(A, GR[4]);
            GR[4] := (GR[4] + D) And $FFFF;
          End;
    $94 : Begin                                             { TSL }
            A := GMem(Md, Base);
            V := GFetch;
            D := GImm(1, True);
            If GRd8(A) = 0 Then GWr8(A, V) Else GR[4] := (GR[4] + D) And $FFFF;
          End;
  Else
    Begin
      GR[4] := GOp0;
      SimError(Acc('instruction non simul^ee ') + H2(B0) + ' ' + H2(B1) + ' en $' + H4(GOp0));
    End;
  End;
End;

Function GRegs(N : LongInt) : String;
Begin
  Case N Of
    0 : GRegs := 'GA=' + H4(GR[0]) + ' GB=' + H4(GR[1]) + ' GC=' + H4(GR[2]) + ' BC=' + H4(GR[3]) + ' TP=' + H4(GR[4]);
    1 : GRegs := 'IX=' + H4(GR[5]) + ' CC=' + H4(GR[6]) + ' MC=' + H4(GR[7]) + ' PP=' + H4(GR[8]);
  Else
    GRegs := '';
  End;
End;

{ ==================================================================== }
{ Simulateur : commande des coeurs, points d'arret, fenetre Execution   }
{ ==================================================================== }
{ SimStep1 fait executer une instruction au coeur du processeur choisi.
  L'execution continue (Ctrl+F9) tourne a la minuterie 9 : chaque
  WM_TIMER execute des instructions pendant 30 ms au plus, puis rend la
  main a PM. Le pas a pas principal (F8) execute une instruction ; si
  c'etait un appel de sous-programme (la pile a recu l'adresse de retour
  qui suit l'instruction, ou LR pour l'ARM), l'execution continue
  jusqu'au retour a cette adresse avec la pile revenue a son niveau. }

Var
  SimWasRun : Boolean;                 { SS_INPUT : reprendre l'execution continue }
  SimLastLine : LongInt;               { ligne du source du PC (-1 : inconnue) }
  SimSlice : LongInt;                  { instructions de la derniere tranche }

{ compteur programme du coeur courant }
Function SimPC : LongInt;
Begin
  Case SimCpu Of
    CPU_Z80, CPU_8080 : SimPC := ZPC;
    CPU_6502 : SimPC := PPC;
    CPU_68K : SimPC := KPC;
    CPU_ARM : SimPC := AR[15];
    CPU_430 : SimPC := MR[0];
    CPU_6809 : SimPC := EPC;
    CPU_Z8K : SimPC := QPC;
    CPU_PCODE : SimPC := CIpc;
    CPU_8089 : SimPC := GR[4];
  Else
    SimPC := 0;
  End;
End;

{ pointeur de pile (-1 : pas de pile de retour) }
Function SimSP : LongInt;
Begin
  Case SimCpu Of
    CPU_Z80, CPU_8080 : SimSP := ZSP;
    CPU_6502 : SimSP := PS;
    CPU_68K : SimSP := KR[15];
    CPU_ARM : SimSP := AR[13];
    CPU_430 : SimSP := MR[1];
    CPU_6809 : SimSP := ES;
    CPU_Z8K : SimSP := QR[15];
  Else
    SimSP := -1;
  End;
End;

{ adresse de retour empilee par un appel qui vient d'etre execute depuis
  Pc0 (pile Sp0 avant l'appel) ; -1 si l'instruction n'etait pas un appel }
Function SimRetAddr(Pc0, Sp0, Lr0 : LongInt) : LongInt;
Var R, Sp : LongInt;
Begin
  SimRetAddr := -1;
  Sp := SimSP;
  R := -1;
  Case SimCpu Of
    CPU_Z80, CPU_8080 : If (Sp = ((Sp0 - 2) And $FFFF)) Then R := MB(Sp) Or (MB(Sp + 1) Shl 8);
    CPU_6502 : If Sp = ((Sp0 - 2) And $FF) Then R := ((MB($100 + ((Sp + 1) And $FF)) Or (MB($100 + ((Sp + 2) And $FF)) Shl 8)) + 1) And $FFFF;
    CPU_68K : If Sp = Sp0 - 4 Then R := (MB(Sp) Shl 24) Or (MB(Sp + 1) Shl 16) Or (MB(Sp + 2) Shl 8) Or MB(Sp + 3);
    CPU_ARM : If (AR[14] <> Lr0) And ((AR[14] And Not 1) > Pc0) And ((AR[14] And Not 1) <= Pc0 + 4) Then
                R := AR[14] And Not 1;
    CPU_430 : If Sp = ((Sp0 - 2) And $FFFF) Then R := MB(Sp) Or (MB(Sp + 1) Shl 8);
    CPU_6809 : If Sp = ((Sp0 - 2) And $FFFF) Then R := (MB(Sp) Shl 8) Or MB(Sp + 1);
    CPU_Z8K : If Sp = ((Sp0 - 2) And $FFFF) Then R := (MB(Sp) Shl 8) Or MB(Sp + 1);
  End;
  { l'adresse de retour suit l'instruction d'appel (au plus 10 octets) }
  If (R > Pc0) And (R <= Pc0 + 10) And (SimPC <> R) Then SimRetAddr := R;
End;

Function SimRegs(N : LongInt) : String;
Begin
  Case SimCpu Of
    CPU_Z80, CPU_8080 : SimRegs := ZRegs(N);
    CPU_6502 : SimRegs := PRegs(N);
    CPU_68K : SimRegs := KRegs(N);
    CPU_ARM : SimRegs := ARegs(N);
    CPU_430 : SimRegs := MRegs(N);
    CPU_6809 : SimRegs := ERegs(N);
    CPU_Z8K : SimRegs := QRegs(N);
    CPU_PCODE : SimRegs := CRegs(N);
    CPU_8089 : SimRegs := GRegs(N);
  Else
    SimRegs := '';
  End;
End;

Function SimFlags : String;
Begin
  Case SimCpu Of
    CPU_Z80, CPU_8080 : SimFlags := ZFlags;
    CPU_6502 : SimFlags := PFlags;
    CPU_68K : SimFlags := KFlags;
    CPU_ARM : SimFlags := AFlags;
    CPU_430 : SimFlags := MFlags;
    CPU_6809 : SimFlags := EFlags;
    CPU_Z8K : SimFlags := QFlags;
  Else
    SimFlags := '';
  End;
End;

{ une instruction }
Procedure SimStep1;
Begin
  Case SimCpu Of
    CPU_Z80, CPU_8080 : ZStep;
    CPU_6502 : PStep;
    CPU_68K : KStep;
    CPU_ARM : AStep;
    CPU_430 : MStep;
    CPU_6809 : EStep;
    CPU_Z8K : QStep;
    CPU_PCODE : CStep;
    CPU_8089 : GStep;
  Else
    SimError(Acc('aucun simulateur pour ce processeur'));
  End;
  If SimState <> SS_INPUT Then Inc(SimIns);
End;

{ (re)demarrer le coeur au point d'entree du fichier charge }
Procedure SimCoreInit;
Var E : LongInt;
Begin
  E := SimEntry;
  If (E <= 0) And (SimLo > 0) And (SimLo < SIMMEM) Then E := SimLo;
  If (E < 0) And (SimLo >= SIMMEM) Then E := -1;
  KEcho := True;
  Case SimCpu Of
    CPU_Z80 : ZInit(E, False);
    CPU_8080 : ZInit(E, True);
    CPU_6502 : PInit(E);
    CPU_68K : KInit(E);
    CPU_ARM : AInit(E);
    CPU_430 : MInit(E);
    CPU_6809 : EInit(E);
    CPU_Z8K : QInit(E);
    CPU_PCODE : CInit(E);
    CPU_8089 : GInit(E);
  End;
  SimIns := 0;
  SimExit := 0;
  SimState := SS_PAUSE;
  SimMsg := Acc('pr^xt');
  SimStopAt := -1;
  SimStopSP := -1;
  MemView := SimPC And Not 15;
  RunStart := KTicks;
End;

{ charger le fichier produit N et preparer le coeur ; Faux : SimMsg dit pourquoi }
Function SimLoad(N : String; Cpu : LongInt; Lst : String) : Boolean;
Begin
  SimLoad := False;
  SimCpu := Cpu;
  SimFile := N;
  SimLoaded := False;
  If Not LoadImage(N, Cpu, Lst) Then
  Begin
    SimState := SS_ERROR;
    Exit;
  End;
  SimLoaded := True;
  ConClear;
  InH := 0; InT := 0;
  SimCoreInit;
  SimLoad := True;
End;

{ ---- points d'arret ---- }

Function IsBreak(A : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsBreak := False;
  For K := 1 To NBrk Do
    If BrkAdr[K] = A Then
    Begin
      IsBreak := True;
      Exit;
    End;
End;

{ adresse d'un point d'arret pose sur une ligne : par le listing }
Procedure BrkResolve;
Var K, L : LongInt;
Begin
  For K := 1 To NBrk Do
  Begin
    L := BrkLn[K];
    If (L >= 0) And (L < MapN) And (BrkFile = MapSrc) Then BrkAdr[K] := MapAdr[L];
  End;
End;

Function BrkAtLine(N : String; L : LongInt) : LongInt;
Var K : LongInt;
Begin
  BrkAtLine := 0;
  If N <> BrkFile Then Exit;
  For K := 1 To NBrk Do
    If BrkLn[K] = L Then
    Begin
      BrkAtLine := K;
      Exit;
    End;
End;

Procedure BrkDel(K : LongInt);
Var J : LongInt;
Begin
  For J := K To NBrk - 1 Do
  Begin
    BrkAdr[J] := BrkAdr[J + 1];
    BrkLn[J] := BrkLn[J + 1];
  End;
  Dec(NBrk);
End;

Function BrkAdd(A, L : LongInt) : Boolean;
Begin
  BrkAdd := False;
  If NBrk >= MAXBRK Then
  Begin
    StatusMsg := 'Trop de points d''arr' + #136 + 't (' + IStr(MAXBRK) + ' au plus)';
    RedrawStatus;
    Exit;
  End;
  Inc(NBrk);
  BrkAdr[NBrk] := A;
  BrkLn[NBrk] := L;
  BrkAdd := True;
End;

{ F5 : point d'arret sur la ligne du curseur de la fenetre W }
Procedure ToggleBreakLine(W : LongInt);
Var K, L, A : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].FileName = '') Then
  Begin
    StatusMsg := Acc('Point d''arr^xt : enregistrez d''abord le source');
    RedrawStatus;
    Exit;
  End;
  If BrkFile <> Wins[W].FileName Then
  Begin
    NBrk := 0;
    BrkFile := Wins[W].FileName;
  End;
  L := Wins[W].CY;
  K := BrkAtLine(BrkFile, L);
  If K > 0 Then
  Begin
    BrkDel(K);
    StatusMsg := Acc('Point d''arr^xt retir^e (ligne ') + IStr(L + 1) + ')';
  End
  Else
  Begin
    A := -1;
    If (MapSrc = BrkFile) And (L < MapN) Then A := MapAdr[L];
    If BrkAdd(A, L) Then
    Begin
      If A >= 0 Then StatusMsg := Acc('Point d''arr^xt ligne ') + IStr(L + 1) + ' (adresse ' + HA(A) + ')'
      Else StatusMsg := Acc('Point d''arr^xt ligne ') + IStr(L + 1) +
                        Acc(' (adresse lue dans le listing ^a l''assemblage)');
    End;
  End;
  Redraw;
End;

{ point d'arret par adresse (menu Executer) }
Procedure ToggleBreakAdr(A : LongInt);
Var K : LongInt;
Begin
  For K := 1 To NBrk Do
    If (BrkAdr[K] = A) And (BrkLn[K] < 0) Then
    Begin
      BrkDel(K);
      StatusMsg := Acc('Point d''arr^xt retir^e : ') + HA(A);
      Redraw;
      Exit;
    End;
  If BrkAdd(A, -1) Then StatusMsg := Acc('Point d''arr^xt ^a l''adresse ') + HA(A);
  Redraw;
End;

{ marques de la gouttiere : 1 point d'arret, 2 ligne du PC, 3 les deux }
Function GutMark(W, I : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If (Wins[W].FileName <> '') And (BrkFile = Wins[W].FileName) And (BrkAtLine(BrkFile, I) > 0) Then R := 1;
  If (SimLoaded) And (SimState <> SS_NONE) And (SimState <> SS_RUN) And (SimState <> SS_HALT) And (MapSrc = Wins[W].FileName) And
     (I = SimLastLine) And (Wins[W].FileName <> '') Then R := R Or 2;
  GutMark := R;
End;

{ ---- fenetre Execution ---- }

Function StateName : String;
Begin
  Case SimState Of
    SS_PAUSE : StateName := 'En pause';
    SS_RUN : StateName := Acc('En ex^ecution');
    SS_INPUT : StateName := 'Attend le clavier';
    SS_HALT : StateName := Acc('Termin^e');
    SS_ERROR : StateName := 'Erreur';
  Else
    StateName := Acc('Non charg^e');
  End;
End;

Function RunTitle : String;
Begin
  If SimLoaded Then RunTitle := Acc('Ex^ecution - ') + CpuIds[SimCpu] + ' - ' + NameOf(SimFile) + ' - ' + StateName
  Else RunTitle := Acc('Ex^ecution');
End;

{ ouvrir (ou montrer) la fenetre Execution }
Procedure ShowRunWin;
Var W : LongInt;
Begin
  If (RunWin >= 0) And Wins[RunWin].Used Then
  Begin
    Activate(RunWin);
    Exit;
  End;
  W := NewWin(WK_RUN);
  If W < 0 Then Exit;
  RunWin := W;
  Wins[W].NLines := 0;
  { a droite et en bas de la zone de travail }
  Wins[W].X := MaxI(0, CW - 470);
  Wins[W].Y := MaxI(0, AreaH - 330);
  Wins[W].W := MinI(CW, 470);
  Wins[W].H := MinI(AreaH, 330);
  Activate(W);
  UpdateWinMenu;
End;

{ une ligne de la fenetre Execution en (X1, Y), Y avance d'une ligne }
Procedure PLn(Hps, X1, X2, Y2 : LongInt; Var Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  If Y + CHH > Y2 Then Exit;
  FillR(Hps, X1, Y, X2, Y + CHH, Bg);
  TextAt(Hps, X1 + 4, Y, X2, S, Fg, Bg);
  Y := Y + CHH;
End;

{ dessin de la fenetre Execution : etat, registres, indicateurs, memoire, console }
Procedure PaintRun(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, Y, K, N, A, R, Fg, NL, First, B : LongInt; S, T : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Y := Y1;
  If Not SimLoaded Then
  Begin
    PLn(Hps, X1, X2, Y2, Y, Acc('Aucun programme charg^e.'), CLR_BLACK, CLR_WHITE);
    PLn(Hps, X1, X2, Y2, Y, Acc('Ctrl+F9 : assembler puis ex^ecuter ; F7 : pas ^a pas.'), CLR_DARKGRAY, CLR_WHITE);
    If SimMsg <> '' Then PLn(Hps, X1, X2, Y2, Y, SimMsg, CLR_RED, CLR_WHITE);
    FillR(Hps, X1, Y, X2, Y2, CLR_WHITE);
    Exit;
  End;
  { etat }
  Case SimState Of
    SS_RUN : Fg := CLR_DARKGREEN;
    SS_ERROR : Fg := CLR_RED;
    SS_HALT : Fg := CLR_DARKBLUE;
  Else
    Fg := CLR_BLACK;
  End;
  S := StateName + ' - ' + NStr(SimIns) + ' instruction(s)';
  If OptMaxIns > 0 Then S := S + ' / ' + NStr(OptMaxIns);
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Or (SimState = SS_PAUSE) Or (SimState = SS_INPUT) Then
    If SimMsg <> '' Then S := S + ' : ' + SimMsg;
  PLn(Hps, X1, X2, Y2, Y, S, Fg, CLR_PALEGRAY);
  { registres }
  For K := 0 To 3 Do
  Begin
    T := SimRegs(K);
    If T = '' Then Break;
    PLn(Hps, X1, X2, Y2, Y, T, CLR_DARKBLUE, CLR_WHITE);
  End;
  T := SimFlags;
  If T <> '' Then PLn(Hps, X1, X2, Y2, Y, Acc('Indicateurs : ') + T, CLR_DARKCYAN, CLR_WHITE);
  { instruction suivante et ligne du source }
  A := SimPC;
  S := 'PC=' + HA(A) + ' :';
  For K := 0 To 5 Do S := S + ' ' + H2(MB(A + K));
  If SimLastLine >= 0 Then S := S + '   ligne ' + IStr(SimLastLine + 1);
  If NBrk > 0 Then S := S + Acc('   arr^xts : ') + IStr(NBrk);
  PLn(Hps, X1, X2, Y2, Y, S, CLR_BLACK, CLR_WHITE);
  { memoire : 2 lignes de 16 octets }
  For R := 0 To 1 Do
  Begin
    A := MemView + R * 16;
    S := HA(A) + ':';
    T := '';
    For K := 0 To 15 Do
    Begin
      B := MB(A + K);
      S := S + ' ' + H2(B);
      If (B >= 32) And (B < 127) Then T := T + Chr(B) Else T := T + '.';
    End;
    PLn(Hps, X1, X2, Y2, Y, S + '  ' + T, CLR_BROWN, CLR_WHITE);
  End;
  { console : le reste de la fenetre, fond noir }
  If Y < Y2 Then
  Begin
    FillR(Hps, X1, Y, X2, Y + 2, CLR_DARKGRAY);
    Y := Y + 2;
  End;
  NL := (Y2 - Y) Div CHH;
  If NL <= 0 Then
  Begin
    FillR(Hps, X1, Y, X2, Y2, CLR_BLACK);
    Exit;
  End;
  N := ConCount;                       { lignes completes + ligne en cours }
  First := MaxI(0, N - NL - ConTop);
  For K := 0 To NL - 1 Do
  Begin
    FillR(Hps, X1, Y, X2, Y + CHH, CLR_BLACK);
    If First + K < N Then
    Begin
      If First + K = N - 1 Then S := ConCur Else S := ConLine(First + K);
      TextAt(Hps, X1 + 4, Y, X2, S, CLR_PALEGRAY, CLR_BLACK);
      { curseur de saisie }
      If (First + K = N - 1) And (SimState = SS_INPUT) And Active Then
        FillR(Hps, X1 + 4 + Length(S) * CHW, Y + CHH - 3, X1 + 4 + Length(S) * CHW + CHW, Y + CHH - 1, CLR_WHITE);
    End;
    Y := Y + CHH;
  End;
  FillR(Hps, X1, Y, X2, Y2, CLR_BLACK);
End;

Procedure RunRedraw;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If TestMode Then Exit;
  If (RunWin >= 0) And Wins[RunWin].Used Then
  Begin
    If TopWin = RunWin Then
    Begin
      TextArea(RunWin, X1, Y1, X2, Y2);
      InvRect(X1, Y1 - TTLH, X2, Y2);
    End
    Else Redraw;
  End;
End;

{ ---- execution ---- }

{ la fenetre de source du programme : montrer la ligne du PC }
Procedure SimShowLine;
Var W, L, K : LongInt;
Begin
  SimLastLine := -1;
  If Not SimLoaded Then Exit;
  L := LineOfAdr(SimPC);
  SimLastLine := L;
  If L < 0 Then Exit;
  W := -1;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = MapSrc) Then W := K;
  If W < 0 Then Exit;
  If (L < Wins[W].TopL) Or (L >= Wins[W].TopL + Rows(W)) Then
    Wins[W].TopL := MaxI(0, L - Rows(W) Div 3);
End;

Procedure SimTimerOff;
Begin
  If SimBusy Then
  Begin
    SimBusy := False;
    If Not TestMode Then Dummy := WinStopTimer(Hab, Client, 9);
  End;
End;

Procedure SimTimerOn;
Begin
  If Not SimBusy Then
  Begin
    SimBusy := True;
    If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 9, 30);
  End;
End;

{ fin d'une tranche ou d'un arret : etat, fenetres }
Procedure SimAfter;
Begin
  If SimState <> SS_RUN Then SimTimerOff;
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Then
  Begin
    ConNewLine;
    If SimState = SS_HALT Then
      StatusMsg := Acc('Programme termin^e : ') + SimMsg + ' - ' + NStr(SimIns) + ' instruction(s)'
    Else StatusMsg := Acc('Simulateur arr^xt^e : ') + SimMsg;
  End
  Else If SimState = SS_PAUSE Then StatusMsg := 'En pause : ' + SimMsg + ' (PC=' + HA(SimPC) + ')'
  Else If SimState = SS_INPUT Then StatusMsg := Acc('Le programme attend une entr^ee : tapez dans la fen^xtre Ex^ecution');
  If SimState <> SS_RUN Then
  Begin
    SimShowLine;
    Redraw;
  End
  Else RunRedraw;
  RedrawStatus;
End;

{ une tranche d'execution ; Lim : instructions au plus (0 : jusqu'a 30 ms) }
Procedure SimSliceRun(Lim : LongInt);
Var T0, N, Pc : LongInt;
Begin
  T0 := KTicks;
  N := 0;
  While SimState = SS_RUN Do
  Begin
    SimStep1;
    Inc(N);
    If SimState <> SS_RUN Then
    Begin
      If SimState = SS_INPUT Then SimWasRun := True;
      Break;
    End;
    Pc := SimPC;
    If (SimStopAt >= 0) And (Pc = SimStopAt) And ((SimStopSP < 0) Or (SimSP >= SimStopSP) Or (SimCpu = CPU_ARM)) Then
    Begin
      SimState := SS_PAUSE;
      SimMsg := Acc('arriv^e en ') + HA(Pc);
      SimStopAt := -1;
      Break;
    End;
    If (NBrk > 0) And IsBreak(Pc) Then
    Begin
      SimState := SS_PAUSE;
      SimMsg := Acc('point d''arr^xt en ') + HA(Pc);
      SimStopAt := -1;
      Break;
    End;
    If (OptMaxIns > 0) And (SimIns >= OptMaxIns) Then
    Begin
      SimState := SS_PAUSE;
      SimMsg := Acc('limite de ') + NStr(OptMaxIns) + Acc(' instructions atteinte (Options)');
      Break;
    End;
    If (Lim > 0) And (N >= Lim) Then Break;
    If (Lim = 0) And ((N And 255) = 0) And (KTicks - T0 >= 30) Then Break;
  End;
  SimSlice := N;
End;

{ minuterie 9 }
Procedure SimTick;
Begin
  If SimState <> SS_RUN Then
  Begin
    SimTimerOff;
    Exit;
  End;
  SimSliceRun(0);
  SimAfter;
End;

{ continuer (ou commencer) l'execution }
Procedure SimReset; Forward;

{ programme termine : le recharger (F7, F8, F4 ou Ctrl+F9 le recommencent) }
Function SimRestart : Boolean;
Begin
  SimRestart := False;
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Then
  Begin
    SimReset;
    SimRestart := True;
  End;
End;

Procedure SimGo;
Var A : LongInt;
Begin
  If Not SimLoaded Then Exit;
  A := SimStopAt;
  If SimRestart Then SimStopAt := A;
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Then Exit;
  If SimState = SS_INPUT Then
  Begin
    SimWasRun := True;
    Exit;
  End;
  { un point d'arret sur l'instruction courante : la franchir d'abord }
  SimState := SS_RUN;
  If IsBreak(SimPC) Then SimSliceRun(1);
  If SimState = SS_RUN Then SimTimerOn;
  StatusMsg := Acc('Ex^ecution (^Echap : arr^xter)...');
  ShowRunWin;
  SimAfter;
End;

{ F7 : une instruction }
Procedure SimStepInto;
Begin
  If Not SimLoaded Then Exit;
  If SimRestart Then
  Begin
    ShowRunWin;
    StatusMsg := Acc('Programme recommenc^e : premi^gre instruction');
    RedrawStatus;
    Exit;
  End;
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Or (SimState = SS_RUN) Then Exit;
  If SimState = SS_INPUT Then
  Begin
    StatusMsg := Acc('Le programme attend une entr^ee : tapez dans la fen^xtre Ex^ecution');
    RedrawStatus;
    Exit;
  End;
  SimWasRun := False;
  SimState := SS_RUN;
  SimStep1;
  If SimState = SS_RUN Then
  Begin
    SimState := SS_PAUSE;
    SimMsg := 'pas ' + Acc('^a pas');
  End;
  SimAfter;
End;

{ F8 : une instruction, un appel execute d'un coup }
Procedure SimStepOver;
Var Pc0, Sp0, Lr0, R : LongInt;
Begin
  If Not SimLoaded Then Exit;
  If (SimState = SS_HALT) Or (SimState = SS_ERROR) Or (SimState = SS_RUN) Or (SimState = SS_INPUT) Then
  Begin
    SimStepInto;
    Exit;
  End;
  Pc0 := SimPC;
  Sp0 := SimSP;
  If SimCpu = CPU_ARM Then Lr0 := AR[14] Else Lr0 := 0;
  SimWasRun := False;
  SimState := SS_RUN;
  SimStep1;
  If SimState <> SS_RUN Then
  Begin
    SimAfter;
    Exit;
  End;
  R := -1;
  If Sp0 >= 0 Then R := SimRetAddr(Pc0, Sp0, Lr0);
  If R < 0 Then
  Begin
    SimState := SS_PAUSE;
    SimMsg := Acc('pas ^a pas principal');
    SimAfter;
    Exit;
  End;
  SimStopAt := R;
  SimStopSP := Sp0;
  SimTimerOn;
  SimAfter;
End;

{ F4 : jusqu'a la ligne du curseur de W }
Procedure SimToCursor(W : LongInt);
Var L, A : LongInt;
Begin
  If Not SimLoaded Or (W < 0) Then Exit;
  L := Wins[W].CY;
  A := -1;
  If (MapSrc = Wins[W].FileName) And (L < MapN) Then A := MapAdr[L];
  If A < 0 Then
  Begin
    StatusMsg := Acc('Aucune adresse pour cette ligne (instruction ? listing ?)');
    RedrawStatus;
    Exit;
  End;
  SimStopAt := A;
  SimStopSP := -1;
  SimGo;
End;

Procedure SimPause;
Begin
  If SimState = SS_RUN Then
  Begin
    SimState := SS_PAUSE;
    SimMsg := Acc('arr^xt^e par l''utilisateur');
    SimStopAt := -1;
  End;
  SimTimerOff;
  SimAfter;
End;

{ arreter : le simulateur garde son etat (Ctrl+F2 recommence) }
Procedure SimStop;
Begin
  SimPause;
End;

{ Ctrl+F2 : recharger et recommencer }
Procedure SimReset;
Begin
  SimTimerOff;
  If SimFile = '' Then Exit;
  If SimLoad(SimFile, SimCpu, LastLst) Then
  Begin
    BrkResolve;
    StatusMsg := Acc('Programme recharg^e : ') + NameOf(SimFile) + ' (' + SimFmt + ', ' + NStr(SimSize) + ' octets)';
  End
  Else StatusMsg := Acc('Rechargement impossible : ') + SimMsg;
  SimShowLine;
  Redraw;
  RedrawStatus;
End;

{ apres un assemblage reussi demande par Ctrl+F9 ou F7 : charger le
  fichier produit et lancer ou s'arreter sur la premiere instruction }
Procedure SimFromBuild;
Var Run : Boolean;
Begin
  Run := PendRun And Not PendStep;
  SimTimerOff;
  If Not SimLoad(LastOut, LastCpu, LastLst) Then
  Begin
    ShowRunWin;
    StatusMsg := Acc('Chargement impossible : ') + SimMsg;
    MsgAdd(Acc('Simulateur : chargement impossible : ') + SimMsg, MK_FAIL, -1, -1, 0);
    Redraw;
    Exit;
  End;
  BrkResolve;
  MsgAdd(Acc('Simulateur ') + CpuName(SimCpu) + ' : ' + NameOf(SimFile) + ' (' + SimFmt + ', ' + NStr(SimSize) +
         ' octets, ' + HA(MaxI(0, MinI(SimLo, SIMMEM - 1))) + '-' + HA(MaxI(0, SimHi)) + ', ' + Acc('entr^ee ') +
         HA(SimPC) + ')', MK_INFO, -1, -1, 0);
  ShowRunWin;
  SimShowLine;
  If Run Then SimGo
  Else
  Begin
    StatusMsg := Acc('Pr^xt : F7 pas ^a pas, F8 pas principal, Ctrl+F9 ex^ecuter (PC=') + HA(SimPC) + ')';
    Redraw;
  End;
End;

{ touche tapee dans la fenetre Execution }
Procedure SimKey(C : LongInt);
Begin
  If Not SimLoaded Then Exit;
  If C = 10 Then C := 13;
  InPut(C);
  If SimState = SS_INPUT Then
  Begin
    If SimWasRun Then
    Begin
      SimState := SS_RUN;
      SimTimerOn;
    End
    Else
    Begin
      SimState := SS_PAUSE;
      SimMsg := Acc('entr^ee re^cue');
    End;
  End;
  RunRedraw;
End;

{ ATARIST : un programme GEMDOS (.PRG) fait du S-record de ASM68 (sans
  relocation : le code doit etre relogeable, adresses relatives au PC) }
Function MakePrg(N : String; Var P : String) : Boolean;
Var F : File; Hd : Array[0..31] Of Byte; Lo, Hi, Sz, Pre, K, Put, D : LongInt;
Begin
  MakePrg := False;
  P := ChangeExt(N, '.PRG');
  If Not LoadImage(N, CPU_68K, LastLst) Then Exit;
  SimLoaded := False;
  SimState := SS_NONE;
  Lo := SimLo; Hi := SimHi;
  If (Hi < Lo) Or (Lo >= SIMMEM) Then Exit;
  Pre := 0;
  If (SimEntry > Lo) And (SimEntry <= Hi) Then Pre := 4;
  Sz := Hi - Lo + 1 + Pre;
  If Odd(Sz) Then Inc(Sz);
  FillChar(Hd, SizeOf(Hd), 0);
  Hd[0] := $60; Hd[1] := $1A;
  Hd[2] := (Sz Shr 24) And $FF; Hd[3] := (Sz Shr 16) And $FF; Hd[4] := (Sz Shr 8) And $FF; Hd[5] := Sz And $FF;
  Hd[26] := 0; Hd[27] := 0;            { relocation : un mot long nul suit }
  If Not DirWritable(DirOf(P)) Then P := WorkDir + NameOf(P);
  Assign(F, P);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  BlockWrite(F, Hd, 28, Put);
  If Pre > 0 Then
  Begin
    D := SimEntry - Lo + 2;            { BRA.W vers l'entree }
    Hd[0] := $60; Hd[1] := 0; Hd[2] := (D Shr 8) And $FF; Hd[3] := D And $FF;
    BlockWrite(F, Hd, 4, Put);
  End;
  BlockWrite(F, SMem^[Lo], Hi - Lo + 1, Put);
  If Odd(Hi - Lo + 1 + Pre) Then
  Begin
    Hd[0] := 0;
    BlockWrite(F, Hd, 1, Put);
  End;
  For K := 0 To 3 Do Hd[K] := 0;
  BlockWrite(F, Hd, 4, Put);
  Close(F);
  MakePrg := IOResult = 0;
End;


{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  PIC_W = 144; PIC_H = 176;
  LogoA : Array[0..6] Of String[5] = (' ### ', '#   #', '#   #', '#####', '#   #', '#   #', '#   #');
  LogoS : Array[0..6] Of String[5] = (' ####', '#    ', '#    ', ' ### ', '    #', '    #', '#### ');
  LogoM : Array[0..6] Of String[5] = ('#   #', '## ##', '# # #', '# # #', '#   #', '#   #', '#   #');
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OLIM = 32; ID_OCMD = 60; ID_OPAUSE = 40; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  CM_CPUMENU = 430;
  CM_MSGGO = 801; CM_MSGCLR = 802; CM_MSGCOPY = 803;

Procedure ABox(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Hh - Y2; Rc[2] := X2; Rc[3] := Hh - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DlgText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure InfoLine(Hps, Hh, Y : LongInt; L, V : String);
Begin
  DlgText(Hps, Hh, 16, Y, L, CLR_BLACK);
  DlgText(Hps, Hh, 176, Y, V, CLR_DARKBLUE);
End;

{ logo "M-2" (lettres de 5 x 7 carres) }
Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'A' Then S := LogoA[R] Else If Ch = 'S' Then S := LogoS[R] Else S := LogoM[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ image de la boite A propos : "ASM" sur un panneau bleu et une feuille de
  source coloree (etiquette, mnemonique, operandes, commentaire) }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy, C : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  LogoChar(Hps, Hh, X + 15, Y + 10, 7, CLR_BLACK, 'A');
  LogoChar(Hps, Hh, X + 57, Y + 10, 7, CLR_BLACK, 'S');
  LogoChar(Hps, Hh, X + 99, Y + 10, 7, CLR_BLACK, 'M');
  LogoChar(Hps, Hh, X + 12, Y + 7, 7, CLR_YELLOW, 'A');
  LogoChar(Hps, Hh, X + 54, Y + 7, 7, CLR_YELLOW, 'S');
  LogoChar(Hps, Hh, X + 96, Y + 7, 7, CLR_YELLOW, 'M');
  { feuille de source : lignes colorees comme dans l'editeur }
  ABox(Hps, Hh, X + 20, Y + 70, X + 132, Y + 170, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 16, Y + 66, X + 128, Y + 166, CLR_WHITE);
  For K := 0 To 8 Do
  Begin
    Yy := Y + 72 + K * 10;
    If K Mod 4 = 0 Then ABox(Hps, Hh, X + 20, Yy, X + 40, Yy + 4, CLR_BLUE);
    ABox(Hps, Hh, X + 46, Yy, X + 62, Yy + 4, CLR_DARKBLUE);
    If K Mod 3 = 1 Then C := CLR_DARKPINK Else C := CLR_BLACK;
    ABox(Hps, Hh, X + 68, Yy, X + 80 + (K * 5) Mod 14, Yy + 4, C);
    If K Mod 2 = 0 Then ABox(Hps, Hh, X + 98, Yy, X + 124, Yy + 4, CLR_DARKGREEN);
  End;
End;

{ fermer une boite : la fenetre principale est activee AVANT la destruction ;
  si l'activation lui revenait par la destruction seule, PMWIN la donnerait
  sans WM_ACTIVATE et son titre resterait gris }
Const WM_REACTIVATE = $1015;            { message propre : cadre actif et repeint }

Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  If Not TestMode Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  { la boite peut etre fermee depuis sa propre procedure (double-clic dans
    une liste) : PMWIN finit alors de traiter la souris apres nous ;
    l'activation est verifiee une fois ce traitement fini }
  If Not TestMode Then Dummy := WinPostMsg(Client, WM_REACTIVATE, 0, 0);
End;

{ boite centree (cadre a bordure de dialogue) ; Cl : zone client }
Function OpenBox(Cls, Title : String; Wd, Ht : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  OpenBox := Fr;
End;

Function MkButton(H, Id, X, Y, Wd : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
  KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ ==================================================================== }
{ Information et A propos                                               }
{ ==================================================================== }

Function InfoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, W, K, N : LongInt; Rc : Array[0..3] Of LongInt; S, T : String;
Begin
  InfoProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 205, 8, 84, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        Y := 12;
        W := SrcWin;
        If Not LastDone Then
        Begin
          DlgText(Hps, Hh, 16, Y, Acc('Aucun assemblage depuis le d^emarrage.'), CLR_BLACK);
          Y := Y + 26;
          If W >= 0 Then
          Begin
            InfoLine(Hps, Hh, Y, 'Source :', NameOf(DocTitle(W))); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Lignes :', NStr(Wins[W].NLines)); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Processeur :', CpuName(Wins[W].Cpu)); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Choix :', HowName(Wins[W].CpuHow)); Y := Y + 20;
            SplitCmd(CpuCmd[Wins[W].Cpu], S, T);
            T := FindTool(S);
            If T = '' Then T := UpStr(S) + '.EXE introuvable';
            InfoLine(Hps, Hh, Y, 'Assembleur :', T); Y := Y + 28;
          End;
          DlgText(Hps, Hh, 16, Y, Acc('F9 assemble, Ctrl+F9 ex^ecute, F7 pas ^a pas.'), CLR_DARKGRAY);
        End
        Else
        Begin
          If LastOk Then S := Acc('r^eussi') Else S := Acc('^echou^e');
          InfoLine(Hps, Hh, Y, 'Assemblage :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Source :', NameOf(LastSrc)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Lignes :', NStr(LastLines)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Processeur :', CpuName(LastCpu)); Y := Y + 20;
          If LastOk Then S := NameOf(LastOut) + ' (' + NStr(LastSize) + ' octets)' Else S := '-';
          InfoLine(Hps, Hh, Y, 'Produit :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(LastErrs) + '    Avertissements : ' + IStr(LastWarns)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(LastTime)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Code de retour :', IStr(LastCode)); Y := Y + 20;
          If SimLoaded Then S := NStr(SimIns) + ' instruction(s), ' + StateName Else S := '-';
          InfoLine(Hps, Hh, Y, 'Simulateur :', S); Y := Y + 26;
          DlgText(Hps, Hh, 16, Y, Acc('Ligne de commande :'), CLR_BLACK); Y := Y + 18;
          { coupee aux espaces, 58 caracteres par ligne, 3 lignes au plus }
          T := LastCmd;
          For K := 1 To 3 Do
            If T <> '' Then
            Begin
              N := Length(T);
              If N > 58 Then
              Begin
                N := 58;
                While (N > 20) And (T[N + 1] <> ' ') Do Dec(N);
                If N = 20 Then N := 58;
              End;
              DlgText(Hps, Hh, 16, Y, Copy(T, 1, N), CLR_DARKBLUE); Y := Y + 16;
              Delete(T, 1, N);
              While (T <> '') And (T[1] = ' ') Do Delete(T, 1, 1);
            End;
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If InfoFr <> 0 Then
      Begin
        KillBox(InfoFr);
        InfoFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        InfoProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 370, 10, 90, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        ABox(Hps, Hh, 10, 10, 14 + PIC_W + 2, 14 + PIC_H + 2, CLR_DARKGRAY);
        DrawPic(Hps, 12, 12, Hh);
        X := 176;
        DlgText(Hps, Hh, X, 14, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 32, 'Version ' + VERSION, CLR_BLACK);
        DlgText(Hps, Hh, X, 54, Acc('Environnement de d^eveloppement'), CLR_BLACK);
        DlgText(Hps, Hh, X, 72, 'des assembleurs de DEV-COOLS.', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, 'Z80, 8080, 6502, 68000, ARM,', CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'MSP430, 6809, Z8000, p-code,', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('8089, 80386 : simulateurs int^egr^es.'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 156, 'Auteur : Sylvain Maltais', CLR_BLACK);
        DlgText(Hps, Hh, X, 174, 'Date : 2026        Licence : MIT', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If AboutFr <> 0 Then
      Begin
        KillBox(AboutFr);
        AboutFr := 0;
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        AboutProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowInfo;
Var Cl : LongInt;
Begin
  If InfoFr <> 0 Then Dummy := WinDestroyWindow(InfoFr);
  InfoFr := OpenBox('ASMINFO', 'Information', 500, 380, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('ASMABOUT', Acc('A propos de ') + PRODUCT, 490, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;


{ ==================================================================== }
{ Modeles (un par processeur) et aide                                   }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele (le modele I est pour
  le processeur I - 1) ; HlpText : une ligne '@' + nom commence une
  section de l'aide (accents : notation de Acc) }

Const
  TPL_LINES = 380;
  TplText : Array[1..TPL_LINES] Of String[100] = (
    '@~Z80 : programme CP/M (BDOS)',
    '; Z80HELLO.Z80 - Bonjour en assembleur Zilog Z80 (programme CP/M .COM)',
    ';',
    '; Assemblage : ASMZ80 -L Z80HELLO.Z80   (produit Z80HELLO.BIN et .LIS)',
    '; Execution  : Assembler Developer, menu Executer (simulateur CP/M) :',
    ';              charge en 0100H ; BDOS par CALL 0005H (C=9 : chaine DE',
    ';              terminee par ''$'', C=2 : caractere dans E) ; JP 0 pour finir.',
    '',
    'BDOS    EQU     0005H',
    'CONOUT  EQU     2',
    'PRTSTR  EQU     9',
    '',
    '        ORG     0100H',
    '',
    'START:  LD      DE,MSG          ; message complet par la fonction 9',
    '        LD      C,PRTSTR',
    '        CALL    BDOS',
    '        LD      HL,TEXTE        ; puis une chaine terminee par 0,',
    'BOUCLE: LD      A,(HL)          ; caractere par caractere (fonction 2)',
    '        OR      A',
    '        JR      Z,FINI',
    '        PUSH    HL',
    '        LD      E,A',
    '        LD      C,CONOUT',
    '        CALL    BDOS',
    '        POP     HL',
    '        INC     HL',
    '        JR      BOUCLE',
    'FINI:   LD      B,5             ; et cinq etoiles avec DJNZ',
    'ETOILE: PUSH    BC',
    '        LD      E,''*''',
    '        LD      C,CONOUT',
    '        CALL    BDOS',
    '        POP     BC',
    '        DJNZ    ETOILE',
    '        LD      DE,CRLF',
    '        LD      C,PRTSTR',
    '        CALL    BDOS',
    '        JP      0               ; retour a CP/M',
    '',
    'MSG:    DB      ''Bonjour depuis le Z80 !'',13,10,''$''',
    'TEXTE:  DB      ''Caractere par caractere : '',0',
    'CRLF:   DB      13,10,''$''',
    '',
    '        END     START',
    '@~8080 : programme CP/M (BDOS)',
    '; 85HELLO.A80 - Bonjour en assembleur Intel 8080 (programme CP/M .COM)',
    ';',
    '; Assemblage : ASM8080 -L 85HELLO.A80   (produit 85HELLO.BIN et 85HELLO.LIS)',
    '; Execution  : Assembler Developer, menu Executer (simulateur CP/M) :',
    ';              le programme est charge en 0100H, le BDOS est appele par',
    ';              CALL 0005H avec la fonction dans C (9 = chaine DE terminee',
    ';              par ''$'', 2 = caractere dans E) ; JMP 0 rend la main.',
    '',
    'BDOS    EQU     0005H           ; point d''entree du BDOS de CP/M',
    'PRTSTR  EQU     9               ; fonction 9 : afficher une chaine',
    'CONOUT  EQU     2               ; fonction 2 : afficher un caractere',
    '',
    '        ORG     0100H           ; un .COM de CP/M commence en 0100H',
    '',
    'START:  MVI     C,PRTSTR        ; C = numero de fonction',
    '        LXI     D,MSG           ; DE = adresse du message',
    '        CALL    BDOS',
    '        MVI     B,3             ; trois etoiles, caractere par caractere',
    'ETOILE: MVI     C,CONOUT',
    '        MVI     E,''*''',
    '        PUSH    B               ; le BDOS peut modifier B',
    '        CALL    BDOS',
    '        POP     B',
    '        DCR     B',
    '        JNZ     ETOILE',
    '        MVI     C,PRTSTR',
    '        LXI     D,FIN',
    '        CALL    BDOS',
    '        JMP     0               ; retour a CP/M',
    '',
    'MSG:    DB      ''Bonjour depuis le 8080 !'',13,10,''$''',
    'FIN:    DB      13,10,''$''',
    '',
    '        END     START',
    '@~6502 : sortie en $F001',
    '; 65HELLO.A65 - Bonjour en assembleur MOS 6502',
    ';',
    '; Assemblage : ASM6502 -L -B 65HELLO.A65   (produit 65HELLO.BIN et .LIS)',
    '; Execution  : Assembler Developer, menu Executer (simulateur 6502) :',
    ';              le binaire est charge a son origine ($0200) ; un octet',
    ';              ecrit en $F001 s''affiche ; BRK termine le programme.',
    '',
    'SORTIE  EQU     $F001           ; port de sortie d''un caractere',
    '',
    '        ORG     $0200',
    '',
    'DEBUT   LDX     #0',
    'BOUCLE  LDA     MESSAGE,X       ; caractere suivant (la chaine finit par 0)',
    '        BEQ     FINI',
    '        STA     SORTIE',
    '        INX',
    '        BNE     BOUCLE',
    'FINI    LDY     #5              ; cinq etoiles',
    '        LDA     #''*''',
    'ETOILE  STA     SORTIE',
    '        DEY',
    '        BNE     ETOILE',
    '        LDA     #13',
    '        STA     SORTIE',
    '        LDA     #10',
    '        STA     SORTIE',
    '        BRK                     ; fin du programme',
    '',
    'MESSAGE DB      ''Bonjour depuis le 6502 !'',13,10,0',
    '',
    '        END     DEBUT',
    '@6~8000 : TRAP #15 (Easy68K)',
    '; 68KHELLO.X68 - Bonjour, monde ! sur Motorola 68000 (assembleur ASM68)',
    ';',
    '; Assembler : ASM68 68KHELLO.X68  -> 68KHELLO.S68 (S-Record, charge en $1000)',
    ';',
    '; Convention d''E/S du simulateur d''Assembler Developer (TRAP #15, Easy68K) :',
    ';   D0=0 : afficher D1.W caracteres en A1 puis CR LF ; D0=9 : fin.',
    '',
    '        ORG     $1000',
    '',
    'start:  LEA     msg(PC),A1      ; A1 -> message',
    '        MOVE.W  #LONGMSG,D1     ; D1 = longueur',
    '        MOVEQ   #0,D0           ; afficher, avec CR LF',
    '        TRAP    #15',
    '        MOVEQ   #9,D0           ; fin du programme',
    '        TRAP    #15',
    '',
    'msg:    DC.B    ''Bonjour, monde ! (Motorola 68000)''',
    'finmsg:',
    'LONGMSG EQU     finmsg-msg',
    '',
    '        END     start',
    '@~ARM : semihosting Angel',
    '@ ARMHELLO.ARM - Bonjour en assembleur ARM (syntaxe GNU as)',
    '@ Assembler : ASMARM ARMHELLO.ARM          (produit ARMHELLO.BIN)',
    '@             ASMARM ARMHELLO.ARM -ELF -L  (et ARMHELLO.ELF, ARMHELLO.LST)',
    '@ Execution : binaire charge en 0x8000, mode ARM. La console passe par',
    '@ les appels "Angel semihosting" : SVC 0x123456 avec R0=3 (SYS_WRITEC,',
    '@ R1 pointe sur le caractere), R0=4 (SYS_WRITE0, R1 pointe sur une',
    '@ chaine finie par 0) et R0=0x18 (SYS_EXIT).',
    '',
    '        .equ    SYS_WRITEC, 3',
    '        .equ    SYS_WRITE0, 4',
    '        .equ    SYS_EXIT,   0x18',
    '        .equ    SEMI,       0x123456',
    '',
    '        .text',
    '        .arm',
    '        .global _start',
    '_start:',
    '        ldr     sp, =0x10000            @ pile au-dessus du programme',
    '        mov     r0, #SYS_WRITE0',
    '        adr     r1, bonjour',
    '        svc     #SEMI                   @ affiche le message',
    '',
    '        adr     r1, etoile              @ cinq etoiles, une a la fois',
    '        mov     r4, #5',
    '1:      mov     r0, #SYS_WRITEC',
    '        svc     #SEMI',
    '        subs    r4, r4, #1',
    '        bne     1b',
    '',
    '        mov     r0, #SYS_WRITE0',
    '        adr     r1, finligne',
    '        svc     #SEMI',
    '',
    '        mov     r0, #SYS_EXIT           @ fin du programme',
    '        ldr     r1, =0x20026            @ ADP_Stopped_ApplicationExit',
    '        svc     #SEMI',
    '        b       .                       @ au cas ou',
    '',
    'bonjour:  .asciz "Bonjour depuis l''ARM !\nCaractere par caractere : "',
    'etoile:   .byte  ''*''',
    'finligne: .asciz "\n"',
    '        .align  2',
    '        .ltorg',
    '@~MSP430 : sortie en $00FF',
    '; 430HELLO.S43 - Bonjour, monde ! sur MSP430 (assembleur ASM430)',
    ';',
    '; Assembler : ASM430 430HELLO.S43  -> 430HELLO.BIN (image $F800-$FFFF)',
    ';',
    '; Convention d''E/S du simulateur d''Assembler Developer :',
    ';   - un octet ecrit a l''adresse $00FF est affiche (port de sortie) ;',
    ';   - le programme demarre au vecteur de reset ($FFFE) ;',
    ';   - fin : BIS #$0010,SR (CPUOFF) puis JMP $.',
    '',
    'SORTIE  EQU     $00FF           ; port de sortie simule',
    '',
    '        ORG     $F800',
    'start:  MOV     #$0400,SP       ; pile en haut de la RAM',
    '        MOV     #msg,R15        ; R15 -> chaine',
    'boucle: MOV.B   @R15+,R12       ; caractere suivant',
    '        TST.B   R12             ; zero final ?',
    '        JZ      fin',
    '        MOV.B   R12,&SORTIE     ; l''afficher',
    '        JMP     boucle',
    'fin:    BIS     #$0010,SR       ; CPUOFF : arret du processeur',
    '        JMP     $',
    '',
    'msg:    DB      ''Bonjour, monde ! (MSP430)'',13,10,0',
    '',
    '        ORG     $FFFE           ; vecteur de reset',
    '        DW      start',
    '        END',
    '@6809 : module ~OS-9',
    '* 69HELLO.A69 - Bonjour : module OS-9 pour Motorola 6809',
    '*',
    '* Assemblage : OS9ASM 69HELLO.A69 O L S   (module 69HELLO.obj, listing',
    '*              avec la table des symboles sur la sortie standard)',
    '* Execution  : Assembler Developer, menu Executer (simulateur OS-9) :',
    '*              I$WritLn (OS9 $8C) ecrit la ligne pointee par X sur le',
    '*              chemin A (1 = sortie standard) ; F$Exit (OS9 $06) rend',
    '*              la main avec le code d''erreur dans B.',
    '',
    '         NAM    Hello',
    '         TTL    Bonjour depuis OS-9',
    '',
    '* Appels systeme et constantes d''OS-9 (normalement dans OS9Defs)',
    'F$Exit   EQU    $06',
    'I$WritLn EQU    $8C',
    'Prgrm    EQU    $10        type : programme',
    'Objct    EQU    $01        langage : code objet 6809',
    'ReEnt    EQU    $80        attribut : reentrant',
    '',
    '         MOD    LONGUEUR,NOM,Prgrm+Objct,ReEnt+1,DEBUT,256',
    '',
    'NOM      FCS    "Hello"     nom du module (dernier octet + $80)',
    '',
    'DEBUT    LEAX   MESSAGE,PCR adresse du message (code relogeable)',
    '         LDY    #MSGLEN     longueur maximale',
    '         LDA    #1          chemin 1 : sortie standard',
    '         OS9    I$WritLn',
    '         BCS    ERREUR',
    '         CLRB               code de retour 0',
    'ERREUR   OS9    F$Exit',
    '',
    'MESSAGE  FCC    "Bonjour depuis OS-9 et le 6809 !"',
    '         FCB    $0D         fin de ligne pour I$WritLn',
    'MSGLEN   EQU    *-MESSAGE',
    '',
    '         EMOD               CRC du module',
    'LONGUEUR EQU    *',
    '         END',
    '@Z8~000 : OUTB vers le port FFh',
    '; Z8KHELLO.Z8K - Bonjour en assembleur Zilog Z8000 (Z8002, non segmente)',
    ';',
    '; Assemblage : ASMZ8000 Z8KHELLO.Z8K   (produit Z8KHELLO.BIN et .LIS)',
    '; Execution  : Assembler Developer, menu Executer (simulateur Z8000) :',
    ';              le binaire est charge en 0000h ; un octet envoye au port',
    ';              d''E/S 00FFh (OUTB) s''affiche ; HALT termine le programme.',
    '',
    'SORTIE  EQU     0FFH            ; port d''E/S de la console',
    '',
    '        ORG     0',
    '',
    'DEBUT:  LD      R1,#MESSAGE     ; R1 pointe sur la chaine (finie par 0)',
    'BOUCLE: LDB     RL0,@R1         ; caractere suivant',
    '        CPB     RL0,#0',
    '        JR      Z,FINI',
    '        OUTB    SORTIE,RL0      ; affichage',
    '        INC     R1',
    '        JR      BOUCLE',
    'FINI:   LD      R2,#5           ; cinq etoiles avec DJNZ',
    '        LDB     RL0,#''*''',
    'ETOILE: OUTB    SORTIE,RL0',
    '        DJNZ    R2,ETOILE',
    '        LDB     RL0,#13',
    '        OUTB    SORTIE,RL0',
    '        LDB     RL0,#10',
    '        OUTB    SORTIE,RL0',
    '        HALT                    ; fin du programme',
    '',
    'MESSAGE: DB     ''Bonjour depuis le Z8000 !'',13,10,0',
    '',
    '        END',
    '@~p-code UCSD',
    '; PCHELLO.PCA - Bonjour, monde ! en p-Code UCSD (assembleur ASMPCODE)',
    ';',
    '; Assembler : ASMPCODE PCHELLO.PCA  -> PCHELLO.COD (p-Code brut)',
    ';',
    '; Convention d''E/S (runtime SYSTEM, segment 0, comme PSYSTEM) :',
    ';   CXP 0,19  ecrire la chaine (adresse poussee par LSA, longueur)',
    ';   CXP 0,22  fin de ligne',
    ';   CSP 4     fin du programme (code de retour depile)',
    '',
    '        LSA     30,"Bonjour, monde ! (p-Code UCSD)"',
    '        SLDC    30              ; longueur',
    '        CXP     0,19            ; WRITE(chaine)',
    '        CXP     0,22            ; WRITELN',
    '        SLDC    0',
    '        CSP     4               ; EXIT(0)',
    '@808~9 : programme de canal',
    '; 89HELLO.A89 - Bonjour, monde ! sur le processeur d''E/S Intel 8089',
    ';',
    '; Assembler : ASM89 89HELLO.A89  -> 89HELLO.BIN (charge en 0000H)',
    ';',
    '; Convention d''E/S du simulateur d''Assembler Developer :',
    ';   - un octet ecrit a l''adresse 0FF00H (port de sortie) est affiche ;',
    ';   - le programme de canal demarre a l''adresse 0 ; fin par HLT.',
    '',
    'SORTIE  EQU     0FF00H          ; port de sortie simule',
    '',
    '        ORG     0',
    'debut:  MOVI    GA,SORTIE       ; GA -> port de sortie',
    '        MOVI    GB,msg          ; GB -> chaine',
    'boucle: MOVB    GC,[GB]         ; GC = caractere',
    '        JZ      GC,fin          ; zero final ?',
    '        MOVB    [GA],GC         ; l''afficher',
    '        INC     GB',
    '        JMP     boucle',
    'fin:    HLT',
    '',
    'msg:    DB      ''Bonjour, monde ! (Intel 8089)'',13,10,0',
    '        END',
    '@80~386 : console Win32 (ML)',
    '; 386HELLO.ASM - Bonjour, monde ! en assembleur 80386 (ML, PE32 Win32)',
    ';',
    '; Assembler et lier : ML 386HELLO.ASM   -> 386HELLO.EXE (PE32 console)',
    '; Executer          : 386HELLO          (directement dans OS2-Zero)',
    ';',
    '; Le chargeur d''OS2-Zero lie les importations de KERNEL32.DLL par nom',
    '; aux fonctions Win32 du noyau (GetStdHandle, WriteFile, ExitProcess).',
    '',
    '.386',
    '.MODEL FLAT',
    '',
    'EXTERN GetStdHandle:PROC',
    'EXTERN WriteFile:PROC',
    'EXTERN ExitProcess:PROC',
    '',
    '.DATA',
    'msg     DB ''Bonjour, monde ! (80386, PE32 Win32)'', 13, 10',
    'LONGMSG EQU $ - msg',
    'ecrit   DD 0',
    '',
    '.CODE',
    'start:',
    '        PUSH -11                ; STD_OUTPUT_HANDLE',
    '        CALL GetStdHandle       ; EAX = sortie standard',
    '',
    '        PUSH 0                  ; lpOverlapped',
    '        PUSH OFFSET ecrit       ; lpNumberOfBytesWritten',
    '        PUSH LONGMSG            ; nNumberOfBytesToWrite',
    '        PUSH OFFSET msg         ; lpBuffer',
    '        PUSH EAX                ; hFile',
    '        CALL WriteFile',
    '',
    '        PUSH 0                  ; code de retour 0',
    '        CALL ExitProcess',
    '',
    'END start',
    '@808~6 : programme MS-DOS (MASM)',
    '; HELLO86.ASM - Bonjour en assembleur 8086 (MASM, programme MS-DOS .EXE)',
    ';',
    '; Assembler : MASM /EXE HELLO86     -> HELLO86.EXE (MZ, un seul module)',
    '; Executer  : HELLO86               (machine virtuelle DOS d''OS2-Zero)',
    '; Un programme .COM s''ecrit au modele TINY avec ORG 100h : Assembler',
    '; Developer le lie alors par LINK /TINY.',
    '',
    '        .MODEL  SMALL',
    '        .STACK  256',
    '',
    '        .DATA',
    'msg     DB      ''Bonjour depuis le 8086 et MS-DOS !'', 0Dh, 0Ah, ''$''',
    '',
    '        .CODE',
    'start:',
    '        MOV     AX, @DATA',
    '        MOV     DS, AX',
    '',
    '        MOV     AH, 09h         ; afficher la chaine DS:DX finie par $',
    '        MOV     DX, OFFSET msg',
    '        INT     21h',
    '',
    '        MOV     AX, 4C00h       ; fin du programme, code de retour 0',
    '        INT     21h',
    '',
    '        END     start');

Const
  HLP_LINES = 161;
  HlpText : Array[1..HLP_LINES] Of String[100] = (
    '@AIDE',
    'Assembler Developer - aide',
    '==========================',
    '',
    'Assembler Developer ^edite, assemble et ex^ecute des programmes en langage',
    'd''assemblage pour onze processeurs. Chaque processeur a son assembleur, une',
    'commande en mode texte port^ee du d^ep^ot DEV-COOLS (ASMZ80, ASM8080, ASM6502,',
    'ASM68, ASMARM, ASM430, OS9ASM, ASMZ8000, ASMPCODE, ASM89, ML), cherch^ee ^a',
    'c^ot^e d''ASMDEV.EXE, dans C:\ puis dans les r^epertoires du PATH.',
    '',
    'Fen^xtres',
    '  - une fen^xtre d''^edition par source, avec la coloration du processeur :',
    '    mn^emoniques (bleu fonc^e), registres (cyan fonc^e), directives (brun),',
    '    nombres (rose fonc^e), cha^ines (rouge fonc^e), commentaires (vert',
    '    fonc^e), ^etiquettes en colonne 1 (bleu) ;',
    '  - Messages : la sortie de l''assembleur, les erreurs (double-clic ou',
    '    Entr^ee : la ligne du source ; Alt+F8 / Alt+F7 : suivante, pr^ec^edente) ;',
    '  - Ex^ecution : le simulateur (console, registres, indicateurs, m^emoire).',
    '  Menu Fen^xtre : Cascade, Mosa^tque, fen^xtre suivante (F6), liste.',
    '',
    'Processeur d''un source',
    '  Le menu Assembleur montre le processeur de la fen^xtre active (coch^e) ;',
    '  le choisir dans ce menu change l''assembleur et la coloration. Quand',
    '  un fichier est ouvert, le processeur vient, dans l''ordre :',
    '  - d''une ligne de commentaire ASMDEV: dans les 20 premi^gres lignes,',
    '    par exemple   ; ASMDEV: Z80   (Assembleur, ^Ecrire la ligne ASMDEV:) ;',
    '  - du choix m^emoris^e pour ce fichier dans ASMDEV.INI (fait par le menu) ;',
    '  - du contenu (mn^emoniques et registres propres ^a chaque processeur),',
    '    quand il est net ;',
    '  - de l''extension : .Z80, .A80, .A65, .X68/.S68, .ARM/.S, .S43, .A69,',
    '    .Z8K, .PCA, .A89, .ASM (80386).',
    '  La barre d''^etat et le titre montrent le processeur ; Assembleur,',
    '  Information dit comment il a ^et^e choisi.',
    '',
    'Assembler (F9)',
    '  Le source est enregistr^e (ou copi^e dans le r^epertoire de travail',
    '  s''il est sur le CD), puis l''assembleur est lanc^e sans bloquer le bureau',
    '  (^Echap l''arr^xte). Sa ligne de commande est un gabarit (Options) :',
    '  %S source, %L listing (.LIS), %O objet (.OBJ), %B binaire (.BIN),',
    '  %E ex^ecutable (.EXE), %N nom sans extension ; >%L met la sortie',
    '  standard dans le listing (OS9ASM). Les messages FICHIER(ligne) : erreur',
    '  sont reconnus sous toutes les formes de ces assembleurs, ainsi que le',
    '  code de retour (0 : succ^gs).',
    '',
    'Ex^ecuter (Ctrl+F9) et d^eboguer',
    '  Le fichier produit est charg^e dans le simulateur du processeur (voir',
    '  Aide, Entr^ees-sorties des simulateurs) :',
    '  - Ctrl+F9 ex^ecuter ou continuer, ^Echap arr^xter, Ctrl+F2 recommencer ;',
    '  - F7 pas ^a pas, F8 pas ^a pas principal (un appel est ex^ecut^e d''un',
    '    coup), F4 jusqu''^a la ligne du curseur ;',
    '  - F5 point d''arr^xt sur la ligne du curseur (rouge) : son adresse vient du',
    '    listing de l''assembleur ; Ex^ecuter, Point d''arr^xt ^a l''adresse... pour',
    '    une adresse ; la ligne de l''instruction suivante est en cyan ;',
    '  - une limite d''instructions (Options) arr^xte une boucle sans fin ;',
    '  - le programme lit le clavier : tapez dans la fen^xtre Ex^ecution.',
    '  Le simulateur ex^ecute les instructions par tranches de 30 ms au plus ^a',
    '  la minuterie : le bureau reste libre.',
    '  80386 : ML produit un .EXE Win32 qui est lanc^e dans une fen^xtre OS/2.',
    '  68000 : Ex^ecuter, Dans l''^emulateur Atari ST lance ATARIST.EXE avec un',
    '  .PRG fait du S-record (le code doit ^xtre relogeable : adresses',
    '  relatives au PC, appels GEMDOS par TRAP #1).',
    '',
    'Exemples',
    '  Fichier, Exemples... : les programmes de C:\ASMDEV (D:\ASMDEV sur le CD)',
    '  avec le processeur de chacun. Fichier, Nouveau d''apr^gs un mod^gle : un',
    '  programme de d^epart pour chaque processeur.',
    '',
    'Fichiers',
    '  ASMDEV.INI (^a c^ot^e du programme ou dans le r^epertoire de travail) :',
    '  fichiers r^ecents, gabarits des assembleurs, limite d''instructions,',
    '  processeur choisi pour chaque fichier, position de la fen^xtre.',
    '  ASMDEV [fichier] [/CPU:Z80] ; ASMDEV /TEST : essais internes (COM1).',
    '',
    'Encodage (Fichier, Encodage)',
    '  Un source en UTF-8 (marque EF BB BF, ou suites UTF-8 valides) est montr^e',
    '  en page 850 : accents et cadres. La ligne d''^etat dit UTF-8, UTF-8 BOM',
    '  ou Page 850. A l''enregistrement, une ligne non modifi^ee est recopi^ee',
    '  telle quelle, et dans une ligne modifi^ee seul l''endroit chang^e est',
    '  r^e^ecrit : un caract^gre absent de la page 850 (montr^e par ? ou un',
    '  signe proche) qu''on n''a pas touch^e reste dans le fichier. S''il devait',
    '  se perdre (ligne effac^ee...), une bo^ite le demande avant. Fichier,',
    '  Encodage : UTF-8, UTF-8 avec BOM ou page 850 pour l''enregistrement ;',
    '  Rouvrir en UTF-8 ou en page 850 relit le fichier dans cet encodage.',
    '@PROC',
    'Processeurs et assembleurs',
    '==========================',
    '',
    'Zilog Z80 - ASMZ80 (.Z80)',
    '  Programme CP/M .COM en 0100h. Produit .OBJ (objet texte), .BIN, .LIS.',
    '  Syntaxe Zilog : LD A,(HL)  JR NZ,boucle  DJNZ  ; nombres 0FFh, $FF.',
    'Intel 8080 - ASM8080 (.A80)',
    '  M^xme forme ; syntaxe Intel : MVI A,5  LXI H,table  JNZ  MOV M,A.',
    'MOS 6502 - ASM6502 (.A65)',
    '  LDA #$41  STA $F001,X  BNE boucle ; nombres $FF, %1010, @17.',
    'Motorola 68000 - ASM68 (.X68)',
    '  S-records (.OBJ) charg^es ^a leurs adresses ; MOVE.L D0,(A1)+  TRAP #15 ;',
    '  commentaires ; ou * en colonne 1.',
    'ARM - ASMARM (.ARM, .S)',
    '  A32 (ARMv5TE) et Thumb ; syntaxe GNU as : mov r0, #1  ldr r1, =msg  svc ;',
    '  commentaires @ et // ; .BIN charg^e en 0x8000 (ou ELF32).',
    'TI MSP430 - ASM430 (.S43)',
    '  MOV.B @R15+,R12  JNZ ; image binaire, vecteur de reset en $FFFE.',
    'Motorola 6809 / OS-9 - OS9ASM (.A69)',
    '  Syntaxe Microware : ^etiquette en colonne 1, * commentaire, MOD/EMOD,',
    '  OS9 I$WritLn ; module OS-9 (.OBJ) avec en-t^xte et CRC.',
    'Zilog Z8000 - ASMZ8000 (.Z8K)',
    '  Z8002 non segment^e : LD R1,#msg  LDB RL0,@R1  OUTB 0FFh,RL0  DJNZ.',
    'p-code UCSD - ASMPCODE (.PCA)',
    '  P-code brut (.COD) : SLDC  LDCI  ADI  SRO  FJP  CXP 0,19  CSP 4.',
    'Intel 8089 - ASM89 (.A89)',
    '  Processeur d''E/S : MOVI GA,0FF00h  MOVB [GA],GC  JZ GC,fin  HLT.',
    'Intel 80386 - ML (.ASM)',
    '  Syntaxe MASM, mod^gle FLAT : .386  .MODEL FLAT  EXTERN WriteFile:PROC ;',
    '  ML assemble et lie un .EXE PE32 console.',
    'Intel 8086 / MS-DOS - MASM (.ASM)',
    '  Macro assembleur 8086 compatible MASM 5.x : .MODEL SMALL  MOV AX,@DATA',
    '  INT 21h ; MASM /EXE ^ecrit un .EXE MZ ; mod^gle TINY + ORG 100h : MASM',
    '  puis LINK /TINY (un .COM). Exemples aussi dans C:\MASM.',
    '',
    'Les gabarits des lignes de commande se changent dans Options.',
    '@ES',
    'Entr^ees-sorties des simulateurs',
    '===============================',
    '',
    'Z80 et 8080 (CP/M)',
    '  Charg^e en 0100h ; CALL 0005h avec C = 1 lire un caract^gre (A),',
    '  2 ^ecrire E, 9 cha^ine DE termin^ee par $, 10 lire une ligne, 11 ^etat',
    '  du clavier, 0 fin ; JP 0000h termine aussi. OUT (0FFh),A ^ecrit A.',
    '6502',
    '  ^Ecrire un octet en $F001 l''affiche ; lire $F004 rend la touche suivante',
    '  (0 : aucune) ; BRK termine. Mode d^ecimal g^er^e.',
    '68000 (Easy68K)',
    '  TRAP #15 avec D0 = 0/1 cha^ine A1 de D1.W octets (avec/sans CR LF),',
    '  2 lire une ligne en A1, 3 ^ecrire D1.L, 4 lire un nombre dans D1,',
    '  5 lire un caract^gre, 6 ^ecrire D1.B, 9 fin, 13/14 cha^ine A1 finie par 0,',
    '  15 D1.L dans la base D2.B. GEMDOS (TRAP #1) : Cconout, Cconws, Pterm.',
    'ARM',
    '  Semihosting Angel : SVC 0x123456 (ARM) ou SVC 0xAB (Thumb) avec R0 =',
    '  3 SYS_WRITEC, 4 SYS_WRITE0, 5 SYS_WRITE, 7 SYS_READC, 0x18 SYS_EXIT ;',
    '  Linux EABI : SVC 0 avec R7 = 4 write, 3 read, 1 exit.',
    'MSP430',
    '  D^emarre au vecteur de reset ($FFFE) ; ^ecrire en $00FF (ou UCA0TXBUF,',
    '  $0067) affiche ; lire $00FE rend la touche suivante ; fin : BIS',
    '  #CPUOFF,SR ou JMP $.',
    '6809 (OS-9)',
    '  Le module est charg^e en $2000 et lanc^e ^a son entr^ee ; OS9 F$Exit,',
    '  I$WritLn, I$Write, I$ReadLn, I$Read (chemins 0, 1, 2).',
    'Z8000',
    '  OUTB vers le port 0FFh affiche ; INB du port 0FEh lit ; HALT termine.',
    'p-code UCSD',
    '  Charg^e en 0 ; CXP 0,13 ^ecrire un entier, 0,17 un caract^gre, 0,19 une',
    '  cha^ine (LSA puis longueur), 0,22 fin de ligne, 0,7 lire un caract^gre,',
    '  0,8 lire un entier ; CSP 4 (EXIT) termine. Globales : SRO/LDO.',
    '8089',
    '  Programme de canal en 0 ; un octet ^ecrit en 0FF00h est affich^e ; HLT.',
    '80386',
    '  Le .EXE Win32 de ML s''ex^ecute dans une fen^xtre OS/2 (KERNEL32 :',
    '  GetStdHandle, WriteFile, ReadFile, ExitProcess).',
    '8086 (MS-DOS)',
    '  Le .EXE (ou .COM) de MASM s''ex^ecute dans une fen^xtre OS/2, dans la',
    '  machine virtuelle DOS du noyau (INT 21h : 02h, 09h, 01h, 4Ch...).');


{ debut d'un modele : '@' suivi du nom ('@ ' est un commentaire de l'ARM) }
Function IsTplHead(Const S : String) : Boolean;
Begin
  IsTplHead := (Length(S) > 1) And (S[1] = '@') And (S[2] <> ' ');
End;

Function TplCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To TPL_LINES Do
    If IsTplHead(TplText[K]) Then Inc(N);
  TplCount := N;
End;

Function TplName(I : LongInt) : String;
Var K, N : LongInt;
Begin
  TplName := '';
  N := 0;
  For K := 1 To TPL_LINES Do
    If IsTplHead(TplText[K]) Then
    Begin
      Inc(N);
      If N = I Then
      Begin
        TplName := Acc(Copy(TplText[K], 2, 255));
        Exit;
      End;
    End;
End;

{ nouveau document a partir du modele I (1..TplCount) }
Procedure NewFromTpl(I : LongInt);
Var K, N, W, L : LongInt; On : Boolean; S : String;
Begin
  W := NewFilledDoc(256);
  If W < 0 Then Exit;
  N := 0; L := 0; On := False;
  UndoOff := True;
  For K := 1 To TPL_LINES Do
  Begin
    If IsTplHead(TplText[K]) Then
    Begin
      Inc(N);
      On := N = I;
    End
    Else If On Then
    Begin
      If Not DocIns(W, L, TplText[K]) Then Break;
      Inc(L);
    End;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Wins[W].Cpu := MinI(NCPU - 1, I - 1);
  Wins[W].CpuHow := 4;
  DefCpu := Wins[W].Cpu;
  Wins[W].Modified := True;
  Activate(W);
  UpdateWinMenu;
  S := TplName(I);
  While Pos('~', S) > 0 Do Delete(S, Pos('~', S), 1);
  StatusMsg := Acc('Nouveau source d''apr^gs le mod^gle : ') + S;
  Redraw;
End;

{ fenetre de texte en lecture seule (aide, reference) : la section Sec
  ('@' + Sec) de HlpText ; une seule fenetre par titre }
Procedure ShowTextWin(Cap, Sec : String);
Var W, K, L, Lim, P, Ind : LongInt; S, T : String; Ok, On : Boolean;
Begin
  W := FindCaption(Cap);
  If W >= 0 Then
  Begin
    Activate(W);
    Exit;
  End;
  W := NewFilledDoc(160);
  If W < 0 Then Exit;
  UndoOff := True;
  { lignes coupees aux espaces a la largeur de la fenetre (pas de
    defilement horizontal pour lire) ; la suite garde le retrait, plus deux
    colonnes apres un tiret de liste }
  Wins[W].Caption := Cap;
  { toute la largeur de la zone de travail : 76 colonnes a 640 points }
  If Not Wins[W].Max Then
  Begin
    Wins[W].X := 0;
    Wins[W].W := CW;
  End;
  Lim := MaxI(40, Cols(W) - 1);
  L := 0; Ok := True; On := False;
  For K := 1 To HLP_LINES Do
  Begin
    If Not Ok Then Break;
    If (Length(HlpText[K]) > 0) And (HlpText[K][1] = '@') Then
    Begin
      If On Then Break;
      On := Copy(HlpText[K], 2, 255) = Sec;
      Continue;
    End;
    If Not On Then Continue;
    S := Acc(HlpText[K]);
    Ind := 0;
    While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
    If (Ind < Length(S) - 1) And (S[Ind + 1] = '-') And (S[Ind + 2] = ' ') Then Ind := Ind + 2;
    If Ind > 20 Then Ind := 0;
    Repeat
      If Length(S) <= Lim Then
      Begin
        T := S; S := '';
      End
      Else
      Begin
        P := Lim + 1;
        While (P > Ind + 10) And (S[P] <> ' ') Do Dec(P);
        If P <= Ind + 10 Then P := Lim + 1;
        T := Copy(S, 1, P - 1);
        S := Copy(S, P, 255);
        While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
        If S <> '' Then S := Copy('                    ', 1, Ind) + S;
      End;
      Ok := DocIns(W, L, T);
      Inc(L);
    Until (S = '') Or Not Ok;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  UndoOff := False;
  Wins[W].Caption := Cap;
  Wins[W].ReadOnly := True;
  Wins[W].Modified := False;
  Activate(W);
  UpdateWinMenu;
  StatusMsg := Acc('Fen^xtre de lecture : Ctrl+F pour chercher');
End;


{ ==================================================================== }
{ Dialogues : saisie, ouverture, listes                                 }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;
  FirstOpen : Boolean;                 { premier Ouvrir : repertoire des exemples }

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    KillBox(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgEf := 0; DlgLb := 0;
End;

Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode; DlgPrompt := Prompt;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('ASMINPUT', Title, 460, 130, Cl);
  If DlgFr = 0 Then Exit;
  Dummy := WinSetWindowText(DlgEf, Z(Def));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(Def) Shl 16, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure ListAdd(S : String);
Begin
  If DlgNItems > 511 Then Exit;
  DlgItems[DlgNItems] := S;
  Inc(DlgNItems);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

Function OpenMask : String;
Begin
  OpenMask := '*.*';
End;

{ repertoires puis fichiers de DlgDir (sources des onze processeurs, listings, textes) }
Procedure FillOpenList;
Var SR : SearchRec; N, E : String; K : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then ListAdd('[' + SR.Name + ']');
    FindNext(SR);
  End;
  FindFirst(DlgDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
    Begin
      N := UpStr(SR.Name);
      K := Length(N);
      While (K > 0) And (N[K] <> '.') Do Dec(K);
      If K > 0 Then E := Copy(N, K, 255) Else E := '';
      If (CpuOfExt(E) >= 0) Or (E = '.PCA') Or (E = '.LIS') Or (E = '.LST') Or (E = '.TXT') Or (E = '.INI') Or
         (E = '.CMD') Or (E = '.S') Then ListAdd(SR.Name);
    End;
    FindNext(SR);
  End;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') Or (P[Length(P)] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : le repertoire des exemples s'il existe, sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    If (SmpDir <> '') And IsDir(SmpDir) Then DlgDir := SmpDir Else DlgDir := 'C:\';
    FirstOpen := False;
  End;
  DlgFr := OpenBox('ASMOPEN', 'Ouvrir un fichier', 470, 360, Cl);
  If DlgFr = 0 Then Exit;
  FillOpenList;
  Dummy := WinSetWindowText(DlgEf, Z(OpenMask));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure WinListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  DlgMode := DM_WINLIST;
  DlgFr := OpenBox('ASMLIST', Acc('Fen^xtres'), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    ListAdd(IStr(Wins[W].Num) + ' - ' + WinTitle(W));
    DlgItems[DlgNItems - 1] := IStr(W);
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ processeur et description d'un exemple (premiere ligne de commentaire,
  apres le tiret) sans l'ouvrir }
Function FileCpu(N : String; Var Desc : String) : LongInt;
Var S : String; K, C, Best, BestS, Ex, P : LongInt;
Begin
  Desc := '';
  For C := 0 To NCPU - 1 Do DetScore[C] := 0;
  Ex := CpuOfExt(ExtOf(N));
  FileCpu := Ex;
  If Not ROpen(N) Then Exit;
  K := 0;
  While (K < 400) And RLine(S) Do
  Begin
    { un exemple en UTF-8 : accents en page 850 }
    S := ExpandTabs(U8Line(S));
    If K < 20 Then
    Begin
      C := CpuOfTag(S);
      If C >= 0 Then
      Begin
        FileCpu := C;
        Ex := -2;
      End;
    End;
    If (Desc = '') And (Length(S) > 2) And ((S[1] = ';') Or (S[1] = '*') Or (S[1] = '@')) Then
    Begin
      P := Pos(' - ', S);
      If P > 0 Then Desc := Trim(Copy(S, P + 3, 255));
    End;
    DetLine(StripCmt(S));
    Inc(K);
  End;
  RClose;
  If Ex = -2 Then Exit;
  Best := -1; BestS := 0;
  For C := 0 To NCPU - 1 Do
    If (DetScore[C] > BestS) Or ((DetScore[C] = BestS) And (BestS > 0) And (C = Ex)) Then
    Begin
      Best := C;
      BestS := DetScore[C];
    End;
  If (Best >= 0) And (BestS >= 4) And Not ((Ex >= 0) And (DetScore[Ex] * 2 >= BestS) And (Ex <> CPU_386)) Then
    FileCpu := Best
  Else If Ex >= 0 Then FileCpu := Ex
  Else FileCpu := Best;
End;

{ Fichier, Exemples : les programmes du repertoire des exemples avec le
  processeur de chacun }
Procedure ExamplesDlg;
Var Cl, K, C, N, N0, Pass : LongInt; SR : SearchRec; E, Ds, S, Dir, Ti : String; Nm : Array[0..127] Of String[12];
    NmD : Array[0..127] Of Byte;
Begin
  CloseDlg;
  If (SmpDir = '') Or Not IsDir(SmpDir) Then
  Begin
    ShowMsg(Acc('Le r^epertoire des exemples (C:\ASMDEV) est introuvable.'), 'Exemples', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { noms tries : C:\ASMDEV, puis les exemples 8086 de MASM (C:\MASM) }
  N := 0;
  For Pass := 0 To 1 Do
  Begin
    If Pass = 0 Then Dir := SmpDir Else Dir := MasmDir;
    If (Dir = '') Or ((Pass = 1) And (UpStr(Dir) = UpStr(SmpDir))) Then Continue;
    N0 := N;
    FindFirst(Dir + '*.*', AnyFile, SR);
    While (DosError = 0) And (N < 128) Do
    Begin
      If (SR.Attr And Directory) = 0 Then
      Begin
        E := UpStr(ExtOf(SR.Name));
        If (CpuOfExt(E) >= 0) And (E <> '.INC') And (E <> '.COM') Then
        Begin
          K := N;
          While (K > N0) And (Nm[K - 1] > UpStr(SR.Name)) Do
          Begin
            Nm[K] := Nm[K - 1];
            NmD[K] := NmD[K - 1];
            Dec(K);
          End;
          Nm[K] := UpStr(SR.Name);
          NmD[K] := Pass;
          Inc(N);
        End;
      End;
      FindNext(SR);
    End;
  End;
  DlgMode := DM_EXAMPLES;
  Ti := SmpDir;
  If (MasmDir <> '') And (UpStr(MasmDir) <> UpStr(SmpDir)) Then Ti := Ti + ' et ' + MasmDir;
  DlgFr := OpenBox('ASMLIST', Acc('Exemples - ') + Ti, 620, 380, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To N - 1 Do
  Begin
    If NmD[K] = 1 Then Dir := MasmDir Else Dir := SmpDir;
    C := FileCpu(Dir + Nm[K], Ds);
    S := Nm[K];
    If NmD[K] = 1 Then S := 'MASM\' + S;
    While Length(S) < 19 Do S := S + ' ';
    If C >= 0 Then S := S + CpuIds[C];
    While Length(S) < 27 Do S := S + ' ';
    ListAdd(Copy(S + Ds, 1, 74));
    DlgItems[DlgNItems - 1] := Dir + Nm[K];
  End;
  If N = 0 Then ListAdd('(aucun exemple)');
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
  StatusMsg := IStr(N) + Acc(' exemple(s) dans ') + Ti;
  RedrawStatus;
End;

Procedure Command(Id : LongInt); Forward;
Procedure OpenAny(N : String); Forward;

Procedure OpenChoice(S : String);
Var P, M : String; K : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque (*.MOD;*.DEF C:\X\Y.MOD) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.MOD*.MOD;*.DEF) }
  M := OpenMask;
  If (Length(S) > Length(M)) And (UpStr(Copy(S, Length(S) - Length(M) + 1, 255)) = M) Then
  Begin
    K := Length(S) - Length(M);
    If (S[K] <> '\') And (S[K] <> ':') And (Pos('*', Copy(S, 1, K)) = 0) And
       (Pos('?', Copy(S, 1, K)) = 0) Then S := Copy(S, 1, K);
  End;
  If S = '' Then Exit;
  If S = '[..]' Then
  Begin
    P := Copy(DlgDir, 1, Length(DlgDir) - 1);
    DlgDir := DirOf(P);
    FillOpenList;
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FillOpenList;
    Exit;
  End;
  If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then P := DlgDir + S Else P := S;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    DlgDir := DirOf(FullPath(P));
    FillOpenList;
    Exit;
  End;
  If IsDir(P) Then
  Begin
    P := FullPath(P);
    If P[Length(P)] <> '\' Then P := P + '\';
    DlgDir := P;
    FillOpenList;
    Exit;
  End;
  CloseDlg;
  OpenAny(P);
End;


{ adresse tapee : $1234, 1234h, 0x1234, &1234 (hexadecimal) ou decimal ; -1 : incorrecte }
Function ParseAdr(S : String) : LongInt;
Var K, V, D : LongInt; Hx : Boolean;
Begin
  ParseAdr := -1;
  S := UpStr(Trim(S));
  Hx := False;
  If (S <> '') And ((S[1] = '$') Or (S[1] = '&')) Then
  Begin
    Delete(S, 1, 1);
    Hx := True;
  End
  Else If Copy(S, 1, 2) = '0X' Then
  Begin
    Delete(S, 1, 2);
    Hx := True;
  End
  Else If (S <> '') And (S[Length(S)] = 'H') Then
  Begin
    Delete(S, Length(S), 1);
    Hx := True;
  End;
  If (S = '') Or (Length(S) > 8) Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then D := Ord(S[K]) - 48
    Else If Hx And (S[K] >= 'A') And (S[K] <= 'F') Then D := Ord(S[K]) - 55
    Else Exit;
    If Hx Then V := V * 16 + D Else V := V * 10 + D;
  End;
  If (V < 0) Or (V >= SIMMEM) Then Exit;
  ParseAdr := V;
End;

Procedure DlgDone;
Var S : String; I, V, E, W, C : LongInt;
Begin
  WrB(LongInt(@TxtBuf), 0);
  If DlgEf <> 0 Then Dummy := WinQueryWindowText(DlgEf, 255, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  Case DlgMode Of
    DM_SAVEAS :
      Begin
        W := DlgWin;
        If (W < 0) Or Not Wins[W].Used Or (S = '') Then
        Begin
          CloseDlg;
          PendCmd := 0;
          Exit;
        End;
        If Not HasExt(S) Then S := S + '.ASM';
        If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then S := DlgDir + S;
        S := FullPath(S);
        If FileExists(S) And (S <> Wins[W].FileName) Then
          If AskYesNo(Acc('Le fichier ') + S + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        CloseDlg;
        If SaveFile(W, S) Then
        Begin
          Wins[W].FileName := S;
          Wins[W].Caption := '';
          Wins[W].ReadOnly := False;
          Wins[W].StValid := 0;
          DlgDir := DirOf(S);
          AddRecent(S);
          UpdateWinMenu;
          StatusMsg := Acc('Enregistr^e : ') + S;
          Redraw;
          If PendCmd <> 0 Then
          Begin
            I := PendCmd;
            PendCmd := 0;
            Command(I);
          End;
        End
        Else PendCmd := 0;
      End;
    DM_GOTO :
      Begin
        CloseDlg;
        { "ligne" ou "ligne,colonne" ou "ligne:colonne" }
        C := 1;
        I := Pos(',', S);
        If I = 0 Then I := Pos(':', S);
        If I > 0 Then
        Begin
          Val(Trim(Copy(S, I + 1, 255)), C, E);
          If E <> 0 Then C := 1;
          S := Trim(Copy(S, 1, I - 1));
        End;
        Val(S, V, E);
        If (E = 0) And (SrcWin >= 0) Then
        Begin
          Activate(SrcWin);
          GotoLineCol(SrcWin, V, C);
        End;
      End;
    DM_PARAMS :
      Begin
        CloseDlg;
        RunParams := S;
        IniSave;
        StatusMsg := Acc('Param^gtres du programme : ') + S;
        RedrawStatus;
      End;
    DM_BRKADDR, DM_MEMADDR :
      Begin
        { adresse : $1234, 1234h, 0x1234 ou une valeur decimale }
        I := DlgMode;
        CloseDlg;
        V := ParseAdr(S);
        If V < 0 Then
        Begin
          StatusMsg := Acc('Adresse incorrecte : ') + S;
          RedrawStatus;
          Exit;
        End;
        If I = DM_MEMADDR Then
        Begin
          MemView := V;
          StatusMsg := Acc('M^emoire montr^ee ^a partir de ') + HA(V);
          Redraw;
        End
        Else ToggleBreakAdr(V);
      End;
    DM_OPEN :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If ((S = '') Or (Pos('*', S) > 0)) And (I >= 0) And (I < DlgNItems) Then
        Begin
          { la ligne choisie dans la liste, si la zone n'a que le masque }
          If (S = '') Or (UpStr(S) = OpenMask) Then S := DlgItems[I];
        End;
        OpenChoice(S);
      End;
    DM_EXAMPLES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (Pos('\', DlgItems[I]) > 0) Then OpenAny(DlgItems[I]);
      End;
  Else
    Begin
      { liste des fenetres }
      I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
      CloseDlg;
      If (I >= 0) And (I < DlgNItems) Then
      Begin
        Val(DlgItems[I], W, E);
        If (E = 0) And (W >= 0) And (W < MAXWIN) And Wins[W].Used Then Activate(W);
      End;
    End;
  End;
End;

Function DlgCharKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Vk : LongInt;
Begin
  Vk := Hi16(Mp2);
  DlgCharKey := 1;
  If KeyDown(Mp1) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DlgDone
  Else If KeyDown(Mp1) And (Vk = VK_ESC) Then
  Begin
    If DlgMode = DM_SAVEAS Then PendCmd := 0;
    CloseDlg;
  End
  Else DlgCharKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 44, 432, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        Dummy := MkButton(H, ID_DOK, 264, 8, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 356, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, 10, DlgPrompt, CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DCANCEL Then
      Begin
        If DlgMode = DM_SAVEAS Then PendCmd := 0;
        CloseDlg;
      End;
    WM_CHAR : InputProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE :
      Begin
        PendCmd := 0;
        CloseDlg;
      End;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function OpenProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OpenProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 266, 444, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 196, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Ouvrir', True);
        Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, 'Nom du fichier :', CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 236 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_DLIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            Dummy := WinSetWindowText(DlgEf, Z(''));
            OpenChoice(DlgItems[I]);
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : OpenProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    OpenProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        If DlgMode = DM_EXAMPLES Then
        Begin
          DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 594, 290, H, HWND_TOP, ID_DLIST, 0, 0);
          Dummy := MkButton(H, ID_DOK, 426, 8, 84, 'Ouvrir', True);
          Dummy := MkButton(H, ID_DCANCEL, 518, 8, 84, 'Annuler', False);
        End
        Else
        Begin
          DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 210, H, HWND_TOP, ID_DLIST, 0, 0);
          Dummy := MkButton(H, ID_DOK, 276, 8, 84, 'Activer', True);
          Dummy := MkButton(H, ID_DCANCEL, 368, 8, 84, 'Annuler', False);
        End;
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DLIST) And (Hi16(Mp1) = LN_ENTER) Then DlgDone;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone
      Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : ListProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    ListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;


{ ==================================================================== }
{ Rechercher / Remplacer (boite non modale)                             }
{ ==================================================================== }

Function MkCheck(H, Id, X, Y, Wd : LongInt; S : String; On : Boolean) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkCheck := C;
End;

Function MkRadio(H, Id, X, Y, Wd : LongInt; S : String; On, First : Boolean) : LongInt;
Var C, St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_AUTORADIOBUTTON;
  If First Then St := St Or WS_GROUP;
  C := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkRadio := C;
End;

Function MkEntry(H, Id, X, Y, Wd : LongInt; S : String) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, Wd, 18,
                       H, HWND_TOP, Id, 0, 0);
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(C, Z(S));
  MkEntry := C;
End;

Function CtlText(H, Id : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinQueryWindowText(WinWindowFromID(H, Id), 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function CtlChecked(H, Id : LongInt) : Boolean;
Begin
  CtlChecked := WinSendMsg(WinWindowFromID(H, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H, Id : LongInt; On : Boolean);
Begin
  If On Then Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 1, 0)
  Else Dummy := WinSendMsg(WinWindowFromID(H, Id), BM_SETCHECK, 0, 0);
End;

Procedure FindClose;
Begin
  KillBox(FindFr);
  FindFr := 0; FindCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ lire la boite : texte, remplacement, options }
Procedure FindRead;
Begin
  If FindCl = 0 Then Exit;
  FindText := CtlText(FindCl, ID_FTEXT);
  If FindRepl Then ReplText := CtlText(FindCl, ID_FREPL);
  FindCase := CtlChecked(FindCl, ID_FCASE);
  FindWord := CtlChecked(FindCl, ID_FWORD);
End;

Procedure FindAction(Id : LongInt);
Var W, N : LongInt;
Begin
  FindRead;
  W := SrcWin;
  If (W < 0) Or (FindText = '') Then Exit;
  Case Id Of
    ID_DOK : If FindAgain(W) Then ;
    ID_FREP : If CanEdit(W) Then ReplaceOne(W);
    ID_FALL :
      If CanEdit(W) Then
      Begin
        N := ReplaceAll(W);
        StatusMsg := IStr(N) + Acc(' remplacement(s) de ') + FindText;
        Redraw;
      End;
  End;
  RedrawStatus;
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        FindCl := H;
        Dummy := MkEntry(H, ID_FTEXT, 140, 128, 312, FindText);
        If FindRepl Then Dummy := MkEntry(H, ID_FREPL, 140, 100, 312, ReplText);
        Dummy := MkCheck(H, ID_FCASE, 10, 68, 210, 'Respecter la casse', FindCase);
        Dummy := MkCheck(H, ID_FWORD, 236, 68, 210, 'Mot entier', FindWord);
        Dummy := MkButton(H, ID_DOK, 10, 10, 90, 'Suivant', True);
        If FindRepl Then
        Begin
          Dummy := MkButton(H, ID_FREP, 106, 10, 100, 'Remplacer', False);
          Dummy := MkButton(H, ID_FALL, 212, 10, 136, 'Tout remplacer', False);
        End;
        Dummy := MkButton(H, ID_DCANCEL, 362, 10, 90, 'Fermer', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 10, Hh - 146, 'Rechercher :', CLR_BLACK);
        If FindRepl Then DlgText(Hps, Hh, 10, Hh - 118, 'Remplacer par :', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DCANCEL Then FindClose Else FindAction(Lo16(Mp1));
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then FindClose
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then FindAction(ID_DOK)
      Else FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : FindClose;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowFind(Repl : Boolean);
Var Cl, W, L1, C1, L2, C2 : LongInt; S : String;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  { mot sous le curseur (ou selection d'une ligne) comme texte cherche }
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L1 = L2) And (C2 > C1) And (C2 - C1 < 80) Then FindText := Copy(GetLine(W, L1), C1 + 1, C2 - C1);
  End
  Else
  Begin
    S := WordAt(W, False);
    If S <> '' Then FindText := S;
  End;
  If FindFr <> 0 Then Dummy := WinDestroyWindow(FindFr);
  FindRepl := Repl;
  If Repl Then FindFr := OpenBox('ASMFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('ASMFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;


{ ==================================================================== }
{ Options : lignes de commande des assembleurs, simulateur              }
{ ==================================================================== }

Procedure OptFill(H : LongInt; Def : Boolean);
Var K : LongInt;
Begin
  For K := 0 To NCPU - 1 Do
    If Def Then Dummy := WinSetWindowText(WinWindowFromID(H, ID_OCMD + K), Z(CpuCmdDef[K]))
    Else Dummy := WinSetWindowText(WinWindowFromID(H, ID_OCMD + K), Z(CpuCmd[K]));
  If Def Then
  Begin
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OLIM), Z('1000000'));
    SetCheck(H, ID_OPAUSE, True);
  End;
End;

Procedure OptClose(Ok : Boolean);
Var S : String; V, E, K : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    For K := 0 To NCPU - 1 Do
    Begin
      S := Trim(CtlText(OptCl, ID_OCMD + K));
      If S = '' Then S := CpuCmdDef[K];
      CpuCmd[K] := S;
    End;
    OptPause := CtlChecked(OptCl, ID_OPAUSE);
    S := Trim(CtlText(OptCl, ID_OLIM));
    Val(S, V, E);
    If (E = 0) And (V >= 0) Then OptMaxIns := V;
    { le prochain Executer reassemble }
    LastSeq := -1;
    IniSave;
    If OptMaxIns > 0 Then StatusMsg := Acc('Options enregistr^ees : limite de ') + NStr(OptMaxIns) + ' instructions'
    Else StatusMsg := Acc('Options enregistr^ees : sans limite d''instructions');
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  MenuStates;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        OptCl := H;
        Dummy := WinCreateWindow(H, WC_STATIC, Z(Acc('Lignes de commande des assembleurs')), WS_VISIBLE Or SS_GROUPBOX,
                                 8, 82, 584, 320, H, HWND_TOP, ID_OGRP, 0, 0);
        For K := 0 To NCPU - 1 Do Dummy := MkEntry(H, ID_OCMD + K, 96, 368 - K * 24, 486, CpuCmd[K]);
        Dummy := MkCheck(H, ID_OPAUSE, 12, 50, 300, Acc('Pause ^a la fin d''un programme 80386 ou 8086'), OptPause);
        Dummy := MkEntry(H, ID_OLIM, 486, 51, 96, IStr(OptMaxIns));
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 448, 10, 134, 'Processeurs', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        For K := 0 To NCPU - 1 Do
          DlgText(Hps, Hh, 18, Hh - (368 - K * 24) - 17, CpuIds[K] + ' :', CLR_BLACK);
        DlgText(Hps, Hh, 18, Hh - 100 - 4, Acc('%S source, %L listing, %O objet, %B binaire, %E ex^ecutable, %N nom'),
                CLR_DARKGRAY);
        DlgText(Hps, Hh, 318, Hh - 51 - 17, Acc('Limite (instructions) :'), CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : OptClose(True);
        ID_ODEF : OptFill(H, True);
        ID_OHELP : ShowTextWin('Processeurs et assembleurs', 'PROC');
      Else
        OptClose(False);
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then OptClose(False)
      Else If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then OptClose(True)
      Else OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : OptClose(False);
  Else
    OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowOptions;
Var Cl : LongInt;
Begin
  If OptFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, OptFr);
    Exit;
  End;
  OptFr := OpenBox('ASMOPTS', 'Options d''Assembler Developer', 612, 462, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OCMD + CurCpu));
End;


{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MnB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MnB(V And 255); MnB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MnB(Ord(S[K]));
    MnB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function ChkA(B : Boolean) : LongInt;
Begin
  If B Then ChkA := MIA_CHECKED Else ChkA := 0;
End;

{ attribut d'un element (recherche dans les sous-menus) }
Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

{ sous-menu de l'element Id }
Function SubMenu(Id : LongInt) : LongInt;
Var It : Array[0..3] Of LongInt;
Begin
  SubMenu := 0;
  If (MenuHw = 0) Or TestMode Then Exit;
  FillChar(It, SizeOf(It), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, Id Or $10000, LongInt(@It)) <> 0 Then SubMenu := It[2];
End;

Procedure MenuInsert(Sub, Style, Attr, Id : LongInt; S : String);
Var It : Array[0..3] Of LongInt;
Begin
  It[0] := $FFFF Or (Style Shl 16);
  It[1] := Attr Or (Id Shl 16);
  It[2] := 0; It[3] := 0;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@It), LongInt(@TxtBuf));
End;

{ menu Fenetre : la liste des fenetres ouvertes (a jour a chaque
  ouverture ou fermeture, le menu est pret avant d'etre deroule) }
Procedure UpdateWinMenu;
Var Sub, K, A, T : LongInt; S : String;
Begin
  Sub := SubMenu(600);
  If Sub = 0 Then Exit;
  For K := CM_WIN0 - 1 To CM_WIN0 + MAXWIN - 1 Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  If NZ = 0 Then Exit;
  MenuInsert(Sub, MIS_SEPARATOR, 0, CM_WIN0 - 1, '');
  T := TopWin;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
    Begin
      If K = T Then A := MIA_CHECKED Else A := 0;
      S := WinTitle(K);
      If Wins[K].Num < 10 Then S := '~' + IStr(Wins[K].Num) + ' ' + S Else S := IStr(Wins[K].Num) + ' ' + S;
      MenuInsert(Sub, MIS_TEXT, A, CM_WIN0 + K, Copy(S, 1, 60));
    End;
End;

{ Fichier, Fichiers recents }
Procedure BuildRecentMenu;
Var Sub, K, N : LongInt;
Begin
  Sub := SubMenu(CM_RECMENU);
  If Sub = 0 Then Exit;
  For K := CM_REC0 To CM_RECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  N := 0;
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_REC0 + K - 1, '~' + IStr(K) + ' ' + Copy(Recent[K], 1, 56));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
End;

Procedure MenuStates;
Var K, C, W : LongInt;
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  { Fichier, Encodage : le source actif }
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  C := CurCpu;
  ShownCpu := C;
  MenuAttr(CM_STOP, MIA_DISABLED, Not CompBusy);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_PAUSE, MIA_CHECKED, OptPause);
  For K := 0 To NCPU - 1 Do MenuAttr(CM_CPU0 + K, MIA_CHECKED, K = C);
  MenuAttr(CM_RUNATARI, MIA_DISABLED, C <> CPU_68K);
  MenuAttr(CM_PARAMS, MIA_DISABLED, Not NativeCpu(C));
  MenuAttr(CM_SIMSTOP, MIA_DISABLED, SimState <> SS_RUN);
End;

{ barre de menus a la facon d'OS/2 : Fichier, Edition, Recherche,
  Assembleur, Executer, Outils, Fenetre, Aide (huit menus : la barre tient
  sur une ligne a 640 points) }
Procedure BuildMenu;
Var H0, H1, H2, K, N : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau' + Chr(9) + 'Ctrl+N');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TPLMENU, Acc('Nouveau ^a partir d''un ~mod^gle'));
  H2 := MenuOpen;
  N := TplCount;
  If N > NCPU Then N := NCPU;
  For K := 1 To N Do MItem(MIS_TEXT, 0, CM_TPL0 + K - 1, TplName(K));
  MenuClose(H2, N);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_EXAMPLES, 'E~xemples...');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_SAVEALL, 'Enregistrer ~tout');
  { encodage du source (coche : celui de l'enregistrement) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, 'Encod~age');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8');
  MItem(MIS_TEXT, 0, CM_ENCBOM, 'UTF-8 avec ~BOM');
  MItem(MIS_TEXT, 0, CM_ENC850, 'Page de codes ~850');
  MSep;
  MItem(MIS_TEXT, 0, CM_REOPENU8, 'Rouvrir en U~TF-8');
  MItem(MIS_TEXT, 0, CM_REOPEN850, 'Rouvrir en ~page 850');
  MenuClose(H2, 6);
  MItem(MIS_TEXT, 0, CM_CLOSE, '~Fermer' + Chr(9) + 'Alt+F3');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_RECMENU, Acc('Fichiers ~r^ecents'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, '(aucun)');
  MenuClose(H2, 1);
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+X');
  MenuClose(H1, 14);
  { Edition }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Edition');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_REDO, Acc('~R^etablir') + Chr(9) + 'Ctrl+Y');
  MSep;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
  MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
  MSep;
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+K');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MenuClose(H1, 13);
  { Recherche }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 250, '~Recherche');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, 'Rechercher le ~suivant' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_REPLACE, 'Re~mplacer...' + Chr(9) + 'Ctrl+H');
  MSep;
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('~Parenth^gse correspondante') + Chr(9) + 'Ctrl+B');
  MenuClose(H1, 6);
  { Assembleur : assembler et choisir le processeur }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, '~Assembleur');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COMPILE, '~Assembler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('A~rr^xter l''assembleur') + Chr(9) + Acc('^Echap'));
  MSep;
  For K := 0 To NCPU - 1 Do MItem(MIS_TEXT, ChkA(K = DefCpu), CM_CPU0 + K, CpuMenu[K]);
  MSep;
  MItem(MIS_TEXT, 0, CM_CPUAUTO, Acc('~D^etecter le processeur (contenu)'));
  MItem(MIS_TEXT, 0, CM_CPUTAG, Acc('^Ecrire la ligne ASMDEV~:'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'Alt+F8');
  MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur pr^ec^edente') + Chr(9) + 'Alt+F7');
  MItem(MIS_TEXT, 0, CM_LISTING, 'Voir le ~listing');
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MenuClose(H1, NCPU + 11);
  { Executer : simulateur }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 550, Acc('Ex^e~cuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter / continuer') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_STEP, Acc('~Pas ^a pas') + Chr(9) + 'F7');
  MItem(MIS_TEXT, 0, CM_STEPOVER, Acc('Pas ^a pas ~principal') + Chr(9) + 'F8');
  MItem(MIS_TEXT, 0, CM_TOCURSOR, Acc('~Jusqu''au curseur') + Chr(9) + 'F4');
  MItem(MIS_TEXT, MIA_DISABLED, CM_SIMSTOP, Acc('~Interrompre') + Chr(9) + Acc('^Echap'));
  MItem(MIS_TEXT, 0, CM_RESET, Acc('~R^einitialiser') + Chr(9) + 'Ctrl+F2');
  MSep;
  MItem(MIS_TEXT, 0, CM_BREAK, Acc('Point d''~arr^xt') + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, CM_BREAKADDR, Acc('Point d''arr^xt ^a l''a~dresse...'));
  MItem(MIS_TEXT, 0, CM_CLRBREAK, Acc('Effacer les points d''arr^xt'));
  MItem(MIS_TEXT, 0, CM_MEMADDR, Acc('~M^emoire ^a l''adresse...'));
  MItem(MIS_TEXT, 0, CM_VRUN, Acc('Fen^xtre E~x^ecution'));
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RUNATARI, Acc('Dans l''^emulateur Atari ~ST (68000)'));
  MItem(MIS_TEXT, MIA_DISABLED, CM_PARAMS, Acc('Param^gtres (~80386)...'));
  MItem(MIS_TEXT, ChkA(OptPause), CM_PAUSE, Acc('Pause ^a la ~fin (80386)'));
  MenuClose(H1, 16);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VMSG, Acc('Fen^xtre ~Messages'));
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options (assembleurs, simulateur)...');
  MenuClose(H1, 6);
  { Fenetre }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade');
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^tque'));
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'F6');
  MItem(MIS_TEXT, 0, CM_WINLIST, '~Liste...' + Chr(9) + 'Alt+0');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer tout');
  MenuClose(H1, 6);
  { Aide }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELP, 'Ai~de d''Assembler Developer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_HELPCPU, '~Processeurs et assembleurs');
  MItem(MIS_TEXT, 0, CM_HELPIO, Acc('~Entr^ees-sorties des simulateurs'));
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos d''Assembler Developer...');
  MenuClose(H1, 7);
  MenuClose(H0, 8);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  UpdateWinMenu;
  MenuStates;
End;

{ menu contextuel au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, N : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  MenuLen := 0;
  H0 := MenuOpen;
  If Wins[W].Kind = WK_MSG Then
  Begin
    If (MsgSel >= 0) And (MsgSel < MsgCount) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_MSGGO, Acc('~Aller ^a ce message') + Chr(9) + Acc('Entr^ee'));
    MItem(MIS_TEXT, A, CM_MSGCOPY, '~Copier ce message');
    MSep;
    MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'Alt+F8');
    MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Alt+F7');
    MSep;
    MItem(MIS_TEXT, 0, CM_MSGCLR, '~Effacer les messages');
    N := 7;
  End
  Else If Wins[W].Kind = WK_RUN Then
  Begin
    MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter / continuer') + Chr(9) + 'Ctrl+F9');
    MItem(MIS_TEXT, 0, CM_STEP, Acc('~Pas ^a pas') + Chr(9) + 'F7');
    MItem(MIS_TEXT, 0, CM_STEPOVER, Acc('Pas ^a pas p~rincipal') + Chr(9) + 'F8');
    If SimState = SS_RUN Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_SIMSTOP, Acc('~Interrompre') + Chr(9) + Acc('^Echap'));
    MItem(MIS_TEXT, 0, CM_RESET, Acc('R^e~initialiser') + Chr(9) + 'Ctrl+F2');
    MSep;
    MItem(MIS_TEXT, 0, CM_MEMADDR, Acc('~M^emoire ^a l''adresse...'));
    MItem(MIS_TEXT, 0, CM_BREAKADDR, Acc('Point d''arr^xt ^a l''~adresse...'));
    N := 8;
  End
  Else
  Begin
    If HasSel(W) Then A := 0 Else A := MIA_DISABLED;
    MItem(MIS_TEXT, A, CM_CUT, '~Couper' + Chr(9) + 'Ctrl+X');
    MItem(MIS_TEXT, A, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+C');
    MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Ctrl+V');
    MItem(MIS_TEXT, A, CM_CLEAR, '~Supprimer' + Chr(9) + 'Suppr');
    MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter' + Chr(9) + 'Ctrl+K');
    MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
    MSep;
    MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
    MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
    MSep;
    MItem(MIS_TEXT, 0, CM_BREAK, Acc('Point d''a~rr^xt') + Chr(9) + 'F5');
    MItem(MIS_TEXT, 0, CM_TOCURSOR, Acc('Ex^ecuter ~jusqu''ici') + Chr(9) + 'F4');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMPILE, 'Ass~embler' + Chr(9) + 'F9');
    MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
    N := 17;
  End;
  MenuClose(H0, N);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, 0, 0);
End;

{ Maj+F10 : menu contextuel au curseur du texte }
Procedure ContextAtCursor;
Var W, X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  TextArea(W, X1, Y1, X2, Y2);
  If Wins[W].Kind = WK_MSG Then
  Begin
    X := X1 + 40;
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (MsgSel - Wins[W].TopL + 1) * CHH));
  End
  Else If Wins[W].Kind = WK_RUN Then
  Begin
    X := X1 + 40;
    Y := Y1 + 40;
  End
  Else
  Begin
    X := MinI(X2 - 1, MaxI(X1, TextX0(W) + (Wins[W].CX - Wins[W].LeftC) * CHW));
    Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (Wins[W].CY - Wins[W].TopL + 1) * CHH));
  End;
  ShowContext(X, CH - 1 - Y);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd(Acc('F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau, Alt+F3 fermer, F6 fen^xtre suivante, ') +
       Acc('Alt+0 liste des fen^xtres, Alt+X quitter. '));
  LAdd(Acc('F9 assembler, ^Echap arr^xter, Alt+F8 / Alt+F7 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+F9 ex^ecuter ou continuer, F7 pas ^a pas, F8 pas ^a pas principal, F4 jusqu''au curseur, ') +
       Acc('F5 point d''arr^xt, Ctrl+F2 r^einitialiser, ^Echap interrompre. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Ctrl+K commenter, Ctrl+U d^ecommenter, Tab/Maj+Tab indenter, Ins insertion/refrappe. '));
  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;


{ ==================================================================== }
{ Fichiers, processeur : commandes                                      }
{ ==================================================================== }

{ enregistrer W ; sans nom (ou aide) : Enregistrer sous (rend Faux, la
  commande en attente reprend apres) }
Function SaveDoc(W : LongInt) : Boolean;
Var D : String;
Begin
  SaveDoc := False;
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If (Wins[W].FileName = '') Or (Wins[W].Caption <> '') Then
  Begin
    Activate(W);
    If DirWritable(DlgDir) Then D := DlgDir Else D := WorkDir;
    If Wins[W].Caption <> '' Then D := D + 'TEXTE.TXT'
    Else D := D + 'SANSNOM' + IStr(Wins[W].Untitled) + CpuExt[Wins[W].Cpu];
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', D);
    Exit;
  End;
  If Not DirWritable(DirOf(Wins[W].FileName)) Then
  Begin
    Activate(W);
    ShowMsg(Acc('Le r^epertoire ') + DirOf(Wins[W].FileName) + Acc(' est en lecture seule (CD-ROM ?) : ') +
            Acc('choisissez un autre emplacement.'), 'Enregistrer', MB_OK Or MB_WARNING);
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', WorkDir + NameOf(Wins[W].FileName));
    Exit;
  End;
  If SaveFile(W, Wins[W].FileName) Then
  Begin
    StatusMsg := Acc('Enregistr^e : ') + Wins[W].FileName;
    Redraw;
    SaveDoc := True;
  End;
End;

{ ouvrir un source ou un projet (.M2P) ; un document vide sans nom et non

{ processeur d'un source qu'on vient d'ouvrir : ligne ASMDEV:, choix
  memorise (ASMDEV.INI), contenu, extension ; /CPU: pour le fichier de la
  ligne de commande }
Procedure AssignCpu(W : LongInt);
Var C, H, P : LongInt;
Begin
  H := 0;
  C := DetectCpu(W, ExtOf(Wins[W].FileName), H);
  If H <> 3 Then
  Begin
    P := ProcOf(Wins[W].FileName);
    If (P >= 0) And (P < NCPU) Then
    Begin
      C := P;
      H := 2;
    End;
  End;
  If ForceCpu >= 0 Then
  Begin
    C := ForceCpu;
    H := 5;
    ForceCpu := -1;
  End;
  Wins[W].Cpu := C;
  Wins[W].CpuHow := H;
  Wins[W].StValid := 0;
End;

{ changer le processeur du source W (menu Assembleur) }
Procedure SetCpu(W, C : LongInt);
Begin
  DefCpu := C;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then
  Begin
    Wins[W].Cpu := C;
    Wins[W].CpuHow := 4;
    Wins[W].StValid := 0;
    If Wins[W].FileName <> '' Then ProcSet(Wins[W].FileName, C);
    StatusMsg := Acc('Processeur : ') + CpuName(C) + ' - assembleur ' + CpuAsm[C] + Acc(' (m^emoris^e pour ce fichier)');
  End
  Else StatusMsg := Acc('Processeur des nouveaux sources : ') + CpuName(C);
  IniSave;
  MenuStates;
  Redraw;
End;

{ detecter de nouveau (sans le choix memorise) }
Procedure RedetectCpu(W : LongInt);
Var H : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  H := 0;
  Wins[W].Cpu := DetectCpu(W, ExtOf(Wins[W].FileName), H);
  Wins[W].CpuHow := H;
  Wins[W].StValid := 0;
  If Wins[W].FileName <> '' Then ProcSet(Wins[W].FileName, -1);
  IniSave;
  StatusMsg := Acc('Processeur d^etect^e : ') + CpuName(Wins[W].Cpu) + ' (' + HowName(H) + ')';
  MenuStates;
  Redraw;
End;

{ ecrire (ou remplacer) la ligne "; ASMDEV: id" en tete du source }
Procedure WriteCpuTag(W : LongInt);
Var K, C : LongInt; S : String;
Begin
  If (W < 0) Or Not CanEdit(W) Then Exit;
  C := Wins[W].Cpu;
  If C = CPU_ARM Then S := '@ ASMDEV: ' + CpuIds[C]
  Else If C = CPU_6809 Then S := '* ASMDEV: ' + CpuIds[C]
  Else S := '; ASMDEV: ' + CpuIds[C];
  UndoBegin(W, False);
  For K := 0 To MinI(19, Wins[W].NLines - 1) Do
    If CpuOfTag(GetLine(W, K)) >= 0 Then
    Begin
      SetLine(W, K, S);
      Wins[W].CpuHow := 3;
      StatusMsg := Acc('Ligne ASMDEV: mise ^a jour (ligne ') + IStr(K + 1) + ')';
      Redraw;
      Exit;
    End;
  If DocIns(W, 0, S) Then
  Begin
    Inc(Wins[W].CY);
    Wins[W].CpuHow := 3;
    StatusMsg := Acc('Ligne ASMDEV: ajout^ee en t^xte du source');
  End;
  Redraw;
End;

{ Fichier, Encodage (sources UTF-8) : l'encodage de l'enregistrement de W
  (le texte ne change pas ; le fichier est marque modifie) }
Procedure SetEnc(W, E : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Wins[W].ReadOnly Then
  Begin
    StatusMsg := Acc('Fen^xtre en lecture seule : encodage inchang^e.');
    RedrawStatus;
    Exit;
  End;
  If Wins[W].Enc = E Then Exit;
  Wins[W].Enc := E;
  Wins[W].Modified := True;
  Inc(EditSeq);
  StatusMsg := Acc('Encodage ^a l''enregistrement : ') + EncName(E) + ' (F2 : enregistrer)';
  Redraw;
End;

{ Fichier, Encodage, Rouvrir en UTF-8 / en page 850 : relire le fichier
  de W en forcant l'encodage F (EN_UTF8 ou EN_850) }
Procedure ReloadDoc(W, F : LongInt);
Var N : String; C, X, Y, T : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  N := Wins[W].FileName;
  If (N = '') Or (Wins[W].Caption <> '') Or Not FileExists(N) Then
  Begin
    ShowMsg(Acc('Ce document n''a pas de fichier ^a relire.'), 'Encodage', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].Modified Then
    If AskYesNo(DocTitle(W) + Acc(' a ^et^e modifi^e : les modifications seront perdues. Rouvrir quand m^xme ?'),
                'Encodage', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  X := Wins[W].CX; Y := Wins[W].CY; T := Wins[W].TopL;
  DocFree(W);
  C := MaxI(512, FileSizeOf(N) Div 20 + 256);
  ForceEnc := F;
  If Not DocInit(W, C) Then
  Begin
    ForceEnc := -1;
    ShowMsg(Acc('M^emoire insuffisante.'), PRODUCT, MB_OK Or MB_ERROR);
    CloseWinNow(W);
    Exit;
  End;
  If Not LoadFile(W, N) Then
  Begin
    UndoOff := True;
    If Wins[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
    UndoOff := False;
    ShowMsg(Acc('Lecture impossible : ') + N, PRODUCT, MB_OK Or MB_ERROR);
  End;
  ForceEnc := -1;
  Wins[W].CX := X; Wins[W].CY := Y; Wins[W].TopL := MinI(T, MaxI(0, Wins[W].NLines - 1));
  ClampCursor(W);
  Wins[W].SelOn := False;
  Wins[W].StValid := 0;
  Wins[W].Modified := False;
  If MatchW = W Then MatchW := -1;
  Inc(EditSeq);
  StatusMsg := NameOf(N) + Acc(' relu en ') + EncName(Wins[W].Enc);
  Redraw;
End;

{ ouvrir un source ; un document vide sans nom et non modifie laisse sa place }
Procedure OpenAny(N : String);
Var W : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  W := TopWin;
  If (NZ = 1) And (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].FileName = '') And (Wins[W].Caption = '') And
     Not Wins[W].Modified And (Wins[W].NLines <= 1) And (LineLen(W, 0) = 0) Then
  Begin
    If OpenDoc(N, False) >= 0 Then CloseWinNow(W);
  End
  Else If OpenDoc(N, False) >= 0 Then ;
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName = FullPath(N)) Then
  Begin
    StatusMsg := NameOf(Wins[W].FileName) + ' : ' + NStr(Wins[W].NLines) + ' lignes, ' + CpuName(Wins[W].Cpu) +
                 ' (' + HowName(Wins[W].CpuHow) + ')';
    If (DirOf(Wins[W].FileName) <> '') Then DlgDir := DirOf(Wins[W].FileName);
  End;
  MenuStates;
End;

{ Voir le listing du dernier assemblage }
Procedure ShowListing;
Var W, D : LongInt;
Begin
  If (LastLst = '') Or Not FileExists(LastLst) Then
  Begin
    ShowMsg(Acc('Aucun listing : assemblez d''abord (F9) avec %L dans la ligne de commande (Options).'), PRODUCT,
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  W := FindCaption('Listing ' + NameOf(LastLst));
  If W >= 0 Then CloseWinNow(W);
  W := NewFilledDoc(MaxI(512, FileSizeOf(LastLst) Div 20 + 256));
  If W < 0 Then Exit;
  If Not LoadFile(W, LastLst) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    Exit;
  End;
  Wins[W].Caption := 'Listing ' + NameOf(LastLst);
  Wins[W].ReadOnly := True;
  Wins[W].Modified := False;
  Wins[W].Cpu := LastCpu;
  D := 0;
  Activate(W);
  UpdateWinMenu;
  StatusMsg := 'Listing : ' + LastLst;
End;

Procedure Quit;
Begin
  If CompBusy Then
  Begin
    If AskYesNo(Acc('L''assembleur travaille encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    CompileAbort;
  End;
  SimTimerOff;
  IniSave;
  CloseCmd := CM_EXIT;
  If CloseAll Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
  CloseCmd := CM_CLOSE;
End;

{ ==================================================================== }
{ Commandes (menus, barre d'outils, touches)                            }
{ ==================================================================== }

Procedure EditCmd(Id : LongInt);
Var W : LongInt;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  Case Id Of
    CM_COPY :
      Begin
        CopySel(W);
        RedrawStatus;
        Exit;
      End;
    CM_SELALL :
      Begin
        SelectAll(W);
        Redraw;
        Exit;
      End;
    CM_MATCH :
      Begin
        GoMatch(W);
        Redraw;
        Exit;
      End;
  End;
  If Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  Case Id Of
    CM_UNDO :
      If Not UndoStep(W, False) Then StatusMsg := Acc('Rien ^a annuler')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_REDO :
      If Not UndoStep(W, True) Then StatusMsg := Acc('Rien ^a r^etablir')
      Else
      Begin
        ClampCursor(W);
        ShowCursor(W);
      End;
    CM_CUT : CutSel(W);
    CM_PASTE : Paste(W);
    CM_CLEAR : If Not DeleteSel(W) Then DeleteChar(W);
    CM_COMMENT : CommentBlock(W, True);
    CM_UNCOMMENT : CommentBlock(W, False);
    CM_INDENT : IndentBlock(W, 1);
    CM_UNINDENT : IndentBlock(W, -1);
  End;
  Redraw;
End;

{ Executer, pas a pas, jusqu'au curseur : assembler d'abord si le source
  a change depuis le dernier assemblage ; 80386 : session OS/2 }
Procedure RunCmd(Id : LongInt);
Var W : LongInt;
Begin
  W := SrcWin;
  If W < 0 Then
  Begin
    If SimLoaded Then
      Case Id Of
        CM_RUN : SimGo;
        CM_STEP : SimStepInto;
        CM_STEPOVER : SimStepOver;
      End;
    Exit;
  End;
  If CompBusy Then Exit;
  If NativeCpu(Wins[W].Cpu) Then
  Begin
    If NeedCompile(W) Then
    Begin
      PendRun := True; PendStep := False;
      If CompileStart Then ;
    End
    Else RunProgram;
    Exit;
  End;
  { le programme charge est-il celui du source actif, a jour ? }
  If NeedCompile(W) Or Not SimLoaded Or (SimFile <> LastOut) Or (SimCpu <> Wins[W].Cpu) Then
  Begin
    If Not NeedCompile(W) Then
    Begin
      PendRun := Id = CM_RUN; PendStep := Not PendRun;
      SimFromBuild;
      PendRun := False; PendStep := False;
      If Id = CM_TOCURSOR Then SimToCursor(W);
      Exit;
    End;
    PendRun := (Id = CM_RUN) Or (Id = CM_TOCURSOR);
    PendStep := Not PendRun;
    If Id = CM_TOCURSOR Then
    Begin
      PendRun := False; PendStep := True;
    End;
    If CompileStart Then ;
    Exit;
  End;
  Case Id Of
    CM_RUN : SimGo;
    CM_STEP : SimStepInto;
    CM_STEPOVER : SimStepOver;
    CM_TOCURSOR : SimToCursor(W);
  End;
End;

Procedure Command(Id : LongInt);
Var W, K : LongInt;
Begin
  W := ActEdit;
  Case Id Of
    CM_NEW : If NewDoc >= 0 Then ;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_SAVE : If SrcWin >= 0 Then If SaveDoc(SrcWin) Then ;
    CM_ENCUTF8 : SetEnc(SrcWin, EN_UTF8);
    CM_ENCBOM : SetEnc(SrcWin, EN_BOM);
    CM_ENC850 : SetEnc(SrcWin, EN_850);
    CM_REOPENU8 : ReloadDoc(SrcWin, EN_UTF8);
    CM_REOPEN850 : ReloadDoc(SrcWin, EN_850);
    CM_SAVEAS :
      If SrcWin >= 0 Then
      Begin
        K := SrcWin;
        If (Wins[K].FileName <> '') And (Wins[K].Caption = '') Then
          OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', Wins[K].FileName)
        Else
        Begin
          Wins[K].FileName := '';
          If SaveDoc(K) Then ;
        End;
      End;
    CM_SAVEALL :
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And (Wins[K].Caption = '') Then
          If Wins[K].FileName <> '' Then
          Begin
            If SaveFile(K, Wins[K].FileName) Then Redraw;
          End;
    CM_CLOSE : If TopWin >= 0 Then If CloseWin(TopWin) Then ;
    CM_EXIT : Quit;
    CM_UNDO, CM_REDO, CM_CUT, CM_COPY, CM_PASTE, CM_CLEAR, CM_SELALL, CM_COMMENT, CM_UNCOMMENT,
    CM_INDENT, CM_UNINDENT, CM_MATCH : EditCmd(Id);
    CM_FIND : ShowFind(False);
    CM_REPLACE : ShowFind(True);
    CM_FINDNEXT :
      If FindText = '' Then ShowFind(False)
      Else If SrcWin >= 0 Then
      Begin
        Activate(SrcWin);
        If FindAgain(SrcWin) Then ;
      End;
    CM_GOTO :
      If SrcWin >= 0 Then
        OpenInput(DM_GOTO, Acc('Aller ^a la ligne'), Acc('Ligne (1 ^a ') + IStr(Wins[SrcWin].NLines) +
                  Acc(') ou ligne,colonne :'), IStr(Wins[SrcWin].CY + 1));
    CM_VMSG : ShowMessages;
    CM_VTOOL, CM_VSTATUS, CM_VLINES :
      Begin
        If Id = CM_VTOOL Then ShowTool := Not ShowTool
        Else If Id = CM_VSTATUS Then ShowStatus := Not ShowStatus
        Else ShowLines := Not ShowLines;
        For K := 0 To MAXWIN - 1 Do
          If Wins[K].Used Then
          Begin
            If Wins[K].Y + Wins[K].H > AreaH Then Wins[K].H := MaxI(80, AreaH - Wins[K].Y);
            If Wins[K].Kind = WK_EDIT Then ShowCursor(K);
          End;
        IniSave;
        Redraw;
      End;
    CM_OPTIONS : ShowOptions;
    CM_PARAMS : OpenInput(DM_PARAMS, Acc('Param^gtres d''ex^ecution (80386)'), Acc('Param^gtres du programme :'), RunParams);
    CM_EXAMPLES : ExamplesDlg;
    CM_COMPILE :
      Begin
        PendRun := False; PendStep := False;
        If CompileStart Then ;
      End;
    CM_RUN, CM_STEP, CM_STEPOVER, CM_TOCURSOR : RunCmd(Id);
    CM_STOP : If CompBusy Then CompileAbort Else SimPause;
    CM_SIMSTOP : SimPause;
    CM_RESET : SimReset;
    CM_BREAK : ToggleBreakLine(SrcWin);
    CM_BREAKADDR : OpenInput(DM_BRKADDR, Acc('Point d''arr^xt ^a l''adresse'), Acc('Adresse ($1234, 1234h, 0x1234) :'),
                             '$' + HA(SimPC));
    CM_CLRBREAK :
      Begin
        NBrk := 0;
        StatusMsg := Acc('Points d''arr^xt effac^es');
        Redraw;
      End;
    CM_MEMADDR : OpenInput(DM_MEMADDR, Acc('M^emoire'), Acc('Montrer la m^emoire ^a partir de l''adresse :'),
                           '$' + HA(MemView));
    CM_VRUN : ShowRunWin;
    CM_RUNATARI : RunAtari;
    CM_LISTING : ShowListing;
    CM_CPUAUTO : RedetectCpu(SrcWin);
    CM_CPUTAG : WriteCpuTag(SrcWin);
    CM_NEXTERR : NextDiag(1);
    CM_PREVERR : NextDiag(-1);
    CM_INFO : ShowInfo;
    CM_CASCADE : Cascade;
    CM_TILE : Tile;
    CM_NEXT : NextWin;
    CM_WINLIST : WinListDlg;
    CM_CLOSEALL :
      Begin
        CloseCmd := CM_CLOSEALL;
        If CloseAll Then ;
        CloseCmd := CM_CLOSE;
      End;
    CM_HELP : ShowTextWin('Aide d''Assembler Developer', 'AIDE');
    CM_KEYS : ShowKeys;
    CM_HELPCPU : ShowTextWin('Processeurs et assembleurs', 'PROC');
    CM_HELPIO : ShowTextWin(Acc('Entr^ees-sorties des simulateurs'), 'ES');
    CM_PAUSE :
      Begin
        OptPause := Not OptPause;
        IniSave;
        If OptPause Then StatusMsg := Acc('Pause ^a la fin d''un programme 80386 ou 8086 : oui')
        Else StatusMsg := Acc('Pause ^a la fin d''un programme 80386 ou 8086 : non');
        RedrawStatus;
      End;
    CM_ABOUT : ShowAbout;
    CM_MSGGO : MsgGo(MsgSel);
    CM_MSGCLR :
      Begin
        MsgClear;
        Redraw;
      End;
    CM_MSGCOPY :
      If (MsgSel >= 0) And (MsgSel < MsgCount) Then
      Begin
        ClipN := 0;
        For K := 1 To Length(MsgText[MsgSel]) Do ClipPut(Ord(MsgText[MsgSel][K]));
        ClipBuf[ClipN] := 0;
        If WinOpenClipbrd(Hab) <> 0 Then
        Begin
          Dummy := WinEmptyClipbrd(Hab);
          Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
          Dummy := WinCloseClipbrd(Hab);
        End;
      End;
  Else
    If (Id >= CM_CPU0) And (Id < CM_CPU0 + NCPU) Then SetCpu(SrcWin, Id - CM_CPU0)
    Else If (Id >= CM_TPL0) And (Id < CM_TPL0 + NCPU) Then NewFromTpl(Id - CM_TPL0 + 1)
    Else If (Id >= CM_REC0) And (Id < CM_REC0 + MAXREC) Then
    Begin
      K := Id - CM_REC0 + 1;
      If (Recent[K] <> '') And FileExists(Recent[K]) Then OpenAny(Recent[K])
      Else If Recent[K] <> '' Then
      Begin
        ShowMsg(Acc('Fichier introuvable : ') + Recent[K], PRODUCT, MB_OK Or MB_WARNING);
        For W := K To MAXREC - 1 Do Recent[W] := Recent[W + 1];
        Recent[MAXREC] := '';
        BuildRecentMenu;
      End;
    End
    Else If (Id >= CM_WIN0) And (Id < CM_WIN0 + MAXWIN) Then
    Begin
      If Wins[Id - CM_WIN0].Used Then Activate(Id - CM_WIN0);
    End;
  End;
  MenuStates;
  UpdateWinMenu;
  { apres un menu, le clavier revient a l'editeur (sauf boite ouverte) }
  If (DlgFr = 0) And (InfoFr = 0) And (AboutFr = 0) And (OptFr = 0) And (FindFr = 0) And
     (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;


{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Function HitWin(X, Y : LongInt) : LongInt;
Var K, W, Wx, Wy, Wd, Ht : LongInt;
Begin
  HitWin := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Geo(W, Wx, Wy, Wd, Ht);
    If (X >= Wx) And (X < Wx + Wd) And (Y >= Wy) And (Y < Wy + Ht) Then
    Begin
      HitWin := W;
      Exit;
    End;
  End;
End;

{ position du texte (colonne, ligne) sous le point (X, Y) }
Procedure TextPos(W, X, Y : LongInt; Var C, L : LongInt);
Var X1, Y1, X2, Y2, X0 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  X0 := TextX0(W);
  If X < X0 Then C := Wins[W].LeftC
  Else C := Wins[W].LeftC + (X - X0 + CHW Div 2) Div CHW;
  If Y < Y1 Then L := Wins[W].TopL - 1
  Else L := Wins[W].TopL + (Y - Y1) Div CHH;
  If C < 0 Then C := 0;
  If C > MAXLEN Then C := MAXLEN;
  If L >= ContentLines(W) Then L := ContentLines(W) - 1;
  If L < 0 Then L := 0;
End;

Procedure ThumbDrag(W, Pos : LongInt; Vert : Boolean);
Var X1, Y1, X2, Y2, L, TP, TS, Total, Vis, NewP : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If Vert Then
  Begin
    L := Y2 - Y1 - 2 * SBW; Total := ContentLines(W); Vis := Rows(W);
    ThumbOf(L, Total, Vis, Wins[W].TopL, TP, TS);
    NewP := Pos - Y1 - SBW - DragDY;
  End
  Else
  Begin
    L := X2 - X1 - 2 * SBW; Total := MAXLEN + 1; Vis := Cols(W);
    ThumbOf(L, Total, Vis, Wins[W].LeftC, TP, TS);
    NewP := Pos - X1 - SBW - DragDX;
  End;
  If L - TS <= 0 Then Exit;
  NewP := (NewP * (Total - Vis) + (L - TS) Div 2) Div (L - TS);
  If NewP > Total - Vis Then NewP := Total - Vis;
  If NewP < 0 Then NewP := 0;
  If Vert Then Wins[W].TopL := NewP Else Wins[W].LeftC := NewP;
  RedrawText(W);
End;

Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
Var W, Wx, Wy, Wd, Ht, B, X1, Y1, X2, Y2, L, TP, TS, C, Ln0 : LongInt;
Begin
  { barre d'outils }
  If ShowTool And (Y < WorkTop) Then
  Begin
    L := TbHit(X, Y);
    If L >= 0 Then Command(TbCmd[L]);
    Exit;
  End;
  If Y >= WorkH Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
  End;
  Geo(W, Wx, Wy, Wd, Ht);
  TextArea(W, X1, Y1, X2, Y2);
  B := TTLH - 4;
  { barre de titre : fermer (gauche), agrandir (droite), deplacer }
  If (Y >= Wy + BRD) And (Y < Wy + BRD + TTLH) Then
  Begin
    If (X >= Wx + BRD + 2) And (X < Wx + BRD + 2 + B) Then
    Begin
      If CloseWin(W) Then ;
      Exit;
    End;
    If ((X >= Wx + Wd - BRD - 2 - B) And (X < Wx + Wd - BRD - 2)) Or Dbl Then
    Begin
      ToggleMax(W);
      Exit;
    End;
    If Not Wins[W].Max Then
    Begin
      Drag := DG_MOVE; DragWin := W; DragDX := X - Wx; DragDY := Y - Wy;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  { coin bas droit ou bords : taille }
  If Not Wins[W].Max And (((X >= X2) And (Y >= Y2)) Or
     (((X >= Wx + Wd - BRD) Or (X >= X2)) And ((Y >= Wy + Ht - BRD) Or (Y >= Y2)))) Then
  Begin
    Drag := DG_SIZE; DragWin := W; DragDX := Wx + Wd - X; DragDY := Wy + Ht - Y;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  { barre de defilement verticale }
  If (X >= X2) And (X < X2 + SBW) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Y < Y1 + SBW Then ScrollBy(W, -1, 0)
    Else If Y >= Y2 - SBW Then ScrollBy(W, 1, 0)
    Else
    Begin
      L := Y2 - Y1 - 2 * SBW;
      ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
      If Y < Y1 + SBW + TP Then ScrollBy(W, -Rows(W), 0)
      Else If Y >= Y1 + SBW + TP + TS Then ScrollBy(W, Rows(W), 0)
      Else
      Begin
        Drag := DG_VTHUMB; DragWin := W; DragDY := Y - (Y1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { barre horizontale }
  If (Y >= Y2) And (Y < Y2 + SBW) And (X >= X1) And (X < X2) Then
  Begin
    If X < X1 + SBW Then ScrollBy(W, 0, -1)
    Else If X >= X2 - SBW Then ScrollBy(W, 0, 1)
    Else
    Begin
      L := X2 - X1 - 2 * SBW;
      ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
      If X < X1 + SBW + TP Then ScrollBy(W, 0, -Cols(W))
      Else If X >= X1 + SBW + TP + TS Then ScrollBy(W, 0, Cols(W))
      Else
      Begin
        Drag := DG_HTHUMB; DragWin := W; DragDX := X - (X1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { texte }
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Wins[W].Kind = WK_RUN Then
    Begin
      Redraw;
      Exit;
    End;
    TextPos(W, X, Y, C, Ln0);
    { clic dans les numeros de ligne : point d'arret }
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (GutW(W) > 0) And (X < X1 + GutW(W)) And
       (Ln0 < Wins[W].NLines) Then
    Begin
      Wins[W].CY := Ln0; Wins[W].CX := 0;
      Wins[W].SelOn := False;
      ToggleBreakLine(W);
      Exit;
    End;
    If Wins[W].Kind = WK_MSG Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < MsgCount Then MsgSel := Ln0;
      If Dbl Then MsgGo(MsgSel) Else Redraw;
      Exit;
    End;
    If Dbl Then
    Begin
      Wins[W].CX := C; Wins[W].CY := Ln0;
      SelectWord(W);
      Redraw;
      Exit;
    End;
    CurTo(W, C, Ln0, (Kc And KC_SHIFT) <> 0);
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := C; Wins[W].SAY := Ln0;
    End;
    Drag := DG_SEL; DragWin := W;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Redraw;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var W, NX, NY, C, L, X1, Y1, X2, Y2, P, K : LongInt;
Begin
  W := DragWin;
  If (Drag = DG_NONE) Or (W < 0) Or Not Wins[W].Used Then
  Begin
    { aide des boutons de la barre d'outils dans la barre d'etat }
    If ShowTool And (Y < WorkTop) Then K := TbHit(X, Y) Else K := -1;
    If K <> TbHot Then
    Begin
      { le message en place (bilan de compilation...) revient quand le
        pointeur quitte la barre d'outils }
      If TbHot < 0 Then TbSaved := StatusMsg
      Else If StatusMsg <> TbHint(TbHot) Then TbSaved := StatusMsg;
      TbHot := K;
      If K >= 0 Then StatusMsg := TbHint(K) Else StatusMsg := TbSaved;
      RedrawStatus;
    End;
    { forme du pointeur ; pendant la compilation : sablier sur l'EDI seulement }
    W := HitWin(X, Y);
    P := SPTR_ARROW;
    If (W >= 0) And (Y >= WorkTop) And (Y < WorkH) Then
    Begin
      TextArea(W, X1, Y1, X2, Y2);
      If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
    End;
    If CompBusy And (P = SPTR_ARROW) Then P := SPTR_WAIT;
    Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, P, 0));
    Exit;
  End;
  Case Drag Of
    DG_MOVE :
      Begin
        NX := X - DragDX; NY := Y - DragDY - WorkTop;
        If NY < 0 Then NY := 0;
        If NY > AreaH - TTLH Then NY := AreaH - TTLH;
        If NX > CW - 40 Then NX := CW - 40;
        If NX < 40 - Wins[W].W Then NX := 40 - Wins[W].W;
        If (NX <> Wins[W].X) Or (NY <> Wins[W].Y) Then
        Begin
          Wins[W].X := NX; Wins[W].Y := NY;
          Redraw;
        End;
      End;
    DG_SIZE :
      Begin
        NX := MaxI(160, X + DragDX - Wins[W].X);
        NY := MaxI(TTLH + 2 * BRD + 3 * SBW + CHH, Y + DragDY - Wins[W].Y - WorkTop);
        If (NX <> Wins[W].W) Or (NY <> Wins[W].H) Then
        Begin
          Wins[W].W := NX; Wins[W].H := NY;
          Redraw;
        End;
      End;
    DG_VTHUMB : ThumbDrag(W, Y, True);
    DG_HTHUMB : ThumbDrag(W, X, False);
    DG_SEL :
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        If Y >= Y2 Then ScrollBy(W, 1, 0);
        If (Y < Y1) And (Wins[W].TopL > 0) Then ScrollBy(W, -1, 0);
        TextPos(W, X, MinI(Y, Y2 - 1), C, L);
        If (C <> Wins[W].CX) Or (L <> Wins[W].CY) Then
        Begin
          Wins[W].CX := C; Wins[W].CY := L;
          ShowCursor(W);
          RedrawText(W);
        End;
      End;
  End;
End;

Procedure ButtonUp;
Begin
  If Drag <> DG_NONE Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If (Drag = DG_SEL) And (DragWin >= 0) Then
    If Not HasSel(DragWin) Then Wins[DragWin].SelOn := False;
  Drag := DG_NONE;
  DragWin := -1;
End;

{ bouton 2 : menu contextuel (le curseur va au point s'il est hors de la
  selection) }
Procedure Button2(X, Y, PmX, PmY : LongInt);
Var W, C, L, X1, Y1, X2, Y2 : LongInt;
Begin
  If Y < WorkTop Then Exit;
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then
  Begin
    Activate(W);
    UpdateWinMenu;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Wins[W].Kind <> WK_RUN Then
    Begin
      TextPos(W, X, Y, C, L);
      If Wins[W].Kind = WK_MSG Then
      Begin
        If L < MsgCount Then MsgSel := L;
      End
      Else If Not InSel(W, L, C) Then CurTo(W, C, L, False);
    End;
    Redraw;
  End;
  ShowContext(PmX, PmY);
End;

{ ==================================================================== }

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyEdit(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Sh, Ct : Boolean; L, L1, C1, L2, C2 : LongInt; S : String;
Begin
  KeyEdit := True;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT :
        Begin
          If Ct Then WordLeft(W, Sh)
          Else If Wins[W].CX > 0 Then CurTo(W, Wins[W].CX - 1, Wins[W].CY, Sh)
          Else If Wins[W].CY > 0 Then CurTo(W, LineLen(W, Wins[W].CY - 1), Wins[W].CY - 1, Sh)
          Else CurTo(W, 0, 0, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Ct Then WordRight(W, Sh) Else CurTo(W, Wins[W].CX + 1, Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_UP :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, -1, 0);
            If Wins[W].CY >= Wins[W].TopL + Rows(W) Then Wins[W].CY := Wins[W].TopL + Rows(W) - 1;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY - 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_DOWN :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, 1, 0);
            If Wins[W].CY < Wins[W].TopL Then Wins[W].CY := Wins[W].TopL;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY + 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_HOME :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            { premier caractere non blanc, puis colonne 1 }
            L := 0;
            S := GetLine(W, Wins[W].CY);
            While (L < Length(S)) And (S[L + 1] = ' ') Do Inc(L);
            If Wins[W].CX = L Then L := 0;
            CurTo(W, L, Wins[W].CY, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_END :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else CurTo(W, LineLen(W, Wins[W].CY), Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_PAGEUP :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            ScrollBy(W, -Rows(W) + 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY - Rows(W) + 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else
          Begin
            ScrollBy(W, Rows(W) - 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY + Rows(W) - 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_INSERT :
        Begin
          If Sh Then EditCmd(CM_PASTE)
          Else If Ct Then EditCmd(CM_COPY)
          Else
          Begin
            InsMode := Not InsMode;
            RedrawStatus;
          End;
          Exit;
        End;
      VK_DELETE :
        Begin
          If Sh Then EditCmd(CM_CUT)
          Else If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            DeleteChar(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            BackSpace(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            NewLine(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_TAB :
        If Not Ct And Not ((Fl And KC_ALT) <> 0) Then
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            SelRange(W, L1, C1, L2, C2);
            If HasSel(W) And (L2 > L1) Then IndentBlock(W, 1) Else TabKey(W);
            Redraw;
          End;
          Exit;
        End;
      VK_BACKTAB :
        Begin
          If CanEdit(W) Then
          Begin
            UndoBegin(W, False);
            IndentBlock(W, -1);
            Redraw;
          End;
          Exit;
        End;
    End;
  { caracteres }
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    If CanEdit(W) Then
    Begin
      UndoBegin(W, True);
      TypeChar(W, Chr(KCh));
      Wins[W].UTypeLine := Wins[W].CY;
      RedrawText(W);
    End;
    Exit;
  End;
  KeyEdit := False;
End;

Function KeyMsgWin(Fl, Vk : LongInt) : Boolean;
Begin
  KeyMsgWin := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_UP : If MsgSel > 0 Then Dec(MsgSel);
      VK_DOWN : If MsgSel < MsgCount - 1 Then Inc(MsgSel);
      VK_HOME : If MsgCount > 0 Then MsgSel := 0;
      VK_END : MsgSel := MsgCount - 1;
      VK_PAGEUP : If MsgCount > 0 Then MsgSel := MaxI(0, MsgSel - Rows(MsgWin) + 1);
      VK_PAGEDOWN : MsgSel := MinI(MsgCount - 1, MsgSel + Rows(MsgWin) - 1);
      VK_ENTER, VK_NEWLINE :
        Begin
          MsgGo(MsgSel);
          Exit;
        End;
    Else
      Begin
        KeyMsgWin := False;
        Exit;
      End;
    End
  Else
  Begin
    KeyMsgWin := False;
    Exit;
  End;
  MsgScroll;
  Redraw;
End;

{ fenetre Execution : les caracteres tapes vont au programme simule ;
  fleches : defilement de la console, Pg.prec/Pg.suiv : memoire }
Function KeyRun(Fl, Vk, KCh : LongInt) : Boolean;
Begin
  KeyRun := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_UP : If ConTop < ConN Then Inc(ConTop);
      VK_DOWN : If ConTop > 0 Then Dec(ConTop);
      VK_PAGEUP : MemView := MaxI(0, MemView - 32);
      VK_PAGEDOWN : MemView := MinI(SIMMEM - 32, MemView + 32);
      VK_HOME : MemView := SimPC And Not 15;
      VK_END : ConTop := 0;
      VK_ENTER, VK_NEWLINE : SimKey(13);
      VK_BACKSPACE : SimKey(8);
      VK_ESC : SimKey(27);
    Else
      Begin
        If (Fl And KC_CHAR) = 0 Then KeyRun := False;
      End;
    End;
    If (Vk = VK_UP) Or (Vk = VK_DOWN) Or (Vk = VK_PAGEUP) Or (Vk = VK_PAGEDOWN) Or (Vk = VK_HOME) Or (Vk = VK_END) Then
    Begin
      RunRedraw;
      Exit;
    End;
    If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_BACKSPACE) Or (Vk = VK_ESC) Then Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) And (KCh >= 32) And (KCh < 256) Then
  Begin
    SimKey(KCh);
    KeyRun := True;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) = 0 Then KeyRun := False;
End;

{ touches de l'EDI ; Faux : a traiter par l'editeur ou par PM }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C, W : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_HELP); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Al Then Begin Command(CM_CLOSE); Exit; End;
    If Vk = VK_F1 + 2 Then Begin Command(CM_FINDNEXT); Exit; End;
    If Vk = VK_F1 + 5 Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 1) And Ct Then Begin Command(CM_RESET); Exit; End;
    If (Vk = VK_F1 + 3) And Not Al Then Begin Command(CM_TOCURSOR); Exit; End;
    If (Vk = VK_F1 + 4) And Not Al Then Begin Command(CM_BREAK); Exit; End;
    If (Vk = VK_F1 + 6) And Al Then Begin Command(CM_PREVERR); Exit; End;
    If (Vk = VK_F1 + 7) And Al Then Begin Command(CM_NEXTERR); Exit; End;
    If (Vk = VK_F1 + 6) And Not Al Then Begin Command(CM_STEP); Exit; End;
    If (Vk = VK_F1 + 7) And Not Al Then Begin Command(CM_STEPOVER); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_RUN); Exit; End;
    If Vk = VK_F1 + 8 Then Begin Command(CM_COMPILE); Exit; End;
    If (Vk = VK_F1 + 9) And Sh Then Begin ContextAtCursor; Exit; End;
    If Vk = VK_ESC Then
    Begin
      If CompBusy Then CompileAbort
      Else If SimState = SS_RUN Then SimPause
      Else
      Begin
        W := ActEdit;
        If (W >= 0) And Wins[W].SelOn Then
        Begin
          Wins[W].SelOn := False;
          Redraw;
        End;
      End;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If Al And Not Ct Then
    Begin
      If C = Ord('X') Then Begin Command(CM_EXIT); Exit; End;
      If KCh = Ord('0') Then Begin Command(CM_WINLIST); Exit; End;
    End;
    If Ct And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEW); Exit; End;
        'O' : Begin Command(CM_OPEN); Exit; End;
        'S' : Begin Command(CM_SAVE); Exit; End;
        'F' : Begin Command(CM_FIND); Exit; End;
        'H' : Begin Command(CM_REPLACE); Exit; End;
        'G' : Begin Command(CM_GOTO); Exit; End;
        'A' : Begin Command(CM_SELALL); Exit; End;
        'C' : Begin Command(CM_COPY); Exit; End;
        'X' : Begin Command(CM_CUT); Exit; End;
        'V' : Begin Command(CM_PASTE); Exit; End;
        'Z' : Begin Command(CM_UNDO); Exit; End;
        'Y' : Begin Command(CM_REDO); Exit; End;
        'K' : Begin Command(CM_COMMENT); Exit; End;
        'U' : Begin Command(CM_UNCOMMENT); Exit; End;
        'B' : Begin Command(CM_MATCH); Exit; End;
      End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W : LongInt; Busy : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_INITMENU :
      Begin
        { coches a jour avant d'ouvrir un menu (Encodage : le source actif) }
        MenuStates;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_TIMER :
      If (Mp1 And $FFFF) = 7 Then
      Begin
        Busy := CompBusy;
        CompilePoll;
        If Busy And Not CompBusy Then MenuStates;
      End
      Else If (Mp1 And $FFFF) = 8 Then RunPoll
      Else If (Mp1 And $FFFF) = 9 Then
      Begin
        If InModal = 0 Then SimTick;
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        { un clic dans la zone client rend aussi la fenetre principale active
          (titre bleu, clavier) : apres STARTUP.CMD ou un menu ferme par Echap }
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), False);
        MainProc := 1;
      End;
    WM_REACTIVATE :
      Begin
        { aucune boite d'ASMDEV ouverte : la fenetre principale est active
          et son titre est redessine ; pas pendant l'execution d'un
          programme (Ctrl+F9 apres une compilation : la boite de progression
          fermee posterait ce message apres l'ouverture de la fenetre du
          programme, qui passerait derriere l'EDI) }
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (InfoFr = 0) And (AboutFr = 0) And
           (InModal = 0) And (RunSes < 0) Then
        Begin
          If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
          Dummy := WinInvalidateRect(Frame, 0, 0);
        End;
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), True);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        W := TopWin;
        { Echap dans la fenetre Execution pendant une lecture : au programme }
        If (W >= 0) And (Wins[W].Kind = WK_RUN) And (SimState = SS_INPUT) And ((Fl And KC_VIRTUALKEY) <> 0) And
           (Vk = VK_ESC) Then
        Begin
          SimKey(27);
          MainProc := 1;
          Exit;
        End;
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        If (W >= 0) And (Wins[W].Kind = WK_RUN) Then
        Begin
          If KeyRun(Fl, Vk, KCh) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        If (W >= 0) And (Wins[W].Kind = WK_MSG) Then
        Begin
          If KeyMsgWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If W >= 0 Then
          If KeyEdit(W, Fl, Vk, KCh) Then
          Begin
            If (StatusMsg <> '') And (TbHot < 0) Then
            Begin
              StatusMsg := '';
              RedrawStatus;
            End;
            MainProc := 1;
            Exit;
          End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;


{ ==================================================================== }
{ /TEST : essais internes sans fenetre (resultats sur COM1)             }
{ ==================================================================== }

Var TNb, TBad : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Detail : String);
Begin
  Inc(TNb);
  If Ok Then Log('OK    ' + Name)
  Else
  Begin
    Inc(TBad);
    Log('ECHEC ' + Name + ' : ' + Detail);
  End;
End;

{ classes des caracteres d'une ligne coloree (processeur LexCpu) :
  . texte, m mnemonique, r registre, d directive, s chaine, n nombre,
  c commentaire, l etiquette }
Function ColClassSt(S : String; St : LongInt) : String;
Var K : LongInt; R : String;
Begin
  Dummy := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    If Col[K] = C_KW Then R := R + 'm'
    Else If Col[K] = C_TYPE Then R := R + 'r'
    Else If Col[K] = C_ATTR Then R := R + 'd'
    Else If Col[K] = C_STR Then R := R + 's'
    Else If Col[K] = C_NUM Then R := R + 'n'
    Else If Col[K] = C_CMT Then R := R + 'c'
    Else If Col[K] = C_LBL Then R := R + 'l'
    Else R := R + '.';
  ColClassSt := R;
End;

Procedure TColSt(S : String; St : LongInt; Exp : String);
Var R : String;
Begin
  R := ColClassSt(S, St);
  TCheck('couleur ' + CpuIds[LexCpu] + ' [' + S + ']', R = Exp, 'obtenu ' + R + ', attendu ' + Exp);
End;

Procedure TCol(S : String; Exp : String);
Begin
  TColSt(S, ST_NORMAL, Exp);
End;

Procedure TDiag(S : String; EKind : LongInt; EFile : String; ELn, ECl : LongInt; ECode : String);
Var Fi, Cd, Tx : String; Ln, Cl, K : LongInt;
Begin
  K := ParseDiag(S, Fi, Ln, Cl, Cd, Tx);
  TCheck('diagnostic [' + Copy(S, 1, 50) + ']', (K = EKind) And (Fi = EFile) And (Ln = ELn) And (Cl = ECl) And (Cd = ECode),
         'genre ' + IStr(K) + ' fichier ' + Fi + ' (' + IStr(Ln) + ',' + IStr(Cl) + ') code ' + Cd);
End;

Function DocText(W : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + GetLine(W, K);
  End;
  DocText := S;
End;

{ ajouter des lignes (separees par "|") a la fin du document W }
Procedure TAppend(W : LongInt; S : String);
Var P : LongInt; Line : String; Done : Boolean;
Begin
  UndoOff := True;
  Done := False;
  Repeat
    P := Pos('|', S);
    If P = 0 Then
    Begin
      Line := S; S := ''; Done := True;
    End
    Else
    Begin
      Line := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End;
    If DocIns(W, Wins[W].NLines, Line) Then ;
  Until Done;
  UndoOff := False;
  Wins[W].Modified := False;
  UndoMarkSaved(W);
End;

{ document de test : lignes separees par "|" }
Function TDoc(S : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(64);
  TDoc := W;
  If W >= 0 Then TAppend(W, S);
End;

{ taper un texte au curseur (une action par caractere, comme au clavier) }
Procedure TType(W : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    UndoBegin(W, True);
    TypeChar(W, S[K]);
    Wins[W].UTypeLine := Wins[W].CY;
  End;
End;

Procedure TEnter(W : LongInt);
Begin
  UndoBegin(W, False);
  NewLine(W);
End;


{ --- simulateurs : petits programmes en octets (Hex : octets en
  hexadecimal, sans espace) charges en Org et executes au plus Lim
  instructions ; rend la console (lignes separees par '/') --- }
Function TSim(Cpu, Org : LongInt; Hex : String; Lim : LongInt) : String;
Var K, A, V : LongInt; R : String;
Begin
  TSim := '';
  If Not SimAlloc Then Exit;
  SimClearMem;
  ConClear;
  InH := 0; InT := 0;
  A := Org;
  K := 1;
  While K < Length(Hex) Do
  Begin
    If HexVal(Copy(Hex, K, 2), V) Then MBw(A, V);
    Inc(A);
    K := K + 2;
  End;
  SimCpu := Cpu;
  SimLo := Org; SimHi := A - 1; SimSize := A - Org;
  SimEntry := Org;
  SimFile := 'TEST';
  SimLoaded := True;
  SimCoreInit;
  SimState := SS_RUN;
  SimSliceRun(Lim);
  If SimState = SS_RUN Then SimState := SS_PAUSE;
  R := '';
  For K := 0 To ConCount - 2 Do R := R + ConLine(K) + '/';
  TSim := R + ConCur;
End;

Procedure TSimCheck(Name : String; Cpu, Org : LongInt; Hex, Exp : String; ExpState : LongInt);
Var R : String;
Begin
  R := TSim(Cpu, Org, Hex, 20000);
  TCheck('simulateur ' + Name, (R = Exp) And (SimState = ExpState),
         'console [' + R + '], etat ' + IStr(SimState) + ' (' + SimMsg + '), PC=' + HA(SimPC) + ', ' + IStr(SimIns) + ' instr.');
End;

Procedure TDet(Name, Lines, Ext : String; ExpCpu, ExpHow : LongInt);
Var W, C, H : LongInt;
Begin
  W := TDoc(Lines);
  If W < 0 Then Exit;
  H := -1;
  C := DetectCpu(W, Ext, H);
  If C >= 0 Then
    TCheck('detection ' + Name, (C = ExpCpu) And ((ExpHow < 0) Or (H = ExpHow)),
           'obtenu ' + CpuIds[C] + ' (' + IStr(H) + '), attendu ' + CpuIds[ExpCpu] + ' (' + IStr(ExpHow) + ')')
  Else TCheck('detection ' + Name, False, 'aucun');
  CloseWinNow(W);
End;

Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ --- essais des sources UTF-8 (methode de C++ Developer) --- }
{ ecrire le fichier N, octets tels quels }
Procedure TWriteRaw(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Put := 0;
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ contenu d'un petit fichier (255 octets au plus ; '?NUL?' : illisible) }
Function TReadRaw(N : String) : String;
Var F : File; S : String; Got : LongInt;
Begin
  TReadRaw := '?NUL?';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  Got := 0;
  If FileSize(F) <= 255 Then
  Begin
    BlockRead(F, S[1], FileSize(F), Got);
    S[0] := Chr(Got);
    TReadRaw := S;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ les fichiers A et B sont-ils identiques, octet par octet ? }
Function TSameFile(A, B : String) : Boolean;
Var FA, FB : File; BA, BB : Array[0..4095] Of Byte; GA, GB, K : LongInt; Ok : Boolean;
Begin
  TSameFile := False;
  If (FileSizeOf(A) < 0) Or (FileSizeOf(A) <> FileSizeOf(B)) Then Exit;
  Assign(FA, A); Assign(FB, B);
  {$I-} Reset(FA, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Reset(FB, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(FA);
    Exit;
  End;
  Ok := True;
  Repeat
    GA := 0; GB := 0;
    BlockRead(FA, BA, SizeOf(BA), GA);
    BlockRead(FB, BB, SizeOf(BB), GB);
    If GA <> GB Then Ok := False
    Else
      For K := 0 To GA - 1 Do
        If BA[K] <> BB[K] Then Ok := False;
  Until Not Ok Or (GA <= 0);
  Close(FA); Close(FB);
  If IOResult <> 0 Then ;
  TSameFile := Ok;
End;

{ ouvrir N dans un document (sans fichiers recents ni fenetre active) }
Function TLoad(N : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(512);
  TLoad := W;
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    CloseWinNow(W);
    TLoad := -1;
    Exit;
  End;
  Wins[W].FileName := N;
End;


{ sources UTF-8 dans l'editeur : detection, conversion, aller-retour
  sans perte (fichiers ecrits dans le repertoire de travail), puis les
  fichiers de C:\U8 s'il existe (ouverts puis enregistres a l'identique) }
Procedure TestUtf8;
Var W, K, Ok, NF : LongInt; S, T, D, E : String; Fd : Boolean; Sr : SearchRec;
Begin
  S := 'd'#$C3#$A9'p';
  TCheck('UTF-8 : detection', U8Valid(LongInt(@S[1]), Length(S), Fd) And Fd, '');
  S := 'd'#130'p'#138;
  TCheck('UTF-8 : page 850 refusee', Not U8Valid(LongInt(@S[1]), Length(S), Fd), '');
  S := 'X := 1;';
  TCheck('UTF-8 : ASCII seul (pas de suite)', U8Valid(LongInt(@S[1]), Length(S), Fd) And Not Fd, '');
  S := #$C0#$80'.'#$ED#$A0#$80'.'#$F4#$90#$80#$80;
  TCheck('UTF-8 : forme trop longue, substitut, au-dela de 10FFFFh',
         (U8Seq(LongInt(@S[1]), 2, K) = 0) And (U8Seq(LongInt(@S[4]), 3, K) = 0) And
         (U8Seq(LongInt(@S[8]), 4, K) = 0) And (U8Seq(LongInt(@S[1]) + 2, 1, K) = 0), '');
  Ok := 0;
  For K := 128 To 255 Do
    If Utf8To850(Cp850ToU8(Chr(K))) <> Chr(K) Then Inc(Ok);
  TCheck('page 850 -> UTF-8 -> page 850 (128 caracteres)', Ok = 0, IStr(Ok));
  S := '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' 5 '#$E2#$82#$AC' '#$E2#$86#$92#9'x';
  K := RawUnits(LongInt(@S[1]), Length(S), True, T, Ok);
  D := ExpandTabs('// '#201#205#187' 5 E ?'#9'x');
  TCheck('UTF-8 -> page 850 : cadre, euro, fleche, tabulation', (T = D) And (Ok = 2) And
         (K = 14), T + ' ' + IStr(Ok) + ' ' + IStr(K));
  D := WorkDir + 'U8TEST.ASM';
  S := '; d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       '; '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       '        LD A,5        ; 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #$09'DB ''x''  '#10 + '        END'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = '; d'#$82'pendance '#$8A' '#$85' '#$87' '#$93, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = '; '#$C9#$CD#$BB' cadre') And
           (GetLine(W, 2) = '        LD A,5        ; 5 E ? total') And (GetLine(W, 3) = ExpandTabs(#$09'DB ''x''  ')), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.ASM';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { copie de travail pour l'assembleur : les memes octets }
    TCheck('copie de travail (WriteDocTo) : octets du source', WriteDocTo(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '        END     ; fin');
    S := Copy(S, 1, Length(S) - 12) + '        END     ; fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), TReadRaw(T));
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, '        ADD A,5        ; 5 E ? total');
    K := Pos('        LD A,5        ', S);
    S := Copy(S, 1, K - 1) + '        ADD' + Copy(S, K + 10, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    E := ExpandTabs(#$09'DB ''y''  ');
    SetLine(W, 3, E);
    K := Pos(#$09'DB ''x', S);
    S := Copy(S, 1, K + 4) + 'y' + Copy(S, K + 6, 255);
    TCheck('tabulation gardee dans une ligne modifiee', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { ligne effacee puis remise (Annuler) : reprise du fichier d'origine }
    D := GetLine(W, 2);
    DocDel(W, 2);
    If DocIns(W, 2, D) Then ;
    TCheck('ligne effacee puis remise : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { ligne effacee : perte annoncee (2 caracteres) }
    DocDel(W, 2);
    TCheck('ligne effacee : perte annoncee', SaveFile(W, T) And (SaveLost = 2) And (Pos('total', TReadRaw(T)) = 0),
           IStr(SaveLost));
    CloseWinNow(W);
  End;
  { forcer la page 850 : octets montres et reecrits tels quels }
  D := WorkDir + 'U8TEST.ASM';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.ASM';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = '; d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 16) = '; d'#$82'pendance '#$8A' '#$85), Copy(TReadRaw(T), 1, 16));
    CloseWinNow(W);
  End;
  { fichier en page 850 (CR LF, ^Z, sans fin de ligne finale) }
  S := 'd'#130'p'#13#10'x'#26'y';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('page 850 : pas pris pour de l''UTF-8', (Wins[W].Enc = EN_850) And (GetLine(W, 0) = 'd'#130'p') And
           (GetLine(W, 1) = 'xy') And Wins[W].NoFinalEol And (Wins[W].Eol = OE_CRLF), GetLine(W, 0));
    TCheck('page 850 : enregistre a l''identique', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { page 850 -> UTF-8 (le ^Z, qui ne s'affiche pas, est annonce perdu) }
    Wins[W].Enc := EN_UTF8;
    TCheck('page 850 -> UTF-8', SaveFile(W, T) And (TReadRaw(T) = 'd'#$C3#$A9'p'#13#10'xy') And (SaveLost = 1), TReadRaw(T));
    CloseWinNow(W);
  End;
  { marque d'ordre des octets (BOM) gardee }
  S := #$EF#$BB#$BF'a'#$C3#$A9#13#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('UTF-8 avec BOM', (Wins[W].Enc = EN_BOM) And (GetLine(W, 0) = 'a'#130) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { document vide : fichier vide }
  TWriteRaw(D, '');
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fichier vide', (Wins[W].NLines = 1) And SaveFile(W, T) And (FileSizeOf(T) = 0), IStr(FileSizeOf(T)));
    CloseWinNow(W);
  End;
  TErase(D); TErase(T);
  { les fichiers de C:\U8 (sources d'essai, gwbasic de corail...) :
    ouvrir puis enregistrer sans modification redonne le meme fichier }
  NF := 0;
  T := WorkDir + 'U8RT.TMP';
  FindFirst('C:\U8\*.*', AnyFile, Sr);
  While DosError = 0 Do
  Begin
    D := 'C:\U8\' + Sr.Name;
    If (Sr.Attr And Directory) = 0 Then W := TLoad(D) Else W := -1;
    If W >= 0 Then
    Begin
      Inc(NF);
      TCheck(Sr.Name + ' : ' + EncName(Wins[W].Enc) + ', ' + IStr(Wins[W].NLines) + ' lignes, ' + IStr(Wins[W].LosTot) +
             ' hors 850 : enregistre a l''identique', SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0), IStr(SaveLost));
      CloseWinNow(W);
    End;
    FindNext(Sr);
  End;
  TErase(T);
  If NF = 0 Then Log('(C:\U8 absent ou vide : essai de l''aller-retour des fichiers d''essai saute)');
End;

Procedure RunTests;
Var W, K, A, B : LongInt; S, T : String; F : Text; FB : File; BB : Array[0..3] Of Byte;
Begin
  Log(PRODUCT + ' ' + VERSION + ' /TEST');
  { 1. simulateurs }
  { Z80 : E='A' BDOS 2 ; A=3+4+'0' BDOS 2 ; JP 0 }
  TSimCheck('Z80 BDOS', CPU_Z80, $100, '1E410E02CD05003E03C604C6305F0E02CD0500C30000', 'A7', SS_HALT);
  { Z80 : DJNZ, PUSH/POP }
  TSimCheck('Z80 DJNZ', CPU_Z80, $100, '06031E2A0E02C5CD0500C110F5C30000', '***', SS_HALT);
  { Z80 : LD HL,msg ; boucle LD A,(HL) / OR A / JR Z / OUT (FFh),A / INC HL / JR ; RET }
  TSimCheck('Z80 OUT et RET', CPU_Z80, $100, '210D017EB72805D3FF2318F7C94F4B00', 'OK', SS_HALT);
  TSimCheck('8080 BDOS', CPU_8080, $100, '1E410E02CD05003E03C604C6305F0E02CD0500C30000', 'A7', SS_HALT);
  { 8080 : BDOS 9 (chaine finie par $) }
  TSimCheck('8080 BDOS 9', CPU_8080, $100, '110B01' + '0E09CD0500C30000' + '48454C4C4F24', 'HELLO', SS_HALT);
  { 6502 : chaine en $F001 puis BRK }
  TSimCheck('6502 chaine', CPU_6502, $200, 'A200BD0E02F0068D01F0E8D0F500' + '484900', 'HI', SS_HALT);
  { 6502 : mode decimal SED CLC LDA #$19 ADC #$28 -> $47 }
  T := TSim(CPU_6502, $200, 'F818A9196928' + '00', 100);
  TCheck('simulateur 6502 decimal', PA = $47, 'A=' + H2(PA));
  { 68000 : TRAP #15 tache 6 (caractere), MULU, tache 3 (nombre), tache 9 }
  TSimCheck('68000 TRAP #15', CPU_68K, $1000, '7006724B4E4F' + '72057407C2C270034E4F' + '70094E4F', 'K35', SS_HALT);
  { ARM : MUL, semihosting SYS_WRITEC et SYS_EXIT }
  T := TSim(CPU_ARM, $8000, '0620A0E30730A0E3920304E00300A0E3' + '08108FE2563412EF1800A0E3563412EF' + '5A000000', 100);
  TCheck('simulateur ARM semihosting', (T = 'Z') And (SimState = SS_HALT) And (AR[4] = 42),
         'console [' + T + '] etat ' + IStr(SimState) + ' (' + SimMsg + ') R4=' + IStr(AR[4]) + ' PC=' + HA(SimPC));
  { MSP430 : MOV.B #'M',&$00FF ; BIS #$10,SR ; JMP $ }
  TSimCheck('MSP430', CPU_430, $F800, 'F2404D00FF0032D0' + '1000' + 'FF3F', 'M', SS_HALT);
  { 6809 : OS9 I$Write (chemin 1, 2 octets) puis F$Exit }
  TSimCheck('6809 OS-9', CPU_6809, $1000, '8601308C0B108E0002103F8A5F103F06' + '4F4B', 'OK', SS_HALT);
  { Z8000 : LDB RL0,#'Q' ; OUTB 0FFh,RL0 ; HALT }
  TSimCheck('Z8000', CPU_Z8K, 0, 'C8513A8600FF7A00', 'Q', SS_HALT);
  { p-code : SLDC 'P' CXP 0,17 ; SLDC 6 SLDC 7 MPI CXP 0,13 ; SLDC 0 CSP 4 }
  TSimCheck('p-code', CPU_PCODE, 0, '50CD0011' + '06078FCD000D' + '009E04', 'P42', SS_HALT);
  { 8089 : MOVI GA,0FF00h ; MOVBI [GA],'Y' ; HLT }
  TSimCheck('8089', CPU_8089, 0, '113000FF' + '084C59' + '2048', 'Y', SS_HALT);
  { limite d'instructions : boucle sans fin (JR $) arretee }
  OptMaxIns := 500;
  T := TSim(CPU_Z80, $100, '18FE', 100000);
  TCheck('limite d''instructions', (SimState = SS_PAUSE) And (SimIns = 500), 'etat ' + IStr(SimState) + ' ' + IStr(SimIns));
  OptMaxIns := 1000000;
  { lecture au clavier : BDOS 1 attend une touche }
  T := TSim(CPU_Z80, $100, '0E01CD05005F0E02CD0500C30000', 100);
  TCheck('Z80 attend le clavier', SimState = SS_INPUT, 'etat ' + IStr(SimState));
  SimWasRun := True;
  SimKey(Ord('x'));
  SimSliceRun(100);
  TCheck('Z80 touche recue', (SimState = SS_HALT) And (Pos('xx', ConCur) > 0), 'etat ' + IStr(SimState) + ' [' + ConCur + ']');
  { pas a pas principal : CALL execute d'un coup }
  T := TSim(CPU_Z80, $100, 'CD0601' + '76' + '00' + '00' + '3E05C9', 1);
  SimState := SS_PAUSE;
  SimCoreInit;
  SimStepOver;
  While SimState = SS_RUN Do SimSliceRun(100);
  TCheck('pas a pas principal (CALL)', (SimPC = $103) And (ZA = 5), 'PC=' + HA(SimPC) + ' A=' + H2(ZA));
  { 2. chargeurs }
  S := WorkDir + 'ASMDEVTS.TMP';
  Assign(F, S);
  {$I-} Rewrite(F); {$I+}
  If IOResult = 0 Then
  Begin
    WriteLn(F, 'S00600004844521B');
    WriteLn(F, 'S1071000700A4E75B1');
    WriteLn(F, 'S9031000EC');
    Close(F);
    TCheck('chargeur S-records', LoadImage(S, CPU_68K, '') And (SimLo = $1000) And (MB($1000) = $70) And (MB($1003) = $75),
           SimFmt + ' ' + HA(SimLo) + ' ' + SimMsg);
    Rewrite(F);
    WriteLn(F, ':0200');
    WriteLn(F, 'A9');
    WriteLn(F, '41');
    WriteLn(F, '$0200');
    Close(F);
    TCheck('chargeur objet DEV-COOLS', LoadImage(S, CPU_6502, '') And (SimLo = $200) And (MB($201) = $41),
           SimFmt + ' ' + HA(SimLo) + ' ' + SimMsg);
    { objet abime (chiffres hexadecimaux manquants) : le .BIN a la place }
    Rewrite(F);
    WriteLn(F, ':');
    WriteLn(F, 'E');
    WriteLn(F, '$');
    Close(F);
    T := ChangeExt(S, '.BIN');
    Assign(FB, T);
    Rewrite(FB, 1);
    BB[0] := $A9; BB[1] := $41;
    BlockWrite(FB, BB, 2);
    Close(FB);
    TCheck('objet illisible -> binaire', LoadImage(S, CPU_6502, '') And (SimLo = $200) And (MB($200) = $A9) And
           (SimFmt = 'binaire (objet illisible)'), SimFmt + ' ' + HA(SimLo) + ' ' + SimMsg);
    Erase(FB);
    If IOResult <> 0 Then ;
    { module OS-9 (69HELLO.A69 assemble par OS9ASM, version Free Pascal) :
      charge en $2000, entree lue dans l'en-tete, I$WritLn puis F$Exit }
    T := '87CD0049000D1181610012010048656C6CEF308D000F108E00218601103F8C25015F103F06' +
         '426F6E6A6F757220646570756973204F532D39206574206C65203638303920210D7C52D5';
    Rewrite(FB, 1);
    K := 1;
    While K < Length(T) Do
    Begin
      If HexVal(Copy(T, K, 2), A) Then BB[0] := A;
      BlockWrite(FB, BB, 1);
      K := K + 2;
    End;
    Close(FB);
    TCheck('chargeur module OS-9', LoadImage(ChangeExt(S, '.BIN'), CPU_6809, '') And (SimEntry = $2012),
           SimFmt + ' ' + HA(SimEntry) + ' ' + SimMsg);
    ConClear;
    SimCpu := CPU_6809;
    SimCoreInit;
    SimState := SS_RUN;
    SimSliceRun(1000);
    TCheck('simulateur 6809 : module OS-9', (SimState = SS_HALT) And (ConLine(0) = 'Bonjour depuis OS-9 et le 6809 !'),
           'etat ' + IStr(SimState) + ' (' + SimMsg + ') [' + ConLine(0) + ']');
    Erase(FB);
    If IOResult <> 0 Then ;
    Rewrite(F);
    WriteLn(F, ':03010000C3000039');
    WriteLn(F, ':00000001FF');
    Close(F);
    TCheck('chargeur Intel HEX', LoadImage(S, CPU_Z80, '') And (SimLo = $100) And (MB($100) = $C3),
           SimFmt + ' ' + HA(SimLo) + ' ' + SimMsg);
    Erase(F);
    If IOResult <> 0 Then ;
  End;
  A := -1;
  TCheck('listing : adresse', LstAddr('   12  0105  3E 05      LD A,5', A) And (A = $105), IStr(A));
  TCheck('listing : sans adresse', Not LstAddr('   13                ; commentaire', A), IStr(A));
  { 3. detection du processeur }
  TDet('Z80', '  LD A,(HL)|  DJNZ BOUCLE|  LD (IX+2),B|  JR NZ,FIN', '', CPU_Z80, 1);
  TDet('8080', '  MVI A,5|  LXI H,TABLE|  MOV M,A|  JNZ BOUCLE', '', CPU_8080, 1);
  TDet('6502', '  LDA #$41|  STA $F001,X|  BNE BOUCLE|  INX', '', CPU_6502, 1);
  TDet('68000', '  MOVE.L D0,(A1)+|  LEA MSG(PC),A1|  TRAP #15|  DBRA D1,BOUCLE', '', CPU_68K, 1);
  TDet('ARM', '  mov r0, #1|  ldr r1, =msg|  svc #0x123456|  bne 1b', '', CPU_ARM, 1);
  TDet('MSP430', '  MOV.B @R15+,R12|  BIS #$0010,SR|  JMP $|  TST.B R12', '', CPU_430, 1);
  TDet('6809', '  LDD #$1234|  LEAX MSG,PCR|  OS9 I$WritLn|  LDY #5', '', CPU_6809, 1);
  TDet('Z8000', '  LDB RL0,@R1|  OUTB 0FFH,RL0|  DJNZ R2,ETOILE|  LD R1,#MSG', '', CPU_Z8K, 1);
  TDet('p-code', '  SLDC 30|  CXP 0,19|  CSP 4|  LSA 5,"ABCDE"', '', CPU_PCODE, 1);
  TDet('8089', '  MOVI GA,0FF00H|  MOVB [GA],GC|  JZ GC,FIN|  HLT', '', CPU_8089, 1);
  TDet('80386', '.386|.MODEL FLAT|  PUSH EAX|  CALL WriteFile|  MOV EAX,[EBX+4]', '.ASM', CPU_386, -1);
  TDet('80386 (directives en colonne 1, PUSH)', 'EXTERN GetStdHandle:PROC|.CODE|start:|  PUSH -11|  CALL GetStdHandle|  PUSH 0|  PUSH OFFSET ecrit|  PUSH EAX', '.ASM', CPU_386, -1);
  TDet('8086 (MASM, .MODEL SMALL)', '        .MODEL  SMALL|        .STACK  256|        .DATA|msg     DB      ''Bonjour$''|' +
       '        .CODE|start:  MOV     AX, @DATA|        MOV     DS, AX|        MOV     AH, 09h|        INT     21h', '.ASM', CPU_8086, 1);
  TDet('8086 (.COM, ORG 100h)', '        .MODEL  TINY|        .CODE|        ORG     100h|start:  MOV DX, OFFSET msg|' +
       '        MOV AH, 9|        INT 21h|        RET', '.ASM', CPU_8086, 1);
  TDet('8086 (SEGMENT, ASSUME)', 'CODE    SEGMENT|        ASSUME CS:CODE, DS:CODE|debut:  MOV AH, 2|        MOV DL, 41h|' +
       '        INT 21h|CODE    ENDS|        END debut', '.ASM', CPU_8086, 1);
  T := '';
  SplitChain(CMD_TINY86, S, T);
  TCheck('gabarit MASM & LINK', (S = 'MASM %S') And (T = 'LINK /TINY %N;'), S + ' | ' + T);
  SplitChain('MASM /EXE %S', S, T);
  TCheck('gabarit sans &', (S = 'MASM /EXE %S') And (T = ''), S + ' | ' + T);
  TCheck('modeles : un par processeur', TplCount = NCPU, IStr(TplCount));
  TDet('ARM (push {...})', '.text|.global _start|_start:|  push {r4, lr}|  pop {r4, pc}', '', CPU_ARM, 1);
  TDet('ligne ASMDEV:', '; ASMDEV: 6502|  LD A,(HL)|  DJNZ X', '.Z80', CPU_6502, 3);
  TDet('extension .Z8K', '; vide', '.Z8K', CPU_Z8K, 0);
  TDet('extension .PCA', '; vide', '.PCA', CPU_PCODE, 0);
  TCheck('identificateur /CPU:', (CpuOfId('Z80') = CPU_Z80) And (CpuOfId('68000') = CPU_68K) And (CpuOfId('ARM') = CPU_ARM) And
         (CpuOfId('386') = CPU_386) And (CpuOfId('8086') = CPU_8086) And (CpuOfId('MASM') = CPU_8086), IStr(CpuOfId('68000')));
  { 4. messages des assembleurs }
  TDiag('Z80HELLO.Z80(12) : erreur : instruction inconnue : LDX', MK_ERR, 'Z80HELLO.Z80', 12, 0, '');
  TDiag('68KHELLO.X68(14) : erreur : instruction ou directive inconnue: MOVX (colonne 5)', MK_ERR, '68KHELLO.X68', 14, 5, '');
  TDiag('386HELLO.ASM(7) : error A2008: syntax error', MK_ERR, '386HELLO.ASM', 7, 0, 'A2008');
  TDiag('386HELLO.ASM(9) : warning A4001: x', MK_WARN, '386HELLO.ASM', 9, 0, 'A4001');
  { MASM ecrit le numero sur 3 colonnes (A2  1) : fichier et ligne seulement }
  TDiag('HELLO.ASM(12) : error A2  1: Symbole non defini : MSGX', MK_ERR, 'HELLO.ASM', 12, 0, '');
  TDiag('69HELLO.A69(12): symbole non defini: MSG', MK_ERR, '69HELLO.A69', 12, 0, '');
  TDiag('A.S43(3) : avertissement : valeur tronquee', MK_WARN, 'A.S43', 3, 0, '');
  { 5. coloration }
  LexCpu := CPU_Z80;
  TCol('BOUCLE: LD A,(HL) ; c', 'lllllll.mm.r..rr..ccc');
  TCol('  DB ''A'',0FFh', '..dd.sss.nnnn');
  LexCpu := CPU_68K;
  TCol('* commentaire', 'ccccccccccccc');
  TCol('  MOVE.L #$FF,D0', '..mmmmmm..nnn.rr');
  LexCpu := CPU_ARM;
  TCol('  mov r0, #1 @ x', '..mmm.rr...n.ccc');
  LexCpu := CPU_6502;
  TCol('  LDA #%1010', '..mmm..nnnnn');
  { 6. edition : retrait de la colonne du mnemonique, commentaire }
  W := TDoc('        LD A,5');
  If W >= 0 Then
  Begin
    Wins[W].Cpu := CPU_Z80;
    Wins[W].CY := 0; Wins[W].CX := 14;
    TEnter(W);
    TCheck('retrait a la colonne du mnemonique', Wins[W].CX = 8, IStr(Wins[W].CX));
    Wins[W].SelOn := False;
    Wins[W].CY := 0; Wins[W].CX := 0;
    CommentBlock(W, True);
    S := GetLine(W, 0);
    TCheck('commenter (;)', Copy(S, 1, 2) = '; ', '[' + S + ']');
    CommentBlock(W, False);
    S := GetLine(W, 0);
    TCheck('decommenter', S = '        LD A,5', '[' + S + ']');
    CloseWinNow(W);
  End;
  { 7. gabarits }
  S := ExpandArgs('%S -L=%L -B=%B', 'HELLO.Z80', 'HELLO');
  TCheck('gabarit de ligne de commande', S = 'HELLO.Z80 -L=HELLO.LIS -B=HELLO.BIN', S);
  TestUtf8;
  Log('');
  Log('ASMDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TNb - TBad) + ' reussis, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('ASMDEV /TEST : TOUT VA BIEN') Else Log('ASMDEV /TEST : ECHECS');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, K, X, Y, Wd, Ht, C : LongInt;
  S, Dr : String;
  HasFile : Boolean;

BEGIN
  FileMode := 0;
  ForceEnc := -1;
  InsMode := True;
  MsgWin := -1; RunWin := -1; MsgSel := -1; MsgCount := 0;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE; PendRun := False; PendStep := False; CompBusy := False; RunKind := RK_NONE;
  RunSes := -1;
  ShowTool := True; ShowStatus := True; ShowLines := True;
  OptPause := True; OptMaxIns := 1000000; RunParams := '';
  DefCpu := CPU_Z80; ForceCpu := -1; ShownCpu := -1;
  For K := 0 To NCPU - 1 Do CpuCmd[K] := CpuCmdDef[K];
  For K := 1 To MAXREC Do Recent[K] := '';
  ProcN := 0;
  LastDone := False; LastOk := False; LastSeq := -1; LastExe := ''; LastCmd := ''; LastOut := ''; LastLst := '';
  SimState := SS_NONE; SimLoaded := False; SimBusy := False; SimFile := ''; SimMsg := ''; SimLastLine := -1;
  NBrk := 0; BrkFile := ''; MapN := 0; MapSrc := ''; MemView := 0; SMem := Nil;
  WinPosX := -1; WinPosY := -1; WinPosW := -1; WinPosH := -1;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0;
  DiagDir := ''; DiagSrc := '';
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  TestMode := False;
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If UpStr(S) = '/TEST' Then TestMode := True
    Else If UpStr(Copy(S, 1, 5)) = '/CPU:' Then
    Begin
      C := CpuOfId(Copy(S, 6, 255));
      If C >= 0 Then ForceCpu := C;
    End
    Else If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  { repertoire des exemples : \ASMDEV de l'unite du programme, C:\ASMDEV, D:\ASMDEV }
  SmpDir := '';
  Dr := Copy(ExeDir, 1, 2);
  If (Length(Dr) = 2) And (Dr[2] = ':') And IsDir(Dr + '\ASMDEV') Then SmpDir := Dr + '\ASMDEV\'
  Else If IsDir('C:\ASMDEV') Then SmpDir := 'C:\ASMDEV\'
  Else If IsDir('D:\ASMDEV') Then SmpDir := 'D:\ASMDEV\';
  MasmDir := '';
  If (Length(Dr) = 2) And (Dr[2] = ':') And IsDir(Dr + '\MASM') Then MasmDir := Dr + '\MASM\'
  Else If IsDir('C:\MASM') Then MasmDir := 'C:\MASM\'
  Else If IsDir('D:\MASM') Then MasmDir := 'D:\MASM\';
  { lance sans fichier : dans le repertoire des exemples }
  If Not HasFile And Not TestMode And (SmpDir <> '') Then
  Begin
    ChDir(Copy(SmpDir, 1, Length(SmpDir) - 1));
    If IOResult <> 0 Then ;
    DlgDir := SmpDir;
  End;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: ou C: pour les fichiers de travail }
  If Not DirWritable(WorkDir) Then
    If DirWritable('D:\') Then WorkDir := 'D:\'
    Else If DirWritable('C:\') Then WorkDir := 'C:\';
  If TestMode Then
  Begin
    RunTests;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  S := DlgDir;
  IniLoad;
  If S <> '' Then DlgDir := S;
  If DlgDir <> '' Then FirstOpen := False;
  { /CPU: sans fichier : processeur des nouveaux sources }
  If (ForceCpu >= 0) And Not HasFile Then
  Begin
    DefCpu := ForceCpu;
    ForceCpu := -1;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('ASMDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ASMFIND'), LongInt(@FindProc), 0, 0);
  InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ASMDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle d'ASMDEV.INI (ramenee dans l'ecran), sinon tout
    l'ecran jusqu'a 800 x 600 }
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If (WinPosW >= 400) And (WinPosH >= 300) Then
  Begin
    Wd := MinI(WinPosW, Sw); Ht := MinI(WinPosH, Sh);
    X := MaxI(0, MinI(WinPosX, Sw - Wd)); Y := MaxI(0, MinI(WinPosY, Sh - Ht));
  End
  Else If Sw <= 800 Then
  Begin
    X := 0; Y := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    X := (Sw - Wd) Div 2; Y := (Sh - Ht) Div 2;
  End;
  WinPosX := X; WinPosY := Y; WinPosW := Wd; WinPosH := Ht;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { fichiers de la ligne de commande, sinon un document vide }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then OpenAny(S);
  End;
  ForceCpu := -1;
  If NZ = 0 Then If NewDoc >= 0 Then ;
  SplitCmd(CpuCmd[CurCpu], S, Dr);
  If FindTool(S) = '' Then
    StatusMsg := Acc('Attention : ') + UpStr(S) + Acc('.EXE introuvable (ni ^a c^ot^e d''ASMDEV.EXE, ni dans C:\, ni dans le PATH)')
  Else If (StatusMsg = '') And (SmpDir <> '') Then StatusMsg := Acc('Fichier, Exemples... : les programmes de ') + SmpDir;
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  SimTimerOff;
  Dummy := WinDestroyWindow(Frame);
END.

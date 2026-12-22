{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: LOGO - langage Logo (tortue graphique) pour le Presentation
                Manager d'OS2-Zero (dossier Developer Kit) ; portage de
                LOGO.PAS du depot DEV-COOLS.
}

(* Compilation : OS2PC APPS\LOGO.PAS LOGO.EXE

  Syntaxe :  LOGO [/E] [fichier.LGO]
             LOGO /TEST fichier.LGO
             LOGO /?

  Origine : LOGO.PAS du depot DEV-COOLS (Sylvain Maltais, 2023, Turbo
  Pascal 7 et Free Pascal, unite Graph). La version d'origine lisait une
  instruction au clavier (ou un fichier .LGO) et dessinait en mode VGA
  640 x 480 avec l'unite Graph ; elle connaissait 162 mots de commande
  (francais et anglais) mais seule une partie etait programmee (AVANCE,
  RECULE, DROITE, GAUCHE, ORIGINE, LC/BC, ALLERX/ALLERY, POS, SETPOS,
  PRINT, FOR ... DO ... OD, affectation X = valeur, fonction COS). Ce
  portage garde TOUS ces mots, avec le meme sens, et les programme tous ;
  il corrige les defauts de l'original :
   - RECULE dessinait en noir (il effacait le trait) : il dessine
     maintenant avec la couleur du crayon ;
   - TOURNE-GAUCHE tournait a droite ;
   - FOR ne lisait pas la valeur de depart (toujours 0) : FOR I = 1 TO 10
     DO ... OD est accepte (FOR I TO 10 DO garde le depart 0 d'origine) ;
   - l'analyseur d'expressions ne connaissait pas la priorite de * et /
     dans tous les cas, ni les parentheses imbriquees ; les piles
     pleines arretaient le programme (Halt).

  Le langage (Logo classique, a la facon de LCSI, UCBLogo et du Logo
  francais) :
   - mots : primitives (AVANCE / FD...), nombres (12, -3.5, 1E3), mots
     cites ("ROUGE), variables (:COTE), listes entre crochets
     ([AV 100 TD 90]), parentheses et operateurs + - * / ^ = < > <= >= <>
     (priorites habituelles ; "-" colle a un nombre apres un blanc est le
     signe : SETPOS [-50 20]) ; ";" commence un commentaire ;
   - procedures : POUR nom :a :b ... FIN (TO ... END), avec entrees,
     variables locales (LOCALE), recursivite, RETOURNE (OUTPUT) et STOP ;
     les procedures du programme sont definies avant l'execution de ses
     instructions (on peut appeler une procedure ecrite plus bas) ;
   - controle : REPETE n [...] (et COMPTEUR / REPCOUNT), TOUJOURS [...],
     SI cond [...] [...] (et la forme SI cond ALORS ... SINON ... de
     LOGO.PAS : IF ... THEN ... ELSE ...), SISINON, TANTQUE cond [...],
     FOR [i 1 10 (pas)] [...] et FOR i = 1 TO 10 (STEP n) DO ... OD
     (POUR i = ... RUOP aussi, comme l'original ou POUR etait FOR),
     EXECUTE (RUN) d'une liste ;
   - variables : DONNE "x valeur (MAKE), LOCALE, CHOSE (THING) et la forme
     X = valeur de LOGO.PAS (un mot inconnu suivi de "=" ; le mot seul
     dans une expression rend alors la valeur, comme dans l'original) ;
   - nombres : SOMME, DIFFERENCE, PRODUIT, QUOTIENT, RESTE, PUISSANCE,
     RACINE, ABS, ENT, ARRONDI, SIN, COS, TAN, ATAN, EXP, LN, LOG10, PI,
     HASARD (RANDOM), BITAND, BITOR, BITXOR, BITNOT ;
   - mots et listes : PREMIER, DERNIER, SAUFPREMIER, SAUFDERNIER, ELEMENT,
     COMPTE, LISTE, PHRASE, MOT, METSPREMIER, METSDERNIER, VIDE?,
     NOMBRE?, MOT?, LISTE?, EGAL?, MEMBRE?, ET, OU, NON, VRAI, FAUX ;
   - tortue : AVANCE, RECULE, DROITE, GAUCHE, ORIGINE, FIXEXY, FIXEX,
     FIXEY, FIXEPOS, FIXECAP, LC, BC, GOMME, INVERSE, CACHE/MONTRE la
     tortue, VE (videecran), NETTOIE, couleurs (FCC, FOND, 16 couleurs du
     VGA, par numero, par nom ou [r v b]), FIXETAILLECRAYON, CERCLE, ARC,
     REMPLIS, ETIQUETTE, POS, POSX, POSY, CAP, VERS, DISTANCE, VITESSE ;
   - fichiers : CHARGE / SAUVE (procedures), BSAVE / BLOAD (dessin en
     BMP), CATALOG, SETDISK, ERASEFILE ; PO, POTS, EDIT, ERASE ;
   - entrees et sorties : ECRIS (PRINT), TAPE (TYPE), LIS, LISLISTE
     (READ, REQUEST : reponse tapee dans la ligne de commande),
     TEXTCOLOR, TEXTBG, VT (vide la sortie), ATTENDS (1/60 s).
  La liste complete (francais / anglais) est dans le menu Aide.

  Interpreteur : le texte est decoupe en jetons (mot, nombre, mot cite,
  variable, crochets, parentheses, operateurs) ranges dans un tableau
  hors de la fenetre de 4 Mo du programme (DosAllocMem) ; chaque mot
  garde le numero de sa primitive (table de hachage des noms) et la
  procedure trouvee (cache). Une zone "permanente" recoit le programme
  de l'editeur et les fichiers charges (les procedures pointent dedans) ;
  une zone "dynamique", en pile, recoit la ligne de commande et les
  listes executees (EXECUTE, REPETE :liste). L'evaluateur est a descente
  recursive sur les jetons ; les valeurs (nombre, mot ou liste, une
  liste etant gardee sous forme de texte) et les variables locales sont
  dans des piles en memoire allouee, pour que la pile du fil reste
  petite ; la profondeur de la pile du fil est surveillee (recursivite
  infinie -> erreur, pas de plantage).

  Fil d'execution : le programme Logo s'execute dans un fil separe
  (DosCreateThread, pile de 2 Mo) ; les fils de PM ne sont pas preemptes :
  l'interpreteur cede le processeur (DosSleep(0)) toutes les 25 ms
  environ et a chaque pas de la tortue quand la vitesse n'est pas
  "rapide". Le fil des fenetres reste libre : menus, edition, bouton et
  menu Arreter (ou Echap) qui interrompt une boucle infinie. Le fil de
  l'interpreteur ne dessine jamais a l'ecran : il ecrit dans l'image en
  memoire et dans l'anneau de la sortie ; une minuterie de 50 ms redessine
  ce qui a change. Les exceptions du x87 sont masquees dans ce fil et
  chaque calcul est verifie (division par zero, racine d'un negatif,
  nombre trop grand -> message d'erreur).

  Fenetre (look & feel d'OS/2 Warp 3, 640 x 480 en 16 couleurs) :
   - en haut a gauche l'editeur du programme (dessine par LOGO, texte
     jusqu'a 64 Ko, coloration : primitives en bleu, POUR/FIN et noms de
     procedures en rouge fonce, :variables en cyan, "mots en brun,
     nombres en rose, commentaires en vert ; ligne en erreur sur fond
     jaune ; selection a la souris ou avec Maj, presse-papiers de PM,
     Annuler) ;
   - en haut a droite la zone de dessin de la tortue : image 8 bits de
     640 x 480 en memoire (origine au centre, 16 couleurs du VGA + le
     fond), recopiee par GpiDrawBits ; la tortue est un triangle vert
     dessine par-dessus ; grille et axes facultatifs ; coordonnees sous
     la souris dans la barre d'etat. La zone montre le centre de l'image :
     agrandir la fenetre en montre davantage ;
   - dessous la sortie (ECRIS, messages d'erreur en rouge avec le numero
     de ligne : double clic -> la ligne dans l'editeur), puis la ligne de
     commande "?" (Entree execute, fleches haut et bas : historique ;
     POUR ... seul sur la ligne commence une definition, terminee par
     FIN, ajoutee a la fin du programme) et les boutons Executer,
     Arreter, Effacer ; enfin la barre d'etat.
   - F6 (ou un clic) passe de l'editeur a la ligne de commande.

  Menus : Fichier (Nouveau, Ouvrir, Enregistrer, Enregistrer sous,
  Charger un dessin, Enregistrer le dessin (BMP), Quitter), Edition
  (Annuler, Couper, Copier, Coller, Effacer, Tout selectionner), Executer
  (Executer le programme F5, Executer la ligne F8, Arreter Echap,
  Effacer le dessin, Effacer la sortie, Liste des procedures,
  Reinitialiser), Tortue (Vitesse, Montrer la tortue, Grille, Origine,
  Couleur du crayon, Couleur du fond, Disposition), Exemples, Aide
  (Primitives, Utilisation, A propos).

  Fichiers : programmes .LGO (texte) ; dessins .BMP 8 bits (BSAVE et
  Enregistrer le dessin ecrivent la partie visible ; BLOAD lit les BMP
  non compresses de 1, 4, 8 ou 24 bits, couleurs ramenees aux 16 du
  VGA). Exemples : C:\LOGO\*.LGO ; lance sans fichier, Logo se place
  dans C:\LOGO s'il existe.

  /TEST fichier.LGO : execute le fichier sans fenetre ; la sortie, les
  erreurs et un resume du dessin (segments traces, position et cap
  finals, nombre de points non vides, somme de controle de l'image) vont
  sur COM1.
*)

Program Logo;

{$R-,S-,I-}

Const
  { messages de PM }
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F; WM_COMMAND = $0020;
  WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_INITMENU = $0033; WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074;
  WM_CHAR = $007A; WM_USER = $1000;
  WM_LGSTART = WM_USER + 1;            { lancer le fichier de la ligne de commande }
  WM_LGBYE = WM_USER + 2;              { AUREVOIR / GOODBYE (fil de l'interpreteur) }
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  SBS_VERT = 1;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30; MB_ICONERROR = $40;
  MB_MOVEABLE = $4000;
  MBID_YES = 6; MBID_NO = 7;
  { clavier }
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B;
  VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24; VK_F6 = $25; VK_F8 = $27;
  { couleurs de PM (table par defaut) }
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { commandes des menus }
  CM_NEW = 100; CM_OPEN = 101; CM_SAVE = 102; CM_SAVEAS = 103; CM_SAVEBMP = 104; CM_LOADBMP = 105;
  CM_EXIT = 106;
  CM_UNDO = 110; CM_CUT = 111; CM_COPY = 112; CM_PASTE = 113; CM_CLEAR = 114; CM_SELALL = 115;
  CM_RUN = 120; CM_RUNLINE = 121; CM_STOP = 122; CM_CS = 123; CM_CLEAROUT = 124; CM_PROCS = 125;
  CM_RESET = 126;
  CM_SPD0 = 130; CM_SPD1 = 131; CM_SPD2 = 132; CM_TURTLE = 133; CM_GRID = 134; CM_HOME = 135;
  CM_LAY0 = 136; CM_LAY1 = 137; CM_LAY2 = 138;
  CM_PC0 = 140; CM_BG0 = 160;
  CM_HELPPRIM = 180; CM_HELPUSE = 181; CM_ABOUT = 182;
  CM_EX0 = 200;
  SM_FILE = 900; SM_EDIT = 901; SM_RUN = 902; SM_TURTLE = 903; SM_EXAMPLES = 904; SM_HELP = 905;
  SM_SPEED = 906; SM_PC = 907; SM_BG = 908; SM_LAYOUT = 909;
  { identifiants des fenetres enfants }
  ID_EDSB = 10; ID_OUTSB = 11;
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21;
  { volets }
  PN_ED = 0; PN_CMD = 1;
  { tailles }
  ChW = 8; ChH = 16;
  SbW = 16;
  StatH = 22;
  BtnW = 82;
  EdMax = 65000;                       { texte de l'editeur }
  CvW = 640; CvH = 480;                { image de la tortue }
  OutMax = 400;                        { lignes gardees dans la sortie }
  HistMax = 32;
  AppTitle = 'Logo';
  AppVer = 'Logo pour OS2-Zero 1.0';
  { couleurs des lignes de sortie }
  OC_TEXT = 0; OC_ERR = 1; OC_ECHO = 2; OC_INFO = 3;
  { exemples (C:\LOGO) }
  NbEx = 12;
  ExFile : Array[0..NbEx - 1] Of String[12] = (
    'CARRE.LGO', 'POLYGONE.LGO', 'ETOILE.LGO', 'SPIRALE.LGO', 'FLEUR.LGO', 'MAISON.LGO',
    'KOCH.LGO', 'ARBRE.LGO', 'CERCLES.LGO', 'SIERPIN.LGO', 'RECURS.LGO', 'ORIGINE.LGO');
  ExName : Array[0..NbEx - 1] Of String[40] = (
    '~Carr'#130, '~Polygones', '~Etoiles', '~Spirale', '~Fleur', '~Maison',
    'Flocon de ~von Koch', '~Arbre r'#130'cursif', 'C~ercles et couleurs', '~Triangle de Sierpinski',
    '~Fonctions et listes', 'Commandes de LOGO.PAS (~original)');
  { les 16 couleurs du VGA (unite Graph de LOGO.PAS) }
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
  { couleur VGA -> couleur de PM (texte de la sortie) }
  VgaClr : Array[0..15] Of LongInt = (
    CLR_BLACK, CLR_DARKBLUE, CLR_DARKGREEN, CLR_DARKCYAN, CLR_DARKRED, CLR_DARKPINK, CLR_BROWN,
    CLR_PALEGRAY, CLR_DARKGRAY, CLR_BLUE, CLR_GREEN, CLR_CYAN, CLR_RED, CLR_PINK, CLR_YELLOW, CLR_WHITE);
  ColName : Array[0..15] Of String[13] = (
    'Noir', 'Bleu', 'Vert', 'Cyan', 'Rouge', 'Magenta', 'Brun', 'Gris clair',
    'Gris fonc'#130, 'Bleu clair', 'Vert clair', 'Cyan clair', 'Rouge clair', 'Magenta clair',
    'Jaune', 'Blanc');

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TBytes = Array[0..EdMax + 15] Of Byte;
  PBytes = ^TBytes;
  TCanvas = Array[0..CvW * CvH - 1] Of Byte;
  PCanvas = ^TCanvas;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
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
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
{ ---- PMGPI ---- }
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
{ ---- VIOCALLS (police 8 x 16 pour ETIQUETTE) ---- }
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy : LongInt;
  Hab, Hmq, Frame, Client, MenuHw : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  TestMode : Boolean;
  ModalDepth : LongInt;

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

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Procedure PutZ(A : LongInt; Const S : String);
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
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Z(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(Const S : String) : String;
Var K : LongInt; T : String;
Begin
  T := S;
  For K := 1 To Length(T) Do
    If (T[K] >= 'a') And (T[K] <= 'z') Then T[K] := Chr(Ord(T[K]) - 32)
    Else Case Ord(T[K]) Of
      130 : T[K] := 'E';               { e accent aigu }
      138, 136, 137 : T[K] := 'E';     { e grave, circonflexe, trema }
      133, 131, 132 : T[K] := 'A';
      135 : T[K] := 'C';
      147, 148 : T[K] := 'O';
      150, 151, 129 : T[K] := 'U';
      139, 140 : T[K] := 'I';
      144 : T[K] := 'E';
    End;
  UpStr := T;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function TrimS(Const S : String) : String;
Var A, B : LongInt;
Begin
  A := 1; B := Length(S);
  While (A <= B) And ((S[A] = ' ') Or (S[A] = #9)) Do Inc(A);
  While (B >= A) And ((S[B] = ' ') Or (S[B] = #9)) Do Dec(B);
  TrimS := Copy(S, A, B - A + 1);
End;

{ nombre -> texte (entier sans decimales, sinon 6 decimales au plus) }
Function FmtNum(R : Double) : String;
Var S : String; K, E : LongInt; M : Double;
Begin
  If (R < 1.0E-9) And (R > -1.0E-9) Then R := 0;
  If (R > 1.0E15) Or (R < -1.0E15) Then
  Begin
    { notation scientifique : 10 chiffres significatifs (2.432902008E18) }
    E := 0; M := Abs(R);
    While (M >= 10) And (E < 400) Do Begin M := M / 10; Inc(E); End;
    Str(M:0:9, S);
    If Copy(S, 1, 2) = '10' Then Begin M := M / 10; Inc(E); Str(M:0:9, S); End;
    K := Length(S);
    While (K > 1) And (S[K] = '0') Do Dec(K);
    If S[K] = '.' Then Dec(K);
    S := Copy(S, 1, K) + 'E' + IStr(E);
    If R < 0 Then S := '-' + S;
    FmtNum := S;
    Exit;
  End;
  If R = Int(R) Then Str(R:0:0, S)
  Else
  Begin
    Str(R:0:6, S);
    K := Length(S);
    While (K > 1) And (S[K] = '0') Do Dec(K);
    If S[K] = '.' Then Dec(K);
    S := Copy(S, 1, K);
    If (S = '-0') Then S := '0';
  End;
  FmtNum := S;
End;

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);
  MsCount := V;
End;

{ memoire hors de la fenetre de 4 Mo du programme }
Function BigMem(N : LongInt) : Pointer;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  If P = 0 Then
  Begin
    Dummy := DosExit(1, 8);
  End;
  BigMem := Pointer(P);
End;

{ journal du mode /TEST : port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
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

{ repertoire courant (X:\...\) }
Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

Function SetDir(S : String) : Boolean;
Var D : LongInt;
Begin
  SetDir := False;
  S := TrimS(S);
  If S = '' Then Exit;
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    D := Ord(UpCase(S[1])) - Ord('A') + 1;
    If (D < 1) Or (D > 26) Then Exit;
    If DosSetDefaultDisk(D) <> 0 Then Exit;
    Delete(S, 1, 2);
  End;
  If (Length(S) > 1) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  If S <> '' Then
    If DosSetCurrentDir(Z(S)) <> 0 Then Exit;
  SetDir := True;
End;

Function FileExists(Const P : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := False;
  If P = '' Then Exit;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End;
End;

Function BaseName(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(Const S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

{ nom complet : relatif -> repertoire courant ; extension par defaut }
Function FullName(S : String; Const Ext : String) : String;
Begin
  S := TrimS(S);
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then S := Copy(S, 2, Length(S) - 2);
  If S = '' Then
  Begin
    FullName := '';
    Exit;
  End;
  If (Ext <> '') And (Pos('.', BaseName(S)) = 0) Then S := S + Ext;
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := CurDir + S
  Else If S[1] = '\' Then S := Copy(CurDir, 1, 2) + S;
  FullName := UpStr(S);
End;

{ repertoire des exemples (C:\LOGO ou X:\LOGO, X = unite de LOGO.EXE) }
Function SmpDir : String;
Var S : String;
Begin
  S := ParamStr(0);
  If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
  SmpDir := UpStr(S) + '\LOGO';
End;

Procedure SmpGo;
Begin
  Dummy := Ord(SetDir(SmpDir));
End;

{ un nom relatif absent du repertoire courant est cherche dans C:\LOGO }
Function SmpFile(Const N : String) : String;
Begin
  SmpFile := N;
  If (N = '') Or (Pos('\', N) > 0) Or (Pos(':', N) > 0) Then Exit;
  If FileExists(FullName(N, '.LGO')) Then Exit;
  If FileExists(SmpDir + '\' + N) Then SmpFile := SmpDir + '\' + N
  Else If FileExists(SmpDir + '\' + N + '.LGO') Then SmpFile := SmpDir + '\' + N + '.LGO';
End;

{ lecture d'un fichier entier (au plus Max octets) ; -1 si absent }
Function ReadWhole(Const N : String; Buf : PBytes; Max : LongInt) : LongInt;
Var H, A, R, Tot : LongInt;
Begin
  ReadWhole := -1;
  H := 0; A := 0;
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  Tot := 0;
  Repeat
    R := 0;
    If DosRead(H, LongInt(@Buf^[Tot]), MinL(32768, Max - Tot), LongInt(@R)) <> 0 Then R := 0;
    Tot := Tot + R;
  Until (R = 0) Or (Tot >= Max);
  Dummy := DosClose(H);
  ReadWhole := Tot;
End;

{ ecriture d'un fichier entier ; False en cas d'echec }
Function WriteWhole(Const N : String; P, Len : LongInt) : Boolean;
Var H, A, W : LongInt;
Begin
  WriteWhole := False;
  H := 0; A := 0;
  { creer ou remplacer, ecriture seule }
  If DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  W := 0;
  If Len > 0 Then
    If DosWrite(H, P, Len, LongInt(@W)) <> 0 Then W := -1;
  Dummy := DosClose(H);
  WriteWhole := W = Len;
End;

{ ==================================================================== }
{ Image de la tortue (8 bits, palette : 0-15 couleurs du VGA, 16 fond)  }
{ ==================================================================== }
{ L'image fait 640 x 480 points, rangee de bas en haut comme un BMP :
  le point (bx, by) est Fb^[by * CvW + bx], by = 0 en bas. L'origine de
  la tortue (0, 0) est au centre (320, 240) ; l'axe Y du Logo monte,
  comme celui de l'image. Le fond est la couleur 16 de la palette : FOND
  change seulement l'entree 16 (le dessin garde ses traits). }

Const
  BgIdx = 16;
  OrgX = CvW Div 2; OrgY = CvH Div 2;
  IoMax = 1100000;                     { tampon des fichiers BMP }
  FillMax = 200000;                    { pile du remplissage }

Type
  TLongs = Array[0..FillMax] Of LongInt;
  PLongs = ^TLongs;

Var
  Fb : PCanvas;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IoBuf : PBytes;                      { tampon de lecture et d'ecriture (BigMem IoMax) }
  FillStk : PLongs;
  BgColor, PenColor, PenSize, PenMode : LongInt;   { PenMode : 0 peindre, 1 gomme, 2 inverser }
  PenIsDown, TurtleShown, ShowGrid : Boolean;
  TX, TY, TH : Double;                 { position et cap (degres, 0 = nord, sens horaire) }
  SegCount : LongInt;
  CanvasDirty : Boolean;
  SpeedLvl : LongInt;                  { 0 (lent) a 10 (rapide) }
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  ViewW, ViewH : LongInt;              { taille de la partie visible }
  { partie de l'image changee depuis le dernier dessin a l'ecran (la
    minuterie ne redessine que ce rectangle) ; DirtyAll : toute l'image }
  DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;
  DirtyAll : Boolean;

Procedure SetPal(I, C : LongInt);
Begin
  Bmi[16 + I * 4] := C And 255; Bmi[17 + I * 4] := (C Shr 8) And 255; Bmi[18 + I * 4] := (C Shr 16) And 255;
  Bmi[19 + I * 4] := 0;
End;

Procedure SetBg(C : LongInt);
Begin
  BgColor := C And 15;
  SetPal(BgIdx, VgaRgb[BgColor]);
  DirtyAll := True;
  CanvasDirty := True;
End;

Procedure CvClear;
Begin
  FillChar(Fb^, CvW * CvH, BgIdx);
  DirtyAll := True;
  CanvasDirty := True;
End;

Procedure DirtyReset;
Begin
  DirtyX1 := CvW; DirtyY1 := CvH; DirtyX2 := -1; DirtyY2 := -1;
  DirtyAll := False;
End;

Procedure LoadFont;
Var K : LongInt; Inf : Array[0..15] Of Byte; P : PBytes;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], Font, 256 * K);
  FontH := K;
End;

Procedure CvInit;
Var K : LongInt;
Begin
  Fb := BigMem(CvW * CvH + 16);
  IoBuf := BigMem(IoMax + 16);
  FillStk := Nil;
  FillChar(Bmi, SizeOf(Bmi), 0);
  Bmi[0] := 16;
  Bmi[4] := CvW And 255; Bmi[5] := CvW Shr 8;
  Bmi[8] := CvH And 255; Bmi[9] := CvH Shr 8;
  Bmi[12] := 1; Bmi[14] := 8;
  For K := 0 To 15 Do SetPal(K, VgaRgb[K]);
  BgColor := 15; PenColor := 0; PenSize := 1; PenMode := 0;
  SetBg(15);
  PenIsDown := True; TurtleShown := True;
  TX := 0; TY := 0; TH := 0;
  SegCount := 0;
  DirtyReset;
  CvClear;
  LoadFont;
End;

{ un point (bx, by) selon le mode du crayon }
Procedure Plot(BX, BY : LongInt);
Var I : LongInt;
Begin
  If (BX < 0) Or (BY < 0) Or (BX >= CvW) Or (BY >= CvH) Then Exit;
  I := BY * CvW + BX;
  If BX < DirtyX1 Then DirtyX1 := BX;
  If BX > DirtyX2 Then DirtyX2 := BX;
  If BY < DirtyY1 Then DirtyY1 := BY;
  If BY > DirtyY2 Then DirtyY2 := BY;
  Case PenMode Of
    1 : Fb^[I] := BgIdx;
    2 : If Fb^[I] = BgIdx Then Fb^[I] := BgColor Xor 15 Else Fb^[I] := Fb^[I] Xor 15;
  Else
    Fb^[I] := PenColor;
  End;
End;

{ point epais (taille du crayon) }
Procedure Dot(BX, BY : LongInt);
Var A, B, H : LongInt;
Begin
  If PenSize <= 1 Then
  Begin
    Plot(BX, BY);
    Exit;
  End;
  H := PenSize Div 2;
  For B := BY - H To BY - H + PenSize - 1 Do
    For A := BX - H To BX - H + PenSize - 1 Do
      If (PenSize < 4) Or (Sqr(A - BX) + Sqr(B - BY) <= Sqr(H) + H) Then Plot(A, B);
End;

{ decoupage d'un segment par le rectangle (Liang-Barsky) }
Function ClipSeg(Var X1, Y1, X2, Y2 : Double; XMin, YMin, XMax, YMax : Double) : Boolean;
Var T0, T1, Dx, Dy, P, Q, R, AX, AY : Double; K : LongInt;
Begin
  ClipSeg := False;
  T0 := 0; T1 := 1; Dx := X2 - X1; Dy := Y2 - Y1;
  P := 0; Q := 0;
  For K := 1 To 4 Do
  Begin
    Case K Of
      1 : Begin P := -Dx; Q := X1 - XMin; End;
      2 : Begin P := Dx; Q := XMax - X1; End;
      3 : Begin P := -Dy; Q := Y1 - YMin; End;
      4 : Begin P := Dy; Q := YMax - Y1; End;
    End;
    If P = 0 Then
    Begin
      If Q < 0 Then Exit;
    End
    Else
    Begin
      R := Q / P;
      If P < 0 Then
      Begin
        If R > T1 Then Exit;
        If R > T0 Then T0 := R;
      End
      Else
      Begin
        If R < T0 Then Exit;
        If R < T1 Then T1 := R;
      End;
    End;
  End;
  AX := X1; AY := Y1;
  X1 := AX + T0 * Dx; Y1 := AY + T0 * Dy;
  X2 := AX + T1 * Dx; Y2 := AY + T1 * Dy;
  ClipSeg := True;
End;

{ segment entre deux points de la tortue (coordonnees du Logo) }
Procedure DrawSeg(X1, Y1, X2, Y2 : Double);
Var A, B, C, D, Dx, Dy, Sx, Sy, E, E2, N : LongInt; M : Double;
Begin
  Inc(SegCount);
  CanvasDirty := True;
  X1 := X1 + OrgX; Y1 := Y1 + OrgY; X2 := X2 + OrgX; Y2 := Y2 + OrgY;
  M := PenSize + 2;
  If Not ClipSeg(X1, Y1, X2, Y2, -M, -M, CvW - 1 + M, CvH - 1 + M) Then Exit;
  A := Round(X1); B := Round(Y1); C := Round(X2); D := Round(Y2);
  Dx := Abs(C - A); Dy := -Abs(D - B);
  If A < C Then Sx := 1 Else Sx := -1;
  If B < D Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  N := 0;
  While N < 4000 Do
  Begin
    { en mode inverser, le dernier point du segment est laisse au suivant
      (sinon les coins s'inverseraient deux fois) }
    If (PenMode <> 2) Or (A <> C) Or (B <> D) Then Dot(A, B);
    If (A = C) And (B = D) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy; A := A + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx; B := B + Sy;
    End;
    Inc(N);
  End;
End;

Function DegSin(A : Double) : Double;
Begin
  DegSin := Sin(A * Pi / 180);
End;

Function DegCos(A : Double) : Double;
Begin
  DegCos := Cos(A * Pi / 180);
End;

Procedure NormHeading;
Begin
  If (TH >= 360) Or (TH < 0) Then TH := TH - 360 * Int(TH / 360);
  If TH < 0 Then TH := TH + 360;
  If (TH > 359.9999999) Or (TH < 1.0E-9) Then TH := 0;
End;

{ deplacement de la tortue vers (X, Y), trace si le crayon est baisse }
Procedure TurtleTo(X, Y : Double);
Begin
  If PenIsDown Then DrawSeg(TX, TY, X, Y);
  TX := X; TY := Y;
  If (TX < 1.0E-9) And (TX > -1.0E-9) Then TX := 0;
  If (TY < 1.0E-9) And (TY > -1.0E-9) Then TY := 0;
  CanvasDirty := True;
End;

Procedure TurtleFd(D : Double);
Begin
  TurtleTo(TX + D * DegSin(TH), TY + D * DegCos(TH));
End;

{ cercle de rayon R centre sur la tortue (la tortue ne bouge pas) }
Procedure TurtleArc(Ang, R : Double);
Var N, K : LongInt; A, X0, Y0, X1, Y1 : Double;
Begin
  If R < 0 Then R := -R;
  N := Round(Abs(Ang) * MaxL(1, MinL(Round(R), 360)) / 360);
  If N < 8 Then N := 8;
  If N > 720 Then N := 720;
  X0 := TX + R * DegSin(TH); Y0 := TY + R * DegCos(TH);
  For K := 1 To N Do
  Begin
    A := TH + Ang * K / N;
    X1 := TX + R * DegSin(A); Y1 := TY + R * DegCos(A);
    If PenIsDown Then DrawSeg(X0, Y0, X1, Y1);
    X0 := X1; Y0 := Y1;
  End;
  CanvasDirty := True;
End;

{ remplissage de la zone de meme couleur sous la tortue }
Procedure TurtleFill;
Var BX, BY, T, NC, Sp, I, X, Y, X1 : LongInt; Up, Dn : Boolean;
Begin
  BX := Round(TX) + OrgX; BY := Round(TY) + OrgY;
  If (BX < 0) Or (BY < 0) Or (BX >= CvW) Or (BY >= CvH) Then Exit;
  If FillStk = Nil Then FillStk := BigMem((FillMax + 1) * 4);
  T := Fb^[BY * CvW + BX];
  If PenMode = 1 Then NC := BgIdx Else NC := PenColor;
  If T = NC Then Exit;
  Sp := 0;
  FillStk^[0] := BY * CvW + BX; Sp := 1;
  While Sp > 0 Do
  Begin
    Dec(Sp);
    I := FillStk^[Sp];
    Y := I Div CvW; X := I Mod CvW;
    If Fb^[I] <> T Then Continue;
    While (X > 0) And (Fb^[Y * CvW + X - 1] = T) Do Dec(X);
    Up := False; Dn := False;
    X1 := X;
    While (X1 < CvW) And (Fb^[Y * CvW + X1] = T) Do
    Begin
      Fb^[Y * CvW + X1] := NC;
      If Y + 1 < CvH Then
      Begin
        If Fb^[(Y + 1) * CvW + X1] = T Then
        Begin
          If Not Up And (Sp < FillMax) Then
          Begin
            FillStk^[Sp] := (Y + 1) * CvW + X1; Inc(Sp);
          End;
          Up := True;
        End
        Else Up := False;
      End;
      If Y > 0 Then
      Begin
        If Fb^[(Y - 1) * CvW + X1] = T Then
        Begin
          If Not Dn And (Sp < FillMax) Then
          Begin
            FillStk^[Sp] := (Y - 1) * CvW + X1; Inc(Sp);
          End;
          Dn := True;
        End
        Else Dn := False;
      End;
      Inc(X1);
    End;
  End;
  DirtyAll := True;
  CanvasDirty := True;
End;

{ texte a la position de la tortue (police 8 x 16 du VGA) }
Function TurtleLabel(Const S : String) : Boolean;
Var K, R, B, BX, BY, Bits, Sv : LongInt;
Begin
  TurtleLabel := FontH > 0;
  If FontH = 0 Then Exit;
  BX := Round(TX) + OrgX; BY := Round(TY) + OrgY;
  Sv := PenSize; PenSize := 1;
  For K := 1 To Length(S) Do
  Begin
    For R := 0 To FontH - 1 Do
    Begin
      Bits := Font[Ord(S[K]) * FontH + R];
      For B := 0 To 7 Do
        If (Bits And ($80 Shr B)) <> 0 Then Plot(BX + (K - 1) * 8 + B, BY + FontH - 1 - R);
    End;
  End;
  PenSize := Sv;
  CanvasDirty := True;
End;

{ couleur la plus proche parmi les 16 du VGA }
Function NearColor(R, G, B : LongInt) : LongInt;
Var K, D, Best, BD, C : LongInt;
Begin
  Best := 0; BD := MaxLongInt;
  For K := 0 To 15 Do
  Begin
    C := VgaRgb[K];
    D := Sqr(R - ((C Shr 16) And 255)) + Sqr(G - ((C Shr 8) And 255)) + Sqr(B - (C And 255));
    If D < BD Then
    Begin
      BD := D; Best := K;
    End;
  End;
  NearColor := Best;
End;

{ partie visible de l'image (centree sur l'origine) }
Procedure ViewRect(Var X1, Y1, W, H : LongInt);
Begin
  W := MinL(MaxL(ViewW, 1), CvW); H := MinL(MaxL(ViewH, 1), CvH);
  X1 := (CvW - W) Div 2; Y1 := (CvH - H) Div 2;
End;

{ BMP 8 bits de la partie visible }
Function SaveBmp(Const N : String) : Boolean;
Var X1, Y1, W, H, Stride, Off, K, Y, Sz : LongInt; P : LongInt;
Begin
  ViewRect(X1, Y1, W, H);
  Stride := (W + 3) And Not 3;
  Off := 14 + 40 + 256 * 4;
  Sz := Off + Stride * H;
  FillChar(IoBuf^, Off, 0);
  P := LongInt(IoBuf);
  WrB(P, Ord('B')); WrB(P + 1, Ord('M'));
  WrL(P + 2, Sz); WrL(P + 10, Off);
  WrL(P + 14, 40); WrL(P + 18, W); WrL(P + 22, H); WrW(P + 26, 1); WrW(P + 28, 8);
  WrL(P + 30, 0); WrL(P + 34, Stride * H); WrL(P + 38, 2835); WrL(P + 42, 2835);
  WrL(P + 46, 256); WrL(P + 50, 0);
  For K := 0 To 16 Do
  Begin
    WrB(P + 54 + K * 4, Bmi[16 + K * 4]);
    WrB(P + 55 + K * 4, Bmi[17 + K * 4]);
    WrB(P + 56 + K * 4, Bmi[18 + K * 4]);
  End;
  For Y := 0 To H - 1 Do
  Begin
    FillChar(IoBuf^[Off + Y * Stride], Stride, 0);
    Move(Fb^[(Y1 + Y) * CvW + X1], IoBuf^[Off + Y * Stride], W);
  End;
  SaveBmp := WriteWhole(N, P, Sz);
End;

{ BMP non compresse de 1, 4, 8 ou 24 bits, centre sur l'origine ;
  rend un message d'erreur ('' si tout va bien) }
Function LoadBmp(Const N : String) : String;
Var Len, Off, Hs, W, H, Bpp, Cmp, NPal, PalOff, Stride, X, Y, SY, BX, BY, V, C, R, G, B,
    X0, Y0, LastRgb, LastC : LongInt;
    Map : Array[0..255] Of Byte; TopDown : Boolean;
Begin
  LoadBmp := '';
  Len := ReadWhole(N, IoBuf, IoMax);
  If Len < 0 Then
  Begin
    LoadBmp := 'fichier introuvable : ' + N;
    Exit;
  End;
  If (Len < 26) Or (IoBuf^[0] <> Ord('B')) Or (IoBuf^[1] <> Ord('M')) Then
  Begin
    LoadBmp := N + ' n''est pas une image BMP';
    Exit;
  End;
  Off := RdL(LongInt(IoBuf) + 10); Hs := RdL(LongInt(IoBuf) + 14);
  If Hs = 12 Then
  Begin
    W := RdW(LongInt(IoBuf) + 18); H := S16(RdW(LongInt(IoBuf) + 20)); Bpp := RdW(LongInt(IoBuf) + 24); Cmp := 0;
  End
  Else
  Begin
    W := RdL(LongInt(IoBuf) + 18); H := RdL(LongInt(IoBuf) + 22); Bpp := RdW(LongInt(IoBuf) + 28);
    Cmp := RdL(LongInt(IoBuf) + 30);
  End;
  TopDown := H < 0;
  If TopDown Then H := -H;
  If (Cmp <> 0) Or Not ((Bpp = 1) Or (Bpp = 4) Or (Bpp = 8) Or (Bpp = 24)) Or (W <= 0) Or (H <= 0) Then
  Begin
    LoadBmp := 'format BMP non pris en charge (compress'#130' ou ' + IStr(Bpp) + ' bits)';
    Exit;
  End;
  Stride := ((W * Bpp + 31) Div 32) * 4;
  If Off + Stride * H > Len Then
  Begin
    LoadBmp := 'fichier BMP tronqu'#130;
    Exit;
  End;
  { palette -> couleurs du VGA (la couleur du fond redevient le fond) }
  PalOff := 14 + Hs;
  If Hs = 12 Then NPal := (Off - PalOff) Div 3 Else NPal := (Off - PalOff) Div 4;
  If NPal > 256 Then NPal := 256;
  For X := 0 To 255 Do Map[X] := 0;
  For X := 0 To NPal - 1 Do
  Begin
    If Hs = 12 Then C := PalOff + X * 3 Else C := PalOff + X * 4;
    V := NearColor(IoBuf^[C + 2], IoBuf^[C + 1], IoBuf^[C]);
    If V = BgColor Then V := BgIdx;
    Map[X] := V;
  End;
  X0 := OrgX - W Div 2; Y0 := OrgY - H Div 2;
  LastRgb := -1; LastC := 0;
  For Y := 0 To H - 1 Do
  Begin
    If TopDown Then SY := H - 1 - Y Else SY := Y;
    BY := Y0 + Y;
    If (BY < 0) Or (BY >= CvH) Then Continue;
    For X := 0 To W - 1 Do
    Begin
      BX := X0 + X;
      If (BX < 0) Or (BX >= CvW) Then Continue;
      C := Off + SY * Stride;
      Case Bpp Of
        1 : V := Map[(IoBuf^[C + X Shr 3] Shr (7 - (X And 7))) And 1];
        4 : If (X And 1) = 0 Then V := Map[IoBuf^[C + X Shr 1] Shr 4] Else V := Map[IoBuf^[C + X Shr 1] And 15];
        8 : V := Map[IoBuf^[C + X]];
      Else
        Begin
          B := IoBuf^[C + X * 3]; G := IoBuf^[C + X * 3 + 1]; R := IoBuf^[C + X * 3 + 2];
          If (R Shl 16) Or (G Shl 8) Or B <> LastRgb Then
          Begin
            LastRgb := (R Shl 16) Or (G Shl 8) Or B;
            LastC := NearColor(R, G, B);
            If LastC = BgColor Then LastC := BgIdx;
          End;
          V := LastC;
        End;
      End;
      Fb^[BY * CvW + BX] := V;
    End;
  End;
  DirtyAll := True;
  CanvasDirty := True;
End;

{ somme de controle et nombre de points dessines (mode /TEST) }
Procedure CvStats(Var Cnt, Sum : LongInt);
Var K : LongInt;
Begin
  Cnt := 0; Sum := 0;
  For K := 0 To CvW * CvH - 1 Do
    If Fb^[K] <> BgIdx Then
    Begin
      Inc(Cnt);
      Sum := (Sum * 31 + K * 7 + Fb^[K]) And $7FFFFFF;
    End;
End;

{ ==================================================================== }
{ Sortie (anneau de lignes partage entre les deux fils)                 }
{ ==================================================================== }

Var
  OutTxt : Array[0..OutMax - 1] Of String[100];
  OutCol : Array[0..OutMax - 1] Of Byte;
  OutRef : Array[0..OutMax - 1] Of LongInt;   { ligne de l'editeur (erreurs), 0 sinon }
  OutHead, OutCount, OutCols, OutScroll : LongInt;
  OutOpen, OutDirty : Boolean;
  TxtFg, TxtBg : LongInt;              { couleurs VGA du texte de la sortie }
  TestPart : String;

Procedure OutNew(Const S : String; C, Ref : LongInt);
Var I : LongInt;
Begin
  If OutCount < OutMax Then
  Begin
    I := (OutHead + OutCount) Mod OutMax;
    Inc(OutCount);
  End
  Else
  Begin
    I := OutHead;
    OutHead := (OutHead + 1) Mod OutMax;
  End;
  OutTxt[I] := S; OutCol[I] := C; OutRef[I] := Ref;
  OutDirty := True;
End;

{ ligne complete (coupee a la largeur de la sortie) }
Procedure OutLineR(S : String; C, Ref : LongInt);
Var W : LongInt;
Begin
  If TestMode Then
  Begin
    If C = OC_ERR Then Log('!! ' + TestPart + S) Else Log(TestPart + S);
    TestPart := '';
  End;
  If OutOpen And (OutCount > 0) Then
  Begin
    { fin d'une ligne commencee par TAPE }
    W := (OutHead + OutCount - 1) Mod OutMax;
    S := OutTxt[W] + S;
    OutTxt[W] := '';
    Dec(OutCount);
    OutOpen := False;
  End;
  W := MaxL(OutCols, 20);
  Repeat
    OutNew(Copy(S, 1, W), C, Ref);
    Delete(S, 1, W);
  Until S = '';
End;

Procedure OutLine(Const S : String; C : LongInt);
Begin
  OutLineR(S, C, 0);
End;

{ texte sans fin de ligne (TAPE / TYPE) }
Procedure OutPart(S : String);
Var W, I, Room : LongInt;
Begin
  If TestMode Then TestPart := TestPart + S;
  W := MaxL(OutCols, 20);
  While S <> '' Do
  Begin
    If OutOpen And (OutCount > 0) Then
    Begin
      I := (OutHead + OutCount - 1) Mod OutMax;
      Room := W - Length(OutTxt[I]);
      If Room <= 0 Then
      Begin
        OutOpen := False;
        Continue;
      End;
      OutTxt[I] := OutTxt[I] + Copy(S, 1, Room);
      Delete(S, 1, Room);
      OutDirty := True;
    End
    Else
    Begin
      OutNew(Copy(S, 1, W), OC_TEXT, 0);
      Delete(S, 1, W);
      OutOpen := True;
    End;
  End;
End;

Procedure OutClear;
Begin
  OutHead := 0; OutCount := 0; OutOpen := False; OutScroll := 0;
  OutDirty := True;
End;

{ ==================================================================== }
{ Interpreteur Logo : jetons                                            }
{ ==================================================================== }

Const
  TK_WORD = 1; TK_NUM = 2; TK_QUOTE = 3; TK_VAR = 4; TK_LBR = 5; TK_RBR = 6;
  TK_LPAR = 7; TK_RPAR = 8; TK_OP = 9; TK_NEG = 10;
  OP_ADD = 1; OP_SUB = 2; OP_MUL = 3; OP_DIV = 4; OP_POW = 5;
  OP_EQ = 6; OP_LT = 7; OP_GT = 8; OP_LE = 9; OP_GE = 10; OP_NE = 11;
  VK_NONE = 0; VK_NUM = 1; VK_WORD = 2; VK_LIST = 3;
  SRC_ED = 0; SRC_CMD = 1; SRC_FILE = 2;
  PermMax = 40000; DynMax = 12000;
  PoolPerm = 400000; PoolMax = 560000;
  MaxProc = 300; MaxParam = 16;
  MaxGlob = 400; MaxLoc = 3000; MaxVS = 3000; MaxRep = 100;
  StackGuard = 1600000;                { pile du fil : 2 Mo }
  { modes d'execution }
  RM_PROG = 1; RM_SCAN = 2; RM_CMD = 3;

Type
  TTok = Record
    K, Src : LongInt;
    Pr : LongInt;                      { primitive (mot) ou operateur }
    Ln : LongInt;                      { ligne du texte }
    N : Double;
    SO, SL : LongInt;                  { texte dans la reserve }
    M : LongInt;                       { crochet / parenthese correspondant }
    PC, PG : LongInt;                  { procedure en cache et sa generation }
  End;
  TToks = Array[0..PermMax + DynMax] Of TTok;
  PToks = ^TToks;
  TVal = Record
    K : LongInt;
    N : Double;
    S : String;
  End;
  TVals = Array[0..MaxVS] Of TVal;
  PVals = ^TVals;
  TVarRec = Record
    Name : String[31];
    V : TVal;
  End;
  TVarArr = Array[0..MaxLoc] Of TVarRec;
  PVarArr = ^TVarArr;
  TProc = Record
    Name : String[31];
    NP : LongInt;
    PN : Array[0..MaxParam - 1] Of String[31];
    B, E, Ln, Src : LongInt;
    HdrW, EndW : String[8];
  End;
  TProcs = Array[0..MaxProc] Of TProc;
  PProcs = ^TProcs;

Var
  Tk : PToks;
  NPerm, DynTop : LongInt;
  Pool : PBytes;
  PoolTop, PoolDyn : LongInt;
  TokToPerm : Boolean;
  Procs : PProcs;
  NProc, ProcGen : LongInt;
  Glob, Loc : PVarArr;
  NGlob, LocTop, FrameBase : LongInt;
  VS : PVals;
  VSP : LongInt;
  { etat de l'execution }
  TP, CurLim, StmtTok, CurProc, Depth, CurPrimTok : LongInt;
  Err, Ret, RetHasVal, StopAll, Stopped : Boolean;
  RetVal : TVal;
  ErrMsg, ErrProcName, ErrFile, CurFile : String;
  ErrLn, ErrSrc : LongInt;
  RepStk : Array[0..MaxRep] Of LongInt;
  RepDepth : LongInt;
  PollN, YieldT, StackTop : LongInt;
  { echanges avec le fil des fenetres }
  Running, JobDone, StopReq, WaitInput, InputReady, ByeReq, JobScan : Boolean;
  InputText, JobText, EditReq : String;
  JobMode, JobGen, ScannedGen, LayoutReq, ErrEdLine : LongInt;
  JobSrc : PBytes;
  JobLen : LongInt;
  LdBuf : PBytes;
  { primitives }
  PrNm : Array[0..699] Of String[20];
  PrId, PrNext : Array[0..699] Of LongInt;
  PrHash : Array[0..1023] Of LongInt;
  NPrNm : LongInt;
  PAr : Array[0..160] Of LongInt;
  PRep, PVar : Array[0..160] Of Boolean;
  { PO / SAUVE }
  PoN : LongInt;
  PoTxt : Array[0..499] Of String;

Const
  pFD = 1; pBK = 2; pRT = 3; pLT = 4; pHOME = 5; pSETXY = 6; pSETX = 7; pSETY = 8; pSETPOS = 9;
  pSETH = 10; pPU = 11; pPD = 12; pPE = 13; pPX = 14; pPPT = 15; pHT = 16; pST = 17; pCS = 18;
  pCLEAN = 19; pSETPC = 20; pSETBG = 21; pPENCOLORS = 22; pPENSIZE = 23; pCIRCLE = 24; pARC = 25;
  pFILL = 26; pLABEL = 27; pSPEED = 28; pFULLSCR = 29; pSPLITSCR = 30; pTEXTSCR = 31; pWAIT = 32;
  pBSAVE = 33; pBLOAD = 34; pDOT = 35;
  pPRINT = 40; pTYPE = 41; pCT = 43; pTEXTCOLOR = 44; pTEXTBG = 45;
  pREPEAT = 50; pFOREVER = 51; pIF = 52; pIFELSE = 53; pWHILE = 54; pFOR = 55; pOD = 56; pTO = 57;
  pEND = 58; pSTOP = 59; pOUTPUT = 60; pRUN = 61; pMAKE = 62; pLOCAL = 63; pBYE = 64; pRESET = 65;
  pEDIT = 66; pERASE = 67; pERASEFILE = 68; pCATALOG = 69; pSETDISK = 70; pSAVE = 71; pLOAD = 72;
  pPO = 73; pPOTS = 74;
  pPOS = 80; pXCOR = 81; pYCOR = 82; pHEADING = 83; pPENCOLOR = 84; pTOWARDS = 85; pDISTANCE = 86;
  pREAD = 87; pREADLIST = 88; pARG = 89;
  pSUM = 90; pDIFF = 91; pPROD = 92; pQUOT = 93; pREM = 94; pPOWER = 95; pSQRT = 96; pABS = 97;
  pINT = 98; pROUND = 99; pSIN = 100; pCOS = 101; pTAN = 102; pATAN = 103; pEXP = 104; pLN = 105;
  pLOG10 = 106; pPI = 107; pRANDOM = 108; pMINUS = 109;
  pBITAND = 110; pBITOR = 111; pBITXOR = 112; pBITNOT = 113; pALLOPEN = 114;
  pAND = 115; pOR = 116; pNOT = 117; pTRUE = 118; pFALSE = 119;
  pFIRST = 120; pLAST = 121; pBF = 122; pBL = 123; pITEM = 124; pCOUNT = 125; pLIST = 126;
  pSE = 127; pWORD = 128; pFPUT = 129; pLPUT = 130; pEMPTYP = 131; pNUMBERP = 132; pWORDP = 133;
  pLISTP = 134; pEQUALP = 135; pMEMBERP = 136; pTHING = 137; pREPCOUNT = 138; pPICK = 139;
  pSHOWNP = 140; pPENDOWNP = 141;

Function Halted : Boolean;
Begin
  Halted := Err Or Ret Or StopAll;
End;

Function NameHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := (H * 31 + Ord(S[K])) And 1023;
  NameHash := H;
End;

Procedure AddP(Names : String; Id, Ar : LongInt; Rep : Boolean);
Var K : LongInt; W : String;
Begin
  PAr[Id] := Ar; PRep[Id] := Rep; PVar[Id] := False;
  Names := Names + ' ';
  W := '';
  For K := 1 To Length(Names) Do
    If Names[K] = ' ' Then
    Begin
      If (W <> '') And (NPrNm <= High(PrNm)) Then
      Begin
        PrNm[NPrNm] := W; PrId[NPrNm] := Id;
        PrNext[NPrNm] := PrHash[NameHash(W)];
        PrHash[NameHash(W)] := NPrNm;
        Inc(NPrNm);
      End;
      W := '';
    End
    Else W := W + Names[K];
End;

{ numero de la primitive d'un nom en majuscules (0 : aucune) }
Function PrimOf(Const U : String) : LongInt;
Var I : LongInt;
Begin
  PrimOf := 0;
  If (U = '') Or (Length(U) > 20) Then Exit;
  I := PrHash[NameHash(U)];
  While I >= 0 Do
  Begin
    If PrNm[I] = U Then
    Begin
      PrimOf := PrId[I];
      Exit;
    End;
    I := PrNext[I];
  End;
End;

Procedure InitPrims;
Var K : LongInt;
Begin
  NPrNm := 0;
  For K := 0 To 1023 Do PrHash[K] := -1;
  For K := 0 To 160 Do
  Begin
    PAr[K] := 0; PRep[K] := False; PVar[K] := False;
  End;
  { tortue }
  AddP('AV AVANCE AVANCER FD FORWARD MARCHE MARCHER WALK', pFD, 1, False);
  AddP('RE RECULE RECULER ARRIERE BK BACK BACKWARD', pBK, 1, False);
  AddP('TD DROITE DROIT RT RIGHT TR TOURNE TOURNER TURN ROTATE TOURNE-DROITE TOURNEDROITE TOURNER-DROITE ' +
       'TOURNERDROITE TURNRIGHT TURN-RIGHT ROTATE-RIGHT ROTATERIGHT ANGLE', pRT, 1, False);
  AddP('TG GAUCHE LT LEFT TL TOURNE-GAUCHE TOURNEGAUCHE TOURNER-GAUCHE TOURNERGAUCHE TURNLEFT TURN-LEFT ' +
       'ROTATE-LEFT ROTATELEFT', pLT, 1, False);
  AddP('ORIGINE HOME DEBUT BEGIN BEGINNING GOBACK GO-BACK', pHOME, 0, False);
  AddP('FIXEXY SETXY ALLER VA GO', pSETXY, 2, False);
  AddP('FIXEX SETX ALLERX VAX GOX X', pSETX, 1, False);
  AddP('FIXEY SETY ALLERY VAY GOY Y', pSETY, 1, False);
  AddP('FIXEPOS FPOS SETPOS SETPOSITION', pSETPOS, 1, False);
  AddP('FIXECAP FCAP SETHEADING SETH', pSETH, 1, False);
  AddP('LC LEVECRAYON LEVE LEVER LEVER-CRAYON PU PENUP UP HAUT', pPU, 0, False);
  AddP('BC BAISSECRAYON BAISSE BAISSER BAISSER-CRAYON BAISSERCRAYON PD PENDOWN DOWN BAS', pPD, 0, False);
  AddP('GOMME GOMMER PENERASE PE', pPE, 0, False);
  AddP('INVERSE INVERSECRAYON PENREVERSE PX', pPX, 0, False);
  AddP('PEINS PENPAINT PPT', pPPT, 0, False);
  AddP('CT CACHETORTUE CACHE CACHER MASQUER HIDE HIDETURTLE HT', pHT, 0, False);
  AddP('MT MONTRETORTUE MONTRE MONTRER SHOW SHOWTURTLE ST', pST, 0, False);
  AddP('VE VIDEECRAN CS CLEARSCREEN CLEAR CL DRAW', pCS, 0, False);
  AddP('NETTOIE CLEAN ERASEPICT', pCLEAN, 0, False);
  AddP('FCC FIXECOULEURCRAYON COULEUR COLOR SETPC SETPENCOLOR PC', pSETPC, 1, False);
  AddP('FCF FIXECOULEURFOND FOND COULEUR-DE-FOND COULEURDEFOND BACKGROUND BACKCOLOR BACK-COLOR SETBG', pSETBG, 1, False);
  AddP('PENCOLORS COULEURS', pPENCOLORS, 0, False);
  AddP('FTC FIXETAILLECRAYON EPAISSEUR SETPENSIZE SETWIDTH', pPENSIZE, 1, False);
  AddP('CERCLE CIRCLE', pCIRCLE, 1, False);
  AddP('ARC', pARC, 2, False);
  AddP('REMPLIS REMPLIR FILL', pFILL, 0, False);
  AddP('ETIQUETTE ETIQ LABEL STAMPCHAR', pLABEL, 1, False);
  AddP('VITESSE SETSPEED', pSPEED, 1, False);
  AddP('PLEINECRAN FULLSCREEN FS', pFULLSCR, 0, False);
  AddP('ECRANPARTAGE SPLITSCREEN SS', pSPLITSCR, 0, False);
  AddP('ECRANTEXTE TEXTSCREEN TS NODRAW', pTEXTSCR, 0, False);
  AddP('ATTENDS ATTENDRE WAIT', pWAIT, 1, False);
  AddP('BSAVE SAVEPICT SAUVEDESSIN', pBSAVE, 1, False);
  AddP('BLOAD READPICT LOADPICT CHARGEDESSIN', pBLOAD, 1, False);
  AddP('POINT DOT', pDOT, 1, False);
  { texte }
  AddP('ECRIS ECRIRE AFFICHE AFFICHER PRINT PR', pPRINT, 1, False);
  AddP('TAPE TYPE WRITE', pTYPE, 1, False);
  AddP('VT VIDETEXTE CLEARTEXT CLEARTXT', pCT, 0, False);
  AddP('TEXTCOLOR COULEURTEXTE', pTEXTCOLOR, 1, False);
  AddP('TEXTBG FONDTEXTE', pTEXTBG, 1, False);
  { controle }
  AddP('REPETE REPETER REPEAT RECOMMENCE RECOMMENCER', pREPEAT, -1, False);
  AddP('TOUJOURS FOREVER', pFOREVER, -1, False);
  AddP('SI IF', pIF, -1, False);
  AddP('SISINON IFELSE', pIFELSE, -1, False);
  AddP('TANTQUE WHILE', pWHILE, -1, False);
  AddP('FOR', pFOR, -1, False);
  AddP('OD RUOP FINPOUR', pOD, -1, False);
  AddP('POUR TO', pTO, -1, False);
  AddP('FIN END FINI FINIR', pEND, -1, False);
  AddP('STOP STOPPE', pSTOP, 0, False);
  AddP('RETOURNE RENDS OUTPUT OP', pOUTPUT, 1, False);
  AddP('EXECUTE EXEC RUN', pRUN, -1, False);
  AddP('DONNE RELIE MAKE', pMAKE, 2, False);
  AddP('LOCALE LOCAL', pLOCAL, 1, False);
  AddP('AUREVOIR GOODBYE BYE QUITTE QUITTER EXIT', pBYE, 0, False);
  AddP('RESET REINITIALISE', pRESET, 0, False);
  AddP('EDITE EDIT ED', pEDIT, -1, False);
  AddP('EFFACE ERASE ER', pERASE, 1, False);
  AddP('EFFACEFICHIER ERASEFILE', pERASEFILE, 1, False);
  AddP('CATALOGUE CATALOG DIR', pCATALOG, 0, False);
  AddP('FIXEDISQUE SETDISK', pSETDISK, 1, False);
  AddP('SAUVE SAUVER SAVE', pSAVE, 1, False);
  AddP('CHARGE CHARGER LOAD', pLOAD, 1, False);
  AddP('PO IMPRIMEPROC', pPO, 1, False);
  AddP('POTS', pPOTS, 0, False);
  { fonctions }
  AddP('POS POSITION', pPOS, 0, True);
  AddP('POSX XCOR', pXCOR, 0, True);
  AddP('POSY YCOR', pYCOR, 0, True);
  AddP('CAP HEADING', pHEADING, 0, True);
  AddP('COULEURCRAYON PENCOLOR', pPENCOLOR, 0, True);
  AddP('VERS TOWARDS', pTOWARDS, 1, True);
  AddP('DISTANCE', pDISTANCE, 1, True);
  AddP('LIS LISMOT READ READWORD RW', pREAD, 0, True);
  AddP('LISLISTE READLIST RL REQUEST', pREADLIST, 0, True);
  AddP('ARG ARGUMENT', pARG, 1, True);
  AddP('SOMME SUM', pSUM, 2, True);
  AddP('DIFFERENCE', pDIFF, 2, True);
  AddP('PRODUIT PRODUCT', pPROD, 2, True);
  AddP('QUOTIENT', pQUOT, 2, True);
  AddP('RESTE REMAINDER MODULO MOD', pREM, 2, True);
  AddP('PUISSANCE POWER', pPOWER, 2, True);
  AddP('RACINE RAC SQRT', pSQRT, 1, True);
  AddP('ABS', pABS, 1, True);
  AddP('ENT ENTIER INT', pINT, 1, True);
  AddP('ARRONDI ROUND', pROUND, 1, True);
  AddP('SIN', pSIN, 1, True);
  AddP('COS', pCOS, 1, True);
  AddP('TAN', pTAN, 1, True);
  AddP('ATAN ARCTAN', pATAN, 1, True);
  AddP('EXP', pEXP, 1, True);
  AddP('LN LOG', pLN, 1, True);
  AddP('LOG10', pLOG10, 1, True);
  AddP('PI', pPI, 0, True);
  AddP('HASARD ALEA RANDOM', pRANDOM, 1, True);
  AddP('MOINS MINUS', pMINUS, 1, True);
  AddP('BITAND ETBIT', pBITAND, 2, True);
  AddP('BITOR OUBIT', pBITOR, 2, True);
  AddP('BITXOR', pBITXOR, 2, True);
  AddP('BITNOT', pBITNOT, 1, True);
  AddP('ALLOPEN', pALLOPEN, 0, True);
  AddP('ET AND', pAND, 2, True);
  AddP('OU OR', pOR, 2, True);
  AddP('NON NOT', pNOT, 1, True);
  AddP('VRAI TRUE', pTRUE, 0, True);
  AddP('FAUX FALSE', pFALSE, 0, True);
  AddP('PREMIER PREM FIRST', pFIRST, 1, True);
  AddP('DERNIER DER LAST', pLAST, 1, True);
  AddP('SAUFPREMIER SP BUTFIRST BF', pBF, 1, True);
  AddP('SAUFDERNIER SD BUTLAST BL', pBL, 1, True);
  AddP('ELEMENT ITEM', pITEM, 2, True);
  AddP('COMPTE COUNT', pCOUNT, 1, True);
  AddP('LISTE LIST', pLIST, 2, True);
  AddP('PHRASE PH SENTENCE SE', pSE, 2, True);
  AddP('MOT WORD', pWORD, 2, True);
  AddP('METSPREMIER MP FPUT', pFPUT, 2, True);
  AddP('METSDERNIER MD LPUT', pLPUT, 2, True);
  AddP('VIDE? VIDEP EMPTYP EMPTY?', pEMPTYP, 1, True);
  AddP('NOMBRE? NOMBREP NUMBERP NUMBER?', pNUMBERP, 1, True);
  AddP('MOT? MOTP WORDP WORD?', pWORDP, 1, True);
  AddP('LISTE? LISTEP LISTP LIST?', pLISTP, 1, True);
  AddP('EGAL? EGALP EQUALP EQUAL?', pEQUALP, 2, True);
  AddP('MEMBRE? MEMBREP MEMBERP MEMBER?', pMEMBERP, 2, True);
  AddP('CHOSE THING', pTHING, 1, True);
  AddP('COMPTEUR REPCOUNT #', pREPCOUNT, 0, True);
  AddP('HASARDELEMENT PICK', pPICK, 1, True);
  AddP('VISIBLE? SHOWNP', pSHOWNP, 0, True);
  AddP('BAISSE? PENDOWNP', pPENDOWNP, 0, True);
  PVar[pPRINT] := True; PVar[pTYPE] := True; PVar[pLOCAL] := True; PVar[pSUM] := True;
  PVar[pPROD] := True; PVar[pLIST] := True; PVar[pSE] := True; PVar[pWORD] := True;
  PVar[pAND] := True; PVar[pOR] := True;
End;

Procedure SetErrAt(Const M : String; Ln, Src : LongInt);
Begin
  If Err Then Exit;
  Err := True; ErrMsg := M; ErrLn := Ln; ErrSrc := Src; ErrFile := CurFile;
  If (CurProc >= 0) And (CurProc < NProc) Then ErrProcName := Procs^[CurProc].Name Else ErrProcName := '';
End;

Procedure SetErr(Const M : String);
Var T : LongInt;
Begin
  T := StmtTok;
  If (T < 0) Then T := TP;
  If (T >= 0) And (T < PermMax + DynMax) Then SetErrAt(M, Tk^[T].Ln, Tk^[T].Src)
  Else SetErrAt(M, 0, SRC_CMD);
End;

{ texte d'un jeton }
Function TokS(I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  K := MinL(Tk^[I].SL, 255);
  S[0] := Chr(K);
  If K > 0 Then Move(Pool^[Tk^[I].SO], S[1], K);
  TokS := S;
End;

{ texte d'un jeton tel qu'on l'ecrit (avec " ou :) }
Function TokShow(I : LongInt) : String;
Begin
  Case Tk^[I].K Of
    TK_QUOTE : TokShow := '"' + TokS(I);
    TK_VAR : TokShow := ':' + TokS(I);
  Else
    TokShow := TokS(I);
  End;
End;

Function PoolAdd(A, N : LongInt) : LongInt;
Var Lim : LongInt;
Begin
  If TokToPerm Then
  Begin
    Lim := PoolPerm;
    If PoolTop + N > Lim Then
    Begin
      SetErrAt('programme trop long (texte)', 0, SRC_ED);
      PoolAdd := 0;
      Exit;
    End;
    If N > 0 Then Move(Pointer(A)^, Pool^[PoolTop], N);
    PoolAdd := PoolTop;
    PoolTop := PoolTop + N;
  End
  Else
  Begin
    If PoolDyn + N > PoolMax Then
    Begin
      SetErrAt('liste trop longue (m'#130'moire des listes pleine)', 0, SRC_CMD);
      PoolAdd := 0;
      Exit;
    End;
    If N > 0 Then Move(Pointer(A)^, Pool^[PoolDyn], N);
    PoolAdd := PoolDyn;
    PoolDyn := PoolDyn + N;
  End;
End;

{ nouveau jeton (zone permanente ou dynamique) ; -1 si plein }
Function TokNew(K, Ln, Src, A, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  TokNew := -1;
  If TokToPerm Then
  Begin
    If NPerm >= PermMax Then
    Begin
      SetErrAt('programme trop long (plus de ' + IStr(PermMax) + ' mots)', Ln, Src);
      Exit;
    End;
    I := NPerm; Inc(NPerm);
  End
  Else
  Begin
    If DynTop >= PermMax + DynMax Then
    Begin
      SetErrAt('liste trop longue (m'#130'moire des listes pleine)', Ln, Src);
      Exit;
    End;
    I := DynTop; Inc(DynTop);
  End;
  Tk^[I].K := K; Tk^[I].Src := Src; Tk^[I].Pr := 0; Tk^[I].Ln := Ln; Tk^[I].N := 0;
  Tk^[I].SO := PoolAdd(A, N); Tk^[I].SL := N; Tk^[I].M := -1; Tk^[I].PC := -1; Tk^[I].PG := -1;
  TokNew := I;
End;

Function TokEnd : LongInt;
Begin
  If TokToPerm Then TokEnd := NPerm Else TokEnd := DynTop;
End;

Procedure TokDrop(I : LongInt);
Var K, E : LongInt;
Begin
  { retire le jeton I (numero de ligne) : les suivants descendent }
  E := TokEnd;
  For K := I To E - 2 Do Tk^[K] := Tk^[K + 1];
  If TokToPerm Then Dec(NPerm) Else Dec(DynTop);
End;

Function IsWordCh(C : Char) : Boolean;
Begin
  IsWordCh := Not (C In [' ', #9, #10, #13, '[', ']', '(', ')', '+', '*', '/', '=', '<', '>', ';', '^', '"', '-']);
End;

Function IsDigitCh(C : Char) : Boolean;
Begin
  IsDigitCh := (C >= '0') And (C <= '9');
End;

{ decoupe N octets de texte a l'adresse A (lignes CR/LF) ; les jetons
  vont a la fin de la zone choisie (TokToPerm). LineNum : un nombre seul
  en tete de ligne, suivi d'un mot, est un numero de ligne (LOGO.PAS) }
Procedure TokText(A, N, Ln, Src : LongInt; LineNum : Boolean);
Var I, J, K, LnTok, Op, Code, Depth : LongInt; C, D : Char; R : Double; S : String; PrevSp : Boolean;

  Function Ch(P : LongInt) : Char;
  Begin
    If (P >= 0) And (P < N) Then Ch := Chr(RdB(A + P)) Else Ch := #13;
  End;

  Procedure EndLine;
  Begin
    { numero de ligne de LOGO.PAS : "10 AV 100" }
    If LineNum And (Depth = 0) And (LnTok >= 0) And (TokEnd - LnTok >= 2) And (Tk^[LnTok].K = TK_NUM) And
       (Tk^[LnTok + 1].K = TK_WORD) And (Tk^[LnTok].N = Int(Tk^[LnTok].N)) Then TokDrop(LnTok);
    LnTok := -1;
  End;

Begin
  I := 0; LnTok := -1; Depth := 0; PrevSp := True;
  While (I < N) And Not Err Do
  Begin
    C := Ch(I);
    If (C = #13) Or (C = #10) Then
    Begin
      EndLine;
      If (C = #13) And (Ch(I + 1) = #10) Then Inc(I);
      Inc(I); Inc(Ln); PrevSp := True;
      Continue;
    End;
    If (C = ' ') Or (C = #9) Or (C = #26) Or (C = #0) Then
    Begin
      Inc(I); PrevSp := True;
      Continue;
    End;
    If C = ';' Then
    Begin
      While (I < N) And (Ch(I) <> #13) And (Ch(I) <> #10) Do Inc(I);
      Continue;
    End;
    If LnTok < 0 Then LnTok := TokEnd;
    J := -1;
    Case C Of
      '[' : Begin J := TokNew(TK_LBR, Ln, Src, A + I, 1); Inc(I); Inc(Depth); End;
      ']' : Begin J := TokNew(TK_RBR, Ln, Src, A + I, 1); Inc(I); If Depth > 0 Then Dec(Depth); End;
      '(' : Begin J := TokNew(TK_LPAR, Ln, Src, A + I, 1); Inc(I); End;
      ')' : Begin J := TokNew(TK_RPAR, Ln, Src, A + I, 1); Inc(I); End;
      '+', '*', '/', '^', '=', '<', '>' :
        Begin
          K := 1; Op := 0;
          Case C Of
            '+' : Op := OP_ADD; '*' : Op := OP_MUL; '/' : Op := OP_DIV; '^' : Op := OP_POW;
            '=' : Op := OP_EQ;
            '<' : Begin
                    Op := OP_LT;
                    If Ch(I + 1) = '=' Then Begin Op := OP_LE; K := 2; End
                    Else If Ch(I + 1) = '>' Then Begin Op := OP_NE; K := 2; End;
                  End;
            '>' : If Ch(I + 1) = '=' Then Begin Op := OP_GE; K := 2; End Else Op := OP_GT;
          End;
          J := TokNew(TK_OP, Ln, Src, A + I, K);
          If J >= 0 Then Tk^[J].Pr := Op;
          I := I + K;
        End;
      '-' :
        Begin
          D := Ch(I + 1);
          If PrevSp And (IsDigitCh(D) Or (D = '.') Or (D = ':') Or (D = '(')) Then
            J := TokNew(TK_NEG, Ln, Src, A + I, 1)
          Else
          Begin
            J := TokNew(TK_OP, Ln, Src, A + I, 1);
            If J >= 0 Then Tk^[J].Pr := OP_SUB;
          End;
          Inc(I);
        End;
      '"' :
        Begin
          K := I + 1;
          While (K < N) And Not (Ch(K) In [' ', #9, #13, #10, '[', ']', '(', ')']) Do Inc(K);
          J := TokNew(TK_QUOTE, Ln, Src, A + I + 1, K - I - 1);
          I := K;
        End;
      ':' :
        Begin
          K := I + 1;
          While (K < N) And IsWordCh(Ch(K)) Do Inc(K);
          S := '';
          For Op := I + 1 To MinL(K - 1, I + 31) Do S := S + Ch(Op);
          S := UpStr(S);
          J := TokNew(TK_VAR, Ln, Src, LongInt(@S[1]), Length(S));
          I := K;
        End;
    Else
      Begin
        K := I;
        If IsDigitCh(C) Or ((C = '.') And IsDigitCh(Ch(I + 1))) Then
        Begin
          While IsDigitCh(Ch(K)) Do Inc(K);
          If (Ch(K) = '.') Then
          Begin
            Inc(K);
            While IsDigitCh(Ch(K)) Do Inc(K);
          End;
          If (UpCase(Ch(K)) = 'E') And (IsDigitCh(Ch(K + 1)) Or ((Ch(K + 1) In ['+', '-']) And IsDigitCh(Ch(K + 2)))) Then
          Begin
            K := K + 2;
            While IsDigitCh(Ch(K)) Do Inc(K);
          End;
          If Not IsWordCh(Ch(K)) Then
          Begin
            S := '';
            For Op := I To MinL(K - 1, I + 60) Do S := S + Ch(Op);
            Val(S, R, Code);
            If Code <> 0 Then R := 0;
            J := TokNew(TK_NUM, Ln, Src, A + I, K - I);
            If J >= 0 Then Tk^[J].N := R;
            I := K;
            PrevSp := False;
            Continue;
          End;
        End;
        { mot : lettres, chiffres, ponctuation ; "-" entre deux lettres
          (TOURNE-DROITE) }
        K := I;
        While (K < N) And (IsWordCh(Ch(K)) Or ((Ch(K) = '-') And (K > I) And IsWordCh(Ch(K + 1)) And
              Not IsDigitCh(Ch(K + 1)))) Do Inc(K);
        If K = I Then K := I + 1;
        J := TokNew(TK_WORD, Ln, Src, A + I, K - I);
        If J >= 0 Then
        Begin
          S := '';
          For Op := I To MinL(K - 1, I + 30) Do S := S + Ch(Op);
          Tk^[J].Pr := PrimOf(UpStr(S));
        End;
        I := K;
      End;
    End;
    PrevSp := (C = '[') Or (C = '(');
    If J < 0 Then Break;
  End;
  EndLine;
End;

{ crochets et parentheses correspondants dans [A, B) }
Procedure MatchRange(A, B : LongInt);
Var I, D : LongInt; St : Array[0..255] Of LongInt;
Begin
  D := 0;
  For I := A To B - 1 Do
  Begin
    If Err Then Exit;
    Case Tk^[I].K Of
      TK_LBR, TK_LPAR :
        Begin
          If D > 255 Then
          Begin
            SetErrAt('crochets ou parenth'#138'ses trop imbriqu'#130's', Tk^[I].Ln, Tk^[I].Src);
            Exit;
          End;
          St[D] := I; Inc(D);
        End;
      TK_RBR, TK_RPAR :
        Begin
          If D = 0 Then
          Begin
            If Tk^[I].K = TK_RBR Then SetErrAt('"]" sans "["', Tk^[I].Ln, Tk^[I].Src)
            Else SetErrAt('")" sans "("', Tk^[I].Ln, Tk^[I].Src);
            Exit;
          End;
          Dec(D);
          If ((Tk^[I].K = TK_RBR) And (Tk^[St[D]].K <> TK_LBR)) Or ((Tk^[I].K = TK_RPAR) And (Tk^[St[D]].K <> TK_LPAR)) Then
          Begin
            SetErrAt('crochets et parenth'#138'ses m'#130'lang'#130's', Tk^[I].Ln, Tk^[I].Src);
            Exit;
          End;
          Tk^[I].M := St[D]; Tk^[St[D]].M := I;
        End;
    End;
  End;
  If D > 0 Then
  Begin
    I := St[D - 1];
    If Tk^[I].K = TK_LBR Then SetErrAt('"[" sans "]"', Tk^[I].Ln, Tk^[I].Src)
    Else SetErrAt('"(" sans ")"', Tk^[I].Ln, Tk^[I].Src);
  End;
End;

{ ==================================================================== }
{ Procedures et variables                                               }
{ ==================================================================== }

Function FindProc(Const U : String) : LongInt;
Var I : LongInt;
Begin
  FindProc := -1;
  For I := 0 To NProc - 1 Do
    If Procs^[I].Name = U Then
    Begin
      FindProc := I;
      Exit;
    End;
End;

Function ProcOf(T : LongInt) : LongInt;
Begin
  If Tk^[T].PG <> ProcGen Then
  Begin
    Tk^[T].PC := FindProc(UpStr(TokS(T)));
    Tk^[T].PG := ProcGen;
  End;
  ProcOf := Tk^[T].PC;
End;

Function UpWord(T : LongInt) : String;
Begin
  If Tk^[T].K = TK_WORD Then UpWord := UpStr(TokS(T)) Else UpWord := '';
End;

{ POUR i = ... / POUR i TO ... : boucle (forme FOR de LOGO.PAS) }
Function ForForm(I, B : LongInt) : Boolean;
Var W : String;
Begin
  ForForm := False;
  If (I + 2 >= B) Or (Tk^[I + 1].K <> TK_WORD) Then Exit;
  If (Tk^[I + 2].K = TK_OP) And (Tk^[I + 2].Pr = OP_EQ) Then ForForm := True
  Else
  Begin
    W := UpWord(I + 2);
    ForForm := (W = 'TO') Or (W = 'A') Or (W = 'JUSQUA');
  End;
End;

Procedure CopyTok(I : LongInt);
Var J : LongInt;
Begin
  If NPerm >= PermMax Then
  Begin
    SetErrAt('programme trop long', Tk^[I].Ln, Tk^[I].Src);
    Exit;
  End;
  J := NPerm; Inc(NPerm);
  Tk^[J] := Tk^[I];
  Tk^[J].M := -1;
End;

{ separe les definitions POUR ... FIN des instructions de [A, B) (zone
  permanente) ; les instructions sont recopiees dans [TA, TB) }
Procedure ExtractDefs(A, B : LongInt; Var TA, TB : LongInt);
Var I, J, K, Ln, P, Bd : LongInt; Nm : String; Pr : TProc;

  Function LineStart(X : LongInt) : Boolean;
  Begin
    LineStart := (X = A) Or (Tk^[X - 1].Ln <> Tk^[X].Ln);
  End;

Begin
  TokToPerm := True;
  TA := NPerm;
  I := A;
  While (I < B) And Not Err Do
  Begin
    If (Tk^[I].K = TK_WORD) And (Tk^[I].Pr = pTO) And LineStart(I) And Not ForForm(I, B) Then
    Begin
      Ln := Tk^[I].Ln;
      J := I + 1;
      If (J >= B) Or (Tk^[J].Ln <> Ln) Or (Tk^[J].K <> TK_WORD) Then
      Begin
        SetErrAt('nom de proc'#130'dure attendu apr'#138's ' + TokS(I), Ln, Tk^[I].Src);
        Exit;
      End;
      Nm := UpStr(TokS(J));
      If (Length(Nm) > 31) Or (Tk^[J].Pr <> 0) Then
      Begin
        If Tk^[J].Pr <> 0 Then SetErrAt(Nm + ' est une primitive : choisissez un autre nom', Ln, Tk^[I].Src)
        Else SetErrAt('nom de proc'#130'dure trop long : ' + Nm, Ln, Tk^[I].Src);
        Exit;
      End;
      Pr.Name := Nm; Pr.NP := 0; Pr.Ln := Ln; Pr.Src := Tk^[I].Src;
      Pr.HdrW := Copy(UpStr(TokS(I)), 1, 8);
      Inc(J);
      While (J < B) And (Tk^[J].Ln = Ln) Do
      Begin
        If (Tk^[J].K <> TK_VAR) Or (Pr.NP >= MaxParam) Then
        Begin
          SetErrAt('les entr'#130'es de ' + Nm + ' s'''#130'crivent :NOM (' + TokShow(J) + ')', Ln, Tk^[I].Src);
          Exit;
        End;
        Pr.PN[Pr.NP] := TokS(J);
        Inc(Pr.NP);
        Inc(J);
      End;
      Bd := J;
      K := J;
      While (K < B) And Not ((Tk^[K].K = TK_WORD) And LineStart(K) And ((Tk^[K].Pr = pEND) Or
            ((Tk^[K].Pr = pTO) And Not ForForm(K, B)))) Do Inc(K);
      If (K >= B) Or (Tk^[K].Pr = pTO) Then
      Begin
        SetErrAt('FIN (END) manquant pour terminer ' + Nm, Ln, Tk^[I].Src);
        Exit;
      End;
      Pr.B := Bd; Pr.E := K;
      Pr.EndW := Copy(UpStr(TokS(K)), 1, 8);
      MatchRange(Bd, K);
      If Err Then Exit;
      P := FindProc(Nm);
      If P < 0 Then
      Begin
        If NProc >= MaxProc Then
        Begin
          SetErrAt('trop de proc'#130'dures (' + IStr(MaxProc) + ' au plus)', Ln, Tk^[I].Src);
          Exit;
        End;
        P := NProc; Inc(NProc);
      End;
      Procs^[P] := Pr;
      Inc(ProcGen);
      { la ligne de FIN est passee entiere }
      I := K + 1;
      While (I < B) And (Tk^[I].Ln = Tk^[K].Ln) Do Inc(I);
    End
    Else
    Begin
      CopyTok(I);
      Inc(I);
    End;
  End;
  TB := NPerm;
  If Not Err Then MatchRange(TA, TB);
End;

Function VarFindIn(Arr : PVarArr; N : LongInt; Const U : String) : LongInt;
Var I : LongInt;
Begin
  VarFindIn := -1;
  For I := N - 1 DownTo 0 Do
    If Arr^[I].Name = U Then
    Begin
      VarFindIn := I;
      Exit;
    End;
End;

Function VarGet(Const U : String; Var V : TVal) : Boolean;
Var I : LongInt;
Begin
  VarGet := False;
  I := VarFindIn(Loc, LocTop, U);
  If I >= 0 Then
  Begin
    If Loc^[I].V.K = VK_NONE Then Exit;
    V := Loc^[I].V;
    VarGet := True;
    Exit;
  End;
  I := VarFindIn(Glob, NGlob, U);
  If (I >= 0) And (Glob^[I].V.K <> VK_NONE) Then
  Begin
    V := Glob^[I].V;
    VarGet := True;
  End;
End;

Procedure VarSet(Const U : String; Var V : TVal);
Var I : LongInt;
Begin
  I := VarFindIn(Loc, LocTop, U);
  If I >= 0 Then
  Begin
    Loc^[I].V := V;
    Exit;
  End;
  I := VarFindIn(Glob, NGlob, U);
  If I < 0 Then
  Begin
    If NGlob >= MaxGlob Then
    Begin
      SetErr('trop de variables globales (' + IStr(MaxGlob) + ' au plus)');
      Exit;
    End;
    I := NGlob; Inc(NGlob);
    Glob^[I].Name := U;
  End;
  Glob^[I].V := V;
End;

{ ==================================================================== }
{ Valeurs                                                               }
{ ==================================================================== }

Procedure SetNum(Var V : TVal; R : Double);
Begin
  V.K := VK_NUM; V.N := R; V.S := '';
End;

Procedure SetWord(Var V : TVal; Const S : String);
Begin
  V.K := VK_WORD; V.S := S; V.N := 0;
End;

Procedure SetList(Var V : TVal; Const S : String);
Begin
  V.K := VK_LIST; V.S := S; V.N := 0;
End;

Procedure SetBool(Var V : TVal; B : Boolean);
Begin
  If B Then SetWord(V, 'VRAI') Else SetWord(V, 'FAUX');
End;

{ texte d'une valeur ecrite par ECRIS (liste sans ses crochets) }
Function ValStr(Var V : TVal) : String;
Begin
  Case V.K Of
    VK_NUM : ValStr := FmtNum(V.N);
    VK_NONE : ValStr := '';
  Else
    ValStr := V.S;
  End;
End;

{ valeur comme element d'une liste (ou dans un message) }
Function ValElem(Var V : TVal) : String;
Begin
  If V.K = VK_LIST Then ValElem := '[' + V.S + ']' Else ValElem := ValStr(V);
End;

Function StrNum(Const S : String; Var R : Double) : Boolean;
Var C : Integer; T : String;
Begin
  StrNum := False;
  T := TrimS(S);
  If (T = '') Or (Length(T) > 40) Then Exit;
  If Not (IsDigitCh(T[1]) Or (T[1] In ['-', '+', '.'])) Then Exit;
  Val(T, R, C);
  StrNum := (C = 0) And (R < 1.0E300) And (R > -1.0E300);
End;

Function NumOf(Var V : TVal; Var R : Double) : Boolean;
Begin
  NumOf := True;
  If V.K = VK_NUM Then R := V.N
  Else If V.K = VK_WORD Then NumOf := StrNum(V.S, R)
  Else NumOf := False;
End;

{ nombre attendu ; sinon erreur au nom de Who }
Function GetNum(Var V : TVal; Var R : Double; Const Who : String) : Boolean;
Begin
  GetNum := NumOf(V, R);
  If V.K = VK_LIST Then GetNum := False;
  If (V.K = VK_LIST) Or Not NumOf(V, R) Then
  Begin
    R := 0;
    If V.K = VK_NONE Then SetErr(Who + ' : il manque une valeur')
    Else SetErr(Who + ' attend un nombre, pas ' + ValElem(V));
  End;
End;

{ resultat d'un calcul : infini et indetermine refuses }
Function NumOk(R : Double) : Boolean;
Begin
  NumOk := (R < 1.0E300) And (R > -1.0E300);
  If Not ((R < 1.0E300) And (R > -1.0E300)) Then SetErr('nombre trop grand ou ind'#130'termin'#130);
End;

Function TrueOf(Var V : TVal; Var B : Boolean) : Boolean;
Var U : String; R : Double;
Begin
  TrueOf := True;
  U := UpStr(ValStr(V));
  If (U = 'VRAI') Or (U = 'TRUE') Then B := True
  Else If (U = 'FAUX') Or (U = 'FALSE') Then B := False
  Else If NumOf(V, R) Then B := R <> 0
  Else
  Begin
    B := False;
    TrueOf := False;
    SetErr('VRAI ou FAUX attendu, pas ' + ValElem(V));
  End;
End;

{ --- listes (texte : elements separes par des blancs, sous-listes entre
      crochets) --- }

Function LNext(Const S : String; Var I : LongInt; Var It : String) : Boolean;
Var J, D : LongInt;
Begin
  LNext := False;
  While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
  If I > Length(S) Then Exit;
  J := I;
  If S[I] = '[' Then
  Begin
    D := 0;
    Repeat
      If S[J] = '[' Then Inc(D) Else If S[J] = ']' Then Dec(D);
      Inc(J);
    Until (D = 0) Or (J > Length(S));
  End
  Else
    While (J <= Length(S)) And (S[J] <> ' ') And (S[J] <> '[') And (S[J] <> ']') Do Inc(J);
  If J = I Then J := I + 1;
  It := Copy(S, I, J - I);
  I := J;
  LNext := True;
End;

Function LCount(Const S : String) : LongInt;
Var I, N : LongInt; It : String;
Begin
  I := 1; N := 0;
  While LNext(S, I, It) Do Inc(N);
  LCount := N;
End;

Function LItem(Const S : String; N : LongInt; Var It : String) : Boolean;
Var I, K : LongInt;
Begin
  LItem := False;
  I := 1; K := 0;
  While LNext(S, I, It) Do
  Begin
    Inc(K);
    If K = N Then
    Begin
      LItem := True;
      Exit;
    End;
  End;
End;

Procedure ItemVal(Const It : String; Var V : TVal);
Begin
  If (It <> '') And (It[1] = '[') Then SetList(V, Copy(It, 2, Length(It) - 2))
  Else SetWord(V, It);
End;

Function LJoin(Const A, B : String) : String;
Begin
  If A = '' Then LJoin := B
  Else If B = '' Then LJoin := A
  Else LJoin := A + ' ' + B;
End;

{ texte des jetons [A, B) (listes, PO) }
Function TokJoin(A, B : LongInt) : String;
Var S, T : String; I, K, PK : LongInt;
Begin
  S := ''; PK := 0;
  For I := A To B - 1 Do
  Begin
    K := Tk^[I].K;
    T := TokShow(I);
    If (S <> '') And Not ((PK = TK_LBR) Or (PK = TK_LPAR) Or (PK = TK_NEG) Or (K = TK_RBR) Or (K = TK_RPAR)) Then
      S := S + ' ';
    If Length(S) + Length(T) > 255 Then
    Begin
      SetErr('liste trop longue (255 caract'#138'res au plus)');
      TokJoin := S;
      Exit;
    End;
    S := S + T;
    PK := K;
  End;
  TokJoin := S;
End;

Procedure WordUp(Var S : String);
Begin
  S := UpStr(S);
  If (S <> '') And ((S[1] = '"') Or (S[1] = ':')) Then Delete(S, 1, 1);
End;

Function ValEqual(Var A, B : TVal) : Boolean;
Var R1, R2 : Double;
Begin
  If NumOf(A, R1) And NumOf(B, R2) Then ValEqual := Abs(R1 - R2) < 1.0E-9
  Else ValEqual := ((A.K = VK_LIST) = (B.K = VK_LIST)) And (UpStr(ValStr(A)) = UpStr(ValStr(B)));
End;

{ ==================================================================== }
{ Execution                                                             }
{ ==================================================================== }

Procedure EvalExpr(Var V : TVal); Forward;
Procedure RunRange(A, B : LongInt); Forward;
Procedure DoPrim(Pr, T : LongInt; Var V : TVal; Paren : Boolean); Forward;

Function VPush : LongInt;
Begin
  If VSP >= MaxVS - 1 Then
  Begin
    SetErr('expression trop complexe');
    VPush := MaxVS;
    Exit;
  End;
  Inc(VSP);
  VS^[VSP].K := VK_NONE;
  VPush := VSP;
End;

Procedure SleepMs(Ms : LongInt);
Var T : LongInt;
Begin
  While (Ms > 0) And Not StopReq Do
  Begin
    T := MinL(Ms, 20);
    Dummy := DosSleep(T);
    Ms := Ms - T;
  End;
  YieldT := MsCount;
  If StopReq And Not Err Then
  Begin
    Stopped := True;
    SetErr('arr'#136't'#130);
  End;
End;

{ partage du processeur et demande d'arret ; avant chaque instruction }
Procedure Poll;
Var T : LongInt;
Begin
  Inc(PollN);
  If (PollN And 31) = 0 Then
  Begin
    T := MsCount;
    If (T - YieldT >= 25) Or (T < YieldT) Then
    Begin
      Dummy := DosSleep(0);
      YieldT := MsCount;
    End;
  End;
  If StopReq And Not Err Then
  Begin
    Stopped := True;
    SetErr('arr'#136't'#130);
  End;
End;

{ un pas de la tortue : animation selon la vitesse }
Procedure TurtleStep;
Var D : LongInt;
Begin
  CanvasDirty := True;
  D := (10 - SpeedLvl) * 6;
  If D > 0 Then SleepMs(D);
End;

{ entree d'une primitive ou d'une procedure ; Who : jeton du nom }
Procedure EvalArg(Var V : TVal; Who : LongInt);
Begin
  V.K := VK_NONE;
  If Halted Then Exit;
  If (TP >= CurLim) Or (Tk^[TP].K = TK_RPAR) Or (Tk^[TP].K = TK_RBR) Then
  Begin
    SetErr('pas assez d''entr'#130'es pour ' + UpStr(TokS(Who)));
    Exit;
  End;
  EvalExpr(V);
  If Not Halted And (V.K = VK_NONE) Then SetErr(UpStr(TokS(Who)) + ' : une entr'#130'e ne rend pas de valeur');
End;

{ texte d'une liste executee ou evaluee -> jetons dynamiques }
Function ListToks(Var V : TVal; Var A, B : LongInt) : Boolean;
Var S : String; Ln, Src : LongInt;
Begin
  ListToks := False;
  If (V.K <> VK_LIST) And (V.K <> VK_WORD) Then
  Begin
    SetErr('liste d''instructions attendue, pas ' + ValElem(V));
    Exit;
  End;
  S := V.S;
  Ln := 0; Src := SRC_CMD;
  If (StmtTok >= 0) Then
  Begin
    Ln := Tk^[StmtTok].Ln; Src := Tk^[StmtTok].Src;
  End;
  TokToPerm := False;
  A := DynTop;
  If S <> '' Then TokText(LongInt(@S[1]), Length(S), Ln, Src, False);
  B := DynTop;
  MatchRange(A, B);
  ListToks := Not Err;
End;

{ bloc d'instructions : [ ... ] ecrit dans le programme, ou valeur liste }
Function GetBlock(Var A, B : LongInt; Who : LongInt) : Boolean;
Var I : LongInt;
Begin
  GetBlock := False;
  If Halted Then Exit;
  If (TP >= CurLim) Or (Tk^[TP].K = TK_RBR) Or (Tk^[TP].K = TK_RPAR) Then
  Begin
    SetErr(UpStr(TokS(Who)) + ' : liste d''instructions [ ... ] attendue');
    Exit;
  End;
  If Tk^[TP].K = TK_LBR Then
  Begin
    A := TP + 1; B := Tk^[TP].M; TP := B + 1;
    GetBlock := True;
    Exit;
  End;
  I := VPush;
  EvalArg(VS^[I], Who);
  If Not Halted Then GetBlock := ListToks(VS^[I], A, B);
  VSP := I - 1;
End;

{ deux nombres d'une liste [x y] (elements evalues : [:X :Y+10]) }
Function ListXY(Var V : TVal; Var X, Y : Double; Const Who : String) : Boolean;
Var A, B, STP, SLim, MD, MP, I : LongInt;
Begin
  ListXY := False;
  If V.K <> VK_LIST Then
  Begin
    SetErr(Who + ' attend une liste [x y], pas ' + ValElem(V));
    Exit;
  End;
  MD := DynTop; MP := PoolDyn;
  If Not ListToks(V, A, B) Then Exit;
  STP := TP; SLim := CurLim;
  TP := A; CurLim := B;
  I := VPush;
  X := 0; Y := 0;
  If TP < CurLim Then
  Begin
    EvalExpr(VS^[I]);
    If Not Halted And GetNum(VS^[I], X, Who) Then
      If TP < CurLim Then
      Begin
        EvalExpr(VS^[I]);
        If Not Halted Then Dummy := Ord(GetNum(VS^[I], Y, Who));
      End
      Else SetErr(Who + ' attend une liste de deux nombres [x y]');
  End
  Else SetErr(Who + ' attend une liste de deux nombres [x y]');
  If Not Halted And (TP < CurLim) Then SetErr(Who + ' attend une liste de deux nombres [x y]');
  VSP := I - 1;
  TP := STP; CurLim := SLim;
  DynTop := MD; PoolDyn := MP;
  ListXY := Not Halted;
End;

Procedure CallProc(P, T : LongInt; Var V : TVal);
Var Base, K, NP, SaveFB, SaveProc, Probe : LongInt;
Begin
  V.K := VK_NONE;
  If (Depth >= 3000) Or (StackTop - LongInt(@Probe) > StackGuard) Then
  Begin
    SetErr('trop d''appels imbriqu'#130's de ' + Procs^[P].Name + ' (r'#130'cursivit'#130' sans fin ?)');
    Exit;
  End;
  NP := Procs^[P].NP;
  Base := LocTop;
  If LocTop + NP >= MaxLoc Then
  Begin
    SetErr('trop de variables locales (r'#130'cursivit'#130' trop profonde)');
    Exit;
  End;
  For K := 0 To NP - 1 Do
  Begin
    Loc^[LocTop].Name := '';
    Loc^[LocTop].V.K := VK_NONE;
    Inc(LocTop);
    EvalArg(Loc^[LocTop - 1].V, T);
    If Halted Then
    Begin
      LocTop := Base;
      Exit;
    End;
  End;
  For K := 0 To NP - 1 Do Loc^[Base + K].Name := Procs^[P].PN[K];
  SaveFB := FrameBase; SaveProc := CurProc;
  FrameBase := Base; CurProc := P;
  Inc(Depth);
  RunRange(Procs^[P].B, Procs^[P].E);
  Dec(Depth);
  If Ret Then
  Begin
    If RetHasVal And Not Err Then V := RetVal;
    Ret := False; RetHasVal := False;
  End;
  CurProc := SaveProc; FrameBase := SaveFB;
  LocTop := Base;
End;

{ un mot : primitive, procedure, ou variable de LOGO.PAS (X = 5) }
Procedure EvalCall(Var V : TVal; Paren : Boolean);
Var T, P : LongInt;
Begin
  T := TP; Inc(TP);
  V.K := VK_NONE;
  If Tk^[T].Pr > 0 Then DoPrim(Tk^[T].Pr, T, V, Paren)
  Else
  Begin
    P := ProcOf(T);
    If P >= 0 Then CallProc(P, T, V)
    Else If Not VarGet(UpStr(TokS(T)), V) Then SetErr('je ne connais pas ' + UpStr(TokS(T)));
  End;
End;

Procedure EvalPrimary(Var V : TVal);
Var K : LongInt;
Begin
  V.K := VK_NONE;
  If Halted Then Exit;
  If TP >= CurLim Then
  Begin
    SetErr('il manque une valeur');
    Exit;
  End;
  K := Tk^[TP].K;
  Case K Of
    TK_NUM : Begin SetNum(V, Tk^[TP].N); Inc(TP); End;
    TK_QUOTE : Begin SetWord(V, TokS(TP)); Inc(TP); End;
    TK_VAR :
      Begin
        If Not VarGet(TokS(TP), V) Then SetErr(':' + TokS(TP) + ' n''a pas de valeur');
        Inc(TP);
      End;
    TK_LBR :
      Begin
        SetList(V, TokJoin(TP + 1, Tk^[TP].M));
        TP := Tk^[TP].M + 1;
      End;
    TK_LPAR :
      Begin
        Inc(TP);
        If (TP < CurLim) And (Tk^[TP].K = TK_WORD) And (Tk^[TP].Pr > 0) And PVar[Tk^[TP].Pr] Then EvalCall(V, True)
        Else EvalExpr(V);
        If Halted Then Exit;
        If (TP >= CurLim) Or (Tk^[TP].K <> TK_RPAR) Then SetErr('")" attendue')
        Else Inc(TP);
      End;
    TK_WORD : EvalCall(V, False);
  Else
    SetErr(TokS(TP) + ' inattendu');
  End;
End;

Procedure EvalUnary(Var V : TVal);
Var R : Double;
Begin
  If (TP < CurLim) And ((Tk^[TP].K = TK_NEG) Or ((Tk^[TP].K = TK_OP) And (Tk^[TP].Pr = OP_SUB))) Then
  Begin
    Inc(TP);
    EvalUnary(V);
    If Halted Then Exit;
    If GetNum(V, R, '-') Then SetNum(V, -R);
  End
  Else EvalPrimary(V);
End;

Procedure EvalPow(Var V : TVal);
Var I : LongInt; A, B, R : Double;
Begin
  EvalUnary(V);
  If Not Halted And (TP < CurLim) And (Tk^[TP].K = TK_OP) And (Tk^[TP].Pr = OP_POW) Then
  Begin
    Inc(TP);
    I := VPush;
    EvalPow(VS^[I]);
    If Not Halted And GetNum(V, A, '^') And GetNum(VS^[I], B, '^') Then
    Begin
      R := 0;
      If A = 0 Then
      Begin
        If B < 0 Then SetErr('division par z'#130'ro (0 ^ n'#130'gatif)') Else If B = 0 Then R := 1 Else R := 0;
      End
      Else If A > 0 Then
      Begin
        If B * Ln(A) > 690 Then SetErr('nombre trop grand') Else R := Exp(B * Ln(A));
      End
      Else If B = Int(B) Then
      Begin
        If B * Ln(-A) > 690 Then SetErr('nombre trop grand')
        Else
        Begin
          R := Exp(B * Ln(-A));
          If Frac(B / 2) <> 0 Then R := -R;
        End;
      End
      Else SetErr('puissance non enti'#138're d''un nombre n'#130'gatif');
      If Not Err Then SetNum(V, R);
    End;
    VSP := I - 1;
  End;
End;

Procedure EvalMul(Var V : TVal);
Var I, Op : LongInt; A, B : Double;
Begin
  EvalPow(V);
  While Not Halted And (TP < CurLim) And (Tk^[TP].K = TK_OP) And ((Tk^[TP].Pr = OP_MUL) Or (Tk^[TP].Pr = OP_DIV)) Do
  Begin
    Op := Tk^[TP].Pr; Inc(TP);
    I := VPush;
    EvalPow(VS^[I]);
    If Not Halted And GetNum(V, A, '*/') And GetNum(VS^[I], B, '*/') Then
    Begin
      If Op = OP_MUL Then
      Begin
        If (Abs(A) > 1.0E150) And (Abs(B) > 1.0E150) Then SetErr('nombre trop grand') Else SetNum(V, A * B);
      End
      Else If B = 0 Then SetErr('division par z'#130'ro')
      Else If (Abs(B) < 1.0E-150) And (Abs(A) > 1.0E150) Then SetErr('nombre trop grand')
      Else SetNum(V, A / B);
      If Not Err Then Dummy := Ord(NumOk(V.N));
    End;
    VSP := I - 1;
  End;
End;

Procedure EvalAdd(Var V : TVal);
Var I, Op : LongInt; A, B : Double;
Begin
  EvalMul(V);
  While Not Halted And (TP < CurLim) And (Tk^[TP].K = TK_OP) And ((Tk^[TP].Pr = OP_ADD) Or (Tk^[TP].Pr = OP_SUB)) Do
  Begin
    Op := Tk^[TP].Pr; Inc(TP);
    I := VPush;
    EvalMul(VS^[I]);
    If Not Halted And GetNum(V, A, '+') And GetNum(VS^[I], B, '+') Then
    Begin
      If Op = OP_ADD Then SetNum(V, A + B) Else SetNum(V, A - B);
      Dummy := Ord(NumOk(V.N));
    End;
    VSP := I - 1;
  End;
End;

Procedure EvalExpr(Var V : TVal);
Var I, Op : LongInt; A, B : Double; Res : Boolean; SA, SB : String;
Begin
  EvalAdd(V);
  While Not Halted And (TP < CurLim) And (Tk^[TP].K = TK_OP) And (Tk^[TP].Pr >= OP_EQ) Do
  Begin
    Op := Tk^[TP].Pr; Inc(TP);
    I := VPush;
    EvalAdd(VS^[I]);
    If Not Halted Then
    Begin
      If (V.K = VK_NONE) Or (VS^[I].K = VK_NONE) Then SetErr('il manque une valeur pour la comparaison')
      Else
      Begin
        If NumOf(V, A) And NumOf(VS^[I], B) Then
          Case Op Of
            OP_EQ : Res := Abs(A - B) < 1.0E-9;
            OP_NE : Res := Abs(A - B) >= 1.0E-9;
            OP_LT : Res := A < B;
            OP_GT : Res := A > B;
            OP_LE : Res := A <= B;
          Else
            Res := A >= B;
          End
        Else
        Begin
          SA := UpStr(ValElem(V)); SB := UpStr(ValElem(VS^[I]));
          Case Op Of
            OP_EQ : Res := SA = SB;
            OP_NE : Res := SA <> SB;
            OP_LT : Res := SA < SB;
            OP_GT : Res := SA > SB;
            OP_LE : Res := SA <= SB;
          Else
            Res := SA >= SB;
          End;
        End;
        SetBool(V, Res);
      End;
    End;
    VSP := I - 1;
  End;
End;

{ valeur non utilisee au niveau d'une instruction }
Procedure Unused(Var V : TVal; T : LongInt);
Var Pr : LongInt;
Begin
  Pr := 0;
  If Tk^[T].K = TK_WORD Then Pr := Tk^[T].Pr;
  If ((Tk^[T].Src = SRC_CMD) And (CurProc < 0)) Or (Pr = pPOS) Or (Pr = pXCOR) Or (Pr = pYCOR) Or (Pr = pHEADING) Then
  Begin
    If V.K = VK_LIST Then OutLine('[' + V.S + ']', OC_TEXT) Else OutLine(ValStr(V), OC_TEXT);
  End
  Else SetErr('que faire de ' + ValElem(V) + ' ?');
End;

Procedure DoAssign;
Var I : LongInt; U : String;
Begin
  U := Copy(UpStr(TokS(TP)), 1, 31);
  TP := TP + 2;
  I := VPush;
  EvalArg(VS^[I], TP - 2);
  If Not Halted Then VarSet(U, VS^[I]);
  VSP := I - 1;
End;

Procedure ExecInstr;
Var SaveStmt, I : LongInt;
Begin
  Poll;
  If Halted Then Exit;
  SaveStmt := StmtTok; StmtTok := TP;
  { X = valeur : affectation de LOGO.PAS }
  If (Tk^[TP].K = TK_WORD) And (TP + 1 < CurLim) And (Tk^[TP + 1].K = TK_OP) And (Tk^[TP + 1].Pr = OP_EQ) Then
  Begin
    DoAssign;
    StmtTok := SaveStmt;
    Exit;
  End;
  I := VPush;
  EvalExpr(VS^[I]);
  If Not Halted And (VS^[I].K <> VK_NONE) Then Unused(VS^[I], StmtTok);
  VSP := I - 1;
  StmtTok := SaveStmt;
End;

Procedure RunRange(A, B : LongInt);
Var STP, SLim : LongInt;
Begin
  STP := TP; SLim := CurLim;
  TP := A; CurLim := B;
  While (TP < B) And Not Halted Do ExecInstr;
  TP := STP; CurLim := SLim;
End;

{ ==================================================================== }
{ Primitives                                                            }
{ ==================================================================== }

{ texte d'une procedure (PO, SAUVE) dans PoTxt }
Procedure PoProc(P : LongInt);
Var S : String; I, A, Ln : LongInt;
Begin
  S := Procs^[P].HdrW + ' ' + Procs^[P].Name;
  For I := 0 To Procs^[P].NP - 1 Do S := S + ' :' + Procs^[P].PN[I];
  If PoN <= High(PoTxt) Then Begin PoTxt[PoN] := S; Inc(PoN); End;
  A := Procs^[P].B;
  While A < Procs^[P].E Do
  Begin
    Ln := Tk^[A].Ln;
    I := A;
    While (I < Procs^[P].E) And (Tk^[I].Ln = Ln) Do Inc(I);
    S := TokJoin(A, I);
    If PoN <= High(PoTxt) Then Begin PoTxt[PoN] := '  ' + S; Inc(PoN); End;
    A := I;
  End;
  If PoN <= High(PoTxt) Then Begin PoTxt[PoN] := Procs^[P].EndW; Inc(PoN); End;
End;

Function ColorOf(Var V : TVal; Var C : LongInt; Const Who : String) : Boolean;
Var R : Double; U : String; X, Y : Double; I : LongInt; It : String; RGB : Array[0..2] Of Double;
Begin
  ColorOf := False;
  If V.K = VK_LIST Then
  Begin
    If LCount(V.S) <> 3 Then
    Begin
      SetErr(Who + ' : liste [rouge vert bleu] attendue');
      Exit;
    End;
    For I := 1 To 3 Do
    Begin
      Dummy := Ord(LItem(V.S, I, It));
      If Not StrNum(It, RGB[I - 1]) Then
      Begin
        SetErr(Who + ' : nombre attendu dans [rouge vert bleu]');
        Exit;
      End;
    End;
    C := NearColor(Round(RGB[0]) And 255, Round(RGB[1]) And 255, Round(RGB[2]) And 255);
    ColorOf := True;
    Exit;
  End;
  If NumOf(V, R) Then
  Begin
    C := Round(R) And 15;
    ColorOf := True;
    Exit;
  End;
  U := UpStr(V.S);
  C := -1;
  If (U = 'NOIR') Or (U = 'BLACK') Then C := 0
  Else If (U = 'BLEU') Or (U = 'BLUE') Then C := 1
  Else If (U = 'VERT') Or (U = 'GREEN') Then C := 2
  Else If U = 'CYAN' Then C := 3
  Else If (U = 'ROUGE') Or (U = 'RED') Then C := 4
  Else If (U = 'MAGENTA') Or (U = 'VIOLET') Or (U = 'PURPLE') Then C := 5
  Else If (U = 'BRUN') Or (U = 'MARRON') Or (U = 'BROWN') Or (U = 'ORANGE') Then C := 6
  Else If (U = 'GRISCLAIR') Or (U = 'GRIS') Or (U = 'LIGHTGRAY') Or (U = 'GRAY') Or (U = 'GREY') Then C := 7
  Else If (U = 'GRISFONCE') Or (U = 'DARKGRAY') Then C := 8
  Else If (U = 'BLEUCLAIR') Or (U = 'LIGHTBLUE') Then C := 9
  Else If (U = 'VERTCLAIR') Or (U = 'LIGHTGREEN') Then C := 10
  Else If (U = 'CYANCLAIR') Or (U = 'LIGHTCYAN') Then C := 11
  Else If (U = 'ROUGECLAIR') Or (U = 'ROSE') Or (U = 'LIGHTRED') Or (U = 'PINK') Then C := 12
  Else If (U = 'MAGENTACLAIR') Or (U = 'LIGHTMAGENTA') Then C := 13
  Else If (U = 'JAUNE') Or (U = 'YELLOW') Then C := 14
  Else If (U = 'BLANC') Or (U = 'WHITE') Then C := 15;
  If C < 0 Then
  Begin
    SetErr(Who + ' : couleur inconnue ' + V.S + ' (0 a 15, nom ou [r v b])');
    C := 0;
    Exit;
  End;
  ColorOf := True;
End;

Procedure TurtleReset;
Begin
  PenColor := 0; PenSize := 1; PenMode := 0; PenIsDown := True; TurtleShown := True;
  SetBg(15);
  TX := 0; TY := 0; TH := 0;
  CvClear;
End;

Function ArcTan2(Y, X : Double) : Double;
Var R : Double;
Begin
  If X > 0 Then R := ArcTan(Y / X)
  Else If X < 0 Then
  Begin
    If Y >= 0 Then R := ArcTan(Y / X) + Pi Else R := ArcTan(Y / X) - Pi;
  End
  Else If Y > 0 Then R := Pi / 2
  Else If Y < 0 Then R := -Pi / 2
  Else R := 0;
  ArcTan2 := R;
End;

{ ligne tapee dans la ligne de commande (LIS, LISLISTE) }
Function ReadInput(Var S : String) : Boolean;
Begin
  ReadInput := False;
  S := '';
  If TestMode Then
  Begin
    OutLine('(LIS : pas de saisie en mode /TEST, r'#130'ponse vide)', OC_INFO);
    ReadInput := True;
    Exit;
  End;
  InputReady := False;
  WaitInput := True;
  OutDirty := True;
  While Not InputReady And Not StopReq Do Dummy := DosSleep(50);
  WaitInput := False;
  OutDirty := True;
  YieldT := MsCount;
  If Not InputReady Then
  Begin
    Stopped := True;
    SetErr('arr'#136't'#130);
    Exit;
  End;
  InputReady := False;
  S := InputText;
  ReadInput := True;
End;

Procedure ListDir;
Var H, N, Rc, Off, K, Cnt : LongInt; S, Line : String; FB : Array[0..4095] Of Byte;
Begin
  OutLine('R'#130'pertoire ' + CurDir, OC_INFO);
  Line := ''; Cnt := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z(CurDir + '*.*'), LongInt(@H), $37, LongInt(@FB), SizeOf(FB), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      S := '';
      For K := 0 To RdB(LongInt(@FB) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FB) + Off + 29 + K));
      If (RdB(LongInt(@FB) + Off + 24) And $10) <> 0 Then
      Begin
        If (S <> '.') And (S <> '..') Then S := '[' + S + ']' Else S := '';
      End
      Else If (Pos('.LGO', UpStr(S)) = 0) And (Pos('.BMP', UpStr(S)) = 0) Then S := '';
      If S <> '' Then
      Begin
        While Length(S) < 15 Do S := S + ' ';
        If Length(Line) + Length(S) > MaxL(OutCols, 20) Then
        Begin
          OutLine(Line, OC_TEXT);
          Line := '';
        End;
        Line := Line + S;
        Inc(Cnt);
      End;
      Dec(N);
      K := RdW(LongInt(@FB) + Off);
      If K = 0 Then N := 0 Else Off := Off + K;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FB), SizeOf(FB), LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  If Line <> '' Then OutLine(Line, OC_TEXT);
  If Cnt = 0 Then OutLine('(aucun fichier .LGO ni .BMP)', OC_TEXT);
End;

{ CHARGE "fichier : procedures du fichier + instructions executees }
Procedure LoadAndRun(N : String);
Var Len, A, B, TA, TB, Ln0 : LongInt; SvFile : String;
Begin
  N := SmpFile(N);
  N := FullName(N, '.LGO');
  If LdBuf = Nil Then LdBuf := BigMem(EdMax + 16);
  Len := ReadWhole(N, LdBuf, EdMax);
  If Len < 0 Then
  Begin
    SetErr('fichier introuvable : ' + N);
    Exit;
  End;
  SvFile := CurFile; CurFile := N;
  TokToPerm := True;
  A := NPerm;
  Ln0 := 1;
  TokText(LongInt(LdBuf), Len, Ln0, SRC_FILE, True);
  B := NPerm;
  If Not Err Then ExtractDefs(A, B, TA, TB);
  If Not Err Then RunRange(TA, TB);
  If Not Err Then CurFile := SvFile;
End;

Function SaveProcs(N : String) : Boolean;
Var P, K, L : LongInt;
Begin
  SaveProcs := False;
  If LdBuf = Nil Then LdBuf := BigMem(EdMax + 16);
  L := 0;
  For P := 0 To NProc - 1 Do
  Begin
    PoN := 0;
    PoProc(P);
    For K := 0 To PoN - 1 Do
      If L + Length(PoTxt[K]) + 2 < EdMax Then
      Begin
        If PoTxt[K] <> '' Then Move(PoTxt[K][1], LdBuf^[L], Length(PoTxt[K]));
        L := L + Length(PoTxt[K]);
        LdBuf^[L] := 13; LdBuf^[L + 1] := 10; L := L + 2;
      End;
    If L + 2 < EdMax Then
    Begin
      LdBuf^[L] := 13; LdBuf^[L + 1] := 10; L := L + 2;
    End;
  End;
  SaveProcs := WriteWhole(N, LongInt(LdBuf), L);
End;

Function ArgStr(Var V : TVal) : String;
Var S : String;
Begin
  S := ValStr(V);
  WordUp(S);
  ArgStr := Copy(S, 1, 31);
End;

{ boucle FOR i = a TO b (STEP s) DO ... OD, ou [...] (forme de LOGO.PAS) }
Procedure DoForPascal(T : LongInt);
Var Nm : String; I, A, B, K, D, MD, MP, AfterT : LongInt; R1, R2, St, X : Double; HasStep : Boolean; W : String;
Begin
  If (TP >= CurLim) Or Not (Tk^[TP].K In [TK_WORD, TK_VAR, TK_QUOTE]) Then
  Begin
    SetErr(UpStr(TokS(T)) + ' : nom de la variable de boucle attendu');
    Exit;
  End;
  Nm := Copy(UpStr(TokS(TP)), 1, 31);
  Inc(TP);
  I := VPush;
  R1 := 0;
  If (TP < CurLim) And (Tk^[TP].K = TK_OP) And (Tk^[TP].Pr = OP_EQ) Then
  Begin
    Inc(TP);
    EvalArg(VS^[I], T);
    If Not Halted Then Dummy := Ord(GetNum(VS^[I], R1, 'FOR'));
  End;
  W := '';
  If TP < CurLim Then W := UpWord(TP);
  If Not Halted And Not ((W = 'TO') Or (W = 'A') Or (W = 'JUSQUA')) Then SetErr('mot TO (ou A) attendu dans FOR');
  If Halted Then Begin VSP := I - 1; Exit; End;
  Inc(TP);
  EvalArg(VS^[I], T);
  If Not Halted Then Dummy := Ord(GetNum(VS^[I], R2, 'FOR'));
  HasStep := False; St := 1;
  If Not Halted And (TP < CurLim) And ((UpWord(TP) = 'STEP') Or (UpWord(TP) = 'PAS')) Then
  Begin
    Inc(TP);
    EvalArg(VS^[I], T);
    If Not Halted Then Dummy := Ord(GetNum(VS^[I], St, 'FOR'));
    HasStep := True;
  End;
  VSP := I - 1;
  If Halted Then Exit;
  If Not HasStep And (R2 < R1) And (UpWord(T) <> 'FOR') Then St := -1;
  If St = 0 Then
  Begin
    SetErr('FOR : le pas ne peut pas '#136'tre nul');
    Exit;
  End;
  MD := DynTop; MP := PoolDyn;
  W := '';
  If TP < CurLim Then W := UpWord(TP);
  If (W = 'DO') Or (W = 'FAIRE') Then
  Begin
    Inc(TP);
    A := TP; K := TP; D := 0;
    While K < CurLim Do
    Begin
      W := UpWord(K);
      If (W = 'DO') Or (W = 'FAIRE') Then Inc(D)
      Else If (Tk^[K].K = TK_WORD) And (Tk^[K].Pr = pOD) Then
      Begin
        If D = 0 Then Break;
        Dec(D);
      End;
      Inc(K);
    End;
    If K >= CurLim Then
    Begin
      SetErr('OD (fin de la boucle FOR) manquant');
      Exit;
    End;
    B := K; AfterT := K + 1;
  End
  Else
  Begin
    If Not GetBlock(A, B, T) Then Exit;
    AfterT := TP;
  End;
  X := R1;
  While Not Halted And (((St > 0) And (X <= R2 + 1.0E-9)) Or ((St < 0) And (X >= R2 - 1.0E-9))) Do
  Begin
    I := VPush;
    SetNum(VS^[I], X);
    VarSet(Nm, VS^[I]);
    VSP := I - 1;
    RunRange(A, B);
    X := X + St;
    Poll;
  End;
  TP := AfterT;
  DynTop := MD; PoolDyn := MP;
End;

Procedure DoPrim(Pr, T : LongInt; Var V : TVal; Paren : Boolean);
Var Base, NA, K, I, A, B, MD, MP, CondA, CondB : LongInt; R, R2, X, Y : Double; S, S2, It, Nm : String;
    Bo, Bo2, CondList : Boolean;

  Function Num(K : LongInt) : Double;
  Var Q : Double;
  Begin
    Q := 0;
    If Not Halted Then Dummy := Ord(GetNum(VS^[Base + K], Q, UpStr(TokS(T))));
    Num := Q;
  End;

  Function Coord(K : LongInt) : Double;
  Var Q : Double;
  Begin
    Q := Num(K);
    If Not Halted And ((Q > 1.0E7) Or (Q < -1.0E7)) Then SetErr(UpStr(TokS(T)) + ' : nombre trop grand pour la tortue');
    Coord := Q;
  End;

Begin
  V.K := VK_NONE;
  Base := VSP + 1; NA := 0;
  MD := DynTop; MP := PoolDyn;
  If PAr[Pr] >= 0 Then
  Begin
    If Paren And PVar[Pr] Then
    Begin
      While Not Halted And (TP < CurLim) And (Tk^[TP].K <> TK_RPAR) Do
      Begin
        I := VPush;
        EvalArg(VS^[I], T);
        Inc(NA);
      End;
    End
    Else
      For K := 1 To PAr[Pr] Do
      Begin
        I := VPush;
        EvalArg(VS^[I], T);
        Inc(NA);
        If Halted Then Break;
      End;
    If Halted Then
    Begin
      VSP := Base - 1;
      Exit;
    End;
  End;
  CurPrimTok := T;
  Case Pr Of
    { --- tortue --- }
    pFD : Begin R := Coord(0); If Not Halted Then Begin TurtleFd(R); TurtleStep; End; End;
    pBK : Begin R := Coord(0); If Not Halted Then Begin TurtleFd(-R); TurtleStep; End; End;
    pRT : Begin R := Coord(0); If Not Halted Then Begin TH := TH + R; NormHeading; CanvasDirty := True; End; End;
    pLT : Begin R := Coord(0); If Not Halted Then Begin TH := TH - R; NormHeading; CanvasDirty := True; End; End;
    pHOME : Begin TurtleTo(0, 0); TH := 0; TurtleStep; End;
    pSETXY : Begin X := Coord(0); Y := Coord(1); If Not Halted Then Begin TurtleTo(X, Y); TurtleStep; End; End;
    pSETX : Begin X := Coord(0); If Not Halted Then Begin TurtleTo(X, TY); TurtleStep; End; End;
    pSETY : Begin Y := Coord(0); If Not Halted Then Begin TurtleTo(TX, Y); TurtleStep; End; End;
    pSETPOS :
      If ListXY(VS^[Base], X, Y, UpStr(TokS(T))) Then
        If (Abs(X) > 1.0E7) Or (Abs(Y) > 1.0E7) Then SetErr('position trop grande')
        Else Begin TurtleTo(X, Y); TurtleStep; End;
    pSETH : Begin R := Num(0); If Not Halted Then Begin TH := R; NormHeading; CanvasDirty := True; End; End;
    pPU : PenIsDown := False;
    pPD : PenIsDown := True;
    pPE : Begin PenMode := 1; PenIsDown := True; End;
    pPX : Begin PenMode := 2; PenIsDown := True; End;
    pPPT : Begin PenMode := 0; PenIsDown := True; End;
    pHT : Begin TurtleShown := False; CanvasDirty := True; End;
    pST : Begin TurtleShown := True; CanvasDirty := True; End;
    pCS : Begin CvClear; TX := 0; TY := 0; TH := 0; End;
    pCLEAN : CvClear;
    pSETPC : If ColorOf(VS^[Base], K, UpStr(TokS(T))) Then PenColor := K;
    pSETBG : If ColorOf(VS^[Base], K, UpStr(TokS(T))) Then SetBg(K);
    pPENCOLORS :
      For K := 0 To 15 Do OutLine(IStr(K) + ' ' + ColName[K], OC_TEXT);
    pPENSIZE :
      Begin
        If VS^[Base].K = VK_LIST Then
        Begin
          If LItem(VS^[Base].S, 1, It) And StrNum(It, R) Then SetNum(VS^[Base], R);
        End;
        R := Num(0);
        If Not Halted Then PenSize := MaxL(1, MinL(20, Round(R)));
      End;
    pCIRCLE :
      Begin
        R := Coord(0);
        If Not Halted Then Begin TurtleArc(360, R); TurtleStep; End;
      End;
    pARC :
      Begin
        R := Num(0); R2 := Coord(1);
        If Not Halted Then
        Begin
          If R > 3600 Then R := 3600;
          If R < -3600 Then R := -3600;
          TurtleArc(R, R2); TurtleStep;
        End;
      End;
    pFILL : Begin TurtleFill; TurtleStep; End;
    pLABEL :
      Begin
        If Not TurtleLabel(ValStr(VS^[Base])) Then OutLine('(ETIQUETTE : police indisponible)', OC_INFO);
        TurtleStep;
      End;
    pSPEED : Begin R := Num(0); If Not Halted Then SpeedLvl := MaxL(0, MinL(10, Round(R))); End;
    pFULLSCR : LayoutReq := 1;
    pSPLITSCR : LayoutReq := 0;
    pTEXTSCR : LayoutReq := 2;
    pWAIT :
      Begin
        R := Num(0);
        If Not Halted Then
        Begin
          If R > 60 * 3600 Then R := 60 * 3600;
          CanvasDirty := True;
          If R > 0 Then SleepMs(Round(R * 1000 / 60));
        End;
      End;
    pBSAVE :
      Begin
        S := FullName(ValStr(VS^[Base]), '.BMP');
        If S = '' Then SetErr('BSAVE : nom de fichier attendu')
        Else If SaveBmp(S) Then OutLine('Dessin enregistr'#130' dans ' + S, OC_INFO)
        Else SetErr('impossible d'''#130'crire ' + S);
      End;
    pBLOAD :
      Begin
        S := FullName(ValStr(VS^[Base]), '.BMP');
        If (S <> '') And Not FileExists(S) And FileExists(SmpDir + '\' + BaseName(S)) Then S := SmpDir + '\' + BaseName(S);
        S2 := LoadBmp(S);
        If S2 <> '' Then SetErr(S2);
      End;
    pDOT :
      If ListXY(VS^[Base], X, Y, UpStr(TokS(T))) Then
        If (Abs(X) < 1.0E5) And (Abs(Y) < 1.0E5) Then
        Begin
          Dot(Round(X) + OrgX, Round(Y) + OrgY);
          CanvasDirty := True;
        End;
    { --- texte --- }
    pPRINT, pTYPE :
      Begin
        S := '';
        For K := 0 To NA - 1 Do
        Begin
          If K > 0 Then S := S + ' ';
          S := S + ValStr(VS^[Base + K]);
        End;
        If Pr = pPRINT Then OutLine(S, OC_TEXT) Else OutPart(S);
      End;
    pCT : OutClear;
    pTEXTCOLOR : If ColorOf(VS^[Base], K, UpStr(TokS(T))) Then Begin TxtFg := K; OutDirty := True; End;
    pTEXTBG : If ColorOf(VS^[Base], K, UpStr(TokS(T))) Then Begin TxtBg := K; OutDirty := True; End;
    { --- controle --- }
    pREPEAT :
      Begin
        I := VPush;
        EvalArg(VS^[I], T);
        If Not Halted Then Dummy := Ord(GetNum(VS^[I], R, UpStr(TokS(T))));
        VSP := I - 1;
        If Not Halted And GetBlock(A, B, T) Then
        Begin
          If R > 2.0E9 Then R := 2.0E9;
          If RepDepth >= MaxRep Then SetErr('REPETE trop imbriqu'#130's')
          Else
          Begin
            Inc(RepDepth);
            K := 1;
            While (K <= Round(R)) And Not Halted Do
            Begin
              RepStk[RepDepth] := K;
              RunRange(A, B);
              Inc(K);
            End;
            Dec(RepDepth);
          End;
        End;
      End;
    pFOREVER :
      If GetBlock(A, B, T) Then
      Begin
        If RepDepth >= MaxRep Then SetErr('TOUJOURS trop imbriqu'#130's')
        Else
        Begin
          Inc(RepDepth);
          K := 1;
          While Not Halted Do
          Begin
            RepStk[RepDepth] := K;
            RunRange(A, B);
            Inc(K);
            Poll;
          End;
          Dec(RepDepth);
        End;
      End;
    pIF, pIFELSE :
      Begin
        I := VPush;
        EvalArg(VS^[I], T);
        Bo := False;
        If Not Halted Then Dummy := Ord(TrueOf(VS^[I], Bo));
        VSP := I - 1;
        If Halted Then
        Begin
          DynTop := MD; PoolDyn := MP;
          Exit;
        End;
        S := '';
        If TP < CurLim Then S := UpWord(TP);
        If (Pr = pIF) And ((S = 'THEN') Or (S = 'ALORS')) Then
        Begin
          { SI cond ALORS ... SINON ... (jusqu'a la fin de la ligne) }
          Inc(TP);
          A := TP; K := TP;
          While (K < CurLim) And (Tk^[K].Ln = Tk^[T].Ln) And (UpWord(K) <> 'ELSE') And (UpWord(K) <> 'SINON') Do
            If Tk^[K].K = TK_LBR Then K := Tk^[K].M + 1 Else Inc(K);
          B := K; CondA := K; CondB := K;
          If (K < CurLim) And (Tk^[K].Ln = Tk^[T].Ln) Then
          Begin
            CondA := K + 1; CondB := CondA;
            While (CondB < CurLim) And (Tk^[CondB].Ln = Tk^[T].Ln) Do
              If Tk^[CondB].K = TK_LBR Then CondB := Tk^[CondB].M + 1 Else Inc(CondB);
          End;
          If CondB > CurLim Then CondB := CurLim;
          If B > CurLim Then B := CurLim;
          TP := MaxL(B, CondB);
          If Bo Then RunRange(A, B) Else RunRange(CondA, CondB);
        End
        Else If GetBlock(A, B, T) Then
        Begin
          CondA := 0; CondB := 0; Bo2 := False;
          If (TP < CurLim) And ((UpWord(TP) = 'SINON') Or (UpWord(TP) = 'ELSE')) Then Inc(TP);
          If (Pr = pIFELSE) Or ((TP < CurLim) And (Tk^[TP].K = TK_LBR)) Then
          Begin
            Bo2 := GetBlock(CondA, CondB, T);
            If Not Bo2 Then
            Begin
              DynTop := MD; PoolDyn := MP;
              Exit;
            End;
          End;
          If Bo Then RunRange(A, B)
          Else If Bo2 Then RunRange(CondA, CondB);
        End;
      End;
    pWHILE :
      Begin
        CondList := (TP < CurLim) And (Tk^[TP].K = TK_LBR);
        I := VPush;
        If CondList Then
        Begin
          CondA := TP + 1; CondB := Tk^[TP].M; TP := CondB + 1;
        End
        Else
        Begin
          CondA := TP;
          EvalArg(VS^[I], T);
          CondB := TP;
        End;
        If Not Halted And GetBlock(A, B, T) Then
        Begin
          K := TP;
          Bo := True;
          While Not Halted Do
          Begin
            If CondList Or Not Bo Then
            Begin
              TP := CondA;
              If CondList Then
              Begin
                X := CurLim; CurLim := CondB;
                EvalArg(VS^[I], T);
                CurLim := Round(X);
              End
              Else EvalArg(VS^[I], T);
            End;
            Bo := False;
            If Halted Then Break;
            If Not TrueOf(VS^[I], Bo2) Then Break;
            If Not Bo2 Then Break;
            RunRange(A, B);
            Poll;
          End;
          TP := K;
        End;
        VSP := I - 1;
      End;
    pFOR :
      If (TP < CurLim) And (Tk^[TP].K = TK_LBR) Then
      Begin
        { FOR [i debut fin (pas)] [instructions] }
        CondA := TP + 1; CondB := Tk^[TP].M; TP := CondB + 1;
        If (CondA >= CondB) Or Not (Tk^[CondA].K In [TK_WORD, TK_QUOTE, TK_VAR]) Then
          SetErr('FOR [variable d'#130'but fin (pas)] attendu')
        Else
        Begin
          Nm := Copy(UpStr(TokS(CondA)), 1, 31);
          K := TP; X := CurLim;
          TP := CondA + 1; CurLim := CondB;
          I := VPush;
          EvalArg(VS^[I], T); If Not Halted Then Dummy := Ord(GetNum(VS^[I], R, 'FOR'));
          EvalArg(VS^[I], T); If Not Halted Then Dummy := Ord(GetNum(VS^[I], R2, 'FOR'));
          If R2 >= R Then Y := 1 Else Y := -1;
          If Not Halted And (TP < CurLim) Then
          Begin
            EvalArg(VS^[I], T); If Not Halted Then Dummy := Ord(GetNum(VS^[I], Y, 'FOR'));
          End;
          VSP := I - 1;
          TP := K; CurLim := Round(X);
          If Not Halted And (Y = 0) Then SetErr('FOR : le pas ne peut pas '#136'tre nul');
          If Not Halted And GetBlock(A, B, T) Then
          Begin
            X := R;
            While Not Halted And (((Y > 0) And (X <= R2 + 1.0E-9)) Or ((Y < 0) And (X >= R2 - 1.0E-9))) Do
            Begin
              I := VPush;
              SetNum(VS^[I], X);
              VarSet(Nm, VS^[I]);
              VSP := I - 1;
              RunRange(A, B);
              X := X + Y;
              Poll;
            End;
          End;
        End;
      End
      Else DoForPascal(T);
    pTO :
      If ForForm(T, CurLim) Then DoForPascal(T)
      Else SetErr(UpStr(TokS(T)) + ' (d'#130'finition) doit commencer une ligne du programme, hors d''un bloc');
    pEND : If CurProc >= 0 Then Ret := True Else StopAll := True;
    pOD : SetErr(UpStr(TokS(T)) + ' sans FOR');
    pSTOP :
      If CurProc < 0 Then StopAll := True
      Else Begin Ret := True; RetHasVal := False; End;
    pOUTPUT :
      If CurProc < 0 Then SetErr(UpStr(TokS(T)) + ' hors d''une proc'#130'dure')
      Else
      Begin
        RetVal := VS^[Base];
        Ret := True; RetHasVal := True;
      End;
    pRUN : If GetBlock(A, B, T) Then RunRange(A, B);
    pMAKE :
      Begin
        Nm := ArgStr(VS^[Base]);
        If Nm = '' Then SetErr(UpStr(TokS(T)) + ' : nom de variable attendu')
        Else VarSet(Nm, VS^[Base + 1]);
      End;
    pLOCAL :
      For K := 0 To NA - 1 Do
      Begin
        If VS^[Base + K].K = VK_LIST Then S := VS^[Base + K].S Else S := ValStr(VS^[Base + K]);
        I := 1;
        While LNext(S, I, It) Do
        Begin
          WordUp(It);
          If It = '' Then Continue;
          If CurProc < 0 Then
          Begin
            If VarFindIn(Glob, NGlob, It) < 0 Then
            Begin
              SetList(VS^[Base + K], '');
              VS^[Base + K].K := VK_NONE;
            End;
          End
          Else If (VarFindIn(Loc, LocTop, It) < FrameBase) Then
          Begin
            If LocTop >= MaxLoc Then SetErr('trop de variables locales')
            Else
            Begin
              Loc^[LocTop].Name := Copy(It, 1, 31);
              Loc^[LocTop].V.K := VK_NONE;
              Inc(LocTop);
            End;
          End;
        End;
      End;
    pBYE : Begin ByeReq := True; StopAll := True; End;
    pRESET : TurtleReset;
    pEDIT :
      Begin
        S := '';
        If (TP < CurLim) And (Tk^[TP].K In [TK_QUOTE, TK_WORD]) And (Tk^[TP].Ln = Tk^[T].Ln) And (Tk^[TP].Pr = 0) Then
        Begin
          S := UpStr(TokS(TP));
          Inc(TP);
        End;
        If S = '' Then S := '*';
        EditReq := S;
      End;
    pERASE :
      Begin
        Nm := ArgStr(VS^[Base]);
        K := FindProc(Nm);
        If K < 0 Then SetErr('ERASE : je ne connais pas la proc'#130'dure ' + Nm)
        Else
        Begin
          For I := K To NProc - 2 Do Procs^[I] := Procs^[I + 1];
          Dec(NProc); Inc(ProcGen);
          OutLine(Nm + ' effac'#130'e', OC_INFO);
        End;
      End;
    pERASEFILE :
      Begin
        S := FullName(ValStr(VS^[Base]), '');
        If (S = '') Or (DosDelete(Z(S)) <> 0) Then SetErr('impossible d''effacer ' + S)
        Else OutLine(S + ' effac'#130, OC_INFO);
      End;
    pCATALOG : ListDir;
    pSETDISK :
      Begin
        S := ValStr(VS^[Base]);
        If Not SetDir(S) Then SetErr('r'#130'pertoire introuvable : ' + S)
        Else OutLine(CurDir, OC_INFO);
      End;
    pSAVE :
      Begin
        S := FullName(ValStr(VS^[Base]), '.LGO');
        If S = '' Then SetErr('SAUVE : nom de fichier attendu')
        Else If SaveProcs(S) Then OutLine(IStr(NProc) + ' proc'#130'dure(s) enregistr'#130'e(s) dans ' + S, OC_INFO)
        Else SetErr('impossible d'''#130'crire ' + S);
      End;
    pLOAD : LoadAndRun(ValStr(VS^[Base]));
    pPO :
      Begin
        If VS^[Base].K = VK_LIST Then S := VS^[Base].S Else S := ValStr(VS^[Base]);
        I := 1;
        While LNext(S, I, It) And Not Halted Do
        Begin
          WordUp(It);
          K := FindProc(It);
          If K < 0 Then SetErr('PO : je ne connais pas la proc'#130'dure ' + It)
          Else
          Begin
            PoN := 0;
            PoProc(K);
            For A := 0 To PoN - 1 Do OutLine(PoTxt[A], OC_TEXT);
          End;
        End;
      End;
    pPOTS :
      Begin
        If NProc = 0 Then OutLine('(aucune proc'#130'dure)', OC_INFO);
        For K := 0 To NProc - 1 Do
        Begin
          S := Procs^[K].HdrW + ' ' + Procs^[K].Name;
          For I := 0 To Procs^[K].NP - 1 Do S := S + ' :' + Procs^[K].PN[I];
          OutLine(S, OC_TEXT);
        End;
      End;
    { --- fonctions --- }
    pPOS : SetList(V, FmtNum(TX) + ' ' + FmtNum(TY));
    pXCOR : SetNum(V, TX);
    pYCOR : SetNum(V, TY);
    pHEADING : SetNum(V, TH);
    pPENCOLOR : SetNum(V, PenColor);
    pTOWARDS, pDISTANCE :
      If ListXY(VS^[Base], X, Y, UpStr(TokS(T))) Then
      Begin
        If Pr = pDISTANCE Then SetNum(V, Sqrt(Sqr(X - TX) + Sqr(Y - TY)))
        Else
        Begin
          R := ArcTan2(X - TX, Y - TY) * 180 / Pi;
          If R < 0 Then R := R + 360;
          SetNum(V, R);
        End;
      End;
    pREAD, pREADLIST :
      If ReadInput(S) Then
      Begin
        OutLine(S, OC_ECHO);
        S := TrimS(S);
        If Pr = pREADLIST Then SetList(V, S)
        Else If StrNum(S, R) Then SetNum(V, R)
        Else SetWord(V, S);
      End;
    pARG :
      Begin
        R := Num(0);
        If Not Halted Then
        Begin
          K := Round(R);
          If (CurProc < 0) Or (K < 1) Or (K > Procs^[CurProc].NP) Then SetErr('ARG ' + IStr(K) + ' : pas d''entr'#130'e de ce num'#130'ro')
          Else V := Loc^[FrameBase + K - 1].V;
        End;
      End;
    pSUM, pPROD :
      Begin
        If Pr = pSUM Then R := 0 Else R := 1;
        For K := 0 To NA - 1 Do
          If Not Halted Then
            If Pr = pSUM Then R := R + Num(K) Else R := R * Num(K);
        If Not Halted And NumOk(R) Then SetNum(V, R);
      End;
    pDIFF : Begin R := Num(0) - Num(1); If Not Halted Then SetNum(V, R); End;
    pQUOT, pREM :
      Begin
        R := Num(0); R2 := Num(1);
        If Not Halted Then
          If R2 = 0 Then SetErr('division par z'#130'ro')
          Else If Pr = pQUOT Then SetNum(V, R / R2)
          Else SetNum(V, R - R2 * Int(R / R2));
      End;
    pPOWER :
      Begin
        R := Num(0); R2 := Num(1);
        If Not Halted Then
        Begin
          If R = 0 Then Begin If R2 < 0 Then SetErr('division par z'#130'ro') Else If R2 = 0 Then SetNum(V, 1) Else SetNum(V, 0); End
          Else If R > 0 Then
          Begin
            If R2 * Ln(R) > 690 Then SetErr('nombre trop grand') Else SetNum(V, Exp(R2 * Ln(R)));
          End
          Else If R2 = Int(R2) Then
          Begin
            If R2 * Ln(-R) > 690 Then SetErr('nombre trop grand')
            Else
            Begin
              X := Exp(R2 * Ln(-R));
              If Frac(R2 / 2) <> 0 Then X := -X;
              SetNum(V, X);
            End;
          End
          Else SetErr('puissance non enti'#138're d''un nombre n'#130'gatif');
        End;
      End;
    pSQRT :
      Begin
        R := Num(0);
        If Not Halted Then If R < 0 Then SetErr('racine d''un nombre n'#130'gatif') Else SetNum(V, Sqrt(R));
      End;
    pABS : Begin R := Num(0); If Not Halted Then SetNum(V, Abs(R)); End;
    pINT : Begin R := Num(0); If Not Halted Then SetNum(V, Int(R)); End;
    pROUND :
      Begin
        R := Num(0);
        If Not Halted Then If R >= 0 Then SetNum(V, Int(R + 0.5)) Else SetNum(V, -Int(-R + 0.5));
      End;
    pSIN : Begin R := Num(0); If Not Halted Then SetNum(V, DegSin(R)); End;
    pCOS : Begin R := Num(0); If Not Halted Then SetNum(V, DegCos(R)); End;
    pTAN :
      Begin
        R := Num(0);
        If Not Halted Then
          If Abs(DegCos(R)) < 1.0E-12 Then SetErr('TAN : tangente infinie') Else SetNum(V, DegSin(R) / DegCos(R));
      End;
    pATAN : Begin R := Num(0); If Not Halted Then SetNum(V, ArcTan(R) * 180 / Pi); End;
    pEXP :
      Begin
        R := Num(0);
        If Not Halted Then If R > 690 Then SetErr('nombre trop grand') Else SetNum(V, Exp(R));
      End;
    pLN, pLOG10 :
      Begin
        R := Num(0);
        If Not Halted Then
          If R <= 0 Then SetErr('logarithme d''un nombre n'#130'gatif ou nul')
          Else If Pr = pLN Then SetNum(V, Ln(R)) Else SetNum(V, Ln(R) / Ln(10));
      End;
    pPI : SetNum(V, Pi);
    pRANDOM :
      Begin
        R := Num(0);
        If Not Halted Then
          If (R < 1) Or (R > 2.0E9) Then SetErr('HASARD attend un nombre de 1 a 2000000000')
          Else SetNum(V, Random(Round(R)));
      End;
    pMINUS : Begin R := Num(0); If Not Halted Then SetNum(V, -R); End;
    pBITAND, pBITOR, pBITXOR :
      Begin
        R := Num(0); R2 := Num(1);
        If Not Halted Then
          If (Abs(R) > 2.0E9) Or (Abs(R2) > 2.0E9) Then SetErr('nombre trop grand pour un calcul de bits')
          Else
          Begin
            A := Trunc(R); B := Trunc(R2);
            Case Pr Of
              pBITAND : SetNum(V, A And B);
              pBITOR : SetNum(V, A Or B);
            Else
              SetNum(V, A Xor B);
            End;
          End;
      End;
    pBITNOT :
      Begin
        R := Num(0);
        If Not Halted Then
          If Abs(R) > 2.0E9 Then SetErr('nombre trop grand pour un calcul de bits')
          Else SetNum(V, Not Trunc(R));
      End;
    pALLOPEN : SetList(V, '');
    pAND, pOR :
      Begin
        Bo := Pr = pAND;
        For K := 0 To NA - 1 Do
          If Not Halted And TrueOf(VS^[Base + K], Bo2) Then
            If Pr = pAND Then Bo := Bo And Bo2 Else Bo := Bo Or Bo2;
        If Not Halted Then SetBool(V, Bo);
      End;
    pNOT : If TrueOf(VS^[Base], Bo) Then SetBool(V, Not Bo);
    pTRUE : SetBool(V, True);
    pFALSE : SetBool(V, False);
    pFIRST, pLAST, pBF, pBL :
      Begin
        If VS^[Base].K = VK_LIST Then
        Begin
          S := VS^[Base].S;
          K := LCount(S);
          If K = 0 Then SetErr(UpStr(TokS(T)) + ' d''une liste vide')
          Else
            Case Pr Of
              pFIRST : Begin Dummy := Ord(LItem(S, 1, It)); ItemVal(It, V); End;
              pLAST : Begin Dummy := Ord(LItem(S, K, It)); ItemVal(It, V); End;
            Else
              Begin
                S2 := ''; I := 1; A := 0;
                While LNext(S, I, It) Do
                Begin
                  Inc(A);
                  If ((Pr = pBF) And (A > 1)) Or ((Pr = pBL) And (A < K)) Then S2 := LJoin(S2, It);
                End;
                SetList(V, S2);
              End;
            End;
        End
        Else
        Begin
          S := ValStr(VS^[Base]);
          If S = '' Then SetErr(UpStr(TokS(T)) + ' d''un mot vide')
          Else
            Case Pr Of
              pFIRST : SetWord(V, S[1]);
              pLAST : SetWord(V, S[Length(S)]);
              pBF : SetWord(V, Copy(S, 2, 255));
            Else
              SetWord(V, Copy(S, 1, Length(S) - 1));
            End;
        End;
      End;
    pITEM :
      Begin
        R := Num(0);
        If Not Halted Then
        Begin
          K := Round(R);
          If VS^[Base + 1].K = VK_LIST Then
          Begin
            If (K < 1) Or Not LItem(VS^[Base + 1].S, K, It) Then SetErr('ELEMENT ' + IStr(K) + ' : la liste est trop courte')
            Else ItemVal(It, V);
          End
          Else
          Begin
            S := ValStr(VS^[Base + 1]);
            If (K < 1) Or (K > Length(S)) Then SetErr('ELEMENT ' + IStr(K) + ' : le mot est trop court')
            Else SetWord(V, S[K]);
          End;
        End;
      End;
    pCOUNT :
      If VS^[Base].K = VK_LIST Then SetNum(V, LCount(VS^[Base].S)) Else SetNum(V, Length(ValStr(VS^[Base])));
    pLIST, pSE :
      Begin
        S := '';
        For K := 0 To NA - 1 Do
        Begin
          If (Pr = pSE) And (VS^[Base + K].K = VK_LIST) Then It := VS^[Base + K].S Else It := ValElem(VS^[Base + K]);
          If Length(S) + Length(It) + 1 > 255 Then
          Begin
            SetErr('liste trop longue (255 caract'#138'res au plus)');
            Break;
          End;
          S := LJoin(S, It);
        End;
        If Not Halted Then SetList(V, S);
      End;
    pWORD :
      Begin
        S := '';
        For K := 0 To NA - 1 Do S := S + ValStr(VS^[Base + K]);
        SetWord(V, S);
      End;
    pFPUT, pLPUT :
      If VS^[Base + 1].K = VK_LIST Then
      Begin
        It := ValElem(VS^[Base]);
        If Length(It) + Length(VS^[Base + 1].S) + 1 > 255 Then SetErr('liste trop longue (255 caract'#138'res au plus)')
        Else If Pr = pFPUT Then SetList(V, LJoin(It, VS^[Base + 1].S))
        Else SetList(V, LJoin(VS^[Base + 1].S, It));
      End
      Else
      Begin
        If Pr = pFPUT Then SetWord(V, ValStr(VS^[Base]) + ValStr(VS^[Base + 1]))
        Else SetWord(V, ValStr(VS^[Base + 1]) + ValStr(VS^[Base]));
      End;
    pEMPTYP : SetBool(V, ValStr(VS^[Base]) = '');
    pNUMBERP : SetBool(V, (VS^[Base].K <> VK_LIST) And NumOf(VS^[Base], R));
    pWORDP : SetBool(V, VS^[Base].K <> VK_LIST);
    pLISTP : SetBool(V, VS^[Base].K = VK_LIST);
    pEQUALP : SetBool(V, ValEqual(VS^[Base], VS^[Base + 1]));
    pMEMBERP :
      Begin
        Bo := False;
        If VS^[Base + 1].K = VK_LIST Then
        Begin
          I := 1;
          While Not Bo And LNext(VS^[Base + 1].S, I, It) Do
          Begin
            ItemVal(It, V);
            Bo := ValEqual(VS^[Base], V);
          End;
        End
        Else Bo := Pos(UpStr(ValStr(VS^[Base])), UpStr(ValStr(VS^[Base + 1]))) > 0;
        SetBool(V, Bo);
      End;
    pTHING :
      Begin
        Nm := ArgStr(VS^[Base]);
        If Not VarGet(Nm, V) Then SetErr(':' + Nm + ' n''a pas de valeur');
      End;
    pREPCOUNT : If RepDepth > 0 Then SetNum(V, RepStk[RepDepth]) Else SetNum(V, -1);
    pPICK :
      If VS^[Base].K = VK_LIST Then
      Begin
        K := LCount(VS^[Base].S);
        If K = 0 Then SetErr('HASARDELEMENT d''une liste vide')
        Else Begin Dummy := Ord(LItem(VS^[Base].S, Random(K) + 1, It)); ItemVal(It, V); End;
      End
      Else
      Begin
        S := ValStr(VS^[Base]);
        If S = '' Then SetErr('HASARDELEMENT d''un mot vide') Else SetWord(V, S[Random(Length(S)) + 1]);
      End;
    pSHOWNP : SetBool(V, TurtleShown);
    pPENDOWNP : SetBool(V, PenIsDown);
  End;
  If Not Halted And (V.K = VK_NUM) Then Dummy := Ord(NumOk(V.N));
  VSP := Base - 1;
  DynTop := MD; PoolDyn := MP;
End;

{ ==================================================================== }
{ Travaux : programme de l'editeur, ligne de commande                   }
{ ==================================================================== }

Procedure ResetRun;
Begin
  Err := False; Ret := False; RetHasVal := False; StopAll := False; Stopped := False;
  ErrMsg := ''; ErrProcName := ''; ErrLn := 0; ErrSrc := SRC_CMD; ErrFile := '';
  VSP := 0; LocTop := 0; FrameBase := 0; Depth := 0; CurProc := -1; RepDepth := 0;
  DynTop := PermMax; PoolDyn := PoolPerm;
  StmtTok := -1; TP := 0; CurLim := 0; CurFile := '';
End;

{ programme de l'editeur (JobSrc) : procedures definies, puis instructions
  executees si Run }
Procedure LoadEditor(Run : Boolean);
Var A, B, TA, TB : LongInt;
Begin
  NPerm := 0; PoolTop := 0; NProc := 0; Inc(ProcGen);
  TokToPerm := True;
  A := NPerm;
  TokText(LongInt(JobSrc), JobLen, 1, SRC_ED, True);
  B := NPerm;
  If Err Then Exit;
  ExtractDefs(A, B, TA, TB);
  If Err Then Exit;
  ScannedGen := JobGen;
  If Run Then RunRange(TA, TB);
End;

Procedure RunCmdText(S : String);
Var A, B : LongInt;
Begin
  TokToPerm := False;
  A := DynTop;
  If S <> '' Then TokText(LongInt(@S[1]), Length(S), 0, SRC_CMD, False);
  B := DynTop;
  If Not Err Then MatchRange(A, B);
  If Not Err Then RunRange(A, B);
End;

Procedure ReportErr;
Var S : String; Ref : LongInt;
Begin
  If Stopped Then
  Begin
    OutLine('Programme arr'#136't'#130'.', OC_INFO);
    Exit;
  End;
  S := 'Erreur';
  Ref := 0;
  If (ErrSrc = SRC_ED) And (ErrLn > 0) Then
  Begin
    S := S + ' ligne ' + IStr(ErrLn);
    Ref := ErrLn;
    ErrEdLine := ErrLn;
  End
  Else If (ErrSrc = SRC_FILE) And (ErrLn > 0) Then S := S + ' (' + BaseName(ErrFile) + ', ligne ' + IStr(ErrLn) + ')';
  If ErrProcName <> '' Then S := S + ' dans ' + ErrProcName;
  S := S + ' : ' + ErrMsg;
  OutLineR(S, OC_ERR, Ref);
End;

Procedure RunJob;
Var K : LongInt; S : String;
Begin
  ResetRun;
  YieldT := MsCount; PollN := 0;
  ErrEdLine := 0;
  Case JobMode Of
    RM_PROG : LoadEditor(True);
    RM_SCAN :
      Begin
        LoadEditor(False);
        If Not Err Then
        Begin
          S := '';
          For K := 0 To NProc - 1 Do
            If Length(S) < 200 Then S := LJoin(S, Procs^[K].Name);
          If NProc = 0 Then OutLine('Aucune proc'#130'dure dans le programme.', OC_INFO)
          Else OutLine('Proc'#130'dures d'#130'finies : ' + S, OC_INFO);
        End;
      End;
    RM_CMD :
      Begin
        If JobScan Then
        Begin
          LoadEditor(False);
          If Err Then
          Begin
            ReportErr;
            ResetRun;
          End;
        End;
        RunCmdText(JobText);
      End;
  End;
  If Err Then ReportErr;
  CanvasDirty := True;
End;

Function LogoThread(Arg : LongInt) : LongInt;
Var Sv, Mk : LongInt;
Begin
  LogoThread := 0;
  { exceptions du x87 masquees dans ce fil : chaque calcul est verifie }
  Sv := 0; Mk := 0;
  asm
    fnstcw Sv
    mov eax,Sv
    or eax,3Fh
    mov Mk,eax
    fldcw Mk
  end;
  StackTop := LongInt(@Sv);
  RunJob;
  Running := False;
  JobDone := True;
  OutDirty := True;
End;

Function StartJob(Mode : LongInt) : Boolean;
Var Tid : LongInt;
Begin
  StartJob := False;
  If Running Then Exit;
  JobMode := Mode;
  StopReq := False; InputReady := False; WaitInput := False; ByeReq := False; JobDone := False;
  Running := True;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@LogoThread), 0, 0, 2097152) <> 0 Then
  Begin
    Running := False;
    OutLine('Impossible de cr'#130'er le fil de l''interpr'#130'teur.', OC_ERR);
    Exit;
  End;
  StartJob := True;
End;

Procedure InitInterp;
Begin
  Tk := BigMem(SizeOf(TTok) * (PermMax + DynMax + 1));
  Pool := BigMem(PoolMax + 16);
  Procs := BigMem(SizeOf(TProc) * (MaxProc + 1));
  Glob := BigMem(SizeOf(TVarRec) * (MaxGlob + 1));
  Loc := BigMem(SizeOf(TVarRec) * (MaxLoc + 1));
  VS := BigMem(SizeOf(TVal) * (MaxVS + 1));
  JobSrc := BigMem(EdMax + 16);
  LdBuf := Nil;
  NPerm := 0; DynTop := PermMax; PoolTop := 0; PoolDyn := PoolPerm;
  NProc := 0; ProcGen := 1; NGlob := 0; LocTop := 0; VSP := 0;
  Running := False; JobDone := False; StopReq := False; WaitInput := False; InputReady := False;
  ByeReq := False; LayoutReq := -1; EditReq := ''; ErrEdLine := 0;
  JobGen := 0; ScannedGen := -1;
  OutHead := 0; OutCount := 0; OutOpen := False; OutDirty := False; OutCols := 76; OutScroll := 0;
  TxtFg := 0; TxtBg := 15; TestPart := '';
  SpeedLvl := 10;
  InitPrims;
  Randomize;
End;

{ ==================================================================== }
{ Fenetre : editeur, sortie, ligne de commande, dessin                  }
{ ==================================================================== }

Const
  SWP_HIDE = $10;
  CmdH = 28;
  MaxLn = 20000;
  TimerId = 1;

Type
  TLnArr = Array[0..MaxLn] Of LongInt;
  PLnArr = ^TLnArr;

Var
  CW, CH : LongInt;
  CmdY0, CmdY1, OutY0, OutY1, OutRows, MainY0, MainY1 : LongInt;
  EdX0, EdX1, CvX0, CvX1, CmdX0, CmdX1 : LongInt;
  LayMode : LongInt;                   { 0 partage, 1 dessin seul, 2 editeur seul }
  EdSb, OutSb, BtnRun, BtnStop, BtnClr : LongInt;
  FocPn : LongInt;
  { editeur }
  EdBuf, EdUndo, SaveBuf : PBytes;
  LnSt : PLnArr;
  EdLen, EdCur, EdSel, EdTop, EdLeft, EdLines, EdGen : LongInt;
  UndoLen, UndoPos : LongInt;
  UndoOk, Group, EdDirty, MouseDown : Boolean;
  ErrLine : LongInt;
  FileName : String;
  { ligne de commande }
  CmdS : String;
  CmdCur, CmdLeft : LongInt;
  Hist : Array[0..HistMax - 1] Of String;
  HistN, HistPos : LongInt;
  DefMode : Boolean;
  DefN : LongInt;
  DefTxt : Array[0..299] Of String;
  { divers }
  LastStat, MouseInfo : String;
  WasRunning, WasWaiting : Boolean;
  TbOn : Boolean;                      { tortue dessinee en (TbX, TbY) }
  TbX, TbY : LongInt;
  MouseX, MouseY : LongInt;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  { boites de dialogue }
  DlgFr, DlgCl, DlgEnd, DlgEf, DlgLb, DlgDl : LongInt;
  FdDir, FdMask, FdRes : String;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;

{ --------------------------------------------------- dessin de base }

Procedure Box(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2 + 1; Rc[3] := Y2 + 1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ texte a la position X, Y (bas du caractere) }
Procedure GText(Hps, X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * ChW; Rc[3] := Y + ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var C1, C2 : LongInt;
Begin
  If Up Then Begin C1 := CLR_WHITE; C2 := CLR_DARKGRAY; End
  Else Begin C1 := CLR_DARKGRAY; C2 := CLR_WHITE; End;
  GLine(Hps, X1, Y1, X1, Y2, C1);
  GLine(Hps, X1, Y2, X2, Y2, C1);
  GLine(Hps, X2, Y2, X2, Y1, C2);
  GLine(Hps, X2, Y1, X1, Y1, C2);
End;

Function MsgBox(Const T : String; Fl : LongInt) : LongInt;
Begin
  PutZ(LongInt(@TxtBuf), T);
  Inc(ModalDepth);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@TxtBuf), Z2(AppTitle), 0, Fl Or MB_MOVEABLE);
  Dec(ModalDepth);
End;

Procedure Invalidate(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure InvEditor;
Begin
  If LayMode <> 1 Then Invalidate(EdX0, MainY0, EdX1 - SbW, MainY1 + 1);
End;

Procedure InvCanvas;
Begin
  If LayMode <> 2 Then Invalidate(CvX0, MainY0, CvX1 + 1, MainY1 + 1);
End;

Procedure InvOutput;
Begin
  Invalidate(3, OutY0, CW - SbW - 3, OutY1 + 1);
End;

Procedure InvCmd;
Begin
  Invalidate(0, CmdY0, CmdX1 + 2, CmdY1);
End;

Procedure InvStatus;
Begin
  Invalidate(0, 0, CW, StatH);
End;

{ --------------------------------------------------------- editeur }

Procedure EdMeasure;
Var I : LongInt;
Begin
  EdLines := 1; LnSt^[0] := 0;
  For I := 0 To EdLen - 1 Do
    If EdBuf^[I] = 13 Then
      If EdLines < MaxLn Then
      Begin
        LnSt^[EdLines] := I + 1;
        Inc(EdLines);
      End;
End;

Function LnEnd(L : LongInt) : LongInt;
Begin
  If L + 1 < EdLines Then LnEnd := LnSt^[L + 1] - 1 Else LnEnd := EdLen;
End;

Function LineOfPos(P : LongInt) : LongInt;
Var A, B, M : LongInt;
Begin
  A := 0; B := EdLines - 1;
  While A < B Do
  Begin
    M := (A + B + 1) Div 2;
    If LnSt^[M] <= P Then A := M Else B := M - 1;
  End;
  LineOfPos := A;
End;

Function EdRows : LongInt;
Begin
  EdRows := MaxL(1, (MainY1 - MainY0 - 4) Div ChH);
End;

Function EdCols : LongInt;
Begin
  EdCols := MaxL(1, (EdX1 - SbW - EdX0 - 8) Div ChW);
End;

Procedure EdSyncBar;
Var M : LongInt;
Begin
  If EdSb = 0 Then Exit;
  M := MaxL(0, EdLines - EdRows);
  If EdTop > M Then EdTop := M;
  If EdTop < 0 Then EdTop := 0;
  Dummy := WinSendMsg(EdSb, SBM_SETSCROLLBAR, EdTop, M Shl 16);
  Dummy := WinSendMsg(EdSb, SBM_SETTHUMBSIZE, MinL(EdRows, EdLines) Or (EdLines Shl 16), 0);
End;

Procedure EdShowCaret;
Var L, C : LongInt;
Begin
  L := LineOfPos(EdCur);
  C := EdCur - LnSt^[L];
  If L < EdTop Then EdTop := L;
  If L >= EdTop + EdRows Then EdTop := L - EdRows + 1;
  If C < EdLeft Then EdLeft := MaxL(0, C - 4);
  If C >= EdLeft + EdCols Then EdLeft := C - EdCols + 4;
  If EdLeft > 250 - EdCols Then EdLeft := MaxL(0, MinL(EdLeft, 250));
End;

Procedure SetTitle;
Var S : String;
Begin
  If FileName = '' Then S := AppTitle + ' - (sans nom)' Else S := AppTitle + ' - ' + BaseName(FileName);
  If EdDirty Then S := S + ' *';
  Dummy := WinSetWindowText(Frame, Z(S));
End;

{ apres toute modification du texte }
Procedure EdChanged;
Var Was : Boolean;
Begin
  Was := EdDirty;
  EdDirty := True;
  Inc(EdGen);
  ErrLine := 0;
  EdMeasure;
  EdShowCaret;
  EdSyncBar;
  InvEditor;
  If Not Was Then SetTitle;
End;

Procedure EdMoved;
Begin
  EdShowCaret;
  EdSyncBar;
  InvEditor;
  InvStatus;
End;

Procedure Snap;
Begin
  If Group Then Exit;
  Move(EdBuf^, EdUndo^, EdLen);
  UndoLen := EdLen; UndoPos := EdCur;
  UndoOk := True;
End;

Procedure EdUndoIt;
Var I, T, N : LongInt;
Begin
  If Not UndoOk Then Exit;
  N := MaxL(UndoLen, EdLen);
  For I := 0 To N - 1 Do
  Begin
    T := EdBuf^[I]; EdBuf^[I] := EdUndo^[I]; EdUndo^[I] := T;
  End;
  T := EdLen; EdLen := UndoLen; UndoLen := T;
  T := EdCur; EdCur := MinL(UndoPos, EdLen); UndoPos := T;
  EdSel := -1; Group := False;
  EdChanged;
End;

Procedure SelRange(Var A, B : LongInt);
Begin
  A := MinL(EdSel, EdCur); B := MaxL(EdSel, EdCur);
End;

Function DelSel : Boolean;
Var A, B : LongInt;
Begin
  DelSel := False;
  If EdSel < 0 Then Exit;
  SelRange(A, B);
  EdSel := -1;
  If A = B Then Exit;
  Move(EdBuf^[B], EdBuf^[A], EdLen - B);
  EdLen := EdLen - (B - A); EdCur := A;
  DelSel := True;
End;

{ insere N octets (LF et NUL retires, tabulation -> 2 blancs) }
Procedure InsertText(Src, N : LongInt);
Var I, C, K, Rep : LongInt; PrevCR : Boolean;
Begin
  PrevCR := False;
  For I := 0 To N - 1 Do
  Begin
    C := RdB(Src + I);
    { CR LF -> CR ; LF seul (fichier Unix) -> CR }
    If C = 10 Then
    Begin
      If PrevCR Then
      Begin
        PrevCR := False;
        Continue;
      End;
      C := 13;
    End;
    PrevCR := C = 13;
    If (C = 0) Or (C = 26) Then Continue;
    Rep := 1;
    If C = 9 Then Begin C := 32; Rep := 2; End;
    For K := 1 To Rep Do
    Begin
      If EdLen >= EdMax - 2 Then
      Begin
        Dummy := WinAlarm(HWND_DESKTOP, 2);
        Exit;
      End;
      If EdCur < EdLen Then Move(EdBuf^[EdCur], EdBuf^[EdCur + 1], EdLen - EdCur);
      EdBuf^[EdCur] := C;
      Inc(EdLen); Inc(EdCur);
    End;
  End;
End;

Procedure InsertStr(Const S : String);
Begin
  If S <> '' Then InsertText(LongInt(@S[1]), Length(S));
End;

Procedure ClipPut(A, N : LongInt);
Begin
  WrB(A + N, 0);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, A, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CopySel;
Var A, B, I, K : LongInt; T : PBytes;
Begin
  If EdSel < 0 Then Exit;
  SelRange(A, B);
  If A = B Then Exit;
  GetMem(T, (B - A) * 2 + 16);
  K := 0;
  For I := A To B - 1 Do
  Begin
    T^[K] := EdBuf^[I]; Inc(K);
    If EdBuf^[I] = 13 Then Begin T^[K] := 10; Inc(K); End;
  End;
  ClipPut(LongInt(T), K);
  FreeMem(T, (B - A) * 2 + 16);
End;

{ texte du presse-papiers (au plus Max octets) dans S ; True si trouve }
Function ClipFirstLine(Var S : String) : Boolean;
Var A, N : LongInt;
Begin
  ClipFirstLine := False;
  S := '';
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    N := 0;
    While (N < 250) And (RdB(A + N) <> 0) And (RdB(A + N) <> 13) And (RdB(A + N) <> 10) Do
    Begin
      If RdB(A + N) = 9 Then S := S + ' ' Else S := S + Chr(RdB(A + N));
      Inc(N);
    End;
    ClipFirstLine := True;
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

Procedure EdPaste;
Var A, N : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    N := 0;
    While (N < EdMax) And (RdB(A + N) <> 0) Do Inc(N);
    Group := False; Snap; Dummy := DelSel;
    InsertText(A, N);
  End;
  Dummy := WinCloseClipbrd(Hab);
  EdChanged;
End;

{ texte d'une ligne de l'editeur (255 caracteres au plus) }
Function EdLineStr(L : LongInt) : String;
Var S : String; A, B : LongInt;
Begin
  S := '';
  If (L >= 0) And (L < EdLines) Then
  Begin
    A := LnSt^[L]; B := MinL(LnEnd(L), A + 255);
    S[0] := Chr(B - A);
    If B > A Then Move(EdBuf^[A], S[1], B - A);
  End;
  EdLineStr := S;
End;

Procedure EdGotoLine(L : LongInt);
Begin
  If L < 1 Then L := 1;
  If L > EdLines Then L := EdLines;
  EdCur := LnSt^[L - 1]; EdSel := -1;
  EdTop := MaxL(0, L - 1 - EdRows Div 3);
  EdMoved;
End;

{ ------------------------------------------------- fichiers programme }

Procedure ResetDoc;
Begin
  EdLen := 0; EdCur := 0; EdSel := -1; EdTop := 0; EdLeft := 0; UndoOk := False; Group := False;
  ErrLine := 0;
  EdMeasure;
  Inc(EdGen);
  EdDirty := False;
End;

Function LoadProgram(Path : String) : Boolean;
Var N, I : LongInt;
Begin
  LoadProgram := False;
  If LdBuf = Nil Then LdBuf := BigMem(EdMax + 16);
  N := ReadWhole(Path, LdBuf, EdMax - 16);
  If N < 0 Then
  Begin
    MsgBox('Impossible d''ouvrir ' + Path, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  ResetDoc;
  EdCur := 0;
  InsertText(LongInt(LdBuf), N);
  { tabulations et fins de ligne deja converties ; un CR seul suffit }
  For I := 0 To EdLen - 1 Do
    If (EdBuf^[I] < 32) And (EdBuf^[I] <> 13) Then EdBuf^[I] := 32;
  EdCur := 0;
  FileName := UpStr(Path);
  EdMeasure;
  EdDirty := False;
  Inc(EdGen);
  EdSyncBar;
  SetTitle;
  InvEditor;
  LoadProgram := True;
End;

Function SaveProgram(Path : String) : Boolean;
Var I, K : LongInt; T : PBytes;
Begin
  If LdBuf = Nil Then LdBuf := BigMem(EdMax + 16);
  If SaveBuf = Nil Then SaveBuf := BigMem(EdMax * 2 + 16);
  T := SaveBuf;
  K := 0;
  For I := 0 To EdLen - 1 Do
  Begin
    T^[K] := EdBuf^[I]; Inc(K);
    If EdBuf^[I] = 13 Then Begin T^[K] := 10; Inc(K); End;
  End;
  If (EdLen > 0) And (EdBuf^[EdLen - 1] <> 13) Then
  Begin
    T^[K] := 13; T^[K + 1] := 10; K := K + 2;
  End;
  SaveProgram := True;
  If WriteWhole(Path, LongInt(T), K) Then
  Begin
    FileName := UpStr(Path);
    EdDirty := False;
    SetTitle;
  End
  Else
  Begin
    SaveProgram := False;
    MsgBox('Impossible d'''#130'crire ' + Path + ' (disque plein ou en lecture seule ?)', MB_OK Or MB_ICONERROR);
  End;
End;

{ ------------------------------------------- boites de dialogue de PM }

Function DlgOpen(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 20) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 21) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  Inc(ModalDepth);
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dec(ModalDepth);
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function DlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  DlgKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
  Else DlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Procedure DlgPaint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

{ --- Ouvrir et Enregistrer sous --- }

Function FdMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch := J > Length(M);
End;

Procedure FdAdd(Const S : String);
Begin
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := RdB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
        End;
        Dec(N);
        K := RdW(LongInt(@FindBuf) + Off);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
End;

Procedure FdEnter(Const D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FdDir) - 1;
    While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(FdDir, 1, K);
  End
  Else FdDir := FdDir + D + '\';
  FdFill;
End;

Function FdChoose(S : String) : Boolean;
Var H, N, A : LongInt;
Begin
  FdChoose := False;
  S := TrimS(S);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FdDir := S + '\'; FdFill;
      Exit;
    End;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  FileProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < FdN) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FileProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Ouvrir / Enregistrer sous ; Name : nom propose, recoit le choix }
Function FileDialog(Save : Boolean; Const Title, Mask : String; Var Name : String) : Boolean;
Var W, H, C : LongInt; S : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Not DlgOpen('LGFILE', Title, W, H) Then Exit;
  C := Ctl(WC_STATIC, Z('Nom du fichier :'), SS_TEXT Or DT_VCENTER, 10, H - 28, W - 20, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  C := Ctl(WC_STATIC, Z('R'#130'pertoire :'), SS_TEXT Or DT_VCENTER, 10, H - 78, 100, 20, 11);
  Gray(C);
  DlgDl := Ctl(WC_STATIC, 0, SS_TEXT Or DT_VCENTER, 110, H - 78, W - 120, 20, 12);
  Gray(DlgDl);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdMask := Mask;
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := UpStr(FdRes);
    FileDialog := True;
  End;
  DlgClose;
End;

{ --- Aide : texte dans une liste --- }

Const
  NHelpP = 126;
  HelpP : Array[0..NHelpP - 1] Of String[78] = (
    'Primitives (fran'#135'ais, synonymes anglais et de LOGO.PAS)',
    '',
    'TORTUE (0,0 au centre ; cap 0 = nord, 90 = est)',
    '  AV n        AVANCE AVANCER FD FORWARD MARCHE WALK',
    '  RE n        RECULE RECULER ARRIERE BK BACK BACKWARD',
    '  TD n        DROITE TOURNE RT RIGHT TR TURN ROTATE ANGLE',
    '  TG n        GAUCHE LT LEFT TL TOURNE-GAUCHE TURNLEFT',
    '  ORIGINE     HOME DEBUT BEGIN GOBACK : centre, cap 0',
    '  FIXEXY x y  SETXY ALLER VA GO',
    '  FIXEX x     SETX ALLERX VAX GOX X ; FIXEY y : SETY GOY Y',
    '  FIXEPOS [x y] SETPOS SETPOSITION',
    '  FIXECAP a   FCAP SETHEADING SETH',
    '  LC          LEVECRAYON LEVE PU PENUP UP HAUT : l'#138've crayon',
    '  BC          BAISSECRAYON BAISSE PD PENDOWN DOWN BAS',
    '  GOMME       PE PENERASE : efface en passant',
    '  INVERSE     PX PENREVERSE ;  PEINS : PPT PENPAINT (normal)',
    '  CT          CACHETORTUE CACHE HT HIDETURTLE MASQUER',
    '  MT          MONTRETORTUE MONTRE ST SHOWTURTLE',
    '  VE          VIDEECRAN CS CLEARSCREEN CLEAR : efface, ORIGINE',
    '  NETTOIE     CLEAN ERASEPICT : efface sans bouger la tortue',
    '  FCC c       FIXECOULEURCRAYON COULEUR SETPC PC COLOR',
    '  FCF c       FIXECOULEURFOND FOND SETBG BACKGROUND BACKCOLOR',
    '              c : 0 '#133' 15, "ROUGE "BLUE... ou [r v b]',
    '              (liste des noms : COULEURS)',
    '  FTC n       FIXETAILLECRAYON EPAISSEUR SETPENSIZE (1 '#133' 20)',
    '  CERCLE r    CIRCLE : cercle autour de la tortue',
    '  ARC a r     arc de a degr'#130's (sens horaire), rayon r',
    '  REMPLIS     REMPLIR FILL : remplit la zone sous la tortue',
    '  ETIQUETTE m LABEL STAMPCHAR : '#130'crit '#133' la place de la tortue',
    '  POINT [x y] DOT ;  VITESSE n : SETSPEED (0 lent '#133' 10 rapide)',
    '  PLEINECRAN  FULLSCREEN ;  ECRANPARTAGE : SPLITSCREEN',
    '  ECRANTEXTE  TEXTSCREEN : disposition de la fen'#136'tre',
    '  BSAVE "f    SAUVEDESSIN SAVEPICT : dessin en .BMP',
    '  BLOAD "f    CHARGEDESSIN READPICT LOADPICT : charge un .BMP',
    '',
    'TEXTE',
    '  ECRIS x     ECRIRE AFFICHE PRINT PR : '#130'crit et va '#133' la ligne',
    '  TAPE x      TYPE WRITE : '#130'crit sans aller '#133' la ligne',
    '  (ECRIS a b c) plusieurs valeurs entre parenth'#138'ses',
    '  VT          VIDETEXTE CLEARTEXT : vide la sortie',
    '  TEXTCOLOR c COULEURTEXTE ;  TEXTBG c : FONDTEXTE',
    '  LIS         LISMOT READ RW : r'#130'ponse tap'#130'e dans la ligne "?"',
    '  LISLISTE    READLIST RL REQUEST : r'#130'ponse en liste',
    '',
    'PROCEDURES ET CONTROLE',
    '  POUR nom :a :b ... FIN     TO ... END (FINI, FINIR)',
    '  RETOURNE x  RENDS OUTPUT OP : rend une valeur',
    '  STOP        quitte la proc'#130'dure ;  ARG n : n-i'#138'me entr'#130'e',
    '  REPETE n [..] REPETER REPEAT ; COMPTEUR : REPCOUNT',
    '  TOUJOURS [..] FOREVER (Echap ou Arr'#136'ter pour sortir)',
    '  SI c [..] [..]       IF ;  SI c ALORS .. SINON ..',
    '  SISINON c [..] [..]  IFELSE ;  TANTQUE c [..] : WHILE',
    '  FOR [i 1 10 2] [..]  et la forme de LOGO.PAS :',
    '    FOR i = 1 TO 10 STEP 2 DO ... OD (ou RUOP)',
    '  EXECUTE [..]  EXEC RUN ;  ATTENDS n : WAIT (n/60 s)',
    '  DONNE "x v  RELIE MAKE ;  x = v (forme de LOGO.PAS)',
    '  LOCALE "x   LOCAL ;  CHOSE "x : THING ;  :x : valeur de x',
    '  AUREVOIR    BYE GOODBYE QUITTE EXIT : ferme Logo',
    '  RESET       REINITIALISE : tortue et couleurs de d'#130'part',
    '',
    'NOMBRES (op'#130'rateurs + - * / ^ = <> < > <= >=, parenth'#138'ses)',
    '  SOMME a b   SUM ;  DIFFERENCE ;  PRODUIT PRODUCT ;  QUOTIENT',
    '  RESTE a b   REMAINDER MOD MODULO ;  PUISSANCE a b : POWER',
    '  RACINE x    RAC SQRT ;  ABS ;  ENT INT ;  ARRONDI ROUND',
    '  SIN COS TAN ATAN (en degr'#130's) ;  EXP ; LN LOG ; LOG10 ; PI',
    '  HASARD n    ALEA RANDOM : entier de 0 '#133' n-1',
    '  MOINS x     MINUS : -x',
    '  BITAND BITOR BITXOR BITNOT : op'#130'rations sur les bits',
    '',
    'MOTS ET LISTES',
    '  PREMIER x   PREM FIRST ;  DERNIER : DER LAST',
    '  SAUFPREMIER SP BF BUTFIRST ;  SAUFDERNIER : SD BL BUTLAST',
    '  ELEMENT n x ITEM ;  COMPTE x : COUNT',
    '  HASARDELEMENT x  PICK : un '#130'l'#130'ment au hasard',
    '  LISTE a b   LIST ; PHRASE a b : PH SE SENTENCE ; MOT : WORD',
    '  METSPREMIER MP FPUT ;  METSDERNIER : MD LPUT',
    '  VIDE? NOMBRE? MOT? LISTE? EGAL? MEMBRE?  (EMPTYP NUMBERP...)',
    '  ET OU NON   AND OR NOT ;  VRAI FAUX : TRUE FALSE',
    '',
    'ETAT DE LA TORTUE',
    '  POS         POSITION : [x y] ;  POSX XCOR ;  POSY YCOR',
    '  CAP         HEADING ;  COULEURCRAYON : PENCOLOR',
    '  VERS [x y]  TOWARDS : cap vers le point ;  DISTANCE [x y]',
    '  VISIBLE?    SHOWNP ;  BAISSE? : PENDOWNP',
    '',
    'FICHIERS',
    '  CHARGE "f   CHARGER LOAD : lit et ex'#130'cute un .LGO',
    '  SAUVE "f    SAUVER SAVE : enregistre les proc'#130'dures',
    '  CATALOGUE   CATALOG DIR : fichiers .LGO et .BMP',
    '  FIXEDISQUE "d SETDISK : change de r'#130'pertoire',
    '  EFFACEFICHIER "f  ERASEFILE',
    '  PO "nom     IMPRIMEPROC : texte d''une proc'#130'dure',
    '  POTS        liste des proc'#130'dures',
    '  EDITE "nom  EDIT ED : montre la proc'#130'dure dans l'''#130'diteur',
    '  EFFACE "nom ERASE ER : oublie la proc'#130'dure',
    '',
    'COMMANDES DE LOGO.PAS (DEV-COOLS) GARDEES',
    '  ALLOPEN ATAN BITAND BITNOT BITOR BITXOR COS (fonctions)',
    '  ANGLE (= DROITE), ARG, BACK-COLOR, BACKCOLOR, BACKGROUND,',
    '  BLOAD, BSAVE, CATALOG, DRAW, EDIT, ERASE, ERASEFILE,',
    '  ERASEPICT, EXIT, FULLSCREEN, GOODBYE, NODRAW, PENCOLORS,',
    '  POTS, READPICT, REQUEST,',
    '  RESET, SAVEPICT, SETDISK, SPLITSCREEN, STAMPCHAR, TEXTBG,',
    '  TEXTCOLOR, TEXTSCREEN, FOR ... TO ... DO ... OD/RUOP,',
    '  IF ... THEN ... ELSE, X = valeur,',
    '  num'#130'ros de ligne en t'#136'te de ligne (10 AV 100).',
    '',
    'EXEMPLES',
    '  REPETE 4 [AV 100 TD 90]',
    '  POUR CARRE :COTE',
    '    REPETE 4 [AV :COTE TD 90]',
    '  FIN',
    '  REPETE 36 [CARRE 80 TD 10]',
    '  POUR SPIRALE :L',
    '    SI :L > 200 [STOP]',
    '    AV :L TD 91',
    '    SPIRALE :L + 2',
    '  FIN',
    '  POUR FACT :N',
    '    SI :N < 2 [RETOURNE 1]',
    '    RETOURNE :N * FACT :N - 1',
    '  FIN',
    '  ECRIS FACT 10',
    '',
    'Commentaires : ; jusqu''au bout de la ligne.',
    'Menu Exemples : programmes comment'#130's de C:\LOGO.');

  NHelpU = 41;
  HelpU : Array[0..NHelpU - 1] Of String[78] = (
    'Utilisation de Logo',
    '',
    'La fen'#136'tre a quatre parties :',
    '  - en haut '#133' gauche, l'''#130'diteur du programme (fichier .LGO) ;',
    '  - en haut '#133' droite, le dessin de la tortue ;',
    '  - dessous, la sortie (ECRIS, messages, erreurs en rouge) ;',
    '  - la ligne de commande "?" : une instruction, puis Entr'#130'e.',
    '',
    'Touches',
    '  F5          ex'#130'cute le programme de l'''#130'diteur',
    '  F8          ex'#130'cute la ligne de l'''#130'diteur sous le curseur',
    '  Echap       arr'#136'te le programme (boucle sans fin comprise)',
    '  F6          passe de l'''#130'diteur '#133' la ligne de commande',
    '  Haut / Bas  (ligne de commande) instructions d'#130'j'#133' tap'#130'es',
    '  Ctrl+N O S  nouveau, ouvrir, enregistrer',
    '  Ctrl+Z X C V A  annuler, couper, copier, coller, tout',
    '  F1          liste des primitives ;  F3 : quitter',
    '',
    'Le programme',
    '  Les proc'#130'dures POUR ... FIN sont d'#130'finies avant',
    '  l''ex'#130'cution des autres lignes : on peut appeler une',
    '  proc'#130'dure '#130'crite plus bas. Apr'#138's une ex'#130'cution, les',
    '  proc'#130'dures restent connues de la ligne de commande.',
    '  POUR tap'#130' dans la ligne de commande commence une',
    '  d'#130'finition (invite ">") termin'#130'e par FIN ; elle est',
    '  ajout'#130'e '#133' la fin du programme.',
    '  Une erreur donne le num'#130'ro de la ligne : elle est',
    '  surlign'#130'e en jaune ; un double clic sur le message y m'#138'ne.',
    '',
    'Le dessin',
    '  Image de 640 x 480 points, origine au centre ; la fen'#136'tre',
    '  en montre le centre (Tortue -> Disposition -> Dessin en',
    '  plein '#130'cran en montre plus).',
    '  Fichier -> Enregistrer le dessin : fichier BMP.',
    '  Tortue -> Vitesse : Lente pour voir la tortue avancer.',
    '',
    'Ligne de commande d''OS/2',
    '  LOGO fichier.LGO      ouvre et ex'#130'cute le fichier',
    '  LOGO /E fichier.LGO   ouvre sans ex'#130'cuter',
    '  LOGO /TEST fichier    ex'#130'cute sans fen'#136'tre (sortie : COM1)',
    '  LOGO /?               aide de la ligne de commande');

Function HelpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  HelpProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL : If Hi16(Mp1) = LN_ENTER Then DlgEnd := ID_OK;
    WM_COMMAND : DlgEnd := ID_OK;
    WM_CHAR : HelpProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure HelpDialog(Prim : Boolean);
Var W, H, K : LongInt; T : String;
Begin
  W := 620; H := 380;
  If Prim Then T := 'Aide - Primitives de Logo' Else T := 'Aide - Utilisation de Logo';
  If Not DlgOpen('LGHELP', T, W, H) Then Exit;
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 8, 44, W - 16, H - 52, ID_LIST);
  Dummy := Ctl(WC_BUTTON, Z('OK'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, (W - 96) Div 2, 8, 96, 26, ID_OK);
  If Prim Then
    For K := 0 To NHelpP - 1 Do Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(HelpP[K] + ' '))
  Else
    For K := 0 To NHelpU - 1 Do Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(HelpU[K] + ' '));
  Dummy := DlgRun(DlgLb);
  DlgClose;
End;

{ triangle plein (bord de couleur Out) : la tortue }
Procedure GTri(Hps : LongInt; Var VX, VY : Array Of Double; Fill, Out : LongInt);
Var Y, K, Y1, Y2 : LongInt; X, XA, XB : Double;
Begin
  Y1 := Round(VY[0]); Y2 := Y1;
  For K := 1 To 2 Do
  Begin
    If Round(VY[K]) < Y1 Then Y1 := Round(VY[K]);
    If Round(VY[K]) > Y2 Then Y2 := Round(VY[K]);
  End;
  For Y := Y1 To Y2 Do
  Begin
    XA := 1.0E9; XB := -1.0E9;
    For K := 0 To 2 Do
      If ((VY[K] <= Y) And (VY[(K + 1) Mod 3] >= Y)) Or ((VY[K] >= Y) And (VY[(K + 1) Mod 3] <= Y)) Then
      Begin
        If Abs(VY[(K + 1) Mod 3] - VY[K]) < 0.001 Then
        Begin
          If VX[K] < XA Then XA := VX[K];
          If VX[K] > XB Then XB := VX[K];
          X := VX[(K + 1) Mod 3];
        End
        Else X := VX[K] + (Y - VY[K]) * (VX[(K + 1) Mod 3] - VX[K]) / (VY[(K + 1) Mod 3] - VY[K]);
        If X < XA Then XA := X;
        If X > XB Then XB := X;
      End;
    If XB >= XA Then GLine(Hps, Round(XA), Y, Round(XB), Y, Fill);
  End;
  For K := 0 To 2 Do
    GLine(Hps, Round(VX[K]), Round(VY[K]), Round(VX[(K + 1) Mod 3]), Round(VY[(K + 1) Mod 3]), Out);
End;

{ --- A propos --- }

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, X, Y, NX, NY : LongInt; Rc : Array[0..3] Of LongInt; A, L : Double; TVX, TVY : Array[0..2] Of Double;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        { cadre blanc du dessin }
        Box(Hps, 14, 60, 134, 180, CLR_WHITE);
        Bevel(Hps, 13, 59, 135, 181, False);
        { une spirale carree tracee comme par la tortue }
        X := 74; Y := 120; A := 0; L := 3;
        For K := 1 To 40 Do
        Begin
          NX := X + Round(L * Sin(A * Pi / 180)); NY := Y + Round(L * Cos(A * Pi / 180));
          If (NX < 18) Or (NX > 130) Or (NY < 64) Or (NY > 176) Then Break;
          Case K Mod 4 Of
            0 : GLine(Hps, X, Y, NX, NY, CLR_BLUE);
            1 : GLine(Hps, X, Y, NX, NY, CLR_RED);
            2 : GLine(Hps, X, Y, NX, NY, CLR_DARKGREEN);
          Else
            GLine(Hps, X, Y, NX, NY, CLR_DARKPINK);
          End;
          X := NX; Y := NY;
          A := A + 91; L := L + 2.5;
        End;
        { la tortue au bout du trait }
        TVX[0] := X + 12 * Sin(A * Pi / 180); TVY[0] := Y + 12 * Cos(A * Pi / 180);
        TVX[1] := X - 6 * Sin(A * Pi / 180) - 7 * Cos(A * Pi / 180); TVY[1] := Y - 6 * Cos(A * Pi / 180) + 7 * Sin(A * Pi / 180);
        TVX[2] := X - 6 * Sin(A * Pi / 180) + 7 * Cos(A * Pi / 180); TVY[2] := Y - 6 * Cos(A * Pi / 180) - 7 * Sin(A * Pi / 180);
        GTri(Hps, TVX, TVY, CLR_GREEN, CLR_BLACK);
        GText(Hps, 150, 166, AppVer, CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 150, 140, 'Le langage de la tortue,', CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 150, 122, 'primitives en fran'#135'ais et en anglais.', CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 150, 96, 'Portage pour OS2-Zero de LOGO.PAS', CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 150, 78, 'du d'#130'p'#147't DEV-COOLS.', CLR_BLACK, CLR_PALEGRAY);
        GText(Hps, 150, 52, 'Sylvain Maltais - www.gladir.com', CLR_DARKBLUE, CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND : DlgEnd := ID_OK;
    WM_CHAR : AboutProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure AboutDialog;
Var W, H, B : LongInt;
Begin
  W := 470; H := 200;
  If Not DlgOpen('LGABOUT', 'A propos de Logo', W, H) Then Exit;
  B := Ctl(WC_BUTTON, Z('OK'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, 10, 96, 26, ID_OK);
  Dummy := DlgRun(B);
  DlgClose;
End;

{ ------------------------------------------------------- disposition }

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; BX, K, Spare : LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  CmdY0 := StatH; CmdY1 := StatH + CmdH;
  OutRows := 5;
  If LayMode = 2 Then OutRows := 8;
  Spare := CH - CmdY1 - 12 - 4 * ChH;
  While (OutRows > 1) And (OutRows * ChH + 4 > Spare - 4 * ChH) Do Dec(OutRows);
  OutY0 := CmdY1 + 2; OutY1 := OutY0 + OutRows * ChH + 4;
  MainY0 := OutY1 + 4; MainY1 := CH - 3;
  If MainY1 < MainY0 + ChH Then MainY1 := MainY0 + ChH;
  Case LayMode Of
    1 : Begin EdX0 := 3; EdX1 := 3; CvX0 := 3; CvX1 := CW - 4; End;
    2 : Begin EdX0 := 3; EdX1 := CW - 3; CvX0 := CW; CvX1 := CW; End;
  Else
    EdX0 := 3; EdX1 := (CW * 45) Div 100; CvX0 := EdX1 + 4; CvX1 := CW - 4;
  End;
  ViewW := MaxL(1, CvX1 - CvX0 - 1); ViewH := MaxL(1, MainY1 - MainY0 - 1);
  OutCols := MaxL(20, (CW - 6 - SbW - 10) Div ChW);
  If LayMode = 1 Then
    Dummy := WinSetWindowPos(EdSb, HWND_TOP, 0, 0, 0, 0, SWP_HIDE)
  Else
    Dummy := WinSetWindowPos(EdSb, HWND_TOP, EdX1 - SbW, MainY0 + 1, SbW, MainY1 - MainY0 - 1,
                             SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(OutSb, HWND_TOP, CW - 3 - SbW, OutY0 + 1, SbW, OutY1 - OutY0 - 1,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  BX := CW - 3 * (BtnW + 4) - 2;
  K := CmdY0 + 3;
  Dummy := WinSetWindowPos(BtnRun, HWND_TOP, BX, K, BtnW, CmdH - 6, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(BtnStop, HWND_TOP, BX + BtnW + 4, K, BtnW, CmdH - 6, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(BtnClr, HWND_TOP, BX + 2 * (BtnW + 4), K, BtnW, CmdH - 6, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  CmdX0 := 28; CmdX1 := BX - 8;
  EdShowCaret;
  EdSyncBar;
End;

Procedure SetLayout(M : LongInt);
Begin
  If (M < 0) Or (M > 2) Then Exit;
  LayMode := M;
  If (LayMode = 1) And (FocPn = PN_ED) Then FocPn := PN_CMD;
  Layout;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ -------------------------------------------------------- dessin }

Function EdColorOf(Const S : String; Var Cl : Array Of Byte) : LongInt;
Var I, J, K, C, Pr : LongInt; W : String; AfterTo : Boolean;
Begin
  EdColorOf := 0;
  I := 1; AfterTo := False;
  While I <= Length(S) Do
  Begin
    If S[I] = ';' Then
    Begin
      For K := I To Length(S) Do Cl[K] := 4;
      Exit;
    End;
    If S[I] = ' ' Then Begin Cl[I] := 0; Inc(I); Continue; End;
    J := I;
    If S[I] = '"' Then
    Begin
      While (J <= Length(S)) And Not (S[J] In [' ', '[', ']', '(', ')']) Do Inc(J);
      C := 5;
    End
    Else If S[I] = ':' Then
    Begin
      Inc(J);
      While (J <= Length(S)) And IsWordCh(S[J]) Do Inc(J);
      C := 3;
    End
    Else If IsDigitCh(S[I]) Then
    Begin
      While (J <= Length(S)) And (IsDigitCh(S[J]) Or (S[J] = '.')) Do Inc(J);
      C := 6;
    End
    Else If IsWordCh(S[I]) Then
    Begin
      While (J <= Length(S)) And (IsWordCh(S[J]) Or ((S[J] = '-') And (J < Length(S)) And IsWordCh(S[J + 1]))) Do Inc(J);
      W := UpStr(Copy(S, I, J - I));
      Pr := PrimOf(W);
      If AfterTo Then C := 2
      Else If (Pr = pTO) Or (Pr = pEND) Then C := 2
      Else If Pr > 0 Then C := 1
      Else C := 0;
      AfterTo := Pr = pTO;
    End
    Else
    Begin
      J := I + 1;
      C := 7;
    End;
    For K := I To J - 1 Do Cl[K] := C;
    I := J;
  End;
End;

Procedure PaintEditor(Hps : LongInt);
Var R, L, Y, X, A, B, SA, SB, K, N, I, Fg, Bg, Base, Cols, Rows : LongInt; S, T : String;
    Cl : Array[0..256] Of Byte; Sel, Foc : Boolean;
Const
  ClrOf : Array[0..7] Of LongInt = (CLR_BLACK, CLR_BLUE, CLR_DARKRED, CLR_DARKCYAN, CLR_DARKGREEN, CLR_BROWN,
                                   CLR_DARKPINK, CLR_DARKGRAY);
Begin
  If LayMode = 1 Then Exit;
  Box(Hps, EdX0 + 1, MainY0 + 1, EdX1 - SbW - 1, MainY1 - 1, CLR_WHITE);
  Bevel(Hps, EdX0, MainY0, EdX1 - SbW, MainY1, False);
  Rows := EdRows; Cols := EdCols;
  If EdSel >= 0 Then SelRange(SA, SB) Else Begin SA := -1; SB := -1; End;
  Foc := FocPn = PN_ED;
  For R := 0 To Rows - 1 Do
  Begin
    L := EdTop + R;
    If L >= EdLines Then Break;
    Y := MainY1 - 2 - (R + 1) * ChH;
    S := EdLineStr(L);
    For K := 0 To 256 Do Cl[K] := 0;
    Dummy := EdColorOf(S, Cl);
    Base := LnSt^[L];
    If L + 1 = ErrLine Then Box(Hps, EdX0 + 1, Y, EdX1 - SbW - 1, Y + ChH - 1, CLR_YELLOW);
    { segments de meme couleur et meme etat de selection }
    I := EdLeft + 1;
    N := MinL(Length(S), EdLeft + Cols);
    While I <= N Do
    Begin
      Sel := (Base + I - 1 >= SA) And (Base + I - 1 < SB);
      K := I;
      While (K + 1 <= N) And (Cl[K + 1] = Cl[I]) And (((Base + K >= SA) And (Base + K < SB)) = Sel) Do Inc(K);
      T := Copy(S, I, K - I + 1);
      Fg := ClrOf[Cl[I] And 7];
      If L + 1 = ErrLine Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End;
      GText(Hps, EdX0 + 4 + (I - 1 - EdLeft) * ChW, Y, T, Fg, Bg);
      I := K + 1;
    End;
    { fin de ligne selectionnee }
    If (SA >= 0) And (LnEnd(L) >= SA) And (LnEnd(L) < SB) And (Length(S) - EdLeft < Cols) Then
    Begin
      X := EdX0 + 4 + MaxL(0, Length(S) - EdLeft) * ChW;
      Box(Hps, X, Y, X + ChW - 1, Y + ChH - 1, CLR_DARKBLUE);
    End;
    { curseur }
    If Foc And (EdCur >= Base) And (EdCur <= LnEnd(L)) Then
    Begin
      X := EdX0 + 4 + (EdCur - Base - EdLeft) * ChW;
      If (X >= EdX0 + 2) And (X < EdX1 - SbW - 1) Then
      Begin
        GLine(Hps, X, Y, X, Y + ChH - 1, CLR_BLACK);
        GLine(Hps, X + 1, Y, X + 1, Y + ChH - 1, CLR_BLACK);
      End;
    End;
  End;
  A := 0; B := 0;
End;

{ partie visible de l'image : W x H points a partir de (SX, SY) dans
  l'image, montres en (DX, DY) dans la fenetre }
Procedure CvGeom(Var W, H, SX, SY, DX, DY : LongInt);
Begin
  W := MinL(CvX1 - CvX0, CvW); H := MinL(MainY1 - MainY0, CvH);
  If W < 0 Then W := 0;
  If H < 0 Then H := 0;
  SX := (CvW - W) Div 2; SY := (CvH - H) Div 2;
  DX := CvX0 + ((CvX1 - CvX0) - W) Div 2; DY := MainY0 + ((MainY1 - MainY0) - H) Div 2;
End;

{ rectangle de la tortue a l'ecran ; False si cachee ou hors de vue }
Function TurtleScr(Var CX, CY : LongInt) : Boolean;
Var W, H, SX, SY, DX, DY : LongInt;
Begin
  TurtleScr := False;
  If (LayMode = 2) Or Not TurtleShown Then Exit;
  If (TX > 1000) Or (TX < -1000) Or (TY > 1000) Or (TY < -1000) Then Exit;
  CvGeom(W, H, SX, SY, DX, DY);
  CX := DX + OrgX - SX + Round(TX); CY := DY + OrgY - SY + Round(TY);
  TurtleScr := (CX > DX - 16) And (CX < DX + W + 16) And (CY > DY - 16) And (CY < DY + H + 16);
End;

{ la tortue : triangle vert borde de noir, dessine par-dessus l'image }
Procedure PaintTurtle(Hps : LongInt);
Var CX, CY, Out : LongInt; Px, Py, Dx, Dy : Double;
    VX, VY : Array[0..2] Of Double;
Begin
  TbOn := False;
  If Not TurtleScr(CX, CY) Then Exit;
  Px := CX + (TX - Round(TX)); Py := CY + (TY - Round(TY));
  Dx := DegSin(TH); Dy := DegCos(TH);
  VX[0] := Px + 12 * Dx; VY[0] := Py + 12 * Dy;
  VX[1] := Px - 6 * Dx - 7 * Dy; VY[1] := Py - 6 * Dy + 7 * Dx;
  VX[2] := Px - 6 * Dx + 7 * Dy; VY[2] := Py - 6 * Dy - 7 * Dx;
  If BgColor = 0 Then Out := CLR_WHITE Else Out := CLR_BLACK;
  GTri(Hps, VX, VY, CLR_GREEN, Out);
  GLine(Hps, CX, CY, CX, CY, Out);
  TbOn := True; TbX := CX; TbY := CY;
End;

Procedure PaintCanvas(Hps : LongInt; Var U : Array Of LongInt);
Var P : Array[0..7] Of LongInt; SX, SY, W, H, DX, DY, K, G, Gx, Gy, X1, Y1, X2, Y2 : LongInt;
Begin
  If LayMode = 2 Then Exit;
  Bevel(Hps, CvX0 - 1, MainY0 - 1, CvX1 + 1, MainY1, False);
  CvGeom(W, H, SX, SY, DX, DY);
  If (W < CvX1 - CvX0) Or (H < MainY1 - MainY0) Then
  Begin
    Box(Hps, CvX0, MainY0, CvX1, DY - 1, CLR_DARKGRAY);
    Box(Hps, CvX0, DY + H, CvX1, MainY1 - 1, CLR_DARKGRAY);
    Box(Hps, CvX0, DY, DX - 1, DY + H - 1, CLR_DARKGRAY);
    Box(Hps, DX + W, DY, CvX1, DY + H - 1, CLR_DARKGRAY);
  End;
  { seulement la partie a redessiner de l'image }
  X1 := MaxL(DX, U[0]); Y1 := MaxL(DY, U[1]); X2 := MinL(DX + W, U[2]); Y2 := MinL(DY + H, U[3]);
  If (X2 > X1) And (Y2 > Y1) Then
  Begin
    P[0] := X1; P[1] := Y1; P[2] := X2; P[3] := Y2;
    P[4] := SX + X1 - DX; P[5] := SY + Y1 - DY; P[6] := SX + X2 - DX; P[7] := SY + Y2 - DY;
    Dummy := GpiDrawBits(Hps, LongInt(Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  End;
  If ShowGrid Then
  Begin
    { grille tous les 50 pas, axes plus fonces }
    G := 50;
    For K := -6 To 6 Do
    Begin
      Gx := DX + (OrgX - SX) + K * G;
      If (Gx >= DX) And (Gx < DX + W) Then
        If K = 0 Then GLine(Hps, Gx, DY, Gx, DY + H - 1, CLR_DARKGRAY) Else GLine(Hps, Gx, DY, Gx, DY + H - 1, CLR_PALEGRAY);
      Gy := DY + (OrgY - SY) + K * G;
      If (Gy >= DY) And (Gy < DY + H) Then
        If K = 0 Then GLine(Hps, DX, Gy, DX + W - 1, Gy, CLR_DARKGRAY) Else GLine(Hps, DX, Gy, DX + W - 1, Gy, CLR_PALEGRAY);
    End;
  End;
  PaintTurtle(Hps);
End;

{ apres un changement de l'image : seulement les parties touchees }
Procedure CanvasUpdate;
Var W, H, SX, SY, DX, DY, X1, Y1, X2, Y2, CX, CY : LongInt; All : Boolean;
Begin
  { copie et remise a zero sans attendre (l'autre fil peut tracer) }
  All := DirtyAll;
  X1 := DirtyX1; Y1 := DirtyY1; X2 := DirtyX2; Y2 := DirtyY2;
  DirtyReset;
  If LayMode = 2 Then Exit;
  If All Then
  Begin
    InvCanvas;
    Exit;
  End;
  CvGeom(W, H, SX, SY, DX, DY);
  If X2 >= X1 Then Invalidate(DX + X1 - SX - 1, DY + Y1 - SY - 1, DX + X2 - SX + 2, DY + Y2 - SY + 2);
  If TbOn Then Invalidate(TbX - 16, TbY - 16, TbX + 17, TbY + 17);
  If TurtleScr(CX, CY) Then Invalidate(CX - 16, CY - 16, CX + 17, CY + 17);
End;

Function OutRowsMax : LongInt;
Begin
  OutRowsMax := MaxL(0, OutCount - OutRows);
End;

Procedure OutSyncBar;
Var M : LongInt;
Begin
  If OutSb = 0 Then Exit;
  M := OutRowsMax;
  If OutScroll > M Then OutScroll := M;
  If OutScroll < 0 Then OutScroll := 0;
  Dummy := WinSendMsg(OutSb, SBM_SETSCROLLBAR, M - OutScroll, M Shl 16);
  Dummy := WinSendMsg(OutSb, SBM_SETTHUMBSIZE, MinL(OutRows, MaxL(1, OutCount)) Or (MaxL(1, OutCount) Shl 16), 0);
End;

Function OutFirst : LongInt;
Begin
  OutFirst := MaxL(0, OutCount - OutRows - OutScroll);
End;

Procedure PaintOutput(Hps : LongInt);
Var R, I, J, Y, Fg, Bg : LongInt; S : String;
Begin
  Bg := VgaClr[TxtBg And 15];
  Box(Hps, 4, OutY0 + 1, CW - SbW - 4, OutY1 - 1, Bg);
  Bevel(Hps, 3, OutY0, CW - SbW - 3, OutY1, False);
  J := OutFirst;
  For R := 0 To OutRows - 1 Do
  Begin
    I := J + R;
    If I >= OutCount Then Break;
    Y := OutY1 - 2 - (R + 1) * ChH;
    S := OutTxt[(OutHead + I) Mod OutMax];
    Case OutCol[(OutHead + I) Mod OutMax] Of
      OC_ERR : Fg := CLR_RED;
      OC_ECHO : Fg := CLR_DARKBLUE;
      OC_INFO : Fg := CLR_DARKGREEN;
    Else
      Fg := VgaClr[TxtFg And 15];
    End;
    If (Fg = Bg) Then
      If Bg = CLR_BLACK Then Fg := CLR_WHITE Else Fg := CLR_BLACK;
    If Length(S) > OutCols Then S := Copy(S, 1, OutCols);
    GText(Hps, 8, Y, S, Fg, Bg);
  End;
End;

Procedure PaintCmd(Hps : LongInt);
Var Y, X, N : LongInt; S, P : String;
Begin
  Box(Hps, 0, CmdY0, CmdX1 + 3, CmdY1 - 1, CLR_PALEGRAY);
  If DefMode Then P := '>' Else If WaitInput Then P := '?:' Else P := '?';
  GText(Hps, 8, CmdY0 + 6, P, CLR_DARKBLUE, CLR_PALEGRAY);
  Box(Hps, CmdX0 + 1, CmdY0 + 4, CmdX1 - 1, CmdY1 - 5, CLR_WHITE);
  Bevel(Hps, CmdX0, CmdY0 + 3, CmdX1, CmdY1 - 4, False);
  N := MaxL(1, (CmdX1 - CmdX0 - 8) Div ChW);
  If CmdCur < CmdLeft Then CmdLeft := CmdCur;
  If CmdCur > CmdLeft + N - 1 Then CmdLeft := CmdCur - N + 1;
  S := Copy(CmdS, CmdLeft + 1, N);
  Y := CmdY0 + 6;
  GText(Hps, CmdX0 + 4, Y, S, CLR_BLACK, CLR_WHITE);
  If FocPn = PN_CMD Then
  Begin
    X := CmdX0 + 4 + (CmdCur - CmdLeft) * ChW;
    GLine(Hps, X, Y, X, Y + ChH - 1, CLR_BLACK);
    GLine(Hps, X + 1, Y, X + 1, Y + ChH - 1, CLR_BLACK);
  End;
End;

Function StateText : String;
Begin
  If Running Then
  Begin
    If WaitInput Then StateText := 'R'#130'ponse attendue'
    Else If StopReq Then StateText := 'Arr'#136't...'
    Else StateText := 'Ex'#130'cution...';
  End
  Else If DefMode Then StateText := 'D'#130'finition (FIN)'
  Else StateText := 'Pr'#136't';
End;

Function StatusText : String;
Var S, P : String; L : LongInt;
Begin
  S := StateText;
  While Length(S) < 17 Do S := S + ' ';
  P := 'X ' + FmtNum(Round(TX * 10) / 10) + '  Y ' + FmtNum(Round(TY * 10) / 10) + '  Cap ' +
       FmtNum(Round(TH * 10) / 10);
  If PenIsDown Then P := P + '  BC' Else P := P + '  LC';
  S := S + '| ' + P;
  If MouseInfo <> '' Then S := S + '  | ' + MouseInfo;
  L := LineOfPos(EdCur);
  S := S + '  | Ligne ' + IStr(L + 1) + ' Col ' + IStr(EdCur - LnSt^[L] + 1);
  StatusText := S;
End;

Procedure PaintStatus(Hps : LongInt);
Var S : String;
Begin
  Box(Hps, 0, 0, CW - 1, StatH - 1, CLR_PALEGRAY);
  Bevel(Hps, 2, 2, CW - 3, StatH - 3, False);
  S := StatusText;
  LastStat := S;
  If Length(S) > (CW - 12) Div ChW Then S := Copy(S, 1, (CW - 12) Div ChW);
  GText(Hps, 6, 3, S, CLR_BLACK, CLR_PALEGRAY);
End;

Function Touch(Var U : Array Of LongInt; X1, Y1, X2, Y2 : LongInt) : Boolean;
Begin
  Touch := (U[0] <= X2) And (U[2] >= X1) And (U[1] <= Y2) And (U[3] >= Y1);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; U : Array[0..3] Of LongInt;
Begin
  U[0] := 0; U[1] := 0; U[2] := 0; U[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@U));
  If (U[2] <= U[0]) Or (U[3] <= U[1]) Then
  Begin
    U[0] := 0; U[1] := 0; U[2] := CW; U[3] := CH;
  End;
  { tout redessine (disposition changee) : fond gris d'abord }
  If (U[0] <= 0) And (U[1] <= 0) And (U[2] >= CW) And (U[3] >= CH) Then Box(Hps, 0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  { fond gris des separations }
  If Touch(U, 0, OutY1, CW, MainY0) Then Box(Hps, 0, OutY1 + 1, CW - 1, MainY0 - 2, CLR_PALEGRAY);
  If Touch(U, 0, MainY1, CW, CH) Then Box(Hps, 0, MainY1 + 1, CW - 1, CH - 1, CLR_PALEGRAY);
  If Touch(U, 0, MainY0 - 2, 3, CH) Then Box(Hps, 0, MainY0 - 2, 2, CH - 1, CLR_PALEGRAY);
  If Touch(U, CW - 4, MainY0 - 2, CW, CH) Then Box(Hps, CW - 3, MainY0 - 2, CW - 1, CH - 1, CLR_PALEGRAY);
  If Touch(U, 0, OutY0 - 2, CW, OutY0 + 1) Then Box(Hps, 0, CmdY1, CW - 1, OutY0 - 1, CLR_PALEGRAY);
  If Touch(U, 0, OutY0, 3, OutY1) Then Box(Hps, 0, OutY0, 2, OutY1, CLR_PALEGRAY);
  If Touch(U, CW - 3, OutY0, CW, OutY1) Then Box(Hps, CW - 2, OutY0, CW - 1, OutY1, CLR_PALEGRAY);
  If (LayMode = 0) And Touch(U, EdX1 - 1, MainY0 - 2, CvX0, CH) Then Box(Hps, EdX1 + 1, MainY0 - 2, CvX0 - 2, CH - 1, CLR_PALEGRAY);
  If (LayMode <> 1) And Touch(U, EdX0, MainY0, EdX1, MainY1 + 1) Then PaintEditor(Hps);
  If (LayMode <> 2) And Touch(U, CvX0 - 1, MainY0 - 1, CvX1 + 1, MainY1 + 1) Then PaintCanvas(Hps, U);
  If Touch(U, 0, OutY0, CW, OutY1 + 1) Then PaintOutput(Hps);
  If Touch(U, 0, CmdY0, CmdX1 + 3, CmdY1) Then PaintCmd(Hps);
  If Touch(U, CmdX1 + 3, CmdY0, CW, CmdY1) Then Box(Hps, CmdX1 + 4, CmdY0, CW - 1, CmdY1 - 1, CLR_PALEGRAY);
  If Touch(U, 0, 0, CW, StatH) Then PaintStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ ------------------------------------------------------------ menus }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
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

Procedure MItem(Style, Attr, Id : LongInt; Const S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var H0, H1, H2, K : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_FILE, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau'#9'Ctrl+N');
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...'#9'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer'#9'Ctrl+S');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MSep;
  MItem(MIS_TEXT, 0, CM_LOADBMP, '~Charger un dessin (BMP)...');
  MItem(MIS_TEXT, 0, CM_SAVEBMP, 'Enregistrer le ~dessin (BMP)...');
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter'#9'F3');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_EDIT, '~Edition');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler'#9'Ctrl+Z');
  MSep;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper'#9'Ctrl+X');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier'#9'Ctrl+C');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller'#9'Ctrl+V');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer'#9'Suppr');
  MSep;
  MItem(MIS_TEXT, 0, CM_SELALL, '~Tout s'#130'lectionner'#9'Ctrl+A');
  MenuClose(H1, 8);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_RUN, 'E~x'#130'cuter');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, '~Ex'#130'cuter le programme'#9'F5');
  MItem(MIS_TEXT, 0, CM_RUNLINE, 'Ex'#130'cuter la ~ligne'#9'F8');
  MItem(MIS_TEXT, 0, CM_STOP, '~Arr'#136'ter'#9'Echap');
  MSep;
  MItem(MIS_TEXT, 0, CM_CS, 'Effacer le ~dessin');
  MItem(MIS_TEXT, 0, CM_CLEAROUT, 'Effacer la ~sortie');
  MItem(MIS_TEXT, 0, CM_PROCS, 'Liste des ~proc'#130'dures');
  MSep;
  MItem(MIS_TEXT, 0, CM_RESET, '~R'#130'initialiser');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_TURTLE, '~Tortue');
  H1 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_SPEED, '~Vitesse');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SPD0, '~Rapide');
  MItem(MIS_TEXT, 0, CM_SPD1, '~Moyenne');
  MItem(MIS_TEXT, 0, CM_SPD2, '~Lente');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, CM_TURTLE, '~Montrer la tortue');
  MItem(MIS_TEXT, 0, CM_GRID, '~Grille et axes');
  MItem(MIS_TEXT, 0, CM_HOME, '~Origine (centre, cap 0)');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_PC, '~Couleur du crayon');
  H2 := MenuOpen;
  For K := 0 To 15 Do MItem(MIS_TEXT, 0, CM_PC0 + K, IStr(K) + ' ' + ColName[K]);
  MenuClose(H2, 16);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_BG, 'Couleur du ~fond');
  H2 := MenuOpen;
  For K := 0 To 15 Do MItem(MIS_TEXT, 0, CM_BG0 + K, IStr(K) + ' ' + ColName[K]);
  MenuClose(H2, 16);
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_LAYOUT, '~Disposition');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_LAY0, '~Editeur et dessin');
  MItem(MIS_TEXT, 0, CM_LAY1, '~Dessin en plein '#130'cran');
  MItem(MIS_TEXT, 0, CM_LAY2, '~Texte seulement');
  MenuClose(H2, 3);
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_EXAMPLES, 'Exe~mples');
  H1 := MenuOpen;
  For K := 0 To NbEx - 1 Do MItem(MIS_TEXT, 0, CM_EX0 + K, ExName[K]);
  MenuClose(H1, NbEx);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, SM_HELP, '~Aide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_HELPPRIM, '~Primitives'#9'F1');
  MItem(MIS_TEXT, 0, CM_HELPUSE, '~Utilisation');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Logo...');
  MenuClose(H1, 4);
  MenuClose(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuGray(Id : LongInt; Off : Boolean);
Var V : LongInt;
Begin
  If Off Then V := MIA_DISABLED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (V Shl 16));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := MIA_CHECKED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (V Shl 16));
End;

{ ------------------------------------------------------- commandes }

Procedure SetFocusPane(P : LongInt);
Begin
  If (P = PN_ED) And (LayMode = 1) Then P := PN_CMD;
  If FocPn <> P Then
  Begin
    FocPn := P;
    InvEditor; InvCmd;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function AskSave : Boolean;
Var R : LongInt; N : String;
Begin
  AskSave := True;
  If Not EdDirty Then Exit;
  If FileName = '' Then N := 'Le programme' Else N := BaseName(FileName);
  R := MsgBox(N + ' a '#130't'#130' modifi'#130'. Enregistrer les modifications ?', MB_YESNOCANCEL Or MB_ICONQUESTION);
  If R = MBID_YES Then
  Begin
    If FileName = '' Then
    Begin
      N := CurDir + 'SANSNOM.LGO';
      If Not FileDialog(True, 'Enregistrer sous', '*.LGO', N) Then
      Begin
        AskSave := False;
        Exit;
      End;
      N := FullName(N, '.LGO');
    End
    Else N := FileName;
    AskSave := SaveProgram(N);
  End
  Else If R <> MBID_NO Then AskSave := False;
End;

Procedure BusyMsg;
Begin
  OutLine('Un programme s''ex'#130'cute : Arr'#136'ter (Echap) d''abord.', OC_INFO);
  Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

Procedure CopyJobSrc;
Begin
  If EdLen > 0 Then Move(EdBuf^, JobSrc^, EdLen);
  JobLen := EdLen;
  JobGen := EdGen;
End;

Procedure RunProgram;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  ErrLine := 0;
  InvEditor;
  CopyJobSrc;
  If FileName <> '' Then OutLine('Ex'#130'cution de ' + BaseName(FileName), OC_INFO)
  Else OutLine('Ex'#130'cution du programme', OC_INFO);
  Dummy := Ord(StartJob(RM_PROG));
  InvStatus;
End;

Procedure RunCommand(Const S : String);
Begin
  If Running Then Begin BusyMsg; Exit; End;
  JobText := S;
  JobScan := EdGen <> ScannedGen;
  If JobScan Then CopyJobSrc;
  Dummy := Ord(StartJob(RM_CMD));
  InvStatus;
End;

Procedure AddHist(Const S : String);
Var K : LongInt;
Begin
  If S = '' Then Exit;
  If (HistN > 0) And (Hist[HistN - 1] = S) Then Begin HistPos := HistN; Exit; End;
  If HistN >= HistMax Then
  Begin
    For K := 0 To HistMax - 2 Do Hist[K] := Hist[K + 1];
    HistN := HistMax - 1;
  End;
  Hist[HistN] := S;
  Inc(HistN);
  HistPos := HistN;
End;

{ POUR ... FIN tape dans la ligne de commande : ajoute au programme }
Procedure DefDone;
Var K : LongInt;
Begin
  DefMode := False;
  Group := False; Snap;
  EdCur := EdLen;
  If (EdLen > 0) And (EdBuf^[EdLen - 1] <> 13) Then InsertStr(#13);
  For K := 0 To DefN - 1 Do InsertStr(DefTxt[K] + #13);
  EdChanged;
  OutLine('Proc'#130'dure ajout'#130'e '#133' la fin du programme.', OC_INFO);
  DefN := 0;
End;

Function FirstWord(Const S : String) : String;
Var I, J : LongInt;
Begin
  I := 1;
  While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
  J := I;
  While (J <= Length(S)) And (S[J] <> ' ') Do Inc(J);
  FirstWord := UpStr(Copy(S, I, J - I));
End;

Procedure CmdEnter;
Var S, W, W3 : String; I : LongInt;
Begin
  S := CmdS;
  If Running And WaitInput Then
  Begin
    InputText := S;
    InputReady := True;
    CmdS := ''; CmdCur := 0; CmdLeft := 0;
    InvCmd;
    Exit;
  End;
  If Running Then Begin BusyMsg; Exit; End;
  AddHist(S);
  CmdS := ''; CmdCur := 0; CmdLeft := 0;
  InvCmd;
  W := FirstWord(S);
  If DefMode Then
  Begin
    OutLine('> ' + S, OC_ECHO);
    If DefN <= High(DefTxt) Then
    Begin
      If (W = 'FIN') Or (W = 'END') Or (W = 'FINI') Or (W = 'FINIR') Then DefTxt[DefN] := TrimS(S)
      Else DefTxt[DefN] := '  ' + TrimS(S);
      Inc(DefN);
    End;
    If (W = 'FIN') Or (W = 'END') Or (W = 'FINI') Or (W = 'FINIR') Then DefDone;
    InvStatus;
    Exit;
  End;
  If TrimS(S) = '' Then Exit;
  OutLine('? ' + S, OC_ECHO);
  If (W = 'POUR') Or (W = 'TO') Then
  Begin
    { forme boucle de LOGO.PAS : POUR I = 1 TO 10 ... }
    I := Pos(' ', TrimS(S));
    W3 := '';
    If I > 0 Then W3 := FirstWord(Copy(TrimS(S), I + 1, 255));
    I := Pos(W3, UpStr(S)) + Length(W3);
    W3 := FirstWord(Copy(S, I, 255));
    If Not ((W3 = '=') Or (Copy(W3, 1, 1) = '=') Or (W3 = 'TO') Or (W3 = 'A')) Then
    Begin
      DefMode := True;
      DefN := 1;
      DefTxt[0] := TrimS(S);
      OutLine('D'#130'finition : tapez les lignes, puis FIN.', OC_INFO);
      InvCmd; InvStatus;
      Exit;
    End;
  End;
  RunCommand(S);
End;

Procedure RunEdLine;
Var L : LongInt; S : String;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  L := LineOfPos(EdCur);
  S := TrimS(EdLineStr(L));
  If L + 1 < EdLines Then EdCur := LnSt^[L + 1];
  EdSel := -1;
  EdMoved;
  If (S = '') Or (S[1] = ';') Then Exit;
  OutLine('? ' + S, OC_ECHO);
  RunCommand(S);
End;

Procedure ApplyJobEnd;
Var P, L : LongInt; U : String;
Begin
  If ErrEdLine > 0 Then
  Begin
    ErrLine := ErrEdLine;
    If (ErrLine <= EdLines) And (LayMode <> 1) Then
    Begin
      L := ErrLine - 1;
      If (L < EdTop) Or (L >= EdTop + EdRows) Then EdTop := MaxL(0, L - EdRows Div 3);
      EdSyncBar;
    End;
    InvEditor;
    ErrEdLine := 0;
  End;
End;

Procedure ApplyRequests;
Var U : String; P : LongInt;
Begin
  If LayoutReq >= 0 Then
  Begin
    SetLayout(LayoutReq);
    LayoutReq := -1;
  End;
  If EditReq <> '' Then
  Begin
    U := EditReq;
    EditReq := '';
    If LayMode = 1 Then SetLayout(0);
    If U <> '*' Then
    Begin
      P := FindProc(U);
      If (P >= 0) And (Procs^[P].Src = SRC_ED) Then EdGotoLine(Procs^[P].Ln)
      Else OutLine(U + ' n''est pas dans le programme de l'''#130'diteur.', OC_INFO);
    End;
    SetFocusPane(PN_ED);
  End;
End;

Procedure OnTimer;
Var S : String;
Begin
  If ModalDepth > 0 Then Exit;
  ApplyRequests;
  If JobDone Then
  Begin
    JobDone := False;
    ApplyJobEnd;
    InvCmd;
    If ByeReq Then
    Begin
      ByeReq := False;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End;
  End;
  If CanvasDirty Then
  Begin
    CanvasDirty := False;
    CanvasUpdate;
  End;
  If OutDirty Then
  Begin
    OutDirty := False;
    OutScroll := 0;
    OutSyncBar;
    InvOutput;
  End;
  If WaitInput <> WasWaiting Then
  Begin
    WasWaiting := WaitInput;
    If WaitInput Then SetFocusPane(PN_CMD);
    InvCmd;
  End;
  If Running <> WasRunning Then
  Begin
    WasRunning := Running;
    InvCmd;
  End;
  S := StatusText;
  If S <> LastStat Then InvStatus;
End;

Procedure CmdNew;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  If Not AskSave Then Exit;
  ResetDoc;
  FileName := '';
  EdSyncBar;
  SetTitle;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure CmdOpen;
Var N : String;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  If Not AskSave Then Exit;
  If FileName <> '' Then N := FileName Else N := CurDir + '*.LGO';
  If FileDialog(False, 'Ouvrir un programme Logo', '*.LGO', N) Then
    If LoadProgram(FullName(N, '.LGO')) Then
    Begin
      Dummy := Ord(SetDir(DirOf(FileName)));
      OutLine(BaseName(FileName) + ' ouvert (F5 pour l''ex'#130'cuter).', OC_INFO);
    End;
  InvStatus;
End;

Function CmdSaveAs : Boolean;
Var N : String;
Begin
  CmdSaveAs := False;
  If FileName <> '' Then N := FileName Else N := CurDir + 'SANSNOM.LGO';
  If FileDialog(True, 'Enregistrer le programme sous', '*.LGO', N) Then
  Begin
    N := FullName(N, '.LGO');
    If FileExists(N) And (UpStr(N) <> FileName) Then
      If MsgBox(N + ' existe d'#130'j'#133'. Le remplacer ?', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
    CmdSaveAs := SaveProgram(N);
  End;
End;

Procedure CmdSave;
Begin
  If FileName = '' Then Dummy := Ord(CmdSaveAs)
  Else Dummy := Ord(SaveProgram(FileName));
End;

Procedure CmdSaveBmp;
Var N : String;
Begin
  N := CurDir + 'DESSIN.BMP';
  If FileDialog(True, 'Enregistrer le dessin (BMP)', '*.BMP', N) Then
  Begin
    N := FullName(N, '.BMP');
    If SaveBmp(N) Then OutLine('Dessin enregistr'#130' dans ' + N + ' (' + IStr(MinL(ViewW, CvW)) + ' x ' +
                               IStr(MinL(ViewH, CvH)) + ')', OC_INFO)
    Else MsgBox('Impossible d'''#130'crire ' + N, MB_OK Or MB_ICONERROR);
  End;
End;

Procedure CmdLoadBmp;
Var N, E : String;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  N := CurDir + '*.BMP';
  If FileDialog(False, 'Charger un dessin (BMP)', '*.BMP', N) Then
  Begin
    E := LoadBmp(FullName(N, '.BMP'));
    If E <> '' Then MsgBox(E, MB_OK Or MB_ICONERROR)
    Else OutLine('Dessin charg'#130' : ' + N, OC_INFO);
    InvCanvas;
  End;
End;

Procedure RunExample(K : LongInt);
Var N : String;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  If Not AskSave Then Exit;
  N := SmpDir + '\' + ExFile[K];
  If Not FileExists(N) Then
  Begin
    MsgBox('Exemple introuvable : ' + N, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If LoadProgram(N) Then
  Begin
    Dummy := Ord(SetDir(SmpDir));
    If LayMode = 2 Then SetLayout(0);
    RunProgram;
  End;
End;

Procedure ShowProcs;
Begin
  If Running Then Begin BusyMsg; Exit; End;
  CopyJobSrc;
  Dummy := Ord(StartJob(RM_SCAN));
End;

Procedure CmdPasteLine;
Var S : String;
Begin
  If ClipFirstLine(S) And (S <> '') Then
  Begin
    S := Copy(S, 1, 250 - Length(CmdS));
    Insert(S, CmdS, CmdCur + 1);
    CmdCur := CmdCur + Length(S);
    InvCmd;
  End;
End;

Procedure EdKeyDelete(Back : Boolean);
Begin
  Snap; Group := False;
  If Not DelSel Then
  Begin
    If Back Then
    Begin
      If EdCur = 0 Then Exit;
      Dec(EdCur);
    End
    Else If EdCur >= EdLen Then Exit;
    Move(EdBuf^[EdCur + 1], EdBuf^[EdCur], EdLen - EdCur - 1);
    Dec(EdLen);
  End;
  EdChanged;
End;

Procedure Command(Id : LongInt);
Var A, B : LongInt;
Begin
  Case Id Of
    CM_NEW : CmdNew;
    CM_OPEN : CmdOpen;
    CM_SAVE : CmdSave;
    CM_SAVEAS : Dummy := Ord(CmdSaveAs);
    CM_SAVEBMP : CmdSaveBmp;
    CM_LOADBMP : CmdLoadBmp;
    CM_EXIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_UNDO : If FocPn = PN_ED Then EdUndoIt;
    CM_CUT, CM_COPY :
      If (FocPn = PN_ED) And (EdSel >= 0) Then
      Begin
        CopySel;
        If Id = CM_CUT Then
        Begin
          Snap; Group := False;
          Dummy := DelSel;
          EdChanged;
        End;
      End
      Else If (FocPn = PN_CMD) And (CmdS <> '') Then ClipPut(LongInt(@CmdS[1]), Length(CmdS));
    CM_PASTE :
      If FocPn = PN_ED Then EdPaste
      Else CmdPasteLine;
    CM_CLEAR :
      If FocPn = PN_ED Then
        If EdSel >= 0 Then Begin Snap; Group := False; Dummy := DelSel; EdChanged; End
        Else EdKeyDelete(False);
    CM_SELALL :
      If FocPn = PN_ED Then
      Begin
        EdSel := 0; EdCur := EdLen;
        EdMoved;
      End;
    CM_RUN : RunProgram;
    CM_RUNLINE : RunEdLine;
    CM_STOP :
      If Running Then
      Begin
        StopReq := True;
        InvStatus;
      End
      Else If DefMode Then
      Begin
        DefMode := False; DefN := 0;
        OutLine('D'#130'finition abandonn'#130'e.', OC_INFO);
        InvCmd;
      End;
    CM_CS :
      Begin
        CvClear;
        TX := 0; TY := 0; TH := 0;
        InvCanvas; InvStatus;
      End;
    CM_CLEAROUT : OutClear;
    CM_PROCS : ShowProcs;
    CM_RESET :
      If Running Then BusyMsg
      Else
      Begin
        TurtleReset;
        SpeedLvl := 10; TxtFg := 0; TxtBg := 15; NGlob := 0;
        OutLine('Tortue, couleurs et variables r'#130'initialis'#130'es.', OC_INFO);
        InvCanvas; InvOutput;
      End;
    CM_SPD0 : SpeedLvl := 10;
    CM_SPD1 : SpeedLvl := 7;
    CM_SPD2 : SpeedLvl := 3;
    CM_TURTLE : Begin TurtleShown := Not TurtleShown; InvCanvas; End;
    CM_GRID : Begin ShowGrid := Not ShowGrid; InvCanvas; End;
    CM_HOME : Begin TX := 0; TY := 0; TH := 0; InvCanvas; InvStatus; End;
    CM_LAY0, CM_LAY1, CM_LAY2 : SetLayout(Id - CM_LAY0);
    CM_HELPPRIM : HelpDialog(True);
    CM_HELPUSE : HelpDialog(False);
    CM_ABOUT : AboutDialog;
  Else
    If (Id >= CM_PC0) And (Id < CM_PC0 + 16) Then PenColor := Id - CM_PC0
    Else If (Id >= CM_BG0) And (Id < CM_BG0 + 16) Then Begin SetBg(Id - CM_BG0); InvCanvas; End
    Else If (Id >= CM_EX0) And (Id < CM_EX0 + NbEx) Then RunExample(Id - CM_EX0);
  End;
  A := 0; B := 0;
End;

{ ------------------------------------------------------- clavier }

Procedure EdMoveTo(P : LongInt; Shift : Boolean);
Begin
  If Shift Then
  Begin
    If EdSel < 0 Then EdSel := EdCur;
  End
  Else EdSel := -1;
  EdCur := MaxL(0, MinL(EdLen, P));
  If EdSel = EdCur Then EdSel := -1;
  Group := False;
  EdMoved;
End;

Procedure EdKey(Fl, Ch, Vk : LongInt);
Var L, C, Shift, Ctrl : LongInt; S : String; K : LongInt;
Begin
  Shift := Fl And KC_SHIFT; Ctrl := Fl And KC_CTRL;
  L := LineOfPos(EdCur);
  C := EdCur - LnSt^[L];
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT : Begin EdMoveTo(EdCur - 1, Shift <> 0); Exit; End;
      VK_RIGHT : Begin EdMoveTo(EdCur + 1, Shift <> 0); Exit; End;
      VK_UP :
        Begin
          If L > 0 Then EdMoveTo(LnSt^[L - 1] + MinL(C, LnEnd(L - 1) - LnSt^[L - 1]), Shift <> 0)
          Else EdMoveTo(0, Shift <> 0);
          Exit;
        End;
      VK_DOWN :
        Begin
          If L + 1 < EdLines Then EdMoveTo(LnSt^[L + 1] + MinL(C, LnEnd(L + 1) - LnSt^[L + 1]), Shift <> 0)
          Else EdMoveTo(EdLen, Shift <> 0);
          Exit;
        End;
      VK_HOME :
        Begin
          If Ctrl <> 0 Then EdMoveTo(0, Shift <> 0) Else EdMoveTo(LnSt^[L], Shift <> 0);
          Exit;
        End;
      VK_END :
        Begin
          If Ctrl <> 0 Then EdMoveTo(EdLen, Shift <> 0) Else EdMoveTo(LnEnd(L), Shift <> 0);
          Exit;
        End;
      VK_PAGEUP, VK_PAGEDOWN :
        Begin
          If Vk = VK_PAGEUP Then K := MaxL(0, L - EdRows + 1) Else K := MinL(EdLines - 1, L + EdRows - 1);
          EdTop := EdTop + (K - L);
          EdMoveTo(LnSt^[K] + MinL(C, LnEnd(K) - LnSt^[K]), Shift <> 0);
          Exit;
        End;
      VK_BACKSPACE : Begin EdKeyDelete(True); Exit; End;
      VK_DELETE :
        Begin
          If (Shift <> 0) And (EdSel >= 0) Then Command(CM_CUT) Else EdKeyDelete(False);
          Exit;
        End;
      VK_INSERT :
        Begin
          If Shift <> 0 Then Command(CM_PASTE) Else If Ctrl <> 0 Then Command(CM_COPY);
          Exit;
        End;
      VK_NEWLINE, VK_ENTER :
        Begin
          { retrait de la ligne precedente garde }
          S := EdLineStr(L);
          K := 0;
          While (K < Length(S)) And (K < C) And (S[K + 1] = ' ') Do Inc(K);
          Snap; Group := False;
          Dummy := DelSel;
          InsertStr(#13);
          While K > 0 Do Begin InsertStr(' '); Dec(K); End;
          EdChanged;
          Exit;
        End;
      VK_TAB :
        Begin
          Snap; Group := True;
          Dummy := DelSel;
          InsertStr('  ');
          EdChanged;
          Exit;
        End;
    End;
  If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And (Ctrl = 0) Then
  Begin
    Snap; Group := True;
    Dummy := DelSel;
    InsertText(LongInt(@Ch), 1);
    EdChanged;
  End;
End;

Procedure CmdKey(Fl, Ch, Vk : LongInt);
Begin
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT : Begin If CmdCur > 0 Then Dec(CmdCur); InvCmd; Exit; End;
      VK_RIGHT : Begin If CmdCur < Length(CmdS) Then Inc(CmdCur); InvCmd; Exit; End;
      VK_HOME : Begin CmdCur := 0; InvCmd; Exit; End;
      VK_END : Begin CmdCur := Length(CmdS); InvCmd; Exit; End;
      VK_UP :
        Begin
          If HistPos > 0 Then
          Begin
            Dec(HistPos);
            CmdS := Hist[HistPos]; CmdCur := Length(CmdS);
            InvCmd;
          End;
          Exit;
        End;
      VK_DOWN :
        Begin
          If HistPos < HistN - 1 Then
          Begin
            Inc(HistPos);
            CmdS := Hist[HistPos];
          End
          Else
          Begin
            HistPos := HistN;
            CmdS := '';
          End;
          CmdCur := Length(CmdS);
          InvCmd;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          If CmdCur > 0 Then
          Begin
            Delete(CmdS, CmdCur, 1);
            Dec(CmdCur);
          End;
          InvCmd;
          Exit;
        End;
      VK_DELETE :
        Begin
          If CmdCur < Length(CmdS) Then Delete(CmdS, CmdCur + 1, 1);
          InvCmd;
          Exit;
        End;
      VK_NEWLINE, VK_ENTER : Begin CmdEnter; Exit; End;
      VK_INSERT : Begin If (Fl And KC_SHIFT) <> 0 Then CmdPasteLine; Exit; End;
      VK_TAB : Exit;
    End;
  If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) And ((Fl And KC_CTRL) = 0) And (Length(CmdS) < 250) Then
  Begin
    Insert(Chr(Ch), CmdS, CmdCur + 1);
    Inc(CmdCur);
    InvCmd;
  End;
End;

Procedure DoKey(Fl, Ch, Vk : LongInt);
Var U : LongInt;
Begin
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_F1 : Begin Command(CM_HELPPRIM); Exit; End;
      VK_F3 : Begin Command(CM_EXIT); Exit; End;
      VK_F5 : Begin Command(CM_RUN); Exit; End;
      VK_F8 : Begin Command(CM_RUNLINE); Exit; End;
      VK_F6 :
        Begin
          If FocPn = PN_ED Then SetFocusPane(PN_CMD) Else SetFocusPane(PN_ED);
          Exit;
        End;
      VK_ESC :
        Begin
          If Running Or DefMode Then Command(CM_STOP)
          Else If FocPn = PN_CMD Then Begin CmdS := ''; CmdCur := 0; InvCmd; End
          Else If EdSel >= 0 Then Begin EdSel := -1; InvEditor; End;
          Exit;
        End;
    End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    U := Ch;
    If (U >= 1) And (U <= 26) Then U := U + 64;
    If (U >= 97) And (U <= 122) Then U := U - 32;
    Case Chr(U And 255) Of
      'N' : Begin Command(CM_NEW); Exit; End;
      'O' : Begin Command(CM_OPEN); Exit; End;
      'S' : Begin Command(CM_SAVE); Exit; End;
      'Z' : Begin Command(CM_UNDO); Exit; End;
      'X' : Begin Command(CM_CUT); Exit; End;
      'C' : Begin Command(CM_COPY); Exit; End;
      'V' : Begin Command(CM_PASTE); Exit; End;
      'A' : Begin Command(CM_SELALL); Exit; End;
    End;
  End;
  If FocPn = PN_ED Then EdKey(Fl, Ch, Vk) Else CmdKey(Fl, Ch, Vk);
End;

{ --------------------------------------------------------- souris }

Function EdHit(X, Y : LongInt) : LongInt;
Var R, C, L : LongInt;
Begin
  R := (MainY1 - 2 - Y) Div ChH;
  If Y > MainY1 - 2 Then R := -1;
  L := EdTop + R;
  If L < 0 Then L := 0;
  If L >= EdLines Then
  Begin
    EdHit := EdLen;
    Exit;
  End;
  C := (X - EdX0 - 4 + ChW Div 2) Div ChW + EdLeft;
  If C < 0 Then C := 0;
  EdHit := LnSt^[L] + MinL(C, LnEnd(L) - LnSt^[L]);
End;

Function InEditor(X, Y : LongInt) : Boolean;
Begin
  InEditor := (LayMode <> 1) And (X >= EdX0) And (X < EdX1 - SbW) And (Y >= MainY0) And (Y <= MainY1);
End;

Function InCanvas(X, Y : LongInt) : Boolean;
Begin
  InCanvas := (LayMode <> 2) And (X >= CvX0) And (X <= CvX1) And (Y >= MainY0) And (Y <= MainY1);
End;

Function InOutput(X, Y : LongInt) : Boolean;
Begin
  InOutput := (X < CW - SbW - 3) And (Y >= OutY0) And (Y <= OutY1);
End;

Procedure CanvasMouse(X, Y : LongInt);
Var W, H, SX, SY, DX, DY : LongInt; S : String;
Begin
  S := '';
  If InCanvas(X, Y) Then
  Begin
    W := MinL(CvX1 - CvX0, CvW); H := MinL(MainY1 - MainY0, CvH);
    SX := (CvW - W) Div 2; SY := (CvH - H) Div 2;
    DX := CvX0 + ((CvX1 - CvX0) - W) Div 2; DY := MainY0 + ((MainY1 - MainY0) - H) Div 2;
    S := 'Souris ' + IStr(X - DX + SX - OrgX) + ',' + IStr(Y - DY + SY - OrgY);
  End;
  If S <> MouseInfo Then
  Begin
    MouseInfo := S;
    InvStatus;
  End;
End;

Procedure OutDblClick(Y : LongInt);
Var R, I : LongInt;
Begin
  R := (OutY1 - 2 - Y) Div ChH;
  I := OutFirst + R;
  If (R < 0) Or (I >= OutCount) Then Exit;
  I := (OutHead + I) Mod OutMax;
  If OutRef[I] > 0 Then
  Begin
    If LayMode = 1 Then SetLayout(0);
    EdGotoLine(OutRef[I]);
    ErrLine := OutRef[I];
    SetFocusPane(PN_ED);
    InvEditor;
  End;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, N, K : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : ClientProc := 0;
    WM_SIZE :
      Begin
        Layout;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_TIMER :
      If Lo16(Mp1) = TimerId Then OnTimer
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If InEditor(X, Y) Then
        Begin
          SetFocusPane(PN_ED);
          N := EdHit(X, Y);
          If Msg = WM_BUTTON1DBLCLK Then
          Begin
            { double clic : le mot }
            K := N;
            While (K > 0) And IsWordCh(Chr(EdBuf^[K - 1])) And (EdBuf^[K - 1] <> 13) Do Dec(K);
            EdSel := K;
            While (N < EdLen) And IsWordCh(Chr(EdBuf^[N])) And (EdBuf^[N] <> 13) Do Inc(N);
            EdCur := N;
            If EdSel = EdCur Then EdSel := -1;
            EdMoved;
          End
          Else
          Begin
            EdCur := N; EdSel := N; Group := False;
            MouseDown := True;
            Dummy := WinSetCapture(HWND_DESKTOP, H);
            EdMoved;
          End;
        End
        Else If (Y >= CmdY0) And (Y < CmdY1) And (X < CmdX1) Then
        Begin
          SetFocusPane(PN_CMD);
          If X > CmdX0 Then
          Begin
            CmdCur := MinL(Length(CmdS), MaxL(0, CmdLeft + (X - CmdX0 - 4 + ChW Div 2) Div ChW));
            InvCmd;
          End;
        End
        Else If InOutput(X, Y) Then
        Begin
          If Msg = WM_BUTTON1DBLCLK Then OutDblClick(Y);
        End;
        ClientProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := S16(Mp1 Shr 16);
        MouseX := X; MouseY := Y;
        If MouseDown Then
        Begin
          N := EdHit(X, Y);
          If Y < MainY0 Then
          Begin
            If EdTop + EdRows < EdLines Then Inc(EdTop);
          End
          Else If (Y > MainY1) And (EdTop > 0) Then Dec(EdTop);
          If N <> EdCur Then
          Begin
            EdCur := N;
            EdMoved;
          End;
        End;
        CanvasMouse(X, Y);
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If MouseDown Then
        Begin
          MouseDown := False;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          If EdSel = EdCur Then EdSel := -1;
          InvEditor;
        End;
        ClientProc := 1;
      End;
    WM_VSCROLL :
      Begin
        N := Lo16(Mp1);
        If N = 0 Then
        Begin
          { molette : la partie sous le pointeur }
          If InOutput(MouseX, MouseY) Then N := ID_OUTSB Else N := ID_EDSB;
        End;
        If N = ID_OUTSB Then
        Begin
          Case Hi16(Mp2) Of
            SB_LINEUP : Inc(OutScroll);
            SB_LINEDOWN : Dec(OutScroll);
            SB_PAGEUP : OutScroll := OutScroll + OutRows - 1;
            SB_PAGEDOWN : OutScroll := OutScroll - OutRows + 1;
            SB_SLIDERTRACK, SB_SLIDERPOSITION : OutScroll := OutRowsMax - S16(Mp2);
          End;
          OutSyncBar;
          InvOutput;
        End
        Else If LayMode <> 1 Then
        Begin
          Case Hi16(Mp2) Of
            SB_LINEUP : Dec(EdTop);
            SB_LINEDOWN : Inc(EdTop);
            SB_PAGEUP : EdTop := EdTop - EdRows + 1;
            SB_PAGEDOWN : EdTop := EdTop + EdRows - 1;
            SB_SLIDERTRACK, SB_SLIDERPOSITION : EdTop := S16(Mp2);
          End;
          EdSyncBar;
          InvEditor;
        End;
      End;
    WM_CHAR :
      Begin
        If (Lo16(Mp1) And KC_KEYUP) = 0 Then
        Begin
          If (Lo16(Mp1) And KC_ALT) <> 0 Then
          Begin
            ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
            Exit;
          End;
          DoKey(Lo16(Mp1), Lo16(Mp2) And 255, Hi16(Mp2));
        End;
        ClientProc := 1;
      End;
    WM_INITMENU :
      Case Lo16(Mp1) Of
        SM_FILE :
          Begin
            MenuGray(CM_NEW, Running); MenuGray(CM_OPEN, Running); MenuGray(CM_LOADBMP, Running);
          End;
        SM_EDIT :
          Begin
            MenuGray(CM_UNDO, (FocPn <> PN_ED) Or Not UndoOk);
            MenuGray(CM_CUT, (FocPn = PN_ED) And (EdSel < 0));
            MenuGray(CM_COPY, (FocPn = PN_ED) And (EdSel < 0));
          End;
        SM_RUN :
          Begin
            MenuGray(CM_RUN, Running); MenuGray(CM_RUNLINE, Running);
            MenuGray(CM_STOP, Not Running And Not DefMode);
            MenuGray(CM_PROCS, Running); MenuGray(CM_RESET, Running);
          End;
        SM_TURTLE, SM_SPEED, SM_PC, SM_BG, SM_LAYOUT :
          Begin
            MenuCheck(CM_SPD0, SpeedLvl >= 9);
            MenuCheck(CM_SPD1, (SpeedLvl >= 5) And (SpeedLvl < 9));
            MenuCheck(CM_SPD2, SpeedLvl < 5);
            MenuCheck(CM_TURTLE, TurtleShown);
            MenuCheck(CM_GRID, ShowGrid);
            For K := 0 To 15 Do
            Begin
              MenuCheck(CM_PC0 + K, PenColor = K);
              MenuCheck(CM_BG0 + K, BgColor = K);
            End;
            For K := 0 To 2 Do MenuCheck(CM_LAY0 + K, LayMode = K);
          End;
        SM_EXAMPLES :
          For K := 0 To NbEx - 1 Do MenuGray(CM_EX0 + K, Running);
      End;
    WM_COMMAND :
      Begin
        N := Lo16(Mp1);
        Command(N);
        { un bouton garde le focus : il revient a la fenetre }
        If (N = CM_RUN) Or (N = CM_STOP) Or (N = CM_CS) Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_LGSTART :
      Begin
        If Mp1 <> 0 Then RunProgram;
      End;
    WM_CLOSE :
      Begin
        If Running Then
        Begin
          StopReq := True;
          K := 0;
          While Running And (K < 150) Do
          Begin
            Dummy := DosSleep(20);
            Inc(K);
          End;
        End;
        If AskSave Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Mode /TEST et programme principal                                     }
{ ==================================================================== }

Procedure TestRun(N : String);
Var Len, Cnt, Sum, K, X1, Y1, X2, Y2 : LongInt;
Begin
  TestMode := True;
  CvInit;
  InitInterp;
  ViewW := CvW; ViewH := CvH;
  N := SmpFile(N);
  N := FullName(N, '.LGO');
  Log('LOGO /TEST ' + N);
  Len := ReadWhole(N, JobSrc, EdMax - 16);
  If Len < 0 Then
  Begin
    Log('!! fichier introuvable : ' + N);
    Dummy := DosExit(1, 2);
  End;
  Dummy := Ord(SetDir(DirOf(N)));
  JobLen := Len; JobGen := 1;
  If Not StartJob(RM_PROG) Then
  Begin
    Log('!! fil impossible');
    Dummy := DosExit(1, 3);
  End;
  K := 0;
  While Running Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
    If K > 3000 Then
    Begin
      { 60 s au plus }
      StopReq := True;
      Log('!! plus de 60 s : arret demande');
      K := 0;
    End;
  End;
  If TestPart <> '' Then Log(TestPart);
  CvStats(Cnt, Sum);
  Log('-- procedures : ' + IStr(NProc) + ', segments : ' + IStr(SegCount));
  Log('-- tortue : X ' + FmtNum(TX) + ' Y ' + FmtNum(TY) + ' cap ' + FmtNum(TH) + ', crayon ' + IStr(PenColor) +
      ', fond ' + IStr(BgColor));
  Log('-- points dessines : ' + IStr(Cnt) + ', somme ' + IStr(Sum));
  { rectangle des points dessines (coordonnees du Logo) }
  X1 := CvW; Y1 := CvH; X2 := -1; Y2 := -1;
  For K := 0 To CvW * CvH - 1 Do
    If Fb^[K] <> BgIdx Then
    Begin
      If K Mod CvW < X1 Then X1 := K Mod CvW;
      If K Mod CvW > X2 Then X2 := K Mod CvW;
      If K Div CvW < Y1 Then Y1 := K Div CvW;
      If K Div CvW > Y2 Then Y2 := K Div CvW;
    End;
  If X2 >= 0 Then
    Log('-- dessin de X ' + IStr(X1 - OrgX) + ' a ' + IStr(X2 - OrgX) + ', de Y ' + IStr(Y1 - OrgY) + ' a ' + IStr(Y2 - OrgY));
  If Err Then Log('-- FIN AVEC ERREUR') Else Log('-- FIN OK');
  If Err Then Dummy := DosExit(1, 1) Else Dummy := DosExit(1, 0);
End;

Var
  Fl, Sw, Sh, W, H, I : LongInt;
  Arg, A1, A1U : String;
  OpenOnly, Help, TestOpt : Boolean;

BEGIN
  TestMode := False; ModalDepth := 0;
  Frame := 0; Client := 0; MenuHw := 0; DlgFr := 0;
  { ligne de commande }
  Arg := ''; OpenOnly := False; Help := False; TestOpt := False;
  For I := 1 To ParamCount Do
  Begin
    A1 := ParamStr(I);
    A1U := UpStr(A1);
    If (A1U = '/?') Or (A1U = '-?') Or (A1U = '/H') Or (A1U = '/AIDE') Or (A1U = '--HELP') Then Help := True
    Else If (A1U = '/TEST') Or (A1U = '-TEST') Then TestOpt := True
    Else If (A1U = '/E') Or (A1U = '-E') Then OpenOnly := True
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + A1;
    End;
  End;
  If (Arg <> '') And (Arg[1] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  If TestOpt Then
  Begin
    If Arg = '' Then
    Begin
      Log('LOGO /TEST : nom de fichier attendu');
      Dummy := DosExit(1, 2);
    End;
    TestRun(Arg);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  If Help Then
  Begin
    PutZ(LongInt(@TxtBuf),
      'LOGO [/E] [fichier.LGO]'#10#10 +
      'Ouvre et ex'#130'cute un programme Logo (.LGO) ;'#10 +
      '/E : ouvre le fichier sans l''ex'#130'cuter.'#10#10 +
      'LOGO /TEST fichier.LGO'#10 +
      'Ex'#130'cute le fichier sans fen'#136'tre : sortie, erreurs et r'#130'sum'#130' du dessin sur COM1.');
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, LongInt(@TxtBuf), Z2('Logo - aide'), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
    Dummy := DosExit(1, 0);
  End;
  CvInit;
  InitInterp;
  EdBuf := BigMem(EdMax + 16);
  EdUndo := BigMem(EdMax + 16);
  LnSt := BigMem((MaxLn + 1) * 4);
  SaveBuf := Nil;
  EdGen := 1; FileName := '';
  ResetDoc;
  CmdS := ''; CmdCur := 0; CmdLeft := 0; HistN := 0; HistPos := 0; DefMode := False; DefN := 0;
  LayMode := 0; FocPn := PN_CMD; LastStat := ''; MouseInfo := ''; WasRunning := False; WasWaiting := False;
  ShowGrid := False; MouseDown := False; TbOn := False;
  EdSb := 0; OutSb := 0;
  If Arg = '' Then SmpGo;
  Dummy := WinRegisterClass(Hab, Z('OS2LOGO'), LongInt(@ClientProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('LGFILE'), LongInt(@FileProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LGHELP'), LongInt(@HelpProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('LGABOUT'), LongInt(@AboutProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2LOGO'), Z2(AppTitle), WS_CLIPCHILDREN, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  EdSb := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, Client, HWND_TOP, ID_EDSB, 0, 0);
  OutSb := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, Client, HWND_TOP, ID_OUTSB, 0, 0);
  BtnRun := WinCreateWindow(Client, WC_BUTTON, Z('Ex'#130'cuter'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, BtnW, 22, Client,
                            HWND_TOP, CM_RUN, 0, 0);
  BtnStop := WinCreateWindow(Client, WC_BUTTON, Z('Arr'#136'ter'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, BtnW, 22, Client,
                             HWND_TOP, CM_STOP, 0, 0);
  BtnClr := WinCreateWindow(Client, WC_BUTTON, Z('Effacer'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, BtnW, 22, Client,
                            HWND_TOP, CM_CS, 0, 0);
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  W := MinL(640, Sw); H := MinL(470, Sh);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - W) Div 2, MaxL(0, (Sh - H) Div 2), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  SetTitle;
  OutLine(AppVer + ' - F1 : primitives, F5 : ex'#130'cuter le programme.', OC_INFO);
  OutLine('Tapez une instruction sur la ligne "?" (ex. : REPETE 4 [AV 100 TD 90]).', OC_INFO);
  If Arg <> '' Then
  Begin
    Arg := FullName(SmpFile(Arg), '.LGO');
    If LoadProgram(Arg) Then
    Begin
      Dummy := Ord(SetDir(DirOf(FileName)));
      If OpenOnly Then OutLine(BaseName(FileName) + ' ouvert (F5 pour l''ex'#130'cuter).', OC_INFO)
      Else Dummy := WinPostMsg(Client, WM_LGSTART, 1, 0);
    End;
  End;
  Dummy := WinStartTimer(Hab, Client, TimerId, 50);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopReq := True;
  I := 0;
  While Running And (I < 100) Do
  Begin
    Dummy := DosSleep(20);
    Inc(I);
  End;
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
END.

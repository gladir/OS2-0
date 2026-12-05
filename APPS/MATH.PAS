{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/mathix)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MATH - Clone de l'application Mathematica pour le
                Presentation Manager d'OS2-Zero (dossier Science) :
                carnet (notebook) de cellules In[n] / Out[n], langage
                inspire du Wolfram Language avec evaluation numerique et
                symbolique (derivees, integrales, simplification,
                developpement, equations lineaires, regles de
                remplacement), graphiques (Plot, ListPlot, ParametricPlot,
                Plot3D, ContourPlot) et palettes d'insertion.

  Ligne de commande :
    MATH [carnet.NB]       ouvre le carnet (NB, M, WL, MX, CDF, WXF, NBP)
    MATH /TEST             essais automatiques du noyau, resultat sur COM1
    MATH /?                aide

  Fonctionnement :
    Le carnet est une suite de cellules : entree (Input), sortie
    (Output), texte, graphique et message. On tape une expression dans
    une cellule d'entree puis Maj+Entree (ou Entree du pave numerique)
    l'evalue : la cellule prend le numero In[n] et le resultat s'affiche
    dans la cellule Out[n] qui la suit (remplacee si elle existe deja).
    Entree seule passe a la ligne dans la cellule.

    Le noyau est celui de la version d'origine :
    - un analyseur syntaxique a descente recursive construit l'arbre de
      l'expression dans un tas de noeuds (entier, reel, chaine, symbole,
      liste f[a, b, ...], booleen, erreur) indexes par des entiers (pas
      de pointeurs) ; les operateurs sont transformes en formes pleines :
      a + b -> Plus[a, b], a - b -> Plus[a, Times[-1, b]],
      a / b -> Times[a, Power[b, -1]], a ^ b -> Power[a, b] (associatif a
      droite), n! -> Factorial[n], une liste entre accolades -> List[a, b],
      == != < > <= >=,
      && || !, x -> y (Rule), x :> y, /. (ReplaceAll), //.
      (ReplaceRepeated), x = y (Set), f[x_] := ... (SetDelayed, motifs
      x_ et _) ;
    - l'evaluateur evalue les arguments puis applique les fonctions
      predefinies ; les formes speciales (Set, SetDelayed, Plot..., D,
      Integrate, Solve, Table, Sum, Product, If, And, Or, Hold, Rule,
      ReplaceAll...) recoivent leurs arguments non evalues ; Pi, E, True
      et False sont des constantes ; un symbole defini est remplace par
      sa valeur ; la profondeur de recursion est limitee a 200 ;
    - arithmetique exacte sur les entiers de 32 bits, reels en double
      precision : Plus, Times, Power, Abs, Sqrt, Exp, Log, Log10, Log2,
      Sin, Cos, Tan, ArcSin, ArcCos, ArcTan, Sinh, Cosh, Tanh, Floor,
      Ceiling, Round, N, Factorial (jusqu'a 12!), GCD, LCM, Mod,
      Quotient, Min, Max, PrimeQ, IntegerQ, NumberQ ;
    - listes : Range, Length, First, Last, Part, Append, Prepend, Map,
      Apply, Head, Table, Sum, Product ;
    - symbolique : D (derivee : sommes, produits, puissances, Sin, Cos,
      Tan, Exp, Log, Sqrt, ArcSin, ArcCos, ArcTan), Integrate (primitive
      des polynomes, de Sin, Cos, Exp, Log ; integrale definie
      Integrate[f, (x, a, b)] par la methode de Simpson a 200 pas),
      Simplify, Expand (distribution, (a+b)^n jusqu'a n = 8), Solve
      (equation lineaire a une inconnue), ReplaceAll et ReplaceRepeated
      avec motifs ;
    - graphiques (les listes entre accolades sont notees ici entre
      parentheses) : Plot[f, (x, a, b)] (une ou plusieurs courbes),
      ListPlot[(y1, y2...)] ou ListPlot[((x1, y1), ...)],
      ParametricPlot[(fx, fy), (t, a, b)], Plot3D[f, (x, a, b),
      (y, c, d)] (fil de fer en projection isometrique) et
      ContourPlot[f, (x, a, b), (y, c, d)] (carte de 8 couleurs) : le
      resultat est une expression GraphicsPlot[...] dessinee dans la
      cellule graphique.

    Fichiers (meme format que la version d'origine) :
      .NB         carnet texte simplifie Notebook[ Cell[BoxData["..."],
                  "Input"], ... ] (liste des cellules entre accolades)
      .M, .WL     script : une cellule d'entree par ligne (Importer et
                  Exporter du menu Fichier)
      .MX, .CDF   conteneur binaire MIX1 / MCDF (cellules et graphiques)
      .WXF        Wolfram Exchange Format (liste des entrees)
      .NBP        archive NBP1 (titre, auteur, date, cellules)
      .WDX        sauvegarde des definitions des symboles (WDX1)
    Exemples (IMAGE/MATH du depot, copies a la racine du CD) :
      CALCUL.M    arithmetique, listes, variables (Evaluer le carnet)
      ALGEBRE.M   developpement, derivees, integrales, Solve
      GRAPHES.NB  Plot, ParametricPlot, ListPlot, Plot3D, ContourPlot

  Touches :
    Maj+Entree, Entree du pave   evaluer la cellule
    Entree                       nouvelle ligne dans la cellule
    fleches, Debut, Fin          deplacer le curseur (haut et bas
                                 changent de cellule aux bords)
    Pg.prec. / Pg.suiv.          faire defiler le carnet
    Ctrl+Debut / Ctrl+Fin        premiere / derniere cellule
    Ctrl+N, Ctrl+O, Ctrl+S       nouveau, ouvrir, enregistrer
    Ctrl+X, Ctrl+C, Ctrl+V       couper, copier, coller (aussi Maj+Suppr,
                                 Ctrl+Inser, Maj+Inser)
    Ctrl+D                       supprimer la cellule
    Ctrl+A                       tout selectionner
    Ctrl+. ou Echap pendant un calcul    abandonner l'evaluation
    F1 aide, F5 rafraichir, F10 barre de menus, Echap ou Alt+F4 quitter

  Portage vers OS2-Zero de MATHEMATICA.PAS du depot MATHIX, renomme Math.
  La version d'origine (Free Pascal, unites Graph, Crt et souris, menus
  et boites dessines a la main) est un clone de Mathematica ; ici le
  programme s'appelle Math (MATH.EXE, titre de fenetre Math) et tout le
  noyau est conserve tel quel : analyseur, evaluateur, fonctions,
  derivees, integrales, Simplify, Expand, Solve, regles, graphiques et
  formats de fichiers donnent les memes resultats. Pour OS/2 :
    - fenetre de Presentation Manager avec la barre de menus d'OS/2
      construite a partir des huit menus d'origine (Fichier, Edition,
      Insertion, Evaluation, Graphiques, Palettes, Fenetre, Aide) :
      mnemoniques, raccourcis, choix grises selon l'etat (pendant un
      calcul seul Abandonner reste actif) ; barre d'etat et barre de
      defilement verticale d'OS/2 (molette comprise) ;
    - le carnet est dessine dans une image en memoire de 616 x 404 en
      16 couleurs recopiee par GpiDrawBits ; le texte des cellules
      utilise la police 8 x 16 du systeme (accents de la page de codes
      850), les etiquettes des graphiques la police 8 x 8 du BGI comme
      la version d'origine ; les lignes trop longues sont repliees a
      l'ecran ;
    - les graphiques sont calcules une fois puis gardes dans un cache
      d'images (six graphiques) : le carnet se redessine sans
      reevaluer les fonctions ; les noeuds temporaires des points
      traces sont rendus apres le dessin (la version d'origine epuisait
      le tas d'expressions en quelques redessins) ;
    - boites de dialogue grises d'OS/2 : Ouvrir, Enregistrer sous,
      Importer, Exporter (listes de PM des repertoires et des fichiers),
      boites des graphiques (Plot, Plot3D, ContourPlot, ListPlot : la
      commande est inseree puis evaluee), quatre palettes (BasicMath,
      symboles grecs et constantes, calcul, algebre : un bouton insere
      un modele a la position du curseur), aide en ligne (liste des
      sujets et texte), A propos ; messages et questions par
      WinMessageBox ;
    - les fonctions laissees vides par la version d'origine sont
      realisees : couper, copier et coller (presse-papiers de PM),
      supprimer la cellule courante (l'origine retirait la derniere),
      tout selectionner, inserer une cellule apres la cellule courante,
      evaluer tout le carnet, effacer les sorties, abandonner un calcul ;
      les cellules de texte se modifient ; Exporter .WL ne change pas le
      nom du carnet ; Saut de page, sans effet a l'ecran, insere une
      cellule de texte de separation ;
    - le tas d'expressions passe de 8 000 a 32 000 noeuds ; le carnet
      (256 cellules de 32 lignes) est alloue par DosAllocMem ;
    - les longs calculs rendent la main a PM toutes les 100 ms (le
      bureau reste utilisable) et peuvent etre abandonnes ;
    - virgule flottante : les exceptions du processeur arithmetique sont
      masquees pendant les calculs et les dessins (le mot de controle
      1332h d'OS2PC les laisse actives) ; un resultat infini ou
      indetermine devient un message d'erreur au lieu d'arreter le
      programme ; les entiers trop grands sont refuses comme par le Val
      de Free Pascal ;
    - /TEST : une serie d'expressions est evaluee et ecrite sur COM1,
      puis le carnet est enregistre et relu dans chaque format ;
    - Integrate d'un produit de plusieurs facteurs en x (x*x, 3*x*x,
      x*x^2) : la version d'origine se rappelait sans fin sur le meme
      produit et bloquait le programme ; les facteurs sont maintenant
      aplatis (constantes d'un cote, puissances de x additionnees de
      l'autre) et un produit non gere (x*Sin[x]) donne $Failed.
}

Program Math;

{$R-,S-,I-}
{$M 2097152}      { pile de 2 Mo : evaluation recursive des expressions }

{ --------------------------------------------------------------------- }
{ Constantes generales                                                  }
{ --------------------------------------------------------------------- }

Const
 PROG_TITLE       = 'Math';
 PROG_VERSION     = '1.00';
 PROG_PROMPT_IN   = 'In[';
 PROG_PROMPT_OUT  = 'Out[';

 CELL_LINE_H      = 16;      { police 8 x 16 (12 avec le 8 x 8 du BGI) }
 CELL_PAD         = 4;

 { Notebook }
 MAX_CELLS        = 256;
 MAX_CELL_LINES   = 32;
 MAX_LINE_LEN     = 200;
 CELLT_INPUT      = 0;
 CELLT_OUTPUT     = 1;
 CELLT_TEXT       = 2;
 CELLT_GRAPHICS   = 3;
 CELLT_MESSAGE    = 4;

 { Wolfram expression types }
 ETY_INTEGER      = 0;
 ETY_REAL         = 1;
 ETY_STRING       = 2;
 ETY_SYMBOL       = 3;
 ETY_LIST         = 4;   { tete + args : composite expression f[a,b,c] }
 ETY_NULL         = 5;
 ETY_BOOL         = 6;
 ETY_ERROR        = 7;

 MAX_EXPR_NODES   = 32000;   { 8000 dans la version d'origine }
 MAX_EXPR_ARGS    = 32000;
 MAX_SYMBOLS      = 512;
 MAX_STRINGS      = 1024;

 PI_VAL           = 3.14159265358979;
 E_VAL            = 2.71828182845905;

 { Couleurs du BGI (palette du VGA) }
 Black = 0; Blue = 1; Green = 2; Cyan = 3; Red = 4; Magenta = 5; Brown = 6;
 LightGray = 7; DarkGray = 8; LightBlue = 9; LightGreen = 10; LightCyan = 11;
 LightRed = 12; LightMagenta = 13; Yellow = 14; White = 15;
 SolidFill = 1;

 { Couleurs de plot }
 PLOT_COL_AXES    = LightGray;
 PLOT_COL_GRID    = DarkGray;
 PLOT_COL_CURVE   = Yellow;
 PLOT_COL_BG      = Black;

 { zone client : carnet (image) puis barre d'etat ; avec la bordure et
   la barre de defilement, la fenetre fait 640 x 476 }
 FbW = 616; NbH = 404; STH = 24; CLW = FbW; CLH = NbH + STH;
 { cellule graphique : zone du dessin (cache des images) }
 PlW = 585; PlH = 193; PlSlots = 6;

 { commandes des menus }
 CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104;
 CM_IMPORT = 105; CM_EXPORT = 106; CM_QUIT = 107;
 CM_CUT = 201; CM_COPY = 202; CM_PASTE = 203; CM_DELCELL = 204; CM_SELALL = 205;
 CM_INSINPUT = 301; CM_INSTEXT = 302; CM_INSTITLE = 303; CM_PAGEBRK = 304;
 CM_EVALCELL = 401; CM_EVALALL = 402; CM_CLEAROUT = 403; CM_RESETK = 404;
 CM_ABORT = 405;
 CM_GPLOT = 501; CM_GPLOT3D = 502; CM_GCONTOUR = 503; CM_GLIST = 504;
 CM_PBASIC = 601; CM_PGREEK = 602; CM_PCALC = 603; CM_PALG = 604;
 CM_REFRESH = 701; CM_SCRUP = 702; CM_SCRDN = 703;
 CM_HELPDOC = 801; CM_HELPWL = 802; CM_HELPKEYS = 803; CM_ABOUT = 804;

 { Presentation Manager }
 WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_CONTROL = $0030;
 WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
 WM_VSCROLL = $0031; WM_INITMENU = $0033; WM_MENUEND = $0035;
 WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
 WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_VERTSCROLL = $40;
 FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
 FID_VERTSCROLL = $8006;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_ICONQUESTION = $10;
 MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
 MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
 KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
 VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
 VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
 VK_F5 = $24;
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
 SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
 SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
 SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
 PM_REMOVE = 1;
 CF_TEXT = 1; CFI_POINTER = $400;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_DARKRED = 10; CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20; ID_FDIRS = 30; ID_FFILES = 31;
 ID_FPATH = 32; ID_FALL = 33; ID_HLIST = 40; ID_FORM = 50; ID_PAL = 100;
 PmChW = 8; PmChH = 16;
 CLIP_MAX = 65000;

{ --------------------------------------------------------------------- }
{ Types                                                                 }
{ --------------------------------------------------------------------- }

Type
 { Noeud d'expression Wolfram, modele atomique avec indices vers
   tables externes pour eviter pointeurs (Turbo Pascal). }
 TExprNode = Record
  Kind   : Byte;
  IVal   : LongInt;       { ETY_INTEGER, ETY_BOOL (0/1), ETY_SYMBOL=idx symbole }
  RVal   : Real;          { ETY_REAL }
  SIdx   : Integer;       { ETY_STRING=idx chaine, ETY_ERROR=idx message }
  Head   : Integer;       { ETY_LIST : idx vers noeud-tete (symbole) }
  ArgPtr : Integer;       { ETY_LIST : index dans ExprArgs }
  ArgCnt : Integer;       { ETY_LIST : nombre d'arguments }
 End;

 TCell = Record
  Kind        : Byte;
  LineCount   : Integer;
  Lines       : Array[0..MAX_CELL_LINES-1] Of String;
  InNo        : Integer;       { numero In[n] (0 si non evalue) }
  OutNo       : Integer;       { numero Out[n] }
  Selected    : Boolean;
  { Champs graphiques pour CELLT_GRAPHICS : plot fonction }
  PlotMinX    : Real;
  PlotMaxX    : Real;
  PlotExpr    : Integer;       { idx expression a tracer }
  PlotVar     : Integer;
  HasPlot     : Boolean;       { idx symbole variable }
 End;

 TNotebook = Record
  CellCount   : Integer;
  Cells       : Array[0..MAX_CELLS-1] Of TCell;
  Current     : Integer;       { cellule active }
  CursorLine  : Integer;       { ligne dans la cellule courante }
  CursorCol   : Integer;
  ScrollY     : Integer;       { en pixels }
  FileName    : String;
  Modified    : Boolean;
  NextInNo    : Integer;
 End;
 PNotebook = ^TNotebook;

 TBytes = Array[0..$3FFFFFFF] Of Byte;
 PBytes = ^TBytes;

{ --------------------------------------------------------------------- }
{ Variables globales                                                    }
{ --------------------------------------------------------------------- }

Var
 ScreenWidth, ScreenHeight : Integer;

 { Notebook (alloue par DosAllocMem : 2 Mo) }
 NB : PNotebook;

 { Heap d'expressions Wolfram }
 ExprNodes     : Array[0..MAX_EXPR_NODES-1] Of TExprNode;
 ExprNodeCount : Integer;
 ExprArgs      : Array[0..MAX_EXPR_ARGS-1] Of Integer;
 ExprArgCount  : Integer;

 { Table des symboles : nom -> definition (DownValues simplifie) }
 SymbolNames   : Array[0..MAX_SYMBOLS-1] Of String[24];
 SymbolValues  : Array[0..MAX_SYMBOLS-1] Of Integer; { idx expression ou -1 }
 SymbolCount   : Integer;

 { Table de chaines }
 StringPool    : Array[0..MAX_STRINGS-1] Of String;
 StringCount   : Integer;

 { Evaluation state }
 EvalErrFlag   : Boolean;
 EvalErrMsg    : String;
 EvalDepth     : Integer;

 { Parser state }
 ParseSrc      : String;
 ParsePos      : Integer;
 ParseErrFlag  : Boolean;
 ParseErrMsg   : String;

 { Application : doit-on quitter }
 AppDone       : Boolean;

 { OS2-Zero : calcul en cours, abandon, mode d'essai }
 Busy, AbortReq, CloseReq, TestMode : Boolean;
 EvalTick, PollCnt, KernelGen : LongInt;
 QuietLvl, QuietCw : LongInt;

{ Forward declarations }
Function  EvalExpr(Idx: Integer): Integer; Forward;
Function  EvalWithBinding(Expr, SymIdx: Integer; Value: Real;
                          Var OK: Boolean): Real; Forward;
Function  EvalWithBinding2(Expr, Sym1, Sym2: Integer; V1, V2: Real;
                           Var OK: Boolean): Real; Forward;
Function  ParseExpression: Integer; Forward;
Function  ExprToStr(Idx: Integer): String; Forward;
Procedure ConsolePush(Const S: String; Kind: Byte); Forward;
Procedure FullRedraw; Forward;
Procedure PollEval; Forward;

{ ================================================================== }
{ OS2-ZERO : PRESENTATION MANAGER                                     }
{ ================================================================== }

Var
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, OsVsb, Dummy : LongInt;
 InDlg, MenuUp : LongInt;
 Fb  : Array[0..FbW * NbH - 1] Of Byte;     { carnet, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;  { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..8191] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 ClipBuf : Array[0..CLIP_MAX + 15] Of Byte;
 CurTitle, StatusMsg, StartMsg : String;
 FontV : Array[0..4095] Of Byte;            { police 8 x 16 du systeme }
 FontVH : LongInt;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Incl : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPRESPARAM';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ --------------------------------------------------------------------- }
{ Utilitaires d'OS/2                                                    }
{ --------------------------------------------------------------------- }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
 WrB(A, V And 255);
 WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
 WrW(A, V And $FFFF);
 WrW(A + 2, (V Shr 16) And $FFFF);
End;

Function RdB(A : LongInt) : LongInt;
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 RdB := Q^;
End;

Function RdL(A : LongInt) : LongInt;
Begin
 RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
 For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
 WrB(A + Length(S), 0);
End;

Function OsZ(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ), S);
 OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ2), S);
 OsZ2 := LongInt(@NameZ2);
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

{ --------------------------------------------------------------------- }
{ Virgule flottante : exceptions masquees pendant les calculs           }
{ --------------------------------------------------------------------- }
{ Le runtime d'OS2PC charge le mot de controle 1332h (comme Free Pascal) :
  debordement, division par zero et operation invalide arretent le
  programme. Pendant l'evaluation et le dessin des graphiques, elles sont
  masquees (resultat infini ou indetermine, reconnu par MakeReal) ; le mot
  de controle du programme est rendu a la fin (appels imbriques). }

Procedure QuietBegin;
Var Sv, Mk : LongInt;
Begin
 Inc(QuietLvl);
 If QuietLvl > 1 Then Exit;
 Sv := 0; Mk := 0;
 asm
   fnstcw Sv
   mov eax,Sv
   or eax,3Fh
   mov Mk,eax
   fldcw Mk
 end;
 QuietCw := Sv And $FFFF;
End;

Procedure QuietEnd;
Var Sv : LongInt;
Begin
 If QuietLvl <= 0 Then Exit;
 Dec(QuietLvl);
 If QuietLvl > 0 Then Exit;
 Sv := QuietCw;
 asm
   db 0DBh,0E2h          { fnclex }
   fldcw Sv
 end;
End;

{ R est-il un nombre fini (exposant du Double different de 7FFh) ? }
Function RealFinite(R : Real) : Boolean;
Type TDW = Array[0..1] Of LongInt;
Var D : Double; P : ^TDW;
Begin
 D := R;
 P := @D;
 RealFinite := ((P^[1] Shr 20) And $7FF) <> $7FF;
End;

{ NaN : exposant 7FFh et mantisse non nulle }
Function RealIsNaN(R : Real) : Boolean;
Type TDW = Array[0..1] Of LongInt;
Var D : Double; P : ^TDW;
Begin
 D := R;
 P := @D;
 RealIsNaN := (((P^[1] Shr 20) And $7FF) = $7FF) And
              (((P^[1] And $FFFFF) <> 0) Or (P^[0] <> 0));
End;

{ --------------------------------------------------------------------- }
{ Image en memoire : couche Graph du BGI                                }
{ --------------------------------------------------------------------- }
{ La version d'origine dessine avec l'unite Graph (640 x 480, 16
  couleurs). Ici les memes primitives (SetColor, SetFillStyle, Bar, Line,
  Rectangle, OutTextXY, TextWidth) dessinent dans une cible en memoire,
  un octet par point : l'image du carnet Fb (lignes de bas en haut, pour
  GpiDrawBits) ou une image du cache des graphiques (lignes de haut en
  bas). Les traits sont decoupes au bord de la cible. }

Var
 TgtP : PBytes;
 TgtW, TgtH : LongInt;
 TgtFlip : Boolean;
 GColor, GFillColor : LongInt;

{ police 8 x 8 du BGI (page de codes 437), reprise de VCCTL.PAS : etiquettes
  des graphiques, comme l'unite Graph de la version d'origine }
Const
  Font8 : Array[0..2047] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$7E,$81,$A5,$81,$BD,$99,$81,$7E,
    $7E,$FF,$DB,$FF,$C3,$E7,$FF,$7E,$6C,$FE,$FE,$FE,$7C,$38,$10,$00,
    $10,$38,$7C,$FE,$7C,$38,$10,$00,$38,$7C,$38,$FE,$FE,$7C,$38,$7C,
    $10,$10,$38,$7C,$FE,$7C,$38,$7C,$00,$00,$18,$3C,$3C,$18,$00,$00,
    $FF,$FF,$E7,$C3,$C3,$E7,$FF,$FF,$00,$3C,$66,$42,$42,$66,$3C,$00,
    $FF,$C3,$99,$BD,$BD,$99,$C3,$FF,$0F,$07,$0F,$7D,$CC,$CC,$CC,$78,
    $3C,$66,$66,$66,$3C,$18,$7E,$18,$3F,$33,$3F,$30,$30,$70,$F0,$E0,
    $7F,$63,$7F,$63,$63,$67,$E6,$C0,$99,$5A,$3C,$E7,$E7,$3C,$5A,$99,
    $80,$E0,$F8,$FE,$F8,$E0,$80,$00,$02,$0E,$3E,$FE,$3E,$0E,$02,$00,
    $18,$3C,$7E,$18,$18,$7E,$3C,$18,$66,$66,$66,$66,$66,$00,$66,$00,
    $7F,$DB,$DB,$7B,$1B,$1B,$1B,$00,$3E,$63,$38,$6C,$6C,$38,$CC,$78,
    $00,$00,$00,$00,$7E,$7E,$7E,$00,$18,$3C,$7E,$18,$7E,$3C,$18,$FF,
    $18,$3C,$7E,$18,$18,$18,$18,$00,$18,$18,$18,$18,$7E,$3C,$18,$00,
    $00,$18,$0C,$FE,$0C,$18,$00,$00,$00,$30,$60,$FE,$60,$30,$00,$00,
    $00,$00,$C0,$C0,$C0,$FE,$00,$00,$00,$24,$66,$FF,$66,$24,$00,$00,
    $00,$18,$3C,$7E,$FF,$FF,$00,$00,$00,$FF,$FF,$7E,$3C,$18,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$30,$78,$78,$78,$30,$00,$30,$00,
    $6C,$6C,$6C,$00,$00,$00,$00,$00,$6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
    $30,$7C,$C0,$78,$0C,$F8,$30,$00,$00,$C6,$CC,$18,$30,$66,$C6,$00,
    $38,$6C,$38,$76,$DC,$CC,$76,$00,$60,$60,$C0,$00,$00,$00,$00,$00,
    $18,$30,$60,$60,$60,$30,$18,$00,$60,$30,$18,$18,$18,$30,$60,$00,
    $00,$66,$3C,$FF,$3C,$66,$00,$00,$00,$30,$30,$FC,$30,$30,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$60,$00,$00,$00,$FC,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$00,$06,$0C,$18,$30,$60,$C0,$80,$00,
    $7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,$30,$70,$30,$30,$30,$30,$FC,$00,
    $78,$CC,$0C,$38,$60,$CC,$FC,$00,$78,$CC,$0C,$38,$0C,$CC,$78,$00,
    $1C,$3C,$6C,$CC,$FE,$0C,$1E,$00,$FC,$C0,$F8,$0C,$0C,$CC,$78,$00,
    $38,$60,$C0,$F8,$CC,$CC,$78,$00,$FC,$CC,$0C,$18,$30,$30,$30,$00,
    $78,$CC,$CC,$78,$CC,$CC,$78,$00,$78,$CC,$CC,$7C,$0C,$18,$70,$00,
    $00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$60,
    $18,$30,$60,$C0,$60,$30,$18,$00,$00,$00,$FC,$00,$00,$FC,$00,$00,
    $60,$30,$18,$0C,$18,$30,$60,$00,$78,$CC,$0C,$18,$30,$00,$30,$00,
    $7C,$C6,$DE,$DE,$DE,$C0,$78,$00,$38,$6C,$C6,$C6,$FE,$C6,$C6,$00,
    $FC,$C6,$C6,$FC,$C6,$C6,$FC,$00,$7C,$C6,$C6,$C0,$C0,$C6,$7C,$00,
    $F8,$CC,$C6,$C6,$C6,$CC,$F8,$00,$FE,$C0,$C0,$FC,$C0,$C0,$FE,$00,
    $FE,$C0,$C0,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C0,$CE,$C6,$C6,$7E,$00,
    $C6,$C6,$C6,$FE,$C6,$C6,$C6,$00,$78,$30,$30,$30,$30,$30,$78,$00,
    $1E,$06,$06,$06,$C6,$C6,$7C,$00,$C6,$CC,$D8,$F0,$D8,$CC,$C6,$00,
    $C0,$C0,$C0,$C0,$C0,$C0,$FE,$00,$C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
    $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $FC,$C6,$C6,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$06,
    $FC,$C6,$C6,$FC,$C6,$C6,$C6,$00,$78,$CC,$60,$30,$18,$CC,$78,$00,
    $FC,$30,$30,$30,$30,$30,$30,$00,$C6,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $C6,$C6,$C6,$C6,$C6,$6C,$38,$00,$C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
    $C6,$C6,$6C,$38,$6C,$C6,$C6,$00,$C3,$C3,$66,$3C,$18,$18,$18,$00,
    $FE,$0C,$18,$30,$60,$C0,$FE,$00,$3C,$30,$30,$30,$30,$30,$3C,$00,
    $C0,$60,$30,$18,$0C,$06,$03,$00,$3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
    $00,$38,$6C,$C6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $30,$30,$18,$00,$00,$00,$00,$00,$00,$00,$7C,$06,$7E,$C6,$7E,$00,
    $C0,$C0,$FC,$C6,$C6,$E6,$DC,$00,$00,$00,$7C,$C6,$C0,$C0,$7E,$00,
    $06,$06,$7E,$C6,$C6,$CE,$76,$00,$00,$00,$7C,$C6,$FE,$C0,$7E,$00,
    $1E,$30,$7C,$30,$30,$30,$30,$00,$00,$00,$7E,$C6,$CE,$76,$06,$7C,
    $C0,$C0,$FC,$C6,$C6,$C6,$C6,$00,$18,$00,$38,$18,$18,$18,$3C,$00,
    $18,$00,$38,$18,$18,$18,$18,$F0,$C0,$C0,$CC,$D8,$F0,$D8,$CC,$00,
    $38,$18,$18,$18,$18,$18,$3C,$00,$00,$00,$CC,$FE,$D6,$C6,$C6,$00,
    $00,$00,$FC,$C6,$C6,$C6,$C6,$00,$00,$00,$7C,$C6,$C6,$C6,$7C,$00,
    $00,$00,$FC,$C6,$C6,$E6,$DC,$C0,$00,$00,$7E,$C6,$C6,$CE,$76,$06,
    $00,$00,$6E,$70,$60,$60,$60,$00,$00,$00,$7C,$C0,$7C,$06,$FC,$00,
    $30,$30,$7C,$30,$30,$30,$1C,$00,$00,$00,$C6,$C6,$C6,$C6,$7E,$00,
    $00,$00,$C6,$C6,$C6,$6C,$38,$00,$00,$00,$C6,$C6,$D6,$FE,$6C,$00,
    $00,$00,$C6,$6C,$38,$6C,$C6,$00,$00,$00,$C6,$C6,$CE,$76,$06,$7C,
    $00,$00,$FC,$18,$30,$60,$FC,$00,$1C,$30,$30,$E0,$30,$30,$1C,$00,
    $18,$18,$18,$00,$18,$18,$18,$00,$E0,$30,$30,$1C,$30,$30,$E0,$00,
    $76,$DC,$00,$00,$00,$00,$00,$00,$00,$10,$38,$6C,$C6,$C6,$FE,$00,
    $78,$CC,$C0,$CC,$78,$18,$0C,$78,$00,$CC,$00,$CC,$CC,$CC,$7E,$00,
    $1C,$00,$78,$CC,$FC,$C0,$78,$00,$7E,$C3,$3C,$06,$3E,$66,$3F,$00,
    $CC,$00,$78,$0C,$7C,$CC,$7E,$00,$E0,$00,$78,$0C,$7C,$CC,$7E,$00,
    $30,$30,$78,$0C,$7C,$CC,$7E,$00,$00,$00,$78,$C0,$C0,$78,$0C,$38,
    $7E,$C3,$3C,$66,$7E,$60,$3C,$00,$CC,$00,$78,$CC,$FC,$C0,$78,$00,
    $E0,$00,$78,$CC,$FC,$C0,$78,$00,$CC,$00,$70,$30,$30,$30,$78,$00,
    $7C,$C6,$38,$18,$18,$18,$3C,$00,$E0,$00,$70,$30,$30,$30,$78,$00,
    $C6,$38,$6C,$C6,$FE,$C6,$C6,$00,$30,$30,$00,$78,$CC,$FC,$CC,$00,
    $1C,$00,$FC,$60,$78,$60,$FC,$00,$00,$00,$7F,$0C,$7F,$CC,$7F,$00,
    $3E,$6C,$CC,$FE,$CC,$CC,$CE,$00,$78,$CC,$00,$78,$CC,$CC,$78,$00,
    $00,$CC,$00,$78,$CC,$CC,$78,$00,$00,$E0,$00,$78,$CC,$CC,$78,$00,
    $78,$CC,$00,$CC,$CC,$CC,$7E,$00,$00,$E0,$00,$CC,$CC,$CC,$7E,$00,
    $00,$CC,$00,$CC,$CC,$7C,$0C,$F8,$C3,$18,$3C,$66,$66,$3C,$18,$00,
    $CC,$00,$CC,$CC,$CC,$CC,$78,$00,$18,$18,$7E,$C0,$C0,$7E,$18,$18,
    $38,$6C,$64,$F0,$60,$E6,$FC,$00,$CC,$CC,$78,$FC,$30,$FC,$30,$30,
    $F8,$CC,$CC,$FA,$C6,$CF,$C6,$C7,$0E,$1B,$18,$3C,$18,$18,$D8,$70,
    $1C,$00,$78,$0C,$7C,$CC,$7E,$00,$38,$00,$70,$30,$30,$30,$78,$00,
    $00,$1C,$00,$78,$CC,$CC,$78,$00,$00,$1C,$00,$CC,$CC,$CC,$7E,$00,
    $00,$F8,$00,$F8,$CC,$CC,$CC,$00,$FC,$00,$CC,$EC,$FC,$DC,$CC,$00,
    $3C,$6C,$6C,$3E,$00,$7E,$00,$00,$38,$6C,$6C,$38,$00,$7C,$00,$00,
    $30,$00,$30,$60,$C0,$CC,$78,$00,$00,$00,$00,$FC,$C0,$C0,$00,$00,
    $00,$00,$00,$FC,$0C,$0C,$00,$00,$C3,$C6,$CC,$DE,$33,$66,$CC,$0F,
    $C3,$C6,$CC,$DB,$37,$6F,$CF,$03,$18,$18,$00,$18,$18,$18,$18,$00,
    $00,$33,$66,$CC,$66,$33,$00,$00,$00,$CC,$66,$33,$66,$CC,$00,$00,
    $22,$88,$22,$88,$22,$88,$22,$88,$55,$AA,$55,$AA,$55,$AA,$55,$AA,
    $DB,$77,$DB,$EE,$DB,$77,$DB,$EE,$18,$18,$18,$18,$18,$18,$18,$18,
    $18,$18,$18,$18,$F8,$18,$18,$18,$18,$18,$F8,$18,$F8,$18,$18,$18,
    $36,$36,$36,$36,$F6,$36,$36,$36,$00,$00,$00,$00,$FE,$36,$36,$36,
    $00,$00,$F8,$18,$F8,$18,$18,$18,$36,$36,$F6,$06,$F6,$36,$36,$36,
    $36,$36,$36,$36,$36,$36,$36,$36,$00,$00,$FE,$06,$F6,$36,$36,$36,
    $36,$36,$F6,$06,$FE,$00,$00,$00,$36,$36,$36,$36,$FE,$00,$00,$00,
    $18,$18,$F8,$18,$F8,$00,$00,$00,$00,$00,$00,$00,$F8,$18,$18,$18,
    $18,$18,$18,$18,$1F,$00,$00,$00,$18,$18,$18,$18,$FF,$00,$00,$00,
    $00,$00,$00,$00,$FF,$18,$18,$18,$18,$18,$18,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$FF,$00,$00,$00,$18,$18,$18,$18,$FF,$18,$18,$18,
    $18,$18,$1F,$18,$1F,$18,$18,$18,$36,$36,$36,$36,$37,$36,$36,$36,
    $36,$36,$37,$30,$3F,$00,$00,$00,$00,$00,$3F,$30,$37,$36,$36,$36,
    $36,$36,$F7,$00,$FF,$00,$00,$00,$00,$00,$FF,$00,$F7,$36,$36,$36,
    $36,$36,$37,$30,$37,$36,$36,$36,$00,$00,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$F7,$00,$F7,$36,$36,$36,$18,$18,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$36,$36,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$18,$18,$18,
    $00,$00,$00,$00,$FF,$36,$36,$36,$36,$36,$36,$36,$3F,$00,$00,$00,
    $18,$18,$1F,$18,$1F,$00,$00,$00,$00,$00,$1F,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$3F,$36,$36,$36,$36,$36,$36,$36,$FF,$36,$36,$36,
    $18,$18,$FF,$18,$FF,$18,$18,$18,$18,$18,$18,$18,$F8,$00,$00,$00,
    $00,$00,$00,$00,$1F,$18,$18,$18,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,
    $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$FF,$FF,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$76,$DC,$C8,$DC,$76,$00,$00,$78,$CC,$F8,$CC,$F8,$C0,$C0,
    $00,$FC,$CC,$C0,$C0,$C0,$C0,$00,$00,$FE,$6C,$6C,$6C,$6C,$6C,$00,
    $FC,$CC,$60,$30,$60,$CC,$FC,$00,$00,$00,$7E,$D8,$D8,$D8,$70,$00,
    $00,$66,$66,$66,$66,$7C,$60,$C0,$00,$76,$DC,$18,$18,$18,$18,$00,
    $FC,$30,$78,$CC,$CC,$78,$30,$FC,$38,$6C,$C6,$FE,$C6,$6C,$38,$00,
    $38,$6C,$C6,$C6,$6C,$6C,$EE,$00,$1C,$30,$18,$7C,$CC,$CC,$78,$00,
    $00,$00,$7E,$DB,$DB,$7E,$00,$00,$06,$0C,$7E,$DB,$DB,$7E,$60,$C0,
    $38,$60,$C0,$F8,$C0,$60,$38,$00,$78,$CC,$CC,$CC,$CC,$CC,$CC,$00,
    $00,$FC,$00,$FC,$00,$FC,$00,$00,$30,$30,$FC,$30,$30,$00,$FC,$00,
    $60,$30,$18,$30,$60,$00,$FC,$00,$18,$30,$60,$30,$18,$00,$FC,$00,
    $0E,$1B,$1B,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$D8,$D8,$70,
    $30,$30,$00,$FC,$00,$30,$30,$00,$00,$76,$DC,$00,$76,$DC,$00,$00,
    $38,$6C,$6C,$38,$00,$00,$00,$00,$00,$00,$00,$18,$18,$00,$00,$00,
    $00,$00,$00,$00,$18,$00,$00,$00,$0F,$0C,$0C,$0C,$EC,$6C,$3C,$1C,
    $78,$6C,$6C,$6C,$6C,$00,$00,$00,$70,$18,$30,$60,$78,$00,$00,$00,
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);


{ cible du dessin : l'image du carnet }
Procedure TargetNotebook;
Begin
 TgtP := PBytes(@Fb); TgtW := FbW; TgtH := NbH; TgtFlip := True;
End;

{ cible du dessin : une image W x H (lignes de haut en bas) }
Procedure TargetImage(P : PBytes; W, H : LongInt);
Begin
 TgtP := P; TgtW := W; TgtH := H; TgtFlip := False;
End;

Procedure PutPix(X, Y, C : LongInt);
Begin
 If (X < 0) Or (Y < 0) Or (X >= TgtW) Or (Y >= TgtH) Then Exit;
 If TgtFlip Then TgtP^[(TgtH - 1 - Y) * TgtW + X] := C
 Else TgtP^[Y * TgtW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < 0) Or (Y >= TgtH) Then Exit;
 If X1 > X2 Then Begin A := X1; X1 := X2; X2 := A; End;
 If X1 < 0 Then X1 := 0;
 If X2 > TgtW - 1 Then X2 := TgtW - 1;
 If X2 < X1 Then Exit;
 If TgtFlip Then A := (TgtH - 1 - Y) * TgtW Else A := Y * TgtW;
 For X := X1 To X2 Do TgtP^[A + X] := C;
End;

Procedure SetColor(C : LongInt);
Begin
 GColor := C And 15;
End;

Procedure SetFillStyle(Pattern, C : LongInt);
Begin
 GFillColor := C And 15;
End;

{ Bar du BGI : rectangle plein (couleur de remplissage) }
Procedure Bar(X1, Y1, X2, Y2 : LongInt);
Var Y, T : LongInt;
Begin
 If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
 If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
 If Y1 < 0 Then Y1 := 0;
 If Y2 > TgtH - 1 Then Y2 := TgtH - 1;
 For Y := Y1 To Y2 Do HSpan(X1, X2, Y, GFillColor);
End;

{ Line du BGI : decoupage de Cohen-Sutherland puis Bresenham }
Function OutCode(X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
 C := 0;
 If X < 0 Then C := C Or 1 Else If X >= TgtW Then C := C Or 2;
 If Y < 0 Then C := C Or 4 Else If Y >= TgtH Then C := C Or 8;
 OutCode := C;
End;

Procedure Line(X1, Y1, X2, Y2 : LongInt);
Var C1, C2, C, Dx, Dy, Sx, Sy, E, E2, N : LongInt;
    Fx1, Fy1, Fx2, Fy2, Fx, Fy : Double;
Begin
 Fx1 := X1; Fy1 := Y1; Fx2 := X2; Fy2 := Y2;
 C1 := OutCode(X1, Y1); C2 := OutCode(X2, Y2);
 N := 0;
 While ((C1 Or C2) <> 0) And (N < 8) Do
 Begin
  Inc(N);
  If (C1 And C2) <> 0 Then Exit;
  If C1 <> 0 Then C := C1 Else C := C2;
  Fx := 0; Fy := 0;
  If (C And 8) <> 0 Then
  Begin
   Fx := Fx1 + (Fx2 - Fx1) * ((TgtH - 1) - Fy1) / (Fy2 - Fy1); Fy := TgtH - 1;
  End
  Else If (C And 4) <> 0 Then
  Begin
   Fx := Fx1 + (Fx2 - Fx1) * (0 - Fy1) / (Fy2 - Fy1); Fy := 0;
  End
  Else If (C And 2) <> 0 Then
  Begin
   Fy := Fy1 + (Fy2 - Fy1) * ((TgtW - 1) - Fx1) / (Fx2 - Fx1); Fx := TgtW - 1;
  End
  Else If (C And 1) <> 0 Then
  Begin
   Fy := Fy1 + (Fy2 - Fy1) * (0 - Fx1) / (Fx2 - Fx1); Fx := 0;
  End;
  If C = C1 Then
  Begin
   Fx1 := Fx; Fy1 := Fy; X1 := Round(Fx); Y1 := Round(Fy); C1 := OutCode(X1, Y1);
  End
  Else
  Begin
   Fx2 := Fx; Fy2 := Fy; X2 := Round(Fx); Y2 := Round(Fy); C2 := OutCode(X2, Y2);
  End;
 End;
 If (C1 Or C2) <> 0 Then Exit;
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy;
 N := 0;
 While N < 4000 Do
 Begin
  PutPix(X1, Y1, GColor);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
  If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  Inc(N);
 End;
End;

Procedure Rectangle(X1, Y1, X2, Y2 : LongInt);
Begin
 Line(X1, Y1, X2, Y1); Line(X2, Y1, X2, Y2);
 Line(X2, Y2, X1, Y2); Line(X1, Y2, X1, Y1);
End;

{ OutTextXY du BGI : police 8 x 8, couleur du trait, fond transparent }
Procedure OutTextXY(X, Y : LongInt; S : String);
Var I, R, K, B, C : LongInt;
Begin
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  For R := 0 To 7 Do
  Begin
   B := Font8[C * 8 + R];
   If B <> 0 Then
    For K := 0 To 7 Do
     If (B And ($80 Shr K)) <> 0 Then PutPix(X + (I - 1) * 8 + K, Y + R, GColor);
  End;
 End;
End;

Function TextWidth(S : String) : LongInt;
Begin
 TextWidth := 8 * Length(S);
End;

{ police 8 x 16 du systeme (page de codes 850) : texte des cellules }
Procedure LoadVioFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
 FontVH := 0;
 For K := 0 To 15 Do Inf[K] := 0;
 WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
 If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
 P := RdL(LongInt(@Inf) + 8);
 K := Inf[6] Or (Inf[7] Shl 8);
 If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
 FontVH := K;
 For K := 0 To 256 * FontVH - 1 Do FontV[K] := RdB(P + K);
End;

{ texte de cellule a la position X, Y (haut du caractere), sans fond }
Procedure NbText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Ch, Oy : LongInt;
Begin
 Oy := (16 - FontVH) Div 2;
 For I := 1 To Length(S) Do
 Begin
  Ch := Ord(S[I]);
  If FontVH > 0 Then
  Begin
   For R := 0 To FontVH - 1 Do
   Begin
    B := FontV[Ch * FontVH + R];
    If B <> 0 Then
     For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then PutPix(X + (I - 1) * 8 + K, Y + Oy + R, C);
   End;
  End
  Else
   For R := 0 To 15 Do
   Begin
    B := Font8[Ch * 8 + (R Div 2)];
    If B <> 0 Then
     For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then PutPix(X + (I - 1) * 8 + K, Y + R, C);
   End;
 End;
End;

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, FbW);
 WrL(LongInt(@Bmi) + 8, NbH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
End;

{ --------------------------------------------------------------------- }
{ Utilitaires chaines / numeriques                                      }
{ --------------------------------------------------------------------- }

Function IntToStr(N: LongInt): String;
Var S: String;
Begin Str(N, S); IntToStr := S; End;

Function RealToStr(R: Real; Dec: Integer): String;
Var S: String;
Begin Str(R:0:Dec, S); RealToStr := S; End;

Function UpCh(C: Char): Char;
Begin If (C >= 'a') And (C <= 'z') Then UpCh := Chr(Ord(C)-32) Else UpCh := C; End;

Function UpStr(Const S: String): String;
Var I: Integer; R: String;
Begin R := S; For I := 1 To Length(R) Do R[I] := UpCh(R[I]); UpStr := R; End;

Function TrimStr(Const S: String): String;
Var A, B: Integer;
Begin
 A := 1; B := Length(S);
 While (A <= B) And (S[A] <= ' ') Do Inc(A);
 While (B >= A) And (S[B] <= ' ') Do Dec(B);
 TrimStr := Copy(S, A, B - A + 1);
End;

{ Str(R:0:6) de Free Pascal pour les grandes valeurs : le nombre est
  arrondi a 17 chiffres significatifs (le Str d'OS2PC ecrit les chiffres
  exacts du nombre binaire) ; au-dela de 255 caracteres Free Pascal
  revient a l'ecriture scientifique a deux chiffres (' 1.0E+300'). }
Function FpcFixed(R: Real): String;
Var S, M, T, D, F: String; E, Code, K, P, V, IL: Integer; Neg, Up: Boolean;
Begin
 Neg := R < 0;
 If Neg Then R := -R;
 If R >= 1E247 Then Begin
  Str(R, S);                       { ' 1.2345678901234568E+0250' }
  S := TrimStr(S);
  P := Pos('E', S);
  M := Copy(S, 1, P - 1);
  T := Copy(S, P + 1, 10);
  If (Length(T) > 0) And (T[1] = '+') Then Delete(T, 1, 1);
  Val(T, E, Code);
  T := '';
  For K := 1 To Length(M) Do If M[K] <> '.' Then T := T + M[K];
  While Length(T) < 3 Do T := T + '0';
  V := (Ord(T[1]) - 48) * 10 + (Ord(T[2]) - 48);
  If T[3] >= '5' Then Inc(V);
  If V >= 100 Then Begin V := V Div 10; Inc(E); End;
  If E + 1 + 7 > 255 Then Begin
   Str(E, M);
   S := Chr(48 + V Div 10) + '.' + Chr(48 + V Mod 10) + 'E+' + M;
   If Neg Then S := '-' + S Else S := ' ' + S;
   FpcFixed := S;
   Exit;
  End;
 End;
 { chiffres exacts }
 If R < 1E16 Then Str(R:0:20, S) Else Str(R:0:0, S);
 P := Pos('.', S);
 If P > 0 Then IL := P - 1 Else IL := Length(S);
 D := '';
 For K := 1 To Length(S) Do If S[K] <> '.' Then D := D + S[K];
 { arrondi a 17 chiffres (au plus proche, egalite vers le pair) }
 If Length(D) > 17 Then Begin
  Up := D[18] > '5';
  If D[18] = '5' Then Begin
   Up := Odd(Ord(D[17]));
   For K := 19 To Length(D) Do If D[K] <> '0' Then Up := True;
  End;
  D := Copy(D, 1, 17);
  If Up Then Begin
   K := 17;
   While (K >= 1) And (D[K] = '9') Do Begin D[K] := '0'; Dec(K); End;
   If K >= 1 Then D[K] := Chr(Ord(D[K]) + 1)
   Else Begin D := '1' + Copy(D, 1, 16); Inc(IL); End;
  End;
 End;
 While Length(D) < 17 Do D := D + '0';
 S := Copy(D, 1, IL);
 While Length(S) < IL Do S := S + '0';
 If IL < 17 Then F := Copy(D, IL + 1, 6) Else F := '';
 While Length(F) < 6 Do F := F + '0';
 S := S + '.' + F;
 If Neg Then S := '-' + S;
 FpcFixed := S;
End;

{ conversion d'un nombre ecrit en reel : les chiffres significatifs (au
  plus 15) forment un entier exact, multiplie ou divise par une puissance
  de 10 exacte : un seul arrondi, donc la valeur la plus proche comme le
  Val de Free Pascal (le Val d'OS2PC peut s'ecarter du dernier chiffre).
  Au-dela de 15 chiffres, deux parties exactes. Def : valeur rendue si le
  nombre sort de ce cadre. }
Function Pow10R(N: Integer): Real;
Var P: Real; K: Integer;
Begin
 P := 1;
 For K := 1 To N Do P := P * 10;
 Pow10R := P;
End;

Function Pow5R(N: Integer): Real;
Var P: Real; K: Integer;
Begin
 P := 1;
 For K := 1 To N Do P := P * 5;
 Pow5R := P;
End;

Function ExactReal(Const S: String; Def: Real): Real;
Var V, A, B: Real; K, K1, Dexp, E, Code, PtPos, N: Integer; C: Char; Mant, T: String;
Begin
 ExactReal := Def;
 Mant := ''; PtPos := -1; K := 1;
 While K <= Length(S) Do Begin
  C := S[K];
  If C = '.' Then PtPos := Length(Mant)
  Else If (C >= '0') And (C <= '9') Then Mant := Mant + C
  Else Break;
  Inc(K);
 End;
 If PtPos < 0 Then PtPos := Length(Mant);
 E := 0;
 If K <= Length(S) Then Begin
  If (S[K] <> 'e') And (S[K] <> 'E') Then Exit;
  T := Copy(S, K + 1, 10);
  If (Length(T) > 0) And (T[1] = '+') Then Delete(T, 1, 1);
  Val(T, E, Code);
  If Code <> 0 Then Exit;
 End;
 Dexp := E + PtPos - Length(Mant);
 While (Length(Mant) > 0) And (Mant[1] = '0') Do Delete(Mant, 1, 1);
 While (Length(Mant) > 0) And (Mant[Length(Mant)] = '0') Do Begin
  Delete(Mant, Length(Mant), 1); Inc(Dexp);
 End;
 If Mant = '' Then Begin ExactReal := 0; Exit; End;
 N := Length(Mant);
 If N > 30 Then Exit;
 { coupure en A (K1 premiers chiffres) et B (les autres) : A * 10^M doit
   rester exact (A * 5^M < 2^53) et B aussi (M <= 15) }
 K1 := N;
 If N > 15 Then Begin
  K1 := 15;
  While (K1 > 0) And ((N - K1 > 15) Or (Pow10R(K1) * Pow5R(N - K1) >= 9007199254740992.0)) Do
   Dec(K1);
  If K1 = 0 Then Exit;
 End;
 A := 0; B := 0;
 For K := 1 To N Do
  If K <= K1 Then A := A * 10 + (Ord(Mant[K]) - 48)
  Else B := B * 10 + (Ord(Mant[K]) - 48);
 If N > K1 Then V := A * Pow10R(N - K1) + B Else V := A;
 { entier exact de moins de 15 chiffres : on peut deplacer jusqu'a
   15 - N puissances de 10 sans arrondi }
 If (Dexp > 22) And (N <= 15) And (Dexp - 22 <= 15 - N) Then Begin
  V := V * Pow10R(Dexp - 22); Dexp := 22;
 End;
 If (Dexp > 22) Or (Dexp < -22) Then Exit;
 If Dexp >= 0 Then V := V * Pow10R(Dexp) Else V := V / Pow10R(-Dexp);
 ExactReal := V;
End;

{ exposant d'un nombre ecrit (1.5e3) : au plus 308 }
Function ExpOk(Const S: String): Boolean;
Var P, E, Code: Integer; T: String;
Begin
 ExpOk := True;
 P := Pos('e', S);
 If P = 0 Then P := Pos('E', S);
 If P = 0 Then Exit;
 T := Copy(S, P + 1, 10);
 If (Length(T) > 0) And (T[1] = '+') Then Delete(T, 1, 1);
 Val(T, E, Code);
 ExpOk := (Code = 0) And (E <= 308);
End;

Function RealToShort(R: Real): String;
Var S: String;
Begin
 If Not RealFinite(R) Then Begin
  If RealIsNaN(R) Then RealToShort := 'Indeterminate'
  Else If R > 0 Then RealToShort := 'Infinity'
  Else RealToShort := '-Infinity';
  Exit;
 End;
 If (Abs(R) < 1E-12) Then Begin RealToShort := '0'; Exit; End;
 If Abs(R) >= 1E11 Then S := FpcFixed(R)
 Else Str(R:0:6, S);
 { trim trailing zeros }
 While (Length(S) > 1) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
 If (Length(S) > 0) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
 RealToShort := S;
End;

Function MinI(A, B: LongInt): LongInt; Begin If A < B Then MinI:=A Else MinI:=B; End;
Function MaxI(A, B: LongInt): LongInt; Begin If A > B Then MaxI:=A Else MaxI:=B; End;

{ --------------------------------------------------------------------- }
{ Table de symboles et chaines                                          }
{ --------------------------------------------------------------------- }

Function FindSymbol(Const N: String): Integer;
Var I: Integer; UN: String;
Begin
 UN := N;
 FindSymbol := -1;
 For I := 0 To SymbolCount - 1 Do
  If SymbolNames[I] = UN Then Begin FindSymbol := I; Exit; End;
End;

Function InternSymbol(Const N: String): Integer;
Var I: Integer;
Begin
 I := FindSymbol(N);
 If I >= 0 Then Begin InternSymbol := I; Exit; End;
 If SymbolCount >= MAX_SYMBOLS Then Begin InternSymbol := -1; Exit; End;
 SymbolNames[SymbolCount] := N;
 SymbolValues[SymbolCount] := -1;
 InternSymbol := SymbolCount;
 Inc(SymbolCount);
End;

Function InternString(Const S: String): Integer;
Begin
 If StringCount >= MAX_STRINGS Then Begin InternString := -1; Exit; End;
 StringPool[StringCount] := S;
 InternString := StringCount;
 Inc(StringCount);
End;

{ --------------------------------------------------------------------- }
{ Allocation d'expressions                                              }
{ --------------------------------------------------------------------- }

Function NewNode: Integer;
Var I: Integer;
Begin
 If ExprNodeCount >= MAX_EXPR_NODES Then Begin NewNode := -1; Exit; End;
 I := ExprNodeCount;
 With ExprNodes[I] Do Begin
  Kind := ETY_NULL; IVal := 0; RVal := 0; SIdx := -1;
  Head := -1; ArgPtr := -1; ArgCnt := 0;
 End;
 Inc(ExprNodeCount);
 NewNode := I;
End;

Function MakeInt(V: LongInt): Integer;
Var I: Integer;
Begin I := NewNode; If I >= 0 Then Begin
 ExprNodes[I].Kind := ETY_INTEGER; ExprNodes[I].IVal := V; End;
 MakeInt := I;
End;

Function MakeReal(V: Real): Integer;
Var I: Integer;
Begin I := NewNode; If I >= 0 Then Begin
 ExprNodes[I].Kind := ETY_REAL; ExprNodes[I].RVal := V;
 { OS2-Zero : un resultat infini ou indetermine (exceptions masquees)
   devient une erreur au lieu d'arreter le programme }
 If Not RealFinite(V) Then Begin
  ExprNodes[I].Kind := ETY_ERROR; ExprNodes[I].RVal := 0;
  If RealIsNaN(V) Then
   ExprNodes[I].SIdx := InternString('Resultat indetermine (Indeterminate)')
  Else ExprNodes[I].SIdx := InternString('Resultat infini (Infinity)');
  If Not EvalErrFlag Then Begin
   EvalErrFlag := True;
   EvalErrMsg := StringPool[ExprNodes[I].SIdx];
  End;
 End;
 End;
 MakeReal := I;
End;

Function MakeStr(Const S: String): Integer;
Var I, Si: Integer;
Begin
 Si := InternString(S);
 I := NewNode;
 If I >= 0 Then Begin
  ExprNodes[I].Kind := ETY_STRING; ExprNodes[I].SIdx := Si;
 End;
 MakeStr := I;
End;

Function MakeSym(Const N: String): Integer;
Var I, Sy: Integer;
Begin
 Sy := InternSymbol(N);
 I := NewNode;
 If I >= 0 Then Begin
  ExprNodes[I].Kind := ETY_SYMBOL; ExprNodes[I].IVal := Sy;
 End;
 MakeSym := I;
End;

Function MakeBool(V: Boolean): Integer;
Var I: Integer;
Begin
 I := NewNode;
 If I >= 0 Then Begin
  ExprNodes[I].Kind := ETY_BOOL;
  If V Then ExprNodes[I].IVal := 1 Else ExprNodes[I].IVal := 0;
 End;
 MakeBool := I;
End;

Function MakeError(Const Msg: String): Integer;
Var I, Si: Integer;
Begin
 Si := InternString(Msg);
 I := NewNode;
 If I >= 0 Then Begin
  ExprNodes[I].Kind := ETY_ERROR; ExprNodes[I].SIdx := Si;
 End;
 MakeError := I;
End;

Function MakeListN(HeadSym: Integer; ArgsBuf: Array Of Integer; N: Integer): Integer;
Var I, K, P: Integer;
Begin
 If ExprArgCount + N > MAX_EXPR_ARGS Then Begin MakeListN := -1; Exit; End;
 P := ExprArgCount;
 For K := 0 To N - 1 Do Begin
  ExprArgs[ExprArgCount] := ArgsBuf[K];
  Inc(ExprArgCount);
 End;
 I := NewNode;
 If I >= 0 Then Begin
  ExprNodes[I].Kind := ETY_LIST;
  ExprNodes[I].Head := HeadSym;
  ExprNodes[I].ArgPtr := P;
  ExprNodes[I].ArgCnt := N;
 End;
 MakeListN := I;
End;

Function MakeList0(HeadSym: Integer): Integer;
Var Buf: Array[0..0] Of Integer;
Begin MakeList0 := MakeListN(HeadSym, Buf, 0); End;

Function MakeList1(HeadSym, A1: Integer): Integer;
Var Buf: Array[0..0] Of Integer;
Begin Buf[0] := A1; MakeList1 := MakeListN(HeadSym, Buf, 1); End;

Function MakeList2(HeadSym, A1, A2: Integer): Integer;
Var Buf: Array[0..1] Of Integer;
Begin Buf[0]:=A1; Buf[1]:=A2; MakeList2 := MakeListN(HeadSym, Buf, 2); End;

Function MakeList3(HeadSym, A1, A2, A3: Integer): Integer;
Var Buf: Array[0..2] Of Integer;
Begin Buf[0]:=A1; Buf[1]:=A2; Buf[2]:=A3;
 MakeList3 := MakeListN(HeadSym, Buf, 3); End;

Function GetArg(Idx, K: Integer): Integer;
Begin
 If (Idx < 0) Or (ExprNodes[Idx].Kind <> ETY_LIST) Then Begin
  GetArg := -1; Exit;
 End;
 If (K < 0) Or (K >= ExprNodes[Idx].ArgCnt) Then Begin
  GetArg := -1; Exit;
 End;
 GetArg := ExprArgs[ExprNodes[Idx].ArgPtr + K];
End;

{ --------------------------------------------------------------------- }
{ Tokenizer Wolfram                                                     }
{ --------------------------------------------------------------------- }

Function PIsDigit(C: Char): Boolean;
Begin PIsDigit := (C >= '0') And (C <= '9'); End;

Function PIsAlpha(C: Char): Boolean;
Begin PIsAlpha := ((C>='a') And (C<='z')) Or ((C>='A') And (C<='Z')) Or (C='$'); End;

Function PIsAlnum(C: Char): Boolean;
Begin PIsAlnum := PIsAlpha(C) Or PIsDigit(C); End;

Procedure PSkipWS;
Begin
 While (ParsePos <= Length(ParseSrc)) And (ParseSrc[ParsePos] <= ' ') Do
  Inc(ParsePos);
End;

Function PPeek: Char;
Begin
 PSkipWS;
 If ParsePos > Length(ParseSrc) Then PPeek := #0
 Else PPeek := ParseSrc[ParsePos];
End;

Function PPeek2: Char;
Begin
 PSkipWS;
 If ParsePos + 1 > Length(ParseSrc) Then PPeek2 := #0
 Else PPeek2 := ParseSrc[ParsePos + 1];
End;

Procedure PSetErr(Const M: String);
Begin
 If Not ParseErrFlag Then Begin
  ParseErrFlag := True;
  ParseErrMsg := M;
 End;
End;

Function ParseAtom: Integer; Forward;

Function ParseNumber: Integer;
Var
 S: String;
 IsReal: Boolean;
 Iv: LongInt;
 Rv: Real;
 Code: Integer;
Begin
 S := ''; IsReal := False;
 While (ParsePos <= Length(ParseSrc)) And PIsDigit(ParseSrc[ParsePos]) Do Begin
  S := S + ParseSrc[ParsePos]; Inc(ParsePos);
 End;
 If (ParsePos <= Length(ParseSrc)) And (ParseSrc[ParsePos] = '.') Then Begin
  IsReal := True; S := S + '.'; Inc(ParsePos);
  While (ParsePos <= Length(ParseSrc)) And PIsDigit(ParseSrc[ParsePos]) Do Begin
   S := S + ParseSrc[ParsePos]; Inc(ParsePos);
  End;
 End;
 If (ParsePos <= Length(ParseSrc)) And
    ((ParseSrc[ParsePos]='e') Or (ParseSrc[ParsePos]='E')) Then Begin
  IsReal := True; S := S + ParseSrc[ParsePos]; Inc(ParsePos);
  If (ParsePos <= Length(ParseSrc)) And
     ((ParseSrc[ParsePos]='+') Or (ParseSrc[ParsePos]='-')) Then Begin
   S := S + ParseSrc[ParsePos]; Inc(ParsePos);
  End;
  While (ParsePos <= Length(ParseSrc)) And PIsDigit(ParseSrc[ParsePos]) Do Begin
   S := S + ParseSrc[ParsePos]; Inc(ParsePos);
  End;
 End;
 If IsReal Then Begin
  Val(S, Rv, Code);
  { OS2-Zero : valeur la plus proche (comme le Val de Free Pascal) ;
    nombre infini refuse (le Val d'OS2PC ramene 1e400 a 1e301) }
  If Code = 0 Then Rv := ExactReal(S, Rv);
  If (Code = 0) And Not RealFinite(Rv) Then Code := 1;
  If (Code = 0) And Not ExpOk(S) Then Code := 1;
  If Code <> 0 Then Begin PSetErr('Nombre invalide: '+S); ParseNumber:=-1; Exit; End;
  ParseNumber := MakeReal(Rv);
 End
 Else Begin
  Val(S, Iv, Code);
  If Code <> 0 Then Begin PSetErr('Entier invalide: '+S); ParseNumber:=-1; Exit; End;
  ParseNumber := MakeInt(Iv);
 End;
End;

Function ParseIdent: String;
Var S: String;
Begin
 S := '';
 While (ParsePos <= Length(ParseSrc)) And PIsAlnum(ParseSrc[ParsePos]) Do Begin
  S := S + ParseSrc[ParsePos]; Inc(ParsePos);
 End;
 ParseIdent := S;
End;

Function ParseString: Integer;
Var S: String;
Begin
 S := '';
 Inc(ParsePos); { skip " }
 While (ParsePos <= Length(ParseSrc)) And (ParseSrc[ParsePos] <> '"') Do Begin
  If (ParseSrc[ParsePos] = '\') And (ParsePos < Length(ParseSrc)) Then Begin
   Inc(ParsePos);
   Case ParseSrc[ParsePos] Of
    'n': S := S + #10;
    't': S := S + #9;
    '"': S := S + '"';
    '\': S := S + '\';
   Else
    S := S + ParseSrc[ParsePos];
   End;
   Inc(ParsePos);
  End
  Else Begin
   S := S + ParseSrc[ParsePos];
   Inc(ParsePos);
  End;
 End;
 If (ParsePos <= Length(ParseSrc)) And (ParseSrc[ParsePos] = '"') Then Inc(ParsePos)
 Else PSetErr('Chaine non terminee');
 ParseString := MakeStr(S);
End;

Function ParseArgs(Const ClosingChar: Char; Var N: Integer;
                   Var Buf: Array Of Integer): Boolean;
Var E: Integer;
Begin
 N := 0; ParseArgs := False;
 PSkipWS;
 If PPeek = ClosingChar Then Begin
  Inc(ParsePos); ParseArgs := True; Exit;
 End;
 Repeat
  E := ParseExpression;
  If ParseErrFlag Then Exit;
  If N > High(Buf) Then Begin PSetErr('Trop d''arguments'); Exit; End;
  Buf[N] := E; Inc(N);
  PSkipWS;
  If PPeek = ',' Then Begin Inc(ParsePos); PSkipWS; End
  Else Break;
 Until False;
 If PPeek = ClosingChar Then Begin
  Inc(ParsePos); ParseArgs := True;
 End
 Else PSetErr('Caractere ferme attendu: '+ClosingChar);
End;

Function ParseAtom: Integer;
Var
 C: Char;
 Nm: String;
 E, HeadIdx: Integer;
 Buf: Array[0..63] Of Integer;
 NegBuf: Array[0..1] Of Integer;
 PostBuf: Array[0..0] Of Integer;
 N: Integer;
 NegSign, PlusSign, NotPrefix: Boolean;
Begin
 ParseAtom := -1;
 PSkipWS;
 C := PPeek;
 NegSign := False; PlusSign := False; NotPrefix := False;

 { Prefixe ! (Not) }
 If (C = '!') And (PPeek2 <> '=') Then Begin
  Inc(ParsePos); NotPrefix := True;
  PSkipWS; C := PPeek;
 End;

 While (C = '-') Or (C = '+') Do Begin
  If C = '-' Then NegSign := Not NegSign
  Else PlusSign := True;
  Inc(ParsePos);
  PSkipWS;
  C := PPeek;
 End;
 If PlusSign Then ; { ignore }

 If C = #0 Then Begin PSetErr('Expression attendue'); Exit; End;

 If PIsDigit(C) Or ((C='.') And PIsDigit(PPeek2)) Then
  E := ParseNumber
 Else If C = '"' Then
  E := ParseString
 Else If C = '(' Then Begin
  Inc(ParsePos);
  E := ParseExpression;
  PSkipWS;
  If PPeek = ')' Then Inc(ParsePos) Else PSetErr(') attendu');
 End
 Else If C = '{' Then Begin
  Inc(ParsePos);
  If ParseArgs('}', N, Buf) Then
   E := MakeListN(InternSymbol('List'), Buf, N)
  Else E := -1;
 End
 Else If C = '_' Then Begin
  Inc(ParsePos);
  { Blank[] standalone }
  E := MakeList0(InternSymbol('Blank'));
 End
 Else If PIsAlpha(C) Then Begin
  Nm := ParseIdent;
  PSkipWS;
  If PPeek = '_' Then Begin
   Inc(ParsePos);
   { Pattern[Nm, Blank[]] }
   NegBuf[0] := MakeSym(Nm);
   NegBuf[1] := MakeList0(InternSymbol('Blank'));
   E := MakeListN(InternSymbol('Pattern'), NegBuf, 2);
  End
  Else If PPeek = '[' Then Begin
   Inc(ParsePos);
   HeadIdx := InternSymbol(Nm);
   If ParseArgs(']', N, Buf) Then
    E := MakeListN(HeadIdx, Buf, N)
   Else E := -1;
  End
  Else E := MakeSym(Nm);
 End
 Else Begin
  PSetErr('Caractere inattendu: '+C);
  Exit;
 End;

 { Postfixe ! (Factorial) - mais pas != }
 PSkipWS;
 If (PPeek = '!') And (PPeek2 <> '=') And (E >= 0) Then Begin
  Inc(ParsePos);
  PostBuf[0] := E;
  E := MakeListN(InternSymbol('Factorial'), PostBuf, 1);
 End;

 If NegSign And (E >= 0) Then Begin
  NegBuf[0] := MakeInt(-1);
  NegBuf[1] := E;
  E := MakeListN(InternSymbol('Times'), NegBuf, 2);
 End;
 If NotPrefix And (E >= 0) Then Begin
  PostBuf[0] := E;
  E := MakeListN(InternSymbol('Not'), PostBuf, 1);
 End;
 ParseAtom := E;
End;

{ Power : associatif a droite }
Function ParsePower: Integer;
Var Left, Right: Integer; B: Array[0..1] Of Integer;
Begin
 Left := ParseAtom;
 PSkipWS;
 If PPeek = '^' Then Begin
  Inc(ParsePos);
  Right := ParsePower;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol('Power'), B, 2);
 End;
 ParsePower := Left;
End;

Function ParseMul: Integer;
Var Left, Right, M1: Integer;
    B: Array[0..1] Of Integer;
    Op: Char;
Begin
 Left := ParsePower;
 PSkipWS;
 While (PPeek = '*') Or (PPeek = '/') Do Begin
  Op := PPeek; Inc(ParsePos);
  Right := ParsePower;
  If Op = '/' Then Begin
   B[0] := Right; B[1] := MakeInt(-1);
   M1 := MakeListN(InternSymbol('Power'), B, 2);
   B[0] := Left; B[1] := M1;
   Left := MakeListN(InternSymbol('Times'), B, 2);
  End
  Else Begin
   B[0] := Left; B[1] := Right;
   Left := MakeListN(InternSymbol('Times'), B, 2);
  End;
  PSkipWS;
 End;
 ParseMul := Left;
End;

Function ParseAdd: Integer;
Var Left, Right, NegR: Integer;
    B: Array[0..1] Of Integer;
    Op: Char;
Begin
 Left := ParseMul;
 PSkipWS;
 While (PPeek = '+') Or (PPeek = '-') Do Begin
  Op := PPeek; Inc(ParsePos);
  Right := ParseMul;
  If Op = '-' Then Begin
   B[0] := MakeInt(-1); B[1] := Right;
   NegR := MakeListN(InternSymbol('Times'), B, 2);
   B[0] := Left; B[1] := NegR;
   Left := MakeListN(InternSymbol('Plus'), B, 2);
  End
  Else Begin
   B[0] := Left; B[1] := Right;
   Left := MakeListN(InternSymbol('Plus'), B, 2);
  End;
  PSkipWS;
 End;
 ParseAdd := Left;
End;

Function ParseCompare: Integer;
Var Left, Right: Integer;
    B: Array[0..1] Of Integer;
    Op: String;
Begin
 Left := ParseAdd;
 PSkipWS;
 Op := '';
 If PPeek = '=' Then Begin
  If PPeek2 = '=' Then Begin Op := 'Equal'; Inc(ParsePos); Inc(ParsePos); End;
 End
 Else If PPeek = '<' Then Begin
  Inc(ParsePos);
  If PPeek = '=' Then Begin Op := 'LessEqual'; Inc(ParsePos); End
  Else Op := 'Less';
 End
 Else If PPeek = '>' Then Begin
  Inc(ParsePos);
  If PPeek = '=' Then Begin Op := 'GreaterEqual'; Inc(ParsePos); End
  Else Op := 'Greater';
 End
 Else If (PPeek = '!') And (PPeek2 = '=') Then Begin
  Inc(ParsePos); Inc(ParsePos); Op := 'Unequal';
 End;
 If Op <> '' Then Begin
  Right := ParseAdd;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol(Op), B, 2);
 End;
 ParseCompare := Left;
End;

Function ParseLogicAnd: Integer;
Var Left, Right: Integer; B: Array[0..1] Of Integer;
Begin
 Left := ParseCompare;
 PSkipWS;
 While (PPeek = '&') And (PPeek2 = '&') Do Begin
  Inc(ParsePos); Inc(ParsePos);
  Right := ParseCompare;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol('And'), B, 2);
  PSkipWS;
 End;
 ParseLogicAnd := Left;
End;

Function ParseLogicOr: Integer;
Var Left, Right: Integer; B: Array[0..1] Of Integer;
Begin
 Left := ParseLogicAnd;
 PSkipWS;
 While (PPeek = '|') And (PPeek2 = '|') Do Begin
  Inc(ParsePos); Inc(ParsePos);
  Right := ParseLogicAnd;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol('Or'), B, 2);
  PSkipWS;
 End;
 ParseLogicOr := Left;
End;

Function ParseRule: Integer;
Var Left, Right: Integer; B: Array[0..1] Of Integer;
    Op: String;
Begin
 Left := ParseLogicOr;
 PSkipWS;
 Op := '';
 If (PPeek = '-') And (PPeek2 = '>') Then Begin
  Inc(ParsePos); Inc(ParsePos); Op := 'Rule';
 End
 Else If (PPeek = ':') And (PPeek2 = '>') Then Begin
  Inc(ParsePos); Inc(ParsePos); Op := 'RuleDelayed';
 End;
 If Op <> '' Then Begin
  Right := ParseRule;        { droit-associatif }
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol(Op), B, 2);
 End;
 ParseRule := Left;
End;

Function ParseReplace: Integer;
Var Left, Right: Integer; B: Array[0..1] Of Integer;
    Op: String;
Begin
 Left := ParseRule;
 PSkipWS;
 While True Do Begin
  Op := '';
  If (PPeek = '/') And (PPeek2 = '.') Then Begin
   { Distinguer /. de //. ? le precedent caractere etait '/' donc on a deja
     consomme rien ; ici on regarde si l'on est sur '//.' }
   Inc(ParsePos); Inc(ParsePos); Op := 'ReplaceAll';
  End
  Else If (PPeek = '/') And (PPeek2 = '/') And (ParsePos + 2 <= Length(ParseSrc))
       And (ParseSrc[ParsePos+2] = '.') Then Begin
   Inc(ParsePos); Inc(ParsePos); Inc(ParsePos); Op := 'ReplaceRepeated';
  End;
  If Op = '' Then Break;
  Right := ParseRule;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol(Op), B, 2);
  PSkipWS;
 End;
 ParseReplace := Left;
End;

Function ParseAssign: Integer;
Var Left, Right: Integer;
    B: Array[0..1] Of Integer;
    Op: String;
Begin
 Left := ParseReplace;
 PSkipWS;
 Op := '';
 If (PPeek = ':') And (PPeek2 = '=') Then Begin
  Inc(ParsePos); Inc(ParsePos); Op := 'SetDelayed';
 End
 Else If PPeek = '=' Then Begin
  If PPeek2 <> '=' Then Begin Inc(ParsePos); Op := 'Set'; End;
 End;
 If Op <> '' Then Begin
  Right := ParseAssign;
  B[0] := Left; B[1] := Right;
  Left := MakeListN(InternSymbol(Op), B, 2);
 End;
 ParseAssign := Left;
End;

Function ParseExpression: Integer;
Begin ParseExpression := ParseAssign; End;

Function ParseTopLevel(Const Src: String): Integer;
Begin
 ParseSrc := Src;
 ParsePos := 1;
 ParseErrFlag := False;
 ParseErrMsg := '';
 ExprNodes[0].Kind := ETY_NULL; { warmup }
 ParseTopLevel := ParseExpression;
 PSkipWS;
 If (Not ParseErrFlag) And (ParsePos <= Length(ParseSrc)) Then
  PSetErr('Token inattendu apres l''expression: '+ParseSrc[ParsePos]);
End;

{ --------------------------------------------------------------------- }
{ Pretty printer Wolfram                                                 }
{ --------------------------------------------------------------------- }

Function ExprIsNumber(I: Integer): Boolean;
Begin
 If I < 0 Then ExprIsNumber := False
 Else ExprIsNumber := (ExprNodes[I].Kind = ETY_INTEGER) Or
                       (ExprNodes[I].Kind = ETY_REAL);
End;

Function ExprToReal(I: Integer): Real;
Begin
 If I < 0 Then Begin ExprToReal := 0; Exit; End;
 If ExprNodes[I].Kind = ETY_INTEGER Then ExprToReal := ExprNodes[I].IVal
 Else If ExprNodes[I].Kind = ETY_REAL Then ExprToReal := ExprNodes[I].RVal
 Else ExprToReal := 0;
End;

Function SymName(SymIdx: Integer): String;
Begin
 If (SymIdx >= 0) And (SymIdx < SymbolCount) Then SymName := SymbolNames[SymIdx]
 Else SymName := '?';
End;

Function HeadName(I: Integer): String;
Var H: Integer;
Begin
 If (I < 0) Or (ExprNodes[I].Kind <> ETY_LIST) Then Begin HeadName:=''; Exit; End;
 H := ExprNodes[I].Head;
 HeadName := SymName(H);
End;

Function ExprToStr(Idx: Integer): String;
Var
 S, H: String;
 I: Integer;
Begin
 If Idx < 0 Then Begin ExprToStr := '$Failed'; Exit; End;
 Case ExprNodes[Idx].Kind Of
  ETY_INTEGER: ExprToStr := IntToStr(ExprNodes[Idx].IVal);
  ETY_REAL:    ExprToStr := RealToShort(ExprNodes[Idx].RVal);
  ETY_STRING:  ExprToStr := '"'+StringPool[ExprNodes[Idx].SIdx]+'"';
  ETY_SYMBOL:  ExprToStr := SymName(ExprNodes[Idx].IVal);
  ETY_BOOL:    If ExprNodes[Idx].IVal <> 0 Then ExprToStr := 'True'
               Else ExprToStr := 'False';
  ETY_NULL:    ExprToStr := 'Null';
  ETY_ERROR:   ExprToStr := '$Failed: '+StringPool[ExprNodes[Idx].SIdx];
  ETY_LIST: Begin
   H := HeadName(Idx);
   If H = 'List' Then Begin
    S := '{';
    For I := 0 To ExprNodes[Idx].ArgCnt - 1 Do Begin
     If I > 0 Then S := S + ', ';
     S := S + ExprToStr(GetArg(Idx, I));
    End;
    S := S + '}';
    ExprToStr := S;
   End
   Else Begin
    S := H + '[';
    For I := 0 To ExprNodes[Idx].ArgCnt - 1 Do Begin
     If I > 0 Then S := S + ', ';
     S := S + ExprToStr(GetArg(Idx, I));
    End;
    S := S + ']';
    ExprToStr := S;
   End;
  End;
 End;
End;

{ --------------------------------------------------------------------- }
{ Evaluation                                                            }
{ --------------------------------------------------------------------- }

Procedure EvalSetErr(Const M: String);
Begin
 If Not EvalErrFlag Then Begin
  EvalErrFlag := True;
  EvalErrMsg := M;
 End;
End;

Function EvalArgs(Idx: Integer): Integer;
Var
 H, K, N, NewArg, OldArg: Integer;
 Buf: Array[0..63] Of Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 H := ExprNodes[Idx].Head;
 For K := 0 To N - 1 Do Begin
  OldArg := GetArg(Idx, K);
  NewArg := EvalExpr(OldArg);
  Buf[K] := NewArg;
 End;
 EvalArgs := MakeListN(H, Buf, N);
End;

Function BuiltinPlus(Idx: Integer): Integer;
Var
 K, A: Integer;
 SumI: LongInt;
 SumR: Real;
 AnyReal: Boolean;
Begin
 SumI := 0; SumR := 0; AnyReal := False;
 For K := 0 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  A := GetArg(Idx, K);
  If ExprNodes[A].Kind = ETY_REAL Then Begin
   AnyReal := True; SumR := SumR + ExprNodes[A].RVal;
  End
  Else If ExprNodes[A].Kind = ETY_INTEGER Then Begin
   SumI := SumI + ExprNodes[A].IVal;
  End
  Else Begin
   { non-numerique : retourne expression non simplifiee }
   BuiltinPlus := Idx; Exit;
  End;
 End;
 If AnyReal Then BuiltinPlus := MakeReal(SumR + SumI)
 Else BuiltinPlus := MakeInt(SumI);
End;

Function BuiltinTimes(Idx: Integer): Integer;
Var
 K, A: Integer;
 PI_: LongInt;
 PR: Real;
 AnyReal: Boolean;
Begin
 PI_ := 1; PR := 1; AnyReal := False;
 For K := 0 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  A := GetArg(Idx, K);
  If ExprNodes[A].Kind = ETY_REAL Then Begin
   AnyReal := True; PR := PR * ExprNodes[A].RVal;
  End
  Else If ExprNodes[A].Kind = ETY_INTEGER Then Begin
   PI_ := PI_ * ExprNodes[A].IVal;
  End
  Else Begin
   BuiltinTimes := Idx; Exit;
  End;
 End;
 If AnyReal Then BuiltinTimes := MakeReal(PR * PI_)
 Else BuiltinTimes := MakeInt(PI_);
End;

Function BuiltinPower(Idx: Integer): Integer;
Var
 A, B: Integer;
 Bv, Av: Real;
 Bi, Ai: LongInt;
 K, N16: LongInt;
 Res: LongInt;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin
  EvalSetErr('Power : 2 args attendus'); BuiltinPower := Idx; Exit;
 End;
 A := GetArg(Idx, 0); B := GetArg(Idx, 1);
 If (ExprNodes[A].Kind=ETY_INTEGER) And (ExprNodes[B].Kind=ETY_INTEGER) Then Begin
  Ai := ExprNodes[A].IVal; Bi := ExprNodes[B].IVal;
  If Bi >= 0 Then Begin
   Res := 1;
   { la boucle d'origine (compteur Integer) ne garde que les 16 bits du
     bas de l'exposant : meme resultat que la version Free Pascal }
   N16 := Bi And $FFFF;
   If N16 >= 32768 Then N16 := N16 - 65536;
   For K := 1 To N16 Do Res := Res * Ai;
   BuiltinPower := MakeInt(Res); Exit;
  End
  Else Begin
   Av := Ai; Bv := Bi;
   BuiltinPower := MakeReal(Exp(Bv*Ln(Av))); Exit;
  End;
 End;
 If ExprIsNumber(A) And ExprIsNumber(B) Then Begin
  Av := ExprToReal(A); Bv := ExprToReal(B);
  If Av = 0 Then BuiltinPower := MakeReal(0)
  Else If Av > 0 Then BuiltinPower := MakeReal(Exp(Bv*Ln(Av)))
  Else Begin
   { (-a)^b : interpretation reelle si b entier }
   If ExprNodes[B].Kind = ETY_INTEGER Then Begin
    Res := 1;
    For K := 1 To Abs(ExprNodes[B].IVal) Do Res := Res * 1;
    If (ExprNodes[B].IVal And 1) = 1 Then
     BuiltinPower := MakeReal(-Exp(Bv*Ln(-Av)))
    Else BuiltinPower := MakeReal(Exp(Bv*Ln(-Av)));
   End
   Else Begin
    EvalSetErr('Power: base negative, exposant non entier');
    BuiltinPower := MakeError('Power complexe non supporte');
   End;
  End;
  Exit;
 End;
 BuiltinPower := Idx;
End;

Function BuiltinUnaryReal(Idx: Integer; Op: Byte): Integer;
{ Op : 1=Abs 2=Sin 3=Cos 4=Tan 5=Exp 6=Log 7=Sqrt 8=Floor 9=Ceiling 10=Round 11=N }
Var A: Integer; V, R: Real;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin
  EvalSetErr('Argument manquant'); BuiltinUnaryReal := Idx; Exit;
 End;
 A := GetArg(Idx, 0);
 If Not ExprIsNumber(A) Then Begin BuiltinUnaryReal := Idx; Exit; End;
 V := ExprToReal(A);
 R := 0;
 Case Op Of
  1: R := Abs(V);
  2: R := Sin(V);
  3: R := Cos(V);
  4: Begin
      If Abs(Cos(V)) < 1E-20 Then Begin
       EvalSetErr('Tan : division par zero');
       BuiltinUnaryReal := MakeError('Tan: pole'); Exit;
      End;
      R := Sin(V)/Cos(V);
     End;
  5: R := Exp(V);
  6: Begin
      If V <= 0 Then Begin
       EvalSetErr('Log : argument <= 0');
       BuiltinUnaryReal := MakeError('Log: domaine'); Exit;
      End;
      R := Ln(V);
     End;
  7: Begin
      If V < 0 Then Begin
       EvalSetErr('Sqrt : argument negatif');
       BuiltinUnaryReal := MakeError('Sqrt: domaine'); Exit;
      End;
      R := Sqrt(V);
     End;
  8: R := Int(V);                            { Floor approx }
  9: Begin
      R := Int(V);
      If (V > R) Then R := R + 1;
     End;
  10: Begin
       If V >= 0 Then R := Int(V + 0.5)
       Else R := -Int(-V + 0.5);
      End;
  11: R := V;                                { N[x] }
 End;
 { Si entier a entree et l'op preserve entier (Abs/Floor/Ceiling/Round) }
 If (ExprNodes[A].Kind = ETY_INTEGER) And ((Op=1) Or (Op=8) Or (Op=9) Or (Op=10)) Then
  BuiltinUnaryReal := MakeInt(Trunc(R))
 Else BuiltinUnaryReal := MakeReal(R);
End;

Function BuiltinLength(Idx: Integer): Integer;
Var A: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin
  EvalSetErr('Length: 1 arg'); BuiltinLength := Idx; Exit;
 End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind = ETY_LIST Then
  BuiltinLength := MakeInt(ExprNodes[A].ArgCnt)
 Else BuiltinLength := MakeInt(0);
End;

Function BuiltinFirst(Idx: Integer): Integer;
Var A: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinFirst:=Idx; Exit; End;
 A := GetArg(Idx, 0);
 If (ExprNodes[A].Kind = ETY_LIST) And (ExprNodes[A].ArgCnt >= 1) Then
  BuiltinFirst := GetArg(A, 0)
 Else BuiltinFirst := MakeError('First: liste vide');
End;

Function BuiltinLast(Idx: Integer): Integer;
Var A: Integer; N: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinLast:=Idx; Exit; End;
 A := GetArg(Idx, 0); N := ExprNodes[A].ArgCnt;
 If (ExprNodes[A].Kind = ETY_LIST) And (N >= 1) Then
  BuiltinLast := GetArg(A, N - 1)
 Else BuiltinLast := MakeError('Last: liste vide');
End;

Function BuiltinRange(Idx: Integer): Integer;
Var
 N, K, Cnt: Integer;
 LoB, HiB, Step: LongInt;
 A1, A2, A3: Integer;
 Buf: Array[0..255] Of Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 LoB := 1; HiB := 1; Step := 1;
 If N = 1 Then Begin
  A1 := GetArg(Idx, 0);
  If ExprNodes[A1].Kind <> ETY_INTEGER Then Begin BuiltinRange:=Idx; Exit; End;
  LoB := 1; HiB := ExprNodes[A1].IVal;
 End
 Else If N = 2 Then Begin
  A1 := GetArg(Idx, 0); A2 := GetArg(Idx, 1);
  LoB := ExprNodes[A1].IVal; HiB := ExprNodes[A2].IVal;
 End
 Else If N = 3 Then Begin
  A1 := GetArg(Idx, 0); A2 := GetArg(Idx, 1); A3 := GetArg(Idx, 2);
  LoB := ExprNodes[A1].IVal; HiB := ExprNodes[A2].IVal;
  Step := ExprNodes[A3].IVal;
 End;
 If Step = 0 Then Step := 1;
 Cnt := 0; K := LoB;
 While ((Step > 0) And (K <= HiB)) Or ((Step < 0) And (K >= HiB)) Do Begin
  If Cnt > 255 Then Break;
  Buf[Cnt] := MakeInt(K);
  Inc(Cnt); K := K + Step;
 End;
 BuiltinRange := MakeListN(InternSymbol('List'), Buf, Cnt);
End;

Function BuiltinSet(Idx: Integer; Delayed: Boolean): Integer;
Var Lhs, Rhs, V, Sy: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinSet := Idx; Exit; End;
 Lhs := GetArg(Idx, 0);
 Rhs := GetArg(Idx, 1);
 If ExprNodes[Lhs].Kind <> ETY_SYMBOL Then Begin
  EvalSetErr('Set: lhs doit etre un symbole'); BuiltinSet := Idx; Exit;
 End;
 If Delayed Then V := Rhs Else V := EvalExpr(Rhs);
 Sy := ExprNodes[Lhs].IVal;
 SymbolValues[Sy] := V;
 BuiltinSet := V;
End;

Function BuiltinCompare(Idx: Integer; Op: Byte): Integer;
{ Op: 1=Equal 2=Unequal 3=Less 4=Greater 5=LessEqual 6=GreaterEqual }
Var A, B: Integer; Av, Bv: Real; R: Boolean;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinCompare:=Idx; Exit; End;
 A := GetArg(Idx, 0); B := GetArg(Idx, 1);
 If ExprIsNumber(A) And ExprIsNumber(B) Then Begin
  Av := ExprToReal(A); Bv := ExprToReal(B);
  R := False;
  Case Op Of
   1: R := Abs(Av-Bv) < 1E-12;
   2: R := Abs(Av-Bv) >= 1E-12;
   3: R := Av < Bv;
   4: R := Av > Bv;
   5: R := Av <= Bv;
   6: R := Av >= Bv;
  End;
  BuiltinCompare := MakeBool(R);
 End
 Else BuiltinCompare := Idx;
End;

(* Plot[expr, {x, a, b}] : on retourne une expression speciale
   'GraphicsPlot' qui sera detectee lors de l'affichage de la cellule. *)
Function BuiltinPlot(Idx: Integer): Integer;
Var Spec, Vsym, LoB, HiB: Integer;
    Buf: Array[0..3] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin
  EvalSetErr('Plot: au moins 2 args'); BuiltinPlot := Idx; Exit;
 End;
 Spec := GetArg(Idx, 1);
 If (ExprNodes[Spec].Kind <> ETY_LIST) Or (HeadName(Spec) <> 'List') Or
    (ExprNodes[Spec].ArgCnt < 3) Then Begin
  EvalSetErr('Plot: spec {var, a, b} attendue');
  BuiltinPlot := MakeError('Plot: spec {var, a, b} attendue'); Exit;
 End;
 Vsym := GetArg(Spec, 0);
 LoB := EvalExpr(GetArg(Spec, 1));
 HiB := EvalExpr(GetArg(Spec, 2));
 If (ExprNodes[Vsym].Kind <> ETY_SYMBOL) Or
    (Not ExprIsNumber(LoB)) Or (Not ExprIsNumber(HiB)) Then Begin
  EvalSetErr('Plot: variable ou bornes invalides');
  BuiltinPlot := MakeError('Plot: bornes invalides'); Exit;
 End;
 { Construit GraphicsPlot[expr, var, lo, hi] - expr peut etre une List }
 Buf[0] := GetArg(Idx, 0); { expr (non evaluee) }
 Buf[1] := Vsym;
 Buf[2] := LoB;
 Buf[3] := HiB;
 BuiltinPlot := MakeListN(InternSymbol('GraphicsPlot'), Buf, 4);
End;

(* ListPlot[data] : data peut etre {y1,y2,...} ou {{x1,y1},{x2,y2},...} *)
Function BuiltinListPlot(Idx: Integer): Integer;
Var Data: Integer;
    Buf: Array[0..0] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin
  EvalSetErr('ListPlot: 1 arg attendu');
  BuiltinListPlot := MakeError('ListPlot: 1 arg attendu'); Exit;
 End;
 Data := EvalExpr(GetArg(Idx, 0));
 If (ExprNodes[Data].Kind <> ETY_LIST) Or (HeadName(Data) <> 'List') Then Begin
  EvalSetErr('ListPlot: liste attendue');
  BuiltinListPlot := MakeError('ListPlot: liste attendue'); Exit;
 End;
 Buf[0] := Data;
 BuiltinListPlot := MakeListN(InternSymbol('GraphicsListPlot'), Buf, 1);
End;

(* ParametricPlot[{fx, fy}, {t, a, b}] *)
Function BuiltinParametricPlot(Idx: Integer): Integer;
Var Pair, Spec, Tsym, LoB, HiB, FxE, FyE: Integer;
    Buf: Array[0..4] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin
  EvalSetErr('ParametricPlot: 2 args');
  BuiltinParametricPlot := MakeError('ParametricPlot: 2 args'); Exit;
 End;
 Pair := GetArg(Idx, 0); Spec := GetArg(Idx, 1);
 If (ExprNodes[Pair].Kind <> ETY_LIST) Or (HeadName(Pair) <> 'List') Or
    (ExprNodes[Pair].ArgCnt < 2) Then Begin
  EvalSetErr('ParametricPlot: {fx,fy} attendu');
  BuiltinParametricPlot := MakeError('ParametricPlot: {fx,fy}'); Exit;
 End;
 If (ExprNodes[Spec].Kind <> ETY_LIST) Or (HeadName(Spec) <> 'List') Or
    (ExprNodes[Spec].ArgCnt < 3) Then Begin
  EvalSetErr('ParametricPlot: {t,a,b} attendu');
  BuiltinParametricPlot := MakeError('ParametricPlot: spec'); Exit;
 End;
 Tsym := GetArg(Spec, 0);
 LoB := EvalExpr(GetArg(Spec, 1));
 HiB := EvalExpr(GetArg(Spec, 2));
 If (ExprNodes[Tsym].Kind <> ETY_SYMBOL) Or
    (Not ExprIsNumber(LoB)) Or (Not ExprIsNumber(HiB)) Then Begin
  EvalSetErr('ParametricPlot: bornes');
  BuiltinParametricPlot := MakeError('ParametricPlot: bornes'); Exit;
 End;
 FxE := GetArg(Pair, 0); FyE := GetArg(Pair, 1);
 Buf[0] := FxE; Buf[1] := FyE; Buf[2] := Tsym; Buf[3] := LoB; Buf[4] := HiB;
 BuiltinParametricPlot := MakeListN(InternSymbol('GraphicsParametric'), Buf, 5);
End;

(* Plot3D[f, {x, xa, xb}, {y, ya, yb}] - wireframe *)
Function BuiltinPlot3D(Idx: Integer): Integer;
Var XSp, YSp, Xs, Ys, Xa, Xb, Ya, Yb: Integer;
    Buf: Array[0..6] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 3 Then Begin
  EvalSetErr('Plot3D: 3 args');
  BuiltinPlot3D := MakeError('Plot3D: 3 args'); Exit;
 End;
 XSp := GetArg(Idx, 1); YSp := GetArg(Idx, 2);
 If (ExprNodes[XSp].Kind <> ETY_LIST) Or (HeadName(XSp) <> 'List') Or
    (ExprNodes[XSp].ArgCnt < 3) Or
    (ExprNodes[YSp].Kind <> ETY_LIST) Or (HeadName(YSp) <> 'List') Or
    (ExprNodes[YSp].ArgCnt < 3) Then Begin
  EvalSetErr('Plot3D: specs');
  BuiltinPlot3D := MakeError('Plot3D: specs'); Exit;
 End;
 Xs := GetArg(XSp, 0); Ys := GetArg(YSp, 0);
 Xa := EvalExpr(GetArg(XSp, 1)); Xb := EvalExpr(GetArg(XSp, 2));
 Ya := EvalExpr(GetArg(YSp, 1)); Yb := EvalExpr(GetArg(YSp, 2));
 If (ExprNodes[Xs].Kind <> ETY_SYMBOL) Or (ExprNodes[Ys].Kind <> ETY_SYMBOL) Or
    (Not ExprIsNumber(Xa)) Or (Not ExprIsNumber(Xb)) Or
    (Not ExprIsNumber(Ya)) Or (Not ExprIsNumber(Yb)) Then Begin
  EvalSetErr('Plot3D: bornes');
  BuiltinPlot3D := MakeError('Plot3D: bornes'); Exit;
 End;
 Buf[0] := GetArg(Idx, 0); { fonction non evaluee }
 Buf[1] := Xs; Buf[2] := Xa; Buf[3] := Xb;
 Buf[4] := Ys; Buf[5] := Ya; Buf[6] := Yb;
 BuiltinPlot3D := MakeListN(InternSymbol('GraphicsPlot3D'), Buf, 7);
End;

(* ContourPlot[f, {x, xa, xb}, {y, ya, yb}] *)
Function BuiltinContourPlot(Idx: Integer): Integer;
Var XSp, YSp, Xs, Ys, Xa, Xb, Ya, Yb: Integer;
    Buf: Array[0..6] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 3 Then Begin
  EvalSetErr('ContourPlot: 3 args');
  BuiltinContourPlot := MakeError('ContourPlot: 3 args'); Exit;
 End;
 XSp := GetArg(Idx, 1); YSp := GetArg(Idx, 2);
 If (ExprNodes[XSp].Kind <> ETY_LIST) Or (HeadName(XSp) <> 'List') Or
    (ExprNodes[XSp].ArgCnt < 3) Or
    (ExprNodes[YSp].Kind <> ETY_LIST) Or (HeadName(YSp) <> 'List') Or
    (ExprNodes[YSp].ArgCnt < 3) Then Begin
  EvalSetErr('ContourPlot: specs');
  BuiltinContourPlot := MakeError('ContourPlot: specs'); Exit;
 End;
 Xs := GetArg(XSp, 0); Ys := GetArg(YSp, 0);
 Xa := EvalExpr(GetArg(XSp, 1)); Xb := EvalExpr(GetArg(XSp, 2));
 Ya := EvalExpr(GetArg(YSp, 1)); Yb := EvalExpr(GetArg(YSp, 2));
 If (ExprNodes[Xs].Kind <> ETY_SYMBOL) Or (ExprNodes[Ys].Kind <> ETY_SYMBOL) Or
    (Not ExprIsNumber(Xa)) Or (Not ExprIsNumber(Xb)) Or
    (Not ExprIsNumber(Ya)) Or (Not ExprIsNumber(Yb)) Then Begin
  EvalSetErr('ContourPlot: bornes');
  BuiltinContourPlot := MakeError('ContourPlot: bornes'); Exit;
 End;
 Buf[0] := GetArg(Idx, 0);
 Buf[1] := Xs; Buf[2] := Xa; Buf[3] := Xb;
 Buf[4] := Ys; Buf[5] := Ya; Buf[6] := Yb;
 BuiltinContourPlot := MakeListN(InternSymbol('GraphicsContour'), Buf, 7);
End;

{ ===================================================================== }
{ Phase 2 : symbolique                                                   }
{ ===================================================================== }

{ Predicats }

Function HeadIs(Idx: Integer; Const Name: String): Boolean;
Begin
 If (Idx < 0) Or (ExprNodes[Idx].Kind <> ETY_LIST) Then HeadIs := False
 Else HeadIs := HeadName(Idx) = Name;
End;

Function IsZeroExpr(Idx: Integer): Boolean;
Begin
 If Idx < 0 Then IsZeroExpr := False
 Else If ExprNodes[Idx].Kind = ETY_INTEGER Then IsZeroExpr := ExprNodes[Idx].IVal = 0
 Else If ExprNodes[Idx].Kind = ETY_REAL    Then IsZeroExpr := Abs(ExprNodes[Idx].RVal) < 1E-15
 Else IsZeroExpr := False;
End;

Function IsOneExpr(Idx: Integer): Boolean;
Begin
 If Idx < 0 Then IsOneExpr := False
 Else If ExprNodes[Idx].Kind = ETY_INTEGER Then IsOneExpr := ExprNodes[Idx].IVal = 1
 Else If ExprNodes[Idx].Kind = ETY_REAL    Then IsOneExpr := Abs(ExprNodes[Idx].RVal - 1) < 1E-15
 Else IsOneExpr := False;
End;

Function IsMinusOneExpr(Idx: Integer): Boolean;
Begin
 If Idx < 0 Then IsMinusOneExpr := False
 Else If ExprNodes[Idx].Kind = ETY_INTEGER Then IsMinusOneExpr := ExprNodes[Idx].IVal = -1
 Else If ExprNodes[Idx].Kind = ETY_REAL    Then IsMinusOneExpr := Abs(ExprNodes[Idx].RVal + 1) < 1E-15
 Else IsMinusOneExpr := False;
End;

Function ContainsSymbol(Idx, Sy: Integer): Boolean;
Var K: Integer; R: Boolean;
Begin
 R := False;
 If Idx >= 0 Then Begin
  If ExprNodes[Idx].Kind = ETY_SYMBOL Then R := ExprNodes[Idx].IVal = Sy
  Else If ExprNodes[Idx].Kind = ETY_LIST Then Begin
   For K := 0 To ExprNodes[Idx].ArgCnt - 1 Do
    If ContainsSymbol(GetArg(Idx, K), Sy) Then R := True;
  End;
 End;
 ContainsSymbol := R;
End;

{ Constructeurs algebriques }

Function NegateOf(Idx: Integer): Integer;
Var B: Array[0..1] Of Integer;
Begin
 If Idx < 0 Then Begin NegateOf := Idx; Exit; End;
 If ExprNodes[Idx].Kind = ETY_INTEGER Then NegateOf := MakeInt(-ExprNodes[Idx].IVal)
 Else If ExprNodes[Idx].Kind = ETY_REAL Then NegateOf := MakeReal(-ExprNodes[Idx].RVal)
 Else Begin
  B[0] := MakeInt(-1); B[1] := Idx;
  NegateOf := MakeListN(InternSymbol('Times'), B, 2);
 End;
End;

Function PowerOf(Base, Exp: Integer): Integer;
Var B: Array[0..1] Of Integer;
Begin
 B[0] := Base; B[1] := Exp;
 PowerOf := MakeListN(InternSymbol('Power'), B, 2);
End;

Function TimesOf2(A, B: Integer): Integer;
Var Buf: Array[0..1] Of Integer;
Begin
 Buf[0] := A; Buf[1] := B;
 TimesOf2 := MakeListN(InternSymbol('Times'), Buf, 2);
End;

Function PlusOf2(A, B: Integer): Integer;
Var Buf: Array[0..1] Of Integer;
Begin
 Buf[0] := A; Buf[1] := B;
 PlusOf2 := MakeListN(InternSymbol('Plus'), Buf, 2);
End;

Function PlusOfN(Const Args: Array Of Integer; N: Integer): Integer;
Begin
 If N = 0 Then PlusOfN := MakeInt(0)
 Else If N = 1 Then PlusOfN := Args[0]
 Else PlusOfN := MakeListN(InternSymbol('Plus'), Args, N);
End;

Function TimesOfN(Const Args: Array Of Integer; N: Integer): Integer;
Begin
 If N = 0 Then TimesOfN := MakeInt(1)
 Else If N = 1 Then TimesOfN := Args[0]
 Else TimesOfN := MakeListN(InternSymbol('Times'), Args, N);
End;

{ ---- Pattern matching simpliste ---- }

Type
 TBinds = Record
  Cnt: Integer;
  Names: Array[0..15] Of String[31];
  Vals:  Array[0..15] Of Integer;
 End;

Procedure BindReset(Var Bs: TBinds);
Begin Bs.Cnt := 0; End;

Function BindLookup(Const Bs: TBinds; Const Nm: String): Integer;
Var I: Integer;
Begin
 BindLookup := -1;
 For I := 0 To Bs.Cnt - 1 Do
  If Bs.Names[I] = Nm Then Begin BindLookup := Bs.Vals[I]; Exit; End;
End;

Function BindAdd(Var Bs: TBinds; Const Nm: String; V: Integer): Boolean;
Begin
 BindAdd := False;
 If Bs.Cnt >= 16 Then Exit;
 Bs.Names[Bs.Cnt] := Nm; Bs.Vals[Bs.Cnt] := V; Inc(Bs.Cnt);
 BindAdd := True;
End;

Function ExprEquals(A, B: Integer): Boolean;
Var K: Integer; R: Boolean;
Begin
 R := False;
 If (A < 0) Or (B < 0) Then Begin ExprEquals := A = B; Exit; End;
 If ExprNodes[A].Kind <> ExprNodes[B].Kind Then Begin ExprEquals := False; Exit; End;
 Case ExprNodes[A].Kind Of
  ETY_INTEGER: R := ExprNodes[A].IVal = ExprNodes[B].IVal;
  ETY_REAL:    R := Abs(ExprNodes[A].RVal - ExprNodes[B].RVal) < 1E-15;
  ETY_SYMBOL:  R := ExprNodes[A].IVal = ExprNodes[B].IVal;
  ETY_STRING:  R := StringPool[ExprNodes[A].SIdx] = StringPool[ExprNodes[B].SIdx];
  ETY_BOOL:    R := ExprNodes[A].IVal = ExprNodes[B].IVal;
  ETY_NULL:    R := True;
  ETY_LIST: Begin
   If ExprNodes[A].Head <> ExprNodes[B].Head Then R := False
   Else If ExprNodes[A].ArgCnt <> ExprNodes[B].ArgCnt Then R := False
   Else Begin
    R := True;
    For K := 0 To ExprNodes[A].ArgCnt - 1 Do
     If Not ExprEquals(GetArg(A, K), GetArg(B, K)) Then R := False;
   End;
  End;
 End;
 ExprEquals := R;
End;

Function MatchPattern(Pat, Val: Integer; Var Bs: TBinds): Boolean;
Var K: Integer; Prev: Integer; NmIdx: Integer;
    Sub: Integer; Nm: String; R: Boolean;
Begin
 R := False;
 If (Pat < 0) Or (Val < 0) Then Begin MatchPattern := False; Exit; End;

 { Blank[] matche tout }
 If HeadIs(Pat, 'Blank') Then Begin MatchPattern := True; Exit; End;

 { Pattern[name, Blank[]] : binde si nouveau, sinon doit etre egal }
 If HeadIs(Pat, 'Pattern') And (ExprNodes[Pat].ArgCnt = 2) Then Begin
  NmIdx := GetArg(Pat, 0);
  Sub := GetArg(Pat, 1);
  If ExprNodes[NmIdx].Kind <> ETY_SYMBOL Then Begin MatchPattern := False; Exit; End;
  Nm := SymName(ExprNodes[NmIdx].IVal);
  { On verifie d'abord le sous-pattern (Blank[]/etc.) }
  If Not MatchPattern(Sub, Val, Bs) Then Begin MatchPattern := False; Exit; End;
  Prev := BindLookup(Bs, Nm);
  If Prev >= 0 Then MatchPattern := ExprEquals(Prev, Val)
  Else MatchPattern := BindAdd(Bs, Nm, Val);
  Exit;
 End;

 { Sinon, comparaison structurelle }
 If ExprNodes[Pat].Kind <> ExprNodes[Val].Kind Then Begin MatchPattern:=False; Exit; End;
 Case ExprNodes[Pat].Kind Of
  ETY_INTEGER: R := ExprNodes[Pat].IVal = ExprNodes[Val].IVal;
  ETY_REAL:    R := Abs(ExprNodes[Pat].RVal - ExprNodes[Val].RVal) < 1E-15;
  ETY_SYMBOL:  R := ExprNodes[Pat].IVal = ExprNodes[Val].IVal;
  ETY_STRING:  R := StringPool[ExprNodes[Pat].SIdx] = StringPool[ExprNodes[Val].SIdx];
  ETY_BOOL:    R := ExprNodes[Pat].IVal = ExprNodes[Val].IVal;
  ETY_NULL:    R := True;
  ETY_LIST: Begin
   If ExprNodes[Pat].Head <> ExprNodes[Val].Head Then R := False
   Else If ExprNodes[Pat].ArgCnt <> ExprNodes[Val].ArgCnt Then R := False
   Else Begin
    R := True;
    For K := 0 To ExprNodes[Pat].ArgCnt - 1 Do
     If Not MatchPattern(GetArg(Pat,K), GetArg(Val,K), Bs) Then R := False;
   End;
  End;
 End;
 MatchPattern := R;
End;

Function ApplyBindings(Idx: Integer; Const Bs: TBinds): Integer;
Var K, N, V: Integer; Nm: String;
    Buf: Array[0..63] Of Integer;
Begin
 ApplyBindings := Idx;
 If Idx < 0 Then Exit;
 Case ExprNodes[Idx].Kind Of
  ETY_SYMBOL: Begin
   Nm := SymName(ExprNodes[Idx].IVal);
   V := BindLookup(Bs, Nm);
   If V >= 0 Then ApplyBindings := V;
  End;
  ETY_LIST: Begin
   N := ExprNodes[Idx].ArgCnt;
   If N > 64 Then N := 64;
   For K := 0 To N - 1 Do
    Buf[K] := ApplyBindings(GetArg(Idx, K), Bs);
   ApplyBindings := MakeListN(ExprNodes[Idx].Head, Buf, N);
  End;
 End;
End;

Function TryRule(Expr, Rule: Integer; Var Res: Integer): Boolean;
Var Lhs, Rhs: Integer; Bs: TBinds;
Begin
 TryRule := False;
 If Not (HeadIs(Rule, 'Rule') Or HeadIs(Rule, 'RuleDelayed')) Then Exit;
 If ExprNodes[Rule].ArgCnt <> 2 Then Exit;
 Lhs := GetArg(Rule, 0); Rhs := GetArg(Rule, 1);
 BindReset(Bs);
 If MatchPattern(Lhs, Expr, Bs) Then Begin
  Res := ApplyBindings(Rhs, Bs);
  TryRule := True;
 End;
End;

Function ReplaceAllWalk(Idx, Rules: Integer): Integer;
Var K, N, R: Integer; Buf: Array[0..63] Of Integer; Tried: Integer;
Begin
 ReplaceAllWalk := Idx;
 If Idx < 0 Then Exit;
 { 1) essayer chaque regle sur la racine }
 If HeadIs(Rules, 'List') Then Begin
  For K := 0 To ExprNodes[Rules].ArgCnt - 1 Do Begin
   Tried := GetArg(Rules, K);
   If TryRule(Idx, Tried, R) Then Begin ReplaceAllWalk := R; Exit; End;
  End;
 End
 Else If HeadIs(Rules, 'Rule') Or HeadIs(Rules, 'RuleDelayed') Then Begin
  If TryRule(Idx, Rules, R) Then Begin ReplaceAllWalk := R; Exit; End;
 End;
 { 2) recurser dans les sous-expressions }
 If ExprNodes[Idx].Kind = ETY_LIST Then Begin
  N := ExprNodes[Idx].ArgCnt;
  If N > 64 Then N := 64;
  For K := 0 To N - 1 Do
   Buf[K] := ReplaceAllWalk(GetArg(Idx, K), Rules);
  ReplaceAllWalk := MakeListN(ExprNodes[Idx].Head, Buf, N);
 End;
End;

Function BuiltinReplaceAll(Idx: Integer): Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinReplaceAll := Idx; Exit; End;
 BuiltinReplaceAll := ReplaceAllWalk(GetArg(Idx, 0), GetArg(Idx, 1));
End;

Function BuiltinReplaceRepeated(Idx: Integer): Integer;
Var Cur, Prev: Integer; K: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinReplaceRepeated := Idx; Exit; End;
 Cur := GetArg(Idx, 0);
 For K := 1 To 50 Do Begin
  Prev := Cur;
  Cur := ReplaceAllWalk(Prev, GetArg(Idx, 1));
  If ExprEquals(Prev, Cur) Then Break;
 End;
 BuiltinReplaceRepeated := Cur;
End;

{ ---- Differentiation symbolique ---- }

Function DiffExpr(Expr, Sy: Integer): Integer; Forward;

Function DiffPlus(Idx, Sy: Integer): Integer;
Var K, N: Integer; Buf: Array[0..63] Of Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 For K := 0 To N - 1 Do Buf[K] := DiffExpr(GetArg(Idx, K), Sy);
 DiffPlus := PlusOfN(Buf, N);
End;

Function DiffTimes(Idx, Sy: Integer): Integer;
(* d/dx (f1*f2*...*fn) = sum_i (df_i/dx * prod_{j<>i} f_j) *)
Var
 N, I, J, M: Integer;
 Term: Array[0..63] Of Integer;
 Inner: Array[0..63] Of Integer;
 Total: Array[0..63] Of Integer;
 TotalN: Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 For I := 0 To N - 1 Do Term[I] := GetArg(Idx, I);
 TotalN := 0;
 For I := 0 To N - 1 Do Begin
  M := 0;
  For J := 0 To N - 1 Do Begin
   If J = I Then Inner[M] := DiffExpr(Term[J], Sy)
   Else Inner[M] := Term[J];
   Inc(M);
  End;
  Total[TotalN] := TimesOfN(Inner, M);
  Inc(TotalN);
 End;
 DiffTimes := PlusOfN(Total, TotalN);
End;

Function DiffPower(Idx, Sy: Integer): Integer;
{ d/dx u^n : si n indep de x : n * u^(n-1) * u'.
  Sinon : u^v * (v' Log u + v u'/u) }
Var
 U, V, UMinus1, Vmin1, DU, DV: Integer;
 NewExp: Integer;
 LogU: Integer;
 Buf3: Array[0..2] Of Integer;
 Buf2a: Array[0..1] Of Integer;
 LogArg: Array[0..0] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin DiffPower := MakeInt(0); Exit; End;
 U := GetArg(Idx, 0);
 V := GetArg(Idx, 1);
 DU := DiffExpr(U, Sy);
 If Not ContainsSymbol(V, Sy) Then Begin
  { n * u^(n-1) * u' }
  Vmin1 := PlusOf2(V, MakeInt(-1));
  NewExp := PowerOf(U, Vmin1);
  Buf3[0] := V; Buf3[1] := NewExp; Buf3[2] := DU;
  DiffPower := MakeListN(InternSymbol('Times'), Buf3, 3);
  Exit;
 End;
 { cas general : u^v * (v' log u + v u'/u) }
 DV := DiffExpr(V, Sy);
 LogArg[0] := U;
 LogU := MakeListN(InternSymbol('Log'), LogArg, 1);
 UMinus1 := PowerOf(U, MakeInt(-1));
 Buf3[0] := V; Buf3[1] := DU; Buf3[2] := UMinus1;
 Buf2a[0] := TimesOf2(DV, LogU);
 Buf2a[1] := MakeListN(InternSymbol('Times'), Buf3, 3);
 DiffPower := TimesOf2(Idx, PlusOfN(Buf2a, 2));
End;

Function DiffStdFunc(Idx, Sy: Integer; Const FnName: String): Integer;
Var U, DU, Inner: Integer;
    Buf1: Array[0..0] Of Integer;
    Buf2: Array[0..1] Of Integer;
    Buf3: Array[0..2] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin DiffStdFunc := MakeInt(0); Exit; End;
 U := GetArg(Idx, 0);
 DU := DiffExpr(U, Sy);
 If FnName = 'Sin' Then Begin
  Buf1[0] := U;
  Inner := MakeListN(InternSymbol('Cos'), Buf1, 1);
  DiffStdFunc := TimesOf2(Inner, DU);
 End
 Else If FnName = 'Cos' Then Begin
  Buf1[0] := U;
  Inner := MakeListN(InternSymbol('Sin'), Buf1, 1);
  Buf3[0] := MakeInt(-1); Buf3[1] := Inner; Buf3[2] := DU;
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf3, 3);
 End
 Else If FnName = 'Tan' Then Begin
  { d/dx Tan(u) = u'/Cos(u)^2 = u' * Cos(u)^(-2) }
  Buf1[0] := U;
  Inner := MakeListN(InternSymbol('Cos'), Buf1, 1);
  Buf2[0] := Inner; Buf2[1] := MakeInt(-2);
  Buf3[0] := DU; Buf3[1] := MakeListN(InternSymbol('Power'), Buf2, 2);
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf3, 2);
 End
 Else If FnName = 'Exp' Then Begin
  DiffStdFunc := TimesOf2(Idx, DU);
 End
 Else If FnName = 'Log' Then Begin
  { 1/u * u' }
  Buf2[0] := DU; Buf2[1] := PowerOf(U, MakeInt(-1));
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf2, 2);
 End
 Else If FnName = 'Sqrt' Then Begin
  { 1/(2 Sqrt(u)) * u' }
  Buf1[0] := U;
  Inner := MakeListN(InternSymbol('Sqrt'), Buf1, 1);
  Buf3[0] := DU;
  Buf3[1] := PowerOf(Inner, MakeInt(-1));
  Buf3[2] := MakeReal(0.5);
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf3, 3);
 End
 Else If FnName = 'ArcSin' Then Begin
  { u'/Sqrt(1-u^2) }
  Buf2[0] := MakeInt(1); Buf2[1] := NegateOf(PowerOf(U, MakeInt(2)));
  Inner := PlusOfN(Buf2, 2);
  Buf1[0] := Inner; Inner := MakeListN(InternSymbol('Sqrt'), Buf1, 1);
  Buf2[0] := DU; Buf2[1] := PowerOf(Inner, MakeInt(-1));
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf2, 2);
 End
 Else If FnName = 'ArcCos' Then Begin
  Buf2[0] := MakeInt(1); Buf2[1] := NegateOf(PowerOf(U, MakeInt(2)));
  Inner := PlusOfN(Buf2, 2);
  Buf1[0] := Inner; Inner := MakeListN(InternSymbol('Sqrt'), Buf1, 1);
  Buf3[0] := MakeInt(-1); Buf3[1] := DU; Buf3[2] := PowerOf(Inner, MakeInt(-1));
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf3, 3);
 End
 Else If FnName = 'ArcTan' Then Begin
  { u' / (1+u^2) }
  Buf2[0] := MakeInt(1); Buf2[1] := PowerOf(U, MakeInt(2));
  Inner := PlusOfN(Buf2, 2);
  Buf2[0] := DU; Buf2[1] := PowerOf(Inner, MakeInt(-1));
  DiffStdFunc := MakeListN(InternSymbol('Times'), Buf2, 2);
 End
 Else Begin
  { fonction inconnue : retour formel D[f[u], x] }
  DiffStdFunc := MakeError('D: fonction non geree '+FnName);
 End;
End;

Function DiffExpr(Expr, Sy: Integer): Integer;
Var H: String;
Begin
 If Expr < 0 Then Begin DiffExpr := MakeInt(0); Exit; End;
 Case ExprNodes[Expr].Kind Of
  ETY_INTEGER, ETY_REAL, ETY_STRING, ETY_BOOL, ETY_NULL:
    DiffExpr := MakeInt(0);
  ETY_SYMBOL: Begin
   If ExprNodes[Expr].IVal = Sy Then DiffExpr := MakeInt(1)
   Else DiffExpr := MakeInt(0);
  End;
  ETY_LIST: Begin
   H := HeadName(Expr);
   If H = 'Plus' Then DiffExpr := DiffPlus(Expr, Sy)
   Else If H = 'Times' Then DiffExpr := DiffTimes(Expr, Sy)
   Else If H = 'Power' Then DiffExpr := DiffPower(Expr, Sy)
   Else If (H='Sin') Or (H='Cos') Or (H='Tan') Or (H='Exp') Or (H='Log')
        Or (H='Sqrt') Or (H='ArcSin') Or (H='ArcCos') Or (H='ArcTan') Then
    DiffExpr := DiffStdFunc(Expr, Sy, H)
   Else Begin
    If Not ContainsSymbol(Expr, Sy) Then DiffExpr := MakeInt(0)
    Else DiffExpr := MakeError('D: forme non geree '+H);
   End;
  End;
  Else DiffExpr := MakeInt(0);
 End;
End;

Function BuiltinD(Idx: Integer): Integer;
Var Expr, VarS: Integer; Sy: Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin
  EvalSetErr('D: 2 args attendus'); BuiltinD := Idx; Exit;
 End;
 Expr := GetArg(Idx, 0);
 VarS := GetArg(Idx, 1);
 If ExprNodes[VarS].Kind <> ETY_SYMBOL Then Begin
  EvalSetErr('D: 2eme arg doit etre un symbole'); BuiltinD := Idx; Exit;
 End;
 Sy := ExprNodes[VarS].IVal;
 BuiltinD := DiffExpr(Expr, Sy);
End;

{ ---- Integration symbolique simple ---- }

Function IntegrateExpr(Expr, Sy: Integer): Integer; Forward;

Function IntegratePlus(Idx, Sy: Integer): Integer;
Var K, N: Integer; Buf: Array[0..63] Of Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 For K := 0 To N - 1 Do Buf[K] := IntegrateExpr(GetArg(Idx, K), Sy);
 IntegratePlus := PlusOfN(Buf, N);
End;

Function IntegrateTimes(Idx, Sy: Integer): Integer;
{ extrait facteurs constants en x }
Var
 N, K, NC, NV: Integer;
 CFact: Array[0..63] Of Integer;
 VFact: Array[0..63] Of Integer;
 VarPart, IntVar: Integer;
 Buf2: Array[0..1] Of Integer;
 Tot: LongInt; Bad: Boolean;

 Procedure Collect(U: Integer);
 { produits imbriques Times[Times[x, x], x] ou Times[Times[3, x], x] :
   facteurs constants dans CFact, x et x^n (n entier) comptes dans Tot }
 Var J: Integer;
 Begin
  If Bad Then Exit;
  If Not ContainsSymbol(U, Sy) Then Begin
   If NC < 64 Then Begin CFact[NC] := U; Inc(NC); End Else Bad := True;
  End
  Else If (ExprNodes[U].Kind = ETY_SYMBOL) And (ExprNodes[U].IVal = Sy) Then Inc(Tot)
  Else If (ExprNodes[U].Kind = ETY_LIST) And (HeadName(U) = 'Times') Then Begin
   For J := 0 To ExprNodes[U].ArgCnt - 1 Do Collect(GetArg(U, J));
  End
  Else If (ExprNodes[U].Kind = ETY_LIST) And (HeadName(U) = 'Power') And
          (ExprNodes[U].ArgCnt = 2) And
          (ExprNodes[GetArg(U, 0)].Kind = ETY_SYMBOL) And
          (ExprNodes[GetArg(U, 0)].IVal = Sy) And
          (ExprNodes[GetArg(U, 1)].Kind = ETY_INTEGER) Then
   Tot := Tot + ExprNodes[GetArg(U, 1)].IVal
  Else Bad := True;
 End;

Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 NC := 0; NV := 0;
 For K := 0 To N - 1 Do Begin
  If ContainsSymbol(GetArg(Idx, K), Sy) Then Begin
   VFact[NV] := GetArg(Idx, K); Inc(NV);
  End
  Else Begin
   CFact[NC] := GetArg(Idx, K); Inc(NC);
  End;
 End;
 If NV = 0 Then Begin
  { tout constant : C*x }
  CFact[NC] := MakeSym(SymbolNames[Sy]);
  IntegrateTimes := TimesOfN(CFact, NC + 1);
  Exit;
 End;
 If NV = 1 Then VarPart := VFact[0]
 Else Begin
  { Correction (OS2-Zero) : l'original rappelait IntegrateExpr sur le meme
    produit Times[x, x] quand aucun facteur n'etait constant, d'ou une
    recursion sans fin (Integrate[x*x, x] figeait le programme). Les
    facteurs x et x^n (n entier) sont regroupes en une puissance de x ;
    un autre produit de facteurs en x n'est pas gere (message d'erreur). }
  Tot := 0; Bad := False;
  For K := 0 To NV - 1 Do Collect(VFact[K]);
  If Bad Then Begin
   IntegrateTimes := MakeError('Integrate: produit de facteurs en x non gere');
   Exit;
  End;
  VarPart := PowerOf(MakeSym(SymbolNames[Sy]), MakeInt(Tot));
 End;
 IntVar := IntegrateExpr(VarPart, Sy);
 If NC = 0 Then Begin IntegrateTimes := IntVar; Exit; End;
 Buf2[0] := TimesOfN(CFact, NC);
 Buf2[1] := IntVar;
 IntegrateTimes := MakeListN(InternSymbol('Times'), Buf2, 2);
End;

Function IntegratePower(Idx, Sy: Integer): Integer;
{ x^n -> x^(n+1)/(n+1)  si n const en x et n<>-1
  x^(-1) -> Log[x] }
Var U, V: Integer; Buf1: Array[0..0] Of Integer;
    Buf3: Array[0..2] Of Integer;
    NewExp: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin IntegratePower := MakeError('Integrate: Power'); Exit; End;
 U := GetArg(Idx, 0); V := GetArg(Idx, 1);
 If (ExprNodes[U].Kind <> ETY_SYMBOL) Or (ExprNodes[U].IVal <> Sy) Then Begin
  IntegratePower := MakeError('Integrate: forme x^n attendue');
  Exit;
 End;
 If ContainsSymbol(V, Sy) Then Begin
  IntegratePower := MakeError('Integrate: exposant depend de x');
  Exit;
 End;
 If IsMinusOneExpr(V) Then Begin
  Buf1[0] := U;
  IntegratePower := MakeListN(InternSymbol('Log'), Buf1, 1);
  Exit;
 End;
 NewExp := PlusOf2(V, MakeInt(1));
 Buf3[0] := PowerOf(U, NewExp);
 Buf3[1] := PowerOf(NewExp, MakeInt(-1));
 IntegratePower := MakeListN(InternSymbol('Times'), Buf3, 2);
End;

Function IntegrateExpr(Expr, Sy: Integer): Integer;
Var H: String;
    Buf1: Array[0..0] Of Integer;
    Buf2: Array[0..1] Of Integer;
    Inner: Integer;
    U: Integer;
Begin
 If Expr < 0 Then Begin IntegrateExpr := MakeInt(0); Exit; End;
 If Not ContainsSymbol(Expr, Sy) Then Begin
  { constante en x : c*x }
  Buf2[0] := Expr; Buf2[1] := MakeSym(SymbolNames[Sy]);
  IntegrateExpr := MakeListN(InternSymbol('Times'), Buf2, 2);
  Exit;
 End;
 Case ExprNodes[Expr].Kind Of
  ETY_SYMBOL: Begin
   If ExprNodes[Expr].IVal = Sy Then Begin
    { x dx -> x^2/2 }
    Buf2[0] := PowerOf(Expr, MakeInt(2));
    Buf2[1] := MakeReal(0.5);
    IntegrateExpr := MakeListN(InternSymbol('Times'), Buf2, 2);
   End
   Else IntegrateExpr := MakeError('Integrate: variable inconnue');
  End;
  ETY_LIST: Begin
   H := HeadName(Expr);
   If H = 'Plus' Then IntegrateExpr := IntegratePlus(Expr, Sy)
   Else If H = 'Times' Then IntegrateExpr := IntegrateTimes(Expr, Sy)
   Else If H = 'Power' Then IntegrateExpr := IntegratePower(Expr, Sy)
   Else If H = 'Sin' Then Begin
    U := GetArg(Expr, 0);
    If (ExprNodes[U].Kind = ETY_SYMBOL) And (ExprNodes[U].IVal = Sy) Then Begin
     Buf1[0] := U;
     Inner := MakeListN(InternSymbol('Cos'), Buf1, 1);
     IntegrateExpr := NegateOf(Inner);
    End
    Else IntegrateExpr := MakeError('Integrate: Sin[non-x] non gere');
   End
   Else If H = 'Cos' Then Begin
    U := GetArg(Expr, 0);
    If (ExprNodes[U].Kind = ETY_SYMBOL) And (ExprNodes[U].IVal = Sy) Then Begin
     Buf1[0] := U;
     IntegrateExpr := MakeListN(InternSymbol('Sin'), Buf1, 1);
    End
    Else IntegrateExpr := MakeError('Integrate: Cos[non-x] non gere');
   End
   Else If H = 'Exp' Then Begin
    U := GetArg(Expr, 0);
    If (ExprNodes[U].Kind = ETY_SYMBOL) And (ExprNodes[U].IVal = Sy) Then
     IntegrateExpr := Expr
    Else IntegrateExpr := MakeError('Integrate: Exp[non-x] non gere');
   End
   Else If H = 'Log' Then Begin
    U := GetArg(Expr, 0);
    If (ExprNodes[U].Kind = ETY_SYMBOL) And (ExprNodes[U].IVal = Sy) Then Begin
     { x Log x - x }
     Buf2[0] := U; Buf2[1] := Expr;
     Inner := MakeListN(InternSymbol('Times'), Buf2, 2);
     Buf2[0] := Inner; Buf2[1] := NegateOf(U);
     IntegrateExpr := MakeListN(InternSymbol('Plus'), Buf2, 2);
    End
    Else IntegrateExpr := MakeError('Integrate: Log[non-x] non gere');
   End
   Else IntegrateExpr := MakeError('Integrate: forme non geree '+H);
  End;
  Else IntegrateExpr := MakeError('Integrate: non gere');
 End;
End;

Function BuiltinIntegrate(Idx: Integer): Integer;
Var Expr, VarSpec: Integer; Sy: Integer;
    LoB, HiB: Integer; LoV, HiV, H, X, Acc: Real;
    OK: Boolean; NSteps, K: Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin
  EvalSetErr('Integrate: 2 args attendus'); BuiltinIntegrate := Idx; Exit;
 End;
 Expr := GetArg(Idx, 0);
 VarSpec := GetArg(Idx, 1);
 If ExprNodes[VarSpec].Kind = ETY_SYMBOL Then Begin
  Sy := ExprNodes[VarSpec].IVal;
  BuiltinIntegrate := IntegrateExpr(Expr, Sy);
  Exit;
 End;
 { Integrale definie : forme List[x,a,b] - Simpson }
 If HeadIs(VarSpec, 'List') And (ExprNodes[VarSpec].ArgCnt = 3) Then Begin
  If ExprNodes[GetArg(VarSpec, 0)].Kind <> ETY_SYMBOL Then Begin
   BuiltinIntegrate := MakeError('Integrate: variable'); Exit;
  End;
  Sy := ExprNodes[GetArg(VarSpec, 0)].IVal;
  LoB := EvalExpr(GetArg(VarSpec, 1));
  HiB := EvalExpr(GetArg(VarSpec, 2));
  If (Not ExprIsNumber(LoB)) Or (Not ExprIsNumber(HiB)) Then Begin
   BuiltinIntegrate := MakeError('Integrate: bornes non numeriques'); Exit;
  End;
  LoV := ExprToReal(LoB); HiV := ExprToReal(HiB);
  NSteps := 200; H := (HiV - LoV) / NSteps;
  Acc := 0;
  For K := 0 To NSteps Do Begin
   X := LoV + K * H;
   If (K = 0) Or (K = NSteps) Then
    Acc := Acc + EvalWithBinding(Expr, Sy, X, OK)
   Else If (K And 1) = 1 Then
    Acc := Acc + 4 * EvalWithBinding(Expr, Sy, X, OK)
   Else
    Acc := Acc + 2 * EvalWithBinding(Expr, Sy, X, OK);
  End;
  BuiltinIntegrate := MakeReal(Acc * H / 3);
  Exit;
 End;
 BuiltinIntegrate := MakeError('Integrate: spec invalide');
End;

{ ---- Simplify (basique) ---- }

Function SimplifyExpr(Idx: Integer): Integer; Forward;

Function SimplifyArgs(Idx: Integer): Integer;
Var K, N: Integer; Buf: Array[0..63] Of Integer;
Begin
 SimplifyArgs := Idx;
 If (Idx < 0) Or (ExprNodes[Idx].Kind <> ETY_LIST) Then Exit;
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 For K := 0 To N - 1 Do Buf[K] := SimplifyExpr(GetArg(Idx, K));
 SimplifyArgs := MakeListN(ExprNodes[Idx].Head, Buf, N);
End;

Function SimplifyPlus(Idx: Integer): Integer;
Var
 K, N, M: Integer;
 NumI: LongInt; NumR: Real; AnyReal: Boolean;
 Rest: Array[0..63] Of Integer;
 A: Integer;
 Final: Array[0..63] Of Integer;
 FinN: Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 NumI := 0; NumR := 0; AnyReal := False; M := 0;
 For K := 0 To N - 1 Do Begin
  A := GetArg(Idx, K);
  If ExprNodes[A].Kind = ETY_INTEGER Then NumI := NumI + ExprNodes[A].IVal
  Else If ExprNodes[A].Kind = ETY_REAL Then Begin
   AnyReal := True; NumR := NumR + ExprNodes[A].RVal;
  End
  Else If HeadIs(A, 'Plus') Then Begin
   For M := 0 To ExprNodes[A].ArgCnt - 1 Do Begin
    Rest[High(Rest)] := GetArg(A, M); { dummy use to avoid warning }
   End;
   { aplatissement simple : on copie }
   M := 0;
   { fallback : on garde A entier }
   Rest[High(Rest)] := A;
  End
  Else Begin
   Rest[M] := A; Inc(M);
  End;
 End;
 FinN := 0;
 If AnyReal Or (NumI <> 0) Then Begin
  If AnyReal Then Final[FinN] := MakeReal(NumR + NumI)
  Else Final[FinN] := MakeInt(NumI);
  Inc(FinN);
 End;
 For K := 0 To M - 1 Do Begin Final[FinN] := Rest[K]; Inc(FinN); End;
 If FinN = 0 Then SimplifyPlus := MakeInt(0)
 Else If FinN = 1 Then SimplifyPlus := Final[0]
 Else SimplifyPlus := MakeListN(InternSymbol('Plus'), Final, FinN);
End;

Function SimplifyTimes(Idx: Integer): Integer;
Var
 K, N, M: Integer;
 NumI: LongInt; NumR: Real; AnyReal: Boolean;
 Rest: Array[0..63] Of Integer;
 A: Integer;
 Final: Array[0..63] Of Integer;
 FinN: Integer;
 IsZero: Boolean;
Begin
 N := ExprNodes[Idx].ArgCnt;
 If N > 64 Then N := 64;
 NumI := 1; NumR := 1; AnyReal := False; M := 0; IsZero := False;
 For K := 0 To N - 1 Do Begin
  A := GetArg(Idx, K);
  If IsZeroExpr(A) Then IsZero := True
  Else If ExprNodes[A].Kind = ETY_INTEGER Then NumI := NumI * ExprNodes[A].IVal
  Else If ExprNodes[A].Kind = ETY_REAL Then Begin
   AnyReal := True; NumR := NumR * ExprNodes[A].RVal;
  End
  Else Begin Rest[M] := A; Inc(M); End;
 End;
 If IsZero Then Begin SimplifyTimes := MakeInt(0); Exit; End;
 FinN := 0;
 If AnyReal Then Begin
  If Abs((NumR * NumI) - 1) > 1E-15 Then Begin
   Final[FinN] := MakeReal(NumR * NumI); Inc(FinN);
  End;
 End
 Else If NumI <> 1 Then Begin
  Final[FinN] := MakeInt(NumI); Inc(FinN);
 End;
 For K := 0 To M - 1 Do Begin Final[FinN] := Rest[K]; Inc(FinN); End;
 If FinN = 0 Then SimplifyTimes := MakeInt(1)
 Else If FinN = 1 Then SimplifyTimes := Final[0]
 Else SimplifyTimes := MakeListN(InternSymbol('Times'), Final, FinN);
End;

Function SimplifyPower(Idx: Integer): Integer;
Var U, V: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin SimplifyPower := Idx; Exit; End;
 U := GetArg(Idx, 0); V := GetArg(Idx, 1);
 If IsZeroExpr(V) Then Begin SimplifyPower := MakeInt(1); Exit; End;
 If IsOneExpr(V) Then Begin SimplifyPower := U; Exit; End;
 If IsZeroExpr(U) Then Begin SimplifyPower := MakeInt(0); Exit; End;
 If IsOneExpr(U) Then Begin SimplifyPower := MakeInt(1); Exit; End;
 SimplifyPower := Idx;
End;

Function SimplifyExpr(Idx: Integer): Integer;
Var H: String; R: Integer;
Begin
 If Idx < 0 Then Begin SimplifyExpr := Idx; Exit; End;
 If ExprNodes[Idx].Kind <> ETY_LIST Then Begin SimplifyExpr := Idx; Exit; End;
 R := SimplifyArgs(Idx);
 H := HeadName(R);
 If H = 'Plus' Then SimplifyExpr := SimplifyPlus(R)
 Else If H = 'Times' Then SimplifyExpr := SimplifyTimes(R)
 Else If H = 'Power' Then SimplifyExpr := SimplifyPower(R)
 Else SimplifyExpr := R;
End;

Function BuiltinSimplify(Idx: Integer): Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinSimplify := Idx; Exit; End;
 BuiltinSimplify := SimplifyExpr(GetArg(Idx, 0));
End;

{ ---- Expand (distribution Plus dans Times) ---- }

Function ExpandExpr(Idx: Integer): Integer; Forward;

Function ExpandTimes(Idx: Integer): Integer;
{ Distribue tous les Plus dans une multiplication.
  (a+b)*c -> a*c + b*c ; recursif sur factors }
Var
 Acc: Array[0..63] Of Integer;
 AccN: Integer;
 Tmp: Array[0..63] Of Integer;
 TmpN: Integer;
 K, J, M, F: Integer;
 N: Integer;
 Factor: Integer;
 IsPlus: Boolean;
 Mult: Array[0..1] Of Integer;
Begin
 N := ExprNodes[Idx].ArgCnt;
 { Initialise Acc avec [1] }
 Acc[0] := MakeInt(1); AccN := 1;
 For K := 0 To N - 1 Do Begin
  Factor := ExpandExpr(GetArg(Idx, K));
  IsPlus := HeadIs(Factor, 'Plus');
  TmpN := 0;
  If IsPlus Then Begin
   M := ExprNodes[Factor].ArgCnt;
   For J := 0 To AccN - 1 Do
    For F := 0 To M - 1 Do Begin
     If TmpN >= 64 Then Begin ExpandTimes := MakeError('Expand: trop de termes'); Exit; End;
     Mult[0] := Acc[J]; Mult[1] := GetArg(Factor, F);
     Tmp[TmpN] := MakeListN(InternSymbol('Times'), Mult, 2);
     Inc(TmpN);
    End;
  End
  Else Begin
   For J := 0 To AccN - 1 Do Begin
    If TmpN >= 64 Then Begin ExpandTimes := MakeError('Expand: trop de termes'); Exit; End;
    Mult[0] := Acc[J]; Mult[1] := Factor;
    Tmp[TmpN] := MakeListN(InternSymbol('Times'), Mult, 2);
    Inc(TmpN);
   End;
  End;
  For J := 0 To TmpN - 1 Do Acc[J] := Tmp[J];
  AccN := TmpN;
 End;
 If AccN = 1 Then ExpandTimes := SimplifyExpr(Acc[0])
 Else ExpandTimes := SimplifyExpr(PlusOfN(Acc, AccN));
End;

Function ExpandPower(Idx: Integer): Integer;
{ (a+b)^n entier positif -> developpe par mul successive }
Var U, V, Res, K: Integer; N: LongInt;
    Buf: Array[0..1] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin ExpandPower := Idx; Exit; End;
 U := GetArg(Idx, 0); V := GetArg(Idx, 1);
 If (ExprNodes[V].Kind = ETY_INTEGER) And HeadIs(U, 'Plus') And (ExprNodes[V].IVal > 0)
    And (ExprNodes[V].IVal <= 8) Then Begin
  N := ExprNodes[V].IVal;
  Res := ExpandExpr(U);
  For K := 2 To N Do Begin
   Buf[0] := Res; Buf[1] := ExpandExpr(U);
   Res := ExpandTimes(MakeListN(InternSymbol('Times'), Buf, 2));
  End;
  ExpandPower := Res;
  Exit;
 End;
 ExpandPower := Idx;
End;

Function ExpandExpr(Idx: Integer): Integer;
Var H: String; R: Integer;
Begin
 If (Idx < 0) Or (ExprNodes[Idx].Kind <> ETY_LIST) Then Begin
  ExpandExpr := Idx; Exit;
 End;
 R := SimplifyArgs(Idx);
 H := HeadName(R);
 If H = 'Times' Then ExpandExpr := ExpandTimes(R)
 Else If H = 'Power' Then ExpandExpr := ExpandPower(R)
 Else ExpandExpr := SimplifyExpr(R);
End;

Function BuiltinExpand(Idx: Integer): Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinExpand := Idx; Exit; End;
 BuiltinExpand := ExpandExpr(GetArg(Idx, 0));
End;

{ ---- Solve lineaire : Solve[a*x + b == c, x] ---- }

Function CollectLinear(Expr, Sy: Integer; Var A, B: Real): Boolean;
{ Extrait coefficient A de x et constante B : Expr ~ A*x + B }
Var K, N: Integer; H: String; Sub, U, V: Integer;
    SubA, SubB, Mult: Real; OK: Boolean; R: Boolean;
Begin
 R := False; A := 0; B := 0;
 If Expr < 0 Then Begin CollectLinear := False; Exit; End;
 If Not ContainsSymbol(Expr, Sy) Then Begin
  If ExprIsNumber(Expr) Then Begin
   B := ExprToReal(Expr); CollectLinear := True; Exit;
  End;
  CollectLinear := False; Exit;
 End;
 Case ExprNodes[Expr].Kind Of
  ETY_SYMBOL: Begin
   If ExprNodes[Expr].IVal = Sy Then Begin A := 1; B := 0; R := True; End;
  End;
  ETY_LIST: Begin
   H := HeadName(Expr);
   If H = 'Plus' Then Begin
    R := True;
    For K := 0 To ExprNodes[Expr].ArgCnt - 1 Do Begin
     Sub := GetArg(Expr, K);
     OK := CollectLinear(Sub, Sy, SubA, SubB);
     If Not OK Then R := False
     Else Begin A := A + SubA; B := B + SubB; End;
    End;
   End
   Else If H = 'Times' Then Begin
    { isole le facteur dependant de Sy (lineaire seulement) }
    N := ExprNodes[Expr].ArgCnt;
    Mult := 1; V := -1;
    R := True;
    For K := 0 To N - 1 Do Begin
     U := GetArg(Expr, K);
     If ContainsSymbol(U, Sy) Then Begin
      If V >= 0 Then R := False  { 2 facteurs en x -> non lineaire }
      Else V := U;
     End
     Else If ExprIsNumber(U) Then Mult := Mult * ExprToReal(U)
     Else R := False;
    End;
    If R And (V >= 0) Then Begin
     OK := CollectLinear(V, Sy, SubA, SubB);
     If Not OK Then R := False
     Else Begin A := Mult * SubA; B := Mult * SubB; End;
    End;
   End;
  End;
 End;
 CollectLinear := R;
End;

Function BuiltinSolve(Idx: Integer): Integer;
Var Eqn, VarS: Integer; Sy: Integer;
    L, R: Integer; A, B: Real;
    OKa, OKb: Boolean;
    Coef, Const_: Real;
    Rule, RuleList: Integer;
    Buf2: Array[0..1] Of Integer;
    Buf1: Array[0..0] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin
  EvalSetErr('Solve: 2 args attendus'); BuiltinSolve := Idx; Exit;
 End;
 Eqn := GetArg(Idx, 0);
 VarS := GetArg(Idx, 1);
 If ExprNodes[VarS].Kind <> ETY_SYMBOL Then Begin
  BuiltinSolve := MakeError('Solve: variable attendue'); Exit;
 End;
 Sy := ExprNodes[VarS].IVal;
 If Not HeadIs(Eqn, 'Equal') Or (ExprNodes[Eqn].ArgCnt <> 2) Then Begin
  BuiltinSolve := MakeError('Solve: equation == attendue'); Exit;
 End;
 L := GetArg(Eqn, 0); R := GetArg(Eqn, 1);
 OKa := CollectLinear(L, Sy, A, B);
 OKb := CollectLinear(R, Sy, Coef, Const_);
 If (Not OKa) Or (Not OKb) Then Begin
  BuiltinSolve := MakeError('Solve: equation non lineaire ou non geree'); Exit;
 End;
 { (A-Coef)*x + (B-Const_) = 0  => x = (Const_-B)/(A-Coef) }
 A := A - Coef; B := B - Const_;
 If Abs(A) < 1E-15 Then Begin
  If Abs(B) < 1E-15 Then BuiltinSolve := MakeError('Solve: identite (toutes solutions)')
  Else BuiltinSolve := MakeListN(InternSymbol('List'), Buf2, 0);
  Exit;
 End;
 Buf2[0] := MakeSym(SymbolNames[Sy]);
 Buf2[1] := MakeReal(-B/A);
 Rule := MakeListN(InternSymbol('Rule'), Buf2, 2);
 Buf1[0] := Rule;
 RuleList := MakeListN(InternSymbol('List'), Buf1, 1);
 Buf1[0] := RuleList;
 BuiltinSolve := MakeListN(InternSymbol('List'), Buf1, 1);
End;

{ ---- Builtins arithmetiques supplementaires ---- }

Function BuiltinFactorial(Idx: Integer): Integer;
Var A: Integer; N: LongInt; K: LongInt; R: LongInt;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinFactorial := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinFactorial := Idx; Exit; End;
 N := ExprNodes[A].IVal;
 If N < 0 Then Begin BuiltinFactorial := MakeError('Factorial: n<0'); Exit; End;
 If N > 12 Then Begin BuiltinFactorial := MakeError('Factorial: overflow'); Exit; End;
 R := 1; For K := 2 To N Do R := R * K;
 BuiltinFactorial := MakeInt(R);
End;

Function GCDL(A, B: LongInt): LongInt;
Var T: LongInt;
Begin
 A := Abs(A); B := Abs(B);
 While B <> 0 Do Begin T := A Mod B; A := B; B := T; End;
 GCDL := A;
End;

Function BuiltinGCD(Idx: Integer): Integer;
Var K: Integer; G: LongInt; A: Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinGCD := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinGCD := Idx; Exit; End;
 G := ExprNodes[A].IVal;
 For K := 1 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  A := GetArg(Idx, K);
  If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinGCD := Idx; Exit; End;
  G := GCDL(G, ExprNodes[A].IVal);
 End;
 BuiltinGCD := MakeInt(G);
End;

Function BuiltinLCM(Idx: Integer): Integer;
Var K: Integer; L: LongInt; A: Integer; AV: LongInt;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinLCM := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinLCM := Idx; Exit; End;
 L := ExprNodes[A].IVal;
 For K := 1 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  A := GetArg(Idx, K);
  If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinLCM := Idx; Exit; End;
  AV := ExprNodes[A].IVal;
  If (L = 0) Or (AV = 0) Then L := 0
  Else L := Abs(L * AV) Div GCDL(L, AV);
 End;
 BuiltinLCM := MakeInt(L);
End;

Function BuiltinMod(Idx: Integer): Integer;
Var A, B: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinMod := Idx; Exit; End;
 A := GetArg(Idx, 0); B := GetArg(Idx, 1);
 If (ExprNodes[A].Kind = ETY_INTEGER) And (ExprNodes[B].Kind = ETY_INTEGER)
    And (ExprNodes[B].IVal <> 0) Then
  BuiltinMod := MakeInt(ExprNodes[A].IVal Mod ExprNodes[B].IVal)
 Else BuiltinMod := Idx;
End;

Function BuiltinQuotient(Idx: Integer): Integer;
Var A, B: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinQuotient := Idx; Exit; End;
 A := GetArg(Idx, 0); B := GetArg(Idx, 1);
 If (ExprNodes[A].Kind = ETY_INTEGER) And (ExprNodes[B].Kind = ETY_INTEGER)
    And (ExprNodes[B].IVal <> 0) Then
  BuiltinQuotient := MakeInt(ExprNodes[A].IVal Div ExprNodes[B].IVal)
 Else BuiltinQuotient := Idx;
End;

Function BuiltinMinMax(Idx: Integer; WantMax: Boolean): Integer;
Var K: Integer; A: Integer; Best: Real; BestI: Integer; AnyR: Boolean; AV: Real;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinMinMax := Idx; Exit; End;
 AnyR := False; BestI := GetArg(Idx, 0);
 If Not ExprIsNumber(BestI) Then Begin BuiltinMinMax := Idx; Exit; End;
 Best := ExprToReal(BestI);
 If ExprNodes[BestI].Kind = ETY_REAL Then AnyR := True;
 For K := 1 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  A := GetArg(Idx, K);
  If Not ExprIsNumber(A) Then Begin BuiltinMinMax := Idx; Exit; End;
  AV := ExprToReal(A);
  If ExprNodes[A].Kind = ETY_REAL Then AnyR := True;
  If WantMax Then Begin
   If AV > Best Then Begin Best := AV; BestI := A; End;
  End
  Else
   If AV < Best Then Begin Best := AV; BestI := A; End;
 End;
 BuiltinMinMax := BestI;
End;

Function BuiltinNot(Idx: Integer): Integer;
Var A: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinNot := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind = ETY_BOOL Then
  BuiltinNot := MakeBool(ExprNodes[A].IVal = 0)
 Else BuiltinNot := Idx;
End;

{ ---- Listes / structure ---- }

Function BuiltinHead(Idx: Integer): Integer;
Var A: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinHead := Idx; Exit; End;
 A := GetArg(Idx, 0);
 Case ExprNodes[A].Kind Of
  ETY_INTEGER: BuiltinHead := MakeSym('Integer');
  ETY_REAL:    BuiltinHead := MakeSym('Real');
  ETY_STRING:  BuiltinHead := MakeSym('String');
  ETY_SYMBOL:  BuiltinHead := MakeSym('Symbol');
  ETY_BOOL:    BuiltinHead := MakeSym('Symbol');
  ETY_LIST:    BuiltinHead := MakeSym(HeadName(A));
  Else BuiltinHead := MakeSym('Null');
 End;
End;

Function BuiltinAppend(Idx: Integer): Integer;
Var L, X: Integer; N, K: Integer;
    Buf: Array[0..63] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinAppend := Idx; Exit; End;
 L := GetArg(Idx, 0); X := GetArg(Idx, 1);
 If ExprNodes[L].Kind <> ETY_LIST Then Begin BuiltinAppend := Idx; Exit; End;
 N := ExprNodes[L].ArgCnt;
 If N > 63 Then N := 63;
 For K := 0 To N - 1 Do Buf[K] := GetArg(L, K);
 Buf[N] := X;
 BuiltinAppend := MakeListN(ExprNodes[L].Head, Buf, N + 1);
End;

Function BuiltinPrepend(Idx: Integer): Integer;
Var L, X: Integer; N, K: Integer;
    Buf: Array[0..63] Of Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinPrepend := Idx; Exit; End;
 L := GetArg(Idx, 0); X := GetArg(Idx, 1);
 If ExprNodes[L].Kind <> ETY_LIST Then Begin BuiltinPrepend := Idx; Exit; End;
 N := ExprNodes[L].ArgCnt;
 If N > 63 Then N := 63;
 Buf[0] := X;
 For K := 0 To N - 1 Do Buf[K + 1] := GetArg(L, K);
 BuiltinPrepend := MakeListN(ExprNodes[L].Head, Buf, N + 1);
End;

Function BuiltinPart(Idx: Integer): Integer;
Var L, NIdx: Integer; N: LongInt;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinPart := Idx; Exit; End;
 L := GetArg(Idx, 0); NIdx := GetArg(Idx, 1);
 If ExprNodes[NIdx].Kind <> ETY_INTEGER Then Begin BuiltinPart := Idx; Exit; End;
 If ExprNodes[L].Kind <> ETY_LIST Then Begin BuiltinPart := Idx; Exit; End;
 N := ExprNodes[NIdx].IVal;
 If N < 0 Then N := ExprNodes[L].ArgCnt + N + 1;
 If (N < 1) Or (N > ExprNodes[L].ArgCnt) Then Begin
  BuiltinPart := MakeError('Part: index hors limites'); Exit;
 End;
 BuiltinPart := GetArg(L, N - 1);
End;

Function BuiltinMap(Idx: Integer): Integer;
Var F, L: Integer; N, K: Integer;
    Buf: Array[0..63] Of Integer;
    OneArg: Array[0..0] Of Integer;
    HeadF: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinMap := Idx; Exit; End;
 F := GetArg(Idx, 0); L := GetArg(Idx, 1);
 If ExprNodes[L].Kind <> ETY_LIST Then Begin BuiltinMap := Idx; Exit; End;
 If ExprNodes[F].Kind = ETY_SYMBOL Then HeadF := ExprNodes[F].IVal
 Else Begin BuiltinMap := MakeError('Map: f doit etre un symbole'); Exit; End;
 N := ExprNodes[L].ArgCnt;
 If N > 64 Then N := 64;
 For K := 0 To N - 1 Do Begin
  OneArg[0] := GetArg(L, K);
  Buf[K] := EvalExpr(MakeListN(HeadF, OneArg, 1));
 End;
 BuiltinMap := MakeListN(ExprNodes[L].Head, Buf, N);
End;

Function BuiltinApply(Idx: Integer): Integer;
Var F, L: Integer; N, K: Integer;
    Buf: Array[0..63] Of Integer;
    HeadF: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin BuiltinApply := Idx; Exit; End;
 F := GetArg(Idx, 0); L := GetArg(Idx, 1);
 If (ExprNodes[L].Kind <> ETY_LIST) Or (ExprNodes[F].Kind <> ETY_SYMBOL) Then Begin
  BuiltinApply := Idx; Exit;
 End;
 HeadF := ExprNodes[F].IVal;
 N := ExprNodes[L].ArgCnt;
 If N > 64 Then N := 64;
 For K := 0 To N - 1 Do Buf[K] := GetArg(L, K);
 BuiltinApply := EvalExpr(MakeListN(HeadF, Buf, N));
End;

{ ---- Tables/sommes (formes speciales) ---- }

Function BuiltinTable(Idx: Integer): Integer;
(* Table[expr, List[i,a,b]] ou Table[expr, List[i,a,b,step]] *)
Var
 Expr, Spec, IvarE: Integer;
 Sy: Integer;
 OK: Boolean;
 LoE, HiE, StE: Integer;
 LoB, HiB, St: Real;
 Cnt: Integer;
 Buf: Array[0..255] Of Integer;
 Old, V: Integer;
 X: Real;
 NSteps, K: Integer;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin
  BuiltinTable := MakeError('Table: 2 args attendus'); Exit;
 End;
 Expr := GetArg(Idx, 0);
 Spec := GetArg(Idx, 1);
 If (Not HeadIs(Spec, 'List')) Or (ExprNodes[Spec].ArgCnt < 3) Then Begin
  BuiltinTable := MakeError('Table: spec {i,a,b} attendue'); Exit;
 End;
 IvarE := GetArg(Spec, 0);
 If ExprNodes[IvarE].Kind <> ETY_SYMBOL Then Begin
  BuiltinTable := MakeError('Table: variable attendue'); Exit;
 End;
 Sy := ExprNodes[IvarE].IVal;
 LoE := EvalExpr(GetArg(Spec, 1));
 HiE := EvalExpr(GetArg(Spec, 2));
 If ExprNodes[Spec].ArgCnt >= 4 Then StE := EvalExpr(GetArg(Spec, 3))
 Else StE := MakeInt(1);
 If (Not ExprIsNumber(LoE)) Or (Not ExprIsNumber(HiE)) Or (Not ExprIsNumber(StE)) Then Begin
  BuiltinTable := MakeError('Table: bornes non numeriques'); Exit;
 End;
 LoB := ExprToReal(LoE); HiB := ExprToReal(HiE); St := ExprToReal(StE);
 If St = 0 Then St := 1;
 NSteps := Trunc((HiB - LoB)/St) + 1;
 If NSteps < 0 Then NSteps := 0;
 If NSteps > 256 Then NSteps := 256;
 Old := SymbolValues[Sy];
 Cnt := 0;
 For K := 0 To NSteps - 1 Do Begin
  X := LoB + K * St;
  If (St > 0) And (X > HiB + 1E-9) Then Break;
  If (St < 0) And (X < HiB - 1E-9) Then Break;
  If (ExprNodes[LoE].Kind=ETY_INTEGER) And (ExprNodes[HiE].Kind=ETY_INTEGER)
     And (ExprNodes[StE].Kind=ETY_INTEGER) Then
   SymbolValues[Sy] := MakeInt(Round(X))
  Else SymbolValues[Sy] := MakeReal(X);
  V := EvalExpr(Expr);
  Buf[Cnt] := V; Inc(Cnt);
 End;
 SymbolValues[Sy] := Old;
 OK := True; If Not OK Then ;
 BuiltinTable := MakeListN(InternSymbol('List'), Buf, Cnt);
End;

Function BuiltinSumProd(Idx: Integer; IsProd: Boolean): Integer;
Var
 Expr, Spec, IvarE: Integer;
 Sy: Integer;
 LoE, HiE: Integer;
 LoB, HiB: LongInt;
 Old, V: Integer;
 SumI: LongInt; SumR: Real; AnyR: Boolean;
 K: LongInt;
Begin
 If ExprNodes[Idx].ArgCnt <> 2 Then Begin
  BuiltinSumProd := MakeError('Sum/Product: 2 args'); Exit;
 End;
 Expr := GetArg(Idx, 0);
 Spec := GetArg(Idx, 1);
 If (Not HeadIs(Spec, 'List')) Or (ExprNodes[Spec].ArgCnt < 3) Then Begin
  BuiltinSumProd := MakeError('Sum/Product: spec'); Exit;
 End;
 IvarE := GetArg(Spec, 0);
 If ExprNodes[IvarE].Kind <> ETY_SYMBOL Then Begin
  BuiltinSumProd := MakeError('Sum/Product: variable'); Exit;
 End;
 Sy := ExprNodes[IvarE].IVal;
 LoE := EvalExpr(GetArg(Spec, 1));
 HiE := EvalExpr(GetArg(Spec, 2));
 If (ExprNodes[LoE].Kind <> ETY_INTEGER) Or (ExprNodes[HiE].Kind <> ETY_INTEGER) Then Begin
  BuiltinSumProd := MakeError('Sum/Product: bornes entieres requises'); Exit;
 End;
 LoB := ExprNodes[LoE].IVal; HiB := ExprNodes[HiE].IVal;
 Old := SymbolValues[Sy];
 If IsProd Then Begin SumI := 1; SumR := 1; End Else Begin SumI := 0; SumR := 0; End;
 AnyR := False;
 K := LoB;
 While K <= HiB Do Begin
  SymbolValues[Sy] := MakeInt(K);
  V := EvalExpr(Expr);
  If ExprNodes[V].Kind = ETY_INTEGER Then Begin
   If IsProd Then SumI := SumI * ExprNodes[V].IVal
   Else SumI := SumI + ExprNodes[V].IVal;
  End
  Else If ExprNodes[V].Kind = ETY_REAL Then Begin
   AnyR := True;
   If IsProd Then SumR := SumR * ExprNodes[V].RVal
   Else SumR := SumR + ExprNodes[V].RVal;
  End
  Else Begin
   SymbolValues[Sy] := Old;
   BuiltinSumProd := MakeError('Sum/Product: terme non numerique');
   Exit;
  End;
  Inc(K);
 End;
 SymbolValues[Sy] := Old;
 If AnyR Then Begin
  If IsProd Then BuiltinSumProd := MakeReal(SumR * SumI)
  Else BuiltinSumProd := MakeReal(SumR + SumI);
 End
 Else BuiltinSumProd := MakeInt(SumI);
End;

Function BuiltinIf(Idx: Integer): Integer;
Var Cond, Tb, Fb, V: Integer;
Begin
 If ExprNodes[Idx].ArgCnt < 2 Then Begin BuiltinIf := Idx; Exit; End;
 Cond := EvalExpr(GetArg(Idx, 0));
 Tb := GetArg(Idx, 1);
 If ExprNodes[Idx].ArgCnt >= 3 Then Fb := GetArg(Idx, 2) Else Fb := MakeSym('Null');
 If (ExprNodes[Cond].Kind = ETY_BOOL) And (ExprNodes[Cond].IVal <> 0) Then
  V := EvalExpr(Tb)
 Else If (ExprNodes[Cond].Kind = ETY_BOOL) And (ExprNodes[Cond].IVal = 0) Then
  V := EvalExpr(Fb)
 Else V := Idx;
 BuiltinIf := V;
End;

Function BuiltinAndOr(Idx: Integer; IsOr: Boolean): Integer;
Var K: Integer; V: Integer;
Begin
 For K := 0 To ExprNodes[Idx].ArgCnt - 1 Do Begin
  V := EvalExpr(GetArg(Idx, K));
  If ExprNodes[V].Kind <> ETY_BOOL Then Begin BuiltinAndOr := Idx; Exit; End;
  If IsOr And (ExprNodes[V].IVal <> 0) Then Begin BuiltinAndOr := MakeBool(True); Exit; End;
  If (Not IsOr) And (ExprNodes[V].IVal = 0) Then Begin BuiltinAndOr := MakeBool(False); Exit; End;
 End;
 BuiltinAndOr := MakeBool(Not IsOr);
End;

Function BuiltinUnaryExtra(Idx: Integer; Op: Byte): Integer;
{ 1=ArcSin 2=ArcCos 3=ArcTan 4=Sinh 5=Cosh 6=Tanh 7=Log10 8=Log2 }
Var A: Integer; V, R: Real;
Begin
 If ExprNodes[Idx].ArgCnt < 1 Then Begin BuiltinUnaryExtra := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If Not ExprIsNumber(A) Then Begin BuiltinUnaryExtra := Idx; Exit; End;
 V := ExprToReal(A); R := 0;
 Case Op Of
  1: If Abs(V) <= 1 Then R := ArcTan(V/Sqrt(1-V*V+1E-30))
     Else Begin BuiltinUnaryExtra := MakeError('ArcSin: domaine'); Exit; End;
  2: If Abs(V) <= 1 Then R := PI_VAL/2 - ArcTan(V/Sqrt(1-V*V+1E-30))
     Else Begin BuiltinUnaryExtra := MakeError('ArcCos: domaine'); Exit; End;
  3: R := ArcTan(V);
  4: R := (Exp(V) - Exp(-V))/2;
  5: R := (Exp(V) + Exp(-V))/2;
  6: R := (Exp(V) - Exp(-V))/(Exp(V) + Exp(-V));
  7: If V > 0 Then R := Ln(V)/Ln(10)
     Else Begin BuiltinUnaryExtra := MakeError('Log10: domaine'); Exit; End;
  8: If V > 0 Then R := Ln(V)/Ln(2)
     Else Begin BuiltinUnaryExtra := MakeError('Log2: domaine'); Exit; End;
 End;
 BuiltinUnaryExtra := MakeReal(R);
End;

Function BuiltinPrimeQ(Idx: Integer): Integer;
Var A: Integer; N, K: LongInt; OK: Boolean;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinPrimeQ := Idx; Exit; End;
 A := GetArg(Idx, 0);
 If ExprNodes[A].Kind <> ETY_INTEGER Then Begin BuiltinPrimeQ := Idx; Exit; End;
 N := ExprNodes[A].IVal;
 If N < 2 Then Begin BuiltinPrimeQ := MakeBool(False); Exit; End;
 OK := True; K := 2;
 While K * K <= N Do Begin
  If N Mod K = 0 Then Begin OK := False; Break; End;
  Inc(K);
  { OS2-Zero : longue boucle (K * K deborde pres de 2^31) : PM garde
    la main et le calcul peut etre abandonne }
  If (K And $FFFF) = 0 Then Begin
   PollEval;
   If AbortReq Then Begin EvalSetErr('Evaluation abandonnee'); Break; End;
  End;
 End;
 BuiltinPrimeQ := MakeBool(OK);
End;

Function BuiltinNumQ(Idx: Integer; Want: Byte): Integer;
{ 1=IntegerQ 2=NumberQ }
Var A: Integer; R: Boolean;
Begin
 If ExprNodes[Idx].ArgCnt <> 1 Then Begin BuiltinNumQ := MakeBool(False); Exit; End;
 A := GetArg(Idx, 0); R := False;
 Case Want Of
  1: R := ExprNodes[A].Kind = ETY_INTEGER;
  2: R := (ExprNodes[A].Kind = ETY_INTEGER) Or (ExprNodes[A].Kind = ETY_REAL);
 End;
 BuiltinNumQ := MakeBool(R);
End;

{ Evaluation d'un Plus/Times deja partiellement numerique : combine ints+reals }
Function EvalListBuiltin(Idx: Integer): Integer;
Var H: String;
Begin
 H := HeadName(Idx);
 If H = 'Plus' Then EvalListBuiltin := BuiltinPlus(Idx)
 Else If H = 'Times' Then EvalListBuiltin := BuiltinTimes(Idx)
 Else If H = 'Power' Then EvalListBuiltin := BuiltinPower(Idx)
 Else If H = 'Abs' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 1)
 Else If H = 'Sin' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 2)
 Else If H = 'Cos' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 3)
 Else If H = 'Tan' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 4)
 Else If H = 'Exp' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 5)
 Else If H = 'Log' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 6)
 Else If (H = 'Sqrt') Then EvalListBuiltin := BuiltinUnaryReal(Idx, 7)
 Else If H = 'Floor' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 8)
 Else If H = 'Ceiling' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 9)
 Else If H = 'Round' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 10)
 Else If H = 'N' Then EvalListBuiltin := BuiltinUnaryReal(Idx, 11)
 Else If H = 'Length' Then EvalListBuiltin := BuiltinLength(Idx)
 Else If H = 'First' Then EvalListBuiltin := BuiltinFirst(Idx)
 Else If H = 'Last' Then EvalListBuiltin := BuiltinLast(Idx)
 Else If H = 'Range' Then EvalListBuiltin := BuiltinRange(Idx)
 Else If H = 'Equal' Then EvalListBuiltin := BuiltinCompare(Idx, 1)
 Else If H = 'Unequal' Then EvalListBuiltin := BuiltinCompare(Idx, 2)
 Else If H = 'Less' Then EvalListBuiltin := BuiltinCompare(Idx, 3)
 Else If H = 'Greater' Then EvalListBuiltin := BuiltinCompare(Idx, 4)
 Else If H = 'LessEqual' Then EvalListBuiltin := BuiltinCompare(Idx, 5)
 Else If H = 'GreaterEqual' Then EvalListBuiltin := BuiltinCompare(Idx, 6)
 { Phase 2 }
 Else If H = 'Simplify' Then EvalListBuiltin := BuiltinSimplify(Idx)
 Else If H = 'Expand' Then EvalListBuiltin := BuiltinExpand(Idx)
 Else If H = 'Factorial' Then EvalListBuiltin := BuiltinFactorial(Idx)
 Else If H = 'GCD' Then EvalListBuiltin := BuiltinGCD(Idx)
 Else If H = 'LCM' Then EvalListBuiltin := BuiltinLCM(Idx)
 Else If H = 'Mod' Then EvalListBuiltin := BuiltinMod(Idx)
 Else If H = 'Quotient' Then EvalListBuiltin := BuiltinQuotient(Idx)
 Else If H = 'Min' Then EvalListBuiltin := BuiltinMinMax(Idx, False)
 Else If H = 'Max' Then EvalListBuiltin := BuiltinMinMax(Idx, True)
 Else If H = 'Not' Then EvalListBuiltin := BuiltinNot(Idx)
 Else If H = 'Head' Then EvalListBuiltin := BuiltinHead(Idx)
 Else If H = 'Append' Then EvalListBuiltin := BuiltinAppend(Idx)
 Else If H = 'Prepend' Then EvalListBuiltin := BuiltinPrepend(Idx)
 Else If H = 'Part' Then EvalListBuiltin := BuiltinPart(Idx)
 Else If H = 'Map' Then EvalListBuiltin := BuiltinMap(Idx)
 Else If H = 'Apply' Then EvalListBuiltin := BuiltinApply(Idx)
 Else If H = 'ArcSin' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 1)
 Else If H = 'ArcCos' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 2)
 Else If H = 'ArcTan' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 3)
 Else If H = 'Sinh' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 4)
 Else If H = 'Cosh' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 5)
 Else If H = 'Tanh' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 6)
 Else If H = 'Log10' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 7)
 Else If H = 'Log2' Then EvalListBuiltin := BuiltinUnaryExtra(Idx, 8)
 Else If H = 'PrimeQ' Then EvalListBuiltin := BuiltinPrimeQ(Idx)
 Else If H = 'IntegerQ' Then EvalListBuiltin := BuiltinNumQ(Idx, 1)
 Else If H = 'NumberQ' Then EvalListBuiltin := BuiltinNumQ(Idx, 2)
 Else EvalListBuiltin := Idx;
End;

Function EvalExpr(Idx: Integer): Integer;
Var
 H: String;
 Sy, V: Integer;
 EvaluatedArgs: Integer;
Begin
 EvalExpr := Idx;
 If Idx < 0 Then Exit;
 If EvalErrFlag Then Exit;
 { OS2-Zero : PM reprend la main toutes les 100 ms ; abandon possible }
 Inc(PollCnt);
 If (PollCnt And 255) = 0 Then PollEval;
 If AbortReq Then Begin EvalSetErr('Evaluation abandonnee'); Exit; End;
 Inc(EvalDepth);
 If EvalDepth > 200 Then Begin
  EvalSetErr('Profondeur de recursion depassee');
  Dec(EvalDepth); Exit;
 End;
 Case ExprNodes[Idx].Kind Of
  ETY_INTEGER, ETY_REAL, ETY_STRING, ETY_BOOL, ETY_NULL, ETY_ERROR: ;
  ETY_SYMBOL: Begin
   Sy := ExprNodes[Idx].IVal;
   If SymbolNames[Sy] = 'Pi' Then EvalExpr := MakeReal(PI_VAL)
   Else If SymbolNames[Sy] = 'E' Then EvalExpr := MakeReal(E_VAL)
   Else If SymbolNames[Sy] = 'True' Then EvalExpr := MakeBool(True)
   Else If SymbolNames[Sy] = 'False' Then EvalExpr := MakeBool(False)
   Else If SymbolValues[Sy] >= 0 Then EvalExpr := EvalExpr(SymbolValues[Sy]);
  End;
  ETY_LIST: Begin
   H := HeadName(Idx);
   { Formes speciales (n'evaluent pas leurs args) }
   If H = 'Set' Then EvalExpr := BuiltinSet(Idx, False)
   Else If H = 'SetDelayed' Then EvalExpr := BuiltinSet(Idx, True)
   Else If H = 'Plot' Then EvalExpr := BuiltinPlot(Idx)
   Else If H = 'ListPlot' Then EvalExpr := BuiltinListPlot(Idx)
   Else If H = 'ParametricPlot' Then EvalExpr := BuiltinParametricPlot(Idx)
   Else If H = 'Plot3D' Then EvalExpr := BuiltinPlot3D(Idx)
   Else If H = 'ContourPlot' Then EvalExpr := BuiltinContourPlot(Idx)
   Else If H = 'Hold' Then EvalExpr := Idx
   Else If H = 'D' Then EvalExpr := BuiltinD(Idx)
   Else If H = 'Integrate' Then EvalExpr := BuiltinIntegrate(Idx)
   Else If H = 'Solve' Then EvalExpr := BuiltinSolve(Idx)
   Else If H = 'Table' Then EvalExpr := BuiltinTable(Idx)
   Else If H = 'Sum' Then EvalExpr := BuiltinSumProd(Idx, False)
   Else If H = 'Product' Then EvalExpr := BuiltinSumProd(Idx, True)
   Else If H = 'If' Then EvalExpr := BuiltinIf(Idx)
   Else If H = 'And' Then EvalExpr := BuiltinAndOr(Idx, False)
   Else If H = 'Or' Then EvalExpr := BuiltinAndOr(Idx, True)
   Else If H = 'Rule' Then EvalExpr := Idx
   Else If H = 'RuleDelayed' Then EvalExpr := Idx
   Else If H = 'Pattern' Then EvalExpr := Idx
   Else If H = 'Blank' Then EvalExpr := Idx
   Else If H = 'ReplaceAll' Then Begin
    EvaluatedArgs := EvalExpr(GetArg(Idx, 0));
    Sy := GetArg(Idx, 1); { rules, non evaluees }
    V := MakeList2(InternSymbol('ReplaceAll'), EvaluatedArgs, Sy);
    EvalExpr := BuiltinReplaceAll(V);
   End
   Else If H = 'ReplaceRepeated' Then Begin
    EvaluatedArgs := EvalExpr(GetArg(Idx, 0));
    Sy := GetArg(Idx, 1);
    V := MakeList2(InternSymbol('ReplaceRepeated'), EvaluatedArgs, Sy);
    EvalExpr := BuiltinReplaceRepeated(V);
   End
   Else Begin
    EvaluatedArgs := EvalArgs(Idx);
    V := EvalListBuiltin(EvaluatedArgs);
    EvalExpr := V;
   End;
  End;
 End;
 Dec(EvalDepth);
End;

Function EvalAndCatch(Idx: Integer): Integer;
Begin
 EvalErrFlag := False; EvalErrMsg := ''; EvalDepth := 0;
 EvalAndCatch := EvalExpr(Idx);
 If EvalErrFlag Then EvalAndCatch := MakeError(EvalErrMsg);
End;

{ Substitution simple pour Plot : evalue expr avec un Symbol=Real }
Function EvalWithBinding(Expr, SymIdx: Integer; Value: Real;
                         Var OK: Boolean): Real;
Var Old, Tmp, R: Integer;
Begin
 EvalWithBinding := 0; OK := False;
 If (SymIdx < 0) Or (SymIdx >= SymbolCount) Then Exit;
 Old := SymbolValues[SymIdx];
 SymbolValues[SymIdx] := MakeReal(Value);
 EvalErrFlag := False; EvalDepth := 0;
 Tmp := EvalExpr(Expr);
 R := Tmp;
 SymbolValues[SymIdx] := Old;
 If (R >= 0) And ExprIsNumber(R) And (Not EvalErrFlag) Then Begin
  EvalWithBinding := ExprToReal(R); OK := True;
 End;
End;

{ Substitution a 2 variables pour Plot3D/ContourPlot/ParametricPlot 2D }
Function EvalWithBinding2(Expr, Sym1, Sym2: Integer; V1, V2: Real;
                          Var OK: Boolean): Real;
Var Old1, Old2, Tmp: Integer;
Begin
 EvalWithBinding2 := 0; OK := False;
 If (Sym1 < 0) Or (Sym2 < 0) Then Exit;
 Old1 := SymbolValues[Sym1]; Old2 := SymbolValues[Sym2];
 SymbolValues[Sym1] := MakeReal(V1);
 SymbolValues[Sym2] := MakeReal(V2);
 EvalErrFlag := False; EvalDepth := 0;
 Tmp := EvalExpr(Expr);
 SymbolValues[Sym1] := Old1; SymbolValues[Sym2] := Old2;
 If (Tmp >= 0) And ExprIsNumber(Tmp) And (Not EvalErrFlag) Then Begin
  EvalWithBinding2 := ExprToReal(Tmp); OK := True;
 End;
End;

{ --------------------------------------------------------------------- }
{ Notebook : cellules                                                   }
{ --------------------------------------------------------------------- }

Procedure NB_Init;
Var I: Integer;
Begin
 NB^.CellCount := 0;
 NB^.Current := -1;
 NB^.CursorLine := 0;
 NB^.CursorCol := 0;
 NB^.ScrollY := 0;
 NB^.FileName := '';
 NB^.Modified := False;
 NB^.NextInNo := 1;
 For I := 0 To MAX_CELLS - 1 Do Begin
  NB^.Cells[I].Kind := CELLT_INPUT;
  NB^.Cells[I].LineCount := 0;
  NB^.Cells[I].InNo := 0;
  NB^.Cells[I].OutNo := 0;
  NB^.Cells[I].Selected := False;
 End;
End;

Function NB_AddCell(K: Byte): Integer;
Var I: Integer;
Begin
 If NB^.CellCount >= MAX_CELLS Then Begin NB_AddCell := -1; Exit; End;
 I := NB^.CellCount;
 NB^.Cells[I].Kind := K;
 NB^.Cells[I].LineCount := 1;
 NB^.Cells[I].Lines[0] := '';
 NB^.Cells[I].InNo := 0;
 NB^.Cells[I].OutNo := 0;
 NB^.Cells[I].Selected := False;
 NB^.Cells[I].HasPlot := False;
 NB^.Cells[I].PlotExpr := -1;
 Inc(NB^.CellCount);
 NB^.Current := I;
 NB^.CursorLine := 0;
 NB^.CursorCol := 0;
 NB_AddCell := I;
End;

Procedure NB_SetLine(CellIdx, LineIdx: Integer; Const S: String);
Begin
 If (CellIdx < 0) Or (CellIdx >= NB^.CellCount) Then Exit;
 If (LineIdx < 0) Or (LineIdx >= MAX_CELL_LINES) Then Exit;
 NB^.Cells[CellIdx].Lines[LineIdx] := S;
 If LineIdx >= NB^.Cells[CellIdx].LineCount Then
  NB^.Cells[CellIdx].LineCount := LineIdx + 1;
End;

Function NB_CellText(CellIdx: Integer): String;
Var S: String; I: Integer;
Begin
 S := '';
 For I := 0 To NB^.Cells[CellIdx].LineCount - 1 Do Begin
  If I > 0 Then S := S + ' ';
  S := S + NB^.Cells[CellIdx].Lines[I];
 End;
 NB_CellText := S;
End;

Function ExtensionOf(Const FN: String): String;
Var I: Integer; S: String;
Begin
 S := UpStr(FN);
 For I := Length(S) DownTo 1 Do Begin
  If S[I] = '.' Then Begin
   ExtensionOf := Copy(S, I, Length(S) - I + 1); Exit;
  End;
  If (S[I] = '\') Or (S[I] = '/') Then Break;
 End;
 ExtensionOf := '';
End;

{ ===================================================================== }
{ Phase 4 : I/O binaire (.MX, .CDF, .WXF)                                }
{ ===================================================================== }

Var
 BFile: File;
 BErr : Boolean;

Procedure BWBuf(Const P; N: Integer);
Var Written: LongInt;
Begin
 If BErr Or (N <= 0) Then Exit;
 BlockWrite(BFile, P, N, Written);
 If Written <> N Then BErr := True;
End;

Procedure BWByte(B: Byte); Begin BWBuf(B, 1); End;
Procedure BWWord(W: Word); Begin BWBuf(W, 2); End;
Procedure BWLong(L: LongInt); Begin BWBuf(L, 4); End;
Procedure BWReal(R: Real);
Var D: Double;
Begin D := R; BWBuf(D, 8); End;

Procedure BWShortStr(Const S: String);
Var L: Byte;
Begin
 L := Length(S);
 BWByte(L);
 If L > 0 Then BWBuf(S[1], L);
End;

Procedure BWLongStr(Const S: String);
Var L: Word;
Begin
 L := Length(S);
 BWWord(L);
 If L > 0 Then BWBuf(S[1], L);
End;

Function BREof: Boolean;
Begin BREof := Eof(BFile); End;

Procedure BRBuf(Var P; N: Integer);
Var Got: LongInt;
Begin
 If BErr Or (N <= 0) Then Exit;
 BlockRead(BFile, P, N, Got);
 If Got <> N Then BErr := True;
End;

Function BRByte: Byte;
Var B: Byte; Got: LongInt;
Begin
 BRByte := 0;
 If BErr Then Exit;
 BlockRead(BFile, B, 1, Got);
 If Got <> 1 Then Begin BErr := True; Exit; End;
 BRByte := B;
End;

Function BRWord: Word;
Var W: Word;
Begin W := 0; BRBuf(W, 2); BRWord := W; End;

Function BRLong: LongInt;
Var L: LongInt;
Begin L := 0; BRBuf(L, 4); BRLong := L; End;

Function BRReal: Real;
Var D: Double;
Begin D := 0; BRBuf(D, 8); BRReal := D; End;

Function BRShortStr: String;
Var L: Byte; S: String;
Begin
 BRShortStr := '';
 L := BRByte; If BErr Then Exit;
 S[0] := Char(L);
 If L > 0 Then BRBuf(S[1], L);
 BRShortStr := S;
End;

Function BRLongStr: String;
Var L: Word; S: String; LB: Byte; Tmp: Byte;
Begin
 BRLongStr := '';
 L := BRWord; If BErr Then Exit;
 If L > 255 Then LB := 255 Else LB := L;
 S[0] := Char(LB);
 If LB > 0 Then BRBuf(S[1], LB);
 { skip overflow bytes }
 While (L > 255) And (Not BErr) Do Begin
  Tmp := BRByte;
  If Tmp = 0 Then ; { unused }
  Dec(L);
 End;
 BRLongStr := S;
End;

{ ---- Serialisation native d'expressions (.MX, .CDF) ---- }

Procedure WriteExprBin(Idx: Integer);
Var K, I: Integer;
Begin
 If BErr Then Exit;
 If Idx < 0 Then Begin BWByte(255); Exit; End;
 BWByte(ExprNodes[Idx].Kind);
 Case ExprNodes[Idx].Kind Of
  ETY_INTEGER: BWLong(ExprNodes[Idx].IVal);
  ETY_REAL   : BWReal(ExprNodes[Idx].RVal);
  ETY_STRING : BWLongStr(StringPool[ExprNodes[Idx].SIdx]);
  ETY_SYMBOL : BWShortStr(SymbolNames[ExprNodes[Idx].IVal]);
  ETY_BOOL   : BWByte(Byte(ExprNodes[Idx].IVal And 1));
  ETY_NULL   : ;
  ETY_ERROR  : BWLongStr(StringPool[ExprNodes[Idx].SIdx]);
  ETY_LIST   : Begin
   { OS2-Zero : la tete est un numero de symbole, pas un noeud (la version
     d'origine ecrivait le noeud de meme numero : contenu faux, et boucle
     sans fin quand ce noeud est l'expression elle-meme) ; ReadExprBin
     attend un symbole }
   BWByte(ETY_SYMBOL); BWShortStr(SymbolNames[ExprNodes[Idx].Head]);
   K := ExprNodes[Idx].ArgCnt;
   BWWord(K);
   For I := 0 To K - 1 Do
    WriteExprBin(ExprArgs[ExprNodes[Idx].ArgPtr + I]);
  End;
 End;
End;

Function ReadExprBin: Integer;
Var K: Byte;
    I, N, H, R: Integer;
    Buf: Array[0..63] Of Integer;
    L: LongInt;
    Rv: Real;
    S: String;
Begin
 ReadExprBin := -1;
 If BErr Then Exit;
 K := BRByte; If BErr Then Exit;
 If K = 255 Then Begin ReadExprBin := -1; Exit; End;
 Case K Of
  ETY_INTEGER: Begin L := BRLong; ReadExprBin := MakeInt(L); End;
  ETY_REAL   : Begin Rv := BRReal; ReadExprBin := MakeReal(Rv); End;
  ETY_STRING : Begin S := BRLongStr; ReadExprBin := MakeStr(S); End;
  ETY_SYMBOL : Begin S := BRShortStr; ReadExprBin := MakeSym(S); End;
  ETY_BOOL   : Begin K := BRByte; ReadExprBin := MakeBool(K <> 0); End;
  ETY_NULL   : ReadExprBin := NewNode;
  ETY_ERROR  : Begin S := BRLongStr; ReadExprBin := MakeError(S); End;
  ETY_LIST   : Begin
   H := ReadExprBin;
   N := BRWord;
   If N > 64 Then N := 64;
   For I := 0 To N - 1 Do Buf[I] := ReadExprBin;
   If (H >= 0) And (ExprNodes[H].Kind = ETY_SYMBOL) Then
    R := MakeListN(ExprNodes[H].IVal, Buf, N)
   Else R := MakeListN(InternSymbol('List'), Buf, N);
   ReadExprBin := R;
  End;
 Else
  BErr := True;
 End;
End;

(* Conteneur MIX1 / MCDF :
   magic[4] version:W cellcount:W
   pour chaque cellule :
     kind:B inno:W outno:W lineCount:W
     pour chaque ligne : LongStr
     hasPlot:B
     si hasPlot : WriteExprBin(PlotExpr)
*)
Function SaveMXContainer(Const FN: String; CDFMode: Boolean): Boolean;
Var I, L: Integer;
    Magic: Array[0..3] Of Char;
    HasPlot: Byte;
Begin
 SaveMXContainer := False;
 BErr := False;
 {$I-}
 Assign(BFile, FN); Rewrite(BFile, 1);
 If IOResult <> 0 Then Exit;
 If CDFMode Then Begin Magic[0]:='M'; Magic[1]:='C'; Magic[2]:='D'; Magic[3]:='F' End
 Else Begin Magic[0]:='M'; Magic[1]:='I'; Magic[2]:='X'; Magic[3]:='1' End;
 BWBuf(Magic, 4);
 BWWord(1); { version }
 BWWord(NB^.CellCount);
 For I := 0 To NB^.CellCount - 1 Do Begin
  BWByte(NB^.Cells[I].Kind);
  BWWord(NB^.Cells[I].InNo);
  BWWord(NB^.Cells[I].OutNo);
  BWWord(NB^.Cells[I].LineCount);
  For L := 0 To NB^.Cells[I].LineCount - 1 Do
   BWLongStr(NB^.Cells[I].Lines[L]);
  If NB^.Cells[I].PlotExpr >= 0 Then HasPlot := 1 Else HasPlot := 0;
  BWByte(HasPlot);
  If HasPlot = 1 Then WriteExprBin(NB^.Cells[I].PlotExpr);
 End;
 Close(BFile);
 If IOResult <> 0 Then Exit;
 SaveMXContainer := Not BErr;
 {$I+}
End;

Function LoadMXContainer(Const FN: String): Boolean;
Var I, L, NCells, NLines, C: Integer;
    Magic: Array[0..3] Of Char;
    Kind, HasPlot: Byte;
    Ver: Word;
    Line: String;
    IsCDF: Boolean;
Begin
 LoadMXContainer := False;
 BErr := False;
 {$I-}
 Assign(BFile, FN); Reset(BFile, 1);
 If IOResult <> 0 Then Exit;
 BRBuf(Magic, 4); If BErr Then Begin Close(BFile); Exit; End;
 IsCDF := (Magic[0]='M') And (Magic[1]='C') And (Magic[2]='D') And (Magic[3]='F');
 If (Not IsCDF) And
    Not ((Magic[0]='M') And (Magic[1]='I') And (Magic[2]='X') And (Magic[3]='1'))
 Then Begin Close(BFile); Exit; End;
 Ver := BRWord;
 If Ver <> 1 Then Begin Close(BFile); Exit; End;
 NCells := BRWord;
 NB_Init;
 For I := 0 To NCells - 1 Do Begin
  Kind := BRByte;
  C := NB_AddCell(Kind);
  NB^.Cells[C].InNo  := BRWord;
  NB^.Cells[C].OutNo := BRWord;
  NLines := BRWord;
  If NLines > MAX_CELL_LINES Then NLines := MAX_CELL_LINES;
  For L := 0 To NLines - 1 Do Begin
   Line := BRLongStr;
   NB_SetLine(C, L, Line);
  End;
  HasPlot := BRByte;
  { OS2-Zero : HasPlot aussi (sinon .NBP n'enregistre plus le graphique) }
  If HasPlot = 1 Then Begin
   NB^.Cells[C].PlotExpr := ReadExprBin; NB^.Cells[C].HasPlot := True;
  End;
  If BErr Then Break;
 End;
 Close(BFile);
 If BErr Then Exit;
 NB^.FileName := FN;
 NB^.Modified := False;
 LoadMXContainer := True;
 {$I+}
End;

{ ---- WXF (Wolfram Exchange Format) ---- }

Procedure WXFVarInt(N: LongInt);
Var B: Byte;
    M: LongInt;
Begin
 M := N;
 Repeat
  B := Byte(M And $7F);
  M := M Shr 7;
  If M <> 0 Then B := B Or $80;
  BWByte(B);
 Until M = 0;
End;

Function ReadWXFVarInt: LongInt;
Var B: Byte;
    R: LongInt;
    Sh: Integer;
Begin
 R := 0; Sh := 0;
 Repeat
  B := BRByte;
  If BErr Then Begin ReadWXFVarInt := 0; Exit; End;
  R := R Or (LongInt(B And $7F) Shl Sh);
  Sh := Sh + 7;
 Until (B And $80) = 0;
 ReadWXFVarInt := R;
End;

Procedure WriteWXFExpr(Idx: Integer);
(* Ecriture d'une expression au format WXF *)
Var
 K, N, I: Integer;
 L: LongInt;
 R: Real;
 D: Double;
 S: String;
 Bytes: Array[0..3] Of Byte;
Begin
 If BErr Or (Idx < 0) Then Begin
  BWByte(Ord('s')); WXFVarInt(4);
  Bytes[0]:=$4E; Bytes[1]:=$75; Bytes[2]:=$6C; Bytes[3]:=$6C; { 'Null' }
  BWBuf(Bytes, 4); Exit;
 End;
 Case ExprNodes[Idx].Kind Of
  ETY_INTEGER: Begin
   L := ExprNodes[Idx].IVal;
   If (L >= -128) And (L <= 127) Then Begin
    BWByte(Ord('C')); BWByte(Byte(L And $FF));
   End
   Else If (L >= -32768) And (L <= 32767) Then Begin
    BWByte(Ord('j')); BWWord(Word(L And $FFFF));
   End
   Else Begin
    BWByte(Ord('i')); BWLong(L);
   End;
  End;
  ETY_REAL: Begin
   BWByte(Ord('r')); R := ExprNodes[Idx].RVal; D := R; BWBuf(D, 8);
  End;
  ETY_STRING: Begin
   S := StringPool[ExprNodes[Idx].SIdx];
   BWByte(Ord('S')); WXFVarInt(Length(S));
   If Length(S) > 0 Then BWBuf(S[1], Length(S));
  End;
  ETY_SYMBOL: Begin
   S := SymbolNames[ExprNodes[Idx].IVal];
   BWByte(Ord('s')); WXFVarInt(Length(S));
   If Length(S) > 0 Then BWBuf(S[1], Length(S));
  End;
  ETY_BOOL: Begin
   If ExprNodes[Idx].IVal <> 0 Then S := 'True' Else S := 'False';
   BWByte(Ord('s')); WXFVarInt(Length(S)); BWBuf(S[1], Length(S));
  End;
  ETY_NULL: Begin
   S := 'Null';
   BWByte(Ord('s')); WXFVarInt(Length(S)); BWBuf(S[1], Length(S));
  End;
  ETY_ERROR: Begin
   S := '$Failed';
   BWByte(Ord('s')); WXFVarInt(Length(S)); BWBuf(S[1], Length(S));
  End;
  ETY_LIST: Begin
   N := ExprNodes[Idx].ArgCnt;
   BWByte(Ord('f')); WXFVarInt(N);
   { OS2-Zero : tete = numero de symbole (voir WriteExprBin) }
   S := SymbolNames[ExprNodes[Idx].Head];
   BWByte(Ord('s')); WXFVarInt(Length(S));
   If Length(S) > 0 Then BWBuf(S[1], Length(S));
   For I := 0 To N - 1 Do
    WriteWXFExpr(ExprArgs[ExprNodes[Idx].ArgPtr + I]);
   K := 0; { unused }
   If K <> 0 Then ;
  End;
 End;
End;

Function ReadWXFExpr: Integer;
Var
 Tag: Byte;
 L, N, I, H, R: Integer;
 V: LongInt;
 Rv: Real;
 D: Double;
 S: String;
 LB: LongInt;
 Buf: Array[0..63] Of Integer;
Begin
 ReadWXFExpr := -1;
 If BErr Then Exit;
 Tag := BRByte; If BErr Then Exit;
 Case Chr(Tag) Of
  'C': Begin
   Tag := BRByte;
   If Tag >= 128 Then V := LongInt(Tag) - 256 Else V := Tag;
   ReadWXFExpr := MakeInt(V);
  End;
  'j': Begin
   L := BRWord;
   If L >= 32768 Then V := LongInt(L) - 65536 Else V := L;
   ReadWXFExpr := MakeInt(V);
  End;
  'i': Begin V := BRLong; ReadWXFExpr := MakeInt(V); End;
  'L': Begin
   BRBuf(D, 8); ReadWXFExpr := MakeInt(Trunc(D));
  End;
  'r': Begin BRBuf(D, 8); Rv := D; ReadWXFExpr := MakeReal(Rv); End;
  'S': Begin
   LB := ReadWXFVarInt;
   If LB > 255 Then LB := 255;
   S[0] := Char(Byte(LB));
   If LB > 0 Then BRBuf(S[1], LB);
   ReadWXFExpr := MakeStr(S);
  End;
  's': Begin
   LB := ReadWXFVarInt;
   If LB > 64 Then LB := 64;
   S[0] := Char(Byte(LB));
   If LB > 0 Then BRBuf(S[1], LB);
   ReadWXFExpr := MakeSym(S);
  End;
  'f': Begin
   N := ReadWXFVarInt;
   If N > 64 Then N := 64;
   H := ReadWXFExpr;
   For I := 0 To N - 1 Do Buf[I] := ReadWXFExpr;
   If (H >= 0) And (ExprNodes[H].Kind = ETY_SYMBOL) Then
    R := MakeListN(ExprNodes[H].IVal, Buf, N)
   Else R := MakeListN(InternSymbol('List'), Buf, N);
   ReadWXFExpr := R;
  End;
 Else
  BErr := True;
 End;
End;

Function SaveWXFFile(Const FN: String): Boolean;
Var
 I, N: Integer;
 Buf: Array[0..255] Of Integer;
 Expr, ListExpr: Integer;
 Header: Array[0..1] Of Char;
Begin
 SaveWXFFile := False;
 { Parse chaque cellule Input vers une expression, emballe en List }
 N := 0;
 For I := 0 To NB^.CellCount - 1 Do
  If (NB^.Cells[I].Kind = CELLT_INPUT) And (N < 256) Then Begin
   Expr := ParseTopLevel(NB_CellText(I));
   If Not ParseErrFlag Then Begin
    Buf[N] := Expr; Inc(N);
   End;
  End;
 ListExpr := MakeListN(InternSymbol('List'), Buf, N);
 BErr := False;
 {$I-}
 Assign(BFile, FN); Rewrite(BFile, 1);
 If IOResult <> 0 Then Exit;
 Header[0] := '8'; Header[1] := ':';
 BWBuf(Header, 2);
 WriteWXFExpr(ListExpr);
 Close(BFile);
 If IOResult <> 0 Then Exit;
 SaveWXFFile := Not BErr;
 {$I+}
End;

Function LoadWXFFile(Const FN: String): Boolean;
Var
 Header: Array[0..1] Of Char;
 Root, I, K, C: Integer;
 Txt: String;
Begin
 LoadWXFFile := False;
 BErr := False;
 {$I-}
 Assign(BFile, FN); Reset(BFile, 1);
 If IOResult <> 0 Then Exit;
 BRBuf(Header, 2);
 If BErr Or (Header[0] <> '8') Or (Header[1] <> ':') Then Begin
  Close(BFile); Exit;
 End;
 Root := ReadWXFExpr;
 Close(BFile);
 If BErr Or (Root < 0) Then Exit;
 NB_Init;
 If (ExprNodes[Root].Kind = ETY_LIST) And (HeadName(Root) = 'List') Then Begin
  K := ExprNodes[Root].ArgCnt;
  For I := 0 To K - 1 Do Begin
   C := NB_AddCell(CELLT_INPUT);
   Txt := ExprToStr(GetArg(Root, I));
   NB_SetLine(C, 0, Txt);
  End;
 End
 Else Begin
  C := NB_AddCell(CELLT_INPUT);
  Txt := ExprToStr(Root);
  NB_SetLine(C, 0, Txt);
 End;
 NB^.FileName := FN;
 NB^.Modified := False;
 LoadWXFFile := True;
 {$I+}
End;


{ ===================================================================== }
{ Phase 5 - NBP (Notebook Player archive) + WDX (symbol dump)           }
{ ===================================================================== }

Function SaveNBPFile(Const FN: String): Boolean;
Var Magic: Array[0..3] Of Char;
    I, J, NLines, K: Integer;
    Txt: String;
    HasPlot: Byte;
    Today: String;
Begin
 SaveNBPFile := False;
 BErr := False;
 Assign(BFile, FN);
 {$I-} Rewrite(BFile, 1); {$I+}
 If IOResult <> 0 Then Exit;
 Magic[0]:='N'; Magic[1]:='B'; Magic[2]:='P'; Magic[3]:='1';
 BWBuf(Magic, 4);
 BWWord(1); { version }
 { Metadata : Title, Author, Date (LongStr Word-prefixed) }
 If NB^.FileName <> '' Then BWLongStr(NB^.FileName) Else BWLongStr('Untitled');
 BWLongStr('Mathix User');
 Today := '2026-05-19';
 BWLongStr(Today);
 { Embedded cells (mirror MX layout) }
 BWWord(NB^.CellCount);
 For I := 0 To NB^.CellCount - 1 Do Begin
  BWByte(NB^.Cells[I].Kind);
  BWWord(NB^.Cells[I].InNo);
  BWWord(NB^.Cells[I].OutNo);
  NLines := NB^.Cells[I].LineCount;
  If NLines > MAX_CELL_LINES Then NLines := MAX_CELL_LINES;
  BWWord(NLines);
  For J := 0 To NLines - 1 Do Begin
   Txt := NB^.Cells[I].Lines[J];
   BWLongStr(Txt);
  End;
  If NB^.Cells[I].HasPlot Then HasPlot := 1 Else HasPlot := 0;
  BWByte(HasPlot);
  If HasPlot = 1 Then Begin
   K := NB^.Cells[I].PlotExpr;
   WriteExprBin(K);
  End;
 End;
 Close(BFile);
 SaveNBPFile := Not BErr;
End;

Function LoadNBPFile(Const FN: String): Boolean;
Var Magic: Array[0..3] Of Char;
    Ver, CellCnt, NLines: Word;
    Title, Author, DateS, Txt: String;
    I, J, C, K: Integer;
    Kind: Byte;
    InNo, OutNo: Word;
    HasPlot: Byte;
Begin
 LoadNBPFile := False;
 BErr := False;
 Assign(BFile, FN);
 {$I-} Reset(BFile, 1); {$I+}
 If IOResult <> 0 Then Exit;
 BRBuf(Magic, 4); If BErr Then Begin Close(BFile); Exit; End;
 If (Magic[0]<>'N') Or (Magic[1]<>'B') Or (Magic[2]<>'P') Or (Magic[3]<>'1') Then Begin
  Close(BFile); Exit;
 End;
 Ver := BRWord;
 If Ver <> 1 Then Begin Close(BFile); Exit; End;
 Title := BRLongStr;
 Author := BRLongStr;
 DateS := BRLongStr;
 { unused-but-read: Title/Author/DateS could be displayed }
 If (Length(Title) = 0) And (Length(Author) = 0) And (Length(DateS) = 0) Then ;
 CellCnt := BRWord;
 NB_Init;
 For I := 0 To Integer(CellCnt) - 1 Do Begin
  Kind := BRByte;
  InNo := BRWord;
  OutNo := BRWord;
  NLines := BRWord;
  If NLines > MAX_CELL_LINES Then NLines := MAX_CELL_LINES;
  C := NB_AddCell(Kind);
  If C < 0 Then Begin Close(BFile); Exit; End;
  NB^.Cells[C].InNo := InNo;
  NB^.Cells[C].OutNo := OutNo;
  For J := 0 To Integer(NLines) - 1 Do Begin
   Txt := BRLongStr;
   NB_SetLine(C, J, Txt);
  End;
  HasPlot := BRByte;
  If HasPlot = 1 Then Begin
   K := ReadExprBin;
   NB^.Cells[C].HasPlot := True;
   NB^.Cells[C].PlotExpr := K;
  End Else Begin
   NB^.Cells[C].HasPlot := False;
   NB^.Cells[C].PlotExpr := -1;
  End;
  If BErr Then Begin Close(BFile); Exit; End;
 End;
 Close(BFile);
 NB^.FileName := FN;
 NB^.Modified := False;
 LoadNBPFile := True;
End;

Function SaveWDXFile(Const FN: String): Boolean;
Var Magic: Array[0..3] Of Char;
    I, Cnt, V: Integer;
Begin
 SaveWDXFile := False;
 BErr := False;
 Assign(BFile, FN);
 {$I-} Rewrite(BFile, 1); {$I+}
 If IOResult <> 0 Then Exit;
 Magic[0]:='W'; Magic[1]:='D'; Magic[2]:='X'; Magic[3]:='1';
 BWBuf(Magic, 4);
 BWWord(1); { version }
 { Count only symbols with a definition }
 Cnt := 0;
 For I := 0 To SymbolCount - 1 Do
  If SymbolValues[I] >= 0 Then Inc(Cnt);
 BWWord(Cnt);
 For I := 0 To SymbolCount - 1 Do Begin
  V := SymbolValues[I];
  If V >= 0 Then Begin
   BWShortStr(SymbolNames[I]);
   WriteExprBin(V);
  End;
 End;
 Close(BFile);
 SaveWDXFile := Not BErr;
End;

Function LoadWDXFile(Const FN: String): Boolean;
Var Magic: Array[0..3] Of Char;
    Ver, Cnt: Word;
    I, K, Sy: Integer;
    Name: String;
Begin
 LoadWDXFile := False;
 BErr := False;
 Assign(BFile, FN);
 {$I-} Reset(BFile, 1); {$I+}
 If IOResult <> 0 Then Exit;
 BRBuf(Magic, 4); If BErr Then Begin Close(BFile); Exit; End;
 If (Magic[0]<>'W') Or (Magic[1]<>'D') Or (Magic[2]<>'X') Or (Magic[3]<>'1') Then Begin
  Close(BFile); Exit;
 End;
 Ver := BRWord;
 If Ver <> 1 Then Begin Close(BFile); Exit; End;
 Cnt := BRWord;
 For I := 0 To Integer(Cnt) - 1 Do Begin
  Name := BRShortStr;
  K := ReadExprBin;
  If BErr Then Begin Close(BFile); Exit; End;
  If (Length(Name) > 0) And (K >= 0) Then Begin
   Sy := InternSymbol(Name);
   If Sy >= 0 Then SymbolValues[Sy] := K;
  End;
 End;
 Close(BFile);
 LoadWDXFile := True;
End;


Function SaveNotebook(Const FN: String): Boolean;
Var
 F: Text;
 I, L: Integer;
 Ext: String;
Begin
 SaveNotebook := False;
 Ext := ExtensionOf(FN);
 { Formats binaires Phase 4 }
 If Ext = '.MX' Then Begin
  If SaveMXContainer(FN, False) Then Begin
   NB^.FileName := FN; NB^.Modified := False; SaveNotebook := True;
  End;
  Exit;
 End;
 If Ext = '.CDF' Then Begin
  If SaveMXContainer(FN, True) Then Begin
   NB^.FileName := FN; NB^.Modified := False; SaveNotebook := True;
  End;
  Exit;
 End;
 If Ext = '.WXF' Then Begin
  If SaveWXFFile(FN) Then Begin
   NB^.FileName := FN; NB^.Modified := False; SaveNotebook := True;
  End;
  Exit;
 End;
 If Ext = '.NBP' Then Begin
  If SaveNBPFile(FN) Then Begin
   NB^.FileName := FN; NB^.Modified := False; SaveNotebook := True;
  End;
  Exit;
 End;
 If Ext = '.WDX' Then Begin
  SaveNotebook := SaveWDXFile(FN);
  Exit;
 End;
 {$I-}
 Assign(F, FN); Rewrite(F);
 If IOResult <> 0 Then Exit;
 If (Ext = '.NB') Or (Ext = '') Then Begin
  WriteLn(F, '(* Mathix Notebook - format texte simplifie *)');
  WriteLn(F, 'Notebook[{');
  For I := 0 To NB^.CellCount - 1 Do Begin
   Case NB^.Cells[I].Kind Of
    CELLT_INPUT:    Write(F, 'Cell[BoxData[');
    CELLT_OUTPUT:   Write(F, 'Cell[BoxData[');
    CELLT_TEXT:     Write(F, 'Cell[TextData[');
    CELLT_MESSAGE:  Write(F, 'Cell[MessageData[');
   Else Write(F, 'Cell[BoxData[');
   End;
   Write(F, '"');
   For L := 0 To NB^.Cells[I].LineCount - 1 Do Begin
    If L > 0 Then Write(F, '\n');
    Write(F, NB^.Cells[I].Lines[L]);
   End;
   Write(F, '"], "');
   Case NB^.Cells[I].Kind Of
    CELLT_INPUT:    Write(F, 'Input');
    CELLT_OUTPUT:   Write(F, 'Output');
    CELLT_TEXT:     Write(F, 'Text');
    CELLT_MESSAGE:  Write(F, 'Message');
   Else Write(F, 'Input');
   End;
   WriteLn(F, '"]');
   If I < NB^.CellCount - 1 Then WriteLn(F, ',');
  End;
  WriteLn(F, '}]');
 End
 Else If (Ext = '.M') Or (Ext = '.WL') Then Begin
  { Format script Wolfram Language : on emet uniquement les cellules Input }
  WriteLn(F, '(* Mathix script Wolfram Language *)');
  For I := 0 To NB^.CellCount - 1 Do Begin
   If NB^.Cells[I].Kind = CELLT_INPUT Then Begin
    For L := 0 To NB^.Cells[I].LineCount - 1 Do
     WriteLn(F, NB^.Cells[I].Lines[L]);
    WriteLn(F, ';');
   End;
  End;
 End
 Else If Ext = '.WXF' Then Begin
  { WXF texte : pseudo-format }
  WriteLn(F, '(* WXF text approximation - non standard *)');
  For I := 0 To NB^.CellCount - 1 Do Begin
   If NB^.Cells[I].Kind = CELLT_INPUT Then
    WriteLn(F, '!ToWXF[', NB_CellText(I), ']');
  End;
 End
 Else Begin
  Close(F); SaveNotebook := False;
  EvalErrFlag := True;
  EvalErrMsg := 'Format de sortie non supporte: '+Ext;
  Exit;
 End;
 Close(F);
 If IOResult <> 0 Then Exit;
 NB^.FileName := FN;
 NB^.Modified := False;
 SaveNotebook := True;
 {$I+}
End;

Function LoadNotebook(Const FN: String): Boolean;
Var
 F: Text;
 Line: String;
 Ext: String;
 C: Integer;
Begin
 LoadNotebook := False;
 Ext := ExtensionOf(FN);
 If Ext = '.MX' Then Begin LoadNotebook := LoadMXContainer(FN); Exit; End;
 If Ext = '.CDF' Then Begin LoadNotebook := LoadMXContainer(FN); Exit; End;
 If Ext = '.WXF' Then Begin LoadNotebook := LoadWXFFile(FN); Exit; End;
 If Ext = '.NBP' Then Begin LoadNotebook := LoadNBPFile(FN); Exit; End;
 If Ext = '.WDX' Then Begin LoadNotebook := LoadWDXFile(FN); Exit; End;
 {$I-}
 Assign(F, FN); Reset(F);
 If IOResult <> 0 Then Exit;
 NB_Init;
 If (Ext = '.M') Or (Ext = '.WL') Then Begin
  While Not Eof(F) Do Begin
   ReadLn(F, Line);
   Line := TrimStr(Line);
   If (Line = '') Or ((Length(Line) >= 2) And (Line[1]='(') And (Line[2]='*')) Then Continue;
   { strip terminating ; }
   If (Length(Line) > 0) And (Line[Length(Line)] = ';') Then
    Delete(Line, Length(Line), 1);
   C := NB_AddCell(CELLT_INPUT);
   NB_SetLine(C, 0, Line);
  End;
 End
 Else Begin
  { Format .NB simplifie : on extrait les BoxData["..."] }
  C := -1;
  While Not Eof(F) Do Begin
   ReadLn(F, Line);
   Line := TrimStr(Line);
   If (Pos('BoxData["', Line) > 0) Or (Pos('TextData["', Line) > 0) Or
      (Pos('MessageData["', Line) > 0) Then Begin
    Delete(Line, 1, Pos('"', Line));
    { Line se termine par '"], "Input"]' ou variante }
    If Pos('"]', Line) > 0 Then Delete(Line, Pos('"]', Line), Length(Line));
    If Pos('"Output"', Line) > 0 Then C := NB_AddCell(CELLT_OUTPUT)
    Else If Pos('"Text"', Line) > 0 Then C := NB_AddCell(CELLT_TEXT)
    Else C := NB_AddCell(CELLT_INPUT);
    NB_SetLine(C, 0, Line);
   End;
  End;
 End;
 Close(F);
 NB^.FileName := FN;
 NB^.Modified := False;
 LoadNotebook := True;
 {$I+}
End;

{ --------------------------------------------------------------------- }
{ Plot rendering                                                        }
{ --------------------------------------------------------------------- }

Const
 PLOT_PALETTE_N = 6;
 PLOT_PALETTE: Array[0..5] Of Byte =
  (Yellow, LightCyan, LightGreen, LightMagenta, LightRed, White);

Procedure DrawPlotFrame(X1, Y1, X2, Y2: Integer);
Begin
 SetFillStyle(SolidFill, PLOT_COL_BG);
 Bar(X1, Y1, X2, Y2);
 SetColor(LightGray); Rectangle(X1, Y1, X2, Y2);
End;

(* Plot[expr OR List[expr1..exprN], var, lo, hi] *)
Procedure DrawPlot2D(GExpr, X1, Y1, X2, Y2: Integer);
Var
 ExprId, Vsym, LoE, HiE: Integer;
 NC, C, I, Steps, Px, Py, PxPrev, PyPrev: Integer;
 GraphW, GraphH: Integer;
 LoB, HiB, Range, V, Y, Ymin, Ymax: Real;
 OK: Boolean;
 YS: Array[0..7, 0..159] Of Real;
 Valid: Array[0..7, 0..159] Of Boolean;
 Curves: Array[0..7] Of Integer;
 S: String;
Begin
 ExprId := GetArg(GExpr, 0);
 Vsym := GetArg(GExpr, 1);
 LoE := GetArg(GExpr, 2); HiE := GetArg(GExpr, 3);
 LoB := ExprToReal(LoE); HiB := ExprToReal(HiE);
 If HiB <= LoB Then Exit;
 Range := HiB - LoB;

 { Determine combien de courbes }
 If (ExprNodes[ExprId].Kind = ETY_LIST) And (HeadName(ExprId) = 'List') Then Begin
  NC := ExprNodes[ExprId].ArgCnt;
  If NC > 8 Then NC := 8;
  For C := 0 To NC - 1 Do Curves[C] := GetArg(ExprId, C);
 End
 Else Begin
  NC := 1; Curves[0] := ExprId;
 End;

 DrawPlotFrame(X1, Y1, X2, Y2);
 GraphW := X2 - X1 - 20;
 GraphH := Y2 - Y1 - 20;
 If (GraphW < 40) Or (GraphH < 40) Then Exit;
 Steps := GraphW; If Steps > 159 Then Steps := 159;

 Ymin := 1E30; Ymax := -1E30;
 For C := 0 To NC - 1 Do
  For I := 0 To Steps - 1 Do Begin
   V := LoB + Range * I / (Steps - 1);
   Y := EvalWithBinding(Curves[C], ExprNodes[Vsym].IVal, V, OK);
   YS[C, I] := Y; Valid[C, I] := OK;
   If OK Then Begin
    If Y < Ymin Then Ymin := Y;
    If Y > Ymax Then Ymax := Y;
   End;
  End;
 If Ymax <= Ymin Then Begin Ymin := Ymin - 1; Ymax := Ymax + 1; End;
 V := (Ymax - Ymin) * 0.05;
 Ymin := Ymin - V; Ymax := Ymax + V;

 SetColor(PLOT_COL_AXES);
 If (Ymin <= 0) And (Ymax >= 0) Then
  Py := Y2 - 10 - Round((0 - Ymin) / (Ymax - Ymin) * GraphH)
 Else Py := Y2 - 10;
 Line(X1 + 10, Py, X2 - 10, Py);
 If (LoB <= 0) And (HiB >= 0) Then
  Px := X1 + 10 + Round((0 - LoB) / Range * GraphW)
 Else Px := X1 + 10;
 Line(Px, Y1 + 10, Px, Y2 - 10);

 SetColor(LightGray);
 S := RealToShort(LoB);   OutTextXY(X1 + 10, Y2 - 8, S);
 S := RealToShort(HiB);   OutTextXY(X2 - 10 - 8*Length(S), Y2 - 8, S);
 S := RealToShort(Ymax); OutTextXY(X1 + 2, Y1 + 2, S);
 S := RealToShort(Ymin); OutTextXY(X1 + 2, Y2 - 18, S);

 For C := 0 To NC - 1 Do Begin
  SetColor(PLOT_PALETTE[C Mod PLOT_PALETTE_N]);
  PxPrev := -1; PyPrev := 0;
  For I := 0 To Steps - 1 Do Begin
   If Not Valid[C, I] Then Begin PxPrev := -1; Continue; End;
   Px := X1 + 10 + Round(GraphW * I / (Steps - 1));
   Py := Y2 - 10 - Round((YS[C, I] - Ymin) / (Ymax - Ymin) * GraphH);
   If PxPrev >= 0 Then Line(PxPrev, PyPrev, Px, Py);
   PxPrev := Px; PyPrev := Py;
  End;
 End;
End;

(* ListPlot : nuage de points - data = List de nombres OR List de {x,y} *)
Procedure DrawListPlot(GExpr, X1, Y1, X2, Y2: Integer);
Var
 Data, Item, N, I, Px, Py: Integer;
 GraphW, GraphH: Integer;
 Xmin, Xmax, Ymin, Ymax, Rx, Ry: Real;
 Xs, Ys: Array[0..255] Of Real;
 OK: Boolean;
 S: String;
Begin
 Data := GetArg(GExpr, 0);
 N := ExprNodes[Data].ArgCnt;
 If N > 256 Then N := 256;
 If N < 1 Then Exit;

 Xmin := 1E30; Xmax := -1E30; Ymin := 1E30; Ymax := -1E30;
 For I := 0 To N - 1 Do Begin
  Item := GetArg(Data, I);
  OK := True;
  If (ExprNodes[Item].Kind = ETY_LIST) And (HeadName(Item) = 'List') And
     (ExprNodes[Item].ArgCnt >= 2) Then Begin
   If ExprIsNumber(GetArg(Item, 0)) And ExprIsNumber(GetArg(Item, 1)) Then Begin
    Xs[I] := ExprToReal(GetArg(Item, 0));
    Ys[I] := ExprToReal(GetArg(Item, 1));
   End Else OK := False;
  End
  Else If ExprIsNumber(Item) Then Begin
   Xs[I] := I + 1; Ys[I] := ExprToReal(Item);
  End
  Else OK := False;
  If Not OK Then Begin Xs[I] := 0; Ys[I] := 0; End
  Else Begin
   If Xs[I] < Xmin Then Xmin := Xs[I];
   If Xs[I] > Xmax Then Xmax := Xs[I];
   If Ys[I] < Ymin Then Ymin := Ys[I];
   If Ys[I] > Ymax Then Ymax := Ys[I];
  End;
 End;
 If Xmax <= Xmin Then Begin Xmin := Xmin - 1; Xmax := Xmax + 1; End;
 If Ymax <= Ymin Then Begin Ymin := Ymin - 1; Ymax := Ymax + 1; End;
 Rx := (Xmax - Xmin) * 0.05; Xmin := Xmin - Rx; Xmax := Xmax + Rx;
 Ry := (Ymax - Ymin) * 0.05; Ymin := Ymin - Ry; Ymax := Ymax + Ry;

 DrawPlotFrame(X1, Y1, X2, Y2);
 GraphW := X2 - X1 - 20; GraphH := Y2 - Y1 - 20;
 If (GraphW < 40) Or (GraphH < 40) Then Exit;

 SetColor(PLOT_COL_AXES);
 Line(X1 + 10, Y2 - 10, X2 - 10, Y2 - 10);
 Line(X1 + 10, Y1 + 10, X1 + 10, Y2 - 10);

 SetColor(LightGray);
 S := RealToShort(Xmin); OutTextXY(X1 + 10, Y2 - 8, S);
 S := RealToShort(Xmax); OutTextXY(X2 - 10 - 8*Length(S), Y2 - 8, S);
 S := RealToShort(Ymax); OutTextXY(X1 + 2, Y1 + 2, S);
 S := RealToShort(Ymin); OutTextXY(X1 + 2, Y2 - 18, S);

 SetColor(PLOT_COL_CURVE);
 For I := 0 To N - 1 Do Begin
  Px := X1 + 10 + Round(GraphW * (Xs[I] - Xmin) / (Xmax - Xmin));
  Py := Y2 - 10 - Round(GraphH * (Ys[I] - Ymin) / (Ymax - Ymin));
  Line(Px - 2, Py, Px + 2, Py);
  Line(Px, Py - 2, Px, Py + 2);
 End;
End;

(* ParametricPlot[fx, fy, t, lo, hi] *)
Procedure DrawParametric2D(GExpr, X1, Y1, X2, Y2: Integer);
Var
 FxE, FyE, Tsym: Integer;
 LoB, HiB, Range, T, Xmin, Xmax, Ymin, Ymax: Real;
 I, Steps, Px, Py, PxPrev, PyPrev: Integer;
 GraphW, GraphH: Integer;
 Xs, Ys: Array[0..199] Of Real;
 Valid: Array[0..199] Of Boolean;
 OK1, OK2: Boolean;
 Tid: Integer;
 S: String;
Begin
 FxE := GetArg(GExpr, 0); FyE := GetArg(GExpr, 1);
 Tsym := GetArg(GExpr, 2);
 LoB := ExprToReal(GetArg(GExpr, 3)); HiB := ExprToReal(GetArg(GExpr, 4));
 If HiB <= LoB Then Exit;
 Range := HiB - LoB;
 Tid := ExprNodes[Tsym].IVal;

 Steps := 200;
 Xmin := 1E30; Xmax := -1E30; Ymin := 1E30; Ymax := -1E30;
 For I := 0 To Steps - 1 Do Begin
  T := LoB + Range * I / (Steps - 1);
  Xs[I] := EvalWithBinding(FxE, Tid, T, OK1);
  Ys[I] := EvalWithBinding(FyE, Tid, T, OK2);
  Valid[I] := OK1 And OK2;
  If Valid[I] Then Begin
   If Xs[I] < Xmin Then Xmin := Xs[I];
   If Xs[I] > Xmax Then Xmax := Xs[I];
   If Ys[I] < Ymin Then Ymin := Ys[I];
   If Ys[I] > Ymax Then Ymax := Ys[I];
  End;
 End;
 If Xmax <= Xmin Then Begin Xmin := Xmin - 1; Xmax := Xmax + 1; End;
 If Ymax <= Ymin Then Begin Ymin := Ymin - 1; Ymax := Ymax + 1; End;
 T := (Xmax - Xmin) * 0.05; Xmin := Xmin - T; Xmax := Xmax + T;
 T := (Ymax - Ymin) * 0.05; Ymin := Ymin - T; Ymax := Ymax + T;

 DrawPlotFrame(X1, Y1, X2, Y2);
 GraphW := X2 - X1 - 20; GraphH := Y2 - Y1 - 20;
 If (GraphW < 40) Or (GraphH < 40) Then Exit;

 SetColor(PLOT_COL_AXES);
 If (Ymin <= 0) And (Ymax >= 0) Then
  Py := Y2 - 10 - Round((0 - Ymin) / (Ymax - Ymin) * GraphH)
 Else Py := Y2 - 10;
 Line(X1 + 10, Py, X2 - 10, Py);
 If (Xmin <= 0) And (Xmax >= 0) Then
  Px := X1 + 10 + Round((0 - Xmin) / (Xmax - Xmin) * GraphW)
 Else Px := X1 + 10;
 Line(Px, Y1 + 10, Px, Y2 - 10);

 SetColor(LightGray);
 S := RealToShort(Xmin); OutTextXY(X1 + 10, Y2 - 8, S);
 S := RealToShort(Xmax); OutTextXY(X2 - 10 - 8*Length(S), Y2 - 8, S);
 S := RealToShort(Ymax); OutTextXY(X1 + 2, Y1 + 2, S);
 S := RealToShort(Ymin); OutTextXY(X1 + 2, Y2 - 18, S);

 SetColor(PLOT_COL_CURVE);
 PxPrev := -1; PyPrev := 0;
 For I := 0 To Steps - 1 Do Begin
  If Not Valid[I] Then Begin PxPrev := -1; Continue; End;
  Px := X1 + 10 + Round(GraphW * (Xs[I] - Xmin) / (Xmax - Xmin));
  Py := Y2 - 10 - Round(GraphH * (Ys[I] - Ymin) / (Ymax - Ymin));
  If PxPrev >= 0 Then Line(PxPrev, PyPrev, Px, Py);
  PxPrev := Px; PyPrev := Py;
 End;
End;

(* Plot3D wireframe : isometric projection *)
Procedure DrawPlot3DWire(GExpr, X1, Y1, X2, Y2: Integer);
Const
 NG3D = 22;
Var
 FE, XSi, YSi: Integer;
 Xa, Xb, Ya, Yb, Z, Zmin, Zmax: Real;
 Zs: Array[0..NG3D, 0..NG3D] Of Real;
 Vd: Array[0..NG3D, 0..NG3D] Of Boolean;
 ScX: Array[0..NG3D, 0..NG3D] Of Integer;
 ScY: Array[0..NG3D, 0..NG3D] Of Integer;
 I, J: Integer;
 NX, NY, Cx, Cy: Integer;
 SH, SV: Real;
 OK: Boolean;
 Px, Py: Real;
 S: String;
Begin
 FE := GetArg(GExpr, 0);
 XSi := GetArg(GExpr, 1);
 Xa := ExprToReal(GetArg(GExpr, 2)); Xb := ExprToReal(GetArg(GExpr, 3));
 YSi := GetArg(GExpr, 4);
 Ya := ExprToReal(GetArg(GExpr, 5)); Yb := ExprToReal(GetArg(GExpr, 6));
 If (Xb <= Xa) Or (Yb <= Ya) Then Exit;

 DrawPlotFrame(X1, Y1, X2, Y2);
 Zmin := 1E30; Zmax := -1E30;
 For I := 0 To NG3D Do
  For J := 0 To NG3D Do Begin
   Px := Xa + (Xb - Xa) * I / NG3D;
   Py := Ya + (Yb - Ya) * J / NG3D;
   Z := EvalWithBinding2(FE, ExprNodes[XSi].IVal, ExprNodes[YSi].IVal,
                         Px, Py, OK);
   Zs[I, J] := Z; Vd[I, J] := OK;
   If OK Then Begin
    If Z < Zmin Then Zmin := Z;
    If Z > Zmax Then Zmax := Z;
   End;
  End;
 If Zmax <= Zmin Then Begin Zmin := Zmin - 1; Zmax := Zmax + 1; End;

 NX := X2 - X1 - 20; NY := Y2 - Y1 - 20;
 Cx := (X1 + X2) Div 2;
 Cy := Y1 + 10 + (NY * 3) Div 4;
 SH := NX / 4.0;        { facteur horizontal iso }
 SV := NY / (Zmax - Zmin) * 0.6;  { facteur vertical pour Z }

 { Projection iso : sx = cx + SH*(u-v),  sy = cy - SV*z + SH*0.5*(u+v) }
 For I := 0 To NG3D Do
  For J := 0 To NG3D Do Begin
   Px := 2.0 * I / NG3D - 1.0;
   Py := 2.0 * J / NG3D - 1.0;
   ScX[I, J] := Cx + Round(SH * (Px - Py));
   If Vd[I, J] Then
    ScY[I, J] := Cy - Round(SV * (Zs[I, J] - (Zmin + Zmax) * 0.5))
                    + Round(SH * 0.5 * (Px + Py))
   Else
    ScY[I, J] := Cy + Round(SH * 0.5 * (Px + Py));
  End;

 { Lignes le long de Y (a x fixe) et le long de X (a y fixe) }
 SetColor(LightCyan);
 For I := 0 To NG3D Do
  For J := 0 To NG3D - 1 Do
   If Vd[I, J] And Vd[I, J + 1] Then
    Line(ScX[I, J], ScY[I, J], ScX[I, J + 1], ScY[I, J + 1]);
 SetColor(Yellow);
 For J := 0 To NG3D Do
  For I := 0 To NG3D - 1 Do
   If Vd[I, J] And Vd[I + 1, J] Then
    Line(ScX[I, J], ScY[I, J], ScX[I + 1, J], ScY[I + 1, J]);

 SetColor(LightGray);
 S := 'x:'+RealToShort(Xa)+'..'+RealToShort(Xb);
 OutTextXY(X1 + 4, Y1 + 2, S);
 S := 'y:'+RealToShort(Ya)+'..'+RealToShort(Yb);
 OutTextXY(X1 + 4, Y1 + 12, S);
 S := 'z:'+RealToShort(Zmin)+'..'+RealToShort(Zmax);
 OutTextXY(X1 + 4, Y2 - 10, S);
End;

(* ContourPlot : carte de couleurs *)
Procedure DrawContour(GExpr, X1, Y1, X2, Y2: Integer);
Const
 NGC = 60;
 NGR = 40;
 LevelCols: Array[0..7] Of Byte =
  (Blue, LightBlue, LightCyan, Green, LightGreen, Yellow, LightRed, White);
Var
 FE, XSi, YSi: Integer;
 Xa, Xb, Ya, Yb, Z, Zmin, Zmax, Range: Real;
 Zs: Array[0..NGC, 0..NGR] Of Real;
 Vd: Array[0..NGC, 0..NGR] Of Boolean;
 I, J, GraphW, GraphH, Lvl: Integer;
 PX1, PY1, PX2, PY2: Integer;
 OK: Boolean;
 Px, Py: Real;
 S: String;
Begin
 FE := GetArg(GExpr, 0);
 XSi := GetArg(GExpr, 1);
 Xa := ExprToReal(GetArg(GExpr, 2)); Xb := ExprToReal(GetArg(GExpr, 3));
 YSi := GetArg(GExpr, 4);
 Ya := ExprToReal(GetArg(GExpr, 5)); Yb := ExprToReal(GetArg(GExpr, 6));
 If (Xb <= Xa) Or (Yb <= Ya) Then Exit;

 DrawPlotFrame(X1, Y1, X2, Y2);
 GraphW := X2 - X1 - 20; GraphH := Y2 - Y1 - 20;
 If (GraphW < 40) Or (GraphH < 40) Then Exit;

 Zmin := 1E30; Zmax := -1E30;
 For I := 0 To NGC Do
  For J := 0 To NGR Do Begin
   Px := Xa + (Xb - Xa) * I / NGC;
   Py := Ya + (Yb - Ya) * J / NGR;
   Z := EvalWithBinding2(FE, ExprNodes[XSi].IVal, ExprNodes[YSi].IVal,
                         Px, Py, OK);
   Zs[I, J] := Z; Vd[I, J] := OK;
   If OK Then Begin
    If Z < Zmin Then Zmin := Z;
    If Z > Zmax Then Zmax := Z;
   End;
  End;
 If Zmax <= Zmin Then Zmax := Zmin + 1;
 Range := Zmax - Zmin;

 For I := 0 To NGC - 1 Do
  For J := 0 To NGR - 1 Do
   If Vd[I, J] Then Begin
    Lvl := Trunc((Zs[I, J] - Zmin) / Range * 8.0);
    If Lvl < 0 Then Lvl := 0;
    If Lvl > 7 Then Lvl := 7;
    PX1 := X1 + 10 + (GraphW * I) Div NGC;
    PY1 := Y2 - 10 - (GraphH * (J + 1)) Div NGR;
    PX2 := X1 + 10 + (GraphW * (I + 1)) Div NGC - 1;
    PY2 := Y2 - 10 - (GraphH * J) Div NGR - 1;
    If PX2 < PX1 Then PX2 := PX1;
    If PY2 < PY1 Then PY2 := PY1;
    SetFillStyle(SolidFill, LevelCols[Lvl]);
    Bar(PX1, PY1, PX2, PY2);
   End;

 SetColor(LightGray);
 Rectangle(X1 + 10, Y1 + 10, X1 + 10 + GraphW, Y2 - 10);
 S := RealToShort(Xa); OutTextXY(X1 + 10, Y2 - 8, S);
 S := RealToShort(Xb); OutTextXY(X2 - 10 - 8*Length(S), Y2 - 8, S);
 S := RealToShort(Ya); OutTextXY(X1 + 2, Y2 - 18, S);
 S := RealToShort(Yb); OutTextXY(X1 + 2, Y1 + 12, S);
 S := 'z:'+RealToShort(Zmin)+'..'+RealToShort(Zmax);
 OutTextXY(X1 + 10, Y1 + 2, S);
End;

Procedure DrawPlotCell(CellIdx, X1, Y1, X2, Y2: Integer);
Var GExpr: Integer; H: String;
Begin
 GExpr := NB^.Cells[CellIdx].PlotExpr;
 If GExpr < 0 Then Exit;
 If ExprNodes[GExpr].Kind <> ETY_LIST Then Exit;
 H := HeadName(GExpr);
 If (H = 'GraphicsPlot') And (ExprNodes[GExpr].ArgCnt >= 4) Then
  DrawPlot2D(GExpr, X1, Y1, X2, Y2)
 Else If (H = 'GraphicsListPlot') And (ExprNodes[GExpr].ArgCnt >= 1) Then
  DrawListPlot(GExpr, X1, Y1, X2, Y2)
 Else If (H = 'GraphicsParametric') And (ExprNodes[GExpr].ArgCnt >= 5) Then
  DrawParametric2D(GExpr, X1, Y1, X2, Y2)
 Else If (H = 'GraphicsPlot3D') And (ExprNodes[GExpr].ArgCnt >= 7) Then
  DrawPlot3DWire(GExpr, X1, Y1, X2, Y2)
 Else If (H = 'GraphicsContour') And (ExprNodes[GExpr].ArgCnt >= 7) Then
  DrawContour(GExpr, X1, Y1, X2, Y2)
 Else Begin
  DrawPlotFrame(X1, Y1, X2, Y2);
  SetColor(LightRed); OutTextXY(X1 + 8, Y1 + 8, 'Graphique inconnu: '+H);
 End;
End;

{ --------------------------------------------------------------------- }
{ Notebook : insertion et suppression de cellules (OS2-Zero)            }
{ --------------------------------------------------------------------- }
{ La version d'origine ajoute toujours a la fin du carnet ; ici une
  cellule peut etre inseree apres la cellule courante. }

Procedure NB_ClearCell(I: Integer; K: Byte);
Begin
 NB^.Cells[I].Kind := K;
 NB^.Cells[I].LineCount := 1;
 NB^.Cells[I].Lines[0] := '';
 NB^.Cells[I].InNo := 0;
 NB^.Cells[I].OutNo := 0;
 NB^.Cells[I].Selected := False;
 NB^.Cells[I].HasPlot := False;
 NB^.Cells[I].PlotExpr := -1;
End;

Function NB_InsertCell(At: Integer; K: Byte): Integer;
Var J: Integer;
Begin
 NB_InsertCell := -1;
 If NB^.CellCount >= MAX_CELLS Then Exit;
 If At < 0 Then At := 0;
 If At > NB^.CellCount Then At := NB^.CellCount;
 For J := NB^.CellCount DownTo At + 1 Do NB^.Cells[J] := NB^.Cells[J - 1];
 Inc(NB^.CellCount);
 NB_ClearCell(At, K);
 NB^.Current := At;
 NB^.CursorLine := 0;
 NB^.CursorCol := 0;
 NB_InsertCell := At;
End;

Procedure NB_DeleteCell(At: Integer);
Var J: Integer;
Begin
 If (At < 0) Or (At >= NB^.CellCount) Then Exit;
 For J := At To NB^.CellCount - 2 Do NB^.Cells[J] := NB^.Cells[J + 1];
 Dec(NB^.CellCount);
 If NB^.CellCount = 0 Then NB_AddCell(CELLT_INPUT);
 If NB^.Current >= NB^.CellCount Then NB^.Current := NB^.CellCount - 1;
 If NB^.Current > At Then Dec(NB^.Current);
 NB^.CursorLine := 0; NB^.CursorCol := 0;
End;

Function CellEditable(I: Integer): Boolean;
Begin
 CellEditable := (I >= 0) And (I < NB^.CellCount) And
  ((NB^.Cells[I].Kind = CELLT_INPUT) Or (NB^.Cells[I].Kind = CELLT_TEXT));
End;

{ --------------------------------------------------------------------- }
{ Console (messages internes)                                           }
{ --------------------------------------------------------------------- }

Procedure ConsolePush(Const S: String; Kind: Byte);
Var C: Integer;
Begin
 C := NB_AddCell(CELLT_MESSAGE);
 If C >= 0 Then NB_SetLine(C, 0, S);
End;

{ --------------------------------------------------------------------- }
{ Dessin du carnet                                                      }
{ --------------------------------------------------------------------- }
{ Le carnet est dessine dans Fb (616 x 404) ; les cellules gardent la
  disposition de la version d'origine (marge de 4 points, crochet a
  droite, cadre bleu de la cellule courante, cellule graphique de 200
  points) avec des lignes de 16 points (police 8 x 16). Une ligne plus
  large que la cellule est repliee a l'ecran (la cellule garde une seule
  ligne). }

Const
 CX1 = 4;
 CX2 = FbW - 20;

Var
 PlBuf : PBytes;                          { images des graphiques }
 PlKey, PlGenA, PlAge : Array[0..PlSlots - 1] Of LongInt;
 PlClock : LongInt;
 SymSave : Array[0..MAX_SYMBOLS - 1] Of Integer;
 Rendering, RedrawAgain : Boolean;
 ScrollMax : LongInt;

Function CellPrefix(I: Integer): String;
Begin
 CellPrefix := '';
 Case NB^.Cells[I].Kind Of
  CELLT_INPUT:  If NB^.Cells[I].InNo > 0 Then
                 CellPrefix := PROG_PROMPT_IN+IntToStr(NB^.Cells[I].InNo)+']:= ';
  CELLT_OUTPUT: CellPrefix := PROG_PROMPT_OUT+IntToStr(NB^.Cells[I].OutNo)+']= ';
 End;
End;

{ colonnes de texte d'une cellule }
Function CellCols(I: Integer): LongInt;
Var C: LongInt;
Begin
 C := (CX2 - 4 - (CX1 + 6 + 8 * Length(CellPrefix(I)))) Div 8;
 If C < 8 Then C := 8;
 CellCols := C;
End;

Function LineRows(I, L: Integer; Cols: LongInt): LongInt;
Var R: LongInt;
Begin
 R := (Length(NB^.Cells[I].Lines[L]) + Cols - 1) Div Cols;
 If R < 1 Then R := 1;
 LineRows := R;
End;

Function CellHeight(I: Integer): LongInt;
Var H, L, Cols: LongInt;
Begin
 If NB^.Cells[I].Kind = CELLT_GRAPHICS Then H := 200
 Else Begin
  Cols := CellCols(I);
  H := 0;
  For L := 0 To NB^.Cells[I].LineCount - 1 Do H := H + LineRows(I, L, Cols);
  H := H * CELL_LINE_H + 2 * CELL_PAD;
 End;
 If H < CELL_LINE_H + 2 * CELL_PAD Then H := CELL_LINE_H + 2 * CELL_PAD;
 CellHeight := H;
End;

{ haut de la cellule I dans le carnet (en points, defilement compris) }
Function CellTop(I: Integer): LongInt;
Var J, Y: LongInt;
Begin
 Y := 6;
 For J := 0 To I - 1 Do Y := Y + CellHeight(J) + 4;
 CellTop := Y;
End;

Function DocHeight: LongInt;
Begin
 DocHeight := CellTop(NB^.CellCount) + 2;
End;

{ ligne visuelle (depuis le haut de la cellule) et colonne du curseur }
Procedure CursorRowCol(I: Integer; Var Row, Col: LongInt);
Var L, Cols, R, N: LongInt;
Begin
 Cols := CellCols(I);
 Row := 0;
 For L := 0 To NB^.CursorLine - 1 Do
  If L < NB^.Cells[I].LineCount Then Row := Row + LineRows(I, L, Cols);
 N := LineRows(I, NB^.CursorLine, Cols);
 R := NB^.CursorCol Div Cols;
 If R > N - 1 Then R := N - 1;
 Row := Row + R;
 Col := NB^.CursorCol - R * Cols;
End;

{ --- graphiques : cache d'images --- }

Procedure PlotNote(Const S: String; C: LongInt);
Begin
 SetFillStyle(SolidFill, Black);
 Bar(4, PlH - 14, 8 + 8 * Length(S), PlH - 4);
 SetColor(C);
 OutTextXY(6, PlH - 13, S);
End;

{ dessine la cellule graphique I dans l'image Slot du cache ; les noeuds
  crees pour les points traces sont rendus ensuite }
Procedure RenderPlot(I, Slot: Integer);
Var N0, A0, S0, SC0, K: LongInt; OldBusy: Boolean;
Begin
 TargetImage(PBytes(@PlBuf^[Slot * PlW * PlH]), PlW, PlH);
 SetFillStyle(SolidFill, White);
 Bar(0, 0, PlW - 1, PlH - 1);
 N0 := ExprNodeCount; A0 := ExprArgCount; S0 := StringCount;
 SC0 := SymbolCount;
 For K := 0 To SC0 - 1 Do SymSave[K] := SymbolValues[K];
 OldBusy := Busy;
 If Not OldBusy Then Begin
  Busy := True; AbortReq := False; EvalTick := KTicks;
 End;
 QuietBegin;
 DrawPlotCell(I, 0, 0, PlW - 1, PlH - 1);
 QuietEnd;
 If AbortReq Then PlotNote('Dessin abandonne', LightRed);
 ExprNodeCount := N0; ExprArgCount := A0; StringCount := S0;
 For K := 0 To SC0 - 1 Do SymbolValues[K] := SymSave[K];
 For K := SC0 To SymbolCount - 1 Do SymbolValues[K] := -1;
 EvalErrFlag := False; EvalErrMsg := ''; EvalDepth := 0;
 If Not OldBusy Then Busy := False;
 TargetNotebook;
End;

Procedure DrawPlotImage(I: Integer; X, Y: LongInt);
Var Key, Slot, K, R, YY: LongInt;
Begin
 Key := NB^.Cells[I].PlotExpr;
 If Key < 0 Then Begin
  { graphique perdu (noyau reinitialise) }
  SetFillStyle(SolidFill, Black);
  Bar(X, Y, X + PlW - 1, Y + PlH - 1);
  SetColor(LightGray); Rectangle(X, Y, X + PlW - 1, Y + PlH - 1);
  OutTextXY(X + 8, Y + 8, '-Graphics-');
  Exit;
 End;
 Slot := -1;
 For K := 0 To PlSlots - 1 Do
  If (PlKey[K] = Key) And (PlGenA[K] = KernelGen) Then Slot := K;
 If Slot < 0 Then Begin
  Slot := 0;
  For K := 1 To PlSlots - 1 Do If PlAge[K] < PlAge[Slot] Then Slot := K;
  PlKey[Slot] := -1;
  RenderPlot(I, Slot);
  PlKey[Slot] := Key; PlGenA[Slot] := KernelGen;
 End;
 Inc(PlClock); PlAge[Slot] := PlClock;
 For R := 0 To PlH - 1 Do Begin
  YY := Y + R;
  If (YY >= 0) And (YY < NbH) Then
   Move(PlBuf^[(Slot * PlH + R) * PlW], Fb[(NbH - 1 - YY) * FbW + X], PlW);
 End;
End;

Procedure PlotCacheClear;
Var K: Integer;
Begin
 For K := 0 To PlSlots - 1 Do Begin PlKey[K] := -1; PlAge[K] := 0; End;
End;

Procedure DrawCell(I: Integer; Y: LongInt);
Var
 H, X1, X2, Y2, L, Xt, Row, Cols, Nr, R, Cr, Cc: LongInt;
 Prefix, S: String;
 BgC, TxC: Byte;
Begin
 H := CellHeight(I);
 X1 := CX1; X2 := CX2;
 Y2 := Y + H;
 BgC := White; TxC := Black;
 Case NB^.Cells[I].Kind Of
  CELLT_INPUT:    Begin BgC := White; TxC := Black;     End;
  CELLT_OUTPUT:   Begin BgC := White; TxC := Blue;      End;
  CELLT_TEXT:     Begin BgC := LightGray; TxC := Black; End;
  CELLT_MESSAGE:  Begin BgC := White; TxC := Red;       End;
  CELLT_GRAPHICS: ;
 End;
 If NB^.Cells[I].Kind <> CELLT_GRAPHICS Then Begin
  SetFillStyle(SolidFill, BgC);
  Bar(X1, Y, X2, Y2);
 End;
 { barre laterale cellule (bleue si la cellule est selectionnee) }
 If NB^.Cells[I].Selected Then Begin
  SetFillStyle(SolidFill, LightBlue);
  Bar(X2 + 2, Y, X2 + 6, Y2);
  SetColor(Blue);
 End
 Else SetColor(LightGray);
 Line(X2, Y, X2, Y2);
 Line(X2 - 3, Y, X2, Y);
 Line(X2 - 3, Y2, X2, Y2);
 If NB^.Current = I Then Begin
  SetColor(Blue);
  Rectangle(X1 - 1, Y - 1, X2 + 1, Y2 + 1);
 End;
 Prefix := CellPrefix(I);
 If NB^.Cells[I].Kind = CELLT_GRAPHICS Then
  DrawPlotImage(I, X1 + 4, Y + 4)
 Else Begin
  Cols := CellCols(I);
  Xt := X1 + 6 + 8 * Length(Prefix);
  If Prefix <> '' Then NbText(X1 + 6, Y + CELL_PAD, Prefix, TxC);
  Row := 0;
  For L := 0 To NB^.Cells[I].LineCount - 1 Do Begin
   S := NB^.Cells[I].Lines[L];
   Nr := LineRows(I, L, Cols);
   For R := 0 To Nr - 1 Do Begin
    NbText(Xt, Y + CELL_PAD + Row * CELL_LINE_H, Copy(S, R * Cols + 1, Cols), TxC);
    Inc(Row);
   End;
  End;
  { curseur sur cellule active }
  If (NB^.Current = I) And CellEditable(I) Then Begin
   CursorRowCol(I, Cr, Cc);
   SetFillStyle(SolidFill, Black);
   Bar(Xt + 8 * Cc, Y + CELL_PAD + Cr * CELL_LINE_H + 1,
       Xt + 8 * Cc + 1, Y + CELL_PAD + Cr * CELL_LINE_H + CELL_LINE_H - 2);
  End;
 End;
End;

Procedure DrawNotebook;
Var I: Integer; Y, H: LongInt;
Begin
 TargetNotebook;
 SetFillStyle(SolidFill, White);
 Bar(0, 0, FbW - 1, NbH - 1);
 Y := 6 - NB^.ScrollY;
 For I := 0 To NB^.CellCount - 1 Do Begin
  H := CellHeight(I);
  If Y + H >= 0 Then DrawCell(I, Y);
  Y := Y + H + 4;
  If Y > NbH Then Break;
 End;
End;

{ --------------------------------------------------------------------- }
{ Barre d'etat, barre de defilement, redessin                           }
{ --------------------------------------------------------------------- }

Procedure FBar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 Rc[0] := X1; Rc[1] := CLH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CLH - Y1;
 Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
 FBar(Hps, X1, Y1, X2, Y1, Lt); FBar(Hps, X1, Y1, X1, Y2, Lt);
 FBar(Hps, X1, Y2, X2, Y2, Dk); FBar(Hps, X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := CLH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CLH - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure BlitNotebook(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 P[0] := 0; P[1] := CLH - NbH; P[2] := FbW; P[3] := CLH;
 P[4] := 0; P[5] := 0; P[6] := FbW; P[7] := NbH;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ quatre champs : message, cellule courante, prochain In[n], memoire }
Procedure DrawStatus(Hps : LongInt);
Const
 FX1 : Array[0..3] Of LongInt = (2, 302, 424, 506);
 FX2 : Array[0..3] Of LongInt = (299, 421, 503, 613);
Var K, Pc : LongInt; S : Array[0..3] Of String;
Begin
 S[0] := StatusMsg;
 If Busy Then S[0] := 'Calcul en cours... (Echap : abandonner)';
 If NB^.CellCount > 0 Then
  S[1] := 'Cellule ' + IntToStr(NB^.Current + 1) + '/' + IntToStr(NB^.CellCount)
 Else S[1] := '';
 S[2] := 'In[' + IntToStr(NB^.NextInNo) + ']';
 Pc := (LongInt(ExprNodeCount) * 100) Div MAX_EXPR_NODES;
 S[3] := 'M'#130'moire ' + IntToStr(Pc) + ' %';
 FBar(Hps, 0, NbH, CLW - 1, CLH - 1, CLR_PALEGRAY);
 FBar(Hps, 0, NbH, CLW - 1, NbH, CLR_PMWHITE);
 For K := 0 To 3 Do Begin
  Edge(Hps, FX1[K], NbH + 3, FX2[K], NbH + STH - 2, CLR_DARKGRAY, CLR_PMWHITE);
  If Length(S[K]) * 8 > FX2[K] - FX1[K] - 8 Then
   S[K] := Copy(S[K], 1, (FX2[K] - FX1[K] - 8) Div 8);
  If (K = 0) And Busy Then
   OutTxt(Hps, FX1[K] + 4, NbH + 5, S[K], CLR_DARKRED, CLR_PALEGRAY)
  Else
   OutTxt(Hps, FX1[K] + 4, NbH + 5, S[K], CLR_PMBLACK, CLR_PALEGRAY);
 End;
End;

Procedure SetStatus(Const S: String);
Begin
 StatusMsg := S;
 If OsClient <> 0 Then Dummy := WinInvalidateRect(OsClient, 0, 0);
End;

Procedure UpdateScroll;
Var Tot, Vsb: LongInt;
Begin
 Tot := DocHeight;
 ScrollMax := Tot - NbH + 8;
 If ScrollMax < 0 Then ScrollMax := 0;
 If NB^.ScrollY > ScrollMax Then NB^.ScrollY := ScrollMax;
 If NB^.ScrollY < 0 Then NB^.ScrollY := 0;
 If OsFrame = 0 Then Exit;
 Vsb := WinWindowFromID(OsFrame, FID_VERTSCROLL);
 If Vsb = 0 Then Exit;
 Dummy := WinSendMsg(Vsb, SBM_SETTHUMBSIZE, (NbH Div 8) Or (((Tot Div 8) + 1) Shl 16), 0);
 Dummy := WinSendMsg(Vsb, SBM_SETSCROLLBAR, NB^.ScrollY Div 8, ((ScrollMax + 7) Div 8) Shl 16);
End;

Procedure FullRedraw;
Begin
 If Rendering Then Begin RedrawAgain := True; Exit; End;
 Rendering := True;
 Repeat
  RedrawAgain := False;
  UpdateScroll;
  DrawNotebook;
 Until Not RedrawAgain;
 Rendering := False;
 If OsClient <> 0 Then Dummy := WinInvalidateRect(OsClient, 0, 0);
End;

{ le curseur (ou la cellule graphique courante) doit etre visible }
Procedure EnsureVisible;
Var I: Integer; Top, Y1, Y2, Cr, Cc: LongInt;
Begin
 I := NB^.Current;
 If (I < 0) Or (I >= NB^.CellCount) Then Exit;
 Top := CellTop(I);
 If CellEditable(I) Then Begin
  CursorRowCol(I, Cr, Cc);
  Y1 := Top + CELL_PAD + Cr * CELL_LINE_H - 4;
  Y2 := Y1 + CELL_LINE_H + 8;
 End
 Else Begin
  Y1 := Top - 4; Y2 := Top + CellHeight(I) + 4;
 End;
 If Y2 > NB^.ScrollY + NbH Then NB^.ScrollY := Y2 - NbH;
 If Y1 < NB^.ScrollY Then NB^.ScrollY := Y1;
 If NB^.ScrollY < 0 Then NB^.ScrollY := 0;
End;

Procedure Refresh;
Begin
 EnsureVisible;
 FullRedraw;
End;

{ --------------------------------------------------------------------- }
{ Calcul en cours : PM garde la main                                    }
{ --------------------------------------------------------------------- }

Procedure PollEval;
Var T: LongInt;
Begin
 If TestMode Or (OsClient = 0) Or (Not Busy) Then Exit;
 T := KTicks;
 If (T >= EvalTick) And (T - EvalTick < 100) Then Exit;
 EvalTick := T;
 While WinPeekMsg(OsHab, LongInt(@Qmsg), 0, 0, 0, PM_REMOVE) <> 0 Do Begin
  If Qmsg[1] = WM_QUIT Then Begin AbortReq := True; CloseReq := True; End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
End;

Procedure BeginBusy;
Begin
 Busy := True; AbortReq := False;
 EvalTick := KTicks;
 PollCnt := 0;
End;

Procedure EndBusy;
Begin
 Busy := False;
 AbortReq := False;
End;


{ --------------------------------------------------------------------- }
{ Saisie clavier dans cellules                                          }
{ --------------------------------------------------------------------- }
{ Comme la version d'origine, avec en plus : les cellules de texte se
  modifient aussi, Entree coupe la ligne au curseur, Retour arriere au
  debut d'une ligne la joint a la precedente, Suppr a la fin d'une ligne
  joint la suivante. Taper dans une cellule de sortie cree une cellule
  d'entree apres elle. }

Function EditTarget: Integer;
Var I: Integer;
Begin
 I := NB^.Current;
 If Not CellEditable(I) Then Begin
  I := NB_InsertCell(I + 1, CELLT_INPUT);
 End;
 If I >= 0 Then Begin
  If NB^.CursorLine >= NB^.Cells[I].LineCount Then
   NB^.CursorLine := NB^.Cells[I].LineCount - 1;
  If NB^.CursorLine < 0 Then NB^.CursorLine := 0;
  If NB^.CursorCol > Length(NB^.Cells[I].Lines[NB^.CursorLine]) Then
   NB^.CursorCol := Length(NB^.Cells[I].Lines[NB^.CursorLine]);
 End;
 EditTarget := I;
End;

Procedure CellInsertChar(C: Char);
Var Cur: Integer; S: String;
Begin
 Cur := EditTarget;
 If Cur < 0 Then Exit;
 S := NB^.Cells[Cur].Lines[NB^.CursorLine];
 If Length(S) >= MAX_LINE_LEN Then Exit;
 Insert(C, S, NB^.CursorCol + 1);
 NB^.Cells[Cur].Lines[NB^.CursorLine] := S;
 Inc(NB^.CursorCol);
 NB^.Modified := True;
End;

Procedure CellBackspace;
Var Cur, L: Integer; S: String;
Begin
 Cur := NB^.Current;
 If Not CellEditable(Cur) Then Exit;
 If NB^.CursorCol = 0 Then Begin
  { debut de ligne : jointure avec la ligne precedente }
  If NB^.CursorLine = 0 Then Exit;
  S := NB^.Cells[Cur].Lines[NB^.CursorLine - 1];
  If Length(S) + Length(NB^.Cells[Cur].Lines[NB^.CursorLine]) > MAX_LINE_LEN Then Exit;
  NB^.CursorCol := Length(S);
  NB^.Cells[Cur].Lines[NB^.CursorLine - 1] := S + NB^.Cells[Cur].Lines[NB^.CursorLine];
  For L := NB^.CursorLine To NB^.Cells[Cur].LineCount - 2 Do
   NB^.Cells[Cur].Lines[L] := NB^.Cells[Cur].Lines[L + 1];
  Dec(NB^.Cells[Cur].LineCount);
  Dec(NB^.CursorLine);
  NB^.Modified := True;
  Exit;
 End;
 S := NB^.Cells[Cur].Lines[NB^.CursorLine];
 Delete(S, NB^.CursorCol, 1);
 NB^.Cells[Cur].Lines[NB^.CursorLine] := S;
 Dec(NB^.CursorCol);
 NB^.Modified := True;
End;

Procedure CellDelete;
Var Cur, L: Integer; S: String;
Begin
 Cur := NB^.Current;
 If Not CellEditable(Cur) Then Exit;
 S := NB^.Cells[Cur].Lines[NB^.CursorLine];
 If NB^.CursorCol < Length(S) Then Begin
  Delete(S, NB^.CursorCol + 1, 1);
  NB^.Cells[Cur].Lines[NB^.CursorLine] := S;
  NB^.Modified := True;
 End
 Else If NB^.CursorLine < NB^.Cells[Cur].LineCount - 1 Then Begin
  If Length(S) + Length(NB^.Cells[Cur].Lines[NB^.CursorLine + 1]) > MAX_LINE_LEN Then Exit;
  NB^.Cells[Cur].Lines[NB^.CursorLine] := S + NB^.Cells[Cur].Lines[NB^.CursorLine + 1];
  For L := NB^.CursorLine + 1 To NB^.Cells[Cur].LineCount - 2 Do
   NB^.Cells[Cur].Lines[L] := NB^.Cells[Cur].Lines[L + 1];
  Dec(NB^.Cells[Cur].LineCount);
  NB^.Modified := True;
 End;
End;

Procedure CellNewline;
Var Cur, L: Integer; S: String;
Begin
 Cur := EditTarget;
 If Cur < 0 Then Exit;
 If NB^.Cells[Cur].LineCount >= MAX_CELL_LINES Then Exit;
 For L := NB^.Cells[Cur].LineCount DownTo NB^.CursorLine + 2 Do
  NB^.Cells[Cur].Lines[L] := NB^.Cells[Cur].Lines[L-1];
 S := NB^.Cells[Cur].Lines[NB^.CursorLine];
 NB^.Cells[Cur].Lines[NB^.CursorLine + 1] := Copy(S, NB^.CursorCol + 1, 255);
 NB^.Cells[Cur].Lines[NB^.CursorLine] := Copy(S, 1, NB^.CursorCol);
 Inc(NB^.Cells[Cur].LineCount);
 Inc(NB^.CursorLine);
 NB^.CursorCol := 0;
 NB^.Modified := True;
End;

{ insere un texte (palettes, presse-papiers) ; ` marque la position du
  curseur apres l'insertion ; CR / LF passent a la ligne }
Procedure CellInsertText(Const T: String);
Var K, MarkL, MarkC: Integer; C: Char;
Begin
 If EditTarget < 0 Then Exit;
 MarkL := -1; MarkC := 0;
 For K := 1 To Length(T) Do Begin
  C := T[K];
  If C = '`' Then Begin MarkL := NB^.CursorLine; MarkC := NB^.CursorCol; End
  Else If C = #13 Then CellNewline
  Else If C = #10 Then Begin
   If (K = 1) Or (T[K - 1] <> #13) Then CellNewline;
  End
  Else If C = #9 Then Begin CellInsertChar(' '); CellInsertChar(' '); End
  Else If C >= ' ' Then CellInsertChar(C);
 End;
 If MarkL >= 0 Then Begin NB^.CursorLine := MarkL; NB^.CursorCol := MarkC; End;
End;

{ --------------------------------------------------------------------- }
{ Evaluation                                                            }
{ --------------------------------------------------------------------- }

Procedure EvaluateCurrentCell;
Var
 Src, OutText: String;
 I, J, Expr, Res, OutCell, OutPlot: Integer;
 OutKind: Byte;
 ReplaceInPlace: Boolean;
Begin
 I := NB^.Current;
 If (I < 0) Or (NB^.Cells[I].Kind <> CELLT_INPUT) Then Exit;
 Src := NB_CellText(I);
 If TrimStr(Src) = '' Then Exit;
 NB^.Cells[I].InNo := NB^.NextInNo;
 BeginBusy;
 QuietBegin;
 Expr := ParseTopLevel(Src);
 OutPlot := -1;
 OutText := '';
 OutKind := CELLT_OUTPUT;
 If ParseErrFlag Then Begin
  OutKind := CELLT_MESSAGE;
  OutText := 'Syntax::error : '+ParseErrMsg;
 End
 Else Begin
  Res := EvalAndCatch(Expr);
  If (Res >= 0) And (ExprNodes[Res].Kind = ETY_LIST) And
     (Copy(HeadName(Res), 1, 8) = 'Graphics') Then Begin
   OutKind := CELLT_GRAPHICS;
   OutPlot := Res;
   OutText := '-Graphics-';
  End
  Else Begin
   OutKind := CELLT_OUTPUT;
   OutText := ExprToStr(Res);
  End;
 End;
 QuietEnd;
 If AbortReq Then StatusMsg := #144'valuation abandonn'#130'e';
 EndBusy;
 { Si la cellule suivante est deja une sortie : on la remplace en place. }
 J := I + 1;
 ReplaceInPlace := (J < NB^.CellCount) And
                   ((NB^.Cells[J].Kind = CELLT_OUTPUT) Or
                    (NB^.Cells[J].Kind = CELLT_GRAPHICS) Or
                    (NB^.Cells[J].Kind = CELLT_MESSAGE));
 If ReplaceInPlace Then Begin
  NB^.Cells[J].Kind := OutKind;
  NB^.Cells[J].OutNo := NB^.NextInNo;
  NB^.Cells[J].LineCount := 1;
  NB^.Cells[J].Lines[0] := OutText;
  NB^.Cells[J].HasPlot := OutKind = CELLT_GRAPHICS;
  NB^.Cells[J].PlotExpr := OutPlot;
  OutCell := J;
 End
 Else Begin
  { OS2-Zero : la sortie suit la cellule evaluee (a la fin du carnet
    dans la version d'origine) }
  OutCell := NB_InsertCell(J, OutKind);
  If OutCell >= 0 Then Begin
   NB^.Cells[OutCell].OutNo := NB^.NextInNo;
   NB^.Cells[OutCell].HasPlot := OutKind = CELLT_GRAPHICS;
   NB^.Cells[OutCell].PlotExpr := OutPlot;
   NB_SetLine(OutCell, 0, OutText);
  End;
 End;
 Inc(NB^.NextInNo);
 { N'ajouter une cellule input vide que si on a evalue la derniere cellule. }
 If (Not ReplaceInPlace) And (OutCell >= 0) And (OutCell = NB^.CellCount - 1) Then
  NB_AddCell(CELLT_INPUT)
 Else Begin
  NB^.Current := I;
 End;
 If ExprNodeCount > MAX_EXPR_NODES - 2000 Then
  StatusMsg := 'Tas presque plein : r'#130'initialiser le noyau';
 NB^.Modified := True;
End;

Procedure DoEvalCell;
Begin
 If (NB^.Current < 0) Or (NB^.Cells[NB^.Current].Kind <> CELLT_INPUT) Then Exit;
 StatusMsg := 'Pr'#136't';
 EvaluateCurrentCell;
 Refresh;
End;

{ toutes les cellules d'entree, dans l'ordre }
Procedure DoEvalAll;
Var I: Integer; Stop: Boolean;
Begin
 StatusMsg := 'Pr'#136't';
 I := 0; Stop := False;
 While (I < NB^.CellCount) And Not Stop Do Begin
  If (NB^.Cells[I].Kind = CELLT_INPUT) And (TrimStr(NB_CellText(I)) <> '') Then Begin
   NB^.Current := I;
   NB^.CursorLine := 0; NB^.CursorCol := 0;
   EvaluateCurrentCell;
   If StatusMsg = #144'valuation abandonn'#130'e' Then Stop := True;
   Refresh;
   If CloseReq Then Stop := True;
  End;
  Inc(I);
 End;
End;

Procedure DoClearOutputs;
Var I: Integer;
Begin
 I := 0;
 While I < NB^.CellCount Do Begin
  If (NB^.Cells[I].Kind = CELLT_OUTPUT) Or (NB^.Cells[I].Kind = CELLT_GRAPHICS) Or
     (NB^.Cells[I].Kind = CELLT_MESSAGE) Then Begin
   NB_DeleteCell(I);
   NB^.Modified := True;
  End
  Else Inc(I);
 End;
 If NB^.Current < 0 Then NB^.Current := 0;
End;

Procedure DoResetKernel;
Var I: Integer;
Begin
 For I := 0 To SymbolCount - 1 Do SymbolValues[I] := -1;
 ExprNodeCount := 1; ExprArgCount := 0; StringCount := 0;
 NB^.NextInNo := 1;
 { OS2-Zero : les graphiques deja traces ne pointent plus sur rien }
 Inc(KernelGen);
 For I := 0 To NB^.CellCount - 1 Do NB^.Cells[I].PlotExpr := -1;
 PlotCacheClear;
End;

{ --------------------------------------------------------------------- }
{ Boites de dialogue de Presentation Manager                            }
{ --------------------------------------------------------------------- }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee }
 PmTopFr : LongInt;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Var Own : LongInt;
Begin
 Inc(InDlg);
 PutZ(LongInt(@TxtBuf), Txt);
 Own := PmTopFr;
 If Own = 0 Then Own := OsFrame;
 PmBox := WinMessageBox(HWND_DESKTOP, Own, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
 Dec(InDlg);
End;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de boite de dialogue de zone client W x H ; centre sur l'ecran
  (Pos = 0) ou en bas a droite (Pos = 1, palettes) }
Function PmOpenBox(Cls, Title : String; W, H, Pos : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl := 0;
 Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
 If Fr <> 0 Then
 Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
  If Pos = 1 Then Begin X := Sw - W; Y := 0; End;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
 End;
 PmOpenBox := Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 Inc(InDlg);
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   PmEnd[Lv] := 2;
   Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 Dec(PmLevel);
 Dec(InDlg);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
 KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Vk : LongInt;
Begin
 Vk := Hi16(Mp2);
 PmDlgKey := 1;
 If KeyDown(Mp1) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If KeyDown(Mp1) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; K := 0;
 While (K < N) And (K < 250) And (Buf[K] <> 0) Do Begin S := S + Chr(Buf[K]); Inc(K); End;
 CtlText := S;
End;

Function MkButton(Cl, X, Y, W, H, Id : LongInt; Cap : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
 St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 If Def Then St := St Or BS_DEFAULT;
 MkButton := WinCreateWindow(Cl, WC_BUTTON, OsZ(Cap), St, X, Y, W, H, Cl, HWND_TOP, Id, 0, 0);
End;

{ --- boite de texte (A propos) --- }
{ une ligne qui commence par '#' est un titre (bleu fonce) }

Var
 TdL : Array[0..23] Of String[90];
 TdN : LongInt;
 TdClsDone : Boolean;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 TdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For K := 0 To TdN - 1 Do
     If (Length(TdL[K]) > 0) And (TdL[K][1] = '#') Then
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, Copy(TdL[K], 2, 89), CLR_DARKBLUE, CLR_PALEGRAY)
     Else
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, TdL[K], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : TdProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  TdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure TdClear;
Begin
 TdN := 0;
End;

Procedure TdAdd(S : String);
Begin
 If TdN > 23 Then Exit;
 TdL[TdN] := S;
 Inc(TdN);
End;

Procedure TdShow(Title : String);
Var W, H, K, L, Fr, Cl, Bt : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not TdClsDone Then
 Begin
  TdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MATHTEXT'), LongInt(@TdProc), 0, 0);
 End;
 L := Length(Title) + 6;
 For K := 0 To TdN - 1 Do If Length(TdL[K]) > L Then L := Length(TdL[K]);
 W := L * PmChW + 32;
 If W < 320 Then W := 320;
 If W > 620 Then W := 620;
 H := TdN * PmChH + 24 + 44;
 Fr := PmOpenBox('MATHTEXT', Title, W, H, 0, Cl);
 If Fr <> 0 Then
 Begin
  Bt := MkButton(Cl, (W - 88) Div 2, 10, 88, 26, ID_POK, 'OK', True);
  Dummy := PmModal(Fr, Bt);
 End;
End;

{ --- boites Ouvrir / Enregistrer sous --- }
{ Champ du nom, repertoire courant, liste des repertoires (a gauche),   }
{ liste des fichiers avec leur taille (a droite), case Tous les         }
{ fichiers (*.*), boutons Ouvrir (ou Enregistrer) et Annuler. Double    }
{ clic (ou Entree) sur un repertoire : on y entre ; sur un fichier : il }
{ est choisi. Un nom avec * ou ? change le masque (plusieurs masques    }
{ separes par ;).                                                       }

Const
 FD_MAXENT = 256;

Var
 FdFr, FdCl, FdEf, FdLbD, FdLbF, FdPath, FdChk : LongInt;
 FdDir, FdMask, FdRes : String;
 FdShowAll, FdClsDone, FdSave : Boolean;
 FdNDirs, FdNFiles : LongInt;
 FdDirs, FdFiles : Array[0..FD_MAXENT - 1] Of String[64];
 FdSizes : Array[0..FD_MAXENT - 1] Of LongInt;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch(N, M: String): Boolean;
Var I, J, SI, SJ: LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
  Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
  Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
  Else Begin FdMatch := False; Exit; End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch := J > Length(M);
End;

Function FdMaskOk(N: String): Boolean;
Var M, P: String; K: LongInt;
Begin
 FdMaskOk := True;
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then Exit;
 M := FdMask + ';';
 While M <> '' Do Begin
  K := Pos(';', M);
  P := TrimStr(Copy(M, 1, K - 1));
  Delete(M, 1, K);
  If (P <> '') And FdMatch(N, P) Then Exit;
 End;
 FdMaskOk := False;
End;

{ tri par insertion (ordre alphabetique) }
Procedure FdSortLists;
Var I, J, Ts: LongInt; T: String[64];
Begin
 For I := 1 To FdNDirs - 1 Do Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR: SearchRec; N, S, Z: String; K: LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then Begin
   If (SR.Attr And Directory) <> 0 Then Begin
    If FdNDirs < FD_MAXENT Then Begin FdDirs[FdNDirs] := N; Inc(FdNDirs); End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then Begin
    If FdNFiles < FD_MAXENT Then Begin
     FdFiles[FdNFiles] := N; FdSizes[FdNFiles] := SR.Size; Inc(FdNFiles);
    End;
   End;
  End;
  FindNext(SR);
 End;
 FdSortLists;
 Dummy := WinSendMsg(FdLbD, LM_DELETEALL, 0, 0);
 Dummy := WinSendMsg(FdLbF, LM_DELETEALL, 0, 0);
 If Length(FdDir) > 3 Then Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
 For K := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[K] + ']'));
 For K := 0 To FdNFiles - 1 Do Begin
  S := FdFiles[K];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[K]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 { repertoire seul : la liste des masques est trop longue pour la ligne }
 S := FdDir;
 If Length(S) > 42 Then S := '..' + Copy(S, Length(S) - 39, 40);
 Dummy := WinSetWindowText(FdPath, OsZ(S));
End;

Procedure FdEnter(D: String);
Var K: LongInt;
Begin
 If D = '..' Then Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdDir := Copy(FdDir, 1, K);
 End Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec; K: LongInt;
Begin
 FdChoose := False;
 S := TrimStr(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then Begin
  FdEnter(Copy(S, 2, Length(S) - 2)); Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Begin
  FdMask := S; FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill; Exit;
 End;
 For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then Begin FdDir := S; FdFill; Exit; End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Begin
  FdDir := S + '\'; FdFill; Exit;
 End;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 56, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 80, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 200, 80, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   Begin
    If Lo16(Mp1) = ID_FDIRS Then Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then Begin
      If Length(FdDir) > 3 Then Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then Begin
      If Hi16(Mp1) = LN_ENTER Then Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ boite Ouvrir (Save = False) ou Enregistrer sous (Save = True) : FN
  donne le nom propose et recoit le nom complet choisi }
Function FileDialog(Const Title, Mask: String; Save: Boolean; Var FN: String): Boolean;
Var W, H, K, R: LongInt; S: String;
Begin
 FileDialog := False;
 If OsClient = 0 Then Exit;
 If Not FdClsDone Then Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MATHFILE'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 { un nom propose avec un chemin : on part de son repertoire }
 S := FN;
 K := Length(S);
 While (K > 0) And (S[K] <> '\') Do Dec(K);
 If K > 0 Then Begin
  FdDir := Copy(S, 1, K);
  S := Copy(S, K + 1, 255);
 End;
 FdMask := Mask; FdSave := Save;
 W := 464; H := 318;
 FdFr := PmOpenBox('MATHFILE', Title, W, H, 0, FdCl);
 If FdFr = 0 Then Exit;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 K := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@K));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@K));
 If FdShowAll Then Dummy := WinSendMsg(FdChk, BM_SETCHECK, 1, 0);
 If Save Then
  Dummy := MkButton(FdCl, W - 228, 8, 116, 26, ID_POK, 'Enregistrer', True)
 Else
  Dummy := MkButton(FdCl, W - 208, 8, 96, 26, ID_POK, 'Ouvrir', True);
 Dummy := MkButton(FdCl, W - 104, 8, 96, 26, ID_PCANCEL, 'Annuler', False);
 FdFill;
 If S <> '' Then Begin
  Dummy := WinSetWindowText(FdEf, OsZ(S));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(S) Shl 16, 0);
 End
 Else If (FdNFiles > 0) And Not Save Then Begin
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[0]));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(FdFiles[0]) Shl 16, 0);
 End;
 FdRes := '';
 R := PmModal(FdFr, FdEf);
 If (R = 1) And (FdRes <> '') Then Begin
  FN := FdRes;
  FileDialog := True;
 End;
End;

Function FileExistsM(Const FN: String): Boolean;
Var SR: SearchRec;
Begin
 FindFirst(FN, AnyFile, SR);
 FileExistsM := (DosError = 0) And ((SR.Attr And Directory) = 0);
End;

{ --- boite a champs (commandes des graphiques) --- }

Const
 FM_MAX = 7;

Var
 FmN : LongInt;
 FmIntro : String;
 FmLab : Array[0..FM_MAX - 1] Of String[32];
 FmVal : Array[0..FM_MAX - 1] Of String;
 FmEf : Array[0..FM_MAX - 1] Of LongInt;
 FmClsDone : Boolean;

Procedure FmRead;
Var K : LongInt;
Begin
 For K := 0 To FmN - 1 Do FmVal[K] := CtlText(FmEf[K]);
End;

Function FmProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 FmProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 12, 10, FmIntro, CLR_DARKBLUE, CLR_PALEGRAY);
    For K := 0 To FmN - 1 Do
     PmText(Hps, Rc[3], 12, 42 + K * 30, FmLab[K], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin FmRead; PmDone(1); End
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR :
   If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then Begin
    FmRead; PmDone(1); FmProc := 1;
   End
   Else FmProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  FmProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function FormDialog(Const Title, OkCap : String) : Boolean;
Var W, H, K, Fr, Cl, Y : LongInt;
Begin
 FormDialog := False;
 If OsClient = 0 Then Exit;
 If Not FmClsDone Then Begin
  FmClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MATHFORM'), LongInt(@FmProc), 0, 0);
 End;
 W := 440; H := 40 + FmN * 30 + 50;
 Fr := PmOpenBox('MATHFORM', Title, W, H, 0, Cl);
 If Fr = 0 Then Exit;
 For K := 0 To FmN - 1 Do Begin
  Y := H - (40 + K * 30) - 20;
  FmEf[K] := WinCreateWindow(Cl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
    176, Y, W - 188, 20, Cl, HWND_TOP, ID_FORM + K, 0, 0);
  Dummy := WinSendMsg(FmEf[K], EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(FmEf[K], OsZ(FmVal[K]));
 End;
 Dummy := WinSendMsg(FmEf[0], EM_SETSEL, Length(FmVal[0]) Shl 16, 0);
 Dummy := MkButton(Cl, W - 212, 10, 96, 26, ID_POK, OkCap, True);
 Dummy := MkButton(Cl, W - 108, 10, 96, 26, ID_PCANCEL, 'Annuler', False);
 FormDialog := PmModal(Fr, FmEf[0]) = 1;
End;


{ --- palettes --- }
{ Une grille de boutons ; un bouton insere son modele a la position du
  curseur de la cellule courante (` : place du curseur apres
  l'insertion). La boite reste ouverte jusqu'a Fermer. }

Const
 PAL_COLS = 4;
 PAL_MAX = 32;

Var
 PalN : LongInt;
 PalCap : Array[0..PAL_MAX - 1] Of String[16];
 PalIns : Array[0..PAL_MAX - 1] Of String[48];
 PalClsDone : Boolean;
 PalLast : String;

Procedure PalAdd(Const Cap, Ins: String);
Begin
 If PalN >= PAL_MAX Then Exit;
 PalCap[PalN] := Cap; PalIns[PalN] := Ins;
 Inc(PalN);
End;

Procedure PalLoad(Set_: LongInt);
Begin
 PalN := 0;
 Case Set_ Of
  0: Begin { BasicMath }
      PalAdd('a + b', '` + '); PalAdd('a - b', '` - '); PalAdd('a * b', '` * ');
      PalAdd('a / b', '` / '); PalAdd('a ^ b', '^`'); PalAdd('n !', '!`');
      PalAdd('( )', '(`)'); PalAdd('{ , }', '{`}');
      PalAdd('Sqrt[ ]', 'Sqrt[`]'); PalAdd('Abs[ ]', 'Abs[`]');
      PalAdd('N[ ]', 'N[`]'); PalAdd('Round[ ]', 'Round[`]');
      PalAdd('Floor[ ]', 'Floor[`]'); PalAdd('Ceiling[ ]', 'Ceiling[`]');
      PalAdd('Mod[a, b]', 'Mod[`, ]'); PalAdd('Quotient', 'Quotient[`, ]');
      PalAdd('GCD[a, b]', 'GCD[`, ]'); PalAdd('LCM[a, b]', 'LCM[`, ]');
      PalAdd('Min[ ]', 'Min[`]'); PalAdd('Max[ ]', 'Max[`]');
      PalAdd('==', ' == `'); PalAdd('!=', ' != `'); PalAdd('<=', ' <= `');
      PalAdd('>=', ' >= `'); PalAdd('x = a', ' = `'); PalAdd('Pi', 'Pi`');
      PalAdd('E', 'E`'); PalAdd('Factorial', 'Factorial[`]');
     End;
  1: Begin { symboles grecs et constantes }
      PalAdd('Pi = 3,14159', 'Pi`'); PalAdd('E = 2,71828', 'E`');
      PalAdd('True', 'True`'); PalAdd('False', 'False`');
      PalAdd('alpha', 'alpha`'); PalAdd('beta', 'beta`');
      PalAdd('gamma', 'gamma`'); PalAdd('delta', 'delta`');
      PalAdd('epsilon', 'epsilon`'); PalAdd('zeta', 'zeta`');
      PalAdd('eta', 'eta`'); PalAdd('theta', 'theta`');
      PalAdd('kappa', 'kappa`'); PalAdd('lambda', 'lambda`');
      PalAdd('mu', 'mu`'); PalAdd('nu', 'nu`'); PalAdd('xi', 'xi`');
      PalAdd('rho', 'rho`'); PalAdd('sigma', 'sigma`'); PalAdd('tau', 'tau`');
      PalAdd('phi', 'phi`'); PalAdd('chi', 'chi`'); PalAdd('psi', 'psi`');
      PalAdd('omega', 'omega`');
     End;
  2: Begin { calcul }
      PalAdd('D[f, x]', 'D[`, x]'); PalAdd('Integrate', 'Integrate[`, x]');
      PalAdd('Integ. a..b', 'Integrate[`, {x, 0, 1}]');
      PalAdd('Sum', 'Sum[`, {i, 1, 10}]'); PalAdd('Product', 'Product[`, {i, 1, 10}]');
      PalAdd('Table', 'Table[`, {i, 1, 10}]');
      PalAdd('Sin[ ]', 'Sin[`]'); PalAdd('Cos[ ]', 'Cos[`]'); PalAdd('Tan[ ]', 'Tan[`]');
      PalAdd('ArcSin[ ]', 'ArcSin[`]'); PalAdd('ArcCos[ ]', 'ArcCos[`]');
      PalAdd('ArcTan[ ]', 'ArcTan[`]'); PalAdd('Sinh[ ]', 'Sinh[`]');
      PalAdd('Cosh[ ]', 'Cosh[`]'); PalAdd('Tanh[ ]', 'Tanh[`]');
      PalAdd('Exp[ ]', 'Exp[`]'); PalAdd('Log[ ]', 'Log[`]');
      PalAdd('Log10[ ]', 'Log10[`]'); PalAdd('Log2[ ]', 'Log2[`]');
      PalAdd('Plot', 'Plot[`, {x, 0, 2*Pi}]'); PalAdd('ListPlot', 'ListPlot[{`}]');
      PalAdd('ParametricPlot', 'ParametricPlot[{Cos[t], Sin[t]}, {t, 0, 2*Pi}]`');
      PalAdd('Plot3D', 'Plot3D[`, {x, -3, 3}, {y, -3, 3}]');
      PalAdd('ContourPlot', 'ContourPlot[`, {x, -2, 2}, {y, -2, 2}]');
     End;
  3: Begin { algebre }
      PalAdd('Simplify[ ]', 'Simplify[`]'); PalAdd('Expand[ ]', 'Expand[`]');
      PalAdd('Solve', 'Solve[` == 0, x]'); PalAdd('x -> a', ' -> `');
      PalAdd('expr /. r', ' /. `'); PalAdd('expr //. r', ' //. `');
      PalAdd('f[x_] :=', 'f[x_] := `'); PalAdd('If[c, a, b]', 'If[`, , ]');
      PalAdd('a && b', ' && `'); PalAdd('a || b', ' || `'); PalAdd('! a', '!`');
      PalAdd('Hold[ ]', 'Hold[`]'); PalAdd('Range[n]', 'Range[`]');
      PalAdd('Length[ ]', 'Length[`]'); PalAdd('First[ ]', 'First[`]');
      PalAdd('Last[ ]', 'Last[`]'); PalAdd('Part[l, n]', 'Part[`, 1]');
      PalAdd('Append', 'Append[`, ]'); PalAdd('Prepend', 'Prepend[`, ]');
      PalAdd('Map[f, l]', 'Map[`, ]'); PalAdd('Apply[f, l]', 'Apply[`, ]');
      PalAdd('Head[ ]', 'Head[`]'); PalAdd('PrimeQ[ ]', 'PrimeQ[`]');
      PalAdd('IntegerQ[ ]', 'IntegerQ[`]'); PalAdd('NumberQ[ ]', 'NumberQ[`]');
     End;
 End;
End;

Function PalProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Id : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 PalProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    If PalLast <> '' Then
     PmText(Hps, Rc[3], 10, Rc[3] - 30, 'Ins'#130'r'#130' : ' + PalLast, CLR_DARKBLUE, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   Begin
    Id := Lo16(Mp1);
    If (Id = ID_POK) Or (Id = ID_PCANCEL) Then PmDone(1)
    Else If (Id >= ID_PAL) And (Id < ID_PAL + PalN) Then Begin
     CellInsertText(PalIns[Id - ID_PAL]);
     PalLast := PalCap[Id - ID_PAL];
     If Length(PalLast) > 16 Then PalLast := Copy(PalLast, 1, 16);
     Refresh;
     Dummy := WinInvalidateRect(H, 0, 0);
    End;
   End;
  WM_CHAR :
   If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then Begin PmDone(1); PalProc := 1; End
   Else PalProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(1);
 Else
  PalProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure ShowPalette(Set_ : LongInt; Title : String);
Var W, H, K, Fr, Cl, Rows, Bt, X, Y : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not PalClsDone Then Begin
  PalClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MATHPAL'), LongInt(@PalProc), 0, 0);
 End;
 PalLoad(Set_);
 PalLast := '';
 Rows := (PalN + PAL_COLS - 1) Div PAL_COLS;
 W := PAL_COLS * 136 + 12;
 H := Rows * 28 + 12 + 40;
 Fr := PmOpenBox('MATHPAL', Title, W, H, 1, Cl);
 If Fr = 0 Then Exit;
 Bt := 0;
 For K := 0 To PalN - 1 Do Begin
  X := 6 + (K Mod PAL_COLS) * 136;
  Y := H - 8 - (K Div PAL_COLS + 1) * 28;
  Dummy := MkButton(Cl, X, Y, 132, 24, ID_PAL + K, PalCap[K], False);
 End;
 Bt := MkButton(Cl, W - 104, 8, 96, 26, ID_POK, 'Fermer', True);
 Dummy := PmModal(Fr, Bt);
End;

{ --- aide en ligne : liste des sujets et texte --- }

Const NUM_HELP_TOPICS = 9;
Var
 HelpTopicTitles : Array[0..NUM_HELP_TOPICS-1] Of String[40];
 HelpTopicBody   : Array[0..NUM_HELP_TOPICS-1, 0..23] Of String[60];
 HelpTopicLines  : Array[0..NUM_HELP_TOPICS-1] Of Integer;
 HelpCur, HelpLb : LongInt;
 HelpClsDone : Boolean;

Procedure HT(I: Integer; Const T: String);
Begin HelpTopicTitles[I] := T; HelpTopicLines[I] := 0; End;

Procedure HL(I: Integer; Const L: String);
Begin
 If HelpTopicLines[I] > 23 Then Exit;
 HelpTopicBody[I, HelpTopicLines[I]] := L;
 Inc(HelpTopicLines[I]);
End;

Procedure InitHelp;
Begin
 HT(0, 'Introduction');
 HL(0, 'Math - clone de Mathematica pour OS2-Zero');
 HL(0, '');
 HL(0, 'Tapez une expression dans une cellule Input,');
 HL(0, 'puis appuyez sur Maj+Entr'#130'e (ou Entr'#130'e du');
 HL(0, 'pav'#130' num'#130'rique) pour l'''#130'valuer. Le r'#130'sultat');
 HL(0, 'appara'#140't dans une cellule Output (Out[n]).');
 HL(0, 'Entr'#130'e seule passe '#133' la ligne.');
 HL(0, '');
 HL(0, 'Exemple : 2+3*4             -> Out = 14');
 HL(0, 'Exemple : Plot[Sin[x],{x,0,2*Pi}]');
 HL(0, '');
 HL(0, 'Les menus Graphiques et Palettes ins'#138'rent');
 HL(0, 'les commandes ; Fichier enregistre le carnet');
 HL(0, '(.NB, .M, .WL, .MX, .CDF, .WXF, .NBP, .WDX).');

 HT(1, 'Wolfram Language - Bases');
 HL(1, 'Nombres : 1, 2, 3.14, -1.5e3');
 HL(1, 'Cha'#140'nes : "bonjour"');
 HL(1, 'Listes  : {1, 2, 3}, {a, b, c}');
 HL(1, 'Symboles: x, y, foo');
 HL(1, 'Appels  : f[x, y, z]');
 HL(1, '');
 HL(1, 'Op'#130'rateurs : +, -, *, /, ^, ==, !=, <, >,');
 HL(1, '             <=, >=, &&, ||, !, n!');
 HL(1, 'Affectation: x = 5   ou  f[x_] := x^2');
 HL(1, 'R'#138'gles     : x -> 2, x :> 2');
 HL(1, 'Remplacer  : expr /. r, expr //. r');
 HL(1, 'Formes     : Hold[expr], If[c, a, b]');
 HL(1, '');
 HL(1, 'Le r'#130'sultat est '#130'crit en forme pleine :');
 HL(1, 'a + b donne Plus[a, b].');
 HL(1, '');
 HL(1, 'Remarque (comme la version d''origine) :');
 HL(1, '/. et //. ne sont pas reconnus par');
 HL(1, 'l''analyseur ; f[x_] := ... r'#130'pond');
 HL(1, '"Set: lhs doit etre un symbole".');

 HT(2, 'Fonctions arithm'#130'tiques');
 HL(2, 'Plus[a,b]    ou  a + b');
 HL(2, 'Times[a,b]   ou  a * b');
 HL(2, 'Power[a,b]   ou  a^b');
 HL(2, 'Abs[x]   Sqrt[x]   N[x]');
 HL(2, 'Floor[x] Ceiling[x] Round[x]');
 HL(2, 'Factorial[n] ou n!  (jusqu'''#133' 12!)');
 HL(2, 'GCD[a,b]  LCM[a,b]  Mod[a,b]  Quotient[a,b]');
 HL(2, 'Min[a,b,...]  Max[a,b,...]');
 HL(2, 'PrimeQ[n]  IntegerQ[x]  NumberQ[x]');
 HL(2, '');
 HL(2, 'Les entiers sont exacts (32 bits) ; un');
 HL(2, 'nombre avec un point est un r'#130'el.');

 HT(3, 'Trigonom'#130'trie, Exp, Log');
 HL(3, 'Sin[x], Cos[x], Tan[x]');
 HL(3, 'ArcSin[x], ArcCos[x], ArcTan[x]');
 HL(3, 'Sinh[x], Cosh[x], Tanh[x]');
 HL(3, 'Exp[x], Log[x], Log10[x], Log2[x]');
 HL(3, 'Constantes : Pi (=3.14159), E (=2.71828)');

 HT(4, 'Listes');
 HL(4, 'Length[lst]   - nombre d''el'#130'ments');
 HL(4, 'First[lst]    - premier '#130'l'#130'ment');
 HL(4, 'Last[lst]     - dernier '#130'l'#130'ment');
 HL(4, 'Part[lst, n]  - n-i'#138'me '#130'l'#130'ment');
 HL(4, 'Range[n]      - {1,2,...,n}');
 HL(4, 'Range[a,b]    - {a,...,b}');
 HL(4, 'Range[a,b,s]  - pas s');
 HL(4, 'Append[lst,x], Prepend[lst,x]');
 HL(4, 'Map[f, lst], Apply[f, lst], Head[expr]');
 HL(4, 'Table[expr, {i, a, b}]');
 HL(4, 'Sum[expr, {i, a, b}], Product[...]');

 HT(5, 'Calcul symbolique');
 HL(5, 'D[expr, x]             - d'#130'riv'#130'e');
 HL(5, 'Integrate[expr, x]     - primitive');
 HL(5, 'Integrate[expr, {x, a, b}]');
 HL(5, '         - int'#130'grale d'#130'finie (Simpson)');
 HL(5, 'Simplify[expr]         - simplification');
 HL(5, 'Expand[expr]           - d'#130'veloppement');
 HL(5, 'Solve[a*x + b == c, x] - '#130'quation lin'#130'aire');
 HL(5, 'expr /. x -> 2         - remplacement');
 HL(5, '');
 HL(5, 'Exemples :');
 HL(5, '  D[x^3 + 2*x, x]');
 HL(5, '  Integrate[x^2, {x, 0, 3}]');
 HL(5, '  Solve[2*z + 3 == 7, z]');

 HT(6, 'Graphiques');
 HL(6, 'Plot[expr, {var, a, b}]');
 HL(6, '  Trace expr en fonction de var de a '#133' b.');
 HL(6, 'Plot[{f, g}, {x, a, b}] : plusieurs courbes');
 HL(6, 'ListPlot[{y1, y2, ...}]');
 HL(6, 'ParametricPlot[{fx, fy}, {t, a, b}]');
 HL(6, 'Plot3D[f, {x, a, b}, {y, c, d}]');
 HL(6, 'ContourPlot[f, {x, a, b}, {y, c, d}]');
 HL(6, '');
 HL(6, 'Exemples :');
 HL(6, '  Plot[Abs[x], {x, -10, 10}]');
 HL(6, '  Plot[Sin[x], {x, 0, 2*Pi}]');
 HL(6, '  Plot[x^2 - 3*x + 1, {x, -5, 5}]');

 HT(7, 'Raccourcis clavier');
 HL(7, 'F1            - cette aide');
 HL(7, 'F5            - rafra'#140'chir');
 HL(7, 'F10           - barre de menus');
 HL(7, 'Maj+Entr'#130'e    - '#130'valuer la cellule courante');
 HL(7, 'Entr'#130'e        - nouvelle ligne dans la cellule');
 HL(7, 'Ctrl+N        - nouveau carnet');
 HL(7, 'Ctrl+O        - ouvrir');
 HL(7, 'Ctrl+S        - enregistrer');
 HL(7, 'Ctrl+X, C, V  - couper, copier, coller');
 HL(7, 'Ctrl+D        - supprimer la cellule');
 HL(7, 'Ctrl+A        - tout s'#130'lectionner');
 HL(7, 'Ctrl+.        - abandonner le calcul');
 HL(7, 'Pg.pr'#130'c./suiv. - d'#130'filer le carnet');
 HL(7, 'Ctrl+D'#130'but/Fin - premi'#138're/derni'#138're cellule');
 HL(7, 'Alt+F4 / Echap - quitter');

 HT(8, 'A propos');
 HL(8, PROG_TITLE + ' ' + PROG_VERSION);
 HL(8, '');
 HL(8, 'Auteur  : Sylvain Maltais (Gladir)');
 HL(8, 'Web     : https://www.gladir.com/mathix');
 HL(8, '          https://www.gladir.com/os2-0');
 HL(8, '');
 HL(8, 'Portage pour OS2-Zero de MATHEMATICA.PAS');
 HL(8, '(d'#130'p'#147't MATHIX), clone de Mathematica.');
 HL(8, ' - Wolfram Language (arithm., trig., listes,');
 HL(8, '   calcul symbolique, r'#138'gles)');
 HL(8, ' - Plot, ListPlot, ParametricPlot, Plot3D,');
 HL(8, '   ContourPlot');
 HL(8, ' - Carnets .NB, .M, .WL et formats binaires');
 HL(8, '   .MX, .CDF, .WXF, .NBP, .WDX');
End;

Function HelpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 HelpProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Sujets', CLR_PMBLACK, CLR_PALEGRAY);
    I := HelpCur;
    PmText(Hps, Rc[3], 224, 8, HelpTopicTitles[I], CLR_DARKBLUE, CLR_PALEGRAY);
    For K := 0 To HelpTopicLines[I] - 1 Do
     PmText(Hps, Rc[3], 224, 32 + K * PmChH, HelpTopicBody[I, K], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   If (Lo16(Mp1) = ID_HLIST) And (Hi16(Mp1) = LN_SELECT) Then Begin
    I := WinSendMsg(HelpLb, LM_QUERYSELECTION, -1, 0);
    If (I >= 0) And (I < NUM_HELP_TOPICS) And (I <> HelpCur) Then Begin
     HelpCur := I;
     Dummy := WinInvalidateRect(H, 0, 0);
    End;
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : HelpProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(1);
 Else
  HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure ShowHelp(StartTopic: Integer);
Var W, H, K, Fr, Cl, Bt : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not HelpClsDone Then Begin
  HelpClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('MATHHELP'), LongInt(@HelpProc), 0, 0);
 End;
 HelpCur := StartTopic;
 W := 616; H := 420;
 Fr := PmOpenBox('MATHHELP', 'Aide de Math', W, H, 0, Cl);
 If Fr = 0 Then Exit;
 HelpLb := WinCreateWindow(Cl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   8, 44, 208, H - 44 - 30, Cl, HWND_TOP, ID_HLIST, 0, 0);
 For K := 0 To NUM_HELP_TOPICS - 1 Do
  Dummy := WinSendMsg(HelpLb, LM_INSERTITEM, -1, OsZ(HelpTopicTitles[K]));
 Dummy := WinSendMsg(HelpLb, LM_SELECTITEM, StartTopic, 1);
 Bt := MkButton(Cl, W - 104, 8, 96, 26, ID_POK, 'Fermer', True);
 Dummy := PmModal(Fr, HelpLb);
End;

Procedure ShowAbout;
Begin
 TdClear;
 TdAdd('#' + PROG_TITLE + ' ' + PROG_VERSION);
 TdAdd('Clone de Mathematica pour OS2-Zero (dossier Science)');
 TdAdd('Portage de MATHEMATICA.PAS du d'#130'p'#147't MATHIX');
 TdAdd('');
 TdAdd('Auteur : Sylvain Maltais (Gladir)');
 TdAdd('https://www.gladir.com/mathix');
 TdAdd('https://www.gladir.com/os2-0');
 TdAdd('');
 TdAdd('#Noyau');
 TdAdd('Wolfram Language : arithm'#130'tique exacte, fonctions,');
 TdAdd('listes, D, Integrate, Simplify, Expand, Solve,');
 TdAdd('r'#138'gles de remplacement ; Plot, ListPlot,');
 TdAdd('ParametricPlot, Plot3D, ContourPlot.');
 TdAdd('Carnets : .NB .M .WL .MX .CDF .WXF .NBP .WDX');
 TdAdd('');
 TdAdd('Compil'#130' par OS2PC (Pascal) pour Presentation Manager.');
 TdShow('A propos de Math');
End;

{ --------------------------------------------------------------------- }
{ Presse-papiers                                                        }
{ --------------------------------------------------------------------- }

Var ClipLen : LongInt;

Procedure ClipAdd(Const S: String);
Var K: LongInt;
Begin
 For K := 1 To Length(S) Do
  If ClipLen < CLIP_MAX Then Begin ClipBuf[ClipLen] := Ord(S[K]); Inc(ClipLen); End;
End;

Function AnySelected: Boolean;
Var I: Integer;
Begin
 AnySelected := False;
 For I := 0 To NB^.CellCount - 1 Do
  If NB^.Cells[I].Selected Then AnySelected := True;
End;

{ copie le texte des cellules selectionnees (sinon la cellule courante) }
Procedure DoCopy;
Var I, L: Integer; Sel, First: Boolean;
Begin
 ClipLen := 0;
 Sel := AnySelected;
 First := True;
 For I := 0 To NB^.CellCount - 1 Do
  If (Sel And NB^.Cells[I].Selected) Or ((Not Sel) And (I = NB^.Current)) Then Begin
   If Not First Then ClipAdd(#13#10);
   First := False;
   For L := 0 To NB^.Cells[I].LineCount - 1 Do Begin
    If L > 0 Then ClipAdd(#13#10);
    ClipAdd(NB^.Cells[I].Lines[L]);
   End;
  End;
 ClipBuf[ClipLen] := 0;
 If WinOpenClipbrd(OsHab) <> 0 Then Begin
  Dummy := WinEmptyClipbrd(OsHab);
  { CF_TEXT, CFI_POINTER : PM copie le texte }
  Dummy := WinSetClipbrdData(OsHab, LongInt(@ClipBuf), CF_TEXT, CFI_POINTER);
  Dummy := WinCloseClipbrd(OsHab);
 End;
 StatusMsg := 'Copi'#130' dans le presse-papiers';
End;

Procedure DoDeleteCells;
Var I: Integer;
Begin
 If AnySelected Then Begin
  I := 0;
  While I < NB^.CellCount Do
   If NB^.Cells[I].Selected Then NB_DeleteCell(I) Else Inc(I);
 End
 Else NB_DeleteCell(NB^.Current);
 NB^.Modified := True;
End;

Procedure DoCut;
Begin
 DoCopy;
 DoDeleteCells;
 StatusMsg := 'Coup'#130' dans le presse-papiers';
End;

Procedure DoPaste;
Var A, N: LongInt; S: String;
Begin
 If WinOpenClipbrd(OsHab) = 0 Then Exit;
 A := WinQueryClipbrdData(OsHab, CF_TEXT);
 If A <> 0 Then Begin
  N := 0; S := '';
  While (N < CLIP_MAX) And (RdB(A + N) <> 0) Do Begin
   S := S + Chr(RdB(A + N));
   If Length(S) = 250 Then Begin CellInsertText(S); S := ''; End;
   Inc(N);
  End;
  If S <> '' Then CellInsertText(S);
 End;
 Dummy := WinCloseClipbrd(OsHab);
End;

Procedure ClearSelection;
Var I: Integer;
Begin
 For I := 0 To NB^.CellCount - 1 Do NB^.Cells[I].Selected := False;
End;

{ --------------------------------------------------------------------- }
{ Commandes du menu Fichier                                             }
{ --------------------------------------------------------------------- }

Procedure SetTitle;
Var S: String; K: Integer;
Begin
 S := NB^.FileName;
 K := Length(S);
 While (K > 0) And (S[K] <> '\') And (S[K] <> '/') And (S[K] <> ':') Do Dec(K);
 S := Copy(S, K + 1, 255);
 If S = '' Then CurTitle := PROG_TITLE Else CurTitle := PROG_TITLE + ' - ' + S;
 If OsFrame <> 0 Then Dummy := WinSetWindowText(OsFrame, OsZ(CurTitle));
End;

Procedure AfterLoad;
Begin
 If NB^.CellCount = 0 Then NB_AddCell(CELLT_INPUT);
 NB^.Current := 0; NB^.CursorLine := 0; NB^.CursorCol := 0;
 NB^.ScrollY := 0;
 SetTitle;
End;

Procedure DoSaveAs; Forward;

Procedure DoSave;
Begin
 If NB^.FileName = '' Then DoSaveAs
 Else Begin
  EvalErrFlag := False; EvalErrMsg := '';
  If Not SaveNotebook(NB^.FileName) Then
   Dummy := PmBox('Erreur', #144'chec de la sauvegarde de ' + NB^.FileName + '. ' + EvalErrMsg,
                  MB_OK Or MB_ICONEXCLAMATION)
  Else StatusMsg := 'Enregistr'#130' : ' + NB^.FileName;
 End;
 SetTitle;
End;

Procedure DoSaveAs;
Var FN: String;
Begin
 FN := NB^.FileName;
 If FN = '' Then FN := 'pasnom.NB';
 If FileDialog('Enregistrer sous', '*.NB;*.M;*.WL;*.MX;*.CDF;*.WXF;*.NBP', True, FN) Then Begin
  If ExtensionOf(FN) = '' Then FN := FN + '.NB';
  If FileExistsM(FN) Then
   If PmBox('Enregistrer sous', 'Le fichier ' + FN + ' existe d'#130'j'#133'. Le remplacer ?',
            MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  EvalErrFlag := False; EvalErrMsg := '';
  If Not SaveNotebook(FN) Then
   Dummy := PmBox('Erreur', #144'chec de la sauvegarde de ' + FN + '. ' + EvalErrMsg,
                  MB_OK Or MB_ICONEXCLAMATION)
  Else StatusMsg := 'Enregistr'#130' : ' + FN;
  SetTitle;
 End;
End;

{ True si on peut abandonner le carnet courant }
Function CanDiscard(Const Title: String): Boolean;
Var R: LongInt;
Begin
 CanDiscard := True;
 If Not NB^.Modified Then Exit;
 R := PmBox(Title, 'Le carnet a '#130't'#130' modifi'#130'. L''enregistrer avant de continuer ?',
            MB_YESNOCANCEL Or MB_ICONQUESTION);
 If R = MBID_YES Then Begin
  DoSave;
  CanDiscard := Not NB^.Modified;
 End
 Else If R <> MBID_NO Then CanDiscard := False;
End;

Procedure DoNewNotebook;
Begin
 If Not CanDiscard('Nouveau') Then Exit;
 NB_Init; NB_AddCell(CELLT_INPUT);
 AfterLoad;
 StatusMsg := 'Nouveau carnet';
End;

Procedure DoOpenFile(Const Title, Mask: String);
Var FN: String; Ok: Boolean;
Begin
 If Not CanDiscard(Title) Then Exit;
 FN := '';
 If FileDialog(Title, Mask, False, FN) Then Begin
  QuietBegin;
  Ok := LoadNotebook(FN);
  QuietEnd;
  If Not Ok Then Begin
   If NB^.CellCount = 0 Then NB_AddCell(CELLT_INPUT);
   Dummy := PmBox('Erreur', 'Impossible de lire le fichier ' + FN + '.', MB_OK Or MB_ICONEXCLAMATION);
  End
  Else StatusMsg := 'Ouvert : ' + FN;
  AfterLoad;
 End;
End;

{ Exporter .WL : script des cellules d'entree ; le carnet garde son nom }
Procedure DoExport;
Var FN, OldFN: String; OldMod: Boolean; K: Integer;
Begin
 FN := NB^.FileName;
 If FN = '' Then FN := 'pasnom.WL'
 Else Begin
  K := Length(FN);
  While (K > 0) And (FN[K] <> '.') And (FN[K] <> '\') Do Dec(K);
  If (K > 0) And (FN[K] = '.') Then FN := Copy(FN, 1, K - 1);
  FN := FN + '.WL';
 End;
 If FileDialog('Exporter .WL', '*.WL;*.M', True, FN) Then Begin
  If ExtensionOf(FN) = '' Then FN := FN + '.WL';
  If FileExistsM(FN) Then
   If PmBox('Exporter', 'Le fichier ' + FN + ' existe d'#130'j'#133'. Le remplacer ?',
            MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  OldFN := NB^.FileName; OldMod := NB^.Modified;
  EvalErrFlag := False; EvalErrMsg := '';
  If Not SaveNotebook(FN) Then
   Dummy := PmBox('Erreur', #144'chec de l''exportation vers ' + FN + '. ' + EvalErrMsg,
                  MB_OK Or MB_ICONEXCLAMATION)
  Else StatusMsg := 'Export'#130' : ' + FN;
  NB^.FileName := OldFN; NB^.Modified := OldMod;
 End;
End;

Procedure QuitNow;
Begin
 AppDone := True;
 Dummy := WinPostMsg(OsClient, WM_QUIT, 0, 0);
End;

Procedure DoQuit;
Begin
 If CanDiscard('Quitter') Then QuitNow;
End;

{ --------------------------------------------------------------------- }
{ Commandes des menus Insertion, Graphiques, Fenetre                    }
{ --------------------------------------------------------------------- }

Procedure DoInsertCell(K: Byte; Const S: String);
Var C: Integer;
Begin
 C := NB_InsertCell(NB^.Current + 1, K);
 If C < 0 Then Exit;
 NB_SetLine(C, 0, S);
 NB^.CursorCol := Length(S);
 NB^.Modified := True;
End;

{ nouvelle cellule d'entree apres la cellule courante et ses sorties,
  puis evaluation }
Procedure InsertAndEval(Const S: String);
Var J, C: Integer;
Begin
 J := NB^.Current + 1;
 While (J < NB^.CellCount) And ((NB^.Cells[J].Kind = CELLT_OUTPUT) Or
       (NB^.Cells[J].Kind = CELLT_GRAPHICS) Or (NB^.Cells[J].Kind = CELLT_MESSAGE)) Do Inc(J);
 If (NB^.Current >= 0) And (NB^.Cells[NB^.Current].Kind = CELLT_INPUT) And
    (TrimStr(NB_CellText(NB^.Current)) = '') Then C := NB^.Current
 Else C := NB_InsertCell(J, CELLT_INPUT);
 If C < 0 Then Exit;
 NB^.Current := C;
 NB^.Cells[C].LineCount := 1;
 NB_SetLine(C, 0, S);
 NB^.CursorLine := 0; NB^.CursorCol := Length(S);
 NB^.Modified := True;
 Refresh;
 EvaluateCurrentCell;
 Refresh;
End;

Var
 GPlotV : Array[0..3] Of String;
 G3DV, GConV : Array[0..6] Of String;
 GListV : String;

Procedure FmSet(K: LongInt; Const Lab, V: String);
Begin
 FmLab[K] := Lab; FmVal[K] := V;
End;

Procedure DoGraphics(Id: LongInt);
Var K: LongInt;
Begin
 Case Id Of
  CM_GPLOT: Begin
    FmN := 4; FmIntro := 'Plot[f, {x, min, max}] : courbe de f';
    FmSet(0, 'Fonction f :', GPlotV[0]); FmSet(1, 'Variable :', GPlotV[1]);
    FmSet(2, 'Minimum :', GPlotV[2]); FmSet(3, 'Maximum :', GPlotV[3]);
    If FormDialog('Plot', 'Tracer') Then Begin
     For K := 0 To 3 Do GPlotV[K] := FmVal[K];
     InsertAndEval('Plot[' + FmVal[0] + ', {' + FmVal[1] + ', ' + FmVal[2] + ', ' + FmVal[3] + '}]');
    End;
   End;
  CM_GPLOT3D, CM_GCONTOUR: Begin
    FmN := 7;
    If Id = CM_GPLOT3D Then Begin
     FmIntro := 'Plot3D[f, {x, a, b}, {y, c, d}] : surface';
     For K := 0 To 6 Do FmVal[K] := G3DV[K];
    End Else Begin
     FmIntro := 'ContourPlot[f, {x, a, b}, {y, c, d}]';
     For K := 0 To 6 Do FmVal[K] := GConV[K];
    End;
    FmLab[0] := 'Fonction f :';
    FmLab[1] := 'Variable 1 :'; FmLab[2] := 'Minimum 1 :'; FmLab[3] := 'Maximum 1 :';
    FmLab[4] := 'Variable 2 :'; FmLab[5] := 'Minimum 2 :'; FmLab[6] := 'Maximum 2 :';
    If Id = CM_GPLOT3D Then K := Ord(FormDialog('Plot3D', 'Tracer'))
    Else K := Ord(FormDialog('ContourPlot', 'Tracer'));
    If K <> 0 Then Begin
     If Id = CM_GPLOT3D Then Begin
      For K := 0 To 6 Do G3DV[K] := FmVal[K];
      InsertAndEval('Plot3D[' + FmVal[0] + ', {' + FmVal[1] + ', ' + FmVal[2] + ', ' + FmVal[3] +
                    '}, {' + FmVal[4] + ', ' + FmVal[5] + ', ' + FmVal[6] + '}]');
     End Else Begin
      For K := 0 To 6 Do GConV[K] := FmVal[K];
      InsertAndEval('ContourPlot[' + FmVal[0] + ', {' + FmVal[1] + ', ' + FmVal[2] + ', ' + FmVal[3] +
                    '}, {' + FmVal[4] + ', ' + FmVal[5] + ', ' + FmVal[6] + '}]');
     End;
    End;
   End;
  CM_GLIST: Begin
    FmN := 1; FmIntro := 'ListPlot[{y1, y2, ...}] : nuage de points';
    FmSet(0, 'Donn'#130'es :', GListV);
    If FormDialog('ListPlot', 'Tracer') Then Begin
     GListV := FmVal[0];
     InsertAndEval('ListPlot[' + FmVal[0] + ']');
    End;
   End;
 End;
End;


{ --------------------------------------------------------------------- }
{ Barre de menus d'OS/2                                                 }
{ --------------------------------------------------------------------- }
{ Les huit menus de la version d'origine, construits en memoire puis
  donnes a WinCreateMenu. }

Procedure MnB(V : LongInt);
Begin
 MenuT[MenuLen] := V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
 MnB(V And 255);
 MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
 MnOpen := MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
 WrW(LongInt(@MenuT) + H, MenuLen - H);
 WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure BuildMenuBar;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_NEW, '~Nouveau'#9'Ctrl+N');
 MnItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...'#9'Ctrl+O');
 MnItem(MIS_SEPARATOR, 0, 951, '');
 MnItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer'#9'Ctrl+S');
 MnItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
 MnItem(MIS_SEPARATOR, 0, 952, '');
 MnItem(MIS_TEXT, 0, CM_IMPORT, '~Importer un script .M...');
 MnItem(MIS_TEXT, 0, CM_EXPORT, 'E~xporter en .WL...');
 MnItem(MIS_SEPARATOR, 0, 953, '');
 MnItem(MIS_TEXT, 0, CM_QUIT, '~Quitter'#9'Alt+F4');
 MnClose(H1, 10);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, #144'~dition');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_CUT, 'Co~uper'#9'Ctrl+X');
 MnItem(MIS_TEXT, 0, CM_COPY, '~Copier'#9'Ctrl+C');
 MnItem(MIS_TEXT, 0, CM_PASTE, 'C~oller'#9'Ctrl+V');
 MnItem(MIS_SEPARATOR, 0, 954, '');
 MnItem(MIS_TEXT, 0, CM_DELCELL, '~Supprimer la cellule'#9'Ctrl+D');
 MnItem(MIS_TEXT, 0, CM_SELALL, '~Tout s'#130'lectionner'#9'Ctrl+A');
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Insertion');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_INSINPUT, 'Cellule ~Input');
 MnItem(MIS_TEXT, 0, CM_INSTEXT, 'Cellule ~Text');
 MnItem(MIS_TEXT, 0, CM_INSTITLE, 'Cellule T~itle');
 MnItem(MIS_SEPARATOR, 0, 955, '');
 MnItem(MIS_TEXT, 0, CM_PAGEBRK, '~Saut de page');
 MnClose(H1, 5);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, #144'~valuation');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_EVALCELL, #144'valuer la ~cellule'#9'Maj+Entr'#130'e');
 MnItem(MIS_TEXT, 0, CM_EVALALL, #144'valuer le ~carnet');
 MnItem(MIS_SEPARATOR, 0, 956, '');
 MnItem(MIS_TEXT, 0, CM_CLEAROUT, '~Effacer les sorties');
 MnItem(MIS_TEXT, 0, CM_RESETK, '~R'#130'initialiser le noyau');
 MnItem(MIS_TEXT, 0, CM_ABORT, '~Abandonner'#9'Ctrl+.');
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, '~Graphiques');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_GPLOT, '~Plot...');
 MnItem(MIS_TEXT, 0, CM_GPLOT3D, 'Plot~3D...');
 MnItem(MIS_TEXT, 0, CM_GCONTOUR, '~ContourPlot...');
 MnItem(MIS_TEXT, 0, CM_GLIST, '~ListPlot...');
 MnClose(H1, 4);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, '~Palettes');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_PBASIC, '~BasicMath...');
 MnItem(MIS_TEXT, 0, CM_PGREEK, '~Symboles grecs...');
 MnItem(MIS_TEXT, 0, CM_PCALC, '~Calcul...');
 MnItem(MIS_TEXT, 0, CM_PALG, '~Alg'#138'bre...');
 MnClose(H1, 4);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 907, 'Fe~n'#136'tre');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_REFRESH, '~Rafra'#140'chir'#9'F5');
 MnItem(MIS_TEXT, 0, CM_SCRUP, 'D'#130'filer vers le ~haut'#9'Pg.pr'#130'c.');
 MnItem(MIS_TEXT, 0, CM_SCRDN, 'D'#130'filer vers le ~bas'#9'Pg.suiv.');
 MnClose(H1, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 908, '~Aide');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_HELPDOC, '~Documentation'#9'F1');
 MnItem(MIS_TEXT, 0, CM_HELPWL, '~Wolfram Language');
 MnItem(MIS_TEXT, 0, CM_HELPKEYS, '~Raccourcis clavier');
 MnItem(MIS_SEPARATOR, 0, 957, '');
 MnItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Math...');
 MnClose(H1, 5);
 MnClose(H0, 8);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ choix grises, mis a jour a l'ouverture des menus : pendant un calcul,
  seuls Abandonner et Quitter restent actifs }
Procedure MenuInit;
Const
 AllIds : Array[0..35] Of LongInt = (
  CM_NEW, CM_OPEN, CM_SAVE, CM_SAVEAS, CM_IMPORT, CM_EXPORT,
  CM_CUT, CM_COPY, CM_PASTE, CM_DELCELL, CM_SELALL,
  CM_INSINPUT, CM_INSTEXT, CM_INSTITLE, CM_PAGEBRK,
  CM_EVALCELL, CM_EVALALL, CM_CLEAROUT, CM_RESETK,
  CM_GPLOT, CM_GPLOT3D, CM_GCONTOUR, CM_GLIST,
  CM_PBASIC, CM_PGREEK, CM_PCALC, CM_PALG,
  CM_REFRESH, CM_SCRUP, CM_SCRDN,
  CM_HELPDOC, CM_HELPWL, CM_HELPKEYS, CM_ABOUT, CM_QUIT, CM_QUIT);
Var K, Cur : LongInt; HasOut : Boolean;
Begin
 For K := 0 To 35 Do MnAttr(AllIds[K], MIA_DISABLED, Busy And (AllIds[K] <> CM_QUIT));
 MnAttr(CM_ABORT, MIA_DISABLED, Not Busy);
 If Busy Then Exit;
 Cur := NB^.Current;
 MnAttr(CM_EVALCELL, MIA_DISABLED, (Cur < 0) Or (NB^.Cells[Cur].Kind <> CELLT_INPUT));
 HasOut := False;
 For K := 0 To NB^.CellCount - 1 Do
  If (NB^.Cells[K].Kind = CELLT_OUTPUT) Or (NB^.Cells[K].Kind = CELLT_GRAPHICS) Or
     (NB^.Cells[K].Kind = CELLT_MESSAGE) Then HasOut := True;
 MnAttr(CM_CLEAROUT, MIA_DISABLED, Not HasOut);
 MnAttr(CM_SCRUP, MIA_DISABLED, NB^.ScrollY <= 0);
 MnAttr(CM_SCRDN, MIA_DISABLED, NB^.ScrollY >= ScrollMax);
End;

{ --------------------------------------------------------------------- }
{ Commandes                                                             }
{ --------------------------------------------------------------------- }

Procedure Command(Id : LongInt);
Var K : LongInt;
Begin
 If Busy Then Begin
  If Id = CM_ABORT Then AbortReq := True
  Else If Id = CM_QUIT Then Begin AbortReq := True; CloseReq := True; End;
  Exit;
 End;
 Case Id Of
  CM_NEW : DoNewNotebook;
  CM_OPEN : DoOpenFile('Ouvrir un carnet', '*.NB;*.M;*.WL;*.MX;*.CDF;*.WXF;*.NBP;*.WDX');
  CM_SAVE : DoSave;
  CM_SAVEAS : DoSaveAs;
  CM_IMPORT : DoOpenFile('Importer un script .M', '*.M;*.WL');
  CM_EXPORT : DoExport;
  CM_QUIT : Begin DoQuit; Exit; End;
  CM_CUT : DoCut;
  CM_COPY : DoCopy;
  CM_PASTE : DoPaste;
  CM_DELCELL : Begin NB_DeleteCell(NB^.Current); NB^.Modified := True; End;
  CM_SELALL : For K := 0 To NB^.CellCount - 1 Do NB^.Cells[K].Selected := True;
  CM_INSINPUT : DoInsertCell(CELLT_INPUT, '');
  CM_INSTEXT : DoInsertCell(CELLT_TEXT, '');
  CM_INSTITLE : DoInsertCell(CELLT_TEXT, '');
  CM_PAGEBRK : DoInsertCell(CELLT_TEXT,
    '----------------------------------------------------------------------');
  CM_EVALCELL : DoEvalCell;
  CM_EVALALL : DoEvalAll;
  CM_CLEAROUT : DoClearOutputs;
  CM_RESETK : Begin DoResetKernel; StatusMsg := 'Noyau r'#130'initialis'#130; End;
  CM_ABORT : ;
  CM_GPLOT, CM_GPLOT3D, CM_GCONTOUR, CM_GLIST : DoGraphics(Id);
  CM_PBASIC : ShowPalette(0, 'BasicMath');
  CM_PGREEK : ShowPalette(1, 'Symboles grecs');
  CM_PCALC : ShowPalette(2, 'Calcul');
  CM_PALG : ShowPalette(3, 'Alg'#138'bre');
  CM_REFRESH : ;
  CM_SCRUP : Begin
    Dec(NB^.ScrollY, 80); If NB^.ScrollY < 0 Then NB^.ScrollY := 0;
    FullRedraw; Exit;
   End;
  CM_SCRDN : Begin Inc(NB^.ScrollY, 80); FullRedraw; Exit; End;
  CM_HELPDOC : ShowHelp(0);
  CM_HELPWL : ShowHelp(1);
  CM_HELPKEYS : ShowHelp(7);
  CM_ABOUT : ShowAbout;
 End;
 Refresh;
 If CloseReq Then Begin CloseReq := False; DoQuit; End;
End;

{ --------------------------------------------------------------------- }
{ Clavier et souris                                                     }
{ --------------------------------------------------------------------- }

Procedure ClampCursor;
Var I: Integer;
Begin
 I := NB^.Current;
 If (I < 0) Or (I >= NB^.CellCount) Then Exit;
 If NB^.CursorLine >= NB^.Cells[I].LineCount Then NB^.CursorLine := NB^.Cells[I].LineCount - 1;
 If NB^.CursorLine < 0 Then NB^.CursorLine := 0;
 If NB^.CursorCol > Length(NB^.Cells[I].Lines[NB^.CursorLine]) Then
  NB^.CursorCol := Length(NB^.Cells[I].Lines[NB^.CursorLine]);
 If NB^.CursorCol < 0 Then NB^.CursorCol := 0;
End;

Procedure MoveUp;
Begin
 If NB^.CursorLine > 0 Then Dec(NB^.CursorLine)
 Else If NB^.Current > 0 Then Begin
  Dec(NB^.Current);
  NB^.CursorLine := NB^.Cells[NB^.Current].LineCount - 1;
  If NB^.CursorLine < 0 Then NB^.CursorLine := 0;
 End;
 ClampCursor;
End;

Procedure MoveDown;
Begin
 If NB^.CursorLine < NB^.Cells[NB^.Current].LineCount - 1 Then
  Inc(NB^.CursorLine)
 Else If NB^.Current < NB^.CellCount - 1 Then Begin
  Inc(NB^.Current); NB^.CursorLine := 0;
 End;
 ClampCursor;
End;

{ False : touche laissee a PM (Alt+lettre pour les menus, F10...) }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, I : LongInt; Shift, Ctrl : Boolean;
Begin
 KeyChar := True;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Begin KeyChar := False; Exit; End;
 If (Fl And KC_ALT) <> 0 Then Begin KeyChar := False; Exit; End;
 Shift := (Fl And KC_SHIFT) <> 0;
 Ctrl := (Fl And KC_CTRL) <> 0;
 { pendant un calcul : seuls Echap et Ctrl+. (abandon) }
 If Busy Then Begin
  If (((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC)) Or (Ctrl And (Ch = Ord('.'))) Then
   AbortReq := True;
  Exit;
 End;
 If (Fl And KC_VIRTUALKEY) <> 0 Then Begin
  Case Vk Of
   VK_NEWLINE : Begin
     If Shift Then DoEvalCell
     Else Begin CellNewline; Refresh; End;
     Exit;
    End;
   VK_ENTER : Begin DoEvalCell; Exit; End;
   VK_BACKSPACE : Begin CellBackspace; Refresh; Exit; End;
   VK_DELETE : Begin
     If Shift Then Command(CM_CUT)
     Else Begin CellDelete; Refresh; End;
     Exit;
    End;
   VK_INSERT : Begin
     If Shift Then Command(CM_PASTE)
     Else If Ctrl Then Command(CM_COPY);
     Exit;
    End;
   VK_TAB : Begin
     If Not Ctrl Then Begin CellInsertChar(' '); CellInsertChar(' '); Refresh; End;
     Exit;
    End;
   VK_ESC : Begin DoQuit; Exit; End;
   VK_F1 : Begin Command(CM_HELPDOC); Exit; End;
   VK_F5 : Begin FullRedraw; Exit; End;
   VK_UP : Begin MoveUp; Refresh; Exit; End;
   VK_DOWN : Begin MoveDown; Refresh; Exit; End;
   VK_LEFT : Begin
     If NB^.CursorCol > 0 Then Dec(NB^.CursorCol)
     Else If NB^.CursorLine > 0 Then Begin
      Dec(NB^.CursorLine); NB^.CursorCol := 255; ClampCursor;
     End;
     Refresh; Exit;
    End;
   VK_RIGHT : Begin
     I := NB^.Current;
     If NB^.CursorCol < Length(NB^.Cells[I].Lines[NB^.CursorLine]) Then Inc(NB^.CursorCol)
     Else If NB^.CursorLine < NB^.Cells[I].LineCount - 1 Then Begin
      Inc(NB^.CursorLine); NB^.CursorCol := 0;
     End;
     Refresh; Exit;
    End;
   VK_HOME : Begin
     If Ctrl Then Begin NB^.Current := 0; NB^.CursorLine := 0; End;
     NB^.CursorCol := 0; Refresh; Exit;
    End;
   VK_END : Begin
     If Ctrl Then Begin
      NB^.Current := NB^.CellCount - 1;
      NB^.CursorLine := NB^.Cells[NB^.Current].LineCount - 1;
     End;
     NB^.CursorCol := 255; ClampCursor; Refresh; Exit;
    End;
   VK_PAGEUP : Begin Command(CM_SCRUP); Exit; End;
   VK_PAGEDOWN : Begin Command(CM_SCRDN); Exit; End;
  End;
 End;
 If Ctrl Then Begin
  If (Ch >= 1) And (Ch <= 26) Then Ch := Ch + 96;
  If (Ch >= Ord('A')) And (Ch <= Ord('Z')) Then Ch := Ch + 32;
  Case Chr(Ch) Of
   'n' : Command(CM_NEW);
   'o' : Command(CM_OPEN);
   's' : Command(CM_SAVE);
   'd' : Command(CM_DELCELL);
   'a' : Command(CM_SELALL);
   'x' : Command(CM_CUT);
   'c' : Command(CM_COPY);
   'v' : Command(CM_PASTE);
   '.' : ;
  Else
   KeyChar := False;
  End;
  Exit;
 End;
 If ((Fl And KC_CHAR) <> 0) And (Ch >= 32) Then Begin
  ClearSelection;
  CellInsertChar(Chr(Ch));
  Refresh;
  Exit;
 End;
 KeyChar := False;
End;

{ clic dans le carnet : cellule courante et position du curseur ; clic
  sur le crochet de droite : selection de la cellule }
Procedure ClickAt(X, Y : LongInt);
Var I, L, Nr, Cols, Row, R, Col, Xt : LongInt; DY, Top, H : LongInt;
Begin
 Y := CLH - 1 - Y;
 If (Y < 0) Or (Y >= NbH) Then Exit;
 DY := Y + NB^.ScrollY;
 Top := 6;
 For I := 0 To NB^.CellCount - 1 Do Begin
  H := CellHeight(I);
  If (DY >= Top - 2) And (DY < Top + H + 2) Then Begin
   If X >= CX2 - 4 Then Begin
    NB^.Cells[I].Selected := Not NB^.Cells[I].Selected;
    NB^.Current := I; NB^.CursorLine := 0; NB^.CursorCol := 0;
    FullRedraw;
    Exit;
   End;
   ClearSelection;
   NB^.Current := I;
   NB^.CursorLine := 0; NB^.CursorCol := 0;
   If CellEditable(I) Then Begin
    Cols := CellCols(I);
    Xt := CX1 + 6 + 8 * Length(CellPrefix(I));
    Row := (DY - Top - CELL_PAD) Div CELL_LINE_H;
    If Row < 0 Then Row := 0;
    Col := (X - Xt + 4) Div 8;
    If Col < 0 Then Col := 0;
    If Col > Cols Then Col := Cols;
    For L := 0 To NB^.Cells[I].LineCount - 1 Do Begin
     Nr := LineRows(I, L, Cols);
     If (Row < Nr) Or (L = NB^.Cells[I].LineCount - 1) Then Begin
      R := Row; If R > Nr - 1 Then R := Nr - 1;
      NB^.CursorLine := L;
      NB^.CursorCol := R * Cols + Col;
      Break;
     End;
     Row := Row - Nr;
    End;
    ClampCursor;
   End;
   FullRedraw;
   Exit;
  End;
  Top := Top + H + 4;
 End;
End;

Procedure Scroll(Dy: LongInt; Absolute: Boolean);
Begin
 If Absolute Then NB^.ScrollY := Dy Else NB^.ScrollY := NB^.ScrollY + Dy;
 If NB^.ScrollY > ScrollMax Then NB^.ScrollY := ScrollMax;
 If NB^.ScrollY < 0 Then NB^.ScrollY := 0;
 FullRedraw;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitNotebook(Hps);
    DrawStatus(Hps);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CHAR :
   Begin
    If KeyChar(Mp1, Mp2) Then ClientProc := 1
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    If CloseReq And Not Busy Then Begin CloseReq := False; DoQuit; End;
   End;
  WM_COMMAND : Command(Lo16(Mp1));
  WM_INITMENU : MenuInit;
  WM_VSCROLL :
   If Not Busy Then
    Case Hi16(Mp2) Of
     SB_LINEUP : Scroll(-16, False);
     SB_LINEDOWN : Scroll(16, False);
     SB_PAGEUP : Scroll(-(NbH - 32), False);
     SB_PAGEDOWN : Scroll(NbH - 32, False);
     SB_SLIDERTRACK, SB_SLIDERPOSITION : Scroll(S16(Mp2) * 8, True);
    End;
  WM_BUTTON1DOWN :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    If Not Busy Then ClickAt(S16(Mp1), S16(Hi16(Mp1)));
    ClientProc := 1;
   End;
  WM_USER :
   If StartMsg <> '' Then Begin
    Dummy := PmBox(PROG_TITLE, StartMsg, MB_OK Or MB_ICONEXCLAMATION);
    StartMsg := '';
   End;
  WM_CLOSE :
   If Busy Then Begin AbortReq := True; CloseReq := True; End
   Else DoQuit;
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;


Var TestDir : String;

Procedure TOut(Const S: String);
Begin Log(S); End;

{ --------------------------------------------------------------------- }
{ Essais automatiques (/TEST)                                           }
{ --------------------------------------------------------------------- }
{ Meme routine que dans la copie d'essai de la version d'origine (Free
  Pascal sous Linux) : chaque expression est analysee, evaluee et le
  resultat ecrit ; puis un petit carnet est enregistre et relu dans
  chaque format de fichier. Les deux sorties doivent etre identiques. }

Const
 TEST_N = 96;
 TestSrc : Array[1..TEST_N] Of String[60] = (
  '2+3*4', '2^10', '7/2', '10!', 'Factorial[12]', 'Factorial[13]',
  'GCD[48, 18]', 'LCM[4, 6]', 'Mod[17, 5]', 'Quotient[17, 5]',
  'Min[3, 1, 2]', 'Max[3, 1, 2]', 'N[Pi]', 'Sqrt[2]', 'Sin[Pi/6]',
  'Cos[0]', 'Exp[1]', 'Log[E]', 'Log10[1000]', 'Log2[8]', 'ArcTan[1]',
  'ArcSin[0.5]', 'Sinh[1]', 'Tanh[0.5]', 'Floor[3.7]', 'Ceiling[3.2]',
  'Round[2.5]', 'Round[3.5]', 'Abs[-7]', '2^-1', '2^40', '3^70000',
  '(-2)^3', '1.5e3', '0.1 + 0.2', '1/3 + 0.0', '123456789012',
  '99999999999', '1.0E15 + 0.3', '12345678901234.5678',
  '123456789012345678.0', '2.0^1000', '-2.0^900', 'Range[5]',
  'Range[2, 10, 3]', 'Length[{1, 2, 3}]', 'First[{a, b, c}]',
  'Last[{a, b, c}]', 'Part[{a, b, c}, 2]', 'Append[{1, 2}, 3]',
  'Prepend[{1, 2}, 0]', 'Map[f, {1, 2, 3}]', 'Apply[Plus, {1, 2, 3}]',
  'Head[{1, 2}]', 'Table[i^2, {i, 1, 5}]', 'Sum[i, {i, 1, 100}]',
  'Product[i, {i, 1, 6}]', 'x = 5', 'x^2 + 1', 'f[y_] := y^2 + 1',
  'f[3]', 'D[t^3 + 2*t, t]', 'D[Sin[t]*t, t]', 'D[Exp[2*t], t]',
  'D[Log[t], t]', 'D[ArcTan[t], t]', 'D[Sqrt[t], t]',
  'Integrate[t^2, t]', 'Integrate[Sin[t], t]',
  'Integrate[t^2, {t, 0, 3}]', 'Integrate[Exp[t], t]',
  'Simplify[a + a + 0*b]', 'Simplify[q*1 + 0]', 'Expand[(a + b)^2]',
  'Expand[(a + b)^3]', 'Expand[(a + 1)*(a - 1)]',
  'Solve[2*z + 3 == 7, z]', 'a + b /. a -> 2',
  'g[g[q]] //. g[u_] -> u', 'If[3 > 2, "oui", "non"]', 'PrimeQ[97]',
  'PrimeQ[91]', 'IntegerQ[4]', 'NumberQ[a]', '3 < 4 && 2 > 1',
  '1 == 2 || 2 == 2', '!True', '"bonjour"', '2 Pi', '2 + * 3',
  'Plot[Sin[t], {t, 0, 2*Pi}]', 'ListPlot[{1, 4, 9}]',
  'Plot3D[t*u, {t, -1, 1}, {u, -1, 1}]',
  'ContourPlot[t^2 - u^2, {t, -2, 2}, {u, -2, 2}]',
  'ParametricPlot[{Cos[t], Sin[t]}, {t, 0, 2*Pi}]', 'Hold[1 + 1]');

Const
 TEXT_N = 8;
 TestExt : Array[1..TEXT_N] Of String[4] =
  ('.NB', '.M', '.WL', '.MX', '.CDF', '.WXF', '.NBP', '.WDX');

Procedure TestRun;
Var I, E, R, C, K, L : Integer; S, Fn : String;
Begin
 TOut('=== ' + 'Math /TEST : evaluation ===');
 For I := 1 To TEST_N Do Begin
  S := TestSrc[I];
  TOut('In[' + IntToStr(I) + ']: ' + S);
  E := ParseTopLevel(S);
  If ParseErrFlag Then
   TOut('Out[' + IntToStr(I) + ']: Syntax::error : ' + ParseErrMsg)
  Else Begin
   R := EvalAndCatch(E);
   TOut('Out[' + IntToStr(I) + ']: ' + ExprToStr(R));
  End;
 End;
 TOut('Noeuds utilises : ' + IntToStr(ExprNodeCount));
 TOut('=== fichiers ===');
 For K := 1 To TEXT_N Do Begin
  NB_Init;
  C := NB_AddCell(CELLT_TEXT); NB_SetLine(C, 0, 'Essai de fichier');
  C := NB_AddCell(CELLT_INPUT); NB_SetLine(C, 0, 'Expand[(a + b)^2]');
  NB_SetLine(C, 1, '+ 1');
  C := NB_AddCell(CELLT_OUTPUT); NB_SetLine(C, 0, 'a^2 + 2*a*b + b^2 + 1');
  C := NB_AddCell(CELLT_INPUT); NB_SetLine(C, 0, 'f[3]');
  Fn := TestDir + 'MTEST' + TestExt[K];
  EvalErrFlag := False;
  If Not SaveNotebook(Fn) Then TOut(TestExt[K] + ' : echec de l''enregistrement')
  Else Begin
   NB_Init;
   If Not LoadNotebook(Fn) Then TOut(TestExt[K] + ' : echec de la lecture')
   Else Begin
    TOut(TestExt[K] + ' : ' + IntToStr(NB^.CellCount) + ' cellules');
    For I := 0 To NB^.CellCount - 1 Do
     For L := 0 To NB^.Cells[I].LineCount - 1 Do
      TOut('  ' + IntToStr(I) + '.' + IntToStr(L) + ' [' +
           IntToStr(NB^.Cells[I].Kind) + '] ' + NB^.Cells[I].Lines[L]);
   End;
  End;
 End;
 TOut('f[4] apres .WDX : ' + ExprToStr(EvalAndCatch(ParseTopLevel('f[4]'))));
 TOut('=== fin ===');
End;


{ essais propres a OS2-Zero (la version d'origine s'arrete sur ces
  debordements) et dessin des graphiques dans le cache d'images }
Const
 X_N = 8;
 XSrc : Array[1..X_N] Of String[60] = (
  'Exp[1000]', '1/0', 'Log[0]', 'Sqrt[-1]', '1e400', '2.0^2000',
  'Sinh[800]', '99999999999999');
 G_N = 6;
 GSrc : Array[1..G_N] Of String[60] = (
  'Plot[Sin[t], {t, 0, 2*Pi}]', 'ListPlot[{1, 4, 9, 16, 25}]',
  'ParametricPlot[{Cos[t], Sin[2*t]}, {t, 0, 2*Pi}]',
  'Plot3D[Sin[t]*Cos[u], {t, -3, 3}, {u, -3, 3}]',
  'ContourPlot[t^2 - u^2, {t, -2, 2}, {u, -2, 2}]',
  'Plot[1/t, {t, -1, 1}]');

Const GExt : Array[1..5] Of String[4] = ('.MX', '.CDF', '.NBP', '.NB', '.WXF');

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (carnets .M et .NB) : C:\MATH, sur le lecteur du programme.
  Les exemples ne sont plus a la racine du disque : lance sans fichier
  (bureau), le programme se place dans ce repertoire, et la boite Ouvrir
  montre directement ses fichiers ; en mode /TEST ou en ligne de
  commande, un nom de fichier relatif absent du repertoire courant est
  cherche dans ce repertoire (SmpFile).                                 }
{ --------------------------------------------------------------------- }
{$I-}                    { SmpFile et SmpGo lisent IOResult }
Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\MATH';
End;

Function SmpFile(N : String) : String;
Var F : File;
Begin
 SmpFile := N;
 If (N = '') Or (Pos('\', N) > 0) Or (Pos('/', N) > 0) Or (Pos(':', N) > 0) Then Exit;
 Assign(F, N);
 Reset(F, 1);
 If IOResult = 0 Then Close(F) Else SmpFile := SmpDir + '\' + N;
End;

Procedure SmpGo;
Begin
 ChDir(SmpDir);
 If IOResult <> 0 Then ;
End;
{$I+}

Procedure TestOs2;
Var I, E, R, C : Integer; T0, N0, K, Px, Cnt : LongInt; Used : Array[0..15] Of LongInt;
    S : String;
Begin
 TOut('=== OS2-Zero : debordements ===');
 For I := 1 To X_N Do Begin
  TOut('In: ' + XSrc[I]);
  E := ParseTopLevel(XSrc[I]);
  If ParseErrFlag Then TOut('Out: Syntax::error : ' + ParseErrMsg)
  Else TOut('Out: ' + ExprToStr(EvalAndCatch(E)));
 End;
 TOut('=== OS2-Zero : dessins ===');
 For I := 1 To G_N Do Begin
  E := ParseTopLevel(GSrc[I]);
  R := EvalAndCatch(E);
  NB_Init;
  C := NB_AddCell(CELLT_GRAPHICS);
  NB^.Cells[C].PlotExpr := R; NB^.Cells[C].HasPlot := True;
  N0 := ExprNodeCount;
  T0 := KTicks;
  RenderPlot(C, 0);
  T0 := KTicks - T0;
  For K := 0 To 15 Do Used[K] := 0;
  Cnt := 0;
  For K := 0 To PlW * PlH - 1 Do Begin
   Px := PlBuf^[K] And 15;
   Inc(Used[Px]);
   If Px <> White Then Inc(Cnt);
  End;
  S := '';
  For K := 0 To 15 Do If Used[K] > 0 Then S := S + ' ' + IntToStr(K);
  TOut(GSrc[I] + ' : ' + IntToStr(Cnt) + ' points, couleurs' + S + ', ' +
       IntToStr(T0) + ' ms, noeuds ' + IntToStr(N0) + ' -> ' + IntToStr(ExprNodeCount));
 End;
 TOut('=== OS2-Zero : carnet avec graphiques ===');
 NB_Init;
 For I := 1 To G_N Do Begin
  C := NB_AddCell(CELLT_INPUT);
  NB_SetLine(C, 0, GSrc[I]);
  E := ParseTopLevel(GSrc[I]);
  R := EvalAndCatch(E);
  C := NB_AddCell(CELLT_GRAPHICS);
  NB^.Cells[C].PlotExpr := R; NB^.Cells[C].HasPlot := True;
 End;
 For I := 1 To 5 Do Begin
  S := TestDir + 'MGRAF' + GExt[I];
  TOut('Enregistrer ' + S);
  NB_Init;
  For K := 1 To G_N Do Begin
   C := NB_AddCell(CELLT_INPUT);
   NB_SetLine(C, 0, GSrc[K]);
   R := EvalAndCatch(ParseTopLevel(GSrc[K]));
   C := NB_AddCell(CELLT_GRAPHICS);
   NB^.Cells[C].PlotExpr := R; NB^.Cells[C].HasPlot := True;
  End;
  EvalErrFlag := False;
  If Not SaveNotebook(S) Then TOut('  echec : ' + EvalErrMsg)
  Else Begin
   TOut('  relire');
   If Not LoadNotebook(S) Then TOut('  echec de lecture')
   Else Begin
    Cnt := 0;
    For K := 0 To NB^.CellCount - 1 Do If NB^.Cells[K].PlotExpr >= 0 Then Inc(Cnt);
    TOut('  ' + IntToStr(NB^.CellCount) + ' cellules, ' + IntToStr(Cnt) + ' graphiques');
   End;
  End;
 End;
 TOut('=== OS2-Zero : GRAPHES.NB ===');
 If Not LoadNotebook(SmpFile('GRAPHES.NB')) Then TOut('GRAPHES.NB absent')
 Else Begin
  I := 0;
  While I < NB^.CellCount Do Begin
   If NB^.Cells[I].Kind = CELLT_INPUT Then Begin
    NB^.Current := I; EvaluateCurrentCell;
   End;
   Inc(I);
  End;
  For I := 0 To NB^.CellCount - 1 Do
   If NB^.Cells[I].Kind = CELLT_GRAPHICS Then RenderPlot(I, 0);
  TOut(IntToStr(NB^.CellCount) + ' cellules, noeuds ' + IntToStr(ExprNodeCount));
  For I := 0 To NB^.CellCount - 1 Do
   If NB^.Cells[I].PlotExpr >= 0 Then TOut('  ' + ExprToStr(NB^.Cells[I].PlotExpr));
  For I := 1 To 3 Do Begin
   S := TestDir + 'MGR2' + GExt[I];
   TOut('Enregistrer et relire ' + S);
   If Not SaveNotebook(S) Then TOut('  echec')
   Else If Not LoadNotebook(S) Then TOut('  echec de lecture')
   Else
    For K := 0 To NB^.CellCount - 1 Do
     If NB^.Cells[K].PlotExpr >= 0 Then TOut('  ' + ExprToStr(NB^.Cells[K].PlotExpr));
  End;
 End;
 TOut('=== fin OS2-Zero ===');
End;

Procedure RunTests;
Var T0 : LongInt;
Begin
 T0 := KTicks;
 QuietBegin;
 TestRun;
 TestOs2;
 QuietEnd;
 TOut('Duree des essais : ' + IntToStr(KTicks - T0) + ' ms');
End;

{ --------------------------------------------------------------------- }
{ Noyau : symboles pre-enregistres                                      }
{ --------------------------------------------------------------------- }

Procedure InitKernel;
Begin
 ExprNodeCount := 0; ExprArgCount := 0;
 SymbolCount := 0; StringCount := 0;
 { Reserver le noeud 0 comme "Null" sentinelle }
 NewNode;
 { Pre-intern symbols communs pour reservation rapide d'index }
 InternSymbol('List');
 InternSymbol('Plus');
 InternSymbol('Times');
 InternSymbol('Power');
 InternSymbol('Set');
 InternSymbol('SetDelayed');
 InternSymbol('Equal');
 InternSymbol('Unequal');
 InternSymbol('Less');
 InternSymbol('Greater');
 InternSymbol('LessEqual');
 InternSymbol('GreaterEqual');
 InternSymbol('Plot');
 InternSymbol('GraphicsPlot');
 InternSymbol('GraphicsListPlot');
 InternSymbol('GraphicsParametric');
 InternSymbol('GraphicsPlot3D');
 InternSymbol('GraphicsContour');
 InternSymbol('Hold');
 InternSymbol('Pi');
 InternSymbol('E');
 InternSymbol('True');
 InternSymbol('False');
 InternSymbol('Abs');
 InternSymbol('Sin');
 InternSymbol('Cos');
 InternSymbol('Tan');
 InternSymbol('Exp');
 InternSymbol('Log');
 InternSymbol('Sqrt');
 InternSymbol('Length');
 InternSymbol('First');
 InternSymbol('Last');
 InternSymbol('Range');
 InternSymbol('N');
End;

{ --------------------------------------------------------------------- }
{ Programme principal                                                   }
{ --------------------------------------------------------------------- }

Var
 Fl, Sw, Sh, Fw, Fh, X, Y, K, Pb : LongInt;
 Rc : Array[0..3] Of LongInt;
 FN, S : String;
 Help, Ok : Boolean;

BEGIN
 OsHab := 0; OsFrame := 0; OsClient := 0; OsMenu := 0; InDlg := 0; MenuUp := 0;
 PmLevel := 0; PmTopFr := 0; TdClsDone := False; FdClsDone := False;
 FmClsDone := False; PalClsDone := False; HelpClsDone := False;
 FdDir := ''; FdMask := ''; FdShowAll := False; CurTitle := PROG_TITLE;
 Busy := False; AbortReq := False; CloseReq := False; AppDone := False;
 QuietLvl := 0; KernelGen := 0; PollCnt := 0; PlClock := 0;
 Rendering := False; RedrawAgain := False; ScrollMax := 0;
 StatusMsg := 'Pr'#136't - Maj+Entr'#130'e : '#130'valuer';
 StartMsg := '';
 GPlotV[0] := 'Sin[x]'; GPlotV[1] := 'x'; GPlotV[2] := '0'; GPlotV[3] := '2*Pi';
 G3DV[0] := 'Sin[x]*Cos[y]'; G3DV[1] := 'x'; G3DV[2] := '-3'; G3DV[3] := '3';
 G3DV[4] := 'y'; G3DV[5] := '-3'; G3DV[6] := '3';
 GConV[0] := 'x^2 - y^2'; GConV[1] := 'x'; GConV[2] := '-2'; GConV[3] := '2';
 GConV[4] := 'y'; GConV[5] := '-2'; GConV[6] := '2';
 GListV := '{1, 4, 9, 16, 25, 36, 49}';

 TestMode := False; Help := False; FN := ''; TestDir := '';
 For K := 1 To ParamCount Do Begin
  S := UpStr(ParamStr(K));
  If S = '/TEST' Then TestMode := True
  Else If (S = '/?') Or (S = '-H') Or (S = '--HELP') Then Help := True
  Else If TestMode Then TestDir := ParamStr(K)
  Else If FN = '' Then FN := ParamStr(K);
 End;
 If (TestDir <> '') And (TestDir[Length(TestDir)] <> '\') Then TestDir := TestDir + '\';

 { carnet et images des graphiques hors de la fenetre de 4 Mo }
 Pb := 0;
 If DosAllocMem(LongInt(@Pb), SizeOf(TNotebook), $13) <> 0 Then Halt(8);
 NB := PNotebook(Pb);
 Pb := 0;
 If DosAllocMem(LongInt(@Pb), PlSlots * PlW * PlH + 16, $13) <> 0 Then Halt(8);
 PlBuf := PBytes(Pb);
 PlotCacheClear;

 InitKernel;
 InitHelp;
 NB_Init;
 NB_AddCell(CELLT_INPUT);
 TargetNotebook;

 If TestMode Then Begin
  RunTests;
  Halt(0);
 End;

 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 If Help Then Begin
  Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP,
    OsZ('MATH - clone de Mathematica : visualiser, manipuler et analyser des '+
        'expressions, des fonctions et des graphiques.'#13#13+
        'Syntaxe : MATH [fichier.NB]   ou   MATH /TEST [r'#130'pertoire]'),
    OsZ2(PROG_TITLE), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Halt(0);
 End;
 LoadVioFont;
 InitBmi;
 Dummy := WinRegisterClass(OsHab, OsZ('MATH'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or
       FCF_DLGBORDER Or FCF_VERTSCROLL;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('MATH'),
   OsZ2(PROG_TITLE), 0, 0, 0, LongInt(@OsClient));
 BuildMenuBar;

 { Lance sans fichier : la boite Ouvrir montre C:\MATH }
 If FN = '' Then SmpGo Else FN := SmpFile(FN);

 { Ligne de commande : charger le fichier passe en parametre }
 If FN <> '' Then Begin
  QuietBegin;
  Ok := LoadNotebook(FN);
  QuietEnd;
  If Not Ok Then StartMsg := 'Impossible de charger ' + FN + '.'
  Else StatusMsg := 'Ouvert : ' + FN;
  AfterLoad;
 End;
 SetTitle;

 Rc[0] := 0; Rc[1] := 0; Rc[2] := CLW; Rc[3] := CLH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
 If X < 0 Then X := 0;
 If Y < 0 Then Y := Sh - Fh;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 FullRedraw;
 If StartMsg <> '' Then Dummy := WinPostMsg(OsClient, WM_USER, 0, 0);
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 Dummy := WinDestroyWindow(OsFrame);
END.

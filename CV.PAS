{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (DEV-COOLS), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CV - Zero CodeView : debogueur en mode texte d'OS2-Zero
                (session plein ecran ou fenetre OS/2), a la maniere du
                debogueur CodeView : portage de CV.PAS du depot DEV-COOLS.
}

(* Compilation : OS2PC CV.PAS CV.EXE

  Origine : CV.PAS du depot DEV-COOLS de l'auteur (prototype ecrit pour
  Turbo Pascal et Free Pascal avec l'unite Crt, a moitie fini : barre de
  menus Fichier, Edition, Vue, Recherche, Execute, Surveille, Options,
  Appels, Aide en francais et en anglais, fenetres Locale, Surveille,
  Source, Commande et Registres, liste des 49 commandes de la fenetre
  Commande, desassembleur 8086 du segment charge ; les articles des menus
  affichaient "Cette fonctionnalite n'est pas implementee"). On garde son
  apparence, ses menus, ses tables (MainMenu, SubMenu..., CommandList,
  CommandName, CommandSyntax) et l'option /ASCII128 ; le reste est ecrit
  pour OS2-Zero. Le nom visible est "Zero CodeView".

  Ce qu'est Zero CodeView : un vrai debogueur des programmes d'OS2-Zero
  (PE 32 bits d'OS2PC, LX d'OS/2 2.x), en mode texte 80 colonnes, qui
  marche dans une session OS/2 plein ecran comme dans une fenetre OS/2
  (PMVIOP.DLL montre la session dans une fenetre de PM).

  Ecran (comme CodeView 3 et 4) :

    - ligne 1 : barre de menus grise (Fichier, Edition, Vue, Recherche,
      Execute, Surveille, Options, Appels ; Aide a droite) ; Alt seul ou
      Alt+lettre ouvre un menu, la lettre en blanc choisit l'article ;
    - des fenetres bleues empilees, chacune sous une ligne de titre
      (=[.]==== titre ====) : Locale, Surveille, Memoire, 8087, Aide,
      Source (code du programme) et Commande ; la fenetre Registres est a
      droite (F2) ; une barre de defilement a droite des fenetres ;
    - derniere ligne : ligne d'etat grise avec les touches
      <F8=Trace> <F10=Pas> <F5=Execute> <F3=Format> ... ; dans une boite
      de dialogue : <F1=Aide> <Entree> <Echap=Annuler> <Tab=Champ suivant>.

  Fenetres :

    - Source : le code du programme en trois modes (F3) : Source (le
      fichier .PAS, numeros de ligne), Mixte (desassemblage avec les
      lignes d'en-tete des procedures du source) et Assembleur
      (SEG:DEPLACEMENT octets MNEMONIQUE operandes, etiquettes des
      procedures). La ligne d'EIP est en surbrillance, les points d'arret
      en rouge ; le curseur se deplace avec les fleches ;
    - Memoire : octets, ASCII, mots, doubles mots, reels courts et longs
      (Maj+F3 change le format) ; on tape des chiffres hexadecimaux pour
      changer la memoire du programme ;
    - Registres : EAX a EIP, EFL, CS DS ES FS SS, drapeaux a la maniere
      de CodeView (NV/OV, UP/DN, EI/DI, PL/NG, NZ/ZR, NA/AC, PO/PE,
      NC/CY) ; une valeur changee par le dernier pas est en blanc ;
      Entree ou un chiffre modifie le registre, Espace inverse un drapeau ;
    - 8087 : mot de commande, mot d'etat, etiquettes, pointeurs et pile
      ST(0) a ST(7) (exposant, mantisse, valeur) du coprocesseur du
      programme arrete (KrnTaskCtl 71, ajoute au noyau pour Zero
      CodeView : l'image FNSAVE que le changement de tache range) ;
    - Locale : le cadre de la procedure courante (EBP) : parametres
      [EBP+8]... et variables locales [EBP-4]... (OS2PC ne donne pas le
      nom des variables : on montre les emplacements et leurs valeurs) ;
    - Surveille : les expressions a surveiller (Ctrl+W) et leur valeur ;
    - Commande : les commandes de CodeView (G, T, P, BP, BC, BD, BE, BL,
      D, DB, DW, DD, DA, E, EB, EW, ED, R, U, K, L, ?, W?, Y, X, S, F, M,
      C, I, O, N, H, Q, 7, V, ., \, @ ...) et les messages CVnnnn ;
    - Aide : l'aide en ligne (F1), rubriques reliees par des liens.

  Le debogage (repris d'OS2-Zero Debugger, APPS/OS2DBG.PAS) : le
  programme est lance par DosExecPgm (EXEC_TRACE) et s'arrete a son point
  d'entree ; le noyau (KrnTaskCtl 60 a 74) donne son etat, ses registres
  et sa memoire. Zero CodeView pose les points d'arret (INT 3, CCh), fait
  le pas a pas (drapeau TF), saute les appels (point d'arret temporaire
  apres le CALL, point d'arret materiel du noyau dans une DLL partagee),
  voit les exceptions du programme et sa fin. Les symboles viennent de la
  table des importations (DOSCALLS.DosWrite...), des exportations des
  DLL et de la carte .MAP du programme (OS2PC -GD PROG.PAS : les
  procedures et fonctions, Main pour le corps du programme). Tous les symboles d'une meme adresse sont gardes : "BP
  Main" et "G Main" marchent meme si Main est aussi le point d'entree.

  Touches (celles de CodeView) : F1 aide, F2 registres, F3 mode de la
  fenetre Source, Maj+F3 format de la memoire, F4 ecran du programme,
  F5 execute, F6 fenetre suivante (Maj+F6 precedente), F7 execute
  jusqu'au curseur, F8 trace (entre dans les appels), F9 point d'arret,
  Maj+F9 surveillance rapide, F10 pas (saute les appels), Ctrl+F10
  agrandir, Ctrl+F8 taille, Ctrl+F4 fermer la fenetre, Ctrl+W ajouter
  une expression a surveiller, Ctrl+U la retirer, Ctrl+Alt arrete le
  programme qui s'execute. Une lettre tapee hors de la fenetre Commande
  y va (comme dans CodeView).

  Echange d'ecran (Options) : quand le programme s'execute (F5, F10 sur
  un appel, G...), son ecran (memorise) est remis ; a l'arret, il est
  relu (VioReadCellStr) et l'ecran du debogueur revient ; F4 le montre.

  Historique (Execute) : les commandes d'execution (G, T, P, points
  d'arret) sont notees ; Rejouer relance le programme et refait toutes
  les commandes, Retablir les refait toutes sauf la derniere (comme
  CodeView, qui reexecute le programme depuis le debut). Les touches
  frappees par le programme ne sont pas notees.

  Couche OS/2 (comme EDIT.PAS et TURBO.PAS) : ecran par VIOCALLS
  (VioWrtCellStr des lignes changees, VioSetCurPos, VioSetCurType),
  clavier par KBDCALLS (KbdCharIn sans attente) et, dans une fenetre
  OS/2, par la console de PMVIOP (WinConsoleOpenKbd,
  WinConsoleReadKeyEvent : Ctrl, Maj et Alt avec les touches de
  fonction) ; souris par MOUCALLS en plein ecran (MouOpen,
  MouReadEventQue, MouDrawPtr) ou par la console de PMVIOP dans une
  fenetre (WinConsoleAttachMouseUser, WinConsoleReadPointerEvent) ;
  presse-papiers du systeme par KrnTaskCtl 140 et 141.

  Demande 148 (limites levees) :
    - lignes du source : OS2PC -GD ecrit dans la carte des lignes
      "LINE n adresse" (le code produit ne change pas) ; LoadMap les lit
      (LiL, LiA), LineOfAddr et AddrOfLine s'en servent : la ligne d'EIP
      est surlignee, T/P/F8/F10 en mode Source avancent d'une ligne
      (DoLineStep : instructions jusqu'au debut d'une autre ligne, ou
      retour au debut de la meme : boucle), F7 et BP .123 visent une ligne ;
    - assembleur integre A (AsmLine : instructions courantes du 386,
      registres de 8, 16 et 32 bits, [base+index*n+dep]) : les octets sont
      ecrits dans le programme par KrnTaskCtl 65 ;
    - RM (MMX, d'apres l'image FNSAVE), DI (table IDT : vecteurs du noyau),
      DM (blocs de memoire : sections, modules, pile), Z (double mot a
      zero) ; DX reste sans objet (pas d'EMS/XMS en modele plat) ;
    - points d'arret dans une DLL partagee : registres DR0 a DR3
      (KrnTaskCtl 73), quatre au plus ;
    - exception du programme : il reste arrete sur l'instruction ; une
      correction (R, E...) demande sa reprise (KrnTaskCtl 74), sinon
      l'exception suit son cours ;
    - dans une fenetre OS/2, F10 et Alt seul arrivent au programme
      (PMVIOP), Alt+Espace ouvre le menu de la fenetre.
    Reste : 43 et 50 lignes (l'ecran texte d'OS2-Zero, VIOCALLS et
    PMVIOP sont en 80 x 25 : message CV0105).

  Syntaxe :
    CV [options] [programme [arguments]]
    /43, /50   nombre de lignes demande (si la session le permet)
    /B         noir et blanc
    /M         sans souris
    /S         echange d'ecran (par defaut) ; /F sans echange
    /C"cmds"   commandes executees au demarrage (separees par ;)
    /ASCII128  cadres en caracteres - | + (option du prototype)
    /TEST      essais automatiques (resultats sur COM1) avec
               C:\CV\CVDEMO.EXE (ou le programme donne)
    /?         aide *)

Program CV;

{$R-,S-,I-}

Uses DOS;

Const
  Version = '1.0';
  _French = 0; _English = 1;
  MaxCols = 160;
  MaxRows = 64;
  MaxCells = MaxCols * MaxRows;
  MaxSave = 6;
  SymMax = 8000;
  BpMax = 32;
  MaxWatch = 16;
  MaxHist = 200;
  MaxCmdLines = 300;
  MaxSrc = 30000;
  MaxCtl = 24;
  MaxList = 1200;
  MaxTQ = 512;

  { genres des controles des boites de dialogue }
  ckLabel = 0; ckInput = 1; ckCheck = 2; ckRadio = 3; ckButton = 4; ckList = 5; ckText = 6;

  { fenetres }
  wSrc = 0; wMem = 1; wReg = 2; w87 = 3; wLoc = 4; wWat = 5; wCmd = 6; wHlp = 7;
  NWin = 8;

  { codes des touches (code du BIOS : caractere, ou code de balayage * 256) }
  kEnter = 13; kEsc = 27; kTab = 9; kBack = 8;
  kF1 = $3B00; kF2 = $3C00; kF3 = $3D00; kF4 = $3E00; kF5 = $3F00; kF6 = $4000;
  kF7 = $4100; kF8 = $4200; kF9 = $4300; kF10 = $4400;
  kShF1 = $5400; kShF3 = $5600; kShF6 = $5900; kShF9 = $5C00; kShF10 = $5D00;
  kCtF4 = $6100; kCtF8 = $6500; kCtF10 = $6700; kAltF1 = $6800;
  kHome = $4700; kUp = $4800; kPgUp = $4900; kLeft = $4B00; kRight = $4D00;
  kEnd = $4F00; kDown = $5000; kPgDn = $5100; kIns = $5200; kDel = $5300;
  kShTab = $0F00; kCtHome = $7700; kCtEnd = $7500; kCtLeft = $7300; kCtRight = $7400;
  kCtIns = $9200; kAltBack = $0E00;
  kAltAlone = $FE00; kCheck = $FF00;

  { commandes des menus }
  cmOpenSrc = 101; cmOpenMod = 102; cmPrint = 103; cmShell = 104; cmExit = 105;
  cmUndo = 111; cmCopy = 112; cmPaste = 113;
  cmVSource = 121; cmVMemory = 122; cmVReg = 123; cmV8087 = 124; cmVLocal = 125;
  cmVWatch = 126; cmVCommand = 127; cmVHelp = 128; cmVOutput = 129; cmVMax = 130;
  cmVSize = 131; cmVClose = 132;
  cmFind = 141; cmFindSel = 142; cmFindNext = 143; cmFindLabel = 144;
  cmRestart = 151; cmAnimate = 152; cmArgs = 153; cmHistory = 154; cmUndoHist = 155;
  cmReplay = 156;
  cmAddWatch = 161; cmDelWatch = 162; cmSetBp = 163; cmEditBp = 164; cmQuickWatch = 165;
  cmOptSrc = 171; cmOptMem = 172; cmOptSpeed = 173; cmOptLang = 174; cmOptHScroll = 175;
  cmOptCase = 176; cmOpt386 = 177; cmOptSwap = 178; cmOptNative = 179;
  cmHIndex = 181; cmHContents = 182; cmHTopic = 183; cmHHelp = 184; cmAbout = 185;
  cmCall0 = 200;

  { -------------------------------------------------------------- }
  { tables du prototype de DEV-COOLS (menus en francais et anglais) }
  { -------------------------------------------------------------- }

  MainMenu : Array[0..8] Of String[10] = (
    'Fichier', 'Edition', 'Vue', 'Recherche', 'Ex'#130'cute', 'Surveille', 'Options', 'Appels', 'Aide');

  MainMenuEnglish : Array[0..8] Of String[10] = (
    'File', 'Edit', 'View', 'Search', 'Run', 'Watch', 'Options', 'Calls', 'Help');

  { lettre choisie de chaque titre (Alt+lettre) }
  MainHot : Array[0..8] Of Char = ('F', 'E', 'V', 'R', 'X', 'S', 'O', 'P', 'A');
  MainHotEnglish : Array[0..8] Of Char = ('F', 'E', 'V', 'S', 'R', 'W', 'O', 'C', 'H');

  { commandes de la fenetre Commande (liste du prototype ; l'aide de la
    commande H et de ? s'en sert) }
  NCommand = 49;
  CommandList : Array[0..48] Of String[4] = (
    'A', 'BC', 'BD', 'BE', 'BL', 'BP',
    'C', 'DB', 'DD', 'DI', 'DL', 'DM', 'DW', 'DX', 'E', 'EXIT',
    'F', 'G', 'H', 'I', 'ID', 'IW', 'K', 'L', 'M', 'MC', 'MD', 'N',
    'O', 'OD', 'OW', 'P', 'PR', 'Q', 'QUIT', 'R',
    'RM', 'RN', 'RNR', 'S', 'T', 'TM', 'U', 'V', 'W', 'X', 'XO', 'Z', 'D');

  CommandName : Array[0..48] Of String[36] = (
    'Assembler',
    'Efface le point d''arr'#136't',
    'D'#130'sactive le point d''arr'#136't',
    'Active le point d''arr'#136't',
    'Liste des points d''arr'#136't',
    'Fixe le point d''arr'#136't',
    'Comparer',
    'Sortir des octets',
    'Sortir des doubles mots',
    'Vecteurs d''interruption (IDT)',
    'Sortir des r'#130'els longs',
    'Blocs de m'#130'moire du programme',
    'Sortir des mots',
    'Sortir la m'#130'moire '#130'tendue',
    'Entrer',
    'Quitter',
    'Remplir',
    'Ex'#130'cuter (aller '#133')',
    'Aide',
    'Port d''entr'#130'e',
    'Port d''entr'#130'e (double mot)',
    'Port d''entr'#130'e (mot)',
    'Trace de pile',
    'Charger (red'#130'marrer) le programme',
    'D'#130'placer',
    'Mode du coprocesseur',
    'Mode d''affichage',
    'Base des nombres',
    'Port de sortie',
    'Port de sortie (double mot)',
    'Port de sortie (mot)',
    'Pas (saute les appels)',
    'Retour de la proc'#130'dure',
    'Quitter',
    'Quitter',
    'Registres',
    'Registres MMX',
    'Registres du coprocesseur',
    'Registres du coprocesseur (bruts)',
    'Rechercher',
    'Trace',
    'Mode de trace',
    'D'#130'sassembler',
    'Voir les lignes du source',
    'Ajouter une expression surveill'#130'e',
    'Examiner les symboles',
    'Ouvrir une carte .MAP',
    'Mettre '#133' z'#130'ro (double mot)',
    'Sortir la m'#130'moire');

  CommandSyntax : Array[0..48] Of String[44] = (
    'A [adresse]',
    'BC n|*',
    'BD n|*',
    'BE n|*',
    'BL',
    'BP [adresse [nombre] [?expr]]',
    'C intervalle adresse',
    'DB [intervalle]',
    'DD [intervalle]',
    'DI [vecteur [compteur]]',
    'DL [intervalle]',
    'DM',
    'DW [intervalle]',
    'DX [adresse_physique]',
    'E adresse [liste]',
    'EXIT',
    'F intervalle liste',
    'G [=adresse] [point_d_arret]',
    'H [commande]',
    'I port',
    'ID port',
    'IW port',
    'K',
    'L [programme [arguments]]',
    'M intervalle adresse',
    'MC',
    'MD',
    'N [8|10|16]',
    'O port valeur',
    'OD port valeur',
    'OW port valeur',
    'P [compteur]',
    'PR',
    'Q',
    'QUIT',
    'R [registre [[=]valeur]]',
    'RM',
    'RN',
    'RNR',
    'S intervalle liste',
    'T [compteur]',
    'TM [0|1|2]',
    'U [adresse]',
    'V [.ligne|procedure]',
    'W? expression',
    'X [motif]',
    'XO fichier.MAP',
    'Z adresse [valeur]',
    'D[A|B|W|D|S|L] [intervalle]');

Type
  PString = ^String;
  TSrcArr = Array[0..MaxSrc - 1] Of PString;
  PSrcArr = ^TSrcArr;
  PByte = ^Byte;

{ ==================================================================== }
{ Services d'OS/2 (VIOCALLS, KBDCALLS, MOUCALLS, PMVIOP) et du noyau   }
{ ==================================================================== }

Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioReadCellStr(PBuf, PCb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioReadCellStr';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function VioGetCurPos(PRow, PCol, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetCurPos';
Function VioSetCurType(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function VioGetMode(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetMode';
Function VioSetMode(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetMode';
Function VioSetState(P, Hvio : LongInt) : LongInt; External 'VIOCALLS' Name 'VioSetState';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS' Name 'KbdCharIn';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS' Name 'MouOpen';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS' Name 'MouClose';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS' Name 'MouReadEventQue';
Function MouDrawPtr(Hmou : LongInt) : LongInt; External 'MOUCALLS' Name 'MouDrawPtr';
Function MouRemovePtr(PRect, Hmou : LongInt) : LongInt; External 'MOUCALLS' Name 'MouRemovePtr';
Function ScreenGroupToFPConsole(Sg : LongInt) : LongInt; External 'PMVIOP' Name 'SCREENGROUPTOFPCONSOLE';
Function WinConsoleAttachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEATTACHMOUSEUSER';
Function WinConsoleDetachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEDETACHMOUSEUSER';
Function WinConsoleReadPointerEvent(Hc, PEv, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADPOINTEREVENT';
Function WinConsoleOpenKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEOPENKBD';
Function WinConsoleCloseKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLECLOSEKBD';
Function WinConsoleReadKeyEvent(Hc, PKey, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADKEYEVENT';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(F, D : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
{ KrnTaskCtl : debogage (60 a 74), presse-papiers (140, 141) }
Function KDbg(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';

{ ==================================================================== }
{ Variables                                                            }
{ ==================================================================== }

Var
  Language : Byte;
  Dummy : LongInt;
  TestMode, Quit, NoMouse, BlackWhite, ShowASCII128 : Boolean;
  StartCmds : String;

  { ecran }
  ScrW, ScrH : LongInt;
  Scr, Shown, UserScr : Array[0..MaxCells - 1] Of Word;
  SaveBuf : Array[0..MaxSave * MaxCells - 1] Of Word;
  SaveDepth : LongInt;
  CurX, CurY, ShCurX, ShCurY, ShCurKind, CurKind : LongInt;
  UserValid : Boolean;
  UserCurX, UserCurY : LongInt;

  { evenements : EvType 1 touche (EvKey, EvSt), 2 souris (EvMx, EvMy, EvMk :
    1 appui, 2 glisser, 3 relache, 4 molette haut, 5 molette bas, 6 double
    clic, 7 bouton droit) }
  EvType, EvKey, EvSt, EvMx, EvMy, EvMk : LongInt;
  KI : Array[0..15] Of Byte;
  MySes, Hcon, HconT, ConKbd, ConMouAtt, MouH : LongInt;
  MouB1, MouLastX, MouLastY, LastClkT, LastClkX, LastClkY : LongInt;
  AltWasDown, AltArmed : Boolean;
  TQKey, TQSt : Array[0..MaxTQ - 1] Of LongInt;
  TQHead, TQTail : LongInt;

  { fenetres }
  WOpen : Array[0..NWin - 1] Of Boolean;
  WWant, WTop, WRows, WX0, WX1 : Array[0..NWin - 1] Of LongInt;
  Act, MaxWin : LongInt;
  SizeMode : Boolean;

  { options }
  SrcMode : LongInt;          { 0 source, 1 mixte, 2 assembleur }
  MemFmt : LongInt;           { 0 octets, 1 ASCII, 2 mots, 3 doubles mots, 4 reels courts, 5 reels longs }
  TraceSpeed : LongInt;       { 0 lent, 1 moyen, 2 rapide }
  LangOpt : LongInt;          { 0 auto, 1 Pascal, 2 C, 3 assembleur }
  Radix : LongInt;
  OptHScroll, OptCase, Opt386, OptSwap, OptBytes, OptSymbols, OptLineNo, HistOn : Boolean;
  MemExpr : String;
  MemLive : Boolean;

  { fenetre Commande }
  CmdLines : Array[0..MaxCmdLines - 1] Of String[100];
  CmdN, CmdScroll : LongInt;
  CmdLine : String;
  CmdPos : LongInt;
  CmdHist : Array[0..31] Of String[100];
  CmdHistN, CmdHistI : LongInt;
  LastCmd : String;

  { fenetre Source / code }
  CodeTop, CodeCur : LongInt;   { adresses (modes mixte et assembleur) }
  SrcTop, SrcCur : LongInt;     { lignes (mode source) }
  SrcName : String;
  SrcL : PSrcArr;
  SrcN : LongInt;
  LnN : LongInt;
  LnA, LnKind, LnLen : Array[0..MaxRows] Of LongInt;  { LnKind 0 instruction, 1 etiquette, 2 ligne du source }
  LnTxt : Array[0..MaxRows] Of String[120];

  { autres fenetres }
  MemAddr, MemCur, MemNib, RegCur, LocTop, WatCur, HlpTop : LongInt;
  RegEdit : String;

  { surveillance }
  WatchE : Array[0..MaxWatch - 1] Of String[60];
  WatchN : LongInt;

  { historique des commandes d'execution }
  Hist : Array[0..MaxHist - 1] Of String[60];
  HistN : LongInt;
  Replaying : Boolean;

  { annulation (Edition, Retablir) : derniere modification }
  UndoKind, UndoAddr, UndoLen : LongInt;   { 1 memoire, 2 registre }
  UndoBuf : Array[0..15] Of Byte;

  { recherche }
  FindStr : String;
  FindCase : Boolean;

  { essais (/TEST) }
  TestOk, TestFail : LongInt;
  StatusMsg : String;
  AsmOn : Boolean;            { mode assemblage de la fenetre Commande (A) }
  AsmAt : LongInt;            { adresse de la prochaine instruction assemblee }

{ ==================================================================== }
{ Utilitaires                                                          }
{ ==================================================================== }

Function T(Fr, En : String) : String;
Begin
  If Language = _English Then T := En Else T := Fr;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function Dup(C : Char; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  If N > 255 Then N := 255;
  For K := 1 To N Do S := S + C;
  Dup := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NoExt(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then NoExt := Copy(S, 1, K - 1) Else NoExt := S;
End;

Function FileExists(N : String) : Boolean;
Var SR : SearchRec;
Begin
  FindFirst(N, AnyFile, SR);
  FileExists := (DosError = 0) And ((SR.Attr And Directory) = 0);
  FindClose(SR);
End;

Function WildOk(Mask, N : String) : Boolean;
Var I, J : LongInt;
Begin
  Mask := UpStr(Mask); N := UpStr(N);
  If (Mask = '*.*') Or (Mask = '*') Then Begin WildOk := True; Exit; End;
  I := 1; J := 1;
  While (I <= Length(Mask)) And (Mask[I] <> '*') Do
  Begin
    If J > Length(N) Then Begin WildOk := False; Exit; End;
    If (Mask[I] <> '?') And (Mask[I] <> N[J]) Then Begin WildOk := False; Exit; End;
    Inc(I); Inc(J);
  End;
  If I > Length(Mask) Then Begin WildOk := J > Length(N); Exit; End;
  { "*" puis la fin du masque (*.EXT) }
  Delete(Mask, 1, I);
  If Length(Mask) > Length(N) - J + 1 Then Begin WildOk := False; Exit; End;
  WildOk := Copy(N, Length(N) - Length(Mask) + 1, 255) = Mask;
End;

Procedure Beep;
Begin
  If Not TestMode Then Dummy := DosBeep(880, 40);
End;

{ ==================================================================== }
{ Port serie COM1 (mode /TEST)                                         }
{ ==================================================================== }

Procedure LogCom(S : String);
Var J, C : LongInt;
Begin
  S := S + Chr(13) + Chr(10);
  For J := 1 To Length(S) Do
  Begin
    C := Ord(S[J]);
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

Procedure Check(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    LogCom('CV /TEST : ok    ' + S);
  End
  Else
  Begin
    Inc(TestFail);
    LogCom('CV /TEST : ECHEC ' + S);
  End;
End;

{ ==================================================================== }
{ Ecran : tableau de cellules recopie par VioWrtCellStr                }
{ ==================================================================== }

{ couleurs (attributs) : en noir et blanc (/B), on garde les contrastes }
Function Col(A : Byte) : Byte;
Begin
  If Not BlackWhite Then Begin Col := A; Exit; End;
  Case A Of
    $17, $1F, $07, $0F : Col := A And $0F;
    $70, $7F, $78 : Col := $70;
    $3F, $30, $4F, $74 : Col := $70;
  Else
    If (A Shr 4) = 0 Then Col := A Else Col := $70;
  End;
End;

Procedure PutC(X, Y : LongInt; C : Char; A : Byte);
Begin
  If (X < 0) Or (Y < 0) Or (X >= ScrW) Or (Y >= ScrH) Then Exit;
  Scr[Y * ScrW + X] := Ord(C) Or (Col(A) Shl 8);
End;

Procedure PutS(X, Y : LongInt; S : String; A : Byte);
Var J : LongInt;
Begin
  For J := 1 To Length(S) Do PutC(X + J - 1, Y, S[J], A);
End;

{ texte borne a la colonne X2 (incluse) }
Procedure PutSL(X, Y, X2 : LongInt; S : String; A : Byte);
Var J : LongInt;
Begin
  For J := 1 To Length(S) Do
    If X + J - 1 <= X2 Then PutC(X + J - 1, Y, S[J], A);
End;

{ texte avec la lettre choisie marquee par ~ (en blanc) }
Procedure PutHot(X, Y : LongInt; S : String; A, AH : Byte);
Var J, K : LongInt;
Begin
  K := 0;
  J := 1;
  While J <= Length(S) Do
  Begin
    If (S[J] = '~') And (J < Length(S)) Then
    Begin
      Inc(J);
      PutC(X + K, Y, S[J], AH);
    End
    Else PutC(X + K, Y, S[J], A);
    Inc(K);
    Inc(J);
  End;
End;

Function HotLen(S : String) : LongInt;
Var J, N : LongInt;
Begin
  N := 0;
  For J := 1 To Length(S) Do If S[J] <> '~' Then Inc(N);
  HotLen := N;
End;

Function HotChar(S : String) : Char;
Var J : LongInt;
Begin
  HotChar := #0;
  For J := 1 To Length(S) - 1 Do
    If S[J] = '~' Then
    Begin
      HotChar := UpCase(S[J + 1]);
      Exit;
    End;
End;

Function NoHot(S : String) : String;
Var J : LongInt; R : String;
Begin
  R := '';
  For J := 1 To Length(S) Do If S[J] <> '~' Then R := R + S[J];
  NoHot := R;
End;

Procedure FillR(X1, Y1, X2, Y2 : LongInt; C : Char; A : Byte);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do For X := X1 To X2 Do PutC(X, Y, C, A);
End;

{ attribut d'une cellule (ombre des boites) }
Procedure Shade(X, Y : LongInt);
Var V : Word;
Begin
  If (X < 0) Or (Y < 0) Or (X >= ScrW) Or (Y >= ScrH) Then Exit;
  V := Scr[Y * ScrW + X];
  Scr[Y * ScrW + X] := (V And $FF) Or ($08 Shl 8);
End;

Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 + 1 To Y2 + 1 Do
  Begin
    Shade(X2 + 1, Y);
    Shade(X2 + 2, Y);
  End;
  For X := X1 + 2 To X2 + 2 Do Shade(X, Y2 + 1);
End;

Function BoxCh(K : LongInt) : Char;
Begin
  { 0 horizontal, 1 vertical, 2 haut gauche, 3 haut droite, 4 bas gauche,
    5 bas droite, 6 jonction gauche, 7 jonction droite, 8 double horizontal }
  If ShowASCII128 Then
  Begin
    Case K Of
      0 : BoxCh := '-';
      1 : BoxCh := '|';
      8 : BoxCh := '=';
    Else BoxCh := '+';
    End;
  End
  Else
    Case K Of
      0 : BoxCh := #196;
      1 : BoxCh := #179;
      2 : BoxCh := #218;
      3 : BoxCh := #191;
      4 : BoxCh := #192;
      5 : BoxCh := #217;
      6 : BoxCh := #195;
      7 : BoxCh := #180;
    Else BoxCh := #205;
    End;
End;

Procedure Frame(X1, Y1, X2, Y2 : LongInt; A : Byte);
Var J : LongInt;
Begin
  For J := Y1 + 1 To Y2 - 1 Do
  Begin
    PutC(X1, J, BoxCh(1), A);
    PutC(X2, J, BoxCh(1), A);
  End;
  For J := X1 + 1 To X2 - 1 Do
  Begin
    PutC(J, Y1, BoxCh(0), A);
    PutC(J, Y2, BoxCh(0), A);
  End;
  PutC(X1, Y1, BoxCh(2), A);
  PutC(X2, Y1, BoxCh(3), A);
  PutC(X1, Y2, BoxCh(4), A);
  PutC(X2, Y2, BoxCh(5), A);
End;

Procedure HLine(X1, X2, Y : LongInt; A : Byte);
Var J : LongInt;
Begin
  PutC(X1, Y, BoxCh(6), A);
  For J := X1 + 1 To X2 - 1 Do PutC(J, Y, BoxCh(0), A);
  PutC(X2, Y, BoxCh(7), A);
End;

Procedure PushScr;
Begin
  If SaveDepth < MaxSave Then Move(Scr[0], SaveBuf[SaveDepth * MaxCells], ScrW * ScrH * 2);
  Inc(SaveDepth);
End;

Procedure TopScr;
Begin
  If (SaveDepth > 0) And (SaveDepth <= MaxSave) Then
    Move(SaveBuf[(SaveDepth - 1) * MaxCells], Scr[0], ScrW * ScrH * 2);
End;

Procedure PopScr;
Begin
  TopScr;
  If SaveDepth > 0 Then Dec(SaveDepth);
End;

Procedure SetCurType(Kind : LongInt);
Var CI : Array[0..3] Of Word;
Begin
  Case Kind Of
    0 : Begin CI[0] := 14; CI[1] := 15; CI[2] := 0; CI[3] := $FFFF; End;
    1 : Begin CI[0] := 14; CI[1] := 15; CI[2] := 0; CI[3] := 0; End;
  Else
    Begin CI[0] := 7; CI[1] := 15; CI[2] := 0; CI[3] := 0; End;
  End;
  Dummy := VioSetCurType(LongInt(@CI), 0);
End;

Function IsForeground : Boolean;
Begin
  IsForeground := KSes(9, 0, 0) <> 0;
End;

Procedure HideMouse;
Var R : Array[0..3] Of Word;
Begin
  If MouH = 0 Then Exit;
  R[0] := 0; R[1] := 0; R[2] := ScrH; R[3] := ScrW;
  Dummy := MouRemovePtr(LongInt(@R), MouH);
End;

Procedure Flush;
Var Y, X, B : LongInt; Changed : Boolean;
Begin
  If TestMode Then Exit;
  Changed := False;
  For Y := 0 To ScrH - 1 Do
  Begin
    B := Y * ScrW; X := 0;
    While (X < ScrW) And (Scr[B + X] = Shown[B + X]) Do Inc(X);
    If X < ScrW Then
    Begin
      Dummy := VioWrtCellStr(LongInt(@Scr[B]), ScrW * 2, Y, 0, 0);
      Move(Scr[B], Shown[B], ScrW * 2);
      Changed := True;
    End;
  End;
  If CurKind <> ShCurKind Then
  Begin
    SetCurType(CurKind);
    ShCurKind := CurKind;
    ShCurX := -1;
  End;
  If (CurKind <> 0) And ((CurX <> ShCurX) Or (CurY <> ShCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    ShCurX := CurX; ShCurY := CurY;
  End;
  If Changed And (MouH <> 0) And IsForeground Then Dummy := MouDrawPtr(MouH);
End;

{ tout reecrire au prochain Flush (apres l'ecran du programme) }
Procedure Invalidate;
Begin
  FillChar(Shown, SizeOf(Shown), $FF);
  ShCurKind := -1; ShCurX := -1;
End;

{ ecran du programme debogue : lu a l'arret, remis quand il s'execute }
Procedure SaveUserScreen;
Var Cb, R, C : LongInt;
Begin
  If TestMode Then Exit;
  Cb := ScrW * ScrH * 2;
  If VioReadCellStr(LongInt(@UserScr), LongInt(@Cb), 0, 0, 0) = 0 Then UserValid := True;
  R := 0; C := 0;
  Dummy := VioGetCurPos(LongInt(@R), LongInt(@C), 0);
  UserCurY := R And $FFFF; UserCurX := C And $FFFF;
End;

Procedure ShowUserScreen;
Var K : LongInt;
Begin
  If TestMode Then Exit;
  If Not UserValid Then
  Begin
    For K := 0 To ScrW * ScrH - 1 Do UserScr[K] := $0720;
    UserValid := True;
    UserCurX := 0; UserCurY := 0;
  End;
  HideMouse;
  Dummy := VioWrtCellStr(LongInt(@UserScr), ScrW * ScrH * 2, 0, 0, 0);
  SetCurType(1);
  Dummy := VioSetCurPos(UserCurY, UserCurX, 0);
  Invalidate;
End;

{ ==================================================================== }
{ Clavier, souris et file des essais                                   }
{ ==================================================================== }

Procedure TPush(K, St : LongInt);
Begin
  If (TQTail + 1) Mod MaxTQ = TQHead Then Exit;
  TQKey[TQTail] := K; TQSt[TQTail] := St;
  TQTail := (TQTail + 1) Mod MaxTQ;
End;

{ code du BIOS d'une touche lue (KbdCharIn, ou console de PMVIOP dans
  une fenetre OS/2) ; 0 si aucune }
Function PollKey : LongInt;
Var Ch, Sc, St, K : LongInt;
Begin
  PollKey := 0;
  FillChar(KI, SizeOf(KI), 0);
  If (Hcon <> 0) And (ConKbd = 0) Then
    If WinConsoleOpenKbd(Hcon) = 0 Then ConKbd := 1;
  If (Hcon <> 0) And (ConKbd <> 0) Then
  Begin
    { la meme touche arrive aussi a KbdCharIn : ecartee }
    While KbdCharIn(LongInt(@KI), 1, 0) = 0 Do
    Begin
      If (KI[2] And $40) = 0 Then Break;
      FillChar(KI, SizeOf(KI), 0);
    End;
    FillChar(KI, SizeOf(KI), 0);
    If WinConsoleReadKeyEvent(Hcon, LongInt(@KI), 0) <> 0 Then Exit;
    St := (KI[4] Or (KI[5] Shl 8)) And $0E;
    { Alt seul dans la fenetre (PMVIOP, demande 148) : code 38h sans
      caractere ni etat }
    If (KI[0] = 0) And (KI[1] = $38) And (St = 0) Then
    Begin
      PollKey := kAltAlone;
      Exit;
    End;
  End
  Else
  Begin
    If KbdCharIn(LongInt(@KI), 1, 0) <> 0 Then Exit;
    St := KI[4] Or (KI[5] Shl 8);
  End;
  If (KI[2] And $40) = 0 Then Exit;
  Ch := KI[0]; Sc := KI[1];
  EvSt := St;
  If ((KI[2] And 2) <> 0) Or (((Ch = 0) Or (Ch = $E0)) And (Sc <> 0) And (Sc <> $E0)) Then
  Begin
    { code de balayage de la touche seule et etat des touches Maj, Ctrl
      et Alt a part (fenetre OS/2) : on en fait le code du BIOS }
    If (Sc >= $3B) And (Sc <= $44) Then
    Begin
      If (St And 8) <> 0 Then Sc := Sc + $2D
      Else If (St And 4) <> 0 Then Sc := Sc + $23
      Else If (St And 3) <> 0 Then Sc := Sc + $19;
    End
    Else If ((St And 4) <> 0) And ((St And 8) = 0) Then
      Case Sc Of
        $4B : Sc := $73;  $4D : Sc := $74;  $4F : Sc := $75;  $51 : Sc := $76;
        $47 : Sc := $77;  $49 : Sc := $84;  $48 : Sc := $8D;  $50 : Sc := $91;
        $52 : Sc := $92;  $53 : Sc := $93;
      End;
    K := Sc Shl 8;
  End
  Else If (Ch = 9) And ((St And 3) <> 0) Then K := kShTab
  Else If (Ch = 8) And ((St And 8) <> 0) Then K := kAltBack
  Else If (Ch = 0) Then K := Sc Shl 8
  Else K := Ch;
  PollKey := K;
End;

Procedure MouseEv(Kind, X, Y : LongInt);
Var Tm : LongInt;
Begin
  EvType := 2; EvMk := Kind; EvMx := X; EvMy := Y;
  If Kind = 1 Then
  Begin
    Tm := KTicks;
    If (Tm - LastClkT < 500) And (Tm - LastClkT >= 0) And (LastClkX = X) And (LastClkY = Y) Then
    Begin
      EvMk := 6;
      LastClkT := -10000;
    End
    Else LastClkT := Tm;
    LastClkX := X; LastClkY := Y;
  End;
End;

{ souris : console de PMVIOP (fenetre OS/2) ou MOUCALLS (plein ecran) }
Function PollMouse : Boolean;
Var Ev : Array[0..11] Of Byte; Wt, Fs, R, C, B1, N : LongInt;
Begin
  PollMouse := False;
  If NoMouse Then Exit;
  If (KTicks - HconT > 300) Or (HconT = 0) Then
  Begin
    HconT := KTicks;
    R := ScreenGroupToFPConsole(MySes);
    If R <> Hcon Then
    Begin
      If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
      If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
      ConMouAtt := 0; ConKbd := 0;
      Hcon := R;
    End;
    If Hcon <> 0 Then
    Begin
      If MouH <> 0 Then
      Begin
        Dummy := MouClose(MouH);
        MouH := 0;
      End;
      If ConMouAtt = 0 Then
        If WinConsoleAttachMouseUser(Hcon) = 0 Then ConMouAtt := 1;
    End
    Else If IsForeground Then
    Begin
      If MouH = 0 Then
      Begin
        If MouOpen(0, LongInt(@MouH)) <> 0 Then MouH := 0
        Else Dummy := MouDrawPtr(MouH);
        MouB1 := 0;
      End;
    End
    Else If MouH <> 0 Then
    Begin
      Dummy := MouClose(MouH);
      MouH := 0;
    End;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then
  Begin
    If WinConsoleReadPointerEvent(Hcon, LongInt(@Ev), 0) = 0 Then
    Begin
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      { la fenetre ne rend pas les relachements : un clic = appui }
      If (Fs And 4) <> 0 Then Begin MouseEv(1, C, R); PollMouse := True; End
      Else If (Fs And 16) <> 0 Then Begin MouseEv(7, C, R); PollMouse := True; End
      Else If (Fs And $100) <> 0 Then Begin MouseEv(4, C, R); PollMouse := True; End
      Else If (Fs And $200) <> 0 Then Begin MouseEv(5, C, R); PollMouse := True; End;
    End;
  End
  Else If MouH <> 0 Then
  Begin
    N := 0;
    Repeat
      Inc(N);
      FillChar(Ev, SizeOf(Ev), 0);
      Wt := 0;
      If MouReadEventQue(LongInt(@Ev), LongInt(@Wt), MouH) <> 0 Then Break;
      If (Ev[0] Or Ev[1] Or Ev[2] Or Ev[3] Or Ev[4] Or Ev[5]) = 0 Then Break;
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      If (Fs And $100) <> 0 Then Begin MouseEv(4, C, R); PollMouse := True; Exit; End;
      If (Fs And $200) <> 0 Then Begin MouseEv(5, C, R); PollMouse := True; Exit; End;
      If (Fs And 6) <> 0 Then B1 := 1 Else B1 := 0;
      If (Fs And $18) <> 0 Then
      Begin
        MouB1 := B1;
        MouseEv(7, C, R);
        PollMouse := True;
        Exit;
      End;
      If (B1 = 1) And (MouB1 = 0) Then
      Begin
        MouB1 := 1; MouLastX := C; MouLastY := R;
        MouseEv(1, C, R);
        PollMouse := True;
        Exit;
      End
      Else If (B1 = 0) And (MouB1 = 1) Then
      Begin
        MouB1 := 0;
        MouseEv(3, C, R);
        PollMouse := True;
        Exit;
      End
      Else If (B1 = 1) And ((C <> MouLastX) Or (R <> MouLastY)) Then
      Begin
        MouLastX := C; MouLastY := R;
        MouseEv(2, C, R);
        PollMouse := True;
        Exit;
      End;
    Until N >= 32;
  End;
End;

Procedure MouseDone;
Begin
  HideMouse;
  If MouH <> 0 Then Dummy := MouClose(MouH);
  MouH := 0;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
  If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
  ConMouAtt := 0; ConKbd := 0;
End;

{ evenement sans attente : vrai s'il y en a un }
Function PeekEvent : Boolean;
Var K, St : LongInt;
Begin
  PeekEvent := False;
  EvType := 0;
  If TestMode Then
  Begin
    If TQHead <> TQTail Then
    Begin
      EvType := 1; EvKey := TQKey[TQHead]; EvSt := TQSt[TQHead];
      TQHead := (TQHead + 1) Mod MaxTQ;
      PeekEvent := True;
    End;
    Exit;
  End;
  K := PollKey;
  If K <> 0 Then
  Begin
    EvType := 1; EvKey := K;
    AltArmed := False;
    PeekEvent := True;
    Exit;
  End;
  If IsForeground And (Hcon = 0) Then
  Begin
    { Alt seul (enfonce puis relache sans autre touche) : barre de menus }
    St := KKbdCtl(0, 0);
    If (St And 8) <> 0 Then
    Begin
      If Not AltWasDown Then AltArmed := True;
      AltWasDown := True;
    End
    Else
    Begin
      If AltWasDown And AltArmed Then
      Begin
        AltWasDown := False; AltArmed := False;
        EvType := 1; EvKey := kAltAlone; EvSt := 0;
        PeekEvent := True;
        Exit;
      End;
      AltWasDown := False; AltArmed := False;
    End;
  End;
  If PollMouse Then PeekEvent := True;
End;

Procedure WaitEvent;
Begin
  Repeat
    Flush;
    If PeekEvent Then Exit;
    If TestMode Then
    Begin
      EvType := 1; EvKey := kEsc; EvSt := 0;
      Exit;
    End;
    Dummy := DosSleep(10);
  Until False;
End;

Function KShift : Boolean;
Begin
  KShift := (EvSt And 3) <> 0;
End;

Function KCtrl : Boolean;
Begin
  KCtrl := (EvSt And 4) <> 0;
End;

{ lettre d'une touche Alt+lettre (selon la disposition du clavier) }
Function AltLetter(K : LongInt) : Char;
Const
  Row1 : String[10] = 'QWERTYUIOP';
  Row2 : String[9] = 'ASDFGHJKL';
  Row3 : String[7] = 'ZXCVBNM';
Var C, Sc : LongInt;
Begin
  AltLetter := #0;
  If (K And 255) <> 0 Then Exit;
  Sc := K Shr 8;
  C := 0;
  If Not TestMode Then C := KKbdCtl(8, Sc);
  If (C >= Ord('a')) And (C <= Ord('z')) Then C := C - 32;
  If (C >= Ord('A')) And (C <= Ord('Z')) Then
  Begin
    AltLetter := Chr(C);
    Exit;
  End;
  If (Sc >= 16) And (Sc <= 25) Then AltLetter := Row1[Sc - 15]
  Else If (Sc >= 30) And (Sc <= 38) Then AltLetter := Row2[Sc - 29]
  Else If (Sc >= 44) And (Sc <= 50) Then AltLetter := Row3[Sc - 43];
End;

{ code d'Alt+lettre (pour la file des essais) }
Function AltKeyOf(C : Char) : LongInt;
Const Sc : Array[0..25] Of Byte = ($1E, $30, $2E, $20, $12, $21, $22, $23, $17, $24, $25, $26, $32,
                                    $31, $18, $19, $10, $13, $1F, $14, $16, $2F, $11, $2D, $15, $2C);
Begin
  C := UpCase(C);
  If (C >= 'A') And (C <= 'Z') Then AltKeyOf := Sc[Ord(C) - 65] Shl 8 Else AltKeyOf := 0;
End;

{ ==================================================================== }
{ Desassembleur x86 32 bits : repris d'OS2-Zero Debugger (OS2DBG.PAS)  }
{ ==================================================================== }

{ Le texte produit est colore : chaque morceau commence par un code    }
{ de couleur (Chr(1) instruction, Chr(2) registre, Chr(3) nombre,      }
{ Chr(4) symbole, Chr(5) ponctuation, Chr(6) mot-cle : ptr, prefixe). }

Const
  KMnem = 1; KReg = 2; KNum = 3; KSym = 4; KPun = 5; KKey = 6;
  R32 : Array[0..7] Of String[3] = ('eax', 'ecx', 'edx', 'ebx', 'esp', 'ebp', 'esi', 'edi');
  R16 : Array[0..7] Of String[3] = ('ax', 'cx', 'dx', 'bx', 'sp', 'bp', 'si', 'di');
  R8 : Array[0..7] Of String[3] = ('al', 'cl', 'dl', 'bl', 'ah', 'ch', 'dh', 'bh');
  RSeg : Array[0..7] Of String[3] = ('es', 'cs', 'ss', 'ds', 'fs', 'gs', '?', '?');
  Grp1 : Array[0..7] Of String[4] = ('add', 'or', 'adc', 'sbb', 'and', 'sub', 'xor', 'cmp');
  Grp2 : Array[0..7] Of String[4] = ('rol', 'ror', 'rcl', 'rcr', 'shl', 'shr', 'sal', 'sar');
  Grp3 : Array[0..7] Of String[4] = ('test', 'test', 'not', 'neg', 'mul', 'imul', 'div', 'idiv');
  CC : Array[0..15] Of String[3] = ('o', 'no', 'b', 'nb', 'z', 'nz', 'be', 'a', 's', 'ns', 'p', 'np', 'l', 'nl', 'le', 'g');

Var
  DBuf : Array[0..31] Of Byte;      { octets de l'instruction }
  DPos : LongInt;                   { prochain octet de DBuf }
  DAddr : LongInt;                  { adresse de l'instruction }
  DText : String;                   { texte colore }
  DTarget : LongInt;                { destination d'un saut ou d'un appel (-1) }
  DIsCall, DOps16, DBad : Boolean;
  DSeg : LongInt;                   { prefixe de segment (-1) }
  DRep : LongInt;                   { F2h, F3h ou 0 }

Function HexDig(V, N : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 1 To N Do
  Begin
    S := H[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexDig := S;
End;

{ nombre : decimal sous 10, sinon hexadecimal (0 devant une lettre) suivi de h }
Function NumStr(V : LongInt) : String;
Var S : String;
Begin
  If (V >= 0) And (V < 10) Then
  Begin
    NumStr := Chr(48 + V);
    Exit;
  End;
  S := HexDig(V, 8);
  While (Length(S) > 1) And (S[1] = '0') Do Delete(S, 1, 1);
  If S[1] >= 'A' Then S := '0' + S;
  NumStr := S + 'h';
End;

Procedure Em(K : LongInt; S : String);
Begin
  DText := DText + Chr(K) + S;
End;

Function Fb : LongInt;
Begin
  Fb := DBuf[DPos];
  Inc(DPos);
End;

Function Fw : LongInt;
Begin
  Fw := DBuf[DPos] Or (DBuf[DPos + 1] Shl 8);
  Inc(DPos, 2);
End;

Function Fd : LongInt;
Begin
  Fd := DBuf[DPos] Or (DBuf[DPos + 1] Shl 8) Or (DBuf[DPos + 2] Shl 16) Or (DBuf[DPos + 3] Shl 24);
  Inc(DPos, 4);
End;

Function Sx8(V : LongInt) : LongInt;
Begin
  If V >= $80 Then V := V - $100;
  Sx8 := V;
End;

Function Sx16(V : LongInt) : LongInt;
Begin
  If V >= $8000 Then V := V - $10000;
  Sx16 := V;
End;

{ symbole d'une adresse (defini plus loin par le debogueur) }
Function SymOf(A : LongInt) : String; Forward;

Procedure EmAddr(A : LongInt);
Var S : String;
Begin
  S := SymOf(A);
  If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(A, 8) + 'h');
End;

Procedure EmMnem(S : String);
Begin
  If DRep = $F3 Then Em(KKey, 'rep ')
  Else If DRep = $F2 Then Em(KKey, 'repne ');
  DRep := 0;
  Em(KMnem, S);
  Em(KPun, ' ');
End;

Procedure EmReg(Size, R : LongInt);
Begin
  Case Size Of
    1 : Em(KReg, R8[R And 7]);
    2 : Em(KReg, R16[R And 7]);
  Else
    Em(KReg, R32[R And 7]);
  End;
End;

Procedure EmImm(V : LongInt);
Var S : String;
Begin
  S := '';
  If (V >= $400000) Or (V < -$10000) Then S := SymOf(V);
  If S <> '' Then
  Begin
    Em(KKey, 'offset ');
    Em(KSym, S);
  End
  Else Em(KNum, NumStr(V));
End;

Procedure Comma;
Begin
  Em(KPun, ',');
End;

{ operande memoire ou registre du ModR/M (Size : 0 sans taille, 1, 2, 4,
  6 fword, 8 qword, 10 tbyte) }
Procedure EmRM(Md, Rm, Size : LongInt);
Var Sib, Base, Idx, Sc, Disp : LongInt; HasBase, HasIdx, First : Boolean; S : String;
Begin
  If Md = 3 Then
  Begin
    EmReg(Size, Rm);
    Exit;
  End;
  Case Size Of
    1 : Em(KKey, 'byte ptr ');
    2 : Em(KKey, 'word ptr ');
    4 : Em(KKey, 'dword ptr ');
    6 : Em(KKey, 'fword ptr ');
    8 : Em(KKey, 'qword ptr ');
    10 : Em(KKey, 'tbyte ptr ');
  End;
  If DSeg >= 0 Then
  Begin
    Em(KReg, RSeg[DSeg]);
    Em(KPun, ':');
  End;
  HasBase := True; HasIdx := False; Base := Rm; Idx := 0; Sc := 0; Disp := 0;
  If Rm = 4 Then
  Begin
    Sib := Fb;
    Sc := Sib Shr 6; Idx := (Sib Shr 3) And 7; Base := Sib And 7;
    HasIdx := Idx <> 4;
    If (Base = 5) And (Md = 0) Then
    Begin
      HasBase := False;
      Disp := Fd;
    End;
  End
  Else If (Rm = 5) And (Md = 0) Then
  Begin
    HasBase := False;
    Disp := Fd;
    Em(KPun, '[');
    S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(Disp, 8) + 'h');
    Em(KPun, ']');
    Exit;
  End;
  If Md = 1 Then Disp := Sx8(Fb)
  Else If Md = 2 Then Disp := Fd;
  Em(KPun, '[');
  First := True;
  If HasBase Then
  Begin
    Em(KReg, R32[Base]);
    First := False;
  End;
  If HasIdx Then
  Begin
    If Not First Then Em(KPun, '+');
    Em(KReg, R32[Idx]);
    If Sc > 0 Then
    Begin
      Em(KPun, '*');
      Em(KNum, Chr(48 + (1 Shl Sc)));
    End;
    First := False;
  End;
  If First Then
  Begin
    S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(Disp, 8) + 'h');
  End
  Else If Disp < 0 Then
  Begin
    Em(KPun, '-');
    Em(KNum, NumStr(-Disp));
  End
  Else If Disp > 0 Then
  Begin
    Em(KPun, '+');
    S := '';
    If Disp >= $400000 Then S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, NumStr(Disp));
  End;
  Em(KPun, ']');
End;

Procedure EmRel(Rel : LongInt);
Begin
  DTarget := DAddr + DPos + Rel;
  EmAddr(DTarget);
End;

{ instructions du coprocesseur (D8h a DFh) }
Procedure DisFpu(Op : LongInt);
Const
  MD8 : Array[0..7] Of String[5] = ('fadd', 'fmul', 'fcom', 'fcomp', 'fsub', 'fsubr', 'fdiv', 'fdivr');
  MDA : Array[0..7] Of String[6] = ('fiadd', 'fimul', 'ficom', 'ficomp', 'fisub', 'fisubr', 'fidiv', 'fidivr');
  D9R : Array[0..31] Of String[7] = ('fchs', 'fabs', '?', '?', 'ftst', 'fxam', '?', '?',
    'fld1', 'fldl2t', 'fldl2e', 'fldpi', 'fldlg2', 'fldln2', 'fldz', '?',
    'f2xm1', 'fyl2x', 'fptan', 'fpatan', 'fxtract', 'fprem1', 'fdecstp', 'fincstp',
    'fprem', 'fyl2xp1', 'fsqrt', 'fsincos', 'frndint', 'fscale', 'fsin', 'fcos');
Var M, Md, R, Rm : LongInt; S : String;
Begin
  M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  If Md <> 3 Then
  Begin
    Case Op Of
      $D8 : Begin EmMnem(MD8[R]); EmRM(Md, Rm, 4); End;
      $DC : Begin EmMnem(MD8[R]); EmRM(Md, Rm, 8); End;
      $DA : Begin EmMnem(MDA[R]); EmRM(Md, Rm, 4); End;
      $DE : Begin EmMnem(MDA[R]); EmRM(Md, Rm, 2); End;
      $D9 :
        Case R Of
          0 : Begin EmMnem('fld'); EmRM(Md, Rm, 4); End;
          2 : Begin EmMnem('fst'); EmRM(Md, Rm, 4); End;
          3 : Begin EmMnem('fstp'); EmRM(Md, Rm, 4); End;
          4 : Begin EmMnem('fldenv'); EmRM(Md, Rm, 0); End;
          5 : Begin EmMnem('fldcw'); EmRM(Md, Rm, 2); End;
          6 : Begin EmMnem('fnstenv'); EmRM(Md, Rm, 0); End;
          7 : Begin EmMnem('fnstcw'); EmRM(Md, Rm, 2); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DB :
        Case R Of
          0 : Begin EmMnem('fild'); EmRM(Md, Rm, 4); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 4); End;
          2 : Begin EmMnem('fist'); EmRM(Md, Rm, 4); End;
          3 : Begin EmMnem('fistp'); EmRM(Md, Rm, 4); End;
          5 : Begin EmMnem('fld'); EmRM(Md, Rm, 10); End;
          7 : Begin EmMnem('fstp'); EmRM(Md, Rm, 10); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DD :
        Case R Of
          0 : Begin EmMnem('fld'); EmRM(Md, Rm, 8); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 8); End;
          2 : Begin EmMnem('fst'); EmRM(Md, Rm, 8); End;
          3 : Begin EmMnem('fstp'); EmRM(Md, Rm, 8); End;
          4 : Begin EmMnem('frstor'); EmRM(Md, Rm, 0); End;
          6 : Begin EmMnem('fnsave'); EmRM(Md, Rm, 0); End;
          7 : Begin EmMnem('fnstsw'); EmRM(Md, Rm, 2); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DF :
        Case R Of
          0 : Begin EmMnem('fild'); EmRM(Md, Rm, 2); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 2); End;
          2 : Begin EmMnem('fist'); EmRM(Md, Rm, 2); End;
          3 : Begin EmMnem('fistp'); EmRM(Md, Rm, 2); End;
          4 : Begin EmMnem('fbld'); EmRM(Md, Rm, 10); End;
          5 : Begin EmMnem('fild'); EmRM(Md, Rm, 8); End;
          6 : Begin EmMnem('fbstp'); EmRM(Md, Rm, 10); End;
          7 : Begin EmMnem('fistp'); EmRM(Md, Rm, 8); End;
        End;
    End;
    Exit;
  End;
  { formes registre : st, st(i) }
  S := 'st(' + Chr(48 + Rm) + ')';
  Case Op Of
    $D8 : Begin EmMnem(MD8[R]); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DC :
      Begin
        Case R Of
          4 : EmMnem('fsubr');
          5 : EmMnem('fsub');
          6 : EmMnem('fdivr');
          7 : EmMnem('fdiv');
        Else EmMnem(MD8[R]);
        End;
        Em(KReg, S); Comma; Em(KReg, 'st');
      End;
    $DE :
      If M = $D9 Then EmMnem('fcompp')
      Else
      Begin
        Case R Of
          0 : EmMnem('faddp');
          1 : EmMnem('fmulp');
          4 : EmMnem('fsubrp');
          5 : EmMnem('fsubp');
          6 : EmMnem('fdivrp');
          7 : EmMnem('fdivp');
        Else EmMnem(MD8[R] + 'p');
        End;
        Em(KReg, S); Comma; Em(KReg, 'st');
      End;
    $D9 :
      If R = 0 Then Begin EmMnem('fld'); Em(KReg, S); End
      Else If R = 1 Then Begin EmMnem('fxch'); Em(KReg, S); End
      Else If M = $D0 Then EmMnem('fnop')
      Else If M >= $E0 Then EmMnem(D9R[M - $E0])
      Else EmMnem('(bad)');
    $DA :
      If M = $E9 Then EmMnem('fucompp')
      Else Begin EmMnem('fcmov'); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DB :
      If M = $E2 Then EmMnem('fnclex')
      Else If M = $E3 Then EmMnem('fninit')
      Else If R = 5 Then Begin EmMnem('fucomi'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else If R = 6 Then Begin EmMnem('fcomi'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else Begin EmMnem('fcmovn'); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DD :
      Case R Of
        0 : Begin EmMnem('ffree'); Em(KReg, S); End;
        2 : Begin EmMnem('fst'); Em(KReg, S); End;
        3 : Begin EmMnem('fstp'); Em(KReg, S); End;
        4 : Begin EmMnem('fucom'); Em(KReg, S); End;
        5 : Begin EmMnem('fucomp'); Em(KReg, S); End;
      Else EmMnem('(bad)');
      End;
    $DF :
      If M = $E0 Then Begin EmMnem('fnstsw'); Em(KReg, 'ax'); End
      Else If R = 5 Then Begin EmMnem('fucomip'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else If R = 6 Then Begin EmMnem('fcomip'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else EmMnem('(bad)');
  End;
End;

{ instructions a deux octets (0Fh xx) }
Procedure Dis0F;
Var Op, M, Md, R, Rm, Sz : LongInt;
  Procedure ModRM;
  Begin
    M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  End;
Begin
  Op := Fb;
  If DOps16 Then Sz := 2 Else Sz := 4;
  Case Op Of
    $80..$8F :
      Begin
        EmMnem('j' + CC[Op - $80]);
        EmRel(Fd);
      End;
    $90..$9F :
      Begin
        ModRM;
        EmMnem('set' + CC[Op - $90]);
        EmRM(Md, Rm, 1);
      End;
    $40..$4F :
      Begin
        ModRM;
        EmMnem('cmov' + CC[Op - $40]);
        EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz);
      End;
    $B6, $B7, $BE, $BF :
      Begin
        ModRM;
        If Op < $BE Then EmMnem('movzx') Else EmMnem('movsx');
        EmReg(Sz, R); Comma;
        If (Op And 1) = 0 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, 2);
      End;
    $AF : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
    $A3, $AB, $B3, $BB :
      Begin
        ModRM;
        Case Op Of
          $A3 : EmMnem('bt');
          $AB : EmMnem('bts');
          $B3 : EmMnem('btr');
        Else EmMnem('btc');
        End;
        EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R);
      End;
    $BA :
      Begin
        ModRM;
        Case R Of
          4 : EmMnem('bt');
          5 : EmMnem('bts');
          6 : EmMnem('btr');
        Else EmMnem('btc');
        End;
        EmRM(Md, Rm, Sz); Comma; EmImm(Fb);
      End;
    $BC, $BD :
      Begin
        ModRM;
        If Op = $BC Then EmMnem('bsf') Else EmMnem('bsr');
        EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz);
      End;
    $A4, $A5, $AC, $AD :
      Begin
        ModRM;
        If Op < $AC Then EmMnem('shld') Else EmMnem('shrd');
        EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); Comma;
        If (Op And 1) = 0 Then EmImm(Fb) Else Em(KReg, 'cl');
      End;
    $B0, $B1 : Begin ModRM; EmMnem('cmpxchg'); If Op = $B0 Then Sz := 1; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $C0, $C1 : Begin ModRM; EmMnem('xadd'); If Op = $C0 Then Sz := 1; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $C8..$CF : Begin EmMnem('bswap'); EmReg(4, Op - $C8); End;
    $A0 : Begin EmMnem('push'); Em(KReg, 'fs'); End;
    $A1 : Begin EmMnem('pop'); Em(KReg, 'fs'); End;
    $A8 : Begin EmMnem('push'); Em(KReg, 'gs'); End;
    $A9 : Begin EmMnem('pop'); Em(KReg, 'gs'); End;
    $A2 : EmMnem('cpuid');
    $31 : EmMnem('rdtsc');
    $06 : EmMnem('clts');
    $08 : EmMnem('invd');
    $09 : EmMnem('wbinvd');
    $0B : EmMnem('ud2');
    $20, $22 :
      Begin
        ModRM;
        EmMnem('mov');
        If Op = $20 Then Begin EmReg(4, Rm); Comma; Em(KReg, 'cr' + Chr(48 + R)); End
        Else Begin Em(KReg, 'cr' + Chr(48 + R)); Comma; EmReg(4, Rm); End;
      End;
    $00 :
      Begin
        ModRM;
        Case R Of
          0 : EmMnem('sldt');
          1 : EmMnem('str');
          2 : EmMnem('lldt');
          3 : EmMnem('ltr');
          4 : EmMnem('verr');
          5 : EmMnem('verw');
        Else EmMnem('(bad)');
        End;
        EmRM(Md, Rm, 2);
      End;
    $01 :
      Begin
        ModRM;
        Case R Of
          0 : EmMnem('sgdt');
          1 : EmMnem('sidt');
          2 : EmMnem('lgdt');
          3 : EmMnem('lidt');
          4 : EmMnem('smsw');
          6 : EmMnem('lmsw');
          7 : EmMnem('invlpg');
        Else EmMnem('(bad)');
        End;
        If (R = 4) Or (R = 6) Then EmRM(Md, Rm, 2) Else EmRM(Md, Rm, 0);
      End;
  Else
    Begin
      Em(KMnem, 'db');
      Em(KPun, ' ');
      Em(KNum, '0Fh');
      Comma;
      Em(KNum, HexDig(Op, 2) + 'h');
      DBad := True;
    End;
  End;
End;

{ desassembler l'instruction de DBuf (adresse A) ; rend sa longueur }
Function Disasm(A : LongInt) : LongInt;
Var Op, M, Md, R, Rm, Sz, V, N : LongInt; Done : Boolean;
  Procedure ModRM;
  Begin
    M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  End;
  Procedure ImmV;
  Begin
    If DOps16 Then EmImm(Fw) Else EmImm(Fd);
  End;
Begin
  DAddr := A; DPos := 0; DText := ''; DTarget := -1; DIsCall := False; DOps16 := False; DBad := False;
  DSeg := -1; DRep := 0;
  { prefixes }
  Done := False; N := 0;
  Repeat
    Op := DBuf[DPos];
    Case Op Of
      $66 : Begin DOps16 := True; Inc(DPos); End;
      $67 : Inc(DPos);
      $F2, $F3 : Begin DRep := Op; Inc(DPos); End;
      $F0 : Begin Em(KKey, 'lock '); Inc(DPos); End;
      $26 : Begin DSeg := 0; Inc(DPos); End;
      $2E : Begin DSeg := 1; Inc(DPos); End;
      $36 : Begin DSeg := 2; Inc(DPos); End;
      $3E : Begin DSeg := 3; Inc(DPos); End;
      $64 : Begin DSeg := 4; Inc(DPos); End;
      $65 : Begin DSeg := 5; Inc(DPos); End;
    Else Done := True;
    End;
    Inc(N);
  Until Done Or (N > 6);
  If DOps16 Then Sz := 2 Else Sz := 4;
  Op := Fb;
  Case Op Of
    $00..$3F :
      If (Op And 7) <= 5 Then
      Begin
        EmMnem(Grp1[Op Shr 3]);
        Case Op And 7 Of
          0 : Begin ModRM; EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
          1 : Begin ModRM; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
          2 : Begin ModRM; EmReg(1, R); Comma; EmRM(Md, Rm, 1); End;
          3 : Begin ModRM; EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
          4 : Begin Em(KReg, 'al'); Comma; EmImm(Fb); End;
          5 : Begin EmReg(Sz, 0); Comma; ImmV; End;
        End;
      End
      Else
        Case Op Of
          $06, $0E, $16, $1E : Begin EmMnem('push'); Em(KReg, RSeg[Op Shr 3]); End;
          $07, $17, $1F : Begin EmMnem('pop'); Em(KReg, RSeg[Op Shr 3]); End;
          $27 : EmMnem('daa');
          $2F : EmMnem('das');
          $37 : EmMnem('aaa');
          $3F : EmMnem('aas');
          $0F : Dis0F;
        Else Begin EmMnem('(bad)'); DBad := True; End;
        End;
    $40..$47 : Begin EmMnem('inc'); EmReg(Sz, Op - $40); End;
    $48..$4F : Begin EmMnem('dec'); EmReg(Sz, Op - $48); End;
    $50..$57 : Begin EmMnem('push'); EmReg(Sz, Op - $50); End;
    $58..$5F : Begin EmMnem('pop'); EmReg(Sz, Op - $58); End;
    $60 : If DOps16 Then EmMnem('pusha') Else EmMnem('pushad');
    $61 : If DOps16 Then EmMnem('popa') Else EmMnem('popad');
    $62 : Begin ModRM; EmMnem('bound'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz * 2); End;
    $63 : Begin ModRM; EmMnem('arpl'); EmRM(Md, Rm, 2); Comma; EmReg(2, R); End;
    $68 : Begin EmMnem('push'); If DOps16 Then EmImm(Fw) Else Begin V := Fd; If SymOf(V) <> '' Then EmAddr(V) Else EmImm(V); End; End;
    $6A : Begin EmMnem('push'); EmImm(Sx8(Fb) And $FFFFFFFF); End;
    $69 : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); Comma; ImmV; End;
    $6B : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); Comma; EmImm(Sx8(Fb)); End;
    $6C : EmMnem('insb');
    $6D : If DOps16 Then EmMnem('insw') Else EmMnem('insd');
    $6E : EmMnem('outsb');
    $6F : If DOps16 Then EmMnem('outsw') Else EmMnem('outsd');
    $70..$7F : Begin EmMnem('j' + CC[Op - $70]); EmRel(Sx8(Fb)); End;
    $80, $82 : Begin ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, 1); Comma; EmImm(Fb); End;
    $81 : Begin ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, Sz); Comma; ImmV; End;
    $83 :
      Begin
        ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, Sz); Comma;
        V := Sx8(Fb);
        If V < 0 Then Begin Em(KPun, '-'); EmImm(-V); End Else EmImm(V);
      End;
    $84 : Begin ModRM; EmMnem('test'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $85 : Begin ModRM; EmMnem('test'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $86 : Begin ModRM; EmMnem('xchg'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $87 : Begin ModRM; EmMnem('xchg'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $88 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $89 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $8A : Begin ModRM; EmMnem('mov'); EmReg(1, R); Comma; EmRM(Md, Rm, 1); End;
    $8B : Begin ModRM; EmMnem('mov'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
    $8C : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 2); Comma; Em(KReg, RSeg[R]); End;
    $8D : Begin ModRM; EmMnem('lea'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 0); End;
    $8E : Begin ModRM; EmMnem('mov'); Em(KReg, RSeg[R]); Comma; EmRM(Md, Rm, 2); End;
    $8F : Begin ModRM; EmMnem('pop'); EmRM(Md, Rm, Sz); End;
    $90 : If DRep = $F3 Then Begin DRep := 0; EmMnem('pause'); End Else EmMnem('nop');
    $91..$97 : Begin EmMnem('xchg'); EmReg(Sz, 0); Comma; EmReg(Sz, Op - $90); End;
    $98 : If DOps16 Then EmMnem('cbw') Else EmMnem('cwde');
    $99 : If DOps16 Then EmMnem('cwd') Else EmMnem('cdq');
    $9A : Begin EmMnem('call'); Em(KKey, 'far '); V := Fd; Em(KNum, HexDig(Fw, 4)); Em(KPun, ':'); Em(KNum, HexDig(V, 8)); DIsCall := True; End;
    $9B : EmMnem('wait');
    $9C : If DOps16 Then EmMnem('pushf') Else EmMnem('pushfd');
    $9D : If DOps16 Then EmMnem('popf') Else EmMnem('popfd');
    $9E : EmMnem('sahf');
    $9F : EmMnem('lahf');
    $A0..$A3 :
      Begin
        EmMnem('mov'); V := Fd;
        If Op = $A0 Then Begin Em(KReg, 'al'); Comma; End
        Else If Op = $A1 Then Begin EmReg(Sz, 0); Comma; End;
        If Odd(Op) Then Begin If DOps16 Then Em(KKey, 'word ptr ') Else Em(KKey, 'dword ptr '); End
        Else Em(KKey, 'byte ptr ');
        Em(KPun, '['); EmAddr(V); Em(KPun, ']');
        If Op = $A2 Then Begin Comma; Em(KReg, 'al'); End
        Else If Op = $A3 Then Begin Comma; EmReg(Sz, 0); End;
      End;
    $A4 : EmMnem('movsb');
    $A5 : If DOps16 Then EmMnem('movsw') Else EmMnem('movsd');
    $A6 : EmMnem('cmpsb');
    $A7 : If DOps16 Then EmMnem('cmpsw') Else EmMnem('cmpsd');
    $A8 : Begin EmMnem('test'); Em(KReg, 'al'); Comma; EmImm(Fb); End;
    $A9 : Begin EmMnem('test'); EmReg(Sz, 0); Comma; ImmV; End;
    $AA : EmMnem('stosb');
    $AB : If DOps16 Then EmMnem('stosw') Else EmMnem('stosd');
    $AC : EmMnem('lodsb');
    $AD : If DOps16 Then EmMnem('lodsw') Else EmMnem('lodsd');
    $AE : EmMnem('scasb');
    $AF : If DOps16 Then EmMnem('scasw') Else EmMnem('scasd');
    $B0..$B7 : Begin EmMnem('mov'); EmReg(1, Op - $B0); Comma; EmImm(Fb); End;
    $B8..$BF :
      Begin
        EmMnem('mov'); EmReg(Sz, Op - $B8); Comma;
        If DOps16 Then EmImm(Fw)
        Else
        Begin
          V := Fd;
          If (V >= $400000) And (SymOf(V) <> '') Then EmAddr(V) Else EmImm(V);
        End;
      End;
    $C0, $C1 :
      Begin
        ModRM; EmMnem(Grp2[R]);
        If Op = $C0 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, Sz);
        Comma; EmImm(Fb);
      End;
    $C2 : Begin EmMnem('ret'); EmImm(Fw); End;
    $C3 : EmMnem('ret');
    $C4 : Begin ModRM; EmMnem('les'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 6); End;
    $C5 : Begin ModRM; EmMnem('lds'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 6); End;
    $C6 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 1); Comma; EmImm(Fb); End;
    $C7 :
      Begin
        ModRM; EmMnem('mov'); EmRM(Md, Rm, Sz); Comma;
        If DOps16 Then EmImm(Fw)
        Else
        Begin
          V := Fd;
          If (V >= $400000) And (SymOf(V) <> '') Then EmAddr(V) Else EmImm(V);
        End;
      End;
    $C8 : Begin EmMnem('enter'); EmImm(Fw); Comma; EmImm(Fb); End;
    $C9 : EmMnem('leave');
    $CA : Begin EmMnem('retf'); EmImm(Fw); End;
    $CB : EmMnem('retf');
    $CC : EmMnem('int3');
    $CD : Begin EmMnem('int'); EmImm(Fb); End;
    $CE : EmMnem('into');
    $CF : If DOps16 Then EmMnem('iret') Else EmMnem('iretd');
    $D0..$D3 :
      Begin
        ModRM; EmMnem(Grp2[R]);
        If Odd(Op) Then EmRM(Md, Rm, Sz) Else EmRM(Md, Rm, 1);
        Comma;
        If Op >= $D2 Then Em(KReg, 'cl') Else EmImm(1);
      End;
    $D4 : Begin EmMnem('aam'); EmImm(Fb); End;
    $D5 : Begin EmMnem('aad'); EmImm(Fb); End;
    $D6 : EmMnem('salc');
    $D7 : EmMnem('xlat');
    $D8..$DF : DisFpu(Op);
    $E0 : Begin EmMnem('loopne'); EmRel(Sx8(Fb)); End;
    $E1 : Begin EmMnem('loope'); EmRel(Sx8(Fb)); End;
    $E2 : Begin EmMnem('loop'); EmRel(Sx8(Fb)); End;
    $E3 : Begin EmMnem('jecxz'); EmRel(Sx8(Fb)); End;
    $E4 : Begin EmMnem('in'); Em(KReg, 'al'); Comma; EmImm(Fb); End;
    $E5 : Begin EmMnem('in'); EmReg(Sz, 0); Comma; EmImm(Fb); End;
    $E6 : Begin EmMnem('out'); EmImm(Fb); Comma; Em(KReg, 'al'); End;
    $E7 : Begin EmMnem('out'); EmImm(Fb); Comma; EmReg(Sz, 0); End;
    $E8 : Begin EmMnem('call'); EmRel(Fd); DIsCall := True; End;
    $E9 : Begin EmMnem('jmp'); EmRel(Fd); End;
    $EA : Begin EmMnem('jmp'); Em(KKey, 'far '); V := Fd; Em(KNum, HexDig(Fw, 4)); Em(KPun, ':'); Em(KNum, HexDig(V, 8)); End;
    $EB : Begin EmMnem('jmp'); Em(KKey, 'short '); EmRel(Sx8(Fb)); End;
    $EC : Begin EmMnem('in'); Em(KReg, 'al'); Comma; Em(KReg, 'dx'); End;
    $ED : Begin EmMnem('in'); EmReg(Sz, 0); Comma; Em(KReg, 'dx'); End;
    $EE : Begin EmMnem('out'); Em(KReg, 'dx'); Comma; Em(KReg, 'al'); End;
    $EF : Begin EmMnem('out'); Em(KReg, 'dx'); Comma; EmReg(Sz, 0); End;
    $F1 : EmMnem('int1');
    $F4 : EmMnem('hlt');
    $F5 : EmMnem('cmc');
    $F6, $F7 :
      Begin
        ModRM; EmMnem(Grp3[R]);
        If Op = $F6 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, Sz);
        If R < 2 Then
        Begin
          Comma;
          If Op = $F6 Then EmImm(Fb) Else ImmV;
        End;
      End;
    $F8 : EmMnem('clc');
    $F9 : EmMnem('stc');
    $FA : EmMnem('cli');
    $FB : EmMnem('sti');
    $FC : EmMnem('cld');
    $FD : EmMnem('std');
    $FE :
      Begin
        ModRM;
        If R = 0 Then EmMnem('inc') Else If R = 1 Then EmMnem('dec') Else EmMnem('(bad)');
        EmRM(Md, Rm, 1);
      End;
    $FF :
      Begin
        ModRM;
        Case R Of
          0 : Begin EmMnem('inc'); EmRM(Md, Rm, Sz); End;
          1 : Begin EmMnem('dec'); EmRM(Md, Rm, Sz); End;
          2 : Begin EmMnem('call'); EmRM(Md, Rm, Sz); DIsCall := True; End;
          3 : Begin EmMnem('call'); Em(KKey, 'far '); EmRM(Md, Rm, 6); DIsCall := True; End;
          4 : Begin EmMnem('jmp'); EmRM(Md, Rm, Sz); End;
          5 : Begin EmMnem('jmp'); Em(KKey, 'far '); EmRM(Md, Rm, 6); End;
          6 : Begin EmMnem('push'); EmRM(Md, Rm, Sz); End;
        Else Begin EmMnem('(bad)'); DBad := True; End;
        End;
      End;
  Else
    Begin
      Em(KMnem, 'db');
      Em(KPun, ' ');
      Em(KNum, HexDig(Op, 2) + 'h');
      DBad := True;
    End;
  End;
  { espace final des instructions sans operande }
  While (Length(DText) > 0) And (DText[Length(DText)] = ' ') Do Delete(DText, Length(DText), 1);
  If (Length(DText) > 0) And (DText[Length(DText)] = Chr(KPun)) Then Delete(DText, Length(DText), 1);
  If DPos < 1 Then DPos := 1;
  If DPos > 15 Then DPos := 15;
  Disasm := DPos;
End;

{ texte sans les codes de couleur }
Function PlainText(S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 1 To Length(S) Do If Ord(S[I]) >= 32 Then R := R + S[I];
  PlainText := R;
End;


{ ==================================================================== }
{ Debogueur : programme debogue (KrnTaskCtl 60 a 74), d'apres         }
{ OS2-Zero Debugger (APPS/OS2DBG.PAS)                                 }
{ ==================================================================== }

Type
  TLongArr = Array[0..262143] Of LongInt;
  PLongArr = ^TLongArr;

Const
  LiMax = 262144;                { lignes du source au plus (carte .MAP) }
  HwMax = 4;                     { points d'arret materiels (DR0 a DR3) }
  { ordre des registres rendus par le noyau (KrnTaskCtl 62) }
  rEAX = 0; rEBX = 1; rECX = 2; rEDX = 3; rESI = 4; rEDI = 5; rEBP = 6; rESP = 7;
  rEIP = 8; rEFL = 9; rCS = 10; rDS = 11; rES = 12; rFS = 13;
  RName : Array[0..13] Of String[3] = ('EAX', 'EBX', 'ECX', 'EDX', 'ESI', 'EDI', 'EBP', 'ESP',
                                       'EIP', 'EFL', 'CS', 'DS', 'ES', 'FS');
  { ordre d'affichage de CodeView }
  RShow : Array[0..9] Of Byte = (0, 1, 2, 3, 7, 6, 4, 5, 8, 9);
  { drapeaux (CodeView) : bit, mis, non mis }
  FlBit : Array[0..7] Of Byte = (11, 10, 9, 7, 6, 4, 2, 0);
  FlSet : Array[0..7] Of String[2] = ('OV', 'DN', 'EI', 'NG', 'ZR', 'AC', 'PE', 'CY');
  FlClr : Array[0..7] Of String[2] = ('NV', 'UP', 'DI', 'PL', 'NZ', 'NA', 'PO', 'NC');

Var
  ExePath, ExeArgs, ModName : String;
  Pid : LongInt;                   { PID du programme debogue (0 : aucun) }
  DState : LongInt;                { 0 aucun, 1 s'execute, 2 arrete, 3 termine }
  Regs, OldRegs : Array[0..15] Of LongInt;
  HaveOld : Boolean;
  ImgBase, ImgSize, ImgEntry, ImgLx, DataVa, CodeLo, CodeHi : LongInt;
  ExitCode, LastEv : LongInt;
  Pausing : Boolean;
  { points d'arret : BpA = -1 pour un point d'arret sur expression seule ;
    BpKind 0 a l'adresse, 1 a l'adresse si expr vraie, 2 a l'adresse si
    expr a change, 3 quand expr est vraie, 4 quand expr change }
  BpA, BpKind, BpPass, BpOld : Array[0..BpMax] Of LongInt;
  BpOrig : Array[0..BpMax] Of Byte;
  BpEn : Array[0..BpMax] Of Boolean;
  BpCond : Array[0..BpMax] Of String[60];
  BpN, TmpBp : LongInt;
  BpIn : Boolean;
  { symboles, tries par adresse ; SymC : adresse de code (etiquette) ;
    SymL : ligne de l'en-tete dans le source (-1) }
  SymA, SymL : Array[0..SymMax - 1] Of LongInt;
  SymS : Array[0..SymMax - 1] Of String[39];
  SymC : Array[0..SymMax - 1] Of Boolean;
  SymN : LongInt;
  SymOk, MapOk : Boolean;
  ModBase : Array[0..31] Of LongInt;
  ModNm : Array[0..31] Of String[12];
  ModN : LongInt;
  { memoire du programme : requete du noyau, antememoires }
  MemReq : Array[0..2] Of LongInt;
  CBuf : Array[0..4127] Of Byte;
  CBase, CLen : LongInt;
  RcBuf : Array[0..4127] Of Byte;
  RcBase, RcLen : LongInt;
  { coprocesseur (KrnTaskCtl 71) }
  Fpu : Array[0..107] Of Byte;
  FpuOk : Boolean;
  { demande 148 : lignes du source de la carte .MAP (OS2PC -GD : lignes
    "LINE numero adresse", adresses croissantes) : LiL ligne (0 = la
    premiere du fichier), LiA adresse de son debut ; LiOk : le pas a pas
    du mode Source avance d'une ligne }
  LiN, LiCap : LongInt;
  LiL, LiA : PLongArr;
  LiOk : Boolean;
  LiSrc : String;                  { fichier source nomme par la carte (LINES) }
  { points d'arret materiels permanents (BP dans une DLL partagee,
    KrnTaskCtl 73) }
  HwA : Array[0..HwMax - 1] Of LongInt;
  { exception en attente : ExcPend tant que le programme est arrete sur
    une exception ; ExcFixed quand une correction (registre, memoire)
    demande la reprise de l'instruction (KrnTaskCtl 74) }
  ExcPend, ExcFixed : Boolean;
  { pile des appels }
  CallA, CallF : Array[0..15] Of LongInt;
  CallN : LongInt;

Procedure CmdOut(S : String); Forward;
Procedure Refresh; Forward;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexDig(V, 8);
End;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := HexDig(V, 4);
End;

Function Hex2(V : LongInt) : String;
Begin
  Hex2 := HexDig(V, 2);
End;

{ --------------------------------------------- memoire du programme }

Function ReadMem(A, N, Dst : LongInt) : LongInt;
Begin
  MemReq[0] := A; MemReq[1] := N; MemReq[2] := Dst;
  ReadMem := KDbg(64, Pid, LongInt(@MemReq), 0);
End;

Function WriteMem(A, N, Src : LongInt) : LongInt;
Begin
  MemReq[0] := A; MemReq[1] := N; MemReq[2] := Src;
  WriteMem := KDbg(65, Pid, LongInt(@MemReq), 0);
  RcLen := 0; CLen := 0;
End;

{ lire jusqu'a N octets ; rend le nombre d'octets lisibles a partir de A }
Function ReadSafe(A, N, Dst : LongInt) : LongInt;
Var Done, C : LongInt;
Begin
  ReadSafe := 0;
  If (Pid = 0) Or (N <= 0) Or (DState <> 2) Then Exit;
  If ReadMem(A, N, Dst) = N Then
  Begin
    ReadSafe := N;
    Exit;
  End;
  Done := 0;
  While Done < N Do
  Begin
    C := 4096 - ((A + Done) And 4095);
    If C > N - Done Then C := N - Done;
    If ReadMem(A + Done, C, Dst + Done) <> C Then Break;
    Done := Done + C;
  End;
  ReadSafe := Done;
End;

{ octet, mot, double mot du programme (antememoire RcBuf) ; -1 illisible }
Function PrB(A : LongInt) : LongInt;
Begin
  If (A < RcBase) Or (A >= RcBase + RcLen) Then
  Begin
    RcBase := A;
    RcLen := ReadSafe(A, 4096, LongInt(@RcBuf));
  End;
  If (A >= RcBase) And (A < RcBase + RcLen) Then PrB := RcBuf[A - RcBase] Else PrB := -1;
End;

Function PrW(A : LongInt) : LongInt;
Begin
  PrW := (PrB(A) And 255) Or ((PrB(A + 1) And 255) Shl 8);
End;

Function PrL(A : LongInt) : LongInt;
Begin
  PrL := PrW(A) Or (PrW(A + 2) Shl 16);
End;

Function PrOk(A : LongInt) : Boolean;
Begin
  PrOk := PrB(A) >= 0;
End;

Function PrStr(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  C := PrB(A);
  While (C > 0) And (Length(S) < 60) Do
  Begin
    S := S + Chr(C);
    Inc(A);
    C := PrB(A);
  End;
  PrStr := S;
End;

{ DBuf <- les octets de l'instruction a A (antememoire du code) }
Function CodeAt(A : LongInt) : Boolean;
Var I, N : LongInt;
Begin
  If (A < CBase) Or (A + 16 > CBase + CLen) Then
  Begin
    CBase := A;
    CLen := ReadSafe(A, 4096, LongInt(@CBuf));
  End;
  N := CBase + CLen - A;
  If N > 16 Then N := 16;
  If N < 0 Then N := 0;
  For I := 0 To 15 Do
    If I < N Then DBuf[I] := CBuf[A - CBase + I] Else DBuf[I] := 0;
  For I := 16 To 31 Do DBuf[I] := 0;
  CodeAt := N > 0;
End;

{ ---------------------------------------------------------- symboles }

Procedure AddSym(A : LongInt; S : String; C : Boolean);
Begin
  If (SymN >= SymMax) Or (A = 0) Or (A = -1) Or (S = '') Then Exit;
  SymA[SymN] := A; SymS[SymN] := Copy(S, 1, 39); SymC[SymN] := C; SymL[SymN] := -1;
  Inc(SymN);
End;

{ rang d'un symbole parmi ceux de meme adresse : le nom de l'utilisateur
  (carte .MAP) d'abord, les noms des DLL ensuite, le point d'entree en
  dernier }
Function SymRank(K : LongInt) : LongInt;
Var S : String;
Begin
  S := SymS[K];
  If Pos('.Entry', S) > 0 Then SymRank := 2
  Else If Pos('.', S) > 0 Then SymRank := 1
  Else SymRank := 0;
End;

{ tri par insertion (adresse, puis rang) : contrairement a OS2DBG, les
  symboles de meme adresse sont tous gardes (Main et le point d'entree) }
Procedure SortSyms;
Var Gap, I, J, A, L, Rk : LongInt; S : String[39]; C : Boolean;
Begin
  Gap := SymN Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To SymN - 1 Do
    Begin
      A := SymA[I]; S := SymS[I]; C := SymC[I]; L := SymL[I];
      Rk := SymRank(I);
      J := I;
      While (J >= Gap) And ((SymA[J - Gap] > A) Or ((SymA[J - Gap] = A) And (SymRank(J - Gap) > Rk))) Do
      Begin
        SymA[J] := SymA[J - Gap]; SymS[J] := SymS[J - Gap]; SymC[J] := SymC[J - Gap]; SymL[J] := SymL[J - Gap];
        J := J - Gap;
      End;
      SymA[J] := A; SymS[J] := S; SymC[J] := C; SymL[J] := L;
    End;
    Gap := Gap Div 2;
  End;
  { meme adresse et meme nom : un seul }
  J := 0;
  For I := 0 To SymN - 1 Do
    If (J = 0) Or (SymA[I] <> SymA[J - 1]) Or (UpStr(SymS[I]) <> UpStr(SymS[J - 1])) Then
    Begin
      SymA[J] := SymA[I]; SymS[J] := SymS[I]; SymC[J] := SymC[I]; SymL[J] := SymL[I];
      Inc(J);
    End
    Else If SymC[I] Then SymC[J - 1] := True;
  SymN := J;
  { une adresse de code : tous ses noms sont des etiquettes }
  For I := 1 To SymN - 1 Do
    If (SymA[I] = SymA[I - 1]) And (SymC[I] Or SymC[I - 1]) Then
    Begin
      SymC[I] := True; SymC[I - 1] := True;
    End;
End;

{ indice du premier symbole d'adresse A, ou -1 }
Function SymFind(A : LongInt) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  SymFind := -1;
  Lo := 0; Hi := SymN - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] = A Then
    Begin
      While (M > 0) And (SymA[M - 1] = A) Do Dec(M);
      SymFind := M;
      Exit;
    End;
    If SymA[M] < A Then Lo := M + 1 Else Hi := M - 1;
  End;
End;

{ symbole exact (desassembleur) }
Function SymOf(A : LongInt) : String;
Var K : LongInt;
Begin
  If Not OptSymbols Then
  Begin
    SymOf := '';
    Exit;
  End;
  K := SymFind(A);
  If K >= 0 Then SymOf := SymS[K] Else SymOf := '';
End;

{ dernier symbole de code avant A (indice), dans Lim octets }
Function SymNearK(A, Lim : LongInt) : LongInt;
Var Lo, Hi, M, K : LongInt;
Begin
  SymNearK := -1;
  Lo := 0; Hi := SymN - 1; K := -1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] <= A Then Begin K := M; Lo := M + 1; End Else Hi := M - 1;
  End;
  While (K >= 0) And Not SymC[K] Do Dec(K);
  If K < 0 Then Exit;
  While (K > 0) And (SymA[K - 1] = SymA[K]) Do Dec(K);
  If (A - SymA[K] > Lim) Or (A - SymA[K] < 0) Then Exit;
  SymNearK := K;
End;

{ NOM+dep (dans Lim octets) }
Function SymNear(A, Lim : LongInt) : String;
Var K : LongInt;
Begin
  SymNear := '';
  K := SymNearK(A, Lim);
  If K < 0 Then Exit;
  If SymA[K] = A Then SymNear := SymS[K]
  Else SymNear := SymS[K] + '+' + NumStr(A - SymA[K]);
End;

Function SymLookup(S : String) : LongInt;
Var I : LongInt; U, V : String;
Begin
  SymLookup := -1;
  If OptCase Then U := S Else U := UpStr(S);
  For I := 0 To SymN - 1 Do
  Begin
    If OptCase Then V := SymS[I] Else V := UpStr(SymS[I]);
    If (V = U) Or ((Pos('.', V) > 0) And (Copy(V, Pos('.', V) + 1, 255) = U)) Then
    Begin
      SymLookup := I;
      Exit;
    End;
  End;
End;

{ exportations du module charge a M }
Procedure LoadExports(M : LongInt);
Var Pe, E, NN, AF, AN, AO, I, O : LongInt; Mn : String;
Begin
  For I := 0 To ModN - 1 Do If ModBase[I] = M Then Exit;
  Pe := M + PrL(M + $3C);
  If PrL(Pe) <> $4550 Then Exit;
  E := PrL(Pe + 24 + 96);
  If E = 0 Then Exit;
  E := M + E;
  NN := PrL(E + 24);
  AF := M + PrL(E + 28); AN := M + PrL(E + 32); AO := M + PrL(E + 36);
  Mn := UpStr(NoExt(PrStr(M + PrL(E + 12))));
  If ModN < 32 Then
  Begin
    ModBase[ModN] := M;
    ModNm[ModN] := Copy(Mn, 1, 12);
    Inc(ModN);
  End;
  If NN > 3000 Then NN := 3000;
  For I := 0 To NN - 1 Do
  Begin
    O := PrW(AO + I * 2);
    AddSym(M + PrL(AF + O * 4), Mn + '.' + PrStr(M + PrL(AN + I * 4)), True);
  End;
End;

{ module (en-tete MZ) qui contient l'adresse A }
Procedure ModuleOf(A : LongInt);
Var M, K : LongInt;
Begin
  M := A And $FFFFF000;
  For K := 0 To 1023 Do
  Begin
    If M < $1000 Then Exit;
    If PrW(M) = $5A4D Then
      If PrL(M + PrL(M + $3C)) = $4550 Then
      Begin
        LoadExports(M);
        Exit;
      End;
    M := M - 4096;
  End;
End;

{ carte .MAP d'OS2PC : "00401000 _TPF_NOM" ; rend le nombre de symboles }
{ ligne "LINE numero adresse" de la carte (demande 148) }
Procedure MapLine(S : String);
Var P, L, A, K, D : LongInt;
Begin
  S := Trim(Copy(S, 6, 255));
  P := Pos(' ', S);
  If P = 0 Then Exit;
  L := 0;
  For K := 1 To P - 1 Do
    If (S[K] >= '0') And (S[K] <= '9') Then L := L * 10 + Ord(S[K]) - 48 Else Exit;
  S := Trim(Copy(S, P + 1, 20));
  A := 0;
  For K := 1 To Length(S) Do
  Begin
    D := Pos(UpCase(S[K]), '0123456789ABCDEF') - 1;
    If D < 0 Then Exit;
    A := (A Shl 4) Or D;
  End;
  If (L <= 0) Or (LiN >= LiMax) Then Exit;
  If LiN >= LiCap Then
  Begin
    { tableaux agrandis par blocs de 16384 lignes }
    If LiCap = 0 Then
    Begin
      GetMem(LiL, LiMax * 4);
      GetMem(LiA, LiMax * 4);
    End;
    LiCap := LiMax;
  End;
  LiL^[LiN] := L - 1;
  LiA^[LiN] := A;
  Inc(LiN);
End;

Function LoadMap(Path : String) : LongInt;
Var F : File; N, I, K, A, D, Cnt : LongInt; S, Nm : String; Buf : Array[0..1023] Of Byte;
Begin
  LoadMap := 0;
  Cnt := 0;
  LiN := 0; LiOk := False; LiSrc := '';
  Assign(F, Path);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  S := '';
  Repeat
    N := 0;
    BlockRead(F, Buf, 1024, N);
    If IOResult <> 0 Then N := 0;
    For I := 0 To N - 1 Do
      If (Buf[I] = 10) Or (Buf[I] = 13) Then
      Begin
        If Copy(S, 1, 6) = 'LINES ' Then LiSrc := Trim(Copy(S, 7, 200))
        Else If Copy(S, 1, 5) = 'LINE ' Then MapLine(S)
        Else If Length(S) > 10 Then
        Begin
          A := 0; K := 1;
          While K <= 8 Do
          Begin
            D := Pos(UpCase(S[K]), '0123456789ABCDEF') - 1;
            If D < 0 Then Break;
            A := (A Shl 4) Or D;
            Inc(K);
          End;
          If K = 9 Then
          Begin
            Nm := Copy(S, 10, 60);
            While (Nm <> '') And (Nm[1] = ' ') Do Delete(Nm, 1, 1);
            If Copy(Nm, 1, 6) = '_TPRT_' Then Delete(Nm, 1, 6)
            Else If (Copy(Nm, 1, 5) = '_TPF_') Or (Copy(Nm, 1, 5) = '_TPX_') Or (Copy(Nm, 1, 5) = '_TPE_') Then
              Delete(Nm, 1, 5);
            AddSym(A, Nm, True);
            Inc(Cnt);
          End;
        End;
        S := '';
      End
      Else If Length(S) < 250 Then S := S + Chr(Buf[I]);
  Until N < 1024;
  Close(F);
  LoadMap := Cnt;
End;

Procedure MapSource; Forward;

{ symboles : importations (cases et fonctions), exportations des DLL,
  carte .MAP, point d'entree ; sections du programme }
Procedure LoadSymbols;
Var Pe, Opt, Imp, D, Th, Iat, J, V, Ns, Sec, I, Fl, Va : LongInt; Dll, Nm : String;
Begin
  SymN := 0; ModN := 0; RcLen := 0;
  CodeLo := ImgBase; CodeHi := ImgBase + ImgSize; DataVa := ImgBase;
  Pe := ImgBase + PrL(ImgBase + $3C);
  If (ImgLx = 0) And (PrL(Pe) = $4550) Then
  Begin
    ModBase[0] := ImgBase; ModNm[0] := Copy(ModName, 1, 12); ModN := 1;
    Ns := PrW(Pe + 6);
    Opt := Pe + 24;
    Sec := Opt + PrW(Pe + 20);
    For I := 0 To Ns - 1 Do
    Begin
      Va := ImgBase + PrL(Sec + 12);
      Fl := PrL(Sec + 36);
      If (Fl And $20) <> 0 Then
      Begin
        If CodeLo = ImgBase Then CodeLo := Va;
        CodeHi := Va + PrL(Sec + 8);
      End
      Else If ((Fl And $40) <> 0) And (DataVa = ImgBase) Then DataVa := Va;
      Sec := Sec + 40;
    End;
    Imp := PrL(Opt + 104);
    If Imp <> 0 Then
    Begin
      D := ImgBase + Imp;
      While (PrL(D + 12) <> 0) And (SymN < SymMax - 10) Do
      Begin
        Dll := UpStr(NoExt(PrStr(ImgBase + PrL(D + 12))));
        Th := PrL(D); Iat := PrL(D + 16);
        If Th = 0 Then Th := Iat;
        J := 0;
        V := PrL(ImgBase + Th);
        While (V > 0) And (J < 4000) Do
        Begin
          Nm := Dll + '.' + PrStr(ImgBase + V + 2);
          AddSym(ImgBase + Iat + J * 4, Nm, False);
          AddSym(PrL(ImgBase + Iat + J * 4), Nm, True);
          Inc(J);
          V := PrL(ImgBase + Th + J * 4);
        End;
        { exportations de la DLL (fonctions internes appelees en pas a pas) }
        If J > 0 Then ModuleOf(PrL(ImgBase + Iat));
        D := D + 20;
      End;
    End;
  End
  Else
  Begin
    ModBase[0] := ImgBase; ModNm[0] := Copy(ModName, 1, 12); ModN := 1;
  End;
  MapOk := LoadMap(NoExt(ExePath) + '.MAP') > 0;
  LiOk := LiN > 0;
  AddSym(ImgEntry, ModName + '.Entry', True);
  SortSyms;
  MapSource;
  SymOk := True;
  RcLen := 0;
End;

{ ---------------------------------------------------- points d'arret }

Function InImage(A : LongInt) : Boolean;
Begin
  InImage := (A >= ImgBase) And (A < ImgBase + ImgSize);
End;

Function BpIndex(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  BpIndex := -1;
  For I := 0 To BpN - 1 Do If (BpA[I] = A) And (A <> -1) Then BpIndex := I;
End;

Function BpActive(A : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := BpIndex(A);
  BpActive := (K >= 0) And BpEn[K];
End;

Procedure InsertBps;
Var I, K : LongInt; B : Byte;
Begin
  If BpIn Then Exit;
  B := $CC;
  { demande 148 : points d'arret dans une DLL partagee (hors de l'image du
    programme) : registres DR0 a DR3 du noyau (KrnTaskCtl 73), un INT 3
    dans leur code tuerait les autres processus }
  K := 0;
  For I := 0 To HwMax - 1 Do HwA[I] := 0;
  For I := 0 To BpN - 1 Do
    If BpEn[I] And (BpA[I] <> -1) And Not InImage(BpA[I]) And (K < HwMax) Then
    Begin
      HwA[K] := BpA[I];
      Inc(K);
    End;
  If K > 0 Then Dummy := KDbg(73, Pid, LongInt(@HwA), 0);
  For I := 0 To BpN - 1 Do
    If BpEn[I] And (BpA[I] <> -1) And InImage(BpA[I]) Then
    Begin
      If ReadMem(BpA[I], 1, LongInt(@BpOrig[I])) = 1 Then Dummy := WriteMem(BpA[I], 1, LongInt(@B))
      Else BpOrig[I] := $CC;
    End;
  If (TmpBp <> -1) And Not BpActive(TmpBp) Then
  Begin
    { hors du programme (DLL partagee) : point d'arret materiel du noyau }
    If Not InImage(TmpBp) Then Dummy := KDbg(70, Pid, TmpBp, 0)
    Else If ReadMem(TmpBp, 1, LongInt(@BpOrig[BpMax])) = 1 Then Dummy := WriteMem(TmpBp, 1, LongInt(@B))
    Else TmpBp := -1;
  End;
  BpIn := True;
End;

Procedure RemoveBps;
Var I : LongInt;
Begin
  If Not BpIn Then Exit;
  If (TmpBp <> -1) And Not BpActive(TmpBp) Then
  Begin
    If Not InImage(TmpBp) Then Dummy := KDbg(70, Pid, 0, 0)
    Else Dummy := WriteMem(TmpBp, 1, LongInt(@BpOrig[BpMax]));
  End;
  For I := BpN - 1 DownTo 0 Do
    If BpEn[I] And (BpA[I] <> -1) And InImage(BpA[I]) And (BpOrig[I] <> $CC) Then
      Dummy := WriteMem(BpA[I], 1, LongInt(@BpOrig[I]));
  If (HwA[0] Or HwA[1] Or HwA[2] Or HwA[3]) <> 0 Then
  Begin
    For I := 0 To HwMax - 1 Do HwA[I] := 0;
    Dummy := KDbg(73, Pid, LongInt(@HwA), 0);
  End;
  BpIn := False;
End;

{ ---------------------------------------------------------- execution }

Function EventName(E : LongInt) : String;
Begin
  Case E Of
    256 : EventName := T('Point d''entr'#130'e du programme', 'Program entry point');
    1 : EventName := T('Pas', 'Step');
    3 : EventName := T('Point d''arr'#136't', 'Breakpoint');
    0 : EventName := T('Exception 00h : division par z'#130'ro', 'Exception 00h: divide error');
    4 : EventName := T('Exception 04h : d'#130'bordement (INTO)', 'Exception 04h: overflow');
    5 : EventName := T('Exception 05h : limite (BOUND)', 'Exception 05h: bound range');
    6 : EventName := T('Exception 06h : instruction invalide', 'Exception 06h: invalid opcode');
    7 : EventName := T('Exception 07h : coprocesseur absent', 'Exception 07h: no coprocessor');
    8 : EventName := T('Exception 08h : double faute', 'Exception 08h: double fault');
    10 : EventName := T('Exception 0Ah : TSS invalide', 'Exception 0Ah: invalid TSS');
    11 : EventName := T('Exception 0Bh : segment absent', 'Exception 0Bh: segment not present');
    12 : EventName := T('Exception 0Ch : faute de pile', 'Exception 0Ch: stack fault');
    13 : EventName := T('Exception 0Dh : protection g'#130'n'#130'rale', 'Exception 0Dh: general protection');
    14 : EventName := T('Exception 0Eh : d'#130'faut de page', 'Exception 0Eh: page fault');
    16 : EventName := T('Exception 10h : erreur du coprocesseur', 'Exception 10h: FPU error');
    17 : EventName := T('Exception 11h : alignement', 'Exception 11h: alignment check');
  Else
    EventName := 'Exception ' + HexDig(E, 2) + 'h';
  End;
End;

Function AddrStr(A : LongInt) : String;
Begin
  AddrStr := Hex4(Regs[rCS]) + ':' + Hex8(A);
End;

Procedure ReadFpu;
Begin
  FpuOk := False;
  If (Pid = 0) Or (DState <> 2) Then Exit;
  FillChar(Fpu, SizeOf(Fpu), 0);
  FpuOk := KDbg(71, Pid, LongInt(@Fpu), 0) = 108;
End;

{ pile des appels (cadres EBP) }
Procedure BuildCalls;
Var Ebp, Ret, N, A : LongInt;
Begin
  CallN := 0;
  If DState <> 2 Then Exit;
  CallA[0] := Regs[rEIP]; CallF[0] := Regs[rEBP];
  CallN := 1;
  Ebp := Regs[rEBP];
  { debut de procedure (push ebp pas encore fait) : retour en [ESP] }
  If CodeAt(Regs[rEIP]) And (DBuf[0] = $55) Then
  Begin
    Ret := PrL(Regs[rESP]);
    If (Ret <> -1) And InImage(Ret) Then
    Begin
      CallA[1] := Ret; CallF[1] := Ebp;
      CallN := 2;
    End;
  End;
  N := 0;
  While (CallN < 16) And (N < 64) Do
  Begin
    Inc(N);
    If (Ebp = 0) Or ((Ebp And 3) <> 0) Or Not PrOk(Ebp) Or Not PrOk(Ebp + 4) Then Break;
    Ret := PrL(Ebp + 4);
    A := PrL(Ebp);
    If Not InImage(Ret) Then Break;
    If (CallN = 0) Or (CallA[CallN - 1] <> Ret) Then
    Begin
      CallA[CallN] := Ret; CallF[CallN] := A;
      Inc(CallN);
    End;
    If A <= Ebp Then Break;
    Ebp := A;
  End;
End;

{ etat apres un arret : registres, symboles, coprocesseur }
Procedure GetState(Ev : LongInt);
Begin
  RemoveBps;
  Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
  LastEv := Regs[14];
  If LastEv < 0 Then LastEv := Ev;
  { point d'arret temporaire (F7, F10, G adresse) : un pas pour l'utilisateur }
  If (LastEv = 3) And (TmpBp = Regs[rEIP]) And Not BpActive(Regs[rEIP]) Then LastEv := 1;
  TmpBp := -1;
  DState := 2;
  RcLen := 0; CLen := 0;
  If Not SymOk Then LoadSymbols;
  ReadFpu;
End;

Procedure Terminated(Code : LongInt);
Begin
  BpIn := False;
  ExitCode := Code;
  DState := 3;
  Pid := 0;
  FpuOk := False;
  CallN := 0;
End;

{ etat du programme : 0 s'execute, 1 arrete, 2 termine }
Function PollState(Var Ev : LongInt) : LongInt;
Var S : LongInt;
Begin
  Ev := 0;
  S := KDbg(61, Pid, LongInt(@Ev), 0);
  If S < 0 Then
  Begin
    S := 2;
    Ev := 0;
  End;
  PollState := S;
End;

{ attendre un arret (un pas) ; rend l'etat }
Function WaitStop(Ms : LongInt; Var Ev : LongInt) : LongInt;
Var S, T0 : LongInt;
Begin
  T0 := 0;
  Repeat
    S := PollState(Ev);
    If S <> 0 Then Break;
    Dummy := DosSleep(1);
    Inc(T0);
  Until T0 >= Ms;
  WaitStop := S;
End;

Procedure SnapRegs;
Begin
  Move(Regs, OldRegs, SizeOf(Regs));
  HaveOld := True;
End;

{ reprendre l'execution (Step : un seul pas) ; rend False si impossible }
Function Resume(Step : Boolean) : Boolean;
Var S, Ev : LongInt;
Begin
  Resume := False;
  If (DState <> 2) Or (Pid = 0) Then Exit;
  Resume := True;
  { exception : reprise de l'instruction (corrigee) ou fin du programme }
  ExcPend := False; ExcFixed := False;
  If Step Then
  Begin
    DState := 1;
    Dummy := KDbg(66, Pid, 1, 0);
    Exit;
  End;
  { point d'arret sur EIP : un pas sans les points d'arret d'abord }
  If BpActive(Regs[rEIP]) Then
  Begin
    Dummy := KDbg(66, Pid, 1, 0);
    DState := 1;
    S := WaitStop(500, Ev);
    If S <> 1 Then Exit;
    If Ev <> 1 Then Exit;   { exception : on la laisse voir }
    Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
    DState := 2;
    If (TmpBp <> -1) And (Regs[rEIP] = TmpBp) Then
    Begin
      DState := 1;
      Exit;
    End;
  End;
  InsertBps;
  DState := 1;
  Dummy := KDbg(66, Pid, 0, 0);
End;

Procedure Pause;
Begin
  If (DState = 1) And (Pid <> 0) Then
  Begin
    Dummy := KDbg(67, Pid, 0, 0);
    Pausing := True;
  End;
End;

Procedure KillDebuggee;
Begin
  If (Pid <> 0) And ((DState = 1) Or (DState = 2)) Then
  Begin
    If DState = 2 Then RemoveBps;
    Dummy := KDbg(68, Pid, 0, 0);
    Dummy := DosSleep(20);
  End;
  Pid := 0;
  BpIn := False;
  If DState <> 0 Then DState := 3;
  ExitCode := -1;
  FpuOk := False;
End;

{ lancer ExePath sous le debogueur ; il s'arrete a son point d'entree }
Function StartDebug : Boolean;
Var ArgB : Array[0..511] Of Byte; Obj : Array[0..63] Of Byte; Res, Info : Array[0..7] Of LongInt;
  Rc, Ev, S, K : LongInt; Nm : String; NZ : Array[0..259] Of Byte;
Begin
  StartDebug := False;
  KillDebuggee;
  DState := 0;
  If ExePath = '' Then Exit;
  Nm := BaseName(ExePath);
  For K := 1 To Length(Nm) Do ArgB[K - 1] := Ord(Nm[K]);
  ArgB[Length(Nm)] := 0;
  For K := 1 To Length(ExeArgs) Do ArgB[Length(Nm) + K] := Ord(ExeArgs[K]);
  ArgB[Length(Nm) + Length(ExeArgs) + 1] := 0;
  ArgB[Length(Nm) + Length(ExeArgs) + 2] := 0;
  For K := 1 To Length(ExePath) Do NZ[K - 1] := Ord(ExePath[K]);
  NZ[Length(ExePath)] := 0;
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@Obj), 64, 3, LongInt(@ArgB), 0, LongInt(@Res), LongInt(@NZ));
  If Rc <> 0 Then
  Begin
    CmdOut('CV1001 ' + T('Erreur : impossible de lancer ', 'Error: cannot start ') + ExePath +
           ' (' + T('erreur ', 'error ') + IStr(Rc) + ')');
    Exit;
  End;
  Pid := Res[0];
  ModName := UpStr(NoExt(BaseName(ExePath)));
  FillChar(Info, SizeOf(Info), 0);
  Dummy := KDbg(69, Pid, LongInt(@Info), 0);
  ImgEntry := Info[0]; ImgBase := Info[1]; ImgSize := Info[2]; ImgLx := Info[4];
  If ImgBase = 0 Then ImgBase := $400000;
  CodeLo := ImgBase; CodeHi := ImgBase + ImgSize;
  SymN := 0; SymOk := False; HaveOld := False; TmpBp := -1; BpIn := False; RcLen := 0; CLen := 0;
  FillChar(Regs, SizeOf(Regs), 0);
  DState := 1;
  S := WaitStop(3000, Ev);
  If S = 1 Then GetState(Ev)
  Else If S = 2 Then
  Begin
    Terminated(Ev);
    CmdOut('CV1002 ' + T('Le programme s''est termin'#130' avant son point d''entr'#130'e (code ',
                         'The program terminated before its entry point (code ') + IStr(Ev) + ')');
    Exit;
  End
  Else
  Begin
    CmdOut('CV1003 ' + T('Le programme ne s''arr'#136'te pas '#133' son point d''entr'#130'e.',
                         'The program does not stop at its entry point.'));
    Exit;
  End;
  { les points d'arret gardes sont revalides (adresses dans l'image) }
  For K := 0 To BpN - 1 Do
    If (BpA[K] <> -1) And Not PrOk(BpA[K]) Then BpEn[K] := False;
  StartDebug := True;
End;


{ ==================================================================== }
{ Expressions (fenetre Commande, Surveille, points d'arret)            }
{ ==================================================================== }
{ Grammaire (comme l'evaluateur de CodeView, en plus simple) :
    expr  := terme { (+ | - | '|' | ^) terme }
    terme := unaire { (* | / | % | &) unaire }
    unaire:= - unaire | ~ unaire | BY unaire | WO unaire | DW unaire | prim
    prim  := nombre | registre | symbole | ( expr ) | [ expr ] | . | $
  Les nombres suivent la base courante (N : 16 par defaut) ; 0x...
  hexadecimal, 0n... decimal, 0o... octal, 0y... binaire ; ...h en
  base 16. BY, WO et DW lisent un octet, un mot, un double mot du
  programme a l'adresse donnee ; [x] = DW x. "." est EIP. }

Var
  ExS : String;
  ExPs : LongInt;   { et non ExP : Pascal ne distingue pas les majuscules, ExP
                      cachait la fonction Exp (ExtStr : Exp((L - D10) * Ln(10.0))
                      lisait la variable et sautait la parenthese) }
  ExErr : String;

Function IsIdCh(C : Char; First : Boolean) : Boolean;
Begin
  If First Then IsIdCh := (UpCase(C) >= 'A') And (UpCase(C) <= 'Z') Or (C = '_') Or (C = '@') Or (C = '?')
  Else IsIdCh := ((UpCase(C) >= 'A') And (UpCase(C) <= 'Z')) Or ((C >= '0') And (C <= '9')) Or
                 (C = '_') Or (C = '@') Or (C = '?') Or (C = '.') Or (C = '$');
End;

Procedure ExSkip;
Begin
  While (ExPs <= Length(ExS)) And (ExS[ExPs] = ' ') Do Inc(ExPs);
End;

{ valeur d'un registre par son nom ; False si ce n'est pas un registre }
Function RegValue(N : String; Var V : LongInt) : Boolean;
Const
  R16N : Array[0..7] Of String[2] = ('AX', 'BX', 'CX', 'DX', 'SI', 'DI', 'BP', 'SP');
  R8N : Array[0..7] Of String[2] = ('AL', 'BL', 'CL', 'DL', 'AH', 'BH', 'CH', 'DH');
Var I : LongInt;
Begin
  RegValue := True;
  N := UpStr(N);
  For I := 0 To 13 Do
    If N = RName[I] Then Begin V := Regs[I]; Exit; End;
  If N = 'EFLAGS' Then Begin V := Regs[rEFL]; Exit; End;
  If N = 'IP' Then Begin V := Regs[rEIP] And $FFFF; Exit; End;
  If N = 'FL' Then Begin V := Regs[rEFL] And $FFFF; Exit; End;
  For I := 0 To 7 Do
    If N = R16N[I] Then Begin V := Regs[I] And $FFFF; Exit; End;
  For I := 0 To 3 Do
  Begin
    If N = R8N[I] Then Begin V := Regs[I] And $FF; Exit; End;
    If N = R8N[I + 4] Then Begin V := (Regs[I] Shr 8) And $FF; Exit; End;
  End;
  RegValue := False;
End;

{ index du registre 32 bits (0 a 9) ou -1 }
Function RegIndex(N : String) : LongInt;
Var I : LongInt;
Begin
  RegIndex := -1;
  N := UpStr(N);
  If (N = 'EFLAGS') Or (N = 'FL') Then N := 'EFL';
  If N = 'IP' Then N := 'EIP';
  For I := 0 To 9 Do If N = RName[I] Then RegIndex := I;
End;

Function DigVal(C : Char) : LongInt;
Begin
  C := UpCase(C);
  If (C >= '0') And (C <= '9') Then DigVal := Ord(C) - 48
  Else If (C >= 'A') And (C <= 'F') Then DigVal := Ord(C) - 55
  Else DigVal := 99;
End;

{ nombre dans la base B ; False si le texte n'en est pas un }
Function ParseNum(S : String; B : LongInt; Var V : LongInt) : Boolean;
Var I, D : LongInt; U : String;
Begin
  ParseNum := False;
  U := UpStr(S);
  If U = '' Then Exit;
  If (Length(U) > 2) And (U[1] = '0') Then
  Begin
    If U[2] = 'X' Then Begin B := 16; Delete(U, 1, 2); End
    Else If U[2] = 'N' Then Begin B := 10; Delete(U, 1, 2); End
    Else If U[2] = 'O' Then Begin B := 8; Delete(U, 1, 2); End
    Else If U[2] = 'Y' Then Begin B := 2; Delete(U, 1, 2); End;
  End;
  If (Length(U) > 1) And (U[Length(U)] = 'H') And (DigVal(U[1]) < 10) Then
  Begin
    B := 16;
    Delete(U, Length(U), 1);
  End;
  If (U <> '') And (U[1] = '$') Then
  Begin
    B := 16;
    Delete(U, 1, 1);
  End;
  If U = '' Then Exit;
  V := 0;
  For I := 1 To Length(U) Do
  Begin
    D := DigVal(U[I]);
    If D >= B Then Exit;
    V := V * B + D;
  End;
  ParseNum := True;
End;

Function ExExpr : LongInt; Forward;
Function ExCmp : LongInt; Forward;
Function AddrOfLine(L : LongInt) : LongInt; Forward;

Function ExPrim : LongInt;
Var S : String; V, K : LongInt;
Begin
  ExPrim := 0;
  ExSkip;
  If ExPs > Length(ExS) Then
  Begin
    If ExErr = '' Then ExErr := T('expression incompl'#138'te', 'incomplete expression');
    Exit;
  End;
  If ExS[ExPs] = '(' Then
  Begin
    Inc(ExPs);
    V := ExCmp;
    ExSkip;
    If (ExPs <= Length(ExS)) And (ExS[ExPs] = ')') Then Inc(ExPs)
    Else If ExErr = '' Then ExErr := T(') manquante', 'missing )');
    ExPrim := V;
    Exit;
  End;
  If ExS[ExPs] = '[' Then
  Begin
    Inc(ExPs);
    V := ExExpr;
    ExSkip;
    If (ExPs <= Length(ExS)) And (ExS[ExPs] = ']') Then Inc(ExPs)
    Else If ExErr = '' Then ExErr := T('] manquant', 'missing ]');
    If Not PrOk(V) And (ExErr = '') Then ExErr := T('adresse illisible ', 'unreadable address ') + Hex8(V);
    ExPrim := PrL(V);
    Exit;
  End;
  { .123 : debut de la ligne 123 du source (comme CodeView ; carte -GD) }
  If (ExS[ExPs] = '.') And (ExPs < Length(ExS)) And (ExS[ExPs + 1] >= '0') And (ExS[ExPs + 1] <= '9') Then
  Begin
    Inc(ExPs);
    V := 0;
    While (ExPs <= Length(ExS)) And (ExS[ExPs] >= '0') And (ExS[ExPs] <= '9') Do
    Begin
      V := V * 10 + Ord(ExS[ExPs]) - 48;
      Inc(ExPs);
    End;
    K := AddrOfLine(V - 1);
    If (K = -1) And (ExErr = '') Then ExErr := T('pas de code '#133' la ligne ', 'no code at line ') + IStr(V);
    ExPrim := K;
    Exit;
  End;
  If (ExS[ExPs] = '.') And ((ExPs = Length(ExS)) Or Not IsIdCh(ExS[ExPs + 1], False)) Then
  Begin
    Inc(ExPs);
    ExPrim := Regs[rEIP];
    Exit;
  End;
  If ExS[ExPs] = '$' Then
  Begin
    { $1234 : hexadecimal a la Pascal ; $ seul : EIP }
    If (ExPs < Length(ExS)) And (DigVal(ExS[ExPs + 1]) < 16) Then
    Begin
      S := '';
      Inc(ExPs);
      While (ExPs <= Length(ExS)) And (DigVal(ExS[ExPs]) < 16) Do Begin S := S + ExS[ExPs]; Inc(ExPs); End;
      If ParseNum(S, 16, V) Then ExPrim := V;
      Exit;
    End;
    Inc(ExPs);
    ExPrim := Regs[rEIP];
    Exit;
  End;
  If (ExS[ExPs] = '''') Then
  Begin
    { caractere : 'A' }
    If (ExPs + 2 <= Length(ExS)) And (ExS[ExPs + 2] = '''') Then
    Begin
      ExPrim := Ord(ExS[ExPs + 1]);
      ExPs := ExPs + 3;
      Exit;
    End;
  End;
  S := '';
  If (ExS[ExPs] >= '0') And (ExS[ExPs] <= '9') Then
  Begin
    While (ExPs <= Length(ExS)) And IsIdCh(ExS[ExPs], False) And (ExS[ExPs] <> '.') Do
    Begin
      S := S + ExS[ExPs];
      Inc(ExPs);
    End;
  End
  Else If IsIdCh(ExS[ExPs], True) Then
    While (ExPs <= Length(ExS)) And IsIdCh(ExS[ExPs], False) Do
    Begin
      S := S + ExS[ExPs];
      Inc(ExPs);
    End;
  If S = '' Then
  Begin
    If ExErr = '' Then ExErr := T('caract'#138're inattendu : ', 'unexpected character: ') + ExS[ExPs];
    Inc(ExPs);
    Exit;
  End;
  If RegValue(S, V) Then Begin ExPrim := V; Exit; End;
  If (S[1] >= '0') And (S[1] <= '9') Then
  Begin
    If ParseNum(S, Radix, V) Then ExPrim := V
    Else If ExErr = '' Then ExErr := T('nombre incorrect : ', 'bad number: ') + S;
    Exit;
  End;
  K := SymLookup(S);
  If K >= 0 Then Begin ExPrim := SymA[K]; Exit; End;
  If ParseNum(S, Radix, V) Then Begin ExPrim := V; Exit; End;
  If ExErr = '' Then ExErr := T('symbole inconnu : ', 'unknown symbol: ') + S;
End;

Function ExUnary : LongInt;
Var U : String; V : LongInt;
Begin
  ExSkip;
  If (ExPs <= Length(ExS)) And (ExS[ExPs] = '-') Then
  Begin
    Inc(ExPs);
    ExUnary := -ExUnary;
    Exit;
  End;
  If (ExPs <= Length(ExS)) And (ExS[ExPs] = '~') Then
  Begin
    Inc(ExPs);
    ExUnary := Not ExUnary;
    Exit;
  End;
  U := UpStr(Copy(ExS, ExPs, 3));
  If (Length(U) = 3) And ((U[3] = '(') Or (U[3] = '[')) Then U[3] := ' ';
  If ((U = 'BY ') Or (U = 'WO ') Or (U = 'DW ')) Then
  Begin
    ExPs := ExPs + 2;
    V := ExUnary;
    If Not PrOk(V) And (ExErr = '') Then ExErr := T('adresse illisible ', 'unreadable address ') + Hex8(V);
    If U = 'BY ' Then ExUnary := PrB(V) And 255
    Else If U = 'WO ' Then ExUnary := PrW(V)
    Else ExUnary := PrL(V);
    Exit;
  End;
  ExUnary := ExPrim;
End;

Function ExTerm : LongInt;
Var V, W : LongInt; C : Char;
Begin
  V := ExUnary;
  Repeat
    ExSkip;
    If ExPs > Length(ExS) Then Break;
    C := ExS[ExPs];
    If (C <> '*') And (C <> '/') And (C <> '%') And (C <> '&') Then Break;
    Inc(ExPs);
    W := ExUnary;
    Case C Of
      '*' : V := V * W;
      '/' : If W = 0 Then Begin If ExErr = '' Then ExErr := T('division par z'#130'ro', 'divide by zero'); End
            Else V := V Div W;
      '%' : If W = 0 Then Begin If ExErr = '' Then ExErr := T('division par z'#130'ro', 'divide by zero'); End
            Else V := V Mod W;
      '&' : V := V And W;
    End;
  Until False;
  ExTerm := V;
End;

Function ExExpr : LongInt;
Var V, W : LongInt; C : Char;
Begin
  V := ExTerm;
  Repeat
    ExSkip;
    If ExPs > Length(ExS) Then Break;
    C := ExS[ExPs];
    If (C <> '+') And (C <> '-') And (C <> '|') And (C <> '^') Then Break;
    Inc(ExPs);
    W := ExTerm;
    Case C Of
      '+' : V := V + W;
      '-' : V := V - W;
      '|' : V := V Or W;
      '^' : V := V Xor W;
    End;
  Until False;
  ExExpr := V;
End;

{ comparaison (comme CodeView) : == != <> < > <= >= ; rend 1 ou 0 }
Function ExCmp : LongInt;
Var V, W : LongInt; Op : String;
Begin
  V := ExExpr;
  ExSkip;
  Op := '';
  If ExPs <= Length(ExS) Then
  Begin
    Op := Copy(ExS, ExPs, 2);
    If (Op = '==') Or (Op = '!=') Or (Op = '<>') Or (Op = '<=') Or (Op = '>=') Then ExPs := ExPs + 2
    Else
    Begin
      Op := Copy(ExS, ExPs, 1);
      If (Op = '<') Or (Op = '>') Or (Op = '=') Then Inc(ExPs) Else Op := '';
    End;
  End;
  If Op <> '' Then
  Begin
    W := ExExpr;
    If (Op = '==') Or (Op = '=') Then V := Ord(V = W)
    Else If (Op = '!=') Or (Op = '<>') Then V := Ord(V <> W)
    Else If Op = '<' Then V := Ord(V < W)
    Else If Op = '>' Then V := Ord(V > W)
    Else If Op = '<=' Then V := Ord(V <= W)
    Else V := Ord(V >= W);
  End;
  ExCmp := V;
End;

{ evaluer S ; False (et ExErr) si erreur }
Function Eval(S : String; Var V : LongInt) : Boolean;
Begin
  ExS := S; ExPs := 1; ExErr := '';
  V := ExCmp;
  ExSkip;
  If (ExErr = '') And (ExPs <= Length(ExS)) Then ExErr := T('texte en trop : ', 'extra text: ') + Copy(ExS, ExPs, 20);
  Eval := ExErr = '';
End;

{ nombre dans la base courante }
Function NumR(V : LongInt) : String;
Var S : String; Neg : Boolean; U : LongInt;
Begin
  If Radix = 16 Then
  Begin
    NumR := Hex8(V);
    Exit;
  End;
  If Radix = 10 Then
  Begin
    NumR := IStr(V);
    Exit;
  End;
  { octal (valeur non signee) }
  S := '';
  Neg := V < 0;
  U := V;
  Repeat
    S := Chr(48 + (U And 7)) + S;
    U := (U Shr 3) And $1FFFFFFF;
  Until U = 0;
  NumR := S;
End;

{ valeur : hexadecimal, decimal et caractere (commande ?) }
Function ValueStr(V : LongInt) : String;
Var S, P : String;
Begin
  Case LangOpt Of
    1 : P := '$' + Hex8(V);
    2 : P := '0x' + Hex8(V);
  Else
    P := Hex8(V) + 'h';
  End;
  S := P + '  ' + IStr(V);
  If (V >= 32) And (V < 127) Then S := S + '  ''' + Chr(V) + '''';
  ValueStr := S;
End;

{ ==================================================================== }
{ Fichier source                                                       }
{ ==================================================================== }

Procedure FreeSource;
Var K : LongInt;
Begin
  If SrcL = Nil Then Exit;
  For K := 0 To SrcN - 1 Do
    If SrcL^[K] <> Nil Then FreeMem(SrcL^[K], Length(SrcL^[K]^) + 1);
  SrcN := 0;
  SrcName := '';
End;

{ lire un fichier texte (tabulations developpees) ; False si absent }
Function LoadSource(Name : String) : Boolean;
Var F : Text; S, R : String; K : LongInt; P : PString;
Begin
  LoadSource := False;
  Assign(F, Name);
  Reset(F);
  If IOResult <> 0 Then Exit;
  FreeSource;
  If SrcL = Nil Then GetMem(SrcL, SizeOf(TSrcArr));
  While Not Eof(F) And (SrcN < MaxSrc) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    R := '';
    For K := 1 To Length(S) Do
      If S[K] = #9 Then
      Begin
        Repeat R := R + ' '; Until (Length(R) Mod 8) = 0;
      End
      Else If S[K] <> #13 Then R := R + S[K];
    GetMem(P, Length(R) + 1);
    P^ := R;
    SrcL^[SrcN] := P;
    Inc(SrcN);
  End;
  Close(F);
  SrcName := Name;
  SrcTop := 0; SrcCur := 0;
  LoadSource := True;
End;

Function SrcLine(K : LongInt) : String;
Begin
  If (SrcL = Nil) Or (K < 0) Or (K >= SrcN) Then SrcLine := '' Else SrcLine := SrcL^[K]^;
End;

{ correspondance procedure -> ligne de son en-tete dans le source
  (OS2PC ne donne pas d'informations de ligne : seulement les procedures
  de la carte .MAP) }
Procedure MapSource;
Var I, K, P : LongInt; U, N : String; Found : Boolean;
Begin
  For I := 0 To SymN - 1 Do SymL[I] := -1;
  If SrcN = 0 Then Exit;
  For I := 0 To SymN - 1 Do
  Begin
    If Not SymC[I] Or (Pos('.', SymS[I]) > 0) Then Continue;
    N := UpStr(SymS[I]);
    If N = 'MAIN' Then
    Begin
      { corps du programme : le dernier BEGIN au debut d'une ligne }
      For K := SrcN - 1 DownTo 0 Do
        If UpStr(Trim(SrcLine(K))) = 'BEGIN' Then
        Begin
          SymL[I] := K;
          Break;
        End;
      Continue;
    End;
    Found := False;
    For K := 0 To SrcN - 1 Do
    Begin
      U := UpStr(Trim(SrcLine(K)));
      P := 0;
      If Copy(U, 1, 10) = 'PROCEDURE ' Then P := 11
      Else If Copy(U, 1, 9) = 'FUNCTION ' Then P := 10
      Else If Copy(U, 1, 12) = 'CONSTRUCTOR ' Then P := 13
      Else If Copy(U, 1, 11) = 'DESTRUCTOR ' Then P := 12;
      If P = 0 Then Continue;
      U := Trim(Copy(U, P, 255));
      If (Copy(U, 1, Length(N)) = N) And ((Length(U) = Length(N)) Or Not IsIdCh(U[Length(N) + 1], False)) Then
      Begin
        { une declaration Forward est sautee : la suivante est le corps }
        SymL[I] := K;
        Found := True;
        If Pos('FORWARD', U) = 0 Then Break;
      End;
    End;
    If Not Found Then SymL[I] := -1;
  End;
End;

{ demande 148 : indice de la derniere ligne de la carte dont l'adresse
  est <= A, dans la meme procedure que A (aucun symbole de code entre les
  deux) ; -1 sinon (prologue, code du runtime, DLL) }
Function LiIndex(A : LongInt) : LongInt;
Var Lo, Hi, M, K : LongInt;
Begin
  LiIndex := -1;
  If Not LiOk Or (LiN = 0) Or (A < LiA^[0]) Then Exit;
  Lo := 0; Hi := LiN - 1;
  While Lo < Hi Do
  Begin
    M := (Lo + Hi + 1) Div 2;
    If LiA^[M] <= A Then Lo := M Else Hi := M - 1;
  End;
  K := SymNearK(A, $100000);
  If (K >= 0) And (SymA[K] > LiA^[Lo]) Then Exit;
  { au-dela de la derniere ligne : seulement jusqu'au symbole suivant }
  LiIndex := Lo;
End;

{ A est-il le debut d'une ligne du source ? }
Function LiStart(A : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := LiIndex(A);
  LiStart := (K >= 0) And (LiA^[K] = A);
End;

{ ligne du source de A : la ligne exacte (carte -GD), sinon l'en-tete de
  la procedure qui contient A (-1) }
Function LineOfAddr(A : LongInt) : LongInt;
Var K : LongInt;
Begin
  LineOfAddr := -1;
  K := LiIndex(A);
  If K >= 0 Then
  Begin
    LineOfAddr := LiL^[K];
    Exit;
  End;
  K := SymNearK(A, $100000);
  If K < 0 Then Exit;
  While (K < SymN - 1) And (SymA[K + 1] = SymA[K]) And (SymL[K] < 0) Do Inc(K);
  LineOfAddr := SymL[K];
End;

{ adresse du debut de la ligne L (carte -GD) : la premiere adresse de la
  ligne, sinon celle de la ligne suivante qui a du code (une ligne sans
  code, comme Begin, donne la suivante, comme dans CodeView) ; -1 }
Function LiAddrOfLine(L : LongInt) : LongInt;
Var I, Best, BestL : LongInt;
Begin
  LiAddrOfLine := -1;
  If Not LiOk Then Exit;
  Best := -1; BestL := MaxLongInt;
  For I := 0 To LiN - 1 Do
    If (LiL^[I] >= L) And (LiL^[I] < BestL) Then
    Begin
      Best := I;
      BestL := LiL^[I];
      If BestL = L Then Break;
    End;
  If (Best >= 0) And (BestL - L <= 3) Then LiAddrOfLine := LiA^[Best];
End;

{ adresse de la ligne L : debut de ligne (carte -GD), sinon la procedure
  dont l'en-tete est a la ligne L ou avant (-1) }
Function AddrOfLine(L : LongInt) : LongInt;
Var I, Best : LongInt;
Begin
  AddrOfLine := -1;
  { en-tete d'une procedure : son adresse }
  For I := 0 To SymN - 1 Do
    If (SymL[I] = L) And SymC[I] Then
    Begin
      AddrOfLine := SymA[I];
      Exit;
    End;
  I := LiAddrOfLine(L);
  If I <> -1 Then
  Begin
    AddrOfLine := I;
    Exit;
  End;
  Best := -1;
  For I := 0 To SymN - 1 Do
    If (SymL[I] >= 0) And (SymL[I] <= L) Then
      If (Best < 0) Or (SymL[I] > SymL[Best]) Then Best := I;
  If Best >= 0 Then AddrOfLine := SymA[Best];
End;


{ ==================================================================== }
{ Fenetres                                                             }
{ ==================================================================== }

Const
  { ordre des fenetres de gauche, de haut en bas }
  WOrder : Array[0..6] Of Byte = (wLoc, wWat, wMem, w87, wHlp, wSrc, wCmd);
  RegWidth = 16;

Var
  HlpLines : LongInt;   { nombre de lignes de la rubrique d'aide montree }

Function WinTitle(K : LongInt) : String;
Begin
  Case K Of
    wSrc : WinTitle := 'source1';
    wMem : WinTitle := T('m'#130'moire1', 'memory1');
    wReg : WinTitle := 'reg';
    w87 : WinTitle := '8087';
    wLoc : WinTitle := T('locale', 'local');
    wWat : WinTitle := T('surveille', 'watch');
    wCmd : WinTitle := T('commande', 'command');
  Else WinTitle := T('aide', 'help');
  End;
End;

Function Visible(K : LongInt) : Boolean;
Begin
  Visible := WOpen[K] And (WRows[K] > 0);
End;

{ position et taille des fenetres }
Procedure Layout;
Var RX, Avail, I, K, Need, SrcR, Big : LongInt; Want : Array[0..NWin - 1] Of LongInt;
Begin
  For K := 0 To NWin - 1 Do WRows[K] := 0;
  If (MaxWin >= 0) And Not WOpen[MaxWin] Then MaxWin := -1;
  If MaxWin >= 0 Then
  Begin
    WTop[MaxWin] := 1; WRows[MaxWin] := ScrH - 3; WX0[MaxWin] := 0; WX1[MaxWin] := ScrW - 1;
    Exit;
  End;
  RX := ScrW;
  If WOpen[wReg] Then
  Begin
    RX := ScrW - RegWidth;
    WTop[wReg] := 1; WRows[wReg] := ScrH - 3; WX0[wReg] := RX; WX1[wReg] := ScrW - 1;
  End;
  Avail := ScrH - 2;            { lignes 1 a ScrH-2 }
  For K := 0 To NWin - 1 Do Want[K] := WWant[K];
  { la fenetre Source prend le reste ; les autres sont reduites au besoin }
  Repeat
    Need := 0;
    For I := 0 To 6 Do
    Begin
      K := WOrder[I];
      If WOpen[K] And (K <> wSrc) Then Need := Need + Want[K] + 1;
    End;
    If WOpen[wSrc] Then SrcR := Avail - Need - 1 Else SrcR := 0;
    If (Not WOpen[wSrc]) And (Need <= Avail) Then Break;
    If WOpen[wSrc] And (SrcR >= 3) Then Break;
    Big := -1;
    For I := 0 To 6 Do
    Begin
      K := WOrder[I];
      If WOpen[K] And (K <> wSrc) And (Want[K] > 1) Then
        If (Big < 0) Or (Want[K] > Want[Big]) Then Big := K;
    End;
    If Big < 0 Then Break;
    Dec(Want[Big]);
  Until False;
  If WOpen[wSrc] Then Want[wSrc] := MaxL(1, SrcR);
  { sans fenetre Source, la derniere fenetre prend le reste }
  If Not WOpen[wSrc] Then
  Begin
    Need := 0; Big := -1;
    For I := 0 To 6 Do
    Begin
      K := WOrder[I];
      If WOpen[K] Then Begin Need := Need + Want[K] + 1; Big := K; End;
    End;
    If (Big >= 0) And (Need < Avail) Then Want[Big] := Want[Big] + Avail - Need;
  End;
  I := 1;
  For K := 0 To 6 Do
  Begin
    If Not WOpen[WOrder[K]] Then Continue;
    WTop[WOrder[K]] := I;
    WRows[WOrder[K]] := Want[WOrder[K]];
    If I + Want[WOrder[K]] > ScrH - 2 Then WRows[WOrder[K]] := MaxL(0, ScrH - 2 - I);
    WX0[WOrder[K]] := 0; WX1[WOrder[K]] := RX - 1;
    I := I + Want[WOrder[K]] + 1;
  End;
End;

{ ligne de titre : ====[titre]==== }
Procedure DrawTitle(K : LongInt);
Var S : String; X, A : LongInt;
Begin
  If K = Act Then A := $1F Else A := $17;
  For X := WX0[K] To WX1[K] Do PutC(X, WTop[K], BoxCh(8), A);
  If K = wReg Then PutC(WX0[K], WTop[K], #203, A);
  S := WinTitle(K);
  If K = wSrc Then
  Begin
    If DState = 2 Then S := S + ' CS:EIP';
    If SrcName <> '' Then S := S + ' ' + BaseName(SrcName);
  End
  Else If K = wMem Then S := S + ' ' + Hex8(MemAddr);
  S := ' ' + S + ' ';
  X := WX0[K] + (WX1[K] - WX0[K] + 1 - Length(S)) Div 2;
  If K <> wReg Then
  Begin
    PutS(WX0[K] + 1, WTop[K], '[' + #254 + ']', A);
    If (K = MaxWin) Then PutS(WX1[K] - 3, WTop[K], '[' + #18 + ']', A)
    Else PutS(WX1[K] - 3, WTop[K], '[' + #24 + ']', A);
  End;
  PutS(X, WTop[K], S, A);
End;

{ barre de defilement de la fenetre K (position P dans 0..1000) }
Procedure DrawScroll(K, P : LongInt);
Var Y, Y0, H, Th : LongInt;
Begin
  If WRows[K] < 2 Then Exit;
  Y0 := WTop[K] + 1; H := WRows[K];
  PutC(WX1[K], Y0, #24, $70);
  PutC(WX1[K], Y0 + H - 1, #25, $70);
  For Y := Y0 + 1 To Y0 + H - 2 Do PutC(WX1[K], Y, #177, $70);
  If H > 2 Then
  Begin
    If P < 0 Then P := 0;
    If P > 1000 Then P := 1000;
    Th := Y0 + 1 + ((H - 3) * P) Div 1000;
    PutC(WX1[K], Th, #254, $70);
  End;
End;

{ ligne Y (0..) du contenu de la fenetre K }
Procedure WLine(K, Y : LongInt; S : String; A : Byte);
Var X2 : LongInt;
Begin
  If (Y < 0) Or (Y >= WRows[K]) Then Exit;
  X2 := WX1[K] - 1;
  If K = wReg Then X2 := WX1[K];
  If K = wReg Then
  Begin
    PutC(WX0[K], WTop[K] + 1 + Y, BoxCh(1), $17);
    FillR(WX0[K] + 1, WTop[K] + 1 + Y, X2, WTop[K] + 1 + Y, ' ', A);
    PutSL(WX0[K] + 1, WTop[K] + 1 + Y, X2, S, A);
  End
  Else
  Begin
    FillR(WX0[K], WTop[K] + 1 + Y, X2, WTop[K] + 1 + Y, ' ', A);
    PutSL(WX0[K], WTop[K] + 1 + Y, X2, S, A);
  End;
End;

Function WWidth(K : LongInt) : LongInt;
Begin
  If K = wReg Then WWidth := WX1[K] - WX0[K] Else WWidth := WX1[K] - WX0[K];
End;

{ ------------------------------------------------- fenetre Source }

{ mode effectif : sans source, le mode Source et le mode Mixte montrent
  l'assembleur (comme CodeView sans informations symboliques) }
Function EffMode : LongInt;
Begin
  If SrcN = 0 Then EffMode := 2 Else EffMode := SrcMode;
End;

{ texte de CodeView : mnemoniques et registres en majuscules, "Byte Ptr" }
Function CvText(S : String) : String;
Var I, K : LongInt; R, Tok : String; Last : Boolean;
Begin
  R := '';
  I := 1;
  While I <= Length(S) Do
  Begin
    K := Ord(S[I]);
    Inc(I);
    Tok := '';
    While (I <= Length(S)) And (Ord(S[I]) >= 32) Do
    Begin
      Tok := Tok + S[I];
      Inc(I);
    End;
    Case K Of
      KMnem :
        Begin
          Tok := UpStr(Tok);
          { espace apres la mnemonique : alignement des operandes }
          If (I <= Length(S)) And (Ord(S[I]) = KPun) And (Copy(S, I + 1, 1) = ' ') Then
          Begin
            Tok := PadR(Tok, 7) + ' ';
            I := I + 2;
            Last := True;
          End;
        End;
      KReg : Tok := UpStr(Tok);
      KKey :
        Begin
          If Tok = 'byte ptr ' Then Tok := 'Byte Ptr '
          Else If Tok = 'word ptr ' Then Tok := 'Word Ptr '
          Else If Tok = 'dword ptr ' Then Tok := 'Dword Ptr '
          Else If Tok = 'qword ptr ' Then Tok := 'Qword Ptr '
          Else If Tok = 'tbyte ptr ' Then Tok := 'Tbyte Ptr '
          Else If Tok = 'fword ptr ' Then Tok := 'Fword Ptr '
          Else Tok := UpStr(Tok);
        End;
      KNum :
        Begin
          Tok := UpStr(Tok);
          If (Length(Tok) > 1) And (Tok[Length(Tok)] = 'H') Then Tok[Length(Tok)] := 'h';
        End;
    End;
    R := R + Tok;
  End;
  CvText := R;
End;

{ texte d'une instruction a A (DBuf rempli par CodeAt) ; N : longueur }
Function InsnLine(A : LongInt; Var N : LongInt) : String;
Var S, B : String; I : LongInt;
Begin
  If Not CodeAt(A) Then
  Begin
    N := 1;
    InsnLine := Hex4(Regs[rCS]) + ':' + Hex8(A) + ' ??';
    Exit;
  End;
  N := Disasm(A);
  S := Hex4(Regs[rCS]) + ':' + Hex8(A) + ' ';
  If OptBytes Then
  Begin
    B := '';
    For I := 0 To N - 1 Do
      If Length(B) < 14 Then B := B + Hex2(DBuf[I]);
    If N > 7 Then B := Copy(B, 1, 13) + '+';
    S := S + PadR(B, 15);
  End;
  InsnLine := S + CvText(DText);
End;

{ lignes montrees a partir de CodeTop (modes mixte et assembleur) }
Procedure BuildLines(Rows : LongInt);
Var A, N, K, J, L : LongInt; Mixed : Boolean;
Begin
  LnN := 0; A := CodeTop;
  Mixed := EffMode = 1;
  If Rows > MaxRows Then Rows := MaxRows;
  CBase := 0; CLen := 0;
  While LnN < Rows Do
  Begin
    K := SymFind(A);
    If (K >= 0) And SymC[K] Then
    Begin
      { ligne du source (mode mixte) puis etiquette }
      If Mixed Then
      Begin
        L := -1;
        J := K;
        While (J < SymN) And (SymA[J] = A) Do
        Begin
          If SymL[J] >= 0 Then L := SymL[J];
          Inc(J);
        End;
        If L >= 0 Then
        Begin
          LnA[LnN] := A; LnKind[LnN] := 2; LnLen[LnN] := 0;
          LnTxt[LnN] := PadL(IStr(L + 1), 5) + ':  ' + Copy(SrcLine(L), 1, 100);
          Inc(LnN);
          If LnN >= Rows Then Break;
        End;
      End;
      LnA[LnN] := A; LnKind[LnN] := 1; LnLen[LnN] := 0;
      LnTxt[LnN] := SymS[K] + ':';
      Inc(LnN);
      If LnN >= Rows Then Break;
    End;
    LnA[LnN] := A; LnKind[LnN] := 0;
    LnTxt[LnN] := InsnLine(A, N);
    LnLen[LnN] := N;
    Inc(LnN);
    A := A + N;
  End;
End;

{ instruction precedant A (on resynchronise le desassemblage) }
Function PrevInsn(A : LongInt) : LongInt;
Var K, S, N, Lo, Hi, M : LongInt;
Begin
  Lo := 0; Hi := SymN - 1; K := -1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] < A Then Begin K := M; Lo := M + 1; End Else Hi := M - 1;
  End;
  If (K >= 0) And (A - SymA[K] <= 256) Then
  Begin
    S := SymA[K];
    While S < A Do
    Begin
      If Not CodeAt(S) Then Break;
      N := Disasm(S);
      If S + N = A Then
      Begin
        PrevInsn := S;
        Exit;
      End;
      S := S + N;
    End;
  End;
  For K := 24 DownTo 1 Do
  Begin
    S := A - K;
    While S < A Do
    Begin
      If Not CodeAt(S) Then Break;
      N := Disasm(S);
      If S + N = A Then
      Begin
        PrevInsn := S;
        Exit;
      End;
      S := S + N;
    End;
  End;
  PrevInsn := A - 1;
End;

Function NextInsn(A : LongInt) : LongInt;
Var N : LongInt;
Begin
  If CodeAt(A) Then N := Disasm(A) Else N := 1;
  NextInsn := A + N;
End;

{ montrer l'adresse A dans la fenetre Source (deux lignes avant) }
Procedure CodeShow(A : LongInt);
Var I, R : LongInt; Ok : Boolean;
Begin
  CodeCur := A;
  I := LineOfAddr(A);
  If (I >= 0) And (SrcN > 0) Then
  Begin
    SrcCur := I;
    If (SrcCur < SrcTop) Or (SrcCur >= SrcTop + MaxL(1, WRows[wSrc])) Then SrcTop := MaxL(0, SrcCur - 2);
  End;
  If DState <> 2 Then Exit;
  R := MaxL(1, WRows[wSrc]);
  { deja visible ? }
  BuildLines(R);
  Ok := False;
  For I := 0 To LnN - 1 Do If (LnKind[I] = 0) And (LnA[I] = A) And (I < R - 1) Then Ok := True;
  If Ok Then Exit;
  CodeTop := A;
  For I := 1 To 2 Do
    If (PrevInsn(CodeTop) >= CodeLo) Or (A < CodeLo) Then CodeTop := PrevInsn(CodeTop);
End;

Var
  SrcHx : LongInt;

Procedure DrawSource0;
Var Y, R, A, L, E, Pos1, K : LongInt; Attr : Byte; S : String;
Begin
  R := WRows[wSrc];
  E := EffMode;
  If E = 0 Then
  Begin
    If SrcTop > SrcN - 1 Then SrcTop := MaxL(0, SrcN - 1);
    L := -1;
    If DState = 2 Then L := LineOfAddr(Regs[rEIP]);
    For Y := 0 To R - 1 Do
    Begin
      If SrcTop + Y >= SrcN Then
      Begin
        WLine(wSrc, Y, '', $17);
        Continue;
      End;
      S := SrcLine(SrcTop + Y);
      If OptLineNo Then S := PadL(IStr(SrcTop + Y + 1), 5) + ':  ' + S;
      Attr := $17;
      A := AddrOfLine(SrcTop + Y);
      If (A <> -1) And (LineOfAddr(A) = SrcTop + Y) And BpActive(A) Then Attr := $4F;
      { carte -GD : un point d'arret n'importe ou dans la ligne la colore }
      If LiOk And (Attr = $17) Then
        For K := 0 To BpN - 1 Do
          If BpEn[K] And (BpA[K] <> -1) And (LineOfAddr(BpA[K]) = SrcTop + Y) Then Attr := $4F;
      If SrcTop + Y = L Then Attr := $3F;
      If (SrcTop + Y = SrcCur) And (Act = wSrc) And (Attr = $17) Then Attr := $1F;
      WLine(wSrc, Y, Copy(S, SrcHx + 1, 255), Attr);
    End;
    If SrcN > 0 Then Pos1 := (SrcTop * 1000) Div SrcN Else Pos1 := 0;
    DrawScroll(wSrc, Pos1);
    If Act = wSrc Then
    Begin
      CurX := WX0[wSrc]; CurY := WTop[wSrc] + 1 + SrcCur - SrcTop;
      If (CurY <= WTop[wSrc]) Or (CurY > WTop[wSrc] + R) Then CurY := WTop[wSrc] + 1;
    End;
    Exit;
  End;
  If (DState <> 2) Then
  Begin
    For Y := 0 To R - 1 Do WLine(wSrc, Y, '', $17);
    If DState = 0 Then
    Begin
      WLine(wSrc, 0, T('Aucun programme. Commande L nom pour en charger un, F1 pour l''aide.',
                       'No program. Use the L name command to load one, F1 for help.'), $17);
    End
    Else If DState = 1 Then WLine(wSrc, 0, T('Le programme s''ex'#130'cute... (Ctrl+Alt : arr'#136't)',
                                              'The program is running... (Ctrl+Alt: stop)'), $17)
    Else
    Begin
      WLine(wSrc, 0, T('Le programme s''est termin'#130' (code ', 'The program has terminated (code ') +
                     IStr(ExitCode) + ').', $17);
      WLine(wSrc, 1, T('Ex'#130'cute, Red'#130'marre (ou la commande L) le relance.', 'Run, Restart (or the L command) restarts it.'), $17);
    End;
    DrawScroll(wSrc, 0);
    If Act = wSrc Then Begin CurX := WX0[wSrc]; CurY := WTop[wSrc] + 1; End;
    Exit;
  End;
  BuildLines(R);
  For Y := 0 To R - 1 Do
  Begin
    If Y >= LnN Then
    Begin
      WLine(wSrc, Y, '', $17);
      Continue;
    End;
    Attr := $17;
    If LnKind[Y] = 0 Then
    Begin
      If BpActive(LnA[Y]) Then Attr := $4F;
      If LnA[Y] = Regs[rEIP] Then
      Begin
        If Attr = $4F Then Attr := $3C Else Attr := $3F;
      End;
      If (LnA[Y] = CodeCur) And (Act = wSrc) And (Attr = $17) Then Attr := $1F;
    End
    Else If LnKind[Y] = 2 Then Attr := $1E;
    WLine(wSrc, Y, Copy(LnTxt[Y], SrcHx + 1, 255), Attr);
  End;
  If ImgSize > 0 Then Pos1 := ((CodeTop - ImgBase) Div 16) * 1000 Div MaxL(1, ImgSize Div 16) Else Pos1 := 0;
  DrawScroll(wSrc, Pos1);
  If Act = wSrc Then
  Begin
    CurX := WX0[wSrc]; CurY := WTop[wSrc] + 1;
    For Y := 0 To LnN - 1 Do
      If (LnKind[Y] = 0) And (LnA[Y] = CodeCur) Then CurY := WTop[wSrc] + 1 + Y;
  End;
End;

{ fenetre Source, avec la barre de defilement horizontale (Options) }
Procedure DrawSource;
Var R, X, X1, X2, Th : LongInt;
Begin
  R := WRows[wSrc];
  If Not OptHScroll Or (R < 4) Then
  Begin
    DrawSource0;
    Exit;
  End;
  WRows[wSrc] := R - 1;
  DrawSource0;
  WRows[wSrc] := R;
  X1 := WX0[wSrc]; X2 := WX1[wSrc] - 1;
  PutC(X1, WTop[wSrc] + R, #27, $70);
  PutC(X2, WTop[wSrc] + R, #26, $70);
  For X := X1 + 1 To X2 - 1 Do PutC(X, WTop[wSrc] + R, #177, $70);
  Th := X1 + 1 + MinL(X2 - X1 - 2, SrcHx Div 4);
  PutC(Th, WTop[wSrc] + R, #254, $70);
End;

{ ------------------------------------------------- fenetre Memoire }

Function MemPerRow : LongInt;
Var W, N : LongInt;
Begin
  W := WWidth(wMem);
  Case MemFmt Of
    0 :
      Begin
        N := 16;
        While (N > 4) And (14 + N * 4 > W) Do N := N Div 2;
      End;
    1 :
      Begin
        N := 64;
        While (N > 8) And (14 + N > W) Do N := N Div 2;
      End;
    2 :
      Begin
        N := 16;
        While (N > 4) And (14 + (N Div 2) * 5 > W) Do N := N Div 2;
      End;
    3 :
      Begin
        N := 32;
        While (N > 4) And (14 + (N Div 4) * 9 > W) Do N := N Div 2;
      End;
    4 : N := 4;
  Else N := 8;
  End;
  MemPerRow := N;
End;

Function ElemSize : LongInt;
Begin
  Case MemFmt Of
    2 : ElemSize := 2;
    3, 4 : ElemSize := 4;
    5 : ElemSize := 8;
  Else ElemSize := 1;
  End;
End;

{ reel de 4 ou 8 octets en texte (sans exception du coprocesseur) }
Function RealStr(Var B; Size : LongInt) : String;
Var P : PByte; Bt : Array[0..7] Of Byte; E, I : LongInt; D : Double; S : String; Neg : Boolean;
  Lo, Hi : LongInt; M : Double;
Begin
  P := @B;
  For I := 0 To 7 Do Bt[I] := 0;
  For I := 0 To Size - 1 Do Begin Bt[I] := P^; Inc(P); End;
  If Size = 4 Then
  Begin
    E := ((Bt[3] And $7F) Shl 1) Or (Bt[2] Shr 7);
    Neg := (Bt[3] And $80) <> 0;
    Lo := Bt[0] Or (Bt[1] Shl 8) Or ((Bt[2] And $7F) Shl 16);
    If E = 255 Then
    Begin
      If Lo = 0 Then Begin If Neg Then RealStr := '-Inf' Else RealStr := '+Inf'; End Else RealStr := 'NaN';
      Exit;
    End;
    If (E = 0) And (Lo = 0) Then Begin RealStr := '0.0'; Exit; End;
    M := Lo;
    If E <> 0 Then M := M + 8388608.0 Else E := 1;
    E := E - 127 - 23;
  End
  Else
  Begin
    E := ((Bt[7] And $7F) Shl 4) Or (Bt[6] Shr 4);
    Neg := (Bt[7] And $80) <> 0;
    Lo := Bt[0] Or (Bt[1] Shl 8) Or (Bt[2] Shl 16) Or ((Bt[3] And $7F) Shl 24);
    Hi := Bt[4] Or (Bt[5] Shl 8) Or ((Bt[6] And 15) Shl 16);
    If E = 2047 Then
    Begin
      If (Lo = 0) And (Hi = 0) And (Bt[3] < $80) Then Begin If Neg Then RealStr := '-Inf' Else RealStr := '+Inf'; End
      Else RealStr := 'NaN';
      Exit;
    End;
    If (E = 0) And (Lo = 0) And (Hi = 0) And (Bt[3] = 0) Then Begin RealStr := '0.0'; Exit; End;
    M := Hi * 4294967296.0 + Lo;
    If Bt[3] >= $80 Then M := M + 2147483648.0;
    If E <> 0 Then M := M + 4503599627370496.0 Else E := 1;
    E := E - 1023 - 52;
  End;
  D := M;
  If E > 0 Then For I := 1 To E Do D := D * 2.0
  Else For I := 1 To -E Do D := D * 0.5;
  If Neg Then D := -D;
  Str(D : 24, S);
  RealStr := Trim(S);
End;

Procedure DrawMemory;
Var Y, R, N, X, I, A, V, Es : LongInt; S, Asc : String; Buf : Array[0..127] Of Byte; Ok : Array[0..127] Of Boolean;
  Got : LongInt; Attr : Byte;
Begin
  R := WRows[wMem];
  If MemLive And (MemExpr <> '') And (DState = 2) Then
    If Eval(MemExpr, V) Then MemAddr := V;
  N := MemPerRow;
  Es := ElemSize;
  For Y := 0 To R - 1 Do
  Begin
    A := MemAddr + Y * N;
    S := Hex4(Regs[rDS]) + ':' + Hex8(A) + ' ';
    If DState <> 2 Then
    Begin
      WLine(wMem, Y, S, $17);
      Continue;
    End;
    Got := ReadSafe(A, N, LongInt(@Buf));
    For I := 0 To N - 1 Do Ok[I] := I < Got;
    Asc := '';
    I := 0;
    While I < N Do
    Begin
      Case MemFmt Of
        0 : If Ok[I] Then S := S + Hex2(Buf[I]) + ' ' Else S := S + '?? ';
        1 : ;
        2 : If Ok[I + 1] Then S := S + Hex4(Buf[I] Or (Buf[I + 1] Shl 8)) + ' ' Else S := S + '???? ';
        3 : If Ok[I + 3] Then S := S + Hex8(Buf[I] Or (Buf[I + 1] Shl 8) Or (Buf[I + 2] Shl 16) Or (Buf[I + 3] Shl 24)) + ' '
            Else S := S + '???????? ';
        4 : If Ok[I + 3] Then S := S + RealStr(Buf[I], 4) Else S := S + '?';
        5 : If Ok[I + 7] Then S := S + RealStr(Buf[I], 8) Else S := S + '?';
      End;
      I := I + Es;
    End;
    If (MemFmt = 0) Or (MemFmt = 1) Then
    Begin
      If MemFmt = 0 Then S := S + ' ';
      For I := 0 To N - 1 Do
        If Not Ok[I] Then S := S + '?'
        Else If (Buf[I] >= 32) And (Buf[I] < 127) Then S := S + Chr(Buf[I])
        Else S := S + '.';
    End;
    WLine(wMem, Y, S, $17);
    { curseur d'edition }
    If (Act = wMem) And (MemCur >= A) And (MemCur < A + N) Then
    Begin
      I := MemCur - A;
      Case MemFmt Of
        0 : X := 14 + I * 3 + MemNib;
        1 : X := 14 + I;
        2 : X := 14 + (I Div 2) * 5 + MemNib;
        3 : X := 14 + (I Div 4) * 9 + MemNib;
      Else X := 14;
      End;
      CurX := WX0[wMem] + X; CurY := WTop[wMem] + 1 + Y;
    End;
  End;
  If Act = wMem Then
    If (MemCur < MemAddr) Or (MemCur >= MemAddr + R * N) Then
    Begin
      CurX := WX0[wMem] + 14; CurY := WTop[wMem] + 1;
    End;
  Attr := 0;
  If ImgSize > 0 Then DrawScroll(wMem, ((MemAddr - ImgBase) Div 16) * 1000 Div MaxL(1, ImgSize Div 16))
  Else DrawScroll(wMem, 0);
End;

{ ------------------------------------------------- fenetre Registres }

Function FlagsLine(Fl, First : LongInt) : String;
Var I : LongInt; S : String;
Begin
  S := '';
  For I := First To First + 3 Do
  Begin
    If (Fl Shr FlBit[I]) And 1 = 1 Then S := S + FlSet[I] Else S := S + FlClr[I];
    If I < First + 3 Then S := S + ' ';
  End;
  FlagsLine := S;
End;

Procedure DrawRegs;
Var Y, I, K, V, R : LongInt; S : String; Attr : Byte;
Begin
  R := WRows[wReg];
  For Y := 0 To R - 1 Do WLine(wReg, Y, '', $17);
  If DState <> 2 Then
  Begin
    For I := 0 To 9 Do
    Begin
      K := RShow[I];
      If Opt386 Then S := PadR(RName[K], 3) + ' = ' + '????????'
      Else S := PadR(Copy(RName[K], 2, 2), 2) + ' = ????';
      WLine(wReg, I, S, $17);
    End;
    Exit;
  End;
  For I := 0 To 9 Do
  Begin
    K := RShow[I];
    V := Regs[K];
    If Opt386 Then S := PadR(RName[K], 3) + ' = ' + Hex8(V)
    Else
    Begin
      If K = rEFL Then S := 'FL = ' + Hex4(V) Else S := PadR(Copy(RName[K], 2, 2), 2) + ' = ' + Hex4(V);
    End;
    Attr := $17;
    If HaveOld And (OldRegs[K] <> V) Then Attr := $1F;
    If (Act = wReg) And (RegCur = I) Then
    Begin
      Attr := $70;
      If RegEdit <> '' Then
      Begin
        If Opt386 Then S := PadR(RName[K], 3) + ' = ' + PadR(RegEdit, 8)
        Else S := PadR(Copy(RName[K], 2, 2), 2) + ' = ' + PadR(RegEdit, 4);
      End;
    End;
    WLine(wReg, I, S, Attr);
  End;
  If R > 15 Then
  Begin
    WLine(wReg, 11, 'CS = ' + Hex4(Regs[rCS]), $17);
    WLine(wReg, 12, 'DS = ' + Hex4(Regs[rDS]), $17);
    WLine(wReg, 13, 'ES = ' + Hex4(Regs[rES]), $17);
    WLine(wReg, 14, 'FS = ' + Hex4(Regs[rFS]), $17);
  End;
  Y := MinL(16, R - 2);
  If Y > 10 Then
  Begin
    WLine(wReg, Y, FlagsLine(Regs[rEFL], 0), $17);
    WLine(wReg, Y + 1, FlagsLine(Regs[rEFL], 4), $17);
    { drapeau choisi (RegCur 10 a 17) }
    If (Act = wReg) And (RegCur >= 10) Then
    Begin
      I := RegCur - 10;
      If (Regs[rEFL] Shr FlBit[I]) And 1 = 1 Then S := FlSet[I] Else S := FlClr[I];
      PutS(WX0[wReg] + 1 + (I Mod 4) * 3, WTop[wReg] + 1 + Y + I Div 4, S, $70);
    End;
  End;
  If Act = wReg Then
  Begin
    If RegCur < 10 Then
    Begin
      CurY := WTop[wReg] + 1 + RegCur;
      If Opt386 Then CurX := WX0[wReg] + 7 + Length(RegEdit) Else CurX := WX0[wReg] + 6 + Length(RegEdit);
    End
    Else
    Begin
      CurY := WTop[wReg] + 1 + Y + (RegCur - 10) Div 4;
      CurX := WX0[wReg] + 1 + ((RegCur - 10) Mod 4) * 3;
    End;
  End;
End;

{ ------------------------------------------------- fenetre 8087 }

{ valeur d'un registre de 80 bits (a l'adresse P) }
Function ExtStr(P : LongInt) : String;
Var Lo, Hi, E, I, D10 : LongInt; Neg : Boolean; M, D, L, F : Double; S : String; Q : PByte;
  Bt : Array[0..9] Of Byte;
Begin
  Q := Pointer(P);
  For I := 0 To 9 Do Begin Bt[I] := Q^; Inc(Q); End;
  Lo := Bt[0] Or (Bt[1] Shl 8) Or (Bt[2] Shl 16) Or (Bt[3] Shl 24);
  Hi := Bt[4] Or (Bt[5] Shl 8) Or (Bt[6] Shl 16) Or (Bt[7] Shl 24);
  E := (Bt[8] Or (Bt[9] Shl 8)) And $7FFF;
  Neg := (Bt[9] And $80) <> 0;
  If (E = 0) And (Lo = 0) And (Hi = 0) Then
  Begin
    If Neg Then ExtStr := '-0' Else ExtStr := '+0';
    Exit;
  End;
  If E = $7FFF Then
  Begin
    If (Lo = 0) And (Hi = $80000000) Then
    Begin
      If Neg Then ExtStr := T('- Infini', '- Infinity') Else ExtStr := T('+ Infini', '+ Infinity');
    End
    Else ExtStr := 'NaN';
    Exit;
  End;
  M := Hi;
  If Hi < 0 Then M := M + 4294967296.0;
  D := Lo;
  If Lo < 0 Then D := D + 4294967296.0;
  M := M * 4294967296.0 + D;
  E := E - 16383 - 63;
  If (E + 63 > -1000) And (E + 63 < 1000) Then
  Begin
    D := M;
    If E > 0 Then For I := 1 To E Do D := D * 2.0
    Else For I := 1 To -E Do D := D * 0.5;
    If Neg Then D := -D;
    Str(D : 24, S);
    S := Trim(S);
    If (S <> '') And (S[1] <> '-') Then S := '+' + S;
    ExtStr := S;
    Exit;
  End;
  { hors des doubles : par les logarithmes (mantisse approchee) }
  L := Ln(M) / Ln(10.0) + E * 0.30102999566398119521;
  D10 := Trunc(L);
  If L < D10 Then Dec(D10);
  F := Exp((L - D10) * Ln(10.0));
  Str(F : 0 : 12, S);
  If Neg Then S := '-' + S Else S := '+' + S;
  ExtStr := S + 'E' + IStr(D10);
End;

Function FpuW(O : LongInt) : LongInt;
Begin
  FpuW := Fpu[O] Or (Fpu[O + 1] Shl 8);
End;

Function FpuL(O : LongInt) : LongInt;
Begin
  FpuL := Fpu[O] Or (Fpu[O + 1] Shl 8) Or (Fpu[O + 2] Shl 16) Or (Fpu[O + 3] Shl 24);
End;

{ lignes de la fenetre 8087 (aussi pour la commande 7) }
Function FpuLine(N : LongInt) : String;
Const
  RcN : Array[0..3] Of String[16] = ('au plus proche', 'vers le bas', 'vers le haut', 'vers z'#130'ro');
  RcE : Array[0..3] Of String[10] = ('nearest', 'down', 'up', 'chop');
  PcN : Array[0..3] Of String[8] = ('24 bits', '?', '53 bits', '64 bits');
  ExN : Array[0..5] Of String[2] = ('im', 'dm', 'zm', 'om', 'um', 'pm');
  TagN : Array[0..3] Of String[8] = ('valide', 'z'#130'ro', 'sp'#130'cial', 'vide');
  TagE : Array[0..3] Of String[8] = ('valid', 'zero', 'special', 'empty');
Var Cw, Sw, Tw, Top, I, Ph, Tg : LongInt; S, M1, M2 : String;
Begin
  FpuLine := '';
  If Not FpuOk Then
  Begin
    If N = 0 Then
    Begin
      If DState = 2 Then FpuLine := T('Etat du coprocesseur illisible (KrnTaskCtl 71).', 'Coprocessor state unreadable (KrnTaskCtl 71).')
      Else FpuLine := T('Coprocesseur : le programme n''est pas arr'#136't'#130'.', 'Coprocessor: the program is not stopped.');
    End;
    Exit;
  End;
  Cw := FpuW(0); Sw := FpuW(4); Tw := FpuW(8);
  Top := (Sw Shr 11) And 7;
  Case N Of
    0 :
      Begin
        If Language = _English Then
          S := 'Control ' + Hex4(Cw) + '  (round ' + RcE[(Cw Shr 10) And 3] + ', ' + PcN[(Cw Shr 8) And 3] + ' precision)'
        Else
          S := T('Commande ', '') + Hex4(Cw) + '  (arrondi ' + RcN[(Cw Shr 10) And 3] + ', pr'#130'cision ' + PcN[(Cw Shr 8) And 3] + ')';
        FpuLine := S;
      End;
    1 :
      Begin
        M1 := ''; M2 := '';
        For I := 0 To 5 Do
          If (Cw Shr I) And 1 = 1 Then M1 := M1 + ExN[I] + ' ' Else M2 := M2 + ExN[I] + ' ';
        FpuLine := T('         masqu'#130'es : ', '         masked: ') + M1 + T('  actives : ', '  unmasked: ') + M2;
      End;
    2 :
      Begin
        S := T('Etat     ', 'Status   ') + Hex4(Sw) + '  cond=' + Chr(48 + ((Sw Shr 14) And 1)) + Chr(48 + ((Sw Shr 10) And 1)) +
             Chr(48 + ((Sw Shr 9) And 1)) + Chr(48 + ((Sw Shr 8) And 1)) + ' top=' + Chr(48 + Top);
        For I := 0 To 5 Do
          If (Sw Shr I) And 1 = 1 Then S := S + ' ' + Copy(ExN[I], 1, 1) + 'e';
        If (Sw And $40) <> 0 Then S := S + ' sf';
        If (Sw And $80) <> 0 Then S := S + ' es';
        FpuLine := S;
      End;
    3 :
      FpuLine := T('Etiq. ', 'Tag   ') + Hex4(Tw) + '  instr ' + Hex4(FpuW(16)) + ':' + Hex8(FpuL(12)) +
                 T('  op'#130'r. ', '  oper. ') + Hex8(FpuL(20)) + '  code ' + Hex4(((FpuL(16) Shr 16) And $7FF) Or $D800);
    4 : FpuLine := T('Pile   Etiq.    Exp  Mantisse          Valeur', 'Stack  Tag      Exp  Mantissa          Value');
  Else
    If (N >= 5) And (N <= 12) Then
    Begin
      I := N - 5;
      Ph := (Top + I) And 7;
      Tg := (Tw Shr (Ph * 2)) And 3;
      S := 'ST(' + Chr(48 + I) + ') ';
      If Language = _English Then S := S + PadR(TagE[Tg], 8) Else S := S + PadR(TagN[Tg], 8);
      S := S + ' ' + Hex4(FpuW(28 + I * 10 + 8)) + ' ' + Hex8(FpuL(28 + I * 10 + 4)) + Hex8(FpuL(28 + I * 10));
      If Tg <> 3 Then S := S + ' = ' + ExtStr(LongInt(@Fpu[28 + I * 10]));
      FpuLine := S;
    End;
  End;
End;

Procedure Draw8087;
Var Y : LongInt;
Begin
  For Y := 0 To WRows[w87] - 1 Do WLine(w87, Y, ' ' + FpuLine(Y), $17);
  DrawScroll(w87, 0);
  If Act = w87 Then Begin CurX := WX0[w87]; CurY := WTop[w87] + 1; End;
End;

{ ------------------------------------------------- fenetre Locale }

Var
  LocTxt : Array[0..31] Of String[80];
  LocN : LongInt;

Procedure BuildLocals;
Var K, S, Fr, Ret, NP, NL, I, V : LongInt; Nm, Note : String;
Begin
  LocN := 0;
  If DState <> 2 Then
  Begin
    LocTxt[0] := T('(aucun programme arr'#136't'#130')', '(no stopped program)');
    LocN := 1;
    Exit;
  End;
  K := SymNearK(Regs[rEIP], $100000);
  If K < 0 Then
  Begin
    LocTxt[0] := T('(EIP hors des proc'#130'dures connues : ', '(EIP outside known procedures: ') + Hex8(Regs[rEIP]) + ')';
    LocN := 1;
    Exit;
  End;
  S := SymA[K]; Nm := SymS[K];
  { cadre : avant "push ebp ; mov ebp,esp", EBP n'est pas encore celui de
    la procedure }
  Fr := Regs[rEBP]; Note := '';
  If (PrB(S) = $55) And (Regs[rEIP] = S) Then
  Begin
    Fr := Regs[rESP] - 4;
    Note := T(' (prologue)', ' (prologue)');
  End
  Else If (PrB(S) = $55) And (Regs[rEIP] = S + 1) Then
  Begin
    Fr := Regs[rESP];
    Note := T(' (prologue)', ' (prologue)');
  End;
  LocTxt[0] := T('Proc'#130'dure ', 'Procedure ') + Nm + '  EBP = ' + Hex8(Fr) + Note;
  LocN := 1;
  { parametres : "add esp,n" apres l'appel ; variables : "sub esp,n" du prologue }
  Ret := PrL(Fr + 4);
  NP := -1;
  If (PrB(Ret) = $83) And (PrB(Ret + 1) = $C4) Then NP := PrB(Ret + 2) Div 4
  Else If (PrB(Ret) = $81) And (PrB(Ret + 1) = $C4) Then NP := PrL(Ret + 2) Div 4;
  If NP > 8 Then NP := 8;
  NL := 0;
  If (PrB(S) = $55) And (PrB(S + 1) = $89) And (PrB(S + 2) = $E5) Then
  Begin
    If (PrB(S + 3) = $83) And (PrB(S + 4) = $EC) Then NL := PrB(S + 5) Div 4
    Else If (PrB(S + 3) = $81) And (PrB(S + 4) = $EC) Then NL := PrL(S + 5) Div 4;
  End;
  If NL > 12 Then NL := 12;
  LocTxt[LocN] := '[EBP+04] ' + Hex8(Ret) + T('  adresse de retour ', '  return address ') + SymNear(Ret, $100000);
  Inc(LocN);
  If NP < 0 Then
  Begin
    NP := 2;
    Note := T('  (param'#138'tre ?)', '  (parameter?)');
  End
  Else Note := '';
  For I := 1 To NP Do
  Begin
    V := PrL(Fr + 4 + I * 4);
    If Note <> '' Then
      LocTxt[LocN] := '[EBP+' + Hex2(4 + I * 4) + '] ' + Hex8(V) + '  ' + PadL(IStr(V), 11) + Note
    Else
      LocTxt[LocN] := '[EBP+' + Hex2(4 + I * 4) + '] ' + Hex8(V) + '  ' + PadL(IStr(V), 11) +
                      T('  param'#138'tre ', '  parameter ') + IStr(I);
    Inc(LocN);
  End;
  For I := 1 To NL Do
  Begin
    V := PrL(Fr - I * 4);
    LocTxt[LocN] := '[EBP-' + Hex2(I * 4) + '] ' + Hex8(V) + '  ' + PadL(IStr(V), 11) + T('  locale ', '  local ') + IStr(I);
    Inc(LocN);
    If LocN > 30 Then Break;
  End;
End;

Procedure DrawLocals;
Var Y : LongInt;
Begin
  BuildLocals;
  If LocTop > LocN - 1 Then LocTop := MaxL(0, LocN - 1);
  For Y := 0 To WRows[wLoc] - 1 Do
    If LocTop + Y < LocN Then WLine(wLoc, Y, LocTxt[LocTop + Y], $17) Else WLine(wLoc, Y, '', $17);
  If LocN > 0 Then DrawScroll(wLoc, LocTop * 1000 Div LocN) Else DrawScroll(wLoc, 0);
  If Act = wLoc Then Begin CurX := WX0[wLoc]; CurY := WTop[wLoc] + 1; End;
End;

{ ------------------------------------------------- fenetre Surveille }

Function WatchText(I : LongInt) : String;
Var V : LongInt;
Begin
  If DState <> 2 Then WatchText := IStr(I) + ') ' + WatchE[I] + ' : ' + T('<pas de programme arr'#136't'#130'>', '<no stopped program>')
  Else If Eval(WatchE[I], V) Then WatchText := IStr(I) + ') ' + WatchE[I] + ' = ' + ValueStr(V)
  Else WatchText := IStr(I) + ') ' + WatchE[I] + ' : <' + ExErr + '>';
End;

Procedure DrawWatch;
Var Y, Top : LongInt; Attr : Byte;
Begin
  If WatCur >= WatchN Then WatCur := MaxL(0, WatchN - 1);
  Top := 0;
  If WatCur >= WRows[wWat] Then Top := WatCur - WRows[wWat] + 1;
  For Y := 0 To WRows[wWat] - 1 Do
  Begin
    Attr := $17;
    If (Act = wWat) And (Top + Y = WatCur) Then Attr := $1F;
    If Top + Y < WatchN Then WLine(wWat, Y, WatchText(Top + Y), Attr)
    Else If (Y = 0) And (WatchN = 0) Then WLine(wWat, Y, T('(Ctrl+W : ajouter une expression)', '(Ctrl+W: add an expression)'), $17)
    Else WLine(wWat, Y, '', $17);
  End;
  DrawScroll(wWat, 0);
  If Act = wWat Then Begin CurX := WX0[wWat]; CurY := WTop[wWat] + 1 + WatCur - Top; End;
End;

{ ------------------------------------------------- fenetre Commande }

Procedure CmdOut(S : String);
Var K : LongInt;
Begin
  If TestMode Then LogCom('  ' + S);
  If CmdN >= MaxCmdLines Then
  Begin
    For K := 1 To MaxCmdLines - 1 Do CmdLines[K - 1] := CmdLines[K];
    CmdN := MaxCmdLines - 1;
  End;
  CmdLines[CmdN] := Copy(S, 1, 100);
  Inc(CmdN);
  CmdScroll := 0;
End;

Procedure DrawCommand;
Var Y, R, First : LongInt; S : String; X0 : LongInt;
Begin
  R := WRows[wCmd];
  If R <= 0 Then Exit;
  First := CmdN - (R - 1) - CmdScroll;
  If First < 0 Then First := 0;
  For Y := 0 To R - 2 Do
    If First + Y < CmdN - CmdScroll Then WLine(wCmd, Y, CmdLines[First + Y], $17) Else WLine(wCmd, Y, '', $17);
  { ligne de saisie }
  S := '>' + CmdLine;
  If AsmOn Then S := Hex8(AsmAt) + ' ' + CmdLine;
  X0 := 0;
  If Length(S) > WWidth(wCmd) - 1 Then X0 := Length(S) - WWidth(wCmd) + 1;
  WLine(wCmd, R - 1, Copy(S, X0 + 1, 255), $17);
  If CmdN > 0 Then DrawScroll(wCmd, 1000 - CmdScroll * 1000 Div CmdN) Else DrawScroll(wCmd, 1000);
  If Act = wCmd Then
  Begin
    CurX := WX0[wCmd] + 1 + CmdPos - X0; CurY := WTop[wCmd] + R;
  End;
End;


{ ==================================================================== }
{ Ligne d'etat et barre de menus                                       }
{ ==================================================================== }

Const
  idOk = 1; idCancel = 2; idHelp = 3; idListEnter = 1000;
  NMenu = 9;

Var
  MI_Id : Array[0..NMenu - 1, 0..19] Of LongInt;
  MI_Txt : Array[0..NMenu - 1, 0..19] Of String[44];
  MI_Key : Array[0..NMenu - 1, 0..19] Of String[14];
  MI_N : Array[0..NMenu - 1] Of LongInt;
  MenuX : Array[0..NMenu - 1] Of LongInt;
  InDialog : Boolean;
  StKey : Array[0..9] Of LongInt;
  StX1, StX2 : Array[0..9] Of LongInt;
  StN : LongInt;

Procedure HelpModal(Topic : String); Forward;
Procedure DrawAll; Forward;

Function MenuTitle(M : LongInt) : String;
Begin
  If Language = _English Then MenuTitle := MainMenuEnglish[M] Else MenuTitle := MainMenu[M];
End;

Function MenuHot(M : LongInt) : Char;
Begin
  If Language = _English Then MenuHot := MainHotEnglish[M] Else MenuHot := MainHot[M];
End;

{ titre avec ~ devant la lettre choisie }
Function MenuTitleHot(M : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := MenuTitle(M);
  For I := 1 To Length(S) Do
    If UpCase(S[I]) = MenuHot(M) Then
    Begin
      MenuTitleHot := Copy(S, 1, I - 1) + '~' + Copy(S, I, 255);
      Exit;
    End;
  MenuTitleHot := '~' + S;
End;

Procedure DrawMenuBar(Sel : LongInt);
Var M, X : LongInt; A, AH : Byte;
Begin
  FillR(0, 0, ScrW - 1, 0, ' ', $70);
  X := 1;
  For M := 0 To NMenu - 1 Do
  Begin
    If M = NMenu - 1 Then X := ScrW - HotLen(MenuTitleHot(M)) - 3;
    MenuX[M] := X;
    If M = Sel Then Begin A := $07; AH := $0F; End Else Begin A := $70; AH := $7F; End;
    PutC(X, 0, ' ', A);
    PutHot(X + 1, 0, MenuTitleHot(M), A, AH);
    PutC(X + 1 + HotLen(MenuTitleHot(M)), 0, ' ', A);
    X := X + HotLen(MenuTitleHot(M)) + 2;
  End;
End;

Procedure StAdd(Var S : String; Item : String; Key : LongInt);
Begin
  If StN < 10 Then
  Begin
    StKey[StN] := Key;
    StX1[StN] := Length(S) + 1;
    StX2[StN] := Length(S) + Length(Item);
    Inc(StN);
  End;
  S := S + Item + ' ';
End;

Procedure DrawStatus;
Var S, R : String;
Begin
  FillR(0, ScrH - 1, ScrW - 1, ScrH - 1, ' ', $70);
  StN := 0;
  S := ' ';
  If InDialog Then
  Begin
    StAdd(S, T('<F1=Aide>', '<F1=Help>'), kF1);
    StAdd(S, T('<Entr'#130'e>', '<Enter>'), kEnter);
    StAdd(S, T('<'#144'chap=Annuler>', '<ESC=Cancel>'), kEsc);
    StAdd(S, T('<Tab=Champ suivant>', '<TAB=Next Field>'), kTab);
  End
  Else If StatusMsg <> '' Then
    S := ' ' + StatusMsg
  Else
  Begin
    StAdd(S, '<F8=Trace>', kF8);
    StAdd(S, T('<F10=Pas>', '<F10=Step>'), kF10);
    StAdd(S, T('<F5=Ex'#130'cute>', '<F5=Go>'), kF5);
    StAdd(S, T('<F3=Mode>', '<F3=S1 Fmt>'), kF3);
    StAdd(S, T('<Maj+F3=Format>', '<Sh+F3=M1 Fmt>'), kShF3);
  End;
  PutSL(0, ScrH - 1, ScrW - 1, S, $70);
  If Not InDialog Then
  Begin
    Case DState Of
      0 : R := T('aucun programme', 'no program');
      1 : R := T('ex'#130'cution', 'running');
      2 : R := ModName;
    Else R := T('termin'#130, 'terminated');
    End;
    If HistOn Then R := R + T(' HIST', ' HIST');
    R := ' ' + R + ' ';
    If Length(S) + Length(R) < ScrW Then PutS(ScrW - Length(R), ScrH - 1, R, $70);
  End;
End;

{ ==================================================================== }
{ Boites de dialogue                                                   }
{ ==================================================================== }

Var
  DlgX, DlgY, DlgW, DlgH : LongInt;
  DlgTitle, DlgHelpTopic : String;
  NCtl, Focus, DefBtn : LongInt;
  CKind, CX, CY, CW, CH, CChk, CGroup, CTop, CId, CPos : Array[0..MaxCtl - 1] Of LongInt;
  CText : Array[0..MaxCtl - 1] Of String;
  NLI : LongInt;
  LI : Array[0..MaxList - 1] Of String[78];

Procedure DlgInit(Title : String; W, H : LongInt);
Begin
  DlgW := W; DlgH := H;
  DlgX := (ScrW - W) Div 2; DlgY := (ScrH - H) Div 2;
  If DlgY < 1 Then DlgY := 1;
  DlgTitle := Title;
  DlgHelpTopic := '';
  NCtl := 0; Focus := -1; DefBtn := -1;
  NLI := 0;
End;

Function AddCtl(Kind, X, Y, W : LongInt; Text : String) : LongInt;
Begin
  AddCtl := -1;
  If NCtl >= MaxCtl Then Exit;
  CKind[NCtl] := Kind; CX[NCtl] := X; CY[NCtl] := Y; CW[NCtl] := W; CH[NCtl] := 1;
  CText[NCtl] := Text; CChk[NCtl] := 0; CGroup[NCtl] := 0; CTop[NCtl] := 0; CId[NCtl] := 0;
  CPos[NCtl] := Length(Text);
  If (Focus < 0) And (Kind In [ckInput, ckCheck, ckRadio, ckButton, ckList]) Then Focus := NCtl;
  AddCtl := NCtl;
  Inc(NCtl);
End;

Function AddBtn(X, Y : LongInt; Caption : String; Id : LongInt; Def : Boolean) : LongInt;
Var K : LongInt;
Begin
  K := AddCtl(ckButton, X, Y, HotLen(Caption) + 2, Caption);
  CId[K] := Id;
  If Def Then DefBtn := K;
  AddBtn := K;
End;

{ boutons OK, Annuler, Aide centres sur la ligne Y }
Procedure AddOkCancel(Y : LongInt; Help : Boolean);
Var W, X : LongInt;
Begin
  W := 6 + 11;
  If Help Then W := W + 9;
  X := (DlgW - W) Div 2;
  Dummy := AddBtn(X, Y, ' ~OK ', idOk, True);
  Dummy := AddBtn(X + 7, Y, T('~Annuler', '~Cancel'), idCancel, False);
  If Help Then Dummy := AddBtn(X + 18, Y, T('Ai~de', '~Help'), idHelp, False);
End;

Function ListAdd(S : String) : Boolean;
Begin
  ListAdd := False;
  If NLI >= MaxList Then Exit;
  LI[NLI] := Copy(S, 1, 78);
  Inc(NLI);
  ListAdd := True;
End;

Procedure DrawDlg;
Var K, X, Y, I, J : LongInt; A, AH : Byte; S : String;
Begin
  TopScr;
  FillR(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1, ' ', $70);
  Frame(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1, $70);
  Shadow(DlgX, DlgY, DlgX + DlgW - 1, DlgY + DlgH - 1);
  If DlgTitle <> '' Then
  Begin
    S := ' ' + DlgTitle + ' ';
    PutS(DlgX + (DlgW - Length(S)) Div 2, DlgY, S, $70);
  End;
  CurKind := 0;
  For K := 0 To NCtl - 1 Do
  Begin
    X := DlgX + CX[K]; Y := DlgY + CY[K];
    Case CKind[K] Of
      ckLabel : PutHot(X, Y, CText[K], $70, $7F);
      ckText : PutSL(X, Y, DlgX + DlgW - 2, CText[K], $70);
      ckInput :
        Begin
          S := CText[K];
          I := 0;
          If CPos[K] >= CW[K] Then I := CPos[K] - CW[K] + 1;
          FillR(X, Y, X + CW[K] - 1, Y, ' ', $07);
          PutSL(X, Y, X + CW[K] - 1, Copy(S, I + 1, CW[K]), $07);
          If K = Focus Then
          Begin
            CurKind := 1; CurX := X + CPos[K] - I; CurY := Y;
          End;
        End;
      ckCheck :
        Begin
          If CChk[K] <> 0 Then S := '[X] ' Else S := '[ ] ';
          PutS(X, Y, S, $70);
          PutHot(X + 4, Y, CText[K], $70, $7F);
          If K = Focus Then Begin CurKind := 1; CurX := X + 1; CurY := Y; End;
        End;
      ckRadio :
        Begin
          If CChk[K] <> 0 Then S := '(' + #7 + ') ' Else S := '( ) ';
          PutS(X, Y, S, $70);
          PutHot(X + 4, Y, CText[K], $70, $7F);
          If K = Focus Then Begin CurKind := 1; CurX := X + 1; CurY := Y; End;
        End;
      ckButton :
        Begin
          If K = Focus Then Begin A := $7F; AH := $7F; End Else Begin A := $70; AH := $7F; End;
          If (K = DefBtn) Or (K = Focus) Then
          Begin
            PutC(X, Y, '<', $7F);
            PutC(X + CW[K] - 1, Y, '>', $7F);
          End
          Else
          Begin
            PutC(X, Y, '<', $70);
            PutC(X + CW[K] - 1, Y, '>', $70);
          End;
          PutHot(X + 1, Y, CText[K], $70, AH);
          If K = Focus Then Begin CurKind := 1; CurX := X + 1; CurY := Y; End;
        End;
      ckList :
        Begin
          Frame(X - 1, Y - 1, X + CW[K], Y + CH[K], $70);
          If CChk[K] >= NLI Then CChk[K] := NLI - 1;
          If CChk[K] < 0 Then CChk[K] := 0;
          If CChk[K] < CTop[K] Then CTop[K] := CChk[K];
          If CChk[K] >= CTop[K] + CH[K] Then CTop[K] := CChk[K] - CH[K] + 1;
          For J := 0 To CH[K] - 1 Do
          Begin
            I := CTop[K] + J;
            A := $70;
            If (I = CChk[K]) And (NLI > 0) Then
            Begin
              If K = Focus Then A := $07 Else A := $78;
            End;
            FillR(X, Y + J, X + CW[K] - 1, Y + J, ' ', A);
            If I < NLI Then PutSL(X, Y + J, X + CW[K] - 1, ' ' + LI[I], A);
          End;
          If NLI > CH[K] Then
          Begin
            PutC(X + CW[K], Y, #24, $70);
            PutC(X + CW[K], Y + CH[K] - 1, #25, $70);
          End;
          If K = Focus Then Begin CurKind := 1; CurX := X; CurY := Y + CChk[K] - CTop[K]; End;
        End;
    End;
  End;
  DrawStatus;
End;

Function Focusable(K : LongInt) : Boolean;
Begin
  Focusable := CKind[K] In [ckInput, ckCheck, ckRadio, ckButton, ckList];
End;

Procedure FocusMove(Dir : LongInt);
Var K, N : LongInt;
Begin
  If NCtl = 0 Then Exit;
  K := Focus; N := 0;
  Repeat
    K := (K + Dir + NCtl) Mod NCtl;
    Inc(N);
    { un groupe de boutons radio : on entre sur celui qui est choisi }
    If Focusable(K) And Not ((CKind[K] = ckRadio) And (CChk[K] = 0) And
       ((K > 0) And (CKind[K - 1] = ckRadio) And (CGroup[K - 1] = CGroup[K]) Or
        (K < NCtl - 1) And (CKind[K + 1] = ckRadio) And (CGroup[K + 1] = CGroup[K]))) Then
    Begin
      Focus := K;
      Exit;
    End;
  Until N > NCtl;
End;

Procedure RadioSet(K : LongInt);
Var J : LongInt;
Begin
  For J := 0 To NCtl - 1 Do
    If (CKind[J] = ckRadio) And (CGroup[J] = CGroup[K]) Then CChk[J] := 0;
  CChk[K] := 1;
End;

{ radio choisi d'un groupe (rang dans le groupe) }
Function RadioOf(G : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  RadioOf := 0; N := 0;
  For J := 0 To NCtl - 1 Do
    If (CKind[J] = ckRadio) And (CGroup[J] = G) Then
    Begin
      If CChk[J] <> 0 Then RadioOf := N;
      Inc(N);
    End;
End;

Function AddRadio(X, Y, G : LongInt; Text : String; On : Boolean) : LongInt;
Var K : LongInt;
Begin
  K := AddCtl(ckRadio, X, Y, 0, Text);
  CGroup[K] := G;
  If On Then CChk[K] := 1;
  AddRadio := K;
End;

Function AddCheck(X, Y : LongInt; Text : String; On : Boolean) : LongInt;
Var K : LongInt;
Begin
  K := AddCtl(ckCheck, X, Y, 0, Text);
  If On Then CChk[K] := 1;
  AddCheck := K;
End;

Function AddInput(X, Y, W : LongInt; Text : String) : LongInt;
Begin
  AddInput := AddCtl(ckInput, X, Y, W, Text);
End;

Function AddList(X, Y, W, H : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := AddCtl(ckList, X, Y, W, '');
  CH[K] := H;
  AddList := K;
End;

{ controle sous la souris (-1) }
Function CtlAt(MX, MY : LongInt) : LongInt;
Var K, X, Y, W : LongInt;
Begin
  CtlAt := -1;
  For K := 0 To NCtl - 1 Do
  Begin
    X := DlgX + CX[K]; Y := DlgY + CY[K];
    W := CW[K];
    If CKind[K] In [ckCheck, ckRadio] Then W := 4 + HotLen(CText[K]);
    If CKind[K] = ckList Then
    Begin
      If (MX >= X) And (MX < X + W) And (MY >= Y) And (MY < Y + CH[K]) Then CtlAt := K;
    End
    Else If (MY = Y) And (MX >= X) And (MX < X + W) And Focusable(K) Then CtlAt := K;
  End;
End;

Function DlgRun : LongInt;
Var K, J, Key : LongInt; C : Char; S : String; Done : Boolean;
Begin
  DlgRun := idCancel;
  InDialog := True;
  If (Focus >= 0) And (CKind[Focus] = ckInput) Then CPos[Focus] := Length(CText[Focus]);
  Done := False;
  Repeat
    DrawDlg;
    WaitEvent;
    If EvType = 2 Then
    Begin
      If (EvMk = 1) Or (EvMk = 6) Then
      Begin
        K := CtlAt(EvMx, EvMy);
        If K >= 0 Then
        Begin
          Focus := K;
          Case CKind[K] Of
            ckCheck : CChk[K] := 1 - CChk[K];
            ckRadio : RadioSet(K);
            ckButton :
              Begin
                DlgRun := CId[K];
                If CId[K] = idHelp Then HelpModal(DlgHelpTopic) Else Done := True;
              End;
            ckList :
              Begin
                CChk[K] := CTop[K] + EvMy - (DlgY + CY[K]);
                If EvMk = 6 Then Begin DlgRun := idListEnter; Done := True; End;
              End;
            ckInput : CPos[K] := MinL(Length(CText[K]), EvMx - (DlgX + CX[K]));
          End;
        End
        Else If (EvMy = ScrH - 1) Then
        Begin
          For J := 0 To StN - 1 Do
            If (EvMx >= StX1[J]) And (EvMx <= StX2[J]) Then
            Begin
              If StKey[J] = kEsc Then Begin DlgRun := idCancel; Done := True; End
              Else If StKey[J] = kTab Then FocusMove(1)
              Else If StKey[J] = kF1 Then HelpModal(DlgHelpTopic)
              Else If (StKey[J] = kEnter) And (DefBtn >= 0) Then Begin DlgRun := CId[DefBtn]; Done := True; End;
            End;
        End;
      End
      Else If (EvMk = 4) Or (EvMk = 5) Then
      Begin
        For K := 0 To NCtl - 1 Do
          If CKind[K] = ckList Then
          Begin
            If EvMk = 4 Then CChk[K] := MaxL(0, CChk[K] - 3) Else CChk[K] := MinL(NLI - 1, CChk[K] + 3);
          End;
      End;
      Continue;
    End;
    If EvType <> 1 Then Continue;
    Key := EvKey;
    If Key = kEsc Then
    Begin
      DlgRun := idCancel;
      Done := True;
    End
    Else If Key = kF1 Then HelpModal(DlgHelpTopic)
    Else If Key = kTab Then FocusMove(1)
    Else If Key = kShTab Then FocusMove(-1)
    Else If Key = kEnter Then
    Begin
      If (Focus >= 0) And (CKind[Focus] = ckButton) Then
      Begin
        DlgRun := CId[Focus];
        If CId[Focus] = idHelp Then HelpModal(DlgHelpTopic) Else Done := True;
      End
      Else If (Focus >= 0) And (CKind[Focus] = ckList) And (DefBtn < 0) Then
      Begin
        DlgRun := idListEnter;
        Done := True;
      End
      Else If DefBtn >= 0 Then
      Begin
        DlgRun := CId[DefBtn];
        Done := True;
      End
      Else
      Begin
        DlgRun := idOk;
        Done := True;
      End;
    End
    Else If (Focus >= 0) Then
    Begin
      K := Focus;
      C := AltLetter(Key);
      If C <> #0 Then
      Begin
        { Alt+lettre : le controle de cette lettre (ou celui qui suit
          l'etiquette) }
        For J := 0 To NCtl - 1 Do
          If HotChar(CText[J]) = C Then
          Begin
            If CKind[J] = ckLabel Then
            Begin
              If J + 1 < NCtl Then Focus := J + 1;
            End
            Else
            Begin
              Focus := J;
              Case CKind[J] Of
                ckCheck : CChk[J] := 1 - CChk[J];
                ckRadio : RadioSet(J);
                ckButton :
                  Begin
                    DlgRun := CId[J];
                    If CId[J] = idHelp Then HelpModal(DlgHelpTopic) Else Done := True;
                  End;
              End;
            End;
            Break;
          End;
        Continue;
      End;
      Case CKind[K] Of
        ckInput :
          Begin
            S := CText[K];
            If (Key >= 32) And (Key < 256) Then
            Begin
              If Length(S) < 250 Then
              Begin
                Insert(Chr(Key), S, CPos[K] + 1);
                Inc(CPos[K]);
              End;
            End
            Else If Key = kBack Then
            Begin
              If CPos[K] > 0 Then
              Begin
                Delete(S, CPos[K], 1);
                Dec(CPos[K]);
              End;
            End
            Else If Key = kDel Then Delete(S, CPos[K] + 1, 1)
            Else If Key = kLeft Then CPos[K] := MaxL(0, CPos[K] - 1)
            Else If Key = kRight Then CPos[K] := MinL(Length(S), CPos[K] + 1)
            Else If Key = kHome Then CPos[K] := 0
            Else If Key = kEnd Then CPos[K] := Length(S)
            Else If (Key = kUp) Or (Key = kDown) Then
            Begin
              { liste liee (boite Ouvrir) }
              For J := 0 To NCtl - 1 Do
                If CKind[J] = ckList Then
                Begin
                  If Key = kUp Then CChk[J] := MaxL(0, CChk[J] - 1) Else CChk[J] := MinL(NLI - 1, CChk[J] + 1);
                  If (NLI > 0) Then
                  Begin
                    S := LI[CChk[J]];
                    CPos[K] := Length(S);
                  End;
                End;
            End;
            CText[K] := S;
            If CPos[K] > Length(S) Then CPos[K] := Length(S);
          End;
        ckCheck : If Key = 32 Then CChk[K] := 1 - CChk[K];
        ckRadio :
          If (Key = kUp) Or (Key = kLeft) Or (Key = kDown) Or (Key = kRight) Then
          Begin
            If (Key = kUp) Or (Key = kLeft) Then J := K - 1 Else J := K + 1;
            If (J >= 0) And (J < NCtl) And (CKind[J] = ckRadio) And (CGroup[J] = CGroup[K]) Then
            Begin
              Focus := J;
              RadioSet(J);
            End;
          End
          Else If Key = 32 Then RadioSet(K);
        ckButton :
          If Key = 32 Then
          Begin
            DlgRun := CId[K];
            If CId[K] = idHelp Then HelpModal(DlgHelpTopic) Else Done := True;
          End;
        ckList :
          Begin
            If Key = kUp Then CChk[K] := MaxL(0, CChk[K] - 1)
            Else If Key = kDown Then CChk[K] := MinL(NLI - 1, CChk[K] + 1)
            Else If Key = kPgUp Then CChk[K] := MaxL(0, CChk[K] - CH[K])
            Else If Key = kPgDn Then CChk[K] := MinL(NLI - 1, CChk[K] + CH[K])
            Else If Key = kHome Then CChk[K] := 0
            Else If Key = kEnd Then CChk[K] := NLI - 1
            Else If (Key > 32) And (Key < 256) Then
            Begin
              C := UpCase(Chr(Key));
              For J := 1 To NLI Do
                If (LI[(CChk[K] + J) Mod NLI] <> '') And (UpCase(LI[(CChk[K] + J) Mod NLI][1]) = C) Then
                Begin
                  CChk[K] := (CChk[K] + J) Mod NLI;
                  Break;
                End;
            End;
            { l'element choisi va dans le champ de saisie du dialogue }
            For J := 0 To NCtl - 1 Do
              If (CKind[J] = ckInput) And (CId[J] = 1) And (NLI > 0) Then
              Begin
                CText[J] := LI[CChk[K]];
                CPos[J] := Length(CText[J]);
              End;
          End;
      End;
    End;
  Until Done;
  InDialog := False;
End;

Procedure DlgBegin;
Begin
  PushScr;
End;

Procedure DlgEnd;
Begin
  PopScr;
  CurKind := 1;
End;

{ boite de message : lignes separees par | ; boutons separes par | }
Function MsgBox(Title, Text, Buttons : String) : LongInt;
Var Lines : Array[0..15] Of String[78]; N, W, I, P, X, Nb, R : LongInt; Bt : Array[0..3] Of String[20]; S : String;
Begin
  N := 0; S := Text + '|';
  While (Pos('|', S) > 0) And (N < 16) Do
  Begin
    P := Pos('|', S);
    Lines[N] := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    Inc(N);
  End;
  Nb := 0; S := Buttons + '|';
  While (Pos('|', S) > 0) And (Nb < 4) Do
  Begin
    P := Pos('|', S);
    Bt[Nb] := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    Inc(Nb);
  End;
  W := Length(Title) + 6;
  For I := 0 To N - 1 Do W := MaxL(W, Length(Lines[I]) + 6);
  P := 0;
  For I := 0 To Nb - 1 Do P := P + HotLen(Bt[I]) + 4;
  W := MaxL(W, P + 4);
  If W > ScrW - 4 Then W := ScrW - 4;
  DlgBegin;
  DlgInit(Title, W, N + 5);
  For I := 0 To N - 1 Do Dummy := AddCtl(ckText, (W - Length(Lines[I])) Div 2, 1 + I, Length(Lines[I]), Lines[I]);
  Dummy := AddCtl(ckText, 1, N + 2, 0, '');
  X := (W - P) Div 2 + 1;
  For I := 0 To Nb - 1 Do
  Begin
    Dummy := AddBtn(X, N + 3, Bt[I], I + 1, I = 0);
    X := X + HotLen(Bt[I]) + 4;
  End;
  R := DlgRun;
  DlgEnd;
  If R = idCancel Then
  Begin
    If Nb = 1 Then R := 1 Else If Nb > 2 Then R := Nb Else R := 2;
  End;
  MsgBox := R;
End;

Procedure ErrBox(S : String);
Begin
  If TestMode Then
  Begin
    LogCom('  (boite) ' + S);
    Exit;
  End;
  Dummy := MsgBox('', S, ' ~OK ');
End;

{ saisie d'une ligne ; False si annulee }
Function InputBox(Title, Prompt : String; Var S : String) : Boolean;
Var K, R, W : LongInt;
Begin
  W := MaxL(50, Length(Prompt) + 6);
  If W > ScrW - 4 Then W := ScrW - 4;
  DlgBegin;
  DlgInit(Title, W, 7);
  Dummy := AddCtl(ckLabel, 2, 1, 0, Prompt);
  K := AddInput(2, 2, W - 4, S);
  AddOkCancel(4, True);
  Focus := K;
  R := DlgRun;
  DlgEnd;
  If R = idOk Then S := CText[K];
  InputBox := R = idOk;
End;

{ ------------------------------------------- boite Ouvrir un fichier }

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  If (S <> '') And (S[Length(S)] <> '\') Then S := S + '\';
  CurDir := S;
End;

Function ListAfter(A, B : String) : Boolean;
Var Da, Db : Boolean;
Begin
  Da := (A <> '') And (A[1] = '['); Db := (B <> '') And (B[1] = '[');
  If Da <> Db Then ListAfter := Db
  Else ListAfter := UpStr(A) > UpStr(B);
End;

Procedure FillFiles(Dir, Mask : String);
Var SR : SearchRec; I, J : LongInt; S : String;
Begin
  NLI := 0;
  FindFirst(Dir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') Then Dummy := Ord(ListAdd('[' + SR.Name + ']'));
    FindNext(SR);
  End;
  FindClose(SR);
  FindFirst(Dir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) = 0) And WildOk(Mask, SR.Name) Then Dummy := Ord(ListAdd(SR.Name));
    FindNext(SR);
  End;
  FindClose(SR);
  { tri simple : les repertoires d'abord, puis par nom }
  For I := 1 To NLI - 1 Do
  Begin
    S := LI[I]; J := I - 1;
    While (J >= 0) And ListAfter(LI[J], S) Do
    Begin
      LI[J + 1] := LI[J];
      Dec(J);
    End;
    LI[J + 1] := S;
  End;
End;

Function FileDialog(Title, Mask : String; Var Name : String) : Boolean;
Var K, L, R : LongInt; Dir, S : String; Done : Boolean;
Begin
  FileDialog := False;
  Dir := CurDir;
  Done := False;
  DlgBegin;
  Repeat
    DlgInit(Title, 56, 18);
    Dummy := AddCtl(ckLabel, 2, 1, 0, T('~Nom du fichier :', 'File ~Name:'));
    K := AddInput(2, 2, 51, Mask);
    CId[K] := 1;
    Dummy := AddCtl(ckText, 2, 4, 0, Copy(Dir, 1, 50));
    FillFiles(Dir, Mask);
    L := AddList(3, 6, 49, 8);
    AddOkCancel(16, False);
    Focus := K;
    R := DlgRun;
    S := Trim(CText[K]);
    If R = idCancel Then Done := True
    Else
    Begin
      If (R = idListEnter) And (NLI > 0) Then S := LI[CChk[L]];
      If (S <> '') And (S[1] = '[') Then
      Begin
        S := Copy(S, 2, Length(S) - 2);
        If S = '..' Then
        Begin
          Delete(Dir, Length(Dir), 1);
          Dir := DirOf(Dir);
          If Dir = '' Then Dir := CurDir;
        End
        Else Dir := Dir + S + '\';
      End
      Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
      Begin
        If DirOf(S) <> '' Then Dir := DirOf(S);
        Mask := BaseName(S);
      End
      Else If S <> '' Then
      Begin
        If (Pos(':', S) = 0) And ((S = '') Or (S[1] <> '\')) Then S := Dir + S;
        Name := S;
        FileDialog := True;
        Done := True;
      End;
    End;
  Until Done;
  DlgEnd;
End;

{ ==================================================================== }
{ Menus                                                                }
{ ==================================================================== }

Procedure MAdd(M, Id : LongInt; Txt, Key : String);
Begin
  If MI_N[M] > 19 Then Exit;
  MI_Id[M, MI_N[M]] := Id; MI_Txt[M, MI_N[M]] := Txt; MI_Key[M, MI_N[M]] := Key;
  Inc(MI_N[M]);
End;

Procedure MSep(M : LongInt);
Begin
  MAdd(M, 0, '-', '');
End;

Procedure BuildMenus;
Var M : LongInt;
Begin
  For M := 0 To NMenu - 1 Do MI_N[M] := 0;
  { Fichier }
  MAdd(0, cmOpenSrc, T('~Ouvrir la source...', '~Open Source...'), '');
  MAdd(0, cmOpenMod, T('Ouvrir le ~module...', 'Open ~Module...'), '');
  MAdd(0, cmPrint, T('~Imprime...', '~Print...'), '');
  MAdd(0, cmShell, T('~Session OS/2', '~OS/2 Shell'), '');
  MSep(0);
  MAdd(0, cmExit, T('~Sortir', 'E~xit'), 'Alt+F4');
  { Edition }
  MAdd(1, cmUndo, T('~R'#130'tablir', '~Undo'), 'Alt+Ret.Ar');
  MAdd(1, cmCopy, T('~Copier', '~Copy'), 'Ctrl+Inser');
  MAdd(1, cmPaste, T('C~oller', '~Paste'), 'Maj+Inser');
  { Vue }
  MAdd(2, cmVSource, T('~Source', '~Source'), '');
  MAdd(2, cmVMemory, T('~M'#130'moire', '~Memory'), '');
  MSep(2);
  MAdd(2, cmVReg, T('~Registre', '~Register'), 'F2');
  MAdd(2, cmV8087, '~8087', '');
  MAdd(2, cmVLocal, T('~Locale', '~Local'), '');
  MAdd(2, cmVWatch, T('S~urveille', '~Watch'), '');
  MAdd(2, cmVCommand, T('~Commande', '~Command'), '');
  MAdd(2, cmVHelp, T('~Aide', '~Help'), '');
  MSep(2);
  MAdd(2, cmVOutput, T('Sor~tie', '~Output'), 'F4');
  MSep(2);
  MAdd(2, cmVMax, T('Ma~ximise', 'Ma~ximize'), 'Ctrl+F10');
  MAdd(2, cmVSize, T('~Taille', 'Si~ze'), 'Ctrl+F8');
  MAdd(2, cmVClose, T('~Fermer', 'Cl~ose'), 'Ctrl+F4');
  { Recherche }
  MAdd(3, cmFind, T('~Recherche...', '~Find...'), '');
  MAdd(3, cmFindSel, T('~S'#130'lectionne le texte', '~Selected Text'), '');
  MAdd(3, cmFindNext, T('R'#130'~p'#138'te la derni'#138're recherche', '~Repeat Last Find'), '');
  MAdd(3, cmFindLabel, T(#144'~tiquette/Fonction...', '~Label/Function...'), '');
  { Execute }
  MAdd(4, cmRestart, T('~Red'#130'marre', '~Restart'), '');
  MAdd(4, cmAnimate, T('~Anime', '~Animate'), '');
  MAdd(4, cmArgs, T('~Fixe les param'#138'tres d''ex'#130'cution...', 'Set Runtime ~Arguments...'), '');
  MSep(4);
  MAdd(4, cmHistory, T('Active l''~historique', '~History On'), '');
  MAdd(4, cmUndoHist, T('R'#130'~tablir', '~Undo'), '');
  MAdd(4, cmReplay, T('Re~jouer', 'Re~play'), '');
  { Surveille }
  MAdd(5, cmAddWatch, T('~Ajoute '#133' surveiller...', '~Add Watch...'), 'Ctrl+W');
  MAdd(5, cmDelWatch, T('~Efface '#133' surveiller...', '~Delete Watch...'), 'Ctrl+U');
  MSep(5);
  MAdd(5, cmSetBp, T('~Fixe le point d''arr'#136't...', 'Set ~Breakpoint...'), '');
  MAdd(5, cmEditBp, T('E~dite les points d''arr'#136't...', '~Edit Breakpoints...'), '');
  MSep(5);
  MAdd(5, cmQuickWatch, T('Surveille ~rapidement...', '~Quick Watch...'), 'Maj+F9');
  { Options }
  MAdd(6, cmOptSrc, T('Fen'#136'tre ~source...', '~Source Window...'), '');
  MAdd(6, cmOptMem, T('Fen'#136'tre de ~m'#130'moire...', '~Memory Window...'), '');
  MAdd(6, cmOptSpeed, T('~Vitesse de tra'#135'age...', '~Trace Speed...'), '');
  MAdd(6, cmOptLang, T('~Langage...', '~Language...'), '');
  MSep(6);
  MAdd(6, cmOptHScroll, T('~Barres de d'#130'filement horizontales', '~Horizontal Scrollbars'), '');
  MAdd(6, cmOptCase, T('Sensible aux ~casses', '~Case Sensitivity'), '');
  MAdd(6, cmOpt386, T('~Instructions 386', '~386 Instructions'), '');
  MAdd(6, cmOptSwap, T(#144'change d''~'#130'cran', 'Screen ~Swap'), '');
  MAdd(6, cmOptNative, T('~Natif', '~Native'), '');
  { Appels : construit a l'ouverture (pile des appels) }
  { Aide }
  MAdd(8, cmHIndex, '~Index', 'Maj+F1');
  MAdd(8, cmHContents, T('~Sommaire', '~Contents'), '');
  MAdd(8, cmHTopic, T('~Rubrique : ', '~Topic: '), 'F1');
  MAdd(8, cmHHelp, T('~Aide sur l''aide', '~Help on Help'), '');
  MSep(8);
  MAdd(8, cmAbout, T('A ~propos...', '~About...'), '');
End;

Procedure BuildCallsMenu;
Var I : LongInt; S : String;
Begin
  MI_N[7] := 0;
  BuildCalls;
  If CallN = 0 Then
  Begin
    MAdd(7, 0, T('(pile vide)', '(empty stack)'), '');
    Exit;
  End;
  For I := 0 To MinL(CallN, 16) - 1 Do
  Begin
    S := SymNear(CallA[I], $100000);
    If S = '' Then S := Hex8(CallA[I]);
    If I < 10 Then S := '~' + Chr(48 + I) + ' ' + S Else S := '  ' + S;
    MAdd(7, cmCall0 + I, Copy(S, 1, 40), Hex8(CallA[I]));
  End;
End;

Function ItemEnabled(Id : LongInt) : Boolean; Forward;
Function ItemChecked(Id : LongInt) : Boolean; Forward;

Function MenuInnerW(M : LongInt) : LongInt;
Var I, W : LongInt;
Begin
  W := 10;
  For I := 0 To MI_N[M] - 1 Do
    W := MaxL(W, HotLen(MI_Txt[M, I]) + Length(MI_Key[M, I]) + 5);
  MenuInnerW := W + 2;
End;

Function MenuBoxX(M : LongInt) : LongInt;
Var X : LongInt;
Begin
  X := MenuX[M];
  If X + MenuInnerW(M) + 2 > ScrW Then X := ScrW - MenuInnerW(M) - 2;
  MenuBoxX := X;
End;

Procedure DrawPulldown(M, Sel : LongInt);
Var X, W, I, Y : LongInt; A, AH : Byte; S : String;
Begin
  X := MenuBoxX(M); W := MenuInnerW(M);
  FillR(X, 1, X + W + 1, 2 + MI_N[M], ' ', $70);
  Frame(X, 1, X + W + 1, 2 + MI_N[M], $70);
  Shadow(X, 1, X + W + 1, 2 + MI_N[M]);
  For I := 0 To MI_N[M] - 1 Do
  Begin
    Y := 2 + I;
    If MI_Txt[M, I] = '-' Then
    Begin
      HLine(X, X + W + 1, Y, $70);
      Continue;
    End;
    If I = Sel Then Begin A := $07; AH := $0F; End Else Begin A := $70; AH := $7F; End;
    If (MI_Id[M, I] <> 0) And Not ItemEnabled(MI_Id[M, I]) Then
    Begin
      If I = Sel Then A := $08 Else A := $78;
      AH := A;
    End;
    FillR(X + 1, Y, X + W, Y, ' ', A);
    If ItemChecked(MI_Id[M, I]) Then PutC(X + 1, Y, #251, A);
    PutHot(X + 3, Y, MI_Txt[M, I], A, AH);
    S := MI_Key[M, I];
    If MI_Id[M, I] = cmHTopic Then S := '';
    PutS(X + W - Length(S), Y, S, A);
  End;
End;

Function MenuAtX(X : LongInt) : LongInt;
Var M : LongInt;
Begin
  MenuAtX := -1;
  For M := 0 To NMenu - 1 Do
    If (X >= MenuX[M]) And (X < MenuX[M] + HotLen(MenuTitleHot(M)) + 2) Then MenuAtX := M;
End;

Function MenuByLetter(C : Char) : LongInt;
Var M, R : LongInt;
Begin
  R := -1;
  C := UpCase(C);
  For M := 0 To NMenu - 1 Do If MenuHot(M) = C Then R := M;
  { lettres de CodeView aussi en francais : W (Surveille), C (Appels), H (Aide) }
  If (R < 0) And (Language <> _English) Then
  Begin
    If C = 'W' Then R := 5
    Else If C = 'C' Then R := 7
    Else If C = 'H' Then R := 8;
  End;
  MenuByLetter := R;
End;

Function NextItem(M, Y, Dir : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  Repeat
    Y := (Y + Dir + MI_N[M]) Mod MI_N[M];
    Inc(N);
  Until (MI_Txt[M, Y] <> '-') Or (N > MI_N[M]);
  NextItem := Y;
End;

{ menu M ouvert ; rend la commande choisie (0 aucune) }
Function RunMenu(M : LongInt) : LongInt;
Var Y, K, I, X, W : LongInt; C : Char; Open : Boolean;
Begin
  RunMenu := 0;
  Open := M >= 0;
  If M < 0 Then M := 0;
  PushScr;
  Y := 0;
  Repeat
    If M = 7 Then BuildCallsMenu;
    If (Y >= MI_N[M]) Or (MI_Txt[M, Y] = '-') Then Y := NextItem(M, -1, 1);
    TopScr;
    DrawMenuBar(M);
    If Open Then DrawPulldown(M, Y);
    StatusMsg := '';
    CurKind := 0;
    WaitEvent;
    If EvType = 2 Then
    Begin
      If (EvMk = 1) Or (EvMk = 6) Then
      Begin
        If EvMy = 0 Then
        Begin
          K := MenuAtX(EvMx);
          If K >= 0 Then
          Begin
            If (K = M) And Open Then Open := False
            Else Begin M := K; Y := 0; Open := True; End;
          End
          Else Break;
        End
        Else If Open Then
        Begin
          X := MenuBoxX(M); W := MenuInnerW(M);
          I := EvMy - 2;
          If (EvMx > X) And (EvMx <= X + W) And (I >= 0) And (I < MI_N[M]) Then
          Begin
            If (MI_Txt[M, I] <> '-') And ((MI_Id[M, I] = 0) Or ItemEnabled(MI_Id[M, I])) Then
            Begin
              RunMenu := MI_Id[M, I];
              Break;
            End;
          End
          Else Break;
        End
        Else Break;
      End;
      Continue;
    End;
    If EvType <> 1 Then Continue;
    K := EvKey;
    If (K = kEsc) Or (K = kAltAlone) Then Break;
    If K = kLeft Then Begin M := (M + NMenu - 1) Mod NMenu; Y := 0; End
    Else If K = kRight Then Begin M := (M + 1) Mod NMenu; Y := 0; End
    Else If (K = kDown) Then Begin If Open Then Y := NextItem(M, Y, 1) Else Open := True; End
    Else If K = kUp Then Begin If Open Then Y := NextItem(M, Y, -1) Else Open := True; End
    Else If K = kHome Then Y := NextItem(M, -1, 1)
    Else If K = kEnd Then Y := NextItem(M, MI_N[M], -1)
    Else If K = kEnter Then
    Begin
      If Not Open Then Open := True
      Else If (MI_Id[M, Y] <> 0) And ItemEnabled(MI_Id[M, Y]) Then
      Begin
        RunMenu := MI_Id[M, Y];
        Break;
      End;
    End
    Else
    Begin
      C := AltLetter(K);
      If C <> #0 Then
      Begin
        I := MenuByLetter(C);
        If I >= 0 Then Begin M := I; Y := 0; Open := True; End;
      End
      Else If (K > 32) And (K < 256) Then
      Begin
        C := UpCase(Chr(K));
        If Not Open Then
        Begin
          I := MenuByLetter(C);
          If I >= 0 Then Begin M := I; Y := 0; Open := True; End;
        End
        Else
          For I := 0 To MI_N[M] - 1 Do
            If (HotChar(MI_Txt[M, I]) = C) And (MI_Id[M, I] <> 0) And ItemEnabled(MI_Id[M, I]) Then
            Begin
              RunMenu := MI_Id[M, I];
              PopScr;
              DrawMenuBar(-1);
              Exit;
            End;
      End;
    End;
  Until False;
  PopScr;
  DrawMenuBar(-1);
  CurKind := 1;
End;


{ ==================================================================== }
{ Aide en ligne                                                        }
{ ==================================================================== }
{ Les rubriques commencent par une ligne "@Nom" ; ^Nom^ est un lien vers
  une autre rubrique (Tab : lien suivant, Entree : le suivre, Retour
  arriere : rubrique precedente). }

Const
  NHelp = 290;
  HelpL : Array[1..NHelp] Of String[78] = (
  '@Sommaire',
  'Zero CodeView - sommaire de l''aide',
  '',
  '  ^Aide sur l''aide^        comment utiliser cette aide',
  '  ^Fen'#136'tres^               Source, M'#130'moire, Registres, 8087, Locale...',
  '  ^Touches^                F1 '#133' F10, Ctrl+W, Alt+lettre...',
  '  ^Menus^                  Fichier, Edition, Vue, Recherche, Ex'#130'cute...',
  '  ^Commandes^              la fen'#136'tre Commande (G, T, P, BP, D, E, R, U...)',
  '  ^Expressions^            nombres, registres, symboles, BY WO DW',
  '  ^Symboles^               carte .MAP, importations, exportations',
  '  ^Points d''arr'#136't^         F9, BP, conditions, nombre de passages',
  '  ^Ex'#130'cution^              Go, Trace, Pas, Anime, historique',
  '  ^Messages^               CV0101, CV1001...',
  '  ^Fen'#136'tre OS/2^           diff'#130'rences avec le plein '#130'cran',
  '  ^Syntaxe^                CV [options] programme [arguments]',
  '  ^Index^                  toutes les rubriques',
  '@Aide sur l''aide',
  'Utiliser l''aide',
  '',
  'F1 ouvre l''aide de la fen'#136'tre ou de la bo'#140'te courante. Les mots entre',
  #17' et '#16' sont des liens : Tab passe au lien suivant (Maj+Tab au pr'#130'c'#130'dent),',
  'Entr'#130'e ou un double clic suit le lien, Retour arri'#138're revient '#133' la',
  'rubrique pr'#130'c'#130'dente, Pg.Pr'#130'c et Pg.Suiv font d'#130'filer, '#144'chap ferme.',
  '',
  'Vue, Aide montre l''aide dans une fen'#136'tre de l'''#130'cran (F6 y va) ; la commande',
  'H donne l''aide d''une commande (H BP) ou la liste des commandes.',
  '',
  'Voir aussi : ^Sommaire^, ^Index^',
  '@Fen'#136'tres',
  'Les fen'#136'tres de Zero CodeView',
  '',
  'Chaque fen'#136'tre est sous une ligne de titre ; F6 passe '#133' la suivante,',
  'un clic l''active. Vue ouvre une fen'#136'tre, Ctrl+F4 la ferme, Ctrl+F10',
  'l''agrandit (encore Ctrl+F10 : retour), Ctrl+F8 change sa hauteur (fl'#138'ches).',
  '',
  ' source1   le code : mode Source, Mixte ou Assembleur (F3) ; ligne d''EIP',
  '           en surbrillance, points d''arr'#136't en rouge ; fl'#138'ches, Pg.Pr'#130'c...',
  ' m'#130'moire1  octets, ASCII, mots, doubles mots, r'#130'els (Maj+F3) ; tapez des',
  '           chiffres hexad'#130'cimaux pour changer la m'#130'moire du programme',
  ' reg       registres (F2) ; Entr'#130'e ou un chiffre modifie, Espace inverse',
  '           un drapeau (NV/OV, UP/DN, EI/DI, PL/NG, NZ/ZR, NA/AC, PO/PE, NC/CY)',
  ' 8087      ^8087^ : '#130'tat du coprocesseur du programme',
  ' locale    cadre de la proc'#130'dure : param'#138'tres [EBP+8].., locales [EBP-4]..',
  ' surveille expressions surveill'#130'es (Ctrl+W, Ctrl+U)',
  ' commande  les ^Commandes^ et les ^Messages^',
  ' aide      cette aide',
  '',
  'Une lettre tap'#130'e dans la fen'#136'tre Source va dans la fen'#136'tre Commande.',
  '@Touches',
  'Touches de Zero CodeView',
  '',
  ' F1         aide            F2       fen'#136'tre des registres',
  ' F3         mode Source / Mixte / Assembleur',
  ' Maj+F3     format de la m'#130'moire',
  ' F4         '#130'cran du programme (une touche pour revenir)',
  ' F5         ex'#130'cuter jusqu''au prochain point d''arr'#136't',
  ' F6         fen'#136'tre suivante (Maj+F6 : pr'#130'c'#130'dente)',
  ' F7         ex'#130'cuter jusqu''au curseur',
  ' F8         trace : une ligne (mode Source) ou une instruction, entre dans',
  '            les proc'#130'dures du programme',
  ' F9         point d''arr'#136't sur la ligne du curseur (oui / non)',
  ' Maj+F9     surveillance rapide',
  ' F10        pas : une ligne ou une instruction, les appels d''un coup',
  ' Ctrl+F10   agrandir   Ctrl+F8 taille   Ctrl+F4 fermer la fen'#136'tre',
  ' Ctrl+W     ajouter une expression     Ctrl+U  la retirer',
  ' Ctrl+Alt   arr'#136'ter le programme qui s''ex'#130'cute ('#144'chap dans une fen'#136'tre)',
  ' Alt, Alt+lettre   menus (souris : clic sur un titre)',
  ' Alt+Retour arri'#138're  r'#130'tablir la derni'#138're modification',
  '',
  'Souris : clic sur une fen'#136'tre, une ligne, un bouton de la ligne d'''#130'tat ;',
  'double clic sur une instruction : point d''arr'#136't ; molette : d'#130'filement.',
  'Voir ^Fen'#136'tre OS/2^.',
  '@Menus',
  'Menus',
  '',
  '  ^Fichier^    ^Edition^    ^Vue^    ^Recherche^    ^Ex'#130'cute^',
  '  ^Surveille^  ^Options^    ^Appels^ ^Menu Aide^',
  '',
  'Alt ou Alt+lettre ouvre un menu ; la lettre en blanc choisit l''article.',
  '@Fichier',
  'Menu Fichier',
  '',
  ' Ouvrir la source   charge un fichier .PAS dans la fen'#136'tre Source',
  ' Ouvrir le module   montre le code d''un module (programme ou DLL)',
  ' Imprime            '#130'crit le contenu d''une fen'#136'tre dans un fichier (CV.LST)',
  ' Session OS/2       lance CMD.EXE ; EXIT revient '#133' Zero CodeView',
  ' Sortir             termine le programme d'#130'bogu'#130' et Zero CodeView',
  '@Edition',
  'Menu Edition',
  '',
  ' R'#130'tablir   annule la derni'#138're modification de la m'#130'moire ou d''un registre',
  ' Copier     copie la ligne du curseur dans le presse-papiers du syst'#138'me',
  ' Coller     colle le presse-papiers dans la ligne de commande',
  '@Vue',
  'Menu Vue',
  '',
  ' Source, M'#130'moire, Registre (F2), 8087, Locale, Surveille, Commande, Aide :',
  ' ouvrent la fen'#136'tre (Registre : ouvre ou ferme).',
  ' Sortie (F4)      montre l'''#130'cran du programme',
  ' Maximise         agrandit la fen'#136'tre active (Ctrl+F10)',
  ' Taille           change sa hauteur avec Haut et Bas (Ctrl+F8)',
  ' Fermer           ferme la fen'#136'tre active (Ctrl+F4)',
  '@Recherche',
  'Menu Recherche',
  '',
  ' Recherche            cherche un texte dans le source (mode Source) ou dans',
  '                      la m'#130'moire du programme (sinon)',
  ' S'#130'lectionne le texte cherche le mot sous le curseur',
  ' R'#130'p'#138'te             la derni'#138're recherche',
  ' '#144'tiquette/Fonction  va au code d''un symbole (liste des proc'#130'dures)',
  '@Ex'#130'cute',
  'Menu Ex'#130'cute',
  '',
  ' Red'#130'marre      relance le programme ; il s''arr'#136'te '#133' son point d''entr'#130'e',
  ' Anime          trace sans arr'#136't (une touche arr'#136'te) ; vitesse : Options',
  ' Fixe les param'#138'tres   programme et arguments',
  ' Active l''historique   note les commandes d''ex'#130'cution',
  ' R'#130'tablir       relance et refait l''historique sauf la derni'#138're commande',
  ' Rejouer        relance et refait tout l''historique',
  'Voir ^Ex'#130'cution^.',
  '@Surveille',
  'Menu Surveille',
  '',
  ' Ajoute '#133' surveiller    une ^Expressions^ dans la fen'#136'tre Surveille',
  ' Efface '#133' surveiller    retire une expression',
  ' Fixe le point d''arr'#136't  '#133' une adresse, avec une condition, ou quand une',
  '                        expression est vraie ou change',
  ' Edite les points d''arr'#136't  liste : activer, d'#130'sactiver, retirer',
  ' Surveille rapidement   valeur d''une expression (Maj+F9)',
  'Voir ^Points d''arr'#136't^.',
  '@Options',
  'Menu Options',
  '',
  ' Fen'#136'tre source       mode, octets du code, symboles, num'#130'ros de ligne',
  ' Fen'#136'tre de m'#130'moire  format et adresse (expression r'#130#130'valu'#130'e '#133' chaque arr'#136't)',
  ' Vitesse de tra'#135'age  vitesse de l''animation',
  ' Langage             notation des nombres : auto (h), Pascal ($), C (0x)',
  ' Barres de d'#130'filement horizontales   montr'#130'es ou non',
  ' Sensible aux casses   pour les noms des symboles',
  ' Instructions 386    registres 32 bits (EAX) ou 16 bits (AX)',
  ' '#144'change d'''#130'cran     l'''#130'cran du programme revient quand il s''ex'#130'cute',
  ' Natif               toujours coch'#130' : OS2PC ne produit pas de p-code',
  '@Appels',
  'Menu Appels',
  '',
  'La pile des appels : la proc'#130'dure courante puis ses appelants, trouv'#130's',
  'en remontant les cadres EBP (push ebp ; mov ebp,esp d''OS2PC). Choisir une',
  'ligne montre le code de l''appel dans la fen'#136'tre Source. Commande K.',
  '@Menu Aide',
  'Menu Aide',
  '',
  ' Index, Sommaire, Rubrique (F1), Aide sur l''aide, A propos.',
  '@Commandes',
  'Commandes de la fen'#136'tre Commande',
  '',
  ' G [=adr] [arr'#136't]  ex'#130'cuter       T [n]   trace       P [n]  pas',
  ' PR                retour de la proc'#130'dure     L [prog [args]]  relancer',
  ' BP adr [n] [?expr] point d''arr'#136't   BC/BD/BE n|*  retirer, d'#130'sactiver, activer',
  ' BL                liste des points d''arr'#136't',
  ' D[B|W|D|A|S|L] [adr [L n]]  afficher la m'#130'moire (octets, mots, doubles,',
  '                   ASCII, r'#130'els courts, r'#130'els longs)',
  ' E[B|W|D|A] adr liste   '#130'crire en m'#130'moire (nombres ou ''texte'')',
  ' F adr L n liste  remplir    M adr L n dest  copier    C adr L n dest comparer',
  ' S adr L n liste   rechercher des octets',
  ' R [reg [[=]val]]  registres   U [adr]  d'#130'sassembler    K  pile des appels',
  ' 7                 coprocesseur        ? expr   valeur d''une expression',
  ' W? expr           surveiller          Y n|*    retirer une surveillance',
  ' X [motif]         symboles            XO fichier.MAP   charger une carte',
  ' N [8|10|16]       base des nombres    V [proc]  voir le source',
  ' I port, O port val   ports d''E/S (le programme est en anneau 0)',
  ' A [adr [instr]]   assembler (sans instruction : une par ligne, ligne vide',
  '                   pour finir)          RM  registres MMX',
  ' DI [vec [n]]      vecteurs (IDT)       DM  blocs de m'#130'moire du programme',
  ' Z adr [val]       double mot '#133' z'#130'ro (ou '#133' val)',
  ' . (EIP)  @ (redessiner)  \ ('#130'cran du programme)  H [cmd] aide  Q quitter',
  '',
  'Plusieurs commandes sur une ligne : s'#130'par'#130'es par ; .',
  'Voir ^Expressions^, ^Points d''arr'#136't^, ^Ex'#130'cution^.',
  '@Expressions',
  'Expressions',
  '',
  'Nombres dans la base courante (N, 16 au d'#130'part) ; 0x1F hexad'#130'cimal, 0n31',
  'd'#130'cimal, 0o37 octal, 0y11111 binaire, 1Fh, $1F ; ''A'' un caract'#138're.',
  'Registres : EAX..EDI, ESP, EBP, EIP, EFL, AX..DI, AL..DH, CS DS ES FS.',
  'Symboles : CARRE, Main, DOSCALLS.DosWrite (voir ^Symboles^) ; . = EIP.',
  'Lignes : .43 = d'#130'but de la ligne 43 du source (carte -GD) : BP .43, G .43.',
  'Op'#130'rateurs : + - * / % (reste) & | ^ ~ (non), parenth'#138'ses.',
  'M'#130'moire : BY x (octet), WO x (mot), DW x ou [x] (double mot).',
  '',
  'Comparaisons : == != < > <= >= (1 si vrai, 0 sinon).',
  'Exemples :  ? EAX+4      DD ESP L 8      BP CARRE ?DW(ESP+4)==3',
  '@Symboles',
  'Symboles',
  '',
  'Zero CodeView lit les noms : des importations du programme (DOSCALLS.DosWrite',
  'et la case de l''IAT), des exportations des DLL appel'#130'es, et de la carte',
  '.MAP '#130'crite par OS2PC -GD a c'#244't'#130' du programme : les proc'#130'dures et',
  'fonctions, Main (corps du programme), les routines du runtime. Sans carte,',
  'le message CV0101 le rappelle.',
  '',
  'OS2PC -GD '#130'crit aussi les lignes du source (LINE n adresse) : le mode',
  'Source surligne la ligne d''EIP, T, P, F8 et F10 avancent d''une ligne, F7',
  'va '#133' la ligne du curseur et BP .43 arr'#136'te '#133' la ligne 43 ; le mode Mixte',
  'met les lignes dans le d'#130'sassemblage. Sans elles, la proc'#130'dure est',
  'situ'#130'e sur son en-t'#136'te. OS2PC ne donne pas le nom des variables : la',
  'fen'#136'tre Locale montre le cadre (param'#138'tres et locales sans leur nom).',
  'X [motif] liste les symboles (X CAR*), XO charge une autre carte.',
  '@Points d''arr'#136't',
  'Points d''arr'#136't',
  '',
  'F9 ou un double clic pose ou retire un point d''arr'#136't sur l''instruction',
  '(ou la proc'#130'dure, en mode Source). BP adresse [nombre] [?expression] :',
  'nombre = passages avant l''arr'#136't, ?expression = arr'#136't si elle est non',
  'nulle. Surveille, Fixe le point d''arr'#136't propose aussi : arr'#136't si',
  'l''expression a chang'#130', et arr'#136't quand une expression est vraie ou',
  'change n''importe o'#151' (le programme est alors ex'#130'cut'#130' pas '#133' pas : lent).',
  'BL liste, BC retire, BD d'#130'sactive, BE active (n ou * pour tous).',
  '',
  'Un point d''arr'#136't est une instruction INT 3 (CCh) '#130'crite dans le code du',
  'programme ; dans une DLL partag'#130'e (code commun '#133' tous les processus), il',
  'passe par les registres DR0 '#133' DR3 du processeur (KrnTaskCtl 73) : quatre',
  'au plus, celui de F7 et F10 compris.',
  '@Ex'#130'cution',
  'Ex'#130'cution du programme',
  '',
  'Le programme est lanc'#130' par DosExecPgm (EXEC_TRACE) et s''arr'#136'te '#133' son',
  'point d''entr'#130'e. F5 (G) ex'#130'cute jusqu'''#133' un point d''arr'#136't, une exception',
  'ou la fin ; F8 (T) trace une ligne en mode Source (carte -GD), sinon une',
  'instruction ; F10 (P) aussi mais ex'#130'cute les CALL, INT, LOOP et REP d''un',
  'coup ; F7 va au curseur ; PR va au retour.',
  'Ctrl+Alt ('#144'chap dans une fen'#136'tre OS/2) arr'#136'te le programme qui s''ex'#130'cute.',
  'Une exception (division, page, protection...) arr'#136'te le programme sur',
  'l''instruction fautive : corrigez la cause (R, E, EIP) et G, T ou P la',
  'reprend (KrnTaskCtl 74) ; sans correction, le programme re'#135'oit',
  'l''exception (son gestionnaire ou SYS3175).',
  '',
  'Anime trace sans arr'#136't (Options, Vitesse de tra'#135'age) ; L relance.',
  'Historique : Ex'#130'cute, Active l''historique ; Rejouer relance et refait les',
  'commandes not'#130'es, R'#130'tablir les refait sauf la derni'#138're.',
  '@8087',
  'Fen'#136'tre 8087',
  '',
  'L'''#130'tat du coprocesseur du programme arr'#136't'#130' : l''image FNSAVE que le',
  'noyau range '#133' chaque changement de t'#131'che (KrnTaskCtl 71). Commande :',
  'mot de commande (arrondi, pr'#130'cision, exceptions masqu'#130'es), '#130'tat (codes',
  'de condition, sommet de pile TOP, exceptions), '#130'tiquettes, adresse de la',
  'derni'#138're instruction, puis ST(0) '#133' ST(7) : '#130'tiquette (valide, z'#130'ro,',
  'sp'#130'cial, vide), exposant, mantisse et valeur. Commande 7 ; RM montre les',
  'registres MMX (MM0 '#133' MM7 : les 64 bits bas des registres physiques).',
  '@Messages',
  'Messages',
  '',
  ' CV0101  pas d''informations symboliques (carte .MAP absente : OS2PC -GD)',
  ' CV0102  aucun programme charg'#130' (commande L)',
  ' CV0103  pas de fichier source pour ce programme',
  ' CV1001  impossible de lancer le programme (erreur de DosExecPgm)',
  ' CV1002  le programme s''est termin'#130' avant son point d''entr'#130'e',
  ' CV1003  le programme ne s''arr'#136'te pas '#133' son point d''entr'#130'e',
  ' CV1010  commande inconnue           CV1011  erreur dans l''expression',
  ' CV1012  adresse illisible           CV1013  le programme n''est pas arr'#136't'#130,
  ' CV1014  trop de points d''arr'#136't      CV1015  erreur d''assemblage (A)',
  ' CV1016  plus de 4 points d''arr'#136't dans les DLL (registres DR0 '#133' DR3)',
  ' CV1020  exception du programme      CV1021  programme termin'#130,
  ' CV1023  pas par ligne arr'#136't'#130' apr'#138's 100000 instructions',
  ' CV0104  DX : pas de m'#130'moire EMS/XMS (mod'#138'le plat ; D adresse et DM)',
  ' CV0105  /43, /50 : l'''#130'cran texte d''OS2-Zero a 25 lignes (VIO, PMVIOP)',
  '@Fen'#136'tre OS/2',
  'Plein '#130'cran et fen'#136'tre OS/2',
  '',
  'Zero CodeView marche dans une session plein '#130'cran comme dans une fen'#136'tre',
  'OS/2. Dans une fen'#136'tre, les touches sont lues dans la console de PMVIOP',
  '(Ctrl, Maj et Alt avec les touches de fonction), la souris aussi. F10 et',
  'Alt seul vont '#133' Zero CodeView comme en plein '#130'cran (PMVIOP) ; le menu',
  'de la fen'#136'tre s''ouvre '#133' la souris ou par Alt+Espace. Maj+Inser et',
  'Ctrl+Inser sont pris par la fen'#136'tre (Edition, Coller et Copier font la',
  'm'#136'me chose).',
  '@Syntaxe',
  'Syntaxe',
  '',
  ' CV [options] [programme [arguments]]',
  '',
  ' /43, /50   lignes demand'#130'es (si la session le permet)',
  ' /B         noir et blanc            /M   sans souris',
  ' /S         '#130'change d'''#130'cran (d'#130'faut)  /F   sans '#130'change d'''#130'cran',
  ' /C"cmds"   commandes au d'#130'marrage (s'#130'par'#130'es par ;)',
  ' /ASCII128  cadres en - | +          /TEST  essais automatiques (COM1)',
  '',
  'Exemple : CV /C"BP CARRE;G" C:\CV\CVDEMO.EXE',
  '@Index',
  'Index');

Var
  HlpTopic : String;
  HlpLink : LongInt;
  HlpBack : Array[0..15] Of String[40];
  HlpBackN : LongInt;

Function HelpFind(Name : String) : LongInt;
Var I : LongInt;
Begin
  HelpFind := -1;
  For I := 1 To NHelp Do
    If (HelpL[I] <> '') And (HelpL[I][1] = '@') And (UpStr(Copy(HelpL[I], 2, 78)) = UpStr(Name)) Then
    Begin
      HelpFind := I;
      Exit;
    End;
End;

{ lignes de la rubrique : HelpL[A..B] }
Procedure HelpRange(Var A, B : LongInt);
Var K : LongInt;
Begin
  K := HelpFind(HlpTopic);
  If K < 0 Then
  Begin
    HlpTopic := 'Sommaire';
    K := HelpFind(HlpTopic);
  End;
  A := K + 1; B := A;
  While (B < NHelp) And Not ((HelpL[B + 1] <> '') And (HelpL[B + 1][1] = '@')) Do Inc(B);
  If (B = NHelp) And (HelpL[B] <> '') And (HelpL[B][1] = '@') Then B := B - 1;
End;

Var
  HxTxt : Array[0..79] Of String[78];
  HxN : LongInt;

{ texte de la rubrique (l'index est fabrique) }
Procedure HelpBuild;
Var A, B, I : LongInt; S : String;
Begin
  HxN := 0;
  If UpStr(HlpTopic) = 'INDEX' Then
  Begin
    HxTxt[0] := 'Index'; HxTxt[1] := '';
    HxN := 2;
    S := '';
    For I := 1 To NHelp Do
      If (HelpL[I] <> '') And (HelpL[I][1] = '@') And (HxN < 79) Then
      Begin
        If Length(S) + Length(HelpL[I]) + 3 > 72 Then
        Begin
          HxTxt[HxN] := S; Inc(HxN); S := '';
        End;
        S := S + '  ^' + Copy(HelpL[I], 2, 78) + '^';
      End;
    If S <> '' Then Begin HxTxt[HxN] := S; Inc(HxN); End;
    Exit;
  End;
  HelpRange(A, B);
  For I := A To B Do
    If HxN < 80 Then
    Begin
      HxTxt[HxN] := HelpL[I];
      Inc(HxN);
    End;
End;

{ liens de la rubrique : numero -> ligne, colonne, texte }
Function HelpLinkAt(N : LongInt; Var L, C : LongInt; Var Nm : String) : Boolean;
Var I, J, K, P : LongInt; S : String;
Begin
  HelpLinkAt := False;
  K := 0;
  For I := 0 To HxN - 1 Do
  Begin
    S := HxTxt[I];
    J := 1;
    While J <= Length(S) Do
    Begin
      If S[J] = '^' Then
      Begin
        P := J + 1;
        While (P <= Length(S)) And (S[P] <> '^') Do Inc(P);
        If K = N Then
        Begin
          L := I; C := J; Nm := Copy(S, J + 1, P - J - 1);
          HelpLinkAt := True;
          Exit;
        End;
        Inc(K);
        J := P + 1;
      End
      Else Inc(J);
    End;
  End;
End;

Function HelpLinkCount : LongInt;
Var N, L, C : LongInt; S : String;
Begin
  N := 0;
  While HelpLinkAt(N, L, C, S) Do Inc(N);
  HelpLinkCount := N;
End;

Procedure HelpGo(Name : String);
Begin
  If HelpFind(Name) < 0 Then Exit;
  If HlpBackN < 16 Then
  Begin
    HlpBack[HlpBackN] := HlpTopic;
    Inc(HlpBackN);
  End;
  HlpTopic := Name; HlpTop := 0; HlpLink := 0;
End;

{ dessin d'une ligne d'aide (liens entre fleches) dans X1..X2 }
Procedure HelpDrawLine(X1, X2, Y : LongInt; S : String; A, AL, AS : Byte; Sel : LongInt; Var LinkNo : LongInt);
Var J, X : LongInt; InL : Boolean; B : Byte;
Begin
  FillR(X1, Y, X2, Y, ' ', A);
  X := X1; InL := False;
  For J := 1 To Length(S) Do
  Begin
    If S[J] = '^' Then
    Begin
      If Not InL Then
      Begin
        If LinkNo = Sel Then B := AS Else B := AL;
        If X <= X2 Then PutC(X, Y, #17, B);
        Inc(X);
        InL := True;
      End
      Else
      Begin
        If LinkNo = Sel Then B := AS Else B := AL;
        If X <= X2 Then PutC(X, Y, #16, B);
        Inc(X);
        InL := False;
        Inc(LinkNo);
      End;
      Continue;
    End;
    If InL Then
    Begin
      If LinkNo = Sel Then B := AS Else B := AL;
    End
    Else B := A;
    If X <= X2 Then PutC(X, Y, S[J], B);
    Inc(X);
  End;
End;

Procedure DrawHelpIn(X1, Y1, X2, Rows : LongInt; A, AL, AS : Byte);
Var Y, N, L, C : LongInt; S : String;
Begin
  HelpBuild;
  If HlpTop > HxN - 1 Then HlpTop := MaxL(0, HxN - 1);
  { le lien choisi doit etre visible }
  If HelpLinkAt(HlpLink, L, C, S) Then
  Begin
    If L < HlpTop Then HlpTop := L;
    If L >= HlpTop + Rows Then HlpTop := L - Rows + 1;
  End;
  N := 0;
  For Y := 0 To HlpTop - 1 Do
  Begin
    C := 1;
    S := HxTxt[Y];
    For L := 1 To Length(S) Do If S[L] = '^' Then Inc(C);
    N := N + (C - 1) Div 2;
  End;
  For Y := 0 To Rows - 1 Do
    If HlpTop + Y < HxN Then HelpDrawLine(X1, X2, Y1 + Y, HxTxt[HlpTop + Y], A, AL, AS, HlpLink, N)
    Else FillR(X1, Y1 + Y, X2, Y1 + Y, ' ', A);
End;

{ touche dans l'aide ; True si traitee }
Function HelpKey(K, Rows : LongInt) : Boolean;
Var L, C, N : LongInt; S : String;
Begin
  HelpKey := True;
  N := HelpLinkCount;
  If K = kTab Then Begin If N > 0 Then HlpLink := (HlpLink + 1) Mod N; End
  Else If K = kShTab Then Begin If N > 0 Then HlpLink := (HlpLink + N - 1) Mod N; End
  Else If K = kEnter Then
  Begin
    If HelpLinkAt(HlpLink, L, C, S) Then HelpGo(S);
  End
  Else If K = kBack Then
  Begin
    If HlpBackN > 0 Then
    Begin
      Dec(HlpBackN);
      HlpTopic := HlpBack[HlpBackN]; HlpTop := 0; HlpLink := 0;
    End;
  End
  Else If K = kUp Then HlpTop := MaxL(0, HlpTop - 1)
  Else If K = kDown Then HlpTop := HlpTop + 1
  Else If K = kPgUp Then HlpTop := MaxL(0, HlpTop - Rows)
  Else If K = kPgDn Then HlpTop := HlpTop + Rows
  Else If K = kHome Then HlpTop := 0
  Else HelpKey := False;
  If (K = kUp) Or (K = kDown) Or (K = kPgUp) Or (K = kPgDn) Or (K = kHome) Then
  Begin
    { le lien choisi suit le defilement }
    HelpBuild;
    For L := 0 To N - 1 Do
      If HelpLinkAt(L, C, N, S) And (C >= HlpTop) Then
      Begin
        HlpLink := L;
        Break;
      End;
  End;
End;

{ clic dans l'aide (ligne Row de l'affichage, colonne Col) }
Procedure HelpClick(Row, Col : LongInt; Dbl : Boolean);
Var N, L, C, X : LongInt; S : String;
Begin
  N := 0;
  While HelpLinkAt(N, L, C, S) Do
  Begin
    If L = HlpTop + Row Then
    Begin
      { position a l'ecran : les ^ deviennent des fleches (meme largeur) }
      X := C - 1;
      If (Col >= X) And (Col <= X + Length(S) + 1) Then
      Begin
        HlpLink := N;
        If Dbl Or True Then HelpGo(S);
        Exit;
      End;
    End;
    Inc(N);
  End;
End;

{ aide dans une boite (F1 dans un dialogue, Aide d'un menu) }
Procedure HelpModal(Topic : String);
Var X1, Y1, X2, Y2, Rows : LongInt; Done, Was : Boolean;
Begin
  If TestMode Then Exit;
  If Topic = '' Then Topic := 'Sommaire';
  HlpTopic := Topic; HlpTop := 0; HlpLink := 0; HlpBackN := 0;
  X1 := 0; Y1 := 1; X2 := ScrW - 1; Y2 := ScrH - 2;
  Rows := Y2 - Y1 - 1;
  Was := InDialog;
  InDialog := True;
  PushScr;
  Done := False;
  Repeat
    TopScr;
    FillR(X1, Y1, X2, Y2, ' ', $17);
    Frame(X1, Y1, X2, Y2, $1F);
    PutS(X1 + 2, Y1, ' ' + T('Aide : ', 'Help: ') + HlpTopic + ' ', $1F);
    PutS(X2 - 12, Y2, T(' '#144'chap : fin ', ' Esc: close '), $1F);
    DrawHelpIn(X1 + 1, Y1 + 1, X2 - 1, Rows, $17, $1F, $70);
    DrawStatus;
    CurKind := 0;
    WaitEvent;
    If EvType = 1 Then
    Begin
      If EvKey = kEsc Then Done := True
      Else Dummy := Ord(HelpKey(EvKey, Rows));
    End
    Else If EvType = 2 Then
    Begin
      If (EvMk = 1) Or (EvMk = 6) Then
      Begin
        If (EvMx < X1) Or (EvMx > X2) Or (EvMy < Y1) Or (EvMy > Y2) Then Done := True
        Else If (EvMy > Y1) And (EvMy < Y2) Then HelpClick(EvMy - Y1 - 1, EvMx - X1 - 1, EvMk = 6);
      End
      Else If EvMk = 4 Then HlpTop := MaxL(0, HlpTop - 3)
      Else If EvMk = 5 Then HlpTop := HlpTop + 3;
    End;
  Until Done;
  PopScr;
  InDialog := Was;
  CurKind := 1;
End;

Procedure DrawHelpWin;
Begin
  If HlpTopic = '' Then HlpTopic := 'Sommaire';
  DrawHelpIn(WX0[wHlp], WTop[wHlp] + 1, WX1[wHlp] - 1, WRows[wHlp], $17, $1F, $70);
  DrawScroll(wHlp, HlpTop * 1000 Div MaxL(1, HxN));
  If Act = wHlp Then Begin CurX := WX0[wHlp]; CurY := WTop[wHlp] + 1; End;
End;


{ ==================================================================== }
{ Dessin de l'ecran                                                    }
{ ==================================================================== }

Procedure DrawAll;
Var K : LongInt;
Begin
  Layout;
  FillR(0, 1, ScrW - 1, ScrH - 2, ' ', $17);
  DrawMenuBar(-1);
  CurKind := 1;
  CurX := 0; CurY := ScrH - 1;
  For K := 0 To NWin - 1 Do
  Begin
    If Not Visible(K) And Not (WOpen[K] And (WRows[K] = 0) And (MaxWin < 0)) Then Continue;
    If (MaxWin >= 0) And (K <> MaxWin) Then Continue;
    DrawTitle(K);
    If WRows[K] <= 0 Then Continue;
    Case K Of
      wSrc : DrawSource;
      wMem : DrawMemory;
      wReg : DrawRegs;
      w87 : Draw8087;
      wLoc : DrawLocals;
      wWat : DrawWatch;
      wCmd : DrawCommand;
      wHlp : DrawHelpWin;
    End;
  End;
  If SizeMode Then
    StatusMsg := T('Taille : Haut et Bas changent la hauteur ; Entr'#130'e ou '#144'chap pour finir.',
                   'Size: Up and Down change the height; Enter or Esc when done.');
  DrawStatus;
  If SizeMode Then StatusMsg := '';
  If (Act < 0) Or Not WOpen[Act] Then CurKind := 0;
End;

Procedure Refresh;
Begin
  DrawAll;
  Flush;
End;

{ ==================================================================== }
{ Execution du programme                                               }
{ ==================================================================== }

Var
  Swapped, UserBroke : Boolean;
  UNext, DNext : LongInt;
  BpHit : LongInt;

Function NeedStopped : Boolean;
Begin
  NeedStopped := DState = 2;
  If DState = 2 Then Exit;
  If (DState = 0) Then CmdOut('CV0102 ' + T('Erreur : aucun programme charg'#130' (commande L).', 'Error: no program loaded (L command).'))
  Else If DState = 3 Then CmdOut('CV1021 ' + T('Le programme est termin'#130' : L ou Ex'#130'cute, Red'#130'marre le relance.',
                                               'The program has terminated: L or Run, Restart restarts it.'))
  Else CmdOut('CV1013 ' + T('Erreur : le programme n''est pas arr'#136't'#130'.', 'Error: the program is not stopped.'));
End;

{ Ctrl+Alt (plein ecran) ou Echap (fenetre OS/2) pendant l'execution }
Function UserBreak : Boolean;
Var KB : Array[0..15] Of Byte;
Begin
  UserBreak := False;
  If TestMode Then Exit;
  If Hcon = 0 Then
  Begin
    If IsForeground And ((KKbdCtl(0, 0) And $0C) = $0C) Then UserBreak := True;
  End
  Else If ConKbd <> 0 Then
  Begin
    FillChar(KB, SizeOf(KB), 0);
    If WinConsoleReadKeyEvent(Hcon, LongInt(@KB), 0) = 0 Then
      If ((KB[2] And $40) <> 0) And ((KB[0] = 27) Or (((KB[4] Or (KB[5] Shl 8)) And $0C) = $0C)) Then UserBreak := True;
  End;
End;

{ attendre que le programme s'arrete ou se termine }
Procedure WaitRun;
Var S, Ev, T0 : LongInt;
Begin
  T0 := KTicks;
  UserBroke := False;
  While DState = 1 Do
  Begin
    S := PollState(Ev);
    If S = 1 Then
    Begin
      UserBroke := Pausing;
      Pausing := False;
      GetState(Ev);
      Break;
    End;
    If S = 2 Then
    Begin
      Pausing := False;
      Terminated(Ev);
      Break;
    End;
    If Not Pausing Then
    Begin
      If UserBreak Then Pause
      Else If TestMode And (KTicks - T0 > 20000) Then Pause;
    End;
    Dummy := DosSleep(1);
  End;
End;

Procedure PrepRun(Swap : Boolean);
Begin
  SnapRegs;
  Swapped := False;
  If Swap And OptSwap And Not TestMode Then
  Begin
    ShowUserScreen;
    Swapped := True;
  End;
End;

{ apres un arret : ecran, message, fenetre Source }
Procedure AfterRun;
Var K : LongInt; S : String;
Begin
  If Swapped Then SaveUserScreen;
  Swapped := False;
  Invalidate;
  If DState = 3 Then
  Begin
    CmdOut('CV1021 ' + T('Le programme s''est termin'#130' (code ', 'Program terminated (code ') + IStr(ExitCode) + ').');
    Exit;
  End;
  If DState <> 2 Then Exit;
  If UserBroke Then
    CmdOut(T('Arr'#136't demand'#130' par l''utilisateur ', 'Stopped by the user ') + T(#133' ', 'at ') + AddrStr(Regs[rEIP]) + ' ' + SymNear(Regs[rEIP], $100000))
  Else If LastEv = 3 Then
  Begin
    K := BpIndex(Regs[rEIP]);
    If K >= 0 Then S := T('Point d''arr'#136't ', 'Breakpoint ') + IStr(K) Else S := T('INT 3 du programme', 'Program INT 3');
    CmdOut(S + ' : ' + AddrStr(Regs[rEIP]) + ' ' + SymNear(Regs[rEIP], $100000));
  End
  Else If (LastEv <> 1) And (LastEv <> 256) Then
  Begin
    CmdOut('CV1020 ' + EventName(LastEv) + T(' '#133' ', ' at ') + AddrStr(Regs[rEIP]) + ' ' + SymNear(Regs[rEIP], $100000));
    If LastEv = 14 Then CmdOut('        CR2 = ' + Hex8(Regs[15]));
    { demande 148 : le programme reste arrete sur l'instruction fautive }
    ExcPend := True; ExcFixed := False;
    CmdOut('  ' + T('Corriger (R, E, EIP) puis G, T ou P : l''instruction est reprise ;',
                    'Fix it (R, E, EIP) then G, T or P: the instruction is resumed;'));
    CmdOut('  ' + T('sans correction, le programme re'#135'oit l''exception (SYS3175).',
                    'without a fix, the program gets the exception (SYS3175).'));
  End;
  UNext := Regs[rEIP];
  CodeShow(Regs[rEIP]);
End;

{ point d'arret atteint : faut-il s'arreter (condition, passages) ? }
Function BpShouldStop : Boolean;
Var K, V : LongInt; R : Boolean;
Begin
  BpShouldStop := True;
  K := BpIndex(Regs[rEIP]);
  If K < 0 Then Exit;
  R := True;
  Case BpKind[K] Of
    1 :
      If Eval(BpCond[K], V) Then
      Begin
        If V = 0 Then R := False;
      End;
    2 :
      If Eval(BpCond[K], V) Then
      Begin
        If V = BpOld[K] Then R := False;
        BpOld[K] := V;
      End;
  End;
  If R And (BpPass[K] > 0) Then
  Begin
    Dec(BpPass[K]);
    R := False;
  End;
  BpShouldStop := R;
End;

Function HaveGlobalBp : Boolean;
Var I : LongInt;
Begin
  HaveGlobalBp := False;
  For I := 0 To BpN - 1 Do If BpEn[I] And (BpA[I] = -1) Then HaveGlobalBp := True;
End;

{ une expression globale (genre 3 et 4) a-t-elle declenche ? }
Function GlobalHit : Boolean;
Var I, V : LongInt;
Begin
  GlobalHit := False;
  For I := 0 To BpN - 1 Do
    If BpEn[I] And (BpA[I] = -1) And Eval(BpCond[I], V) Then
    Begin
      If (BpKind[I] = 3) And (V <> 0) Then
      Begin
        BpHit := I;
        GlobalHit := True;
      End
      Else If (BpKind[I] = 4) And (V <> BpOld[I]) Then
      Begin
        BpOld[I] := V;
        BpHit := I;
        GlobalHit := True;
      End;
    End;
End;

{ un pas (trace) ; rend False si le programme n'est plus arrete }
Function RawStep : Boolean;
Begin
  RawStep := False;
  If Not Resume(True) Then Exit;
  WaitRun;
  RawStep := DState = 2;
End;

{ execution jusqu'a un point d'arret (Target : point d'arret temporaire) }
Procedure DoGo(Target : LongInt; Swap : Boolean);
Var N : LongInt; Stop : Boolean;
Begin
  If Not NeedStopped Then Exit;
  PrepRun(Swap);
  If HaveGlobalBp Then
  Begin
    { expression globale : pas a pas (lent) }
    N := 0;
    StatusMsg := T('Ex'#130'cution pas '#133' pas (point d''arr'#136't sur expression)... Ctrl+Alt : arr'#136't',
                   'Single-stepping (expression breakpoint)... Ctrl+Alt: stop');
    If Not TestMode Then
    Begin
      DrawStatus;
      Flush;
    End;
    Repeat
      If Not RawStep Then Break;
      If (LastEv <> 1) Then Break;
      BpHit := -1;
      If GlobalHit Then
      Begin
        CmdOut(T('Point d''arr'#136't ', 'Breakpoint ') + IStr(BpHit) + ' : ' + BpCond[BpHit]);
        Break;
      End;
      If BpActive(Regs[rEIP]) And BpShouldStop Then
      Begin
        LastEv := 3;
        Break;
      End;
      If (Target <> -1) And (Regs[rEIP] = Target) Then Break;
      Inc(N);
      If TestMode And (N > 5000) Then Break;
      If (N And 63) = 0 Then
        If UserBreak Then
        Begin
          UserBroke := True;
          Break;
        End;
    Until False;
    StatusMsg := '';
    AfterRun;
    Exit;
  End;
  Repeat
    TmpBp := Target;
    If Not Resume(False) Then Break;
    WaitRun;
    Stop := True;
    If (DState = 2) And (LastEv = 3) And Not UserBroke Then Stop := BpShouldStop;
  Until Stop;
  AfterRun;
End;

{ execution jusqu'a Target ou un point d'arret, sans AfterRun (pas a pas
  par ligne) }
Procedure GoRaw(Target : LongInt);
Var Stop : Boolean;
Begin
  Repeat
    TmpBp := Target;
    If Not Resume(False) Then Break;
    WaitRun;
    Stop := True;
    If (DState = 2) And (LastEv = 3) And Not UserBroke Then Stop := BpShouldStop;
  Until Stop;
End;

{ demande 148 : la cible T d'un appel est-elle du code du programme qui a
  des lignes dans la carte (procedure de l'utilisateur) ? }
Function UserCode(T : LongInt) : Boolean;
Var Lo, Hi, M, K : LongInt;
Begin
  UserCode := False;
  If Not LiOk Or (LiN = 0) Then Exit;
  If LiIndex(T) >= 0 Then
  Begin
    UserCode := True;
    Exit;
  End;
  { premiere ligne a partir de T : dans la procedure qui commence en T ? }
  Lo := 0; Hi := LiN;
  While Lo < Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If LiA^[M] < T Then Lo := M + 1 Else Hi := M;
  End;
  If Lo >= LiN Then Exit;
  K := SymNearK(LiA^[Lo], $100000);
  UserCode := (K >= 0) And (SymA[K] = T);
End;

{ une instruction (Into : entre dans les appels du programme) ; rend
  False si le pas s'est arrete pour une autre raison (point d'arret,
  exception, fin, Ctrl+Alt) }
Function LineSub(Into : Boolean) : Boolean;
Var A, N, Op, I, Tg : LongInt; Over : Boolean;
Begin
  LineSub := False;
  A := Regs[rEIP];
  Over := False; N := 1;
  If CodeAt(A) Then
  Begin
    N := Disasm(A);
    I := 0;
    While (I < N - 1) And (DBuf[I] In [$66, $67, $F0, $2E, $36, $3E, $26, $64, $65]) Do Inc(I);
    Op := DBuf[I];
    If DIsCall Then
    Begin
      Over := True;
      { T, F8 : entrer dans un appel direct d'une procedure du programme ;
        les appels du runtime et des DLL sont executes d'un coup }
      If Into And (Op = $E8) Then
      Begin
        Tg := A + N + (DBuf[I + 1] Or (DBuf[I + 2] Shl 8) Or (DBuf[I + 3] Shl 16) Or (DBuf[I + 4] Shl 24));
        If UserCode(Tg) Then Over := False;
      End;
    End
    Else If (Op = $CD) Or (Op = $CE) Then Over := True
    Else If (Op >= $E0) And (Op <= $E2) Then Over := True
    Else If ((Op = $F2) Or (Op = $F3)) And (N > I + 1) Then Over := True;
  End;
  If Over Then GoRaw(A + N)
  Else
  Begin
    If Not Resume(True) Then Exit;
    WaitRun;
  End;
  LineSub := (DState = 2) And (LastEv = 1) And Not UserBroke;
End;

{ demande 148 : pas a pas par ligne du source (mode Source, carte -GD) :
  les instructions s'enchainent jusqu'au debut d'une autre ligne, ou au
  retour au debut de la meme ligne (boucle) ; P et F10 executent les
  appels d'un coup, T et F8 entrent dans les procedures du programme }
Procedure DoLineStep(Into : Boolean);
Var StartL, StartLA, SeenA, K, N : LongInt; Done : Boolean;
Begin
  PrepRun(False);
  K := LiIndex(Regs[rEIP]);
  StartL := LineOfAddr(Regs[rEIP]);
  If K >= 0 Then StartLA := LiA^[K] Else StartLA := -1;
  N := 0; SeenA := -1;
  StatusMsg := T('Pas '#133' pas par ligne... Ctrl+Alt : arr'#136't', 'Stepping by line... Ctrl+Alt: stop');
  Repeat
    If Not LineSub(Into) Then Break;
    Inc(N);
    Done := False;
    If LiStart(Regs[rEIP]) Then
    Begin
      K := LiIndex(Regs[rEIP]);
      If (LiL^[K] <> StartL) Or (Regs[rEIP] = StartLA) Or (Regs[rEIP] = SeenA) Then Done := True
      Else If SeenA = -1 Then SeenA := Regs[rEIP];   { autre morceau de la ligne : boucle au retour }
    End;
    If Done Then Break;
    If N >= 100000 Then
    Begin
      CmdOut('CV1023 ' + T('Avertissement : pas arr'#136't'#130' apr'#138's 100000 instructions.',
                           'Warning: step stopped after 100000 instructions.'));
      Break;
    End;
    If (N And 255) = 0 Then
      If UserBreak Then
      Begin
        UserBroke := True;
        Break;
      End;
  Until False;
  StatusMsg := '';
  AfterRun;
End;

{ un pas : Into (trace) entre dans les appels ; sinon CALL, INT, LOOP et
  REP sont executes d'un coup (point d'arret temporaire apres) ; en mode
  Source avec les lignes de la carte (-GD), le pas est d'une ligne }
Procedure DoStep(Into : Boolean);
Var A, N, Op, I : LongInt; Over : Boolean;
Begin
  If Not NeedStopped Then Exit;
  If (EffMode = 0) And LiOk And (LineOfAddr(Regs[rEIP]) >= 0) Then
  Begin
    DoLineStep(Into);
    Exit;
  End;
  A := Regs[rEIP];
  Over := False; N := 1;
  If CodeAt(A) Then
  Begin
    N := Disasm(A);
    If Not Into Then
    Begin
      I := 0;
      While (I < N - 1) And (DBuf[I] In [$66, $67, $F0, $2E, $36, $3E, $26, $64, $65]) Do Inc(I);
      Op := DBuf[I];
      If DIsCall Then Over := True
      Else If (Op = $CD) Or (Op = $CE) Then Over := True
      Else If (Op >= $E0) And (Op <= $E2) Then Over := True
      Else If ((Op = $F2) Or (Op = $F3)) And (N > I + 1) Then Over := True;
    End;
  End;
  If Over Then
  Begin
    DoGo(A + N, DIsCall);
    Exit;
  End;
  PrepRun(False);
  If RawStep Then ;
  AfterRun;
End;

{ retour de la procedure courante (PR) }
Procedure DoReturn;
Var K, R : LongInt;
Begin
  If Not NeedStopped Then Exit;
  K := SymNearK(Regs[rEIP], $100000);
  If (K >= 0) And (Regs[rEIP] = SymA[K]) Then R := PrL(Regs[rESP])
  Else If (K >= 0) And (Regs[rEIP] = SymA[K] + 1) And (PrB(SymA[K]) = $55) Then R := PrL(Regs[rESP] + 4)
  Else If (PrB(Regs[rEIP]) = $C3) Or (PrB(Regs[rEIP]) = $C2) Then
  Begin
    DoStep(True);
    Exit;
  End
  Else R := PrL(Regs[rEBP] + 4);
  If R = -1 Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : adresse de retour illisible.', 'Error: return address unreadable.'));
    Exit;
  End;
  DoGo(R, True);
End;

{ animation : trace sans arret, a la vitesse choisie }
Procedure DoAnimate;
Var Dl, N : LongInt;
Begin
  If Not NeedStopped Then Exit;
  Case TraceSpeed Of
    0 : Dl := 500;
    1 : Dl := 150;
  Else Dl := 10;
  End;
  N := 0;
  StatusMsg := T('Animation... une touche l''arr'#136'te', 'Animating... press a key to stop');
  Repeat
    DoStep(True);
    Inc(N);
    If DState <> 2 Then Break;
    If (LastEv <> 1) Or BpActive(Regs[rEIP]) Then Break;
    If TestMode Then
    Begin
      If N >= 5 Then Break;
    End
    Else
    Begin
      Refresh;
      Dummy := DosSleep(Dl);
      If PeekEvent And ((EvType = 1) Or (EvMk = 1)) Then Break;
    End;
  Until False;
  StatusMsg := '';
End;

{ ==================================================================== }
{ Points d'arret                                                       }
{ ==================================================================== }

Function AddBp(A, Kind, Pass : LongInt; Cond : String) : LongInt;
Var K, V : LongInt;
Begin
  AddBp := -1;
  If (A <> -1) And (BpIndex(A) >= 0) Then
  Begin
    K := BpIndex(A);
    BpKind[K] := Kind; BpPass[K] := Pass; BpCond[K] := Cond; BpEn[K] := True;
    AddBp := K;
    Exit;
  End;
  If BpN >= BpMax Then
  Begin
    CmdOut('CV1014 ' + T('Erreur : trop de points d''arr'#136't.', 'Error: too many breakpoints.'));
    Exit;
  End;
  { demande 148 : dans une DLL partagee, point d'arret materiel (DR0 a
    DR3) : quatre au plus }
  If (A <> -1) And (DState = 2) And Not InImage(A) Then
  Begin
    V := 0;
    For K := 0 To BpN - 1 Do If (BpA[K] <> -1) And Not InImage(BpA[K]) Then Inc(V);
    If V >= HwMax Then
    Begin
      CmdOut('CV1016 ' + T('Erreur : 4 points d''arr'#136't au plus dans les DLL (registres DR0 '#133' DR3).',
                           'Error: at most 4 breakpoints in DLLs (registers DR0 to DR3).'));
      Exit;
    End;
  End;
  If (A <> -1) And (DState = 2) And Not PrOk(A) Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : adresse illisible ', 'Error: unreadable address ') + Hex8(A));
    Exit;
  End;
  K := BpN;
  BpA[K] := A; BpKind[K] := Kind; BpPass[K] := Pass; BpCond[K] := Cond; BpEn[K] := True;
  BpOld[K] := 0;
  If (Cond <> '') And (DState = 2) And Eval(Cond, V) Then BpOld[K] := V;
  Inc(BpN);
  AddBp := K;
End;

Procedure DelBp(K : LongInt);
Var I : LongInt;
Begin
  If (K < 0) Or (K >= BpN) Then Exit;
  For I := K To BpN - 2 Do
  Begin
    BpA[I] := BpA[I + 1]; BpKind[I] := BpKind[I + 1]; BpPass[I] := BpPass[I + 1];
    BpOld[I] := BpOld[I + 1]; BpEn[I] := BpEn[I + 1]; BpCond[I] := BpCond[I + 1];
    BpOrig[I] := BpOrig[I + 1];
  End;
  Dec(BpN);
End;

Procedure ToggleBp(A : LongInt);
Var K : LongInt;
Begin
  If A = -1 Then Exit;
  K := BpIndex(A);
  If K >= 0 Then DelBp(K) Else Dummy := AddBp(A, 0, 0, '');
End;

Function BpLine(K : LongInt) : String;
Var S : String;
Begin
  S := PadL(IStr(K), 2) + ' ';
  If BpEn[K] Then S := S + 'e ' Else S := S + 'd ';
  If BpA[K] = -1 Then S := S + T('(expression)  ', '(expression)  ')
  Else S := S + AddrStr(BpA[K]) + ' ' + PadR(SymNear(BpA[K], $100000), 16);
  Case BpKind[K] Of
    1 : S := S + ' ?' + BpCond[K];
    2 : S := S + T(' si change : ', ' if changed: ') + BpCond[K];
    3 : S := S + T(' quand vrai : ', ' when true: ') + BpCond[K];
    4 : S := S + T(' quand change : ', ' when changed: ') + BpCond[K];
  End;
  If BpPass[K] > 0 Then S := S + T(' (passages ', ' (pass ') + IStr(BpPass[K]) + ')';
  BpLine := S;
End;

{ adresse sous le curseur de la fenetre Source (-1) }
Function CursorAddr : LongInt;
Begin
  If EffMode = 0 Then CursorAddr := AddrOfLine(SrcCur)
  Else CursorAddr := CodeCur;
End;

{ ==================================================================== }
{ Modification de la memoire et des registres (avec Retablir)          }
{ ==================================================================== }

{ demande 148 : une correction (registre, memoire) pendant l'arret sur
  une exception : l'instruction sera reprise (KrnTaskCtl 74) au lieu de
  laisser le systeme terminer le programme }
Procedure ExcFix;
Begin
  If Not ExcPend Or ExcFixed Then Exit;
  If KDbg(74, Pid, 1, 0) = 1 Then
  Begin
    ExcFixed := True;
    CmdOut(T('Exception corrig'#130'e : l''instruction sera reprise (G, T, P).',
             'Exception fixed: the instruction will be resumed (G, T, P).'));
  End;
End;

Function PokeMem(A, N : LongInt; Var Src) : Boolean;
Begin
  PokeMem := False;
  If Not NeedStopped Then Exit;
  If N > 16 Then UndoKind := 0
  Else If ReadMem(A, N, LongInt(@UndoBuf)) = N Then
  Begin
    UndoKind := 1; UndoAddr := A; UndoLen := N;
  End;
  If WriteMem(A, N, LongInt(@Src)) <> N Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : '#130'criture impossible '#133' ', 'Error: cannot write at ') + Hex8(A));
    UndoKind := 0;
    Exit;
  End;
  { la memoire du programme a change : etat du coprocesseur inchange }
  PokeMem := True;
  ExcFix;
End;

Procedure SetReg(K, V : LongInt);
Begin
  If Not NeedStopped Then Exit;
  UndoKind := 2; UndoAddr := K;
  Move(Regs[K], UndoBuf, 4);
  Regs[K] := V;
  Dummy := KDbg(63, Pid, LongInt(@Regs), 0);
  Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
  ExcFix;
  If K = rEIP Then CodeShow(Regs[rEIP]);
End;

Procedure DoUndo;
Var V : LongInt;
Begin
  If UndoKind = 1 Then
  Begin
    If NeedStopped Then Dummy := WriteMem(UndoAddr, UndoLen, LongInt(@UndoBuf));
    CmdOut(T('R'#130'tabli : m'#130'moire ', 'Undone: memory ') + Hex8(UndoAddr));
  End
  Else If UndoKind = 2 Then
  Begin
    Move(UndoBuf, V, 4);
    If NeedStopped Then
    Begin
      Regs[UndoAddr] := V;
      Dummy := KDbg(63, Pid, LongInt(@Regs), 0);
      If UndoAddr = rEIP Then CodeShow(V);
    End;
    CmdOut(T('R'#130'tabli : ', 'Undone: ') + RName[UndoAddr] + ' = ' + Hex8(V));
  End
  Else CmdOut(T('Rien '#133' r'#130'tablir.', 'Nothing to undo.'));
  UndoKind := 0;
End;

{ ==================================================================== }
{ Programme : chargement                                               }
{ ==================================================================== }

Function LoadProgram : Boolean;
Var Src : String;
Begin
  LoadProgram := False;
  If ExePath = '' Then
  Begin
    CmdOut('CV0102 ' + T('Erreur : aucun programme (commande L nom).', 'Error: no program (L name command).'));
    Exit;
  End;
  If Not FileExists(ExePath) And FileExists(ExePath + '.EXE') Then ExePath := ExePath + '.EXE';
  If Not FileExists(ExePath) Then
  Begin
    CmdOut('CV1001 ' + T('Erreur : programme introuvable : ', 'Error: program not found: ') + ExePath);
    Exit;
  End;
  If Not StartDebug Then Exit;
  If Not MapOk Then
    CmdOut('CV0101 ' + T('Avertissement : pas d''informations symboliques pour ', 'Warning: no symbolic information for ') +
           UpStr(BaseName(ExePath)) + T(' (carte .MAP : OS2PC -GD)', ' (.MAP file: OS2PC -GD)'));
  Src := NoExt(ExePath) + '.PAS';
  If (UpStr(SrcName) <> UpStr(Src)) And FileExists(Src) Then
  Begin
    If LoadSource(Src) Then ;
  End;
  If SrcN > 0 Then MapSource
  Else If MapOk Then CmdOut('CV0103 ' + T('Avertissement : pas de fichier source ', 'Warning: no source file ') + UpStr(BaseName(Src)));
  UNext := Regs[rEIP];
  If DNext = 0 Then DNext := DataVa;
  If MemAddr = 0 Then
  Begin
    MemAddr := DataVa;
    MemCur := MemAddr;
  End;
  SnapRegs;
  HaveOld := False;
  CodeShow(Regs[rEIP]);
  Invalidate;
  LoadProgram := True;
End;

{ ==================================================================== }
{ Commandes de la fenetre Commande                                     }
{ ==================================================================== }

Var
  CS : String;   { ligne de la commande en cours }
  CP : LongInt;

Procedure ExecOne(S : String; Echo : Boolean); Forward;
Procedure DoShell; Forward;

Type
  TB256 = Array[0..255] Of Byte;

Procedure SkipSp;
Begin
  While (CP <= Length(CS)) And ((CS[CP] = ' ') Or (CS[CP] = ',')) Do Inc(CP);
End;

Function MoreArgs : Boolean;
Begin
  SkipSp;
  MoreArgs := CP <= Length(CS);
End;

{ argument suivant (les espaces dans () [] et '' sont gardes) }
Function NextArg : String;
Var S : String; D : LongInt; Q : Boolean;
Begin
  SkipSp;
  S := ''; D := 0; Q := False;
  While CP <= Length(CS) Do
  Begin
    If Q Then
    Begin
      If CS[CP] = '''' Then Q := False;
    End
    Else
    Begin
      If CS[CP] = '''' Then Q := True
      Else If (CS[CP] = '(') Or (CS[CP] = '[') Then Inc(D)
      Else If (CS[CP] = ')') Or (CS[CP] = ']') Then Dec(D)
      Else If ((CS[CP] = ' ') Or (CS[CP] = ',')) And (D <= 0) Then Break;
    End;
    S := S + CS[CP];
    Inc(CP);
  End;
  NextArg := S;
End;

Function RestArgs : String;
Begin
  SkipSp;
  RestArgs := Trim(Copy(CS, CP, 255));
End;

Function EvalArg(S : String; Var V : LongInt) : Boolean;
Begin
  EvalArg := Eval(S, V);
  If ExErr <> '' Then CmdOut('CV1011 ' + T('Erreur dans l''expression : ', 'Expression error: ') + ExErr);
End;

{ intervalle : adr [L n | adr2] ; Def/DefN si absent }
Function GetRange(Def, DefN : LongInt; AllowEnd : Boolean; Var A, N : LongInt) : Boolean;
Var S : String; E, Sv : LongInt;
Begin
  GetRange := False;
  A := Def; N := DefN;
  If Not MoreArgs Then Begin GetRange := True; Exit; End;
  S := NextArg;
  If Not EvalArg(S, A) Then Exit;
  GetRange := True;
  If Not MoreArgs Then Exit;
  Sv := CP;
  S := NextArg;
  If UpStr(S) = 'L' Then
  Begin
    S := NextArg;
    GetRange := EvalArg(S, N);
  End
  Else If (Length(S) > 1) And (UpCase(S[1]) = 'L') And Eval(Copy(S, 2, 255), E) Then N := E
  Else If AllowEnd And Eval(S, E) And (E >= A) Then N := E - A + 1
  Else CP := Sv;
  If N < 0 Then N := 0;
  If N > 65536 Then N := 65536;
End;

{ liste de valeurs (nombres ou 'texte') ; Sz : taille d'un nombre }
Function GetList(Sz : LongInt; Var B : TB256; Var N : LongInt) : Boolean;
Var S : String; V, I : LongInt;
Begin
  GetList := False;
  N := 0;
  While MoreArgs Do
  Begin
    S := NextArg;
    If (Length(S) >= 2) And (S[1] = '''') Then
    Begin
      If S[Length(S)] = '''' Then S := Copy(S, 2, Length(S) - 2) Else S := Copy(S, 2, 255);
      For I := 1 To Length(S) Do
        If N < 256 Then Begin B[N] := Ord(S[I]); Inc(N); End;
    End
    Else
    Begin
      If Not EvalArg(S, V) Then Exit;
      For I := 0 To Sz - 1 Do
        If N < 256 Then Begin B[N] := (V Shr (I * 8)) And 255; Inc(N); End;
    End;
  End;
  GetList := N > 0;
  If N = 0 Then CmdOut('CV1011 ' + T('Erreur : liste de valeurs attendue.', 'Error: value list expected.'));
End;

{ D, DB, DA, DW, DD, DS, DL }
Procedure CmdDump(Fmt : Char);
Var A, N, I, J, Got, Per, Sz : LongInt; Buf : Array[0..255] Of Byte; S, Asc : String;
Begin
  If Not NeedStopped Then Exit;
  Case Fmt Of
    'W' : Sz := 2;
    'D', 'S' : Sz := 4;
    'L' : Sz := 8;
  Else Sz := 1;
  End;
  If Fmt = 'A' Then Per := 64 Else If Fmt = 'L' Then Per := 8 Else Per := 16;
  If Not GetRange(DNext, 8 * Per, True, A, N) Then Exit;
  If N > 4096 Then N := 4096;
  I := 0;
  While I < N Do
  Begin
    Got := ReadSafe(A + I, Per, LongInt(@Buf));
    S := Hex4(Regs[rDS]) + ':' + Hex8(A + I) + ' ';
    Asc := '';
    J := 0;
    While (J < Per) And (I + J < N) Do
    Begin
      Case Fmt Of
        'A' : If J < Got Then
              Begin
                If (Buf[J] >= 32) And (Buf[J] < 127) Then Asc := Asc + Chr(Buf[J]) Else Asc := Asc + '.';
              End;
        'W' : If J + 1 < Got Then S := S + Hex4(Buf[J] Or (Buf[J + 1] Shl 8)) + ' ' Else S := S + '???? ';
        'D' : If J + 3 < Got Then S := S + Hex8(Buf[J] Or (Buf[J + 1] Shl 8) Or (Buf[J + 2] Shl 16) Or (Buf[J + 3] Shl 24)) + ' '
              Else S := S + '???????? ';
        'S' : If J + 3 < Got Then S := S + PadR(RealStr(Buf[J], 4), 16) Else S := S + '?';
        'L' : If J + 7 < Got Then S := S + RealStr(Buf[J], 8) Else S := S + '?';
      Else
        Begin
          If J < Got Then S := S + Hex2(Buf[J]) Else S := S + '??';
          If J = 7 Then S := S + '-' Else S := S + ' ';
          If J < Got Then
          Begin
            If (Buf[J] >= 32) And (Buf[J] < 127) Then Asc := Asc + Chr(Buf[J]) Else Asc := Asc + '.';
          End;
        End;
      End;
      J := J + Sz;
    End;
    If Fmt = 'A' Then S := S + Asc
    Else If Fmt = 'B' Then S := PadR(S, 63) + Asc;
    CmdOut(S);
    I := I + Per;
    If Got < Per Then
    Begin
      If Got = 0 Then Break;
    End;
  End;
  DNext := A + N;
End;

{ E, EB, EA, EW, ED }
Procedure CmdEnter(Fmt : Char);
Var A, N, Sz, V : LongInt; Buf : TB256; S : String;
Begin
  If Not NeedStopped Then Exit;
  If Not MoreArgs Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : adresse attendue.', 'Error: address expected.'));
    Exit;
  End;
  S := NextArg;
  If Not EvalArg(S, A) Then Exit;
  Case Fmt Of
    'W' : Sz := 2;
    'D' : Sz := 4;
  Else Sz := 1;
  End;
  If Not MoreArgs Then
  Begin
    { sans liste : la valeur actuelle }
    Case Sz Of
      2 : V := PrW(A);
      4 : V := PrL(A);
    Else V := PrB(A);
    End;
    If (V = -1) And (Sz <> 4) Then CmdOut('CV1012 ' + T('Erreur : adresse illisible ', 'Error: unreadable address ') + Hex8(A))
    Else CmdOut(Hex8(A) + ' = ' + ValueStr(V));
    Exit;
  End;
  If Fmt = 'A' Then
  Begin
    S := RestArgs;
    If (S <> '') And (S[1] = '''') Then
    Begin
      Delete(S, 1, 1);
      If (S <> '') And (S[Length(S)] = '''') Then Delete(S, Length(S), 1);
    End;
    For N := 1 To Length(S) Do Buf[N - 1] := Ord(S[N]);
    N := Length(S);
  End
  Else If Not GetList(Sz, Buf, N) Then Exit;
  If N > 16 Then
  Begin
    UndoKind := 0;
    If WriteMem(A, N, LongInt(@Buf)) <> N Then CmdOut('CV1012 ' + T('Erreur : '#130'criture impossible '#133' ', 'Error: cannot write at ') + Hex8(A));
  End
  Else If PokeMem(A, N, Buf) Then ;
End;

{ R [reg [[=]valeur]] }
Procedure CmdRegs;
Var S, R : String; K, V, N : LongInt;
Begin
  If Not NeedStopped Then Exit;
  If MoreArgs Then
  Begin
    S := RestArgs;
    K := 1;
    While (K <= Length(S)) And IsIdCh(S[K], K = 1) Do Inc(K);
    R := Copy(S, 1, K - 1);
    Delete(S, 1, K - 1);
    S := Trim(S);
    If (S <> '') And (S[1] = '=') Then S := Trim(Copy(S, 2, 255));
    N := RegIndex(R);
    If N < 0 Then
    Begin
      CmdOut('CV1011 ' + T('Erreur : registre inconnu ', 'Error: unknown register ') + R);
      Exit;
    End;
    If S = '' Then
    Begin
      CmdOut(RName[N] + ' = ' + ValueStr(Regs[N]));
      Exit;
    End;
    If Not EvalArg(S, V) Then Exit;
    If Not Opt386 And (Length(UpStr(R)) = 2) And (UpStr(R) <> 'FL') And (UpStr(R) <> 'IP') Then
      V := (Regs[N] And $FFFF0000) Or (V And $FFFF);
    SetReg(N, V);
    Exit;
  End;
  S := '';
  For K := 0 To 7 Do
  Begin
    S := S + PadR(RName[RShow[K]], 3) + '=' + Hex8(Regs[RShow[K]]) + '  ';
    If K = 3 Then
    Begin
      CmdOut(S);
      S := '';
    End;
  End;
  CmdOut(S);
  S := 'EIP=' + Hex8(Regs[rEIP]) + '  EFL=' + Hex8(Regs[rEFL]) + '  CS=' + Hex4(Regs[rCS]) + '  DS=' + Hex4(Regs[rDS]) +
       '  ES=' + Hex4(Regs[rES]) + '  FS=' + Hex4(Regs[rFS]) + '   ' + FlagsLine(Regs[rEFL], 0) + ' ' + FlagsLine(Regs[rEFL], 4);
  CmdOut(S);
  CmdOut(InsnLine(Regs[rEIP], N));
End;

{ U [adresse] }
Procedure CmdUnasm;
Var A, N, I, K : LongInt; S : String;
Begin
  If Not NeedStopped Then Exit;
  If UNext = 0 Then UNext := Regs[rEIP];
  If Not GetRange(UNext, 8, False, A, N) Then Exit;
  For I := 1 To 8 Do
  Begin
    K := SymFind(A);
    If (K >= 0) And SymC[K] Then CmdOut(SymS[K] + ':');
    S := InsnLine(A, N);
    CmdOut(S);
    A := A + N;
  End;
  UNext := A;
End;

{ F intervalle liste ; M intervalle dest ; C intervalle dest ; S intervalle liste }
Procedure CmdBlock(Op : Char);
Var A, N, D, I, J, L, Cnt : LongInt; Lst : TB256; Buf, Buf2 : Array[0..4095] Of Byte; S : String;
Begin
  If Not NeedStopped Then Exit;
  If Not MoreArgs Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : intervalle attendu (adresse L nombre).', 'Error: range expected (address L count).'));
    Exit;
  End;
  If Not GetRange(0, 0, False, A, N) Then Exit;
  If N <= 0 Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : longueur attendue (L nombre).', 'Error: length expected (L count).'));
    Exit;
  End;
  If N > 4096 Then N := 4096;
  If (Op = 'F') Or (Op = 'S') Then
  Begin
    If Not GetList(1, Lst, L) Then Exit;
    If Op = 'F' Then
    Begin
      For I := 0 To N - 1 Do Buf[I] := Lst[I Mod L];
      UndoKind := 0;
      If WriteMem(A, N, LongInt(@Buf)) <> N Then CmdOut('CV1012 ' + T('Erreur : '#130'criture impossible.', 'Error: cannot write.'));
      Exit;
    End;
    If ReadSafe(A, N, LongInt(@Buf)) < N Then N := ReadSafe(A, N, LongInt(@Buf));
    Cnt := 0;
    For I := 0 To N - L Do
    Begin
      J := 0;
      While (J < L) And (Buf[I + J] = Lst[J]) Do Inc(J);
      If J = L Then
      Begin
        CmdOut(Hex4(Regs[rDS]) + ':' + Hex8(A + I) + ' ' + SymNear(A + I, $1000));
        Inc(Cnt);
        If Cnt >= 64 Then Break;
      End;
    End;
    If Cnt = 0 Then CmdOut(T('Introuvable.', 'Not found.'));
    Exit;
  End;
  S := NextArg;
  If S = '' Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : adresse de destination attendue.', 'Error: destination address expected.'));
    Exit;
  End;
  If Not EvalArg(S, D) Then Exit;
  If ReadSafe(A, N, LongInt(@Buf)) < N Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : adresse illisible.', 'Error: unreadable address.'));
    Exit;
  End;
  If Op = 'M' Then
  Begin
    UndoKind := 0;
    If WriteMem(D, N, LongInt(@Buf)) <> N Then CmdOut('CV1012 ' + T('Erreur : '#130'criture impossible.', 'Error: cannot write.'));
    Exit;
  End;
  If ReadSafe(D, N, LongInt(@Buf2)) < N Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : adresse illisible.', 'Error: unreadable address.'));
    Exit;
  End;
  Cnt := 0;
  For I := 0 To N - 1 Do
    If Buf[I] <> Buf2[I] Then
    Begin
      CmdOut(Hex8(A + I) + '  ' + Hex2(Buf[I]) + '  ' + Hex2(Buf2[I]) + '  ' + Hex8(D + I));
      Inc(Cnt);
      If Cnt >= 64 Then Break;
    End;
  If Cnt = 0 Then CmdOut(T('Identiques.', 'Identical.'));
End;

{ BP [adresse [passages] [?expression]] }
Procedure CmdBp;
Var S, Cond : String; A, P, K, Kind : LongInt;
Begin
  S := RestArgs;
  Cond := '';
  K := Pos('?', S);
  If K > 0 Then
  Begin
    Cond := Trim(Copy(S, K + 1, 255));
    S := Trim(Copy(S, 1, K - 1));
  End;
  CS := S; CP := 1;
  If S = '' Then
  Begin
    If Cond <> '' Then
    Begin
      K := AddBp(-1, 3, 0, Cond);
      If K >= 0 Then CmdOut(BpLine(K));
      Exit;
    End;
    A := CursorAddr;
  End
  Else If Not EvalArg(NextArg, A) Then Exit;
  P := 0;
  If MoreArgs Then
    If Not EvalArg(NextArg, P) Then Exit;
  If Cond <> '' Then Kind := 1 Else Kind := 0;
  K := AddBp(A, Kind, P, Cond);
  If K >= 0 Then CmdOut(BpLine(K));
End;

{ BC, BD, BE : liste de numeros ou * }
Procedure CmdBpList(Op : Char);
Var S : String; K, I : LongInt;
Begin
  S := RestArgs;
  If S = '' Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : num'#130'ro ou * attendu.', 'Error: number or * expected.'));
    Exit;
  End;
  If S = '*' Then
  Begin
    If Op = 'C' Then BpN := 0
    Else For I := 0 To BpN - 1 Do BpEn[I] := Op = 'E';
    Exit;
  End;
  { les numeros, du plus grand au plus petit pour BC }
  For I := BpN - 1 DownTo 0 Do
  Begin
    CS := S; CP := 1;
    While MoreArgs Do
    Begin
      If Eval(NextArg, K) And (K = I) Then
      Begin
        If Op = 'C' Then DelBp(I)
        Else BpEn[I] := Op = 'E';
        Break;
      End;
    End;
  End;
End;

Function PortIn(P, W : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If W = 1 Then
  Begin
    asm
      mov edx,P
      xor eax,eax
      in al,dx
      mov V,eax
    end;
  End
  Else If W = 2 Then
  Begin
    asm
      mov edx,P
      xor eax,eax
      in ax,dx
      mov V,eax
    end;
  End
  Else
  Begin
    asm
      mov edx,P
      in eax,dx
      mov V,eax
    end;
  End;
  PortIn := V;
End;

Procedure PortOut(P, V, W : LongInt);
Begin
  If W = 1 Then
  Begin
    asm
      mov edx,P
      mov eax,V
      out dx,al
    end;
  End
  Else If W = 2 Then
  Begin
    asm
      mov edx,P
      mov eax,V
      out dx,ax
    end;
  End
  Else
  Begin
    asm
      mov edx,P
      mov eax,V
      out dx,eax
    end;
  End;
End;

Procedure CmdHelp(S : String);
Var I : LongInt; L : String;
Begin
  S := UpStr(Trim(S));
  If S = '' Then
  Begin
    CmdOut(T('Commandes (H commande : syntaxe ; F1 : aide compl'#138'te) :', 'Commands (H command: syntax; F1: full help):'));
    L := '';
    For I := 0 To NCommand - 1 Do
    Begin
      L := L + PadR(CommandList[I], 5);
      If Length(L) >= 70 Then
      Begin
        CmdOut('  ' + L);
        L := '';
      End;
    End;
    L := L + '?    7    .    @    \    W?   Y    !';
    CmdOut('  ' + L);
    Exit;
  End;
  For I := 0 To NCommand - 1 Do
    If CommandList[I] = S Then
    Begin
      CmdOut(CommandList[I] + ' : ' + CommandName[I]);
      CmdOut('  ' + CommandSyntax[I]);
      Exit;
    End;
  If S = '?' Then CmdOut('? expression : ' + T('valeur d''une expression', 'value of an expression'))
  Else If S = '7' Then CmdOut('7 : ' + T('registres du coprocesseur', 'coprocessor registers'))
  Else If S = 'W?' Then CmdOut('W? expression : ' + T('ajouter une expression surveill'#130'e', 'add a watch expression'))
  Else If S = 'Y' Then CmdOut('Y n|* : ' + T('retirer une expression surveill'#130'e', 'delete a watch expression'))
  Else CmdOut('CV1010 ' + T('Commande inconnue : ', 'Unknown command: ') + S);
End;

Procedure ListSymbols(Mask : String);
Var I, N : LongInt;
Begin
  If Mask = '' Then Mask := '*';
  N := 0;
  For I := 0 To SymN - 1 Do
    If WildOk(Mask, SymS[I]) Or WildOk(Mask, Copy(SymS[I], Pos('.', SymS[I]) + 1, 255)) Then
    Begin
      CmdOut(Hex8(SymA[I]) + '  ' + SymS[I]);
      Inc(N);
      If N >= 200 Then
      Begin
        CmdOut('...');
        Break;
      End;
    End;
  If N = 0 Then CmdOut(T('Aucun symbole.', 'No symbol.'));
End;

Procedure AddWatch(S : String);
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If WatchN >= MaxWatch Then
  Begin
    CmdOut(T('Trop d''expressions surveill'#130'es.', 'Too many watch expressions.'));
    Exit;
  End;
  WatchE[WatchN] := S;
  Inc(WatchN);
  WOpen[wWat] := True;
  If WWant[wWat] < WatchN Then WWant[wWat] := MinL(WatchN, 6);
End;

Procedure DelWatch(K : LongInt);
Var I : LongInt;
Begin
  If (K < 0) Or (K >= WatchN) Then Exit;
  For I := K To WatchN - 2 Do WatchE[I] := WatchE[I + 1];
  Dec(WatchN);
  If WatchN = 0 Then WOpen[wWat] := False;
End;

{ ---------------------------------------------- assembleur integre (A) }

{ demande 148 : mini-assembleur 386 de la commande A. "A adresse
  instruction" assemble une instruction ; "A [adresse]" seul passe la
  fenetre Commande en mode assemblage (l'invite montre l'adresse, chaque
  ligne est assemblee a la suite, une ligne vide termine), comme dans
  CodeView. Les octets sont ecrits dans le code du programme debogue par
  l'ecriture memoire du noyau (KrnTaskCtl 65, PokeMem : U annule) ; la
  fenetre Source (modes mixte et assembleur) et U les desassemblent.
  Instructions : MOV, ADD, OR, ADC, SBB, AND, SUB, XOR, CMP, TEST, INC,
  DEC, NOT, NEG, MUL, IMUL (1, 2 ou 3 operandes), DIV, IDIV, ROL, ROR,
  RCL, RCR, SHL, SAL, SHR, SAR, PUSH, POP, LEA, XCHG, MOVZX, MOVSX, JMP,
  Jcc, CALL, RET, RETF, LOOP, LOOPE, LOOPNE, JECXZ, SETcc, INT, INT 3,
  NOP et les instructions sans operande (CLC, STC, CLD, CLI, PUSHAD,
  CDQ, LEAVE, MOVSB...), prefixes REP, REPE, REPNE, LOCK. Operandes :
  registres de 8, 16 et 32 bits, valeurs (expressions de CodeView),
  memoire [base+index*n+deplacement] avec BYTE, WORD ou DWORD PTR. }

Const
  AsmR32 : Array[0..7] Of String[3] = ('EAX', 'ECX', 'EDX', 'EBX', 'ESP', 'EBP', 'ESI', 'EDI');
  AsmR16 : Array[0..7] Of String[2] = ('AX', 'CX', 'DX', 'BX', 'SP', 'BP', 'SI', 'DI');
  AsmR8 : Array[0..7] Of String[2] = ('AL', 'CL', 'DL', 'BL', 'AH', 'CH', 'DH', 'BH');
  AsmCc : Array[0..29] Of String[3] = ('O', 'NO', 'B', 'C', 'NAE', 'AE', 'NB', 'NC', 'E', 'Z',
    'NE', 'NZ', 'BE', 'NA', 'A', 'NBE', 'S', 'NS', 'P', 'PE', 'NP', 'PO', 'L', 'NGE',
    'GE', 'NL', 'LE', 'NG', 'G', 'NLE');
  AsmCcV : Array[0..29] Of Byte = (0, 1, 2, 2, 2, 3, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 10, 10,
    11, 11, 12, 12, 13, 13, 14, 14, 15, 15);
  { instructions sans operande }
  AsmNoOpN = 38;
  AsmNoOp : Array[0..37] Of String[6] = ('NOP', 'CLC', 'STC', 'CMC', 'CLD', 'STD', 'CLI', 'STI',
    'PUSHAD', 'POPAD', 'PUSHFD', 'POPFD', 'PUSHF', 'POPF', 'CDQ', 'CWDE', 'LEAVE', 'HLT',
    'MOVSB', 'MOVSD', 'STOSB', 'STOSD', 'LODSB', 'LODSD', 'SCASB', 'SCASD', 'CMPSB', 'CMPSD',
    'MOVSW', 'STOSW', 'LODSW', 'SCASW', 'CMPSW', 'CWD', 'CBW', 'SAHF', 'LAHF', 'INTO');
  AsmNoOpB : Array[0..37] Of Byte = ($90, $F8, $F9, $F5, $FC, $FD, $FA, $FB,
    $60, $61, $9C, $9D, $9C, $9D, $99, $98, $C9, $F4,
    $A4, $A5, $AA, $AB, $AC, $AD, $AE, $AF, $A6, $A7,
    $A5, $AB, $AD, $AF, $A7, $99, $98, $9E, $9F, $CE);

Type
  TAsmOp = Record
    K : LongInt;        { 0 aucun, 1 registre, 2 valeur, 3 memoire }
    Sz : LongInt;       { 1, 2, 4 ; 0 inconnu }
    R : LongInt;        { registre }
    Bs, Ix, Sc : LongInt;
    D : LongInt;        { deplacement ou valeur }
  End;

Var
  AB : Array[0..31] Of Byte;
  AN : LongInt;
  AErr : String;

Procedure AE(B : LongInt);
Begin
  If AN < 32 Then AB[AN] := B And $FF;
  Inc(AN);
End;

Procedure AE4(V : LongInt);
Begin
  AE(V); AE(V Shr 8); AE(V Shr 16); AE(V Shr 24);
End;

Procedure AEImm(V, Sz : LongInt);
Begin
  Case Sz Of
    1 : AE(V);
    2 : Begin AE(V); AE(V Shr 8); End;
  Else AE4(V);
  End;
End;

Function AsmRegOf(S : String; Var R, Sz : LongInt) : Boolean;
Var I : LongInt;
Begin
  AsmRegOf := True;
  For I := 0 To 7 Do
  Begin
    If S = AsmR32[I] Then Begin R := I; Sz := 4; Exit; End;
    If S = AsmR16[I] Then Begin R := I; Sz := 2; Exit; End;
    If S = AsmR8[I] Then Begin R := I; Sz := 1; Exit; End;
  End;
  AsmRegOf := False;
End;

Function Fits8(V : LongInt) : Boolean;
Begin
  Fits8 := (V >= -128) And (V <= 127);
End;

{ un operande : registre, [memoire] avec taille, ou expression }
Function AsmParseOp(S : String; Var O : TAsmOp) : Boolean;
Var U, Tm : String; P, I, Sg, R, Sz, V, Q : LongInt; C : Char;
Begin
  AsmParseOp := False;
  FillChar(O, SizeOf(O), 0);
  O.Bs := -1; O.Ix := -1; O.Sc := 1;
  S := Trim(S);
  U := UpStr(S);
  If S = '' Then
  Begin
    AErr := T('op'#130'rande manquante', 'missing operand');
    Exit;
  End;
  { taille : BYTE / WORD / DWORD [PTR] }
  If Copy(U, 1, 5) = 'BYTE ' Then Begin O.Sz := 1; Delete(S, 1, 5); End
  Else If Copy(U, 1, 5) = 'WORD ' Then Begin O.Sz := 2; Delete(S, 1, 5); End
  Else If Copy(U, 1, 6) = 'DWORD ' Then Begin O.Sz := 4; Delete(S, 1, 6); End;
  S := Trim(S);
  U := UpStr(S);
  If Copy(U, 1, 4) = 'PTR ' Then Begin Delete(S, 1, 4); S := Trim(S); U := UpStr(S); End;
  { segment de donnees ignore (modele plat) : DS:[...] }
  If (Length(U) > 3) And (U[3] = ':') And (Pos(Copy(U, 1, 2), 'DSESSSCSFSGS') > 0) Then
  Begin
    Delete(S, 1, 3); S := Trim(S); U := UpStr(S);
  End;
  If AsmRegOf(U, R, Sz) Then
  Begin
    O.K := 1; O.R := R; O.Sz := Sz;
    AsmParseOp := True;
    Exit;
  End;
  If (S <> '') And (S[1] = '[') Then
  Begin
    If S[Length(S)] <> ']' Then
    Begin
      AErr := T('] manquant', 'missing ]');
      Exit;
    End;
    S := Copy(S, 2, Length(S) - 2) + '+';
    O.K := 3;
    Tm := ''; Sg := 1; Q := 0;
    For I := 1 To Length(S) Do
    Begin
      C := S[I];
      If C = '(' Then Inc(Q) Else If C = ')' Then Dec(Q);
      If ((C = '+') Or (C = '-')) And (Q = 0) And (Trim(Tm) <> '') Then
      Begin
        Tm := UpStr(Trim(Tm));
        P := Pos('*', Tm);
        If AsmRegOf(Tm, R, Sz) And (Sz = 4) And (Sg = 1) Then
        Begin
          If O.Bs < 0 Then O.Bs := R
          Else If O.Ix < 0 Then O.Ix := R
          Else Begin AErr := T('trop de registres', 'too many registers'); Exit; End;
        End
        Else If (P > 0) And (Sg = 1) And (AsmRegOf(Trim(Copy(Tm, 1, P - 1)), R, Sz) Or AsmRegOf(Trim(Copy(Tm, P + 1, 9)), R, Sz)) Then
        Begin
          If AsmRegOf(Trim(Copy(Tm, 1, P - 1)), R, Sz) Then Tm := Trim(Copy(Tm, P + 1, 9)) Else Tm := Trim(Copy(Tm, 1, P - 1));
          If (Sz <> 4) Or (O.Ix >= 0) Or (R = 4) Then Begin AErr := T('index invalide', 'bad index'); Exit; End;
          If (Tm = '1') Or (Tm = '2') Or (Tm = '4') Or (Tm = '8') Then O.Sc := Ord(Tm[1]) - 48
          Else Begin AErr := T('facteur 1, 2, 4 ou 8', 'scale 1, 2, 4 or 8'); Exit; End;
          O.Ix := R;
        End
        Else
        Begin
          If Not Eval(Tm, V) Then
          Begin
            AErr := ExErr;
            Exit;
          End;
          O.D := O.D + Sg * V;
        End;
        Tm := '';
        If C = '-' Then Sg := -1 Else Sg := 1;
      End
      Else If ((C = '+') Or (C = '-')) And (Q = 0) Then
      Begin
        If C = '-' Then Sg := -Sg;
      End
      Else Tm := Tm + C;
    End;
    { ESP ne peut pas servir d'index : il devient la base }
    If (O.Ix = 4) And (O.Sc = 1) Then Begin O.Ix := O.Bs; O.Bs := 4; End;
    If O.Ix = 4 Then Begin AErr := T('ESP ne peut pas '#136'tre un index', 'ESP cannot be an index'); Exit; End;
    AsmParseOp := True;
    Exit;
  End;
  If Not Eval(S, V) Then
  Begin
    AErr := ExErr;
    Exit;
  End;
  O.K := 2; O.D := V;
  AsmParseOp := True;
End;

{ octet ModRM (et SIB, deplacement) : Rg = registre ou extension /n }
Procedure AsmModRM(Rg : LongInt; Var O : TAsmOp);
Var Md : LongInt;
Begin
  If O.K = 1 Then
  Begin
    AE($C0 Or (Rg Shl 3) Or O.R);
    Exit;
  End;
  If (O.Bs < 0) And (O.Ix < 0) Then
  Begin
    AE((Rg Shl 3) Or 5);
    AE4(O.D);
    Exit;
  End;
  If O.Bs < 0 Then
  Begin
    { index sans base : SIB, base 101, deplacement de 32 bits }
    AE((Rg Shl 3) Or 4);
    Case O.Sc Of 2 : Md := 1; 4 : Md := 2; 8 : Md := 3; Else Md := 0; End;
    AE((Md Shl 6) Or (O.Ix Shl 3) Or 5);
    AE4(O.D);
    Exit;
  End;
  If (O.D = 0) And (O.Bs <> 5) Then Md := 0
  Else If Fits8(O.D) Then Md := 1
  Else Md := 2;
  If (O.Ix >= 0) Or (O.Bs = 4) Then
  Begin
    AE((Md Shl 6) Or (Rg Shl 3) Or 4);
    If O.Ix < 0 Then AE($20 Or O.Bs)
    Else
    Begin
      Case O.Sc Of 2 : AE($40 Or (O.Ix Shl 3) Or O.Bs); 4 : AE($80 Or (O.Ix Shl 3) Or O.Bs);
        8 : AE($C0 Or (O.Ix Shl 3) Or O.Bs); Else AE((O.Ix Shl 3) Or O.Bs); End;
    End;
  End
  Else AE((Md Shl 6) Or (Rg Shl 3) Or O.Bs);
  If Md = 1 Then AE(O.D) Else If Md = 2 Then AE4(O.D);
End;

{ prefixe 66h et opcode selon la taille (Op8 : forme de 8 bits ; la forme
  16/32 bits est Op8 + 1 sauf si W = False) }
Procedure AsmOpSz(Sz, Op8 : LongInt);
Begin
  If Sz = 2 Then AE($66);
  If Sz = 1 Then AE(Op8) Else AE(Op8 + 1);
End;

Function AsmSize(Var A, B : TAsmOp) : LongInt;
Begin
  If A.Sz <> 0 Then AsmSize := A.Sz Else AsmSize := B.Sz;
End;

{ assembler une instruction S a l'adresse At dans AB/AN ; rend False et
  AErr en cas d'erreur }
Function AsmLine(S : String; At : LongInt) : Boolean;
Var U, M, Rest : String; Ops : Array[0..2] Of String; NOps, I, Q, Sz, N, Cc, V, Rel : LongInt;
  A, B, C3 : TAsmOp; Ok : Boolean;
Begin
  AsmLine := False;
  AN := 0; AErr := '';
  S := Trim(S);
  { prefixes }
  Repeat
    U := UpStr(S);
    Ok := False;
    If (Copy(U, 1, 4) = 'REP ') Or (Copy(U, 1, 5) = 'REPE ') Or (Copy(U, 1, 5) = 'REPZ ') Then
    Begin AE($F3); Delete(S, 1, Pos(' ', S)); Ok := True; End
    Else If (Copy(U, 1, 6) = 'REPNE ') Or (Copy(U, 1, 6) = 'REPNZ ') Then
    Begin AE($F2); Delete(S, 1, Pos(' ', S)); Ok := True; End
    Else If Copy(U, 1, 5) = 'LOCK ' Then
    Begin AE($F0); Delete(S, 1, Pos(' ', S)); Ok := True; End;
    S := Trim(S);
  Until Not Ok;
  I := Pos(' ', S);
  If I = 0 Then Begin M := UpStr(S); Rest := ''; End
  Else Begin M := UpStr(Copy(S, 1, I - 1)); Rest := Trim(Copy(S, I + 1, 255)); End;
  If M = '' Then Begin AErr := T('instruction attendue', 'instruction expected'); Exit; End;
  { operandes separes par des virgules (hors de [] et ()) }
  NOps := 0; Ops[0] := ''; Ops[1] := ''; Ops[2] := ''; Q := 0;
  If Rest <> '' Then
  Begin
    NOps := 1;
    For I := 1 To Length(Rest) Do
    Begin
      If (Rest[I] = '[') Or (Rest[I] = '(') Then Inc(Q) Else If (Rest[I] = ']') Or (Rest[I] = ')') Then Dec(Q);
      If (Rest[I] = ',') And (Q = 0) And (NOps < 3) Then Inc(NOps)
      Else Ops[NOps - 1] := Ops[NOps - 1] + Rest[I];
    End;
  End;
  FillChar(A, SizeOf(A), 0); FillChar(B, SizeOf(B), 0); FillChar(C3, SizeOf(C3), 0);
  { sauts : SHORT / NEAR ignores }
  If NOps >= 1 Then
  Begin
    U := UpStr(Trim(Ops[0]));
    If Copy(U, 1, 6) = 'SHORT ' Then Ops[0] := Copy(Trim(Ops[0]), 7, 255)
    Else If Copy(U, 1, 5) = 'NEAR ' Then Ops[0] := Copy(Trim(Ops[0]), 6, 255);
  End;
  If NOps >= 1 Then If Not AsmParseOp(Ops[0], A) Then Exit;
  If NOps >= 2 Then If Not AsmParseOp(Ops[1], B) Then Exit;
  If NOps >= 3 Then If Not AsmParseOp(Ops[2], C3) Then Exit;
  AsmLine := True;
  { sans operande }
  If NOps = 0 Then
  Begin
    For I := 0 To AsmNoOpN - 1 Do
      If M = AsmNoOp[I] Then
      Begin
        If (M = 'MOVSW') Or (M = 'STOSW') Or (M = 'LODSW') Or (M = 'SCASW') Or (M = 'CMPSW') Or (M = 'CWD') Or (M = 'CBW') Or
           (M = 'PUSHF') Or (M = 'POPF') Then AE($66);
        AE(AsmNoOpB[I]);
        Exit;
      End;
    If M = 'RET' Then Begin AE($C3); Exit; End;
    If M = 'RETF' Then Begin AE($CB); Exit; End;
    If M = 'INT3' Then Begin AE($CC); Exit; End;
  End;
  { INT n }
  If (M = 'INT') And (NOps = 1) And (A.K = 2) Then
  Begin
    If A.D = 3 Then AE($CC) Else Begin AE($CD); AE(A.D); End;
    Exit;
  End;
  If ((M = 'RET') Or (M = 'RETF')) And (NOps = 1) And (A.K = 2) Then
  Begin
    If M = 'RET' Then AE($C2) Else AE($CA);
    AE(A.D); AE(A.D Shr 8);
    Exit;
  End;
  { groupe ADD OR ADC SBB AND SUB XOR CMP }
  N := -1;
  If M = 'ADD' Then N := 0 Else If M = 'OR' Then N := 1 Else If M = 'ADC' Then N := 2 Else If M = 'SBB' Then N := 3
  Else If M = 'AND' Then N := 4 Else If M = 'SUB' Then N := 5 Else If M = 'XOR' Then N := 6 Else If M = 'CMP' Then N := 7;
  If (N >= 0) And (NOps = 2) Then
  Begin
    Sz := AsmSize(A, B);
    If (A.K In [1, 3]) And (B.K = 1) Then
    Begin
      AsmOpSz(B.Sz, N * 8); AsmModRM(B.R, A); Exit;
    End;
    If (A.K = 1) And (B.K = 3) Then
    Begin
      AsmOpSz(A.Sz, N * 8 + 2); AsmModRM(A.R, B); Exit;
    End;
    If (A.K In [1, 3]) And (B.K = 2) And (Sz <> 0) Then
    Begin
      If Sz = 2 Then AE($66);
      If Sz = 1 Then Begin AE($80); AsmModRM(N, A); AE(B.D); End
      Else If Fits8(B.D) Then Begin AE($83); AsmModRM(N, A); AE(B.D); End
      Else Begin AE($81); AsmModRM(N, A); AEImm(B.D, Sz); End;
      Exit;
    End;
  End;
  If (M = 'MOV') And (NOps = 2) Then
  Begin
    Sz := AsmSize(A, B);
    If (A.K In [1, 3]) And (B.K = 1) Then Begin AsmOpSz(B.Sz, $88); AsmModRM(B.R, A); Exit; End;
    If (A.K = 1) And (B.K = 3) Then Begin AsmOpSz(A.Sz, $8A); AsmModRM(A.R, B); Exit; End;
    If (A.K = 1) And (B.K = 2) Then
    Begin
      If A.Sz = 2 Then AE($66);
      If A.Sz = 1 Then AE($B0 + A.R) Else AE($B8 + A.R);
      AEImm(B.D, A.Sz);
      Exit;
    End;
    If (A.K = 3) And (B.K = 2) And (Sz <> 0) Then
    Begin
      AsmOpSz(Sz, $C6); AsmModRM(0, A); AEImm(B.D, Sz); Exit;
    End;
  End;
  If (M = 'TEST') And (NOps = 2) Then
  Begin
    Sz := AsmSize(A, B);
    If (A.K In [1, 3]) And (B.K = 1) Then Begin AsmOpSz(B.Sz, $84); AsmModRM(B.R, A); Exit; End;
    If (A.K = 1) And (B.K = 3) Then Begin AsmOpSz(A.Sz, $84); AsmModRM(A.R, B); Exit; End;
    If (A.K In [1, 3]) And (B.K = 2) And (Sz <> 0) Then
    Begin
      AsmOpSz(Sz, $F6); AsmModRM(0, A); AEImm(B.D, Sz); Exit;
    End;
  End;
  If ((M = 'XCHG') And (NOps = 2)) Then
  Begin
    If (A.K = 1) And (B.K In [1, 3]) Then Begin AsmOpSz(A.Sz, $86); AsmModRM(A.R, B); Exit; End;
    If (A.K = 3) And (B.K = 1) Then Begin AsmOpSz(B.Sz, $86); AsmModRM(B.R, A); Exit; End;
  End;
  If ((M = 'INC') Or (M = 'DEC')) And (NOps = 1) Then
  Begin
    If M = 'INC' Then N := 0 Else N := 1;
    If (A.K = 1) And (A.Sz <> 1) Then
    Begin
      If A.Sz = 2 Then AE($66);
      AE($40 + N * 8 + A.R);
      Exit;
    End;
    If (A.K In [1, 3]) And (A.Sz <> 0) Then Begin AsmOpSz(A.Sz, $FE); AsmModRM(N, A); Exit; End;
  End;
  N := -1;
  If M = 'NOT' Then N := 2 Else If M = 'NEG' Then N := 3 Else If M = 'MUL' Then N := 4
  Else If M = 'IMUL' Then N := 5 Else If M = 'DIV' Then N := 6 Else If M = 'IDIV' Then N := 7;
  If (N >= 0) And (NOps = 1) And (A.K In [1, 3]) And (A.Sz <> 0) Then
  Begin
    AsmOpSz(A.Sz, $F6); AsmModRM(N, A); Exit;
  End;
  If (M = 'IMUL') And (NOps >= 2) And (A.K = 1) And (A.Sz <> 1) Then
  Begin
    { IMUL r, valeur = IMUL r, r, valeur }
    If (NOps = 2) And (B.K = 2) Then Begin C3 := B; B := A; NOps := 3; End;
    If (NOps = 2) And (B.K In [1, 3]) Then
    Begin
      If A.Sz = 2 Then AE($66);
      AE($0F); AE($AF); AsmModRM(A.R, B); Exit;
    End;
    If (NOps = 3) And (B.K In [1, 3]) And (C3.K = 2) Then
    Begin
      If A.Sz = 2 Then AE($66);
      If Fits8(C3.D) Then Begin AE($6B); AsmModRM(A.R, B); AE(C3.D); End
      Else Begin AE($69); AsmModRM(A.R, B); AEImm(C3.D, A.Sz); End;
      Exit;
    End;
  End;
  N := -1;
  If M = 'ROL' Then N := 0 Else If M = 'ROR' Then N := 1 Else If M = 'RCL' Then N := 2 Else If M = 'RCR' Then N := 3
  Else If (M = 'SHL') Or (M = 'SAL') Then N := 4 Else If M = 'SHR' Then N := 5 Else If M = 'SAR' Then N := 7;
  If (N >= 0) And (A.K In [1, 3]) And (A.Sz <> 0) And (NOps In [1, 2]) Then
  Begin
    If (NOps = 1) Or ((B.K = 2) And (B.D = 1)) Then Begin AsmOpSz(A.Sz, $D0); AsmModRM(N, A); Exit; End;
    If (B.K = 1) And (B.Sz = 1) And (B.R = 1) Then Begin AsmOpSz(A.Sz, $D2); AsmModRM(N, A); Exit; End;
    If B.K = 2 Then Begin AsmOpSz(A.Sz, $C0); AsmModRM(N, A); AE(B.D); Exit; End;
  End;
  If (M = 'PUSH') And (NOps = 1) Then
  Begin
    If (A.K = 1) And (A.Sz <> 1) Then Begin If A.Sz = 2 Then AE($66); AE($50 + A.R); Exit; End;
    If A.K = 2 Then
    Begin
      If Fits8(A.D) Then Begin AE($6A); AE(A.D); End Else Begin AE($68); AE4(A.D); End;
      Exit;
    End;
    If A.K = 3 Then Begin If A.Sz = 2 Then AE($66); AE($FF); AsmModRM(6, A); Exit; End;
  End;
  If (M = 'POP') And (NOps = 1) Then
  Begin
    If (A.K = 1) And (A.Sz <> 1) Then Begin If A.Sz = 2 Then AE($66); AE($58 + A.R); Exit; End;
    If A.K = 3 Then Begin If A.Sz = 2 Then AE($66); AE($8F); AsmModRM(0, A); Exit; End;
  End;
  If (M = 'LEA') And (NOps = 2) And (A.K = 1) And (A.Sz <> 1) And (B.K = 3) Then
  Begin
    If A.Sz = 2 Then AE($66);
    AE($8D); AsmModRM(A.R, B); Exit;
  End;
  If ((M = 'MOVZX') Or (M = 'MOVSX')) And (NOps = 2) And (A.K = 1) And (A.Sz <> 1) And (B.K In [1, 3]) And (B.Sz In [1, 2]) Then
  Begin
    If A.Sz = 2 Then AE($66);
    AE($0F);
    If M = 'MOVZX' Then N := $B6 Else N := $BE;
    If B.Sz = 2 Then Inc(N);
    AE(N); AsmModRM(A.R, B); Exit;
  End;
  { sauts et appels : cible absolue (adresse, symbole) }
  If ((M = 'JMP') Or (M = 'CALL')) And (NOps = 1) Then
  Begin
    If A.K In [1, 3] Then
    Begin
      AE($FF);
      If M = 'JMP' Then AsmModRM(4, A) Else AsmModRM(2, A);
      Exit;
    End;
    If M = 'CALL' Then Begin AE($E8); AE4(A.D - (At + 5)); Exit; End;
    Rel := A.D - (At + 2);
    If Fits8(Rel) Then Begin AE($EB); AE(Rel); End Else Begin AE($E9); AE4(A.D - (At + 5)); End;
    Exit;
  End;
  If ((M = 'LOOP') Or (M = 'LOOPE') Or (M = 'LOOPZ') Or (M = 'LOOPNE') Or (M = 'LOOPNZ') Or (M = 'JECXZ')) And (NOps = 1) And (A.K = 2) Then
  Begin
    Rel := A.D - (At + 2);
    If Not Fits8(Rel) Then Begin AErr := T('saut trop loin (128 octets)', 'jump out of range (128 bytes)'); AsmLine := False; Exit; End;
    If M = 'LOOP' Then AE($E2) Else If (M = 'LOOPE') Or (M = 'LOOPZ') Then AE($E1)
    Else If M = 'JECXZ' Then AE($E3) Else AE($E0);
    AE(Rel);
    Exit;
  End;
  { Jcc et SETcc }
  If (Length(M) >= 2) And ((M[1] = 'J') Or (Copy(M, 1, 3) = 'SET')) Then
  Begin
    If M[1] = 'J' Then U := Copy(M, 2, 9) Else U := Copy(M, 4, 9);
    Cc := -1;
    For I := 0 To 29 Do If U = AsmCc[I] Then Cc := AsmCcV[I];
    If (Cc >= 0) And (M[1] = 'J') And (NOps = 1) And (A.K = 2) Then
    Begin
      Rel := A.D - (At + 2);
      If Fits8(Rel) Then Begin AE($70 + Cc); AE(Rel); End
      Else Begin AE($0F); AE($80 + Cc); AE4(A.D - (At + 6)); End;
      Exit;
    End;
    If (Cc >= 0) And (M[1] = 'S') And (NOps = 1) And (A.K In [1, 3]) And (A.Sz In [0, 1]) Then
    Begin
      AE($0F); AE($90 + Cc); AsmModRM(0, A); Exit;
    End;
  End;
  AsmLine := False;
  If AErr = '' Then
  Begin
    If (NOps = 2) And (A.K = 3) And (B.K = 2) And (AsmSize(A, B) = 0) Then
      AErr := T('taille inconnue : BYTE, WORD ou DWORD PTR', 'unknown size: BYTE, WORD or DWORD PTR')
    Else If (NOps = 2) And (A.K = 1) And (B.K = 1) And (A.Sz <> B.Sz) Then
      AErr := T('registres de tailles diff'#130'rentes', 'register sizes differ')
    Else AErr := T('instruction ou op'#130'randes non reconnues', 'unknown instruction or operands');
  End;
End;

{ assembler S a AsmAt et l'ecrire dans le programme }
Procedure AsmPut(S : String);
Var I : LongInt; H : String;
Begin
  If Not NeedStopped Then
  Begin
    AsmOn := False;
    Exit;
  End;
  If Not AsmLine(S, AsmAt) Then
  Begin
    CmdOut('CV1015 ' + T('Erreur d''assemblage : ', 'Assembly error: ') + AErr);
    Exit;
  End;
  If AN > 16 Then
  Begin
    CmdOut('CV1015 ' + T('Erreur d''assemblage : instruction trop longue', 'Assembly error: instruction too long'));
    Exit;
  End;
  If Not PokeMem(AsmAt, AN, AB) Then Exit;
  H := '';
  For I := 0 To AN - 1 Do H := H + Hex2(AB[I]);
  CmdOut(Hex8(AsmAt) + '  ' + PadR(H, 14) + ' ' + Trim(S));
  AsmAt := AsmAt + AN;
  Invalidate;
End;

{ commande A [adresse [instruction]] }
Procedure CmdAssemble;
Var S : String; A : LongInt;
Begin
  If Not NeedStopped Then Exit;
  A := Regs[rEIP];
  If AsmAt <> 0 Then A := AsmAt;
  If MoreArgs Then
  Begin
    S := NextArg;
    If Not EvalArg(S, A) Then Exit;
  End;
  AsmAt := A;
  If MoreArgs Then
  Begin
    AsmPut(RestArgs);
    Exit;
  End;
  AsmOn := True;
  CmdOut(T('Assemblage '#133' ', 'Assembling at ') + Hex8(AsmAt) + T(' (ligne vide : fin).', ' (empty line: end).'));
End;

{ ------------------------------------- RM, DI, DM, Z (demande 148) }

{ RM : registres MMX du programme arrete. MMi est la mantisse (64 bits
  bas) du registre physique Ri du coprocesseur ; l'image FNSAVE du noyau
  (KrnTaskCtl 71) range ST(0) a ST(7) a partir de l'octet 28, et
  ST(j) = R((TOP + j) mod 8), TOP etant les bits 11 a 13 du mot d'etat }
Procedure CmdMmx;
Var I, J, K, Top : LongInt; S : String;
Begin
  If Not NeedStopped Then Exit;
  ReadFpu;
  If Not FpuOk Then
  Begin
    CmdOut('CV0104 ' + T('Etat du coprocesseur illisible (KrnTaskCtl 71).', 'Coprocessor state unreadable (KrnTaskCtl 71).'));
    Exit;
  End;
  Top := (FpuW(4) Shr 11) And 7;
  For I := 0 To 7 Do
  Begin
    J := (I - Top + 8) And 7;
    S := 'MM' + Chr(48 + I) + ' = ';
    For K := 7 DownTo 0 Do S := S + Hex2(Fpu[28 + J * 10 + K]);
    S := S + '   (ST(' + Chr(48 + J) + '))';
    CmdOut(S);
  End;
End;

{ DI : vecteurs d'interruption d'OS2-Zero. Pas de table d'interruptions
  du DOS pour un programme 32 bits : on montre la table IDT du processeur
  (SIDT ; les programmes s'executent en anneau 0) : selecteur, adresse du
  gestionnaire, type de porte, et le nom de l'exception (00h a 13h) ou de
  l'IRQ (20h a 2Fh, controleur 8259 reprogramme par le noyau) }
Var
  IdtR : Array[0..7] Of Byte;

Function VecName(V : LongInt) : String;
Const
  ExcN : Array[0..19] Of String[28] = ('Division par z'#130'ro', 'Pas '#133' pas (TF, DR0-DR3)', 'NMI',
    'Point d''arr'#136't (INT 3)', 'D'#130'bordement (INTO)', 'BOUND', 'Code invalide', 'Coprocesseur absent',
    'Faute double', 'Segment du coprocesseur', 'TSS invalide', 'Segment absent', 'Faute de pile',
    'Protection g'#130'n'#130'rale', 'Faute de page', '(r'#130'serv'#130')', 'Erreur du coprocesseur',
    'Alignement', 'Machine Check', 'Exception SIMD');
  ExcE : Array[0..19] Of String[25] = ('Divide error', 'Single step (TF, DR0-DR3)', 'NMI',
    'Breakpoint (INT 3)', 'Overflow (INTO)', 'BOUND', 'Invalid opcode', 'No coprocessor',
    'Double fault', 'Coprocessor segment', 'Invalid TSS', 'Segment not present', 'Stack fault',
    'General protection', 'Page fault', '(reserved)', 'Coprocessor error',
    'Alignment check', 'Machine check', 'SIMD exception');
Begin
  If V <= 19 Then
  Begin
    If Language = _English Then VecName := ExcE[V] Else VecName := ExcN[V];
  End
  Else If (V >= $20) And (V <= $2F) Then VecName := 'IRQ ' + IStr(V - $20)
  Else VecName := '';
End;

Procedure CmdIdt;
Var S : String; V, N, I, Base, Lim, P, Off, Sel, Ty : LongInt; Q : PByte; E : Array[0..7] Of Byte;
Begin
  V := 0; N := 32;
  If MoreArgs Then
  Begin
    S := NextArg;
    If Not EvalArg(S, V) Then Exit;
    N := 1;
    If MoreArgs Then
    Begin
      S := NextArg;
      If Not EvalArg(S, N) Then Exit;
    End;
  End;
  asm
    sidt IdtR
  end;
  Lim := IdtR[0] Or (IdtR[1] Shl 8);
  Base := IdtR[2] Or (IdtR[3] Shl 8) Or (IdtR[4] Shl 16) Or (IdtR[5] Shl 24);
  CmdOut(T('Table IDT ', 'IDT ') + Hex8(Base) + T(', limite ', ', limit ') + Hex4(Lim) +
         T(' (vecteurs du noyau d''OS2-Zero)', ' (OS2-Zero kernel vectors)'));
  For I := V To V + N - 1 Do
  Begin
    If (I < 0) Or (I > 255) Or (I * 8 + 7 > Lim) Then Break;
    Q := Pointer(Base + I * 8);
    For P := 0 To 7 Do Begin E[P] := Q^; Inc(Q); End;
    Off := E[0] Or (E[1] Shl 8) Or (E[6] Shl 16) Or (E[7] Shl 24);
    Sel := E[2] Or (E[3] Shl 8);
    Ty := E[5];
    If (Ty And $80) = 0 Then S := T('absent', 'not present')
    Else If (Ty And $0F) = $0E Then S := T('interruption', 'interrupt')
    Else If (Ty And $0F) = $0F Then S := T('trappe', 'trap')
    Else S := '?';
    If (Ty And $0F) = $05 Then S := T('t'#131'che', 'task');
    CmdOut('  ' + Hex2(I) + 'h  ' + Hex4(Sel) + ':' + Hex8(Off) + '  ' + PadR(S, 12) + ' ' + VecName(I));
  End;
End;

{ DM : blocs de memoire du programme (equivalent OS2-Zero de la chaine
  des MCB du DOS) : image du programme et ses sections (en-tete PE lu
  dans sa memoire), modules (DLL) charges, pile (ESP) }
Procedure CmdMemMap;
Var Pe, NSec, OptSz, I, Va, Vs, Ch, K : LongInt; Nm, Fl : String; Hd : Array[0..39] Of Byte;
Begin
  If Not NeedStopped Then Exit;
  CmdOut(T('Blocs de m'#130'moire du programme (fen'#136'tre de 4 Mo '#133' 00400000h) :', 'Program memory blocks (4 MB window at 00400000h):'));
  CmdOut('  ' + Hex8(ImgBase) + '-' + Hex8(ImgBase + ImgSize - 1) + '  ' + PadR(ModName, 12) + T(' image du programme', ' program image'));
  Pe := PrL(ImgBase + $3C);
  If (Pe > 0) And (Pe < $1000) And (PrW(ImgBase + Pe) = $4550) Then
  Begin
    NSec := PrW(ImgBase + Pe + 6);
    OptSz := PrW(ImgBase + Pe + 20);
    For I := 0 To MinL(NSec, 16) - 1 Do
    Begin
      If ReadMem(ImgBase + Pe + 24 + OptSz + I * 40, 40, LongInt(@Hd)) <> 40 Then Break;
      Nm := '';
      For K := 0 To 7 Do If Hd[K] <> 0 Then Nm := Nm + Chr(Hd[K]);
      Vs := Hd[8] Or (Hd[9] Shl 8) Or (Hd[10] Shl 16) Or (Hd[11] Shl 24);
      Va := Hd[12] Or (Hd[13] Shl 8) Or (Hd[14] Shl 16) Or (Hd[15] Shl 24);
      Ch := Hd[36] Or (Hd[37] Shl 8) Or (Hd[38] Shl 16) Or (Hd[39] Shl 24);
      Fl := '';
      If (Ch And $20000000) <> 0 Then Fl := Fl + T('ex'#130'cution ', 'execute ');
      If (Ch And $40000000) <> 0 Then Fl := Fl + T('lecture ', 'read ');
      If (Ch And $80000000) <> 0 Then Fl := Fl + T(#130'criture', 'write');
      CmdOut('    ' + Hex8(ImgBase + Va) + '-' + Hex8(ImgBase + Va + MaxL(Vs, 1) - 1) + '  ' + PadR(Nm, 10) + Fl);
    End;
  End;
  For I := 0 To ModN - 1 Do
    If ModBase[I] <> ImgBase Then
      CmdOut('  ' + Hex8(ModBase[I]) + '           ' + PadR(ModNm[I], 12) + T(' module (DLL partag'#130'e)', ' module (shared DLL)'));
  CmdOut('  ' + Hex8(Regs[rESP]) + '           ' + PadR(T('pile', 'stack'), 12) + ' ESP, EBP = ' + Hex8(Regs[rEBP]));
End;

{ Z adresse [valeur] : mettre a zero (ou a la valeur) le double mot }
Procedure CmdZero;
Var S : String; A, V : LongInt;
Begin
  If Not NeedStopped Then Exit;
  If Not MoreArgs Then
  Begin
    CmdOut('CV1011 ' + T('Erreur : adresse attendue.', 'Error: address expected.'));
    Exit;
  End;
  S := NextArg;
  If Not EvalArg(S, A) Then Exit;
  V := 0;
  If MoreArgs Then
  Begin
    S := RestArgs;
    If Not EvalArg(S, V) Then Exit;
  End;
  If PokeMem(A, 4, V) Then CmdOut(Hex8(A) + ' = ' + ValueStr(V));
End;

Function IsExecCmd(W : String) : Boolean;
Begin
  IsExecCmd := (W = 'G') Or (W = 'T') Or (W = 'P') Or (W = 'PR');
End;

Function KnownCmd(W : String) : Boolean;
Const
  Extra : Array[0..9] Of String[4] = ('DA', 'DS', 'EB', 'EA', 'EW', 'ED', 'W?', 'Y', 'R', 'W');
Var I : LongInt;
Begin
  KnownCmd := True;
  For I := 0 To NCommand - 1 Do If CommandList[I] = W Then Exit;
  For I := 0 To 9 Do If Extra[I] = W Then Exit;
  KnownCmd := False;
End;

Procedure ExecOne(S : String; Echo : Boolean);
Var W, A1 : String; K, V, N, I, P : LongInt;
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If Echo Then CmdOut('>' + S);
  { mot de la commande : lettres (et ?), raccourci au plus long connu }
  K := 1;
  While (K <= Length(S)) And (((UpCase(S[K]) >= 'A') And (UpCase(S[K]) <= 'Z')) Or ((S[K] = '?') And (K > 1))) Do Inc(K);
  W := UpStr(Copy(S, 1, K - 1));
  While (Length(W) > 1) And Not KnownCmd(W) Do Delete(W, Length(W), 1);
  If W = '' Then W := S[1];
  CS := S; CP := Length(W) + 1;
  If HistOn And Not Replaying And IsExecCmd(W) And (HistN < MaxHist) Then
  Begin
    Hist[HistN] := Copy(S, 1, 60);
    Inc(HistN);
  End;
  If W = 'G' Then
  Begin
    If Not NeedStopped Then Exit;
    A1 := NextArg;
    If (A1 <> '') And (A1[1] = '=') Then
    Begin
      If Not EvalArg(Copy(A1, 2, 255), V) Then Exit;
      SetReg(rEIP, V);
      A1 := NextArg;
    End;
    V := -1;
    If A1 <> '' Then
      If Not EvalArg(A1, V) Then Exit;
    DoGo(V, True);
  End
  Else If (W = 'T') Or (W = 'P') Then
  Begin
    N := 1;
    If MoreArgs Then
      If Not EvalArg(NextArg, N) Then Exit;
    If N < 1 Then N := 1;
    For I := 1 To N Do
    Begin
      DoStep(W = 'T');
      If (DState <> 2) Or ((LastEv <> 1) And (LastEv <> 3)) Then Break;
      If (LastEv = 3) And (I < N) Then Break;
    End;
  End
  Else If W = 'PR' Then DoReturn
  Else If W = 'BP' Then CmdBp
  Else If (W = 'BC') Or (W = 'BD') Or (W = 'BE') Then CmdBpList(W[2])
  Else If W = 'BL' Then
  Begin
    If BpN = 0 Then CmdOut(T('Aucun point d''arr'#136't.', 'No breakpoints.'));
    For I := 0 To BpN - 1 Do CmdOut(BpLine(I));
  End
  Else If W = 'D' Then
  Begin
    Case MemFmt Of
      1 : CmdDump('A');
      2 : CmdDump('W');
      3 : CmdDump('D');
      4 : CmdDump('S');
      5 : CmdDump('L');
    Else CmdDump('B');
    End;
  End
  Else If (W = 'DB') Or (W = 'DA') Or (W = 'DW') Or (W = 'DD') Or (W = 'DS') Or (W = 'DL') Then CmdDump(W[2])
  Else If (W = 'E') Or (W = 'EB') Then CmdEnter('B')
  Else If (W = 'EA') Or (W = 'EW') Or (W = 'ED') Then CmdEnter(W[2])
  Else If (W = 'F') Or (W = 'M') Or (W = 'C') Or (W = 'S') Then CmdBlock(W[1])
  Else If W = 'R' Then CmdRegs
  Else If W = 'U' Then CmdUnasm
  Else If (W = '7') Or (W = 'RN') Or (W = 'RNR') Then
  Begin
    If Not NeedStopped Then Exit;
    For I := 0 To 12 Do CmdOut(FpuLine(I));
  End
  Else If W = '?' Then
  Begin
    A1 := RestArgs;
    If A1 = '' Then CmdHelp('')
    Else If EvalArg(A1, V) Then CmdOut(ValueStr(V));
  End
  Else If W = 'W?' Then AddWatch(RestArgs)
  Else If W = 'W' Then
  Begin
    If WatchN = 0 Then CmdOut(T('Aucune expression surveill'#130'e.', 'No watch expressions.'));
    For I := 0 To WatchN - 1 Do CmdOut(WatchText(I));
  End
  Else If W = 'Y' Then
  Begin
    A1 := RestArgs;
    If A1 = '*' Then
    Begin
      WatchN := 0;
      WOpen[wWat] := False;
    End
    Else If EvalArg(A1, V) Then DelWatch(V);
  End
  Else If W = 'K' Then
  Begin
    If Not NeedStopped Then Exit;
    BuildCalls;
    For I := 0 To CallN - 1 Do
      CmdOut(PadL(IStr(I), 2) + '  ' + AddrStr(CallA[I]) + '  ' + SymNear(CallA[I], $100000));
  End
  Else If W = 'L' Then
  Begin
    A1 := NextArg;
    If A1 <> '' Then
    Begin
      ExePath := A1;
      ExeArgs := RestArgs;
      FreeSource;
    End;
    If LoadProgram Then CmdOut(T('Programme charg'#130' : ', 'Program loaded: ') + UpStr(ExePath));
  End
  Else If W = 'N' Then
  Begin
    A1 := RestArgs;
    If A1 = '' Then CmdOut(T('Base : ', 'Radix: ') + IStr(Radix))
    Else If (A1 = '8') Or (A1 = '10') Or (A1 = '16') Then
    Begin
      Val(A1, Radix, I);
      CmdOut(T('Base : ', 'Radix: ') + A1);
    End
    Else CmdOut('CV1011 ' + T('Erreur : base 8, 10 ou 16.', 'Error: radix 8, 10 or 16.'));
  End
  Else If W = 'V' Then
  Begin
    A1 := RestArgs;
    If SrcN = 0 Then
    Begin
      CmdOut('CV0103 ' + T('Pas de fichier source (Fichier, Ouvrir la source).', 'No source file (File, Open Source).'));
      Exit;
    End;
    SrcMode := 0;
    If A1 = '' Then
    Begin
      If DState = 2 Then CodeShow(Regs[rEIP]);
    End
    Else If A1[1] = '.' Then
    Begin
      Val(Copy(A1, 2, 255), V, I);
      If (I = 0) And (V > 0) Then
      Begin
        SrcCur := MinL(V - 1, SrcN - 1);
        SrcTop := MaxL(0, SrcCur - 2);
      End;
    End
    Else
    Begin
      K := SymLookup(A1);
      If (K >= 0) And (LineOfAddr(SymA[K]) >= 0) Then
      Begin
        SrcCur := LineOfAddr(SymA[K]);
        SrcTop := MaxL(0, SrcCur - 2);
      End
      Else CmdOut('CV1011 ' + T('Erreur : proc'#130'dure inconnue ', 'Error: unknown procedure ') + A1);
    End;
    WOpen[wSrc] := True;
  End
  Else If W = 'X' Then ListSymbols(RestArgs)
  Else If W = 'XO' Then
  Begin
    A1 := RestArgs;
    N := LoadMap(A1);
    If N > 0 Then
    Begin
      SortSyms;
      MapSource;
      MapOk := True;
      CmdOut(IStr(N) + T(' symboles lus dans ', ' symbols read from ') + UpStr(A1));
    End
    Else CmdOut('CV1012 ' + T('Erreur : carte illisible ', 'Error: cannot read map ') + A1);
  End
  Else If (W = 'I') Or (W = 'IW') Or (W = 'ID') Then
  Begin
    If Not EvalArg(RestArgs, P) Then Exit;
    If W = 'I' Then N := 1 Else If W = 'IW' Then N := 2 Else N := 4;
    V := PortIn(P And $FFFF, N);
    If N = 1 Then CmdOut(Hex2(V)) Else If N = 2 Then CmdOut(Hex4(V)) Else CmdOut(Hex8(V));
  End
  Else If (W = 'O') Or (W = 'OW') Or (W = 'OD') Then
  Begin
    If Not EvalArg(NextArg, P) Then Exit;
    If Not EvalArg(NextArg, V) Then Exit;
    If W = 'O' Then N := 1 Else If W = 'OW' Then N := 2 Else N := 4;
    PortOut(P And $FFFF, V, N);
  End
  Else If W = 'TM' Then
  Begin
    A1 := RestArgs;
    If (A1 = '0') Or (A1 = '1') Or (A1 = '2') Then TraceSpeed := Ord(A1[1]) - 48;
    CmdOut(T('Vitesse de tra'#135'age : ', 'Trace speed: ') + IStr(TraceSpeed));
  End
  Else If W = 'MD' Then
  Begin
    A1 := RestArgs;
    If (A1 <> '') And (A1[1] >= '0') And (A1[1] <= '5') Then MemFmt := Ord(A1[1]) - 48;
    WOpen[wMem] := True;
  End
  Else If W = 'MC' Then CmdOut(T('Coprocesseur : celui du processeur (pas d'''#130'mulation).', 'Coprocessor: the processor''s own (no emulation).'))
  Else If (W = 'H') Then CmdHelp(RestArgs)
  Else If (W = 'Q') Or (W = 'QUIT') Or (W = 'EXIT') Then Quit := True
  Else If W = 'A' Then CmdAssemble
  Else If W = 'RM' Then CmdMmx
  Else If W = 'DI' Then CmdIdt
  Else If W = 'DM' Then CmdMemMap
  Else If W = 'Z' Then CmdZero
  Else If W = 'DX' Then
  Begin
    { pas de memoire EMS ni XMS pour un programme 32 bits : toute sa memoire
      est dans son espace d'adresses (D, DB, DD...) }
    CmdOut('CV0104 ' + T('Avertissement : pas de m'#130'moire EMS/XMS sous OS2-Zero (mod'#138'le plat 32 bits) :',
                         'Warning: no EMS/XMS memory in OS2-Zero (flat 32-bit model):'));
    CmdOut('       ' + T('toute la m'#130'moire du programme se lit par D adresse ; DM montre ses blocs.',
                         'all program memory is read with D address; DM shows its blocks.'));
  End
  Else If W = '.' Then
  Begin
    If NeedStopped Then CodeShow(Regs[rEIP]);
  End
  Else If W = '@' Then Invalidate
  Else If W = '\' Then
  Begin
    If Not TestMode Then
    Begin
      ShowUserScreen;
      Repeat
        Dummy := DosSleep(10);
      Until PeekEvent And ((EvType = 1) Or (EvMk = 1));
      Invalidate;
    End;
  End
  Else If W = '!' Then DoShell
  Else CmdOut('CV1010 ' + T('Commande inconnue : ', 'Unknown command: ') + W);
End;

{ plusieurs commandes separees par ; }
Procedure DoCommand(S : String; Echo : Boolean);
Var I : LongInt; Q : Boolean; Part : String;
Begin
  { mode assemblage (A) : la ligne est une instruction ; vide : fin }
  If AsmOn Then
  Begin
    If Trim(S) = '' Then
    Begin
      AsmOn := False;
      Exit;
    End;
    AsmPut(S);
    Exit;
  End;
  Part := ''; Q := False;
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '''' Then Q := Not Q;
    If (S[I] = ';') And Not Q Then
    Begin
      ExecOne(Part, Echo);
      Part := '';
      If Quit Then Exit;
    End
    Else Part := Part + S[I];
  End;
  ExecOne(Part, Echo);
End;


{ ==================================================================== }
{ Commandes des menus                                                  }
{ ==================================================================== }

Function ClipLen : LongInt;
Begin
  If TestMode Then ClipLen := 0 Else ClipLen := KDbg(141, 0, 0, 0);
End;

Function ItemEnabled(Id : LongInt) : Boolean;
Begin
  Case Id Of
    cmUndo : ItemEnabled := UndoKind <> 0;
    cmPaste : ItemEnabled := ClipLen > 0;
    cmRestart, cmArgs : ItemEnabled := True;
    cmAnimate : ItemEnabled := DState = 2;
    cmUndoHist, cmReplay : ItemEnabled := (HistN > 0) And (ExePath <> '');
    cmDelWatch : ItemEnabled := WatchN > 0;
    cmEditBp : ItemEnabled := BpN > 0;
    cmOptNative : ItemEnabled := False;
    cmFindNext : ItemEnabled := FindStr <> '';
    cmVMax, cmVSize, cmVClose : ItemEnabled := (Act >= 0) And WOpen[Act];
    cmFindLabel : ItemEnabled := SymN > 0;
    cmOpenMod : ItemEnabled := ModN > 0;
  Else ItemEnabled := True;
  End;
End;

Function ItemChecked(Id : LongInt) : Boolean;
Begin
  Case Id Of
    cmVSource : ItemChecked := WOpen[wSrc];
    cmVMemory : ItemChecked := WOpen[wMem];
    cmVReg : ItemChecked := WOpen[wReg];
    cmV8087 : ItemChecked := WOpen[w87];
    cmVLocal : ItemChecked := WOpen[wLoc];
    cmVWatch : ItemChecked := WOpen[wWat];
    cmVCommand : ItemChecked := WOpen[wCmd];
    cmVHelp : ItemChecked := WOpen[wHlp];
    cmVMax : ItemChecked := MaxWin >= 0;
    cmHistory : ItemChecked := HistOn;
    cmOptHScroll : ItemChecked := OptHScroll;
    cmOptCase : ItemChecked := OptCase;
    cmOpt386 : ItemChecked := Opt386;
    cmOptSwap : ItemChecked := OptSwap;
    cmOptNative : ItemChecked := True;
  Else ItemChecked := False;
  End;
End;

Function HelpTopicOf(W : LongInt) : String;
Begin
  Case W Of
    wCmd : HelpTopicOf := 'Commandes';
    w87 : HelpTopicOf := '8087';
    wHlp : HelpTopicOf := 'Aide sur l''aide';
  Else HelpTopicOf := 'Fen'#136'tres';
  End;
End;

Procedure OpenWin(K : LongInt);
Begin
  WOpen[K] := True;
  Act := K;
  If MaxWin >= 0 Then MaxWin := K;
End;

Procedure CloseWin(K : LongInt);
Var I : LongInt;
Begin
  If (K < 0) Or Not WOpen[K] Then Exit;
  WOpen[K] := False;
  If MaxWin = K Then MaxWin := -1;
  If Act = K Then
  Begin
    Act := -1;
    For I := 0 To 6 Do If WOpen[WOrder[I]] Then Act := WOrder[I];
    If (Act < 0) And WOpen[wReg] Then Act := wReg;
  End;
End;

Procedure NextWin(Dir : LongInt);
Var Ord8 : Array[0..7] Of LongInt; I, K, N : LongInt;
Begin
  For I := 0 To 6 Do Ord8[I] := WOrder[I];
  Ord8[7] := wReg;
  K := 0;
  For I := 0 To 7 Do If Ord8[I] = Act Then K := I;
  N := 0;
  Repeat
    K := (K + Dir + 8) Mod 8;
    Inc(N);
  Until WOpen[Ord8[K]] Or (N > 8);
  If WOpen[Ord8[K]] Then
  Begin
    Act := Ord8[K];
    If MaxWin >= 0 Then MaxWin := Act;
  End;
  RegEdit := '';
End;

{ texte de la ligne du curseur de la fenetre active (Copier) }
Function CursorText : String;
Var I : LongInt;
Begin
  CursorText := '';
  Case Act Of
    wSrc :
      If EffMode = 0 Then CursorText := SrcLine(SrcCur)
      Else
      Begin
        BuildLines(MaxL(1, WRows[wSrc]));
        For I := 0 To LnN - 1 Do If (LnKind[I] = 0) And (LnA[I] = CodeCur) Then CursorText := LnTxt[I];
      End;
    wCmd :
      If CmdLine <> '' Then CursorText := CmdLine
      Else If CmdN > 0 Then CursorText := CmdLines[CmdN - 1];
    wWat : If WatCur < WatchN Then CursorText := WatchText(WatCur);
    wReg : If (RegCur < 10) And (DState = 2) Then CursorText := RName[RShow[RegCur]] + ' = ' + Hex8(Regs[RShow[RegCur]]);
    wMem : CursorText := Hex8(MemCur);
    w87 : CursorText := FpuLine(5);
    wLoc : If LocN > 0 Then CursorText := LocTxt[MinL(LocTop, LocN - 1)];
  End;
End;

Procedure DoCopy;
Var S : String;
Begin
  S := CursorText;
  If S = '' Then Exit;
  If Not TestMode Then Dummy := KDbg(140, LongInt(@S[1]), Length(S), 0);
  StatusMsg := T('Copi'#130' : ', 'Copied: ') + Copy(S, 1, 60);
End;

Procedure DoPaste;
Var B : Array[0..1023] Of Char; N, I : LongInt;
Begin
  N := ClipLen;
  If N <= 0 Then Exit;
  If N > 1000 Then N := 1000;
  FillChar(B, SizeOf(B), 0);
  Dummy := KDbg(141, LongInt(@B), 1020, 0);
  OpenWin(wCmd);
  For I := 0 To N - 1 Do
  Begin
    If (B[I] = #13) Or (B[I] = #10) Or (B[I] = #0) Then Break;
    If Length(CmdLine) < 99 Then
    Begin
      Insert(B[I], CmdLine, CmdPos + 1);
      Inc(CmdPos);
    End;
  End;
End;

Procedure DoShell;
Var Obj : Array[0..63] Of Byte; Res : Array[0..1] Of LongInt; Arg : Array[0..15] Of Byte; Nm : Array[0..79] Of Byte;
  P : String; K, Rc : LongInt;
Begin
  If TestMode Then Exit;
  P := GetEnv('COMSPEC');
  If P = '' Then P := 'C:\CMD.EXE';
  For K := 1 To Length(P) Do Nm[K - 1] := Ord(P[K]);
  Nm[Length(P)] := 0;
  Arg[0] := Ord('C'); Arg[1] := Ord('M'); Arg[2] := Ord('D'); Arg[3] := 0; Arg[4] := 0; Arg[5] := 0;
  ShowUserScreen;
  MouseDone;
  Hcon := 0; HconT := 0;
  WriteLn;
  WriteLn(T('Zero CodeView : tapez EXIT pour revenir au d'#130'bogueur.', 'Zero CodeView: type EXIT to return to the debugger.'));
  Rc := DosExecPgm(LongInt(@Obj), 64, 0, LongInt(@Arg), 0, LongInt(@Res), LongInt(@Nm));
  If Rc <> 0 Then CmdOut('CV1001 ' + T('Erreur : impossible de lancer ', 'Error: cannot start ') + P + ' (' + IStr(Rc) + ')');
  SaveUserScreen;
  Invalidate;
End;

{ Fichier, Imprime : contenu d'une fenetre dans un fichier }
Procedure DoPrint;
Var K, KF, KA, R, I, Y, N, Rd : LongInt; F : Text; Nm, S : String; Buf : Array[0..15] Of Byte;
Begin
  DlgBegin;
  DlgInit(T('Imprime', 'Print'), 52, 15);
  DlgHelpTopic := 'Fichier';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Contenu :', 'Contents:'));
  Dummy := AddRadio(4, 2, 1, T('~Source (64 lignes)', '~Source (64 lines)'), True);
  Dummy := AddRadio(4, 3, 1, T('~M'#130'moire (256 octets)', '~Memory (256 bytes)'), False);
  Dummy := AddRadio(4, 4, 1, T('~Registres et coprocesseur', '~Registers and coprocessor'), False);
  Dummy := AddRadio(4, 5, 1, T('~Commande (toute la fen'#136'tre)', '~Command (whole window)'), False);
  Dummy := AddCtl(ckLabel, 2, 7, 0, T('~Fichier :', '~File:'));
  KF := AddInput(13, 7, 36, 'CV.LST');
  KA := AddCheck(2, 9, T('~Ajouter '#133' la fin du fichier', '~Append to the file'), False);
  AddOkCancel(12, True);
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  Nm := Trim(CText[KF]);
  K := RadioOf(1);
  Assign(F, Nm);
  If (CChk[KA] <> 0) And FileExists(Nm) Then Append(F) Else Rewrite(F);
  If IOResult <> 0 Then
  Begin
    ErrBox(T('Impossible d'''#130'crire ', 'Cannot write ') + Nm);
    Exit;
  End;
  WriteLn(F, 'Zero CodeView - ', ModName);
  Case K Of
    0 :
      If EffMode = 0 Then
      Begin
        For I := SrcTop To MinL(SrcN - 1, SrcTop + 63) Do WriteLn(F, PadL(IStr(I + 1), 5), ':  ', SrcLine(I));
      End
      Else If DState = 2 Then
      Begin
        BuildLines(MinL(64, MaxRows));
        For I := 0 To LnN - 1 Do WriteLn(F, LnTxt[I]);
      End;
    1 :
      If DState = 2 Then
        For Y := 0 To 15 Do
        Begin
          Rd := ReadSafe(MemAddr + Y * 16, 16, LongInt(@Buf));
          S := Hex8(MemAddr + Y * 16) + ' ';
          For I := 0 To 15 Do If I < Rd Then S := S + Hex2(Buf[I]) + ' ' Else S := S + '?? ';
          WriteLn(F, S);
        End;
    2 :
      Begin
        If DState = 2 Then
        Begin
          For I := 0 To 9 Do WriteLn(F, RName[RShow[I]], ' = ', Hex8(Regs[RShow[I]]));
          WriteLn(F, FlagsLine(Regs[rEFL], 0), ' ', FlagsLine(Regs[rEFL], 4));
        End;
        For I := 0 To 12 Do WriteLn(F, FpuLine(I));
      End;
  Else
    For I := 0 To CmdN - 1 Do WriteLn(F, CmdLines[I]);
  End;
  Close(F);
  N := IOResult;
  CmdOut(T('Imprim'#130' dans ', 'Printed to ') + UpStr(Nm));
End;

{ Fichier, Ouvrir le module }
Procedure DoOpenModule;
Var K, L, R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Ouvrir le module', 'Open Module'), 44, 15);
  NLI := 0;
  For K := 0 To ModN - 1 Do Dummy := Ord(ListAdd(PadR(ModNm[K], 14) + Hex8(ModBase[K])));
  L := AddList(3, 2, 37, 9);
  AddOkCancel(13, False);
  Focus := L;
  R := DlgRun;
  K := CChk[L];
  DlgEnd;
  If (R = idCancel) Or (K < 0) Or (K >= ModN) Then Exit;
  If SrcMode = 0 Then SrcMode := 2;
  If ModBase[K] = ImgBase Then CodeShow(CodeLo) Else CodeShow(ModBase[K]);
  OpenWin(wSrc);
End;

Procedure DoOpenSource;
Var Nm : String;
Begin
  Nm := '';
  If FileDialog(T('Ouvrir la source', 'Open Source'), '*.PAS', Nm) Then
  Begin
    If LoadSource(Nm) Then
    Begin
      MapSource;
      SrcMode := 0;
      OpenWin(wSrc);
      If DState = 2 Then CodeShow(Regs[rEIP]);
    End
    Else ErrBox(T('Impossible de lire ', 'Cannot read ') + Nm);
  End;
End;

{ recherche d'un texte : dans le source (mode Source), sinon dans la
  memoire du programme a partir de la fenetre Memoire }
Procedure FindText(Again : Boolean);
Var I, K, A, N, J, Got : LongInt; U, L : String; Buf : Array[0..4095] Of Byte;
Begin
  If FindStr = '' Then Exit;
  If FindCase Then U := FindStr Else U := UpStr(FindStr);
  If (EffMode = 0) And (SrcN > 0) Then
  Begin
    For K := 1 To SrcN Do
    Begin
      I := (SrcCur + K) Mod SrcN;
      If FindCase Then L := SrcLine(I) Else L := UpStr(SrcLine(I));
      If Pos(U, L) > 0 Then
      Begin
        SrcCur := I;
        If (SrcCur < SrcTop) Or (SrcCur >= SrcTop + MaxL(1, WRows[wSrc])) Then SrcTop := MaxL(0, SrcCur - 2);
        Exit;
      End;
    End;
    CmdOut(T('Introuvable : ', 'Not found: ') + FindStr);
    Exit;
  End;
  If Not NeedStopped Then Exit;
  A := MemCur + 1;
  If A < ImgBase Then A := ImgBase;
  While A < ImgBase + ImgSize Do
  Begin
    Got := ReadSafe(A, 4096, LongInt(@Buf));
    If Got <= 0 Then Break;
    N := Length(U);
    For I := 0 To Got - N Do
    Begin
      J := 0;
      While (J < N) And ((Chr(Buf[I + J]) = U[J + 1]) Or (Not FindCase And (UpCase(Chr(Buf[I + J])) = U[J + 1]))) Do Inc(J);
      If J = N Then
      Begin
        MemCur := A + I; MemAddr := (MemCur Div 16) * 16;
        WOpen[wMem] := True;
        CmdOut(T('Trouv'#130' '#133' ', 'Found at ') + Hex8(MemCur) + ' ' + SymNear(MemCur, $1000));
        Exit;
      End;
    End;
    A := A + Got - N + 1;
  End;
  CmdOut(T('Introuvable : ', 'Not found: ') + FindStr);
End;

Procedure DoFind;
Var K, KC, R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Recherche', 'Find'), 54, 9);
  DlgHelpTopic := 'Recherche';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('~Texte :', '~Text:'));
  K := AddInput(12, 1, 39, FindStr);
  KC := AddCheck(2, 3, T('~Respecter les majuscules', '~Match case'), FindCase);
  AddOkCancel(6, True);
  Focus := K;
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  FindStr := CText[K];
  FindCase := CChk[KC] <> 0;
  FindText(False);
End;

Var
  ClickCol : LongInt;

{ Recherche, Selectionne le texte : le mot sous le curseur (ou la cible
  de l'instruction en mode assembleur) }
Procedure DoFindSel;
Var S : String; I, J : LongInt;
Begin
  If EffMode = 0 Then
  Begin
    S := SrcLine(SrcCur);
    I := ClickCol + 1;
    If (I < 1) Or (I > Length(S)) Or Not IsIdCh(S[I], False) Then
    Begin
      I := 1;
      While (I <= Length(S)) And Not IsIdCh(S[I], True) Do Inc(I);
    End;
    While (I > 1) And IsIdCh(S[I - 1], False) Do Dec(I);
    J := I;
    While (J <= Length(S)) And IsIdCh(S[J], False) Do Inc(J);
    If J > I Then
    Begin
      FindStr := Copy(S, I, J - I);
      FindText(False);
    End;
    Exit;
  End;
  If (DState = 2) And CodeAt(CodeCur) Then
  Begin
    Dummy := Disasm(CodeCur);
    If DTarget <> 0 Then CodeShow(DTarget);
  End;
End;

Procedure DoFindLabel;
Var I, L, R, K : LongInt; Idx : Array[0..MaxList - 1] Of LongInt;
Begin
  DlgBegin;
  DlgInit(T(#144'tiquette/Fonction', 'Label/Function'), 56, 18);
  DlgHelpTopic := 'Symboles';
  NLI := 0;
  For I := 0 To SymN - 1 Do
    If SymC[I] And ((SymA[I] >= ImgBase) And (SymA[I] < ImgBase + ImgSize) Or (Pos('.', SymS[I]) > 0)) Then
      If NLI < MaxList Then
      Begin
        Idx[NLI] := I;
        Dummy := Ord(ListAdd(PadR(SymS[I], 36) + ' ' + Hex8(SymA[I])));
      End;
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Symboles (une lettre : le suivant qui commence par elle) :', 'Symbols:'));
  L := AddList(3, 3, 49, 11);
  AddOkCancel(16, False);
  Focus := L;
  R := DlgRun;
  K := CChk[L];
  DlgEnd;
  If (R = idCancel) Or (K < 0) Or (K >= NLI) Then Exit;
  K := Idx[K];
  If (EffMode = 0) And (LineOfAddr(SymA[K]) >= 0) Then
  Begin
    SrcCur := LineOfAddr(SymA[K]);
    SrcTop := MaxL(0, SrcCur - 2);
  End
  Else
  Begin
    If SrcMode = 0 Then SrcMode := 2;
    CodeShow(SymA[K]);
  End;
  OpenWin(wSrc);
End;

Procedure DoArgs;
Var KP, KA, R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Fixe les param'#138'tres d''ex'#130'cution', 'Set Runtime Arguments'), 60, 10);
  DlgHelpTopic := 'Ex'#130'cute';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('~Programme :', '~Program:'));
  KP := AddInput(16, 1, 41, ExePath);
  Dummy := AddCtl(ckLabel, 2, 3, 0, T('~Arguments :', '~Arguments:'));
  KA := AddInput(16, 3, 41, ExeArgs);
  Dummy := AddCtl(ckText, 2, 5, 0, T('Le programme est relanc'#130' (Red'#130'marre).', 'The program is restarted (Restart).'));
  AddOkCancel(7, True);
  Focus := KA;
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  If UpStr(Trim(CText[KP])) <> UpStr(ExePath) Then FreeSource;
  ExePath := Trim(CText[KP]);
  ExeArgs := Trim(CText[KA]);
  If LoadProgram Then CmdOut(T('Programme charg'#130' : ', 'Program loaded: ') + UpStr(ExePath) + ' ' + ExeArgs);
End;

Procedure DoReplay(Undo : Boolean);
Var I, N : LongInt;
Begin
  N := HistN;
  If Undo And (N > 0) Then Dec(N);
  HistN := N;
  If Not LoadProgram Then Exit;
  Replaying := True;
  CmdOut(T('Historique : ', 'History: ') + IStr(N) + T(' commandes rejou'#130'es', ' commands replayed'));
  For I := 0 To N - 1 Do
  Begin
    ExecOne(Hist[I], False);
    If DState <> 2 Then Break;
  End;
  Replaying := False;
End;

Procedure DoAddWatch;
Var S : String;
Begin
  S := '';
  If (Act = wSrc) And (EffMode <> 0) And (DState = 2) And CodeAt(CodeCur) Then
  Begin
    Dummy := Disasm(CodeCur);
    If (DTarget <> 0) And (SymOf(DTarget) <> '') Then S := SymOf(DTarget);
  End;
  If InputBox(T('Ajoute '#133' surveiller', 'Add Watch'), T('~Expression :', '~Expression:'), S) Then AddWatch(S);
End;

Procedure DoDelWatch;
Var L, R, I : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Efface '#133' surveiller', 'Delete Watch'), 56, 15);
  NLI := 0;
  For I := 0 To WatchN - 1 Do Dummy := Ord(ListAdd(IStr(I) + ') ' + WatchE[I]));
  L := AddList(3, 2, 49, 8);
  Dummy := AddBtn(4, 12, T('~Efface', '~Delete'), idOk, True);
  Dummy := AddBtn(16, 12, T('Efface ~tout', 'Clear ~All'), 10, False);
  Dummy := AddBtn(33, 12, T('~Annuler', '~Cancel'), idCancel, False);
  Focus := L;
  R := DlgRun;
  I := CChk[L];
  DlgEnd;
  If (R = idOk) Or (R = idListEnter) Then DelWatch(I)
  Else If R = 10 Then
  Begin
    WatchN := 0;
    WOpen[wWat] := False;
  End;
End;

Procedure DoSetBp;
Var KA, KE, KP, R, A, P, Kind, I : LongInt; S : String;
Begin
  DlgBegin;
  DlgInit(T('Fixe le point d''arr'#136't', 'Set Breakpoint'), 64, 17);
  DlgHelpTopic := 'Points d''arr'#136't';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Genre :', 'Type:'));
  Dummy := AddRadio(4, 2, 1, T('Arr'#136't '#133' l''~adresse', 'Break at ~Location'), True);
  Dummy := AddRadio(4, 3, 1, T('Arr'#136't '#133' l''adresse si l''expression est ~vraie', 'Break at Location if Expression is ~True'), False);
  Dummy := AddRadio(4, 4, 1, T('Arr'#136't '#133' l''adresse si l''expression a ~chang'#130, 'Break at Location if Expression has ~Changed'), False);
  Dummy := AddRadio(4, 5, 1, T('Arr'#136't ~quand l''expression est vraie', 'Break ~When Expression is True'), False);
  Dummy := AddRadio(4, 6, 1, T('Arr'#136't quand l''expression ~change', 'Break When Expression ~Has Changed'), False);
  Dummy := AddCtl(ckLabel, 2, 8, 0, T('Adresse :', 'Location:'));
  If CursorAddr <> -1 Then S := '0x' + Hex8(CursorAddr) Else S := '';
  KA := AddInput(16, 8, 45, S);
  Dummy := AddCtl(ckLabel, 2, 10, 0, T('Expression :', 'Expression:'));
  KE := AddInput(16, 10, 45, '');
  Dummy := AddCtl(ckLabel, 2, 12, 0, T('Passages :', 'Pass Count:'));
  KP := AddInput(16, 12, 8, '0');
  AddOkCancel(15, True);
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  Kind := RadioOf(1);
  A := -1;
  If Kind <= 2 Then
  Begin
    If Not EvalArg(CText[KA], A) Then Exit;
  End;
  P := 0;
  If Trim(CText[KP]) <> '' Then
    If Not EvalArg(CText[KP], P) Then Exit;
  S := Trim(CText[KE]);
  If (Kind > 0) And (S = '') Then
  Begin
    ErrBox(T('Ce genre de point d''arr'#136't demande une expression.', 'This kind of breakpoint needs an expression.'));
    Exit;
  End;
  I := AddBp(A, Kind, P, S);
  If I >= 0 Then CmdOut(BpLine(I));
End;

Procedure DoEditBp;
Var L, R, I, K : LongInt;
Begin
  Repeat
    DlgBegin;
    DlgInit(T('Edite les points d''arr'#136't', 'Edit Breakpoints'), 72, 17);
    DlgHelpTopic := 'Points d''arr'#136't';
    NLI := 0;
    For I := 0 To BpN - 1 Do Dummy := Ord(ListAdd(BpLine(I)));
    L := AddList(3, 2, 65, 10);
    Dummy := AddBtn(3, 14, T('~Active', '~Enable'), 11, False);
    Dummy := AddBtn(14, 14, T('~D'#130'sactive', '~Disable'), 12, False);
    Dummy := AddBtn(28, 14, T('~Efface', '~Remove'), 13, False);
    Dummy := AddBtn(39, 14, T('Efface ~tout', 'Clear ~All'), 14, False);
    Dummy := AddBtn(56, 14, T('~Fermer', '~Close'), idCancel, True);
    Focus := L;
    R := DlgRun;
    K := CChk[L];
    DlgEnd;
    If (K >= 0) And (K < BpN) Then
      Case R Of
        11 : BpEn[K] := True;
        12 : BpEn[K] := False;
        13 : DelBp(K);
        idListEnter : BpEn[K] := Not BpEn[K];
      End;
    If R = 14 Then BpN := 0;
    If BpN = 0 Then Break;
  Until (R = idCancel) Or (R = idOk);
End;

Procedure DoQuickWatch;
Var S : String; V, R : LongInt;
Begin
  S := '';
  If (Act = wSrc) And (EffMode <> 0) And (DState = 2) And CodeAt(CodeCur) Then
  Begin
    Dummy := Disasm(CodeCur);
    If DTarget <> 0 Then S := '0x' + Hex8(DTarget);
  End;
  If Not InputBox(T('Surveille rapidement', 'Quick Watch'), T('~Expression :', '~Expression:'), S) Then Exit;
  If Trim(S) = '' Then Exit;
  If DState <> 2 Then
  Begin
    Dummy := NeedStopped;
    Exit;
  End;
  If Eval(S, V) Then
    R := MsgBox(T('Surveille rapidement', 'Quick Watch'), S + ' = ' + ValueStr(V) + '|' +
                T('[adresse] : ', '[address]: ') + Hex8(PrL(V)), T('~Ajoute '#133' surveiller|~Annuler', '~Add Watch|~Cancel'))
  Else
    R := MsgBox(T('Surveille rapidement', 'Quick Watch'), S + ' : ' + ExErr, ' ~OK ');
  If (R = 1) And (ExErr = '') Then AddWatch(S);
End;

Procedure DoOptSrc;
Var KB, KS, KL, R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Fen'#136'tre source', 'Source Window'), 50, 15);
  DlgHelpTopic := 'Options';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Mode d''affichage :', 'Display Mode:'));
  Dummy := AddRadio(4, 2, 1, T('~Source', '~Source'), SrcMode = 0);
  Dummy := AddRadio(4, 3, 1, T('~Mixte', '~Mixed Source and Assembly'), SrcMode = 1);
  Dummy := AddRadio(4, 4, 1, T('~Assembleur', '~Assembly'), SrcMode = 2);
  KB := AddCheck(2, 6, T('~Octets du code', '~Bytes'), OptBytes);
  KS := AddCheck(2, 7, T('S~ymboles', 'S~ymbols'), OptSymbols);
  KL := AddCheck(2, 8, T('~Num'#130'ros de ligne', '~Line Numbers'), OptLineNo);
  If SrcN = 0 Then Dummy := AddCtl(ckText, 2, 10, 0, T('(pas de source : mode Assembleur)', '(no source: Assembly mode)'));
  AddOkCancel(12, True);
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  SrcMode := RadioOf(1);
  OptBytes := CChk[KB] <> 0;
  OptSymbols := CChk[KS] <> 0;
  OptLineNo := CChk[KL] <> 0;
  If DState = 2 Then CodeShow(Regs[rEIP]);
End;

Procedure DoOptMem;
Var KE, KL, R, I, V : LongInt;
Const
  FmtN : Array[0..5] Of String[24] = ('~Octets', 'A~SCII', '~Mots', '~Doubles mots', 'R'#130'els ~courts', 'R'#130'els ~longs');
  FmtE : Array[0..5] Of String[24] = ('~Byte', 'A~SCII', '~Word', '~Double Word', '~Short Real', '~Long Real');
Begin
  DlgBegin;
  DlgInit(T('Fen'#136'tre de m'#130'moire', 'Memory Window'), 56, 16);
  DlgHelpTopic := 'Options';
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Format :', 'Display Format:'));
  For I := 0 To 5 Do
    If Language = _English Then Dummy := AddRadio(4 + (I Div 3) * 24, 2 + I Mod 3, 1, FmtE[I], MemFmt = I)
    Else Dummy := AddRadio(4 + (I Div 3) * 24, 2 + I Mod 3, 1, FmtN[I], MemFmt = I);
  Dummy := AddCtl(ckLabel, 2, 6, 0, T('~Adresse (expression) :', '~Address Expression:'));
  If MemExpr <> '' Then KE := AddInput(2, 7, 50, MemExpr) Else KE := AddInput(2, 7, 50, '0x' + Hex8(MemAddr));
  KL := AddCheck(2, 9, T('~R'#130#130'valuer l''expression '#133' chaque arr'#136't', '~Live Expression'), MemLive);
  AddOkCancel(13, True);
  R := DlgRun;
  DlgEnd;
  If R <> idOk Then Exit;
  MemFmt := RadioOf(1);
  MemLive := CChk[KL] <> 0;
  MemExpr := Trim(CText[KE]);
  If (MemExpr <> '') And (DState = 2) Then
    If EvalArg(MemExpr, V) Then
    Begin
      MemAddr := V;
      MemCur := V;
    End;
  If Not MemLive Then MemExpr := '';
  OpenWin(wMem);
End;

Procedure DoOptSpeed;
Var R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Vitesse de tra'#135'age', 'Trace Speed'), 40, 10);
  Dummy := AddRadio(4, 2, 1, T('~Lente', '~Slow'), TraceSpeed = 0);
  Dummy := AddRadio(4, 3, 1, T('~Moyenne', '~Medium'), TraceSpeed = 1);
  Dummy := AddRadio(4, 4, 1, T('~Rapide', '~Fast'), TraceSpeed = 2);
  AddOkCancel(7, False);
  R := DlgRun;
  DlgEnd;
  If R = idOk Then TraceSpeed := RadioOf(1);
End;

Procedure DoOptLang;
Var R : LongInt;
Begin
  DlgBegin;
  DlgInit(T('Langage', 'Language'), 50, 11);
  Dummy := AddCtl(ckLabel, 2, 1, 0, T('Notation des nombres hexad'#130'cimaux :', 'Hexadecimal notation:'));
  Dummy := AddRadio(4, 2, 1, T('~Auto (1Fh)', '~Auto (1Fh)'), LangOpt = 0);
  Dummy := AddRadio(4, 3, 1, '~Pascal ($1F)', LangOpt = 1);
  Dummy := AddRadio(4, 4, 1, '~C (0x1F)', LangOpt = 2);
  Dummy := AddRadio(4, 5, 1, T('A~ssembleur (1Fh)', 'A~ssembler (1Fh)'), LangOpt = 3);
  AddOkCancel(8, False);
  R := DlgRun;
  DlgEnd;
  If R = idOk Then LangOpt := RadioOf(1);
End;

Procedure DoAbout;
Begin
  Dummy := MsgBox(T('A propos', 'About'),
    'Zero CodeView|' + T('Version ', 'Version ') + Version + '||' +
    T('Le d'#130'bogueur en mode texte d''OS2-Zero', 'The OS2-Zero text mode debugger') + '||' +
    '(c) 2026 Sylvain Maltais - www.gladir.com|' +
    T('d''apr'#138's CV.PAS de DEV-COOLS', 'after CV.PAS from DEV-COOLS'), T('~Annuler', '~Cancel'));
End;

Procedure DoMenu(Cmd : LongInt);
Begin
  If Cmd = 0 Then Exit;
  Case Cmd Of
    cmOpenSrc : DoOpenSource;
    cmOpenMod : DoOpenModule;
    cmPrint : DoPrint;
    cmShell : DoShell;
    cmExit : Quit := True;
    cmUndo : DoUndo;
    cmCopy : DoCopy;
    cmPaste : DoPaste;
    cmVSource : OpenWin(wSrc);
    cmVMemory : OpenWin(wMem);
    cmVReg : If WOpen[wReg] Then CloseWin(wReg) Else WOpen[wReg] := True;
    cmV8087 : OpenWin(w87);
    cmVLocal : OpenWin(wLoc);
    cmVWatch : OpenWin(wWat);
    cmVCommand : OpenWin(wCmd);
    cmVHelp : OpenWin(wHlp);
    cmVOutput : ExecOne('\', False);
    cmVMax : If MaxWin >= 0 Then MaxWin := -1 Else If Act >= 0 Then MaxWin := Act;
    cmVSize : If (Act >= 0) And (Act <> wReg) Then SizeMode := True;
    cmVClose : CloseWin(Act);
    cmFind : DoFind;
    cmFindSel : DoFindSel;
    cmFindNext : FindText(True);
    cmFindLabel : DoFindLabel;
    cmRestart : If LoadProgram Then CmdOut(T('Programme relanc'#130'.', 'Program restarted.'));
    cmAnimate : DoAnimate;
    cmArgs : DoArgs;
    cmHistory :
      Begin
        HistOn := Not HistOn;
        If HistOn Then HistN := 0;
      End;
    cmUndoHist : DoReplay(True);
    cmReplay : DoReplay(False);
    cmAddWatch : DoAddWatch;
    cmDelWatch : DoDelWatch;
    cmSetBp : DoSetBp;
    cmEditBp : DoEditBp;
    cmQuickWatch : DoQuickWatch;
    cmOptSrc : DoOptSrc;
    cmOptMem : DoOptMem;
    cmOptSpeed : DoOptSpeed;
    cmOptLang : DoOptLang;
    cmOptHScroll : OptHScroll := Not OptHScroll;
    cmOptCase : OptCase := Not OptCase;
    cmOpt386 : Opt386 := Not Opt386;
    cmOptSwap : OptSwap := Not OptSwap;
    cmHIndex : HelpModal('Index');
    cmHContents : HelpModal('Sommaire');
    cmHTopic : HelpModal(HelpTopicOf(Act));
    cmHHelp : HelpModal('Aide sur l''aide');
    cmAbout : DoAbout;
  Else
    If (Cmd >= cmCall0) And (Cmd < cmCall0 + 16) And (Cmd - cmCall0 < CallN) Then
    Begin
      If SrcMode = 0 Then
      Begin
        If LineOfAddr(CallA[Cmd - cmCall0]) < 0 Then SrcMode := 2;
      End;
      CodeShow(CallA[Cmd - cmCall0]);
      OpenWin(wSrc);
    End;
  End;
End;

{ ==================================================================== }
{ Clavier et souris dans les fenetres                                  }
{ ==================================================================== }

Procedure SrcMove(Dir : LongInt);
Var R, I, J, N : LongInt; Ok : Boolean;
Begin
  R := MaxL(1, WRows[wSrc]);
  If EffMode = 0 Then
  Begin
    SrcCur := SrcCur + Dir;
    If SrcCur < 0 Then SrcCur := 0;
    If SrcCur > SrcN - 1 Then SrcCur := MaxL(0, SrcN - 1);
    If SrcCur < SrcTop Then SrcTop := SrcCur;
    If SrcCur >= SrcTop + R Then SrcTop := SrcCur - R + 1;
    Exit;
  End;
  If DState <> 2 Then Exit;
  If Dir > 0 Then
    For I := 1 To Dir Do
    Begin
      CodeCur := NextInsn(CodeCur);
      For N := 1 To 4 Do
      Begin
        BuildLines(R);
        Ok := False;
        For J := 0 To LnN - 1 Do If (LnKind[J] = 0) And (LnA[J] = CodeCur) And (J < R) Then Ok := True;
        If Ok Then Break;
        CodeTop := NextInsn(CodeTop);
      End;
    End
  Else
    For I := 1 To -Dir Do
    Begin
      CodeCur := PrevInsn(CodeCur);
      If CodeCur < CodeTop Then CodeTop := CodeCur;
    End;
End;

Procedure SrcPage(Dir : LongInt);
Var R, I : LongInt;
Begin
  R := MaxL(1, WRows[wSrc]);
  If EffMode = 0 Then
  Begin
    SrcTop := MaxL(0, MinL(SrcTop + Dir * (R - 1), SrcN - 1));
    SrcCur := MaxL(0, MinL(SrcCur + Dir * (R - 1), SrcN - 1));
    Exit;
  End;
  If DState <> 2 Then Exit;
  If Dir > 0 Then
  Begin
    BuildLines(R);
    If LnN > 0 Then CodeTop := LnA[LnN - 1];
    CodeCur := CodeTop;
  End
  Else
  Begin
    For I := 1 To R - 1 Do CodeTop := PrevInsn(CodeTop);
    CodeCur := CodeTop;
  End;
End;

Procedure MemMove(D : LongInt);
Var N, R : LongInt;
Begin
  N := MemPerRow; R := MaxL(1, WRows[wMem]);
  MemCur := MemCur + D;
  MemNib := 0;
  While MemCur < MemAddr Do MemAddr := MemAddr - N;
  While MemCur >= MemAddr + R * N Do MemAddr := MemAddr + N;
End;

Procedure MemType(K : LongInt);
Var D, V, Sz, Sh : LongInt; B : Array[0..3] Of Byte;
Begin
  If Not NeedStopped Then Exit;
  If MemFmt = 1 Then
  Begin
    If (K >= 32) And (K < 256) Then
    Begin
      B[0] := K;
      If PokeMem(MemCur, 1, B) Then MemMove(1);
    End;
    Exit;
  End;
  If MemFmt >= 4 Then
  Begin
    CmdOut(T('Pour les r'#130'els, utilisez la commande E (ED adresse valeur).', 'For reals, use the E command.'));
    Exit;
  End;
  D := DigVal(Chr(K));
  If D > 15 Then Exit;
  Sz := ElemSize;
  If (MemCur Mod Sz) <> 0 Then MemCur := MemCur - (MemCur Mod Sz);
  If ReadSafe(MemCur, Sz, LongInt(@B)) <> Sz Then
  Begin
    CmdOut('CV1012 ' + T('Erreur : adresse illisible ', 'Error: unreadable address ') + Hex8(MemCur));
    Exit;
  End;
  V := B[0] Or (B[1] Shl 8) Or (B[2] Shl 16) Or (B[3] Shl 24);
  Sh := (Sz * 2 - 1 - MemNib) * 4;
  V := (V And Not (15 Shl Sh)) Or (D Shl Sh);
  B[0] := V And 255; B[1] := (V Shr 8) And 255; B[2] := (V Shr 16) And 255; B[3] := (V Shr 24) And 255;
  If Not PokeMem(MemCur, Sz, B) Then Exit;
  Inc(MemNib);
  If MemNib >= Sz * 2 Then MemMove(Sz);
End;

Procedure RegKey(K : LongInt);
Var V, I, R : LongInt;
Begin
  If (K = kUp) Then Begin RegCur := MaxL(0, RegCur - 1); RegEdit := ''; End
  Else If K = kDown Then Begin RegCur := MinL(17, RegCur + 1); RegEdit := ''; End
  Else If K = kEsc Then RegEdit := ''
  Else If (RegCur >= 10) And ((K = 32) Or (K = kEnter)) Then
  Begin
    If NeedStopped Then SetReg(rEFL, Regs[rEFL] Xor (1 Shl FlBit[RegCur - 10]));
  End
  Else If (RegCur < 10) And (K = kEnter) Then
  Begin
    If RegEdit <> '' Then
    Begin
      R := RShow[RegCur];
      V := 0;
      For I := 1 To Length(RegEdit) Do V := (V Shl 4) Or DigVal(RegEdit[I]);
      If Not Opt386 Then V := (Regs[R] And $FFFF0000) Or (V And $FFFF);
      SetReg(R, V);
      RegEdit := '';
    End;
  End
  Else If (RegCur < 10) And (K = kBack) Then
  Begin
    If RegEdit <> '' Then Delete(RegEdit, Length(RegEdit), 1);
  End
  Else If (RegCur < 10) And (K < 256) And (DigVal(Chr(K)) < 16) Then
  Begin
    If Opt386 Then I := 8 Else I := 4;
    If Length(RegEdit) < I Then RegEdit := RegEdit + UpCase(Chr(K));
  End;
End;

Procedure CmdKey(K : LongInt);
Var S : String;
Begin
  If K = kEnter Then
  Begin
    S := CmdLine;
    CmdLine := ''; CmdPos := 0;
    { mode assemblage : une ligne vide le termine }
    If AsmOn Then
    Begin
      If Trim(S) = '' Then AsmOn := False Else DoCommand(S, True);
      Exit;
    End;
    If Trim(S) = '' Then S := LastCmd;
    If Trim(S) = '' Then Exit;
    If CmdHistN < 32 Then Inc(CmdHistN) Else Move(CmdHist[1], CmdHist[0], 31 * SizeOf(CmdHist[0]));
    CmdHist[CmdHistN - 1] := S;
    CmdHistI := CmdHistN;
    LastCmd := S;
    DoCommand(S, True);
  End
  Else If K = kBack Then
  Begin
    If CmdPos > 0 Then
    Begin
      Delete(CmdLine, CmdPos, 1);
      Dec(CmdPos);
    End;
  End
  Else If K = kDel Then Delete(CmdLine, CmdPos + 1, 1)
  Else If K = kLeft Then CmdPos := MaxL(0, CmdPos - 1)
  Else If K = kRight Then CmdPos := MinL(Length(CmdLine), CmdPos + 1)
  Else If K = kHome Then CmdPos := 0
  Else If K = kEnd Then CmdPos := Length(CmdLine)
  Else If K = kEsc Then Begin CmdLine := ''; CmdPos := 0; End
  Else If K = kUp Then
  Begin
    If CmdHistI > 0 Then
    Begin
      Dec(CmdHistI);
      CmdLine := CmdHist[CmdHistI];
      CmdPos := Length(CmdLine);
    End;
  End
  Else If K = kDown Then
  Begin
    If CmdHistI < CmdHistN - 1 Then
    Begin
      Inc(CmdHistI);
      CmdLine := CmdHist[CmdHistI];
    End
    Else
    Begin
      CmdHistI := CmdHistN;
      CmdLine := '';
    End;
    CmdPos := Length(CmdLine);
  End
  Else If K = kPgUp Then CmdScroll := MinL(CmdN, CmdScroll + MaxL(1, WRows[wCmd] - 2))
  Else If K = kPgDn Then CmdScroll := MaxL(0, CmdScroll - MaxL(1, WRows[wCmd] - 2))
  Else If (K >= 32) And (K < 256) Then
  Begin
    If Length(CmdLine) < 99 Then
    Begin
      Insert(Chr(K), CmdLine, CmdPos + 1);
      Inc(CmdPos);
    End;
  End;
End;

Procedure ScrollWin(W, D : LongInt);
Begin
  Case W Of
    wSrc : SrcMove(D);
    wMem : MemMove(D * MemPerRow);
    wCmd : CmdScroll := MaxL(0, MinL(CmdN, CmdScroll - D));
    wLoc : LocTop := MaxL(0, LocTop + D);
    wWat : WatCur := MaxL(0, MinL(WatchN - 1, WatCur + D));
    wHlp : HlpTop := MaxL(0, HlpTop + D);
  End;
End;

{ fenetre visible sous le point (X, Y), titre compris ; -1 }
Function WinAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinAt := -1;
  For K := 0 To NWin - 1 Do
    If WOpen[K] And ((MaxWin < 0) Or (K = MaxWin)) Then
      If (X >= WX0[K]) And (X <= WX1[K]) And (Y >= WTop[K]) And (Y <= WTop[K] + WRows[K]) Then WinAt := K;
End;

Procedure HandleKey(K : LongInt); Forward;

Procedure HandleMouse;
Var W, Y, I, X, N : LongInt;
Begin
  If (EvMk = 1) Or (EvMk = 6) Then
  Begin
    If EvMy = 0 Then
    Begin
      I := MenuAtX(EvMx);
      If I >= 0 Then DoMenu(RunMenu(I));
      Exit;
    End;
    If EvMy = ScrH - 1 Then
    Begin
      For I := 0 To StN - 1 Do
        If (EvMx >= StX1[I]) And (EvMx <= StX2[I]) Then
        Begin
          HandleKey(StKey[I]);
          Exit;
        End;
      Exit;
    End;
  End;
  W := WinAt(EvMx, EvMy);
  If W < 0 Then Exit;
  If EvMk = 4 Then Begin ScrollWin(W, -3); Exit; End;
  If EvMk = 5 Then Begin ScrollWin(W, 3); Exit; End;
  If (EvMk <> 1) And (EvMk <> 6) Then Exit;
  If W <> Act Then RegEdit := '';
  Act := W;
  If EvMy = WTop[W] Then
  Begin
    If W = wReg Then Exit;
    If (EvMx >= WX0[W] + 1) And (EvMx <= WX0[W] + 3) Then CloseWin(W)
    Else If (EvMx >= WX1[W] - 3) And (EvMx <= WX1[W]) Then
    Begin
      If MaxWin >= 0 Then MaxWin := -1 Else MaxWin := W;
    End;
    Exit;
  End;
  Y := EvMy - WTop[W] - 1;
  If (EvMx = WX1[W]) And (W <> wReg) Then
  Begin
    If Y = 0 Then ScrollWin(W, -1)
    Else If Y = WRows[W] - 1 Then ScrollWin(W, 1)
    Else If Y < WRows[W] Div 2 Then ScrollWin(W, -MaxL(1, WRows[W] - 1))
    Else ScrollWin(W, MaxL(1, WRows[W] - 1));
    Exit;
  End;
  X := EvMx - WX0[W];
  Case W Of
    wSrc :
      Begin
        If OptHScroll And (WRows[wSrc] >= 4) And (Y = WRows[wSrc] - 1) Then
        Begin
          If X < (WX1[wSrc] - WX0[wSrc]) Div 2 Then SrcHx := MaxL(0, SrcHx - 8) Else SrcHx := MinL(200, SrcHx + 8);
          Exit;
        End;
        If EffMode = 0 Then
        Begin
          If SrcTop + Y < SrcN Then SrcCur := SrcTop + Y;
          ClickCol := X;
          If OptLineNo Then ClickCol := X - 8;
        End
        Else If (Y < LnN) And (LnKind[Y] = 0) Then CodeCur := LnA[Y];
        If EvMk = 6 Then ToggleBp(CursorAddr);
      End;
    wMem :
      Begin
        N := MemPerRow;
        Case MemFmt Of
          0 : I := (X - 14) Div 3;
          1 : I := X - 14;
          2 : I := ((X - 14) Div 5) * 2;
          3 : I := ((X - 14) Div 9) * 4;
        Else I := 0;
        End;
        If (I >= 0) And (I < N) And (X >= 14) Then
        Begin
          MemCur := MemAddr + Y * N + I;
          MemNib := 0;
        End;
      End;
    wReg :
      Begin
        If Y < 10 Then RegCur := Y
        Else If (Y >= MinL(16, WRows[wReg] - 2)) And (Y <= MinL(16, WRows[wReg] - 2) + 1) Then
        Begin
          I := (X - 1) Div 3;
          If (I >= 0) And (I < 4) Then
          Begin
            RegCur := 10 + (Y - MinL(16, WRows[wReg] - 2)) * 4 + I;
            If EvMk = 6 Then RegKey(32);
          End;
        End;
      End;
    wWat : WatCur := MinL(WatchN - 1, MaxL(0, Y));
    wHlp : If Y >= 0 Then HelpClick(Y, X, EvMk = 6);
  End;
End;

Procedure HandleKey(K : LongInt);
Var C : Char; I : LongInt;
Begin
  StatusMsg := '';
  If SizeMode Then
  Begin
    If (K = kUp) And (WWant[Act] > 1) Then Dec(WWant[Act])
    Else If K = kDown Then Inc(WWant[Act])
    Else If (K = kEnter) Or (K = kEsc) Then SizeMode := False;
    Exit;
  End;
  If K = kAltAlone Then Begin DoMenu(RunMenu(-1)); Exit; End;
  C := AltLetter(K);
  If (C <> #0) And (K <> kAltBack) Then
  Begin
    I := MenuByLetter(C);
    If I >= 0 Then DoMenu(RunMenu(I));
    Exit;
  End;
  Case K Of
    kF1 : HelpModal(HelpTopicOf(Act));
    kShF1 : HelpModal('Index');
    kF2 : DoMenu(cmVReg);
    kF3 :
      Begin
        SrcMode := (SrcMode + 1) Mod 3;
        If (SrcN = 0) And (SrcMode = 0) Then SrcMode := 1;
        If (SrcN = 0) Then
          StatusMsg := T('Pas de source : le code est montr'#130' en assembleur.', 'No source: code shown as assembly.');
        If DState = 2 Then CodeShow(Regs[rEIP]);
      End;
    kShF3 :
      Begin
        MemFmt := (MemFmt + 1) Mod 6;
        OpenWin(wMem);
      End;
    kF4 : ExecOne('\', False);
    kF5 : ExecOne('G', False);
    kF6 : NextWin(1);
    kShF6 : NextWin(-1);
    kF7 :
      If CursorAddr <> -1 Then ExecOne('G 0x' + Hex8(CursorAddr), False);
    kF8 : ExecOne('T', False);
    kF9 : ToggleBp(CursorAddr);
    kShF9 : DoQuickWatch;
    kF10 : ExecOne('P', False);
    kCtF10 : DoMenu(cmVMax);
    kCtF8 : DoMenu(cmVSize);
    kCtF4 : DoMenu(cmVClose);
    kAltBack : DoUndo;
    kCtIns : DoCopy;
    $6B00 : Quit := True;
    23 : DoAddWatch;
    21 : If WatchN > 0 Then DoDelWatch;
  Else
    If (K = kIns) And KShift Then
    Begin
      DoPaste;
      Exit;
    End;
    Case Act Of
      wCmd : CmdKey(K);
      wSrc :
        If K = kUp Then SrcMove(-1)
        Else If K = kDown Then SrcMove(1)
        Else If K = kPgUp Then SrcPage(-1)
        Else If K = kPgDn Then SrcPage(1)
        Else If K = kLeft Then SrcHx := MaxL(0, SrcHx - 8)
        Else If K = kRight Then SrcHx := MinL(200, SrcHx + 8)
        Else If K = kCtHome Then
        Begin
          If EffMode = 0 Then Begin SrcTop := 0; SrcCur := 0; End
          Else If DState = 2 Then Begin CodeTop := CodeLo; CodeCur := CodeLo; End;
        End
        Else If K = kCtEnd Then
        Begin
          If EffMode = 0 Then Begin SrcCur := MaxL(0, SrcN - 1); SrcTop := MaxL(0, SrcN - WRows[wSrc]); End;
        End
        Else If (K = kHome) And (DState = 2) Then CodeShow(Regs[rEIP])
        Else If (K >= 32) And (K < 256) Or (K = kEnter) Then
        Begin
          If WOpen[wCmd] Or (K <> kEnter) Then
          Begin
            WOpen[wCmd] := True;
            Act := wCmd;
            CmdKey(K);
          End;
        End;
      wMem :
        If K = kUp Then MemMove(-MemPerRow)
        Else If K = kDown Then MemMove(MemPerRow)
        Else If K = kLeft Then MemMove(-ElemSize)
        Else If K = kRight Then MemMove(ElemSize)
        Else If K = kPgUp Then MemMove(-MemPerRow * MaxL(1, WRows[wMem] - 1))
        Else If K = kPgDn Then MemMove(MemPerRow * MaxL(1, WRows[wMem] - 1))
        Else If (K >= 32) And (K < 256) Then MemType(K);
      wReg : RegKey(K);
      wWat :
        If K = kUp Then WatCur := MaxL(0, WatCur - 1)
        Else If K = kDown Then WatCur := MinL(WatchN - 1, WatCur + 1)
        Else If K = kDel Then DelWatch(WatCur)
        Else If (K >= 32) And (K < 256) Then Begin WOpen[wCmd] := True; Act := wCmd; CmdKey(K); End;
      wHlp :
        If Not HelpKey(K, MaxL(1, WRows[wHlp])) Then
          If (K >= 32) And (K < 256) Then Begin WOpen[wCmd] := True; Act := wCmd; CmdKey(K); End;
    Else
      If K = kUp Then ScrollWin(Act, -1)
      Else If K = kDown Then ScrollWin(Act, 1)
      Else If (K >= 32) And (K < 256) Then
      Begin
        WOpen[wCmd] := True;
        Act := wCmd;
        CmdKey(K);
      End;
    End;
  End;
End;


{ ==================================================================== }
{ Ecran : debut et fin                                                 }
{ ==================================================================== }

Var
  RowsMsg : String;

Procedure InitScreen(Rows : LongInt);
Var Mode : Array[0..17] Of Word; St : Array[0..2] Of Word;
Begin
  ScrW := 80; ScrH := 25;
  RowsMsg := '';
  SaveDepth := 0;
  Invalidate;
  If TestMode Then Exit;
  FillChar(Mode, SizeOf(Mode), 0);
  Mode[0] := 12;
  If VioGetMode(LongInt(@Mode), 0) = 0 Then
  Begin
    If (Mode[2] >= 80) And (Mode[2] <= MaxCols) Then ScrW := Mode[2];
    If (Mode[3] >= 25) And (Mode[3] <= MaxRows) Then ScrH := Mode[3];
  End;
  If (Rows > 0) And (Rows <> ScrH) Then
  Begin
    Mode[0] := 12;
    Mode[3] := Rows;
    Dummy := VioSetMode(LongInt(@Mode), 0);
    FillChar(Mode, SizeOf(Mode), 0);
    Mode[0] := 12;
    If VioGetMode(LongInt(@Mode), 0) = 0 Then
      If (Mode[3] >= 25) And (Mode[3] <= MaxRows) Then ScrH := Mode[3];
    If ScrH <> Rows Then
      RowsMsg := 'CV0105 ' + T('Avertissement : ', 'Warning: ') + IStr(Rows) +
                 T(' lignes impossibles dans cette session : ', ' lines not available in this session: ') + IStr(ScrH) +
                 T(' lignes.', ' lines.');
  End;
  { fond intense au lieu du clignotement (VIOINTENSITY) }
  St[0] := 6; St[1] := 2; St[2] := 1;
  Dummy := VioSetState(LongInt(@St), 0);
  Invalidate;
End;

Procedure DoneScreen;
Var St : Array[0..2] Of Word;
Begin
  If TestMode Then Exit;
  MouseDone;
  ShowUserScreen;
  St[0] := 6; St[1] := 2; St[2] := 0;
  Dummy := VioSetState(LongInt(@St), 0);
  SetCurType(1);
End;

Procedure InitState;
Var K : LongInt;
Begin
  For K := 0 To NWin - 1 Do
  Begin
    WOpen[K] := False;
    WWant[K] := 6;
  End;
  WOpen[wSrc] := True; WOpen[wReg] := True; WOpen[wCmd] := True;
  WWant[wLoc] := 6; WWant[wWat] := 3; WWant[wMem] := 6; WWant[w87] := 13; WWant[wHlp] := 10;
  If ScrH >= 43 Then WWant[wCmd] := 10 Else WWant[wCmd] := 6;
  Act := wSrc; MaxWin := -1; SizeMode := False;
  SrcMode := 0; MemFmt := 0; TraceSpeed := 1; LangOpt := 0; Radix := 16;
  OptHScroll := False; OptCase := False; Opt386 := True; OptBytes := True; OptSymbols := True;
  OptLineNo := True; HistOn := False;
  MemExpr := ''; MemLive := False;
  CmdN := 0; CmdScroll := 0; CmdLine := ''; CmdPos := 0; CmdHistN := 0; CmdHistI := 0; LastCmd := '';
  SrcL := Nil; SrcN := 0; SrcName := '';
  WatchN := 0; HistN := 0; Replaying := False; UndoKind := 0;
  FindStr := ''; FindCase := False;
  BpN := 0; TmpBp := -1; DState := 0; Pid := 0; SymN := 0; ModN := 0;
  HlpTopic := 'Sommaire'; HlpTop := 0; SrcHx := 0;
  StatusMsg := '';
  TQHead := 0; TQTail := 0;
  Hcon := 0; HconT := 0; ConKbd := 0; ConMouAtt := 0; MouH := 0;
  MySes := KSes(1, 0, 0);
  BuildMenus;
End;

{ ==================================================================== }
{ Essais automatiques (/TEST, resultats sur COM1)                      }
{ ==================================================================== }

{ ST(I) du coprocesseur en Double ; False si vide ou hors des doubles }
Function FpuSt(I : LongInt; Var D : Double) : Boolean;
Var Tw, Top, Ph, O, E, Lo, Hi, J : LongInt; M, X : Double;
Begin
  FpuSt := False;
  D := 0;
  If Not FpuOk Then Exit;
  Tw := FpuW(8); Top := (FpuW(4) Shr 11) And 7;
  Ph := (Top + I) And 7;
  If ((Tw Shr (Ph * 2)) And 3) = 3 Then Exit;
  O := 28 + I * 10;
  Lo := FpuL(O); Hi := FpuL(O + 4);
  E := FpuW(O + 8) And $7FFF;
  If (E = 0) And (Lo = 0) And (Hi = 0) Then Begin FpuSt := True; Exit; End;
  If (E < 16383 - 900) Or (E > 16383 + 900) Then Exit;
  M := Hi;
  If Hi < 0 Then M := M + 4294967296.0;
  X := Lo;
  If Lo < 0 Then X := X + 4294967296.0;
  M := M * 4294967296.0 + X;
  E := E - 16383 - 63;
  If E > 0 Then For J := 1 To E Do M := M * 2.0
  Else For J := 1 To -E Do M := M * 0.5;
  If (FpuW(O + 8) And $8000) <> 0 Then M := -M;
  D := M;
  FpuSt := True;
End;

{ le texte S est-il a l'ecran (tableau Scr) ? }
Function ScrHas(S : String) : Boolean;
Var Y, X : LongInt; L : String;
Begin
  ScrHas := False;
  For Y := 0 To ScrH - 1 Do
  Begin
    L := '';
    For X := 0 To MinL(ScrW, 255) - 1 Do L := L + Chr(Scr[Y * ScrW + X] And 255);
    If Pos(S, L) > 0 Then
    Begin
      ScrHas := True;
      Exit;
    End;
  End;
End;

Function SymAddr(S : String) : LongInt;
Var K : LongInt;
Begin
  K := SymLookup(S);
  If K >= 0 Then SymAddr := SymA[K] Else SymAddr := -1;
End;

{ instruction de la procedure qui commence a P : CALL vers Target (Op =
  0) ou premiers octets B0 B1 ; -1 }
Function FindInsn(P, Target, B0, B1 : LongInt) : LongInt;
Var A, N, I : LongInt;
Begin
  FindInsn := -1;
  If P = -1 Then Exit;
  A := P;
  For I := 1 To 400 Do
  Begin
    If Not CodeAt(A) Then Exit;
    N := Disasm(A);
    If (Target <> -1) And DIsCall And (DTarget = Target) Then Begin FindInsn := A; Exit; End;
    If (Target = -1) And (DBuf[0] = B0) And (DBuf[1] = B1) Then Begin FindInsn := A; Exit; End;
    If (DBuf[0] = $C3) And (I > 2) And (Target <> -1) Then Exit;
    A := A + N;
  End;
End;

Procedure RunTests;
Var Main, Carre, Remplir, Somme, A, V, I, B, OldEbx, E1 : LongInt; D : Double; S : String;
Begin
  LogCom('CV /TEST : debut (Zero CodeView ' + Version + ')');
  If ExePath = '' Then ExePath := 'C:\CV\CVDEMO.EXE';
  Check(FileExists(ExePath), 'programme d''essai ' + ExePath);
  Check(LoadProgram, 'chargement (DosExecPgm EXEC_TRACE) et arret au point d''entree');
  If DState <> 2 Then
  Begin
    LogCom('CV /TEST : termine, ' + IStr(TestOk) + ' ok, ' + IStr(TestFail) + ' echec(s)');
    Exit;
  End;
  Check(LastEv = 256, 'evenement du point d''entree (256)');
  Check(MapOk, 'carte .MAP lue (' + IStr(SymN) + ' symboles)');
  Main := SymAddr('Main'); Carre := SymAddr('CARRE'); Remplir := SymAddr('REMPLIR'); Somme := SymAddr('SOMME');
  Check(Main = Regs[rEIP], 'symbole Main = EIP = point d''entree (' + Hex8(Regs[rEIP]) + ')');
  Check((Carre <> -1) And (Remplir <> -1) And (Somme <> -1), 'symboles CARRE ' + Hex8(Carre) + ', REMPLIR ' + Hex8(Remplir) +
        ', SOMME ' + Hex8(Somme));
  Check(SrcN > 0, 'source CVDEMO.PAS charge (' + IStr(SrcN) + ' lignes)');
  Check(LineOfAddr(Regs[rEIP]) >= 0, 'ligne du source de Main : ' + IStr(LineOfAddr(Regs[rEIP]) + 1));
  Check(LineOfAddr(Carre) >= 0, 'ligne du source de CARRE : ' + IStr(LineOfAddr(Carre) + 1) + ' ' + Trim(SrcLine(LineOfAddr(Carre))));
  SrcMode := 2;
  BuildLines(8);
  For I := 0 To LnN - 1 Do LogCom('  | ' + LnTxt[I]);
  Check(LnN = 8, 'desassemblage de Main (8 lignes)');
  SrcMode := 0;
  DrawAll;
  Check(ScrHas('Fichier') And ScrHas('Ex'#130'cute') And ScrHas('Aide'), 'barre de menus dessinee');
  Check(ScrHas('EAX = '), 'fenetre des registres dessinee');

  { point d'arret sur une procedure, Go }
  DoCommand('BP CARRE', True);
  Check((BpN = 1) And (BpA[0] = Carre), 'BP CARRE');
  DoCommand('G', True);
  Check((DState = 2) And (Regs[rEIP] = Carre) And (PrL(Regs[rESP] + 4) = 0), 'G : arret dans CARRE, parametre 0');
  DoCommand('G', True);
  Check((DState = 2) And (Regs[rEIP] = Carre) And (PrL(Regs[rESP] + 4) = 1), 'G : deuxieme arret, parametre 1');
  SrcMode := 2;        { T par instruction (mode assembleur) }
  DoCommand('T 2', True);
  SrcMode := 0;
  If (PrB(Carre) = $55) And (PrB(Carre + 1) = $89) Then
    Check((Regs[rEIP] = Carre + 3) And (Regs[rEBP] = Regs[rESP]), 'T 2 : PUSH EBP, MOV EBP,ESP (EIP ' + Hex8(Regs[rEIP]) + ')')
  Else Check(Regs[rEIP] > Carre, 'T 2 : deux pas (EIP ' + Hex8(Regs[rEIP]) + ')');
  BuildLocals;
  For I := 0 To LocN - 1 Do LogCom('  | ' + LocTxt[I]);
  Check(PrL(Regs[rEBP] + 8) = 1, 'fenetre Locale : [EBP+08] = 1');
  DoCommand('K', True);
  BuildCalls;
  Check((CallN >= 3) And (SymNearK(CallA[1], $100000) >= 0) And (SymS[SymNearK(CallA[1], $100000)] = 'REMPLIR'),
        'K : pile des appels CARRE <- REMPLIR <- Main (' + IStr(CallN) + ')');
  DoCommand('R', True);
  DoCommand('BL', True);
  DoCommand('BC *', True);
  Check(BpN = 0, 'BC * : points d''arret retires');

  { pas qui saute un appel }
  A := FindInsn(Remplir, Carre, 0, 0);
  Check(A <> -1, 'CALL CARRE trouve dans REMPLIR a ' + Hex8(A));
  If A <> -1 Then
  Begin
    DoCommand('BP 0x' + Hex8(A), True);
    DoCommand('G', True);
    Check((DState = 2) And (Regs[rEIP] = A), 'G : arret sur le CALL');
    V := PrL(Regs[rESP]);
    SrcMode := 2;
    DoCommand('P', True);
    SrcMode := 0;
    Check((DState = 2) And (Regs[rEIP] = A + 5) And (Regs[rEAX] = V * V),
          'P : appel saute, EAX = ' + IStr(V) + ' * ' + IStr(V) + ' = ' + IStr(Regs[rEAX]));
    DoCommand('BC *', True);
  End;

  { points d'arret conditionnels }
  DoCommand('BP CARRE ?DW(ESP+4)==7', True);
  DoCommand('G', True);
  Check((DState = 2) And (Regs[rEIP] = Carre) And (PrL(Regs[rESP] + 4) = 7), 'BP CARRE ?DW(ESP+4)==7 : arret avec le parametre 7');
  DoCommand('BC *', True);
  DoCommand('BP CARRE 1', True);
  DoCommand('G', True);
  Check((DState = 2) And (Regs[rEIP] = Carre) And (PrL(Regs[rESP] + 4) = 9), 'BP CARRE 1 (un passage saute) : parametre 9');
  DoCommand('BC *', True);

  { coprocesseur }
  A := FindInsn(Main, -1, $D9, $FA);
  Check(A <> -1, 'FSQRT trouve dans Main a ' + Hex8(A));
  If A <> -1 Then
  Begin
    DoCommand('G 0x' + Hex8(A), True);
    Check((DState = 2) And (Regs[rEIP] = A), 'G adresse : arret sur FSQRT');
    Check(FpuOk And FpuSt(0, D) And (D > 284.999) And (D < 285.001), '8087 (KrnTaskCtl 71) : ST(0) = 285 avant FSQRT');
    SrcMode := 2;
    DoCommand('T', True);
    SrcMode := 0;
    Check(FpuSt(0, D) And (D > 16.8818) And (D < 16.8821), '8087 : ST(0) = racine de 285 = 16.8819 apres FSQRT');
    DoCommand('7', True);
    DoMenu(cmV8087);
    DrawAll;
    Check(ScrHas('ST(0)'), 'fenetre 8087 dessinee');
  End;

  { memoire et registres }
  B := PrL(Regs[rESP] - $40);
  DoCommand('ED ESP-40 12345678', True);
  Check(PrL(Regs[rESP] - $40) = $12345678, 'ED ESP-40 : ecriture dans la pile du programme');
  DoCommand('DD ESP-40 L 10', True);
  DoUndo;
  Check(PrL(Regs[rESP] - $40) = B, 'Edition, Retablir : memoire remise');
  OldEbx := Regs[rEBX];
  DoCommand('R EBX 1234', True);
  Check(Regs[rEBX] = $1234, 'R EBX 1234 : registre modifie (relu par KrnTaskCtl 62)');
  DoCommand('R EBX 0x' + Hex8(OldEbx), True);
  Check(Regs[rEBX] = OldEbx, 'R EBX : valeur remise');
  Check(Eval('CARRE+2*3', V) And (V = Carre + 6), 'expression CARRE+2*3');
  DoCommand('DB CARRE L 8', True);
  Check(PrB(Carre) = $55, 'DB CARRE : premier octet 55h (PUSH EBP)');
  DoCommand('U CARRE', True);
  DoMenu(cmVMemory);
  MemAddr := Carre;
  DrawAll;
  Check(ScrHas(Hex8(Carre) + ' 55 89'), 'fenetre Memoire : ' + Hex8(Carre) + ' 55 89 ...');
  DoMenu(cmVLocal);
  DoMenu(cmVWatch);
  DoCommand('W? EAX', True);
  DrawAll;
  Check(ScrHas('0) EAX = '), 'fenetre Surveille : EAX');

  { fin du programme }
  DoCommand('G', True);
  Check((DState = 3) And (ExitCode = 0), 'G : programme termine, code 0');

  { relance, G symbole, historique }
  DoCommand('L', True);
  Check((DState = 2) And (Regs[rEIP] = Main), 'L : programme relance, arret sur Main');
  DoCommand('G SOMME', True);
  Check((DState = 2) And (Regs[rEIP] = Somme), 'G SOMME : arret au debut de SOMME');
  DoCommand('L', True);
  HistOn := True; HistN := 0;
  DoCommand('G CARRE', True);
  DoCommand('T', True);
  E1 := Regs[rEIP];
  DoCommand('T', True);
  B := Regs[rEIP];
  DoReplay(False);
  Check((DState = 2) And (Regs[rEIP] = B) And (HistN = 3), 'Execute, Rejouer : 3 commandes refaites, EIP ' + Hex8(B));
  DoReplay(True);
  Check((DState = 2) And (Regs[rEIP] = E1) And (HistN = 2), 'Execute, Retablir : la derniere commande defaite, EIP ' + Hex8(E1));
  HistOn := False;

  { point d'arret sur expression (pas a pas) }
  DoCommand('L', True);
  DoCommand('G REMPLIR', True);
  DoCommand('BP ?EAX==51', True);
  DoCommand('G', True);
  Check((DState = 2) And (Regs[rEAX] = $51), 'BP ?EAX==51 (pas a pas) : arret quand EAX = 51h (9 * 9)');
  DoCommand('BC *', True);
  DoAnimate;
  Check(DState = 2, 'Execute, Anime : 5 pas');
  { demande 148 : lignes du source (carte -GD : LINE), pas a pas par ligne }
  Check(LiOk, 'carte -GD : ' + IStr(LiN) + ' lignes du source (LINE)');
  DoCommand('L', True);
  SrcMode := 0;
  DoCommand('G CARRE', True);
  DoCommand('T', True);
  Check((DState = 2) And LiStart(Regs[rEIP]) And (LineOfAddr(Regs[rEIP]) = 29),
        'T (mode Source) : une ligne, EIP au debut de la ligne 30 (' + Hex8(Regs[rEIP]) + ')');
  DoCommand('BC *', True);
  DoCommand('BP .43', True);
  Check((BpN = 1) And (BpA[0] = LiAddrOfLine(42)), 'BP .43 : point d''arret sur la ligne 43 (' + Hex8(BpA[0]) + ')');
  DoCommand('G', True);
  Check((DState = 2) And (LineOfAddr(Regs[rEIP]) = 42), 'G : arret sur la ligne 43 ' + Trim(SrcLine(LineOfAddr(Regs[rEIP]))));
  DoCommand('BC *', True);
  A := Regs[rEIP];
  DoCommand('P', True);
  Check((DState = 2) And LiStart(Regs[rEIP]) And (Regs[rEIP] <> A), 'P (mode Source) : ligne suivante, ligne ' +
        IStr(LineOfAddr(Regs[rEIP]) + 1) + ' (' + Hex8(Regs[rEIP]) + ')');
  SrcCur := 43;
  DoCommand('G 0x' + Hex8(CursorAddr), True);
  Check((DState = 2) And (LineOfAddr(Regs[rEIP]) = 43) And (Pos('Somme', SrcLine(43)) > 0),
        'F7 (aller au curseur) : ligne 44 ' + Trim(SrcLine(43)));
  SrcTop := 42; Act := wSrc;
  DrawAll;
  Check(ScrHas('Somme := S;'), 'fenetre Source : la ligne 44 dessinee');
  { assembleur integre }
  Check(AsmLine('MOV EAX,[EBP+8]', 0) And (AN = 3) And (AB[0] = $8B) And (AB[1] = $45) And (AB[2] = 8), 'A : MOV EAX,[EBP+8] = 8B 45 08');
  Check(AsmLine('ADD DWORD PTR [EBX+ESI*4+0x10],5', 0) And (AN = 5) And (AB[0] = $83) And (AB[1] = $44) And (AB[2] = $B3) And
        (AB[3] = $10) And (AB[4] = 5), 'A : ADD DWORD PTR [EBX+ESI*4+10],5 = 83 44 B3 10 05');
  Check(AsmLine('LEA ECX,[ESP+0x0C]', 0) And (AN = 4) And (AB[0] = $8D) And (AB[1] = $4C) And (AB[2] = $24) And (AB[3] = $0C),
        'A : LEA ECX,[ESP+0C] = 8D 4C 24 0C');
  Check(AsmLine('MOV WORD PTR [EAX],0x1234', 0) And (AN = 5) And (AB[0] = $66) And (AB[1] = $C7) And (AB[2] = 0) And (AB[3] = $34),
        'A : MOV WORD PTR [EAX],1234 = 66 C7 00 34 12');
  Check(AsmLine('JNE 0x401010', $401000) And (AN = 2) And (AB[0] = $75) And (AB[1] = $0E), 'A : JNE 401010 (en 401000) = 75 0E');
  Check(AsmLine('CALL 0x401080', $401000) And (AN = 5) And (AB[0] = $E8) And (AB[1] = $7B), 'A : CALL 401080 = E8 7B 00 00 00');
  Check(AsmLine('IMUL EAX,ECX', 0) And (AN = 3) And (AB[0] = $0F) And (AB[1] = $AF) And (AB[2] = $C1), 'A : IMUL EAX,ECX = 0F AF C1');
  Check(AsmLine('SHL EDX,3', 0) And (AN = 3) And (AB[0] = $C1) And (AB[1] = $E2) And (AB[2] = 3), 'A : SHL EDX,3 = C1 E2 03');
  Check(AsmLine('MOVZX EAX,BYTE PTR [ESI]', 0) And (AN = 3) And (AB[0] = $0F) And (AB[1] = $B6) And (AB[2] = 6),
        'A : MOVZX EAX,BYTE PTR [ESI] = 0F B6 06');
  Check(AsmLine('PUSH EBP', 0) And (AN = 1) And (AB[0] = $55) And AsmLine('INT 3', 0) And (AB[0] = $CC), 'A : PUSH EBP = 55, INT 3 = CC');
  Check(Not AsmLine('MOV [EAX],5', 0), 'A : MOV [EAX],5 refuse (taille inconnue : ' + AErr + ')');
  A := Regs[rEIP];
  DoCommand('A . MOV EAX,0x12345678', True);
  SrcMode := 2;
  CodeTop := A;
  BuildLines(2);
  S := '';
  For I := 0 To LnN - 1 Do If Pos('12345678', LnTxt[I]) > 0 Then S := Trim(LnTxt[I]);
  Check((PrB(A) = $B8) And (PrL(A + 1) = $12345678) And (S <> ''),
        'A . MOV EAX,12345678 : ecrit dans le programme, desassemble ' + S);
  DoCommand('T', True);
  Check((DState = 2) And (Regs[rEAX] = $12345678) And (Regs[rEIP] = A + 5), 'T : l''instruction assemblee s''execute (EAX = 12345678)');
  SrcMode := 0;
  { RM, DI, DM, Z }
  DoCommand('RM', True);
  Check(Copy(CmdLines[CmdN - 1], 1, 6) = 'MM7 = ', 'RM : MM0 a MM7 (' + CmdLines[CmdN - 1] + ')');
  DoCommand('DI 0 1', True);
  Check(Pos('Division', CmdLines[CmdN - 1]) > 0, 'DI 0 1 : ' + Trim(CmdLines[CmdN - 1]));
  DoCommand('DI 0x0E 1', True);
  Check(Pos('page', CmdLines[CmdN - 1]) > 0, 'DI E 1 : ' + Trim(CmdLines[CmdN - 1]));
  DoCommand('DM', True);
  Check(Pos('ESP', CmdLines[CmdN - 1]) > 0, 'DM : blocs de memoire, ' + Trim(CmdLines[CmdN - 1]));
  DoCommand('Z ESP-0x40 0x55AA', True);
  Check(PrL(Regs[rESP] - $40) = $55AA, 'Z ESP-40 55AA : double mot ecrit');
  { point d'arret dans une DLL partagee (registres DR0 a DR3) }
  DoCommand('L', True);
  V := -1;
  For I := 0 To SymN - 1 Do
    If SymC[I] And (Pos('.WriteFile', SymS[I]) > 0) And Not InImage(SymA[I]) Then V := SymA[I];
  Check(V <> -1, 'symbole WriteFile hors du programme : ' + Hex8(V));
  If V <> -1 Then
  Begin
    DoCommand('BP 0x' + Hex8(V), True);
    Check((BpN = 1) And (BpA[0] = V), 'BP dans DOSCALLS (WriteFile) accepte');
    DoCommand('G', True);
    Check((DState = 2) And (Regs[rEIP] = V), 'G : arret sur WriteFile (point d''arret materiel, KrnTaskCtl 73)');
    DoCommand('G', True);
    Check((DState = 2) And (Regs[rEIP] = V), 'G : deuxieme arret sur WriteFile');
    DoCommand('BC *', True);
    DoCommand('G', True);
    Check((DState = 3) And (ExitCode = 0), 'BC * puis G : programme termine, code 0');
  End;
  { exception : correction et reprise (KrnTaskCtl 74) }
  DoCommand('L C:\CV\CVEXC.EXE', True);
  DoCommand('G', True);
  Check((DState = 2) And (LastEv = 0) And ExcPend, 'CVEXC : G, arret sur la division par zero (' + Hex8(Regs[rEIP]) + ')');
  If (DState = 2) And (LastEv = 0) Then
  Begin
    DoCommand('R EBX 4', True);
    Check(ExcFixed, 'R EBX 4 : exception corrigee, reprise demandee');
    DoCommand('T', True);
    Check((DState = 2) And (Regs[rEAX] = 25), 'T : IDIV repris, EAX = 100 div 4 = 25');
    DoCommand('G', True);
    Check((DState = 3) And (ExitCode = 0), 'G : CVEXC termine normalement, code 0');
  End;
  DoCommand('L', True);
  DoCommand('G', True);
  If (DState = 2) And (LastEv = 0) Then
  Begin
    DoCommand('G', True);
    Check(DState = 3, 'G sans correction : le systeme termine CVEXC (code ' + IStr(ExitCode) + ')');
  End
  Else Check(False, 'CVEXC : deuxieme arret sur l''exception');
  DoCommand('X CAR*', True);
  DoCommand('H BP', True);
  DoCommand('A', True);
  KillDebuggee;
  S := 'CV /TEST : termine, ' + IStr(TestOk) + ' ok, ' + IStr(TestFail) + ' echec(s)';
  LogCom(S);
End;

{ ==================================================================== }
{ Programme principal                                                  }
{ ==================================================================== }

Procedure ShowSyntax;
Begin
  If Language = _English Then
  Begin
    WriteLn('CV : Zero CodeView, the OS2-Zero text mode debugger.');
    WriteLn;
    WriteLn('Syntax : CV [options] [program [arguments]]');
    WriteLn;
    WriteLn('  /43, /50   number of lines (if the session allows it)');
    WriteLn('  /B         black and white          /M   no mouse');
    WriteLn('  /S         screen swap (default)    /F   no screen swap');
    WriteLn('  /C"cmds"   commands run at start (separated by ;)');
    WriteLn('  /ASCII128  frames drawn with - | +');
    WriteLn('  /TEST      automatic tests (results on COM1)');
    WriteLn;
    WriteLn('Example : CV /C"BP CARRE;G" C:\CV\CVDEMO.EXE');
  End
  Else
  Begin
    WriteLn('CV : Zero CodeView, le d'#130'bogueur en mode texte d''OS2-Zero.');
    WriteLn;
    WriteLn('Syntaxe : CV [options] [programme [arguments]]');
    WriteLn;
    WriteLn('  /43, /50   nombre de lignes (si la session le permet)');
    WriteLn('  /B         noir et blanc                /M   sans souris');
    WriteLn('  /S         '#130'change d'''#130'cran (par d'#130'faut)  /F   sans '#130'change d'''#130'cran');
    WriteLn('  /C"cmds"   commandes ex'#130'cut'#130'es au d'#130'marrage (s'#130'par'#130'es par ;)');
    WriteLn('  /ASCII128  cadres dessin'#130's avec les caract'#138'res - | +');
    WriteLn('  /TEST      essais automatiques (r'#130'sultats sur le port s'#130'rie COM1)');
    WriteLn;
    WriteLn('Exemple : CV /C"BP CARRE;G" C:\CV\CVDEMO.EXE');
    WriteLn('Session plein '#130'cran ou fen'#136'tre OS/2. F1 : aide, Alt : menus.');
  End;
End;

Var
  ArgI, Rows : LongInt;
  Arg, UArg, Env : String;
  WantHelp, InCmds : Boolean;

BEGIN
  Language := _French;
  Env := GetEnv('LANGUAGE');
  If (Env <> '') And (Env[1] = '"') Then Env := Copy(Env, 2, 255);
  If UpStr(Copy(Env, 1, 2)) = 'EN' Then Language := _English;
  TestMode := False; Quit := False; NoMouse := False; BlackWhite := False; ShowASCII128 := False;
  StartCmds := ''; ExePath := ''; ExeArgs := '';
  Rows := 0; WantHelp := False; InCmds := False;
  OptSwap := True;
  For ArgI := 1 To ParamCount Do
  Begin
    Arg := ParamStr(ArgI);
    UArg := UpStr(Arg);
    If InCmds Then
    Begin
      StartCmds := StartCmds + ' ' + Arg;
      If (Arg <> '') And (Arg[Length(Arg)] = '"') Then
      Begin
        InCmds := False;
        Delete(StartCmds, Length(StartCmds), 1);
      End;
    End
    Else If (ExePath = '') And (Arg <> '') And ((Arg[1] = '/') Or (Arg[1] = '-')) Then
    Begin
      If (UArg = '/?') Or (UArg = '-?') Or (UArg = '/H') Or (UArg = '--HELP') Then WantHelp := True
      Else If UArg = '/43' Then Rows := 43
      Else If UArg = '/50' Then Rows := 50
      Else If UArg = '/B' Then BlackWhite := True
      Else If UArg = '/M' Then NoMouse := True
      Else If UArg = '/S' Then OptSwap := True
      Else If UArg = '/F' Then OptSwap := False
      Else If UArg = '/ASCII128' Then ShowASCII128 := True
      Else If UArg = '/TEST' Then TestMode := True
      Else If Copy(UArg, 1, 2) = '/C' Then
      Begin
        StartCmds := Copy(Arg, 3, 255);
        If (StartCmds <> '') And (StartCmds[1] = '"') Then
        Begin
          Delete(StartCmds, 1, 1);
          If (StartCmds <> '') And (StartCmds[Length(StartCmds)] = '"') Then Delete(StartCmds, Length(StartCmds), 1)
          Else InCmds := True;
        End;
      End
      Else WantHelp := True;
    End
    Else If ExePath = '' Then ExePath := Arg
    Else
    Begin
      If ExeArgs <> '' Then ExeArgs := ExeArgs + ' ';
      ExeArgs := ExeArgs + Arg;
    End;
  End;
  If WantHelp Then
  Begin
    ShowSyntax;
    Halt(0);
  End;
  Arg := '';
  If OptSwap Then Arg := 'S';
  InitScreen(Rows);
  InitState;
  If Arg = '' Then OptSwap := False;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  SaveUserScreen;
  CmdOut('Zero CodeView ' + Version + T(' - le d'#130'bogueur en mode texte d''OS2-Zero', ' - the OS2-Zero text mode debugger'));
  CmdOut('(c) 2026 Sylvain Maltais - www.gladir.com');
  If RowsMsg <> '' Then CmdOut(RowsMsg);
  If ExePath <> '' Then
  Begin
    If LoadProgram Then ;
  End
  Else
  Begin
    { lance sans programme (bureau) : dans le repertoire de l'exemple }
    If FileExists('C:\CV\CVDEMO.EXE') Then
    Begin
      ChDir('C:\CV');
      If IOResult <> 0 Then ;
    End;
    CmdOut(T('L programme : charger un programme (L CVDEMO : l''exemple) ; F1 : aide.',
             'L program command loads a program (L CVDEMO: the example); F1: help.'));
  End;
  If StartCmds <> '' Then DoCommand(StartCmds, True);
  Repeat
    DrawAll;
    WaitEvent;
    If EvType = 1 Then HandleKey(EvKey)
    Else If EvType = 2 Then HandleMouse;
  Until Quit;
  KillDebuggee;
  DoneScreen;
END.

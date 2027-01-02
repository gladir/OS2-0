{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: COBOLDEV - Cobol Developer, environnement de developpement COBOL (compilateur COBOLC).
}

Program COBOLDEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\COBOLDEV.PAS   (produit COBOLDEV.EXE)

  Cobol Developer est l'environnement de developpement (EDI) du langage
  COBOL pour le Presentation Manager d'OS2-Zero (dossier Developer Kit).
  Il reprend la charpente de Modula-2 Developer (APPS/M2DEV.PAS), elle-
  meme tiree d'Ada Developer (APPS/ADADEV.PAS) et de Zero C# Developer
  (APPS/CSDEV.PAS) : editeur a fenetres multiples (MDI) dessinees dans la
  fenetre principale, fenetre Messages, boite de progression, lancement
  asynchrone du compilateur et execution du programme produit dans une
  session OS/2 en fenetre. Tout le code de l'EDI est dans ce fichier ;
  seul le compilateur est un programme a part.

  Le compilateur : C:\COBOLC.EXE (COBOLC.PAS a la racine du depot, porte
  des compilateurs COBOL du depot DEV-COOLS), ou COBOLC.EXE dans le
  repertoire de l'EDI, dans un repertoire du PATH, ou le chemin choisi
  dans les Options. L'EDI ne lance AUCUN autre programme pour compiler.
  L'interface avec COBOLC est fixee par un contrat :
    COBOLC [options] programme.cbl [autres sources ...]
      /T:OS2 (defaut, executable LX), /T:WIN (PE Win32), /T:DOS (MZ 8086)
      /O:sortie.exe   /I:rep1;rep2 (livres de copie)   /FREE (format
      libre)   /FIXED (format fixe)   /NOLOGO   /SYNTAX (verification
      seule)   /ERRLIMIT:n   /FULLPATHS   /NOWARN   /NOCHECKS
      /STACK:octets   /V   /TIME
      /PRG (progression dans \SHAREMEM\ZCOBC.PRG)
  - code de sortie : 0 reussi, 1 erreurs de compilation, 2 erreur de la
    ligne de commande (usage) ; tout autre code est signale tel quel ;
  - sortie standard (redirigee par l'EDI vers COBDEVOU.TXT) : une ligne
    par diagnostic, "C:\COBOL\BONJOUR.CBL(12,12): erreur: point attendu"
    (ou "avertissement:"), "COBOLC: erreur: ..." sans position,
    "COBLIB(l,c): erreur: ..." pour la bibliotheque integree, puis le
    bilan "Compilation reussie|echouee : n erreur(s), m avertissement(s)" ;
    les lignes que l'EDI ne reconnait pas sont montrees telles quelles ;
  - progression : memoire partagee \SHAREMEM\ZCOBC.PRG (4096 octets), meme
    disposition que la memoire de progression de MODULA2C (ZM2C.PRG) : signature (+0,
    ecrite par l'EDI puis par COBOLC ; toute valeur non nulle est admise),
    etape 0..8 (+4), ligne (+8), total (+12), pourcentage (+16), erreurs
    (+20), avertissements (+24), fichier n (+28) sur m (+32), compteur de
    mises a jour (+36), nom du fichier en cours (+40, ASCIIZ).
  Extensions : .CBL (programme ou sous-programme), .COB (idem), .CPY
  (livre de copie, inclus par COPY : il ne se compile pas seul). Si
  COBOLC.EXE est introuvable, la fenetre Messages le dit (sans boite
  bloquante ni plantage) et indique ou le placer.

  Pas de gel (exigence premiere) : les programmes PM ne sont pas preemptes
  et le bureau entier attend un programme PM qui boucle. L'EDI ne fait donc
  jamais d'attente : COBOLC est lance par DosExecPgm en mode asynchrone
  (EXEC_ASYNCRESULT), puis une minuterie de 100 ms (CompilePoll) demande
  DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT) et lit la progression. La boite
  Compilation est une fenetre ordinaire (non modale) : on peut deplacer la
  souris, utiliser le bureau et les autres programmes. Elle n'est
  redessinee que quand le compteur de COBOLC change (ou deux fois par
  seconde pour le temps ecoule) ; l'editeur n'est jamais redessine par la
  minuterie. Annuler (ou Echap) tue COBOLC par DosKillProcess et la
  minuterie recolte sa fin, toujours sans attente. Une boite de message
  ouverte (WinMessageBox) suspend le traitement de la minuterie (InModal).

  Fenetres : les fenetres d'edition sont dessinees par l'EDI dans sa zone
  client (MDI a la facon d'OS/2 : barre de titre aux couleurs du systeme,
  case de fermeture et d'agrandissement, bords et coin de
  redimensionnement, barres de defilement). Une seule fenetre PM a
  redessiner, pas de fenetres de cadre imbriquees, le clavier ne change
  pas de proprietaire ; Cascade, Mosaique, liste des fenetres (menu
  Fenetre) et F6 passent d'un fichier a l'autre. La fenetre Plan (F11)
  est une fenetre de lecture qui donne la structure du programme.

  Editeur : lignes de 250 caracteres au plus rangees dans un bloc
  DosAllocMem qui double quand il est plein, index de lignes, defilement
  horizontal et vertical, selection a la souris et au clavier
  (Maj+fleches), presse-papiers de PM, annuler et retablir sur plusieurs
  niveaux (journal des modifications de lignes par fenetre, voir
  UndoBegin), numeros de ligne (largeur selon le nombre de lignes),
  ligne:colonne, format et zone de la colonne (Num, Ind, A, B, Id ou
  Libre), Insertion/Refrappe dans la ligne d'etat, "*" dans le titre d'un
  fichier modifie, demande d'enregistrer a la fermeture.

  Format fixe du COBOL (par defaut) : colonnes 1-6 zone de numerotation,
  7 indicateur (* ou / commentaire, D ligne de debogage, - suite d'un
  litteral), 8-11 zone A (divisions, sections, paragraphes, niveaux 01 et
  77, FD), 12-72 zone B (instructions), 73-80 zone d'identification. La
  regle des colonnes (Outils) trace des reperes discrets avant les
  colonnes 7, 8 et 12 et apres la colonne 72 ; le texte des colonnes 1-6
  et au-dela de 72 est en gris. Tab saute aux colonnes 8, 12, puis de 4
  en 4 ; Maj+Tab et Tab sur une selection decalent la zone de code de 4
  colonnes sans toucher aux colonnes 1-7. Format libre : document dont
  une directive >>SOURCE FORMAT FREE (ou $SET SOURCEFORMAT"FREE") est
  rencontree, choix du menu Outils (document actif) ou des Options (pour
  les nouveaux documents) ; detection a l'ouverture (texte en colonne 1).
  Majuscules automatiques (Outils, Options) : les lettres tapees hors des
  litteraux et des commentaires passent en majuscules.

  Retrait automatique (CobOpens, CobCloser, WantIndent) : Entree garde le
  retrait de la ligne (jamais la zone de numerotation) ; apres un en-tete
  de division ou de section la ligne suivante va en zone A (colonne 8),
  apres un nom de paragraphe en zone B (colonne 12) ; apres IF, ELSE,
  EVALUATE, WHEN, PERFORM en ligne (UNTIL, VARYING, TIMES), AT END,
  INVALID KEY, ON SIZE ERROR... un niveau de 4 colonnes de plus ; apres une
  phrase terminee par un point, retour en zone B ; une ligne qui commence
  par ELSE, WHEN ou END-xxx recule d'un niveau (des que le mot est acheve
  au clavier) ; dans la DATA DIVISION, apres un article de groupe (niveau
  sans PIC) un niveau de plus.

  Coloration du COBOL (LexLine, la casse ne compte pas) : mots reserves du
  COBOL-85 (et de 2002 les plus courants : GOBACK, LOCAL-STORAGE,
  END-ACCEPT...) en bleu fonce ; en-tetes de division et de section (et
  noms de paragraphes de la PROCEDURE DIVISION) en bleu, en gras ;
  FUNCTION et noms des fonctions intrinseques, registres speciaux
  (RETURN-CODE, TALLY...) en cyan fonce ; litteraux "..." et '...' (et
  X"...", N"...", Z"...") en brun rouge ; nombres et constantes
  figuratives (ZERO, SPACES, HIGH-VALUES...) en rose ; chaines PICTURE
  (apres PIC ou PICTURE [IS], meme a la ligne suivante) en brun ;
  commentaires (* ou / en colonne 7, *> partout) en vert ; zones de
  numerotation et d'identification en gris ; indicateurs D et - en rouge ;
  directives (>>SOURCE, >>D, $SET) en rose vif. L'etat du lexeur au debut
  d'une ligne (format libre, PIC en attente, dans la PROCEDURE DIVISION)
  est garde dans le bloc du document (StateAt). Apres une compilation,
  les lignes en erreur sont marquees (numero sur fond rouge,
  avertissement sur fond jaune fonce, colonne soulignee).

  Navigation (menu Recherche) : Plan du programme (F11, fenetre :
  programmes, divisions, sections, paragraphes, FD/SD, niveaux 01 et 77 ;
  double-clic ou Entree : aller a la ligne), Aller a un paragraphe
  (Ctrl+P, liste), Aller a la definition (F12) du mot sous le curseur :
  paragraphe ou section (PERFORM X, GO TO X), donnee (niveau 01..49, 66,
  77, 88, FD, SD, SELECT), cherchee dans le source puis dans ses livres
  de copie ; sur COPY NOM : le livre de copie ; sur CALL 'SOUSPROG' : le
  source du sous-programme. Ouvrir le livre de copie (Maj+F12) : COPY de
  la ligne du curseur, cherche (NOM, NOM.CPY, NOM.CBL, NOM.COB) dans le
  repertoire du source puis dans les repertoires /I:.

  Compilation : COBOLC compile UN programme principal et les sous-
  programmes donnes a la suite (ou trouves dans le repertoire du source).
  Compiler (F9) compile le programme du projet, sinon le fichier actif
  s'il est un programme principal (PROCEDURE DIVISION sans USING), sinon
  le dernier programme principal ouvert (le fichier actif est alors un
  sous-programme ou un livre de copie) ; les sous-programmes ouverts
  (PROCEDURE DIVISION USING, ou ceux du projet) d'un autre repertoire
  suivent sur la ligne de commande ; sans programme principal, le
  sous-programme actif est verifie (/SYNTAX). Compiler tout enchaine
  plusieurs appels de COBOLC (un par fichier, sans gel : chaque fin
  d'appel lance le suivant) : verification des sous-programmes, puis
  compilation des programmes principaux. Un projet .CBP (texte : Cible=,
  Sortie=, Principal=, Fichier=...) nomme le programme principal et les
  fichiers du programme. Executer (Ctrl+F9) compile si un fichier a change
  depuis la derniere compilation, puis lance le programme dans une
  nouvelle session OS/2 en fenetre ; pour la pause de fin, CMD.EXE lance
  COBRUN.CMD (programme puis PAUSE). Les cibles Windows (PE) et DOS (MZ) se
  lancent aussi : le noyau lie un PE Win32 a ses exportations et execute
  un MZ dans la machine virtuelle DOS, en fenetre.

  Reglages : COBOLDEV.INI a cote de l'executable (ou dans le repertoire de
  travail si ce repertoire est en lecture seule) : fichiers recents,
  cible, repertoires /I:, options, format, affichage, position de la
  fenetre. Lance sans fichier, Cobol Developer se place dans C:\COBOL (ou
  D:\COBOL : exemples du CD) s'il existe ; Fichier, Exemples en donne la
  liste avec la premiere ligne de commentaire de chacun.

  Menus (a la facon d'OS/2) : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide. L'aide comprend une
  reference du COBOL en francais (structure et format, divisions,
  clauses et PICTURE, verbes, fonctions intrinseques) en fenetres de
  lecture ou l'on cherche avec Ctrl+F.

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

  Touches : F1 aide, F2/Ctrl+S enregistrer, Ctrl+O ouvrir, Ctrl+N nouveau,
  Alt+F3 fermer, F6 fenetre suivante, F3 rechercher le suivant, Ctrl+F
  rechercher, Ctrl+H remplacer, Ctrl+G aller a la ligne, Ctrl+P aller a un
  paragraphe, F11 plan, F12 definition, Maj+F12 livre de copie, Ctrl+Z
  annuler, Ctrl+Y retablir, Ctrl+K commenter (* en colonne 7, *> en format
  libre), Ctrl+U decommenter, Tab/Maj+Tab, Ctrl+B parenthese
  correspondante, F9 compiler, Maj+F9 verifier la syntaxe, Ctrl+F9
  executer, Echap arreter la compilation, F8/Maj+F8 erreur
  suivante/precedente, Alt+X quitter.

  Parametres : COBOLDEV [fichier.cbl | fichier.cpy | projet.cbp ...] ;
  COBOLDEV /TEST : essais internes sans fenetre (coloration et colonnes
  du format fixe et du format libre, lignes de diagnostic de COBOLC,
  ligne de commande de COBOLC, genres des sources, plan et definitions,
  livres de copie, tabulations, retrait automatique, commentaires,
  majuscules, numerotation, annuler/retablir), resultats sur la sortie
  standard et sur COM1. }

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

  PRODUCT = 'Cobol Developer';
  VERSION = '1.0';

  { --- commandes (menus, barre d'outils, touches) --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107; CM_SAMPLES = 108;
  CM_TPLMENU = 110; CM_TPL0 = 111;     { 112..119 : modeles }
  CM_RECMENU = 120; CM_REC0 = 121;     { 121..128 : fichiers recents ; 129 : (aucun) }
  CM_RECNONE = 129;
  { Fichier, Encodage (sources UTF-8 dans l'editeur) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  CM_UNDO = 201; CM_REDO = 202; CM_CUT = 203; CM_COPY = 204; CM_PASTE = 205; CM_CLEAR = 206;
  CM_SELALL = 207; CM_FIND = 208; CM_FINDNEXT = 209; CM_REPLACE = 210; CM_GOTO = 211;
  CM_COMMENT = 212; CM_UNCOMMENT = 213; CM_INDENT = 214; CM_UNINDENT = 215; CM_MATCH = 216;
  CM_VMSG = 301; CM_VTOOL = 302; CM_VSTATUS = 303; CM_VLINES = 304; CM_VRULER = 305;
  CM_TOS2 = 401; CM_TWIN = 402; CM_TDOS = 403; CM_OPTIONS = 404; CM_PARAMS = 405;
  CM_PNEW = 406; CM_POPEN = 407; CM_PADD = 408; CM_PREMOVE = 409; CM_PFILES = 410; CM_PCLOSE = 411;
  CM_COMPILE = 501; CM_SYNTAX = 502; CM_RUN = 503; CM_COMPALL = 504; CM_STOP = 505;
  CM_NEXTERR = 506; CM_PREVERR = 507; CM_INFO = 508;
  CM_CASCADE = 601; CM_TILE = 602; CM_NEXT = 603; CM_WINLIST = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 610;                       { 610..625 : fenetres ouvertes (menu Fenetre) }
  CM_HELP = 701; CM_HELPOPT = 702; CM_LIBS = 703; CM_LANG = 704; CM_KEYS = 705; CM_ABOUT = 706;
  CM_ATTRS = 707; CM_PRAGMAS = 708;
  { propres a Cobol Developer }
  CM_GODEF = 220; CM_KWCASE = 221; CM_COPYBK = 222; CM_PLAN = 223; CM_PARALIST = 224;
  CM_FREEFMT = 225; CM_AUTOUP = 226; CM_RENUM = 227; CM_UNNUM = 228;
  CM_PAUSE = 230; CM_PMAIN = 413;

  { dialogues }
  DM_SAVEAS = 1; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5; DM_POPEN = 6; DM_PNEW = 7;
  DM_WINLIST = 8; DM_PFILES = 9; DM_SAMPLES = 11; DM_PARAS = 12;
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources, Messages, plan, aide) }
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
  MAXPF = 32;                          { fichiers d'un projet ou d'une compilation }
  MAXREC = 8;                          { fichiers recents }
  MAXPLAN = 600;                       { elements du plan d'un programme }
  UNDOSZ = 131072;                     { journal Annuler d'une fenetre }
  REDOSZ = 65536;                      { journal Retablir d'une fenetre }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TBH = 28;                            { barre d'outils }
  TXM = 2;                             { marge entre les numeros de ligne et le texte }
  TABSZ = 4;                           { tabulation et retrait : 4 colonnes }
  { format fixe du COBOL (colonnes 1..80) }
  COL_IND = 7;                         { indicateur }
  COL_A = 8;                           { zone A : 8..11 }
  COL_B = 12;                          { zone B : 12..72 }
  COL_END = 72;                        { derniere colonne du code }
  WK_EDIT = 1; WK_MSG = 2;
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;

  { etat du lexeur au debut d'une ligne (bits) : format libre, PIC en
    attente de sa chaine (PIC seul en fin de ligne), dans la PROCEDURE
    DIVISION (noms de paragraphes) }
  ST_NORMAL = 0;
  ST_FREE = 1; ST_PIC = 2; ST_PROC = 4;
  { couleurs de la coloration (lisibles sur fond blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_PIC = CLR_BROWN; C_DIV = CLR_BLUE;
  C_SEQ = CLR_DARKGRAY; C_IND = CLR_RED; C_PRAG = CLR_PINK;
  C_FUNC = C_TYPE;
  { genres des messages }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;
  { travaux de COBOLC }
  RK_NONE = 0; RK_COMPILE = 1; RK_SYNTAX = 2;
  { cibles }
  TG_OS2 = 0; TG_WIN = 1; TG_DOS = 2;
  PRG_SIG = $5042435A;                 { signature 'ZCBP' ecrite par l'EDI dans ZCOBC.PRG }
  { genres des sources (ModKindOf) }
  MD_NONE = 0; MD_PROGRAM = 1; MD_SUB = 2; MD_COPY = 3;

  { mots reserves du COBOL-85 (et les plus courants de COBOL 2002 et des
    compilateurs) ; la casse ne compte pas : les mots sont compares en
    majuscules (chaque chaine fait au plus 255 caracteres) }
  NKWL = 19;
  KwList : Array[1..NKWL] Of String = (
    ' ACCEPT ACCESS ADD ADDRESS ADVANCING AFTER ALL ALPHABET ALPHABETIC ALPHABETIC-LOWER ' +
    'ALPHABETIC-UPPER ALPHANUMERIC ALPHANUMERIC-EDITED ALSO ALTER ALTERNATE AND ANY ARE AREA ',
    ' AREAS ASCENDING ASSIGN AT AUTHOR BACKGROUND-COLOR BEEP BEFORE BELL BINARY BLANK BLINK ' +
    'BLOCK BOTTOM BY CALL CANCEL CD CF CH CHARACTER CHARACTERS CLASS CLOCK-UNITS CLOSE COBOL ',
    ' CODE CODE-SET COL COLLATING COLUMN COMMA COMMON COMMUNICATION COMP COMP-1 COMP-2 COMP-3 ' +
    'COMP-4 COMP-5 COMP-X COMPUTATIONAL COMPUTATIONAL-1 COMPUTATIONAL-2 COMPUTATIONAL-3 ',
    ' COMPUTATIONAL-4 COMPUTATIONAL-5 COMPUTE CONFIGURATION CONSOLE CONTAINS CONTENT CONTINUE ' +
    'CONTROL CONTROLS CONVERTING COPY CORR CORRESPONDING COUNT CRT CURRENCY CURSOR DATA DATE ',
    ' DATE-COMPILED DATE-WRITTEN DAY DAY-OF-WEEK DE DEBUG-CONTENTS DEBUG-ITEM DEBUG-LINE ' +
    'DEBUG-NAME DEBUG-SUB-1 DEBUG-SUB-2 DEBUG-SUB-3 DEBUGGING DECIMAL-POINT DECLARATIVES ',
    ' DEFAULT DELETE DELIMITED DELIMITER DEPENDING DESCENDING DESTINATION DETAIL DISABLE DISK ' +
    'DISPLAY DIVIDE DIVISION DOWN DUPLICATES DYNAMIC EGI ELSE EMI ENABLE END END-ACCEPT END-ADD ',
    ' END-CALL END-COMPUTE END-DELETE END-DISPLAY END-DIVIDE END-EVALUATE END-IF END-MULTIPLY ' +
    'END-OF-PAGE END-PERFORM END-READ END-RECEIVE END-RETURN END-REWRITE END-SEARCH END-START ',
    ' END-STRING END-SUBTRACT END-UNSTRING END-WRITE ENTER ENTRY ENVIRONMENT EOP EQUAL ERASE ' +
    'ERROR ESI EVALUATE EVERY EXCEPTION EXIT EXTEND EXTERNAL FALSE FD FILE FILE-CONTROL FILLER ',
    ' FINAL FIRST FOOTING FOR FOREGROUND-COLOR FROM FULL FUNCTION GENERATE GIVING GLOBAL GO ' +
    'GOBACK GREATER GROUP HEADING HIGHLIGHT I-O I-O-CONTROL IDENTIFICATION ID IF IN INDEX ',
    ' INDEXED INDICATE INITIAL INITIALIZE INITIATE INPUT INPUT-OUTPUT INSPECT INSTALLATION INTO ' +
    'INVALID IS JUST JUSTIFIED KEY LABEL LAST LEADING LEFT LENGTH LESS LIMIT LIMITS LINAGE ',
    ' LINE LINES LINKAGE LOCAL-STORAGE LOCK LOWLIGHT MEMORY MERGE MESSAGE MODE MODULES MOVE ' +
    'MULTIPLE MULTIPLY NATIVE NEGATIVE NEXT NO NOT NUMBER NUMERIC NUMERIC-EDITED OBJECT-COMPUTER ',
    ' OCCURS OF OFF OMITTED ON OPEN OPTIONAL OR ORDER ORGANIZATION OTHER OUTPUT OVERFLOW ' +
    'PACKED-DECIMAL PADDING PAGE PERFORM PF PH PIC PICTURE PLUS POINTER POSITION POSITIVE ',
    ' PRINTER PRINTING PROCEDURE PROCEDURE-POINTER PROCEDURES PROCEED PROGRAM PROGRAM-ID PROMPT ' +
    'PURGE QUEUE RD READ RECEIVE RECORD RECORDING RECORDS REDEFINES REEL REFERENCE REFERENCES ',
    ' RELATIVE RELEASE REMAINDER REMOVAL RENAMES REPLACE REPLACING REPORT REPORTING REPORTS ' +
    'REQUIRED RERUN RESERVE RESET RETURN RETURNING REVERSE-VIDEO REVERSED REWIND REWRITE RF RH ',
    ' RIGHT ROUNDED RUN SAME SCREEN SD SEARCH SECTION SECURE SECURITY SEGMENT SEGMENT-LIMIT ' +
    'SELECT SEND SENTENCE SEPARATE SEQUENCE SEQUENTIAL SET SIGN SIZE SORT SORT-MERGE SOURCE ',
    ' SOURCE-COMPUTER SPECIAL-NAMES STANDARD STANDARD-1 STANDARD-2 START STATUS STOP STRING ' +
    'SUB-QUEUE-1 SUB-QUEUE-2 SUB-QUEUE-3 SUBTRACT SUM SUPPRESS SYMBOLIC SYNC SYNCHRONIZED ',
    ' TABLE TALLYING TAPE TERMINAL TERMINATE TEST TEXT THAN THEN THROUGH THRU TIME TIMES TO ' +
    'TOP TRAILING TRUE TYPE UNDERLINE UNIT UNSTRING UNTIL UP UPDATE UPON USAGE USE USING ',
    ' VALUE VALUES VARYING WHEN WITH WORDS WORKING-STORAGE WRITE AUTO FILE-ID EOL EOS ' +
    'NATIONAL NATIONAL-EDITED NULL-POINTER OBJECT ANYCASE TYPEDEF VALIDATE CYCLE ',
    ' INTRINSIC REPOSITORY FUNCTION-ID ARITHMETIC CONDITION FORMAT INVOKE METHOD RAISE ' +
    'RESUME SHARING STEP UCS-4 UTF-8 UTF-16 ');
  { constantes figuratives (couleur des nombres) }
  FIGS = ' ZERO ZEROS ZEROES SPACE SPACES HIGH-VALUE HIGH-VALUES LOW-VALUE LOW-VALUES QUOTE QUOTES ' +
         'NULL NULLS ';
  { registres speciaux (couleur des fonctions) }
  SPREG = ' RETURN-CODE SORT-RETURN TALLY LINAGE-COUNTER LINE-COUNTER PAGE-COUNTER WHEN-COMPILED ' +
          'SHIFT-IN SHIFT-OUT XML-CODE JSON-CODE ';
  { fonctions intrinseques (apres FUNCTION) }
  FUN1 = ' ABS ACOS ANNUITY ASIN ATAN BYTE-LENGTH CHAR COMBINED-DATETIME CONCATENATE COS ' +
         'CURRENT-DATE DATE-OF-INTEGER DATE-TO-YYYYMMDD DAY-OF-INTEGER DAY-TO-YYYYDDD E EXP EXP10 ';
  FUN2 = ' FACTORIAL FRACTION-PART INTEGER INTEGER-OF-DATE INTEGER-OF-DAY INTEGER-PART LENGTH LOG ' +
         'LOG10 LOWER-CASE MAX MEAN MEDIAN MIDRANGE MIN MOD NUMVAL NUMVAL-C ORD ORD-MAX ORD-MIN PI ';
  FUN3 = ' PRESENT-VALUE RANDOM RANGE REM REVERSE SIGN SIN SQRT STANDARD-DEVIATION SUBSTITUTE SUM ' +
         'TAN TEST-NUMVAL TRIM UPPER-CASE VARIANCE WHEN-COMPILED YEAR-TO-YYYY SECONDS-PAST-MIDNIGHT ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT ou WK_MSG }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de SANSNOMn.CBL }
    Modified : Boolean;
    ReadOnly : Boolean;                { aide, bibliotheques : lecture seule }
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
    Caption : String[60];              { titre d'une fenetre sans fichier (aide, plan...) }
    Free : Boolean;                    { format libre du COBOL (sinon fixe) }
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
  MsgWin : LongInt;                    { fenetre Messages (-1) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine, MsgCol, MsgFile : Array[0..MAXMSG - 1] Of LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;
  MsgCount, MsgSel : LongInt;
  MsgFiles : Array[0..MAXMF - 1] Of String;   { chemins complets cites par COBOLC }
  NMsgFiles : LongInt;
  InsMode : Boolean;
  Target : LongInt;                    { TG_OS2, TG_WIN, TG_DOS }
  RunParams : String;
  FindText, ReplText : String;
  FindCase, FindWord : Boolean;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg, ShownTitle : String;
  ShowTool, ShowStatus, ShowLines : Boolean;
  ShowRuler : Boolean;                 { regle des colonnes du format fixe }
  OptFreeNew : Boolean;                { format libre des nouveaux documents }
  ParaSrc : LongInt;                   { source de la liste des paragraphes (Ctrl+P) }
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { repertoires }
  ExeDir, WorkDir, IniPath, StartDir : String;
  { options du compilateur }
  OptPause : Boolean;                  { pause a la fin de l'execution }
  OptErrLim : LongInt;                 { /ERRLIMIT:n }
  OptInc, OptOut, OptExtra : String;   { /I: (separes par ;), /O:, autres options }
  { fichiers recents }
  Recent : Array[1..MAXREC] Of String;
  { projet }
  ProjName, ProjOut, ProjMain : String;
  ProjF : Array[1..MAXPF] Of String;
  ProjN : LongInt;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  DlgLbW : LongInt;  { largeur de la liste de CBLIST (444, ou 524 : exemples) }
  PendCmd : LongInt;                   { commande a reprendre apres Enregistrer sous }
  CloseCmd : LongInt;                  { fermeture en cours : CM_CLOSE, CM_CLOSEALL ou CM_EXIT }
  DlgPrompt, DlgDir : String;
  { boites Information, A propos, Compilation, Options, Rechercher }
  InfoFr, AboutFr, CompFr, CompCl, CompPrevAct, OptFr, OptCl, FindFr, FindCl : LongInt;
  FindRepl : Boolean;
  PrgMem : LongInt;                    { \SHAREMEM\ZCOBC.PRG }
  CompLastCnt, CompLastPaint : LongInt;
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
Function GpiCharStringAt(Hps, P, N, PStr : LongInt) : LongInt; External 'PMGPI';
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

{ caractere d'un mot COBOL (les noms ont des tirets : WS-TOTAL,
  END-IF) }
Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_') Or (C = '-');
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
  Assign(F, D + 'COBOLDEV.$$$');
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
        'U' : R := R + Chr(151);       { u grave }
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
{ Coloration syntaxique du COBOL                                        }
{ ==================================================================== }
{ LexLine analyse la ligne S qui commence dans l'etat St et rend l'etat a
  la fin de la ligne ; avec Paint, la couleur de chaque caractere est mise
  dans Col. Le meme code sert au calcul des etats de debut de ligne
  (StateAt) et au dessin. L'etat (bits) : ST_FREE format libre (sinon
  fixe), ST_PIC une clause PIC/PICTURE attend sa chaine (PIC seul en fin
  de ligne), ST_PROC la ligne est dans la PROCEDURE DIVISION (un mot seul
  en zone A suivi d'un point y est un nom de paragraphe).
  Format fixe : colonnes 1-6 et 73-80 en gris (numerotation,
  identification), colonne 7 indicateur ("*" ou "/" : ligne de
  commentaire ; "D" debogage, "-" suite d'un litteral : en rouge ; "$"
  directive), code dans les colonnes 8 a 72. Format libre : toute la
  ligne est du code. "*>" commence un commentaire jusqu'a la fin de la
  ligne dans les deux formats ; ">>" en tete de ligne est une directive
  (">>SOURCE FORMAT FREE" ou "FIXED" change le format des lignes qui
  suivent). La casse ne compte pas : les mots sont compares en majuscules.
  Les litteraux '...' et "..." doublent leur guillemet pour l'ecrire et
  s'arretent a la fin de la zone de code (suite par "-" en colonne 7). }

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

{ mot reserve du COBOL ? (U en majuscules) }
Function IsCobKw(Const U : String) : Boolean;
Var T : String; K : LongInt;
Begin
  IsCobKw := False;
  If U = '' Then Exit;
  T := ' ' + U + ' ';
  For K := 1 To NKWL Do
    If Pos(T, KwList[K]) > 0 Then
    Begin
      IsCobKw := True;
      Exit;
    End;
End;

{ constante figurative (ZERO, SPACES, HIGH-VALUES...) ? }
Function IsFig(Const U : String) : Boolean;
Begin
  IsFig := (U <> '') And (Pos(' ' + U + ' ', FIGS) > 0);
End;

{ registre special (RETURN-CODE, TALLY...) ? }
Function IsSpReg(Const U : String) : Boolean;
Begin
  IsSpReg := (U <> '') And (Pos(' ' + U + ' ', SPREG) > 0);
End;

{ fonction intrinseque (nom qui suit FUNCTION) ? }
Function IsFunc(Const U : String) : Boolean;
Var T : String;
Begin
  T := ' ' + U + ' ';
  IsFunc := (U <> '') And ((Pos(T, FUN1) > 0) Or (Pos(T, FUN2) > 0) Or (Pos(T, FUN3) > 0));
End;

Function AllDigits(Const U : String) : Boolean;
Var K : LongInt;
Begin
  AllDigits := False;
  If U = '' Then Exit;
  For K := 1 To Length(U) Do
    If Not IsDigit(U[K]) Then Exit;
  AllDigits := True;
End;

{ litteral '...' ou "..." en K (le guillemet double s'ecrit en le
  doublant), coupe a la fin E de la zone de code ; rend l'indice qui suit }
Function LexString(Const S : String; K, E : LongInt) : LongInt;
Var J : LongInt; Q : Char;
Begin
  Q := S[K];
  J := K + 1;
  While J <= E Do
  Begin
    If S[J] = Q Then
    Begin
      If (J < E) And (S[J + 1] = Q) Then J := J + 2
      Else Break;
    End
    Else Inc(J);
  End;
  If J > E Then J := E;
  SetC(K, J, C_STR);
  LexString := J + 1;
End;

{ la directive U (en majuscules) change-t-elle le format ? (St : etat) }
Function DirFormat(Const U : String; St : LongInt) : LongInt;
Begin
  If (Pos('SOURCE', U) > 0) Or (Pos('SOURCEFORMAT', U) > 0) Then
  Begin
    If Pos('FREE', U) > 0 Then St := St Or ST_FREE
    Else If Pos('FIXED', U) > 0 Then St := St And Not ST_FREE;
  End;
  DirFormat := St;
End;

Function LexLine(Const S : String; St : LongInt; Paint : Boolean) : LongInt;
Var K, N, J, A, E, B, PrevA, PrevB, Cl : LongInt; Ch : Char; U, PrevU : String;
  Free, PicNext, Proc, AfterFunc, Fst : Boolean;
Begin
  LexPaint := Paint;
  N := Length(S);
  If Paint Then For K := 1 To N Do Col[K] := C_TEXT;
  If (St < 0) Or (St > 7) Then St := 0;
  Free := (St And ST_FREE) <> 0;
  { directive ">>" en tete de ligne (dans les deux formats) }
  K := 1;
  While (K <= N) And (S[K] = ' ') Do Inc(K);
  If (K < N) And (S[K] = '>') And (S[K + 1] = '>') And (Free Or (K >= COL_IND) Or (K = 1)) Then
  Begin
    U := UpStr(Copy(S, K, 255));
    If (Copy(U, 1, 4) = '>>D ') Or (U = '>>D') Then
    Begin
      { ligne de debogage du format libre : la suite est du code }
      SetC(K, K + 2, C_IND);
    End
    Else
    Begin
      If Not Free And (N > COL_END) And (K > 1) Then
      Begin
        SetC(K, COL_END, C_PRAG);
        SetC(COL_END + 1, N, C_SEQ);
        U := UpStr(Copy(S, K, COL_END - K + 1));
      End
      Else SetC(K, N, C_PRAG);
      LexLine := DirFormat(U, St);
      Exit;
    End;
  End;
  PicNext := (St And ST_PIC) <> 0;
  Proc := (St And ST_PROC) <> 0;
  If Free Then
  Begin
    A := 1; E := N;
    If (K < N) And (S[K] = '>') Then A := K + 3;
  End
  Else
  Begin
    { zones de numerotation (1-6) et d'identification (73-80) }
    SetC(1, MinI(6, N), C_SEQ);
    If N > COL_END Then SetC(COL_END + 1, N, C_SEQ);
    If N >= COL_IND Then
    Begin
      Ch := S[COL_IND];
      If (Ch = '*') Or (Ch = '/') Then
      Begin
        SetC(COL_IND, MinI(N, COL_END), C_CMT);
        LexLine := St;
        Exit;
      End;
      If Ch = '$' Then
      Begin
        { directive du COBOL de Micro Focus : $SET SOURCEFORMAT"FREE" }
        SetC(COL_IND, MinI(N, COL_END), C_PRAG);
        LexLine := DirFormat(UpStr(Copy(S, COL_IND, COL_END - COL_IND + 1)), St);
        Exit;
      End;
      If Ch <> ' ' Then SetC(COL_IND, COL_IND, C_IND);
    End;
    A := COL_A; E := MinI(N, COL_END);
  End;
  PrevA := 0; PrevB := 0; PrevU := '';
  AfterFunc := False;
  Fst := True;
  K := A;
  While K <= E Do
  Begin
    Ch := S[K];
    If Ch = ' ' Then
    Begin
      Inc(K);
      Continue;
    End;
    { commentaire en fin de ligne }
    If (Ch = '*') And (K < E) And (S[K + 1] = '>') Then
    Begin
      SetC(K, E, C_CMT);
      Break;
    End;
    { chaine PICTURE : jusqu'au blanc ; un point, une virgule ou un
      point-virgule final n'en fait pas partie ; "IS" peut la preceder }
    If PicNext Then
    Begin
      J := K;
      While (J <= E) And (S[J] <> ' ') Do Inc(J);
      If (J - K = 2) And (UpCase(S[K]) = 'I') And (UpCase(S[K + 1]) = 'S') Then
      Begin
        SetC(K, K + 1, C_KW);
        K := J;
        Continue;
      End;
      B := J - 1;
      If (B > K) And ((S[B] = '.') Or (S[B] = ',') Or (S[B] = ';')) Then Dec(B);
      SetC(K, B, C_PIC);
      PicNext := False;
      Fst := False;
      K := J;
      Continue;
    End;
    If (Ch = '"') Or (Ch = '''') Then
    Begin
      K := LexString(S, K, E);
      Fst := False;
      Continue;
    End;
    { nombre sans partie entiere : .050 }
    If (Ch = '.') And (K < E) And IsDigit(S[K + 1]) And ((K = A) Or (S[K - 1] = ' ') Or (S[K - 1] = '(') Or
       (S[K - 1] = '+') Or (S[K - 1] = '-')) Then
    Begin
      J := K + 1;
      While (J <= E) And IsDigit(S[J]) Do Inc(J);
      SetC(K, J - 1, C_NUM);
      K := J;
      Fst := False;
      Continue;
    End;
    { signe d'un litteral numerique }
    If ((Ch = '+') Or (Ch = '-')) And (K < E) And IsDigit(S[K + 1]) And
       ((K = A) Or (S[K - 1] = ' ') Or (S[K - 1] = '(')) Then
    Begin
      SetC(K, K, C_NUM);
      Inc(K);
      Continue;
    End;
    If IsIdCh(Ch) And (Ch <> '-') Then
    Begin
      J := K;
      While (J <= E) And IsIdCh(S[J]) Do Inc(J);
      { litteral prefixe : X"41", N"...", Z"...", NX"...", G"...", B"..." }
      If (J <= E) And ((S[J] = '"') Or (S[J] = '''')) And (J - K <= 2) Then
      Begin
        U := UpStr(Copy(S, K, J - K));
        If (U = 'X') Or (U = 'N') Or (U = 'Z') Or (U = 'NX') Or (U = 'G') Or (U = 'B') Or (U = 'BX') Or
           (U = 'H') Then
        Begin
          SetC(K, J - 1, C_STR);
          K := LexString(S, J, E);
          Fst := False;
          Continue;
        End;
      End;
      { un mot ne finit pas par un tiret }
      While (J - 1 > K) And (S[J - 1] = '-') Do Dec(J);
      U := UpStr(Copy(S, K, J - K));
      If AllDigits(U) Then
      Begin
        { litteral numerique : 12, 3.14, 1.5E+3 }
        If (J < E) And (S[J] = '.') And IsDigit(S[J + 1]) Then
        Begin
          Inc(J);
          While (J <= E) And IsDigit(S[J]) Do Inc(J);
          If (J < E) And (UpCase(S[J]) = 'E') And (IsDigit(S[J + 1]) Or (S[J + 1] = '+') Or (S[J + 1] = '-')) Then
          Begin
            J := J + 2;
            While (J <= E) And IsDigit(S[J]) Do Inc(J);
          End;
        End;
        SetC(K, J - 1, C_NUM);
        K := J;
        Fst := False;
        PrevU := '';
        PrevA := 0;
        Continue;
      End;
      Cl := C_TEXT;
      If AfterFunc Then
      Begin
        AfterFunc := False;
        If IsFunc(U) Then Cl := C_FUNC;
      End;
      { suite d'un nom a balise de livre de copie (:PFX:-TYPE) : pas un
        mot reserve }
      If (K > A) And (S[K - 1] = '-') Then
      Begin
        SetC(K, J - 1, C_TEXT);
        PrevA := K; PrevB := J - 1; PrevU := U;
        Fst := False;
        K := J;
        Continue;
      End;
      If Cl = C_TEXT Then
      Begin
        If (U = 'DIVISION') Or (U = 'SECTION') Then
        Begin
          Cl := C_DIV;
          { le nom qui precede : en-tete de division ou de section }
          If PrevA > 0 Then SetC(PrevA, PrevB, C_DIV);
          If U = 'DIVISION' Then Proc := PrevU = 'PROCEDURE';
        End
        Else If U = 'FUNCTION' Then
        Begin
          Cl := C_FUNC;
          AfterFunc := True;
        End
        Else If IsFig(U) Then Cl := C_NUM
        Else If IsCobKw(U) Then Cl := C_KW
        Else If IsSpReg(U) Then Cl := C_FUNC
        Else If Proc And Fst Then
        Begin
          { nom de paragraphe : mot seul suivi d'un point (en zone A en
            format fixe) }
          B := J;
          While (B <= E) And (S[B] = ' ') Do Inc(B);
          If (B <= E) And (S[B] = '.') And (Free Or (K < COL_B)) Then
          Begin
            If Free Then
            Begin
              Inc(B);
              While (B <= E) And (S[B] = ' ') Do Inc(B);
              If (B > E) Or ((S[B] = '*') And (B < E) And (S[B + 1] = '>')) Then Cl := C_DIV;
            End
            Else Cl := C_DIV;
          End;
        End;
      End;
      SetC(K, J - 1, Cl);
      If (U = 'PIC') Or (U = 'PICTURE') Then PicNext := True;
      PrevA := K; PrevB := J - 1; PrevU := U;
      Fst := False;
      K := J;
      Continue;
    End;
    Inc(K);
  End;
  St := 0;
  If Free Then St := St Or ST_FREE;
  If PicNext Then St := St Or ST_PIC;
  If Proc Then St := St Or ST_PROC;
  LexLine := St;
End;

{ etat du debut du document W : format libre ou fixe }
Function InitSt(W : LongInt) : LongInt;
Begin
  If Wins[W].Free Then InitSt := ST_FREE Else InitSt := ST_NORMAL;
End;

{ etat du lexeur au debut de la ligne I de la fenetre W (cache dans le
  bloc du document, valide jusqu'a StValid) }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  If I <= 0 Then
  Begin
    StateAt := InitSt(W);
    Exit;
  End;
  If I > Wins[W].NLines Then I := Wins[W].NLines;
  If Wins[W].StValid < 1 Then
  Begin
    WrB(Wins[W].Mem + Wins[W].StOfs, InitSt(W));
    Wins[W].StValid := 1;
  End;
  K := Wins[W].StValid - 1;
  St := RdB(Wins[W].Mem + Wins[W].StOfs + K);
  While K < I Do
  Begin
    St := LexLine(GetLine(W, K), St, False);
    Inc(K);
    If K < Wins[W].Cap Then WrB(Wins[W].Mem + Wins[W].StOfs + K, St);
    Wins[W].StValid := K + 1;
  End;
  StateAt := RdB(Wins[W].Mem + Wins[W].StOfs + I);
End;

{ la ligne I de W est-elle en format libre ? }
Function FreeAt(W, I : LongInt) : Boolean;
Begin
  FreeAt := (StateAt(W, I) And ST_FREE) <> 0;
End;

{ fenetre Plan : genres des lignes (voir BuildPlan) }
Const
  PK_PROG = 1; PK_DIV = 2; PK_SECT = 3; PK_PARA = 4; PK_DATA = 5; PK_FILE = 6; PK_COPY = 7;

Var
  PlanLn : Array[0..MAXPLAN - 1] Of LongInt;   { ligne du source (0 = premiere) }
  PlanKd : Array[0..MAXPLAN - 1] Of Byte;      { genre PK_* }
  PlanN : LongInt;
  PlanWin : LongInt;                           { fenetre Plan (-1 : aucune) }
  PlanSrc : LongInt;                           { fenetre du source analyse }

{ couleurs de la ligne I de W dans Col }
Procedure ColorLine(W, I : LongInt);
Var N, C : LongInt;
Begin
  N := LineLen(W, I);
  If Wins[W].Caption <> '' Then
  Begin
    LexPaint := True;
    SetC(1, N, C_TEXT);
    If (W = PlanWin) And (I < PlanN) Then
    Begin
      { plan : numero de ligne en gris, genre en couleur }
      SetC(1, MinI(N, 6), C_SEQ);
      Case PlanKd[I] Of
        PK_PROG, PK_DIV, PK_SECT : C := C_DIV;
        PK_PARA : C := C_KW;
        PK_DATA : C := C_TYPE;
        PK_FILE : C := C_STR;
        PK_COPY : C := C_PRAG;
      Else
        C := C_TEXT;
      End;
      SetC(7, N, C);
    End;
    Exit;
  End;
  Dummy := LexLine(GetLine(W, I), StateAt(W, I), True);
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

{ largeur des numeros de ligne : autant de chiffres que le numero de la
  derniere ligne (3 au moins) et une colonne de marge ; etroite pour que
  les 72 colonnes du format fixe tiennent dans une fenetre agrandie en
  640 x 480 }
Function GutW(W : LongInt) : LongInt;
Var N, D : LongInt;
Begin
  If ShowLines And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then
  Begin
    N := Wins[W].NLines;
    D := 1;
    While N >= 10 Do
    Begin
      N := N Div 10;
      Inc(D);
    End;
    GutW := (MaxI(3, D) + 1) * CHW;
  End
  Else GutW := 0;
End;

{ abscisse du premier caractere affiche }
Function TextX0(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  TextX0 := X1 + GutW(W) + TXM;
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
  Cols := MaxI(1, (X2 - X1 - GutW(W) - TXM) Div CHW);
End;

Function ContentLines(W : LongInt) : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount Else ContentLines := Wins[W].NLines;
End;

Function TargetName(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetName := 'Windows (PE)';
    TG_DOS : TargetName := 'DOS (MZ)';
  Else
    TargetName := 'OS/2 (LX)';
  End;
End;

Function TargetOpt(T : LongInt) : String;
Begin
  Case T Of
    TG_WIN : TargetOpt := 'WIN';
    TG_DOS : TargetOpt := 'DOS';
  Else
    TargetOpt := 'OS2';
  End;
End;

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
  Else If Wins[W].Caption <> '' Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'SANSNOM' + IStr(Wins[W].Untitled) + '.CBL'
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

{ texte en gras : la passe de WinDrawText (fond opaque) est redoublee
  d'un point vers la droite par GpiCharStringAt (fond laisse tel quel ;
  ligne de base a 4 points du bas de la cellule) }
Procedure BoldAt(Hps, X, Y, XMax : LongInt; S : String; Fg : LongInt);
Var P : Array[0..1] Of LongInt; N : LongInt;
Begin
  N := Length(S);
  If X + 1 + N * CHW > XMax Then N := (XMax - X - 1) Div CHW;
  If N <= 0 Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, Fg);
  P[0] := X + 1; P[1] := CH - Y - CHH + 4;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), N, LongInt(@TxtBuf));
End;

{ regle des colonnes du format fixe : reperes discrets avant les
  colonnes 7 (indicateur), 8 (zone A), 12 (zone B) et apres la colonne
  72 (zone d'identification), sur la hauteur d'une ligne }
Procedure PaintGuides(Hps, X0, Y, X2, Lc : LongInt);
Const GC : Array[0..3] Of LongInt = (7, 8, 12, 73);
Var K, X : LongInt;
Begin
  For K := 0 To 3 Do
  Begin
    X := X0 + (GC[K] - 1 - Lc) * CHW - 1;
    If (X > X0) And (X < X2) Then
    Begin
      If GC[K] = 73 Then DrawLn(Hps, X, Y, X, Y + CHH - 1, CLR_DARKGRAY)
      Else DrawLn(Hps, X, Y, X, Y + CHH - 1, CLR_PALEGRAY);
    End;
  End;
End;

{ une ligne de texte de la fenetre d'edition W }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, G, Mk, MC, E, X0, NB : LongInt;
  Sel, Fixed : Boolean;
  BX : Array[1..8] Of LongInt; BS : Array[1..8] Of String[90];
Begin
  NB := 0;
  G := GutW(W);
  X0 := X1 + G + TXM;
  FillR(Hps, X1 + G, Y, X2, Y + CHH, CLR_WHITE);
  Mk := 0; MC := 0;
  If I < Wins[W].NLines Then Mk := LineMark(I, MC);
  { numeros de ligne (erreur : fond rouge, avertissement : jaune fonce) }
  If G > 0 Then
  Begin
    Fg := CLR_DARKGRAY; Bg := CLR_PALEGRAY;
    If Mk = 1 Then Begin Fg := CLR_WHITE; Bg := CLR_RED; End
    Else If Mk = 2 Then Begin Fg := CLR_BLACK; Bg := CLR_BROWN; End;
    FillR(Hps, X1, Y, X1 + G, Y + CHH, Bg);
    If I < Wins[W].NLines Then
    Begin
      S := IStr(I + 1);
      TextAt(Hps, X1 + G - CHW - Length(S) * CHW + 4, Y, X1 + G, S, Fg, Bg);
    End;
  End
  Else If Mk > 0 Then
  Begin
    If Mk = 1 Then FillR(Hps, X1, Y, X1 + 2, Y + CHH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 2, Y + CHH, CLR_BROWN);
  End;
  Lc := Wins[W].LeftC;
  { regle du format fixe (aussi sous la derniere ligne) }
  Fixed := ShowRuler And (Wins[W].Caption = '') And Not FreeAt(W, MinI(I, Wins[W].NLines - 1));
  If I >= Wins[W].NLines Then
  Begin
    If Fixed Then PaintGuides(Hps, X0, Y, X2, Lc);
    Exit;
  End;
  S := GetLine(W, I);
  ColorLine(W, I);
  NC := (X2 - X0) Div CHW;
  X := X0;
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
        Fg := Col[K]; Bg := CLR_WHITE;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
          Bg := CLR_PALEGRAY;
      End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      If (Fg0 = C_DIV) And (Bg0 = CLR_WHITE) And (NB < 8) Then
      Begin
        Inc(NB); BX[NB] := X; BS[NB] := Copy(Run, 1, 90);
      End;
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then
  Begin
    TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
    If (Fg0 = C_DIV) And (Bg0 = CLR_WHITE) And (NB < 8) Then
    Begin
      Inc(NB); BX[NB] := X; BS[NB] := Copy(Run, 1, 90);
    End;
  End;
  { reperes de colonnes entre les caracteres, puis le gras des en-tetes
    par-dessus (le repere ne coupe pas un en-tete de division) }
  If Fixed Then PaintGuides(Hps, X0, Y, X2, Lc);
  For K := 1 To NB Do BoldAt(Hps, BX[K], Y, X2, BS[K], C_DIV);
  { colonne du diagnostic soulignee (jusqu'a la fin du mot) }
  If (Mk > 0) And (MC >= 1) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := X0 + (MC - 1 - Lc) * CHW;
    X := X0 + (E - Lc) * CHW;
    If K < X0 Then K := X0;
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
    X := X0 + (Wins[W].CX - Lc) * CHW;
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
  NICON = 15;
  { boutons : commande (0 : separateur) et icone }
  NTB = 18;
  TbCmd : Array[0..NTB - 1] Of LongInt = (CM_NEW, CM_OPEN, CM_SAVE, 0, CM_CUT, CM_COPY, CM_PASTE, 0,
    CM_UNDO, CM_REDO, CM_FIND, CM_PLAN, CM_GODEF, 0, CM_COMPILE, CM_RUN, CM_STOP, CM_VMSG);
  TbIco : Array[0..NTB - 1] Of LongInt = (0, 1, 2, -1, 3, 4, 5, -1, 6, 7, 8, 13, 14, -1, 9, 10, 11, 12);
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
    { 9 Compiler : COBOL (CB) }
    '................', '..bbbb..kkkkk...', '.bb..bb.kk..kk..', '.bb.....kk..kk..',
    '.bb.....kkkkk...', '.bb.....kk..kk..', '.bb..bb.kk..kk..', '..bbbb..kkkkk...',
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
    { 13 Plan du programme (divisions, sections, paragraphes) }
    '................', '.kkkk...........', '.kBBk.kkkkkkkk..', '.kkkk...........',
    '..g.............', '..g..kkk........', '..ggggBk.kkkkkk.', '..g..kkk........',
    '..g.............', '..g..kkk........', '..ggggBk.kkkkkk.', '..g..kkk........',
    '..g.............', '..g..kkk........', '..ggggBk.kkkk...', '.....kkk........',
    { 14 Aller a la definition }
    '................', '....kkkkkkkkk...', '....kwwwwwwwkk..', '....kwkkkkwwkwk.',
    '....kwwwwwwwkkkk', '....kwkkkkkkkwwk', '..R.kwwwwwwwwwwk', '..RRkwBBBBBBBBwk',
    'RRRRRwBBBBBBBBwk', '..RRkwwwwwwwwwwk', '..R.kwkkkkkkkwwk', '....kwwwwwwwwwwk',
    '....kwkkkkkkwwwk', '....kwwwwwwwwwwk', '....kkkkkkkkkkkk', '................');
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
    CM_NEW : TbHint := 'Nouveau programme COBOL (Ctrl+N)';
    CM_OPEN : TbHint := 'Ouvrir un fichier (Ctrl+O)';
    CM_SAVE : TbHint := 'Enregistrer (F2)';
    CM_CUT : TbHint := Acc('Couper la s^election (Ctrl+X)');
    CM_COPY : TbHint := Acc('Copier la s^election (Ctrl+C)');
    CM_PASTE : TbHint := 'Coller (Ctrl+V)';
    CM_UNDO : TbHint := 'Annuler (Ctrl+Z)';
    CM_REDO : TbHint := Acc('R^etablir (Ctrl+Y)');
    CM_FIND : TbHint := 'Rechercher (Ctrl+F)';
    CM_PLAN : TbHint := 'Plan du programme (F11)';
    CM_GODEF : TbHint := Acc('Aller ^a la d^efinition (F12)');
    CM_COMPILE : TbHint := 'Compiler (F9)';
    CM_RUN : TbHint := Acc('Ex^ecuter (Ctrl+F9)');
    CM_STOP : TbHint := Acc('Arr^xter la compilation (^Echap)');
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
    If (TbCmd[K] = CM_STOP) And Not CompBusy Then
      FillR(Hps, X + 9, 10, X + 15, 3 + TbBtnH - 7, CLR_DARKGRAY)
    Else DrawIcon(Hps, I, X + 4, 6);
  End;
  { cible a droite de la barre }
  If CW > TbX(NTB) + 24 * CHW Then
    TextAt(Hps, CW - 4 - 22 * CHW, 6, CW - 4, 'Cible : ' + TargetName(Target), CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ zone du format fixe de la colonne C (1 = premiere) : Num, Ind, A, B, Id }
Function ZoneName(C : LongInt) : String;
Begin
  If C < COL_IND Then ZoneName := 'Num'
  Else If C = COL_IND Then ZoneName := 'Ind'
  Else If C < COL_B Then ZoneName := 'A'
  Else If C <= COL_END Then ZoneName := 'B'
  Else ZoneName := 'Id';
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
  { champs de droite : cible (ecran large), format et zone, insertion,
    modifie, ligne:colonne }
  If CW >= 760 Then
  Begin
    S := TargetName(Target);
    X := R - 12 * CHW - 8;
    Bevel(Hps, X, Y + 3, R, CH - 2, False);
    TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
    R := X - 4;
  End;
  S := '';
  If (W >= 0) And (Wins[W].Caption = '') Then
  Begin
    If FreeAt(W, Wins[W].CY) Then S := 'Libre'
    Else S := 'Fixe ' + ZoneName(Wins[W].CX + 1);
  End;
  X := R - 8 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKBLUE, CLR_PALEGRAY);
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
  Else If CompBusy Then S := Acc('Compilation en cours (^Echap : arr^xter)...')
  Else S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F11 Plan  F12 D^efinition  F1 Aide');
  If (StatusMsg = '') And Not CompBusy And ((X - 14) Div CHW < Length(S)) Then
    S := Acc('F9 Compiler  Ctrl+F9 Ex^ecuter  F1 Aide');
  Bevel(Hps, 4, Y + 3, X - 4, CH - 2, False);
  TextAt(Hps, 8, Y + 4, X - 6, S, CLR_BLACK, CLR_PALEGRAY);
End;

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
      TextCenter(Hps, 0, WorkTop, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N), Ouvrir (Ctrl+O) ou Exemples : un programme COBOL'),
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

{ titre de la fenetre principale : "Cobol Developer - FICHIER.CBL" }
Procedure FmtState; Forward;

Procedure UpdateTitle;
Var W : LongInt; T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  FmtState;
  W := SrcWin;
  T := PRODUCT;
  If W >= 0 Then
  Begin
    If Wins[W].Caption <> '' Then T := T + ' - ' + Wins[W].Caption
    Else If Wins[W].FileName <> '' Then T := T + ' - ' + NameOf(Wins[W].FileName)
    Else T := T + ' - SANSNOM' + IStr(Wins[W].Untitled) + '.CBL';
  End;
  If ProjName <> '' Then T := T + ' [' + NameOf(ProjName) + ']';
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
  Wins[W].Free := OptFreeNew;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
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
  enregistre les fichiers modifies dans leur encodage : COBOLC lit les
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

{ format libre d'un fichier d'apres son texte (Lines premieres lignes) :
  directive >>SOURCE ... FREE, ou code qui commence dans les colonnes 1
  a 6 (IDENTIFICATION, PROGRAM-ID, *>...) ; sinon format fixe }
Var DetFree, DetDone : Boolean;
    DetN : LongInt;

Procedure DetReset;
Begin
  DetFree := False; DetDone := False; DetN := 0;
End;

Procedure DetFeed(Const S : String);
Var U, W1 : String; K : LongInt;
Begin
  If DetDone Or (Trim(S) = '') Then Exit;
  Inc(DetN);
  If DetN > 60 Then
  Begin
    DetDone := True;
    Exit;
  End;
  U := UpStr(S);
  K := IndentOf(U);
  If Copy(U, K + 1, 2) = '>>' Then
  Begin
    If Pos('SOURCE', U) > 0 Then
    Begin
      DetFree := Pos('FREE', U) > 0;
      DetDone := True;
    End;
    Exit;
  End;
  If (Length(U) >= COL_IND) And (U[COL_IND] = '$') And (Pos('SOURCEFORMAT', U) > 0) Then
  Begin
    DetFree := Pos('FREE', U) > 0;
    DetDone := True;
    Exit;
  End;
  If K < COL_IND - 1 Then
  Begin
    { du texte avant la colonne 7 : numero de sequence (chiffres) ou code
      du format libre }
    W1 := Copy(U, K + 1, 255);
    K := 1;
    While (K <= Length(W1)) And IsIdCh(W1[K]) Do Inc(K);
    W1 := Copy(W1, 1, K - 1);
    If (Copy(U, IndentOf(U) + 1, 2) = '*>') Or (W1 = 'IDENTIFICATION') Or (W1 = 'ID') Or
       (W1 = 'PROGRAM-ID') Or (W1 = 'ENVIRONMENT') Or (W1 = 'DATA') Or (W1 = 'PROCEDURE') Or
       (W1 = 'WORKING-STORAGE') Or (W1 = 'COPY') Or (W1 = '01') Or (W1 = 'FD') Then
    Begin
      DetFree := True;
      DetDone := True;
    End;
    Exit;
  End;
  If (K = COL_IND - 1) And ((U[COL_IND] = '*') Or (U[COL_IND] = '/')) Then Exit;
  { premier code en colonne 8 ou plus loin : format fixe }
  DetDone := True;
End;

{ format libre du document W d'apres son texte (a l'ouverture) }
Function DetectFree(W : LongInt) : Boolean;
Var K : LongInt;
Begin
  DetReset;
  For K := 0 To MinI(Wins[W].NLines, 200) - 1 Do
  Begin
    DetFeed(GetLine(W, K));
    If DetDone Then Break;
  End;
  DetectFree := DetFree;
End;

{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu. Sources UTF-8 : le fichier entier est garde
  tel quel (RawMem), son encodage detecte (ForceEnc : Rouvrir en...) et
  chaque ligne retient son origine (voir RawUnits et SaveFile) ; le
  format (fixe ou libre) est devine d'apres le texte (DetectFree) }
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
  Wins[W].Free := DetectFree(W);
  Wins[W].StValid := 0;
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
  If Not HasExt(N) And Not FileExists(N) Then
  Begin
    If FileExists(N + '.CBL') Then N := N + '.CBL'
    Else If FileExists(N + '.COB') Then N := N + '.COB'
    Else If FileExists(N + '.CPY') Then N := N + '.CPY'
    Else N := N + '.CBL';
  End;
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
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes';
  AddRecent(N);
  UpdateWinMenu;
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Begin
  If W = MsgWin Then MsgWin := -1;
  If W = PlanWin Then PlanWin := -1;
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
  If (MsgWin >= 0) And Wins[MsgWin].Used Then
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
    StatusMsg := Acc('Fen^xtre en lecture seule (aide ou plan de Cobol Developer)');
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

{ --- analyse des lignes et retrait automatique du COBOL ---
  CodeLine : la ligne en MAJUSCULES sans ses commentaires, litteraux,
  chaines PICTURE, directives, zones de numerotation et d'identification
  et indicateur (remplaces par des blancs, les colonnes sont gardees) ;
  CodeOfSt : la meme, sans blancs aux extremites. St : etat du lexeur au
  debut de la ligne (voir LexLine). }
Function CodeLine(S : String; St : LongInt) : String;
Var K : LongInt;
Begin
  Dummy := LexLine(S, St, True);
  For K := 1 To Length(S) Do
    If (Col[K] = C_CMT) Or (Col[K] = C_STR) Or (Col[K] = C_PRAG) Or (Col[K] = C_SEQ) Or (Col[K] = C_PIC) Or
       (Col[K] = C_IND) Then S[K] := ' '
    Else S[K] := UpCase(S[K]);
  CodeLine := TrimR(S);
End;

Function CodeOfSt(S : String; St : LongInt) : String;
Begin
  CodeOfSt := Trim(CodeLine(S, St));
End;

Function CodeOfStr(S : String) : String;
Begin
  CodeOfStr := CodeOfSt(S, ST_NORMAL);
End;

Function CodeOf(W, L : LongInt) : String;
Begin
  CodeOf := CodeOfSt(GetLine(W, L), StateAt(W, L));
End;

{ colonne (0 = premiere) du premier caractere de code de la ligne L de W
  (-1 : ligne sans code) }
Function CodeCol(W, L : LongInt) : LongInt;
Var S : String; K : LongInt;
Begin
  S := CodeLine(GetLine(W, L), StateAt(W, L));
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  If K >= Length(S) Then CodeCol := -1 Else CodeCol := K;
End;

{ debut du code d'une ligne de texte : colonne (0 = premiere) du premier
  caractere non blanc apres la zone de numerotation et l'indicateur en
  format fixe (Fixed), apres le debut en format libre }
Function LeadOf(Const S : String; Fixed : Boolean) : LongInt;
Var K : LongInt;
Begin
  If Fixed Then K := COL_A - 1 Else K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  LeadOf := K;
End;

{ le texte T se termine-t-il par le mot Wd (precede d'un blanc, d'une
  parenthese ou du debut) ? }
Function EndsWord(Const T, Wd : String) : Boolean;
Var N, M : LongInt;
Begin
  EndsWord := False;
  N := Length(T); M := Length(Wd);
  If N < M Then Exit;
  If Copy(T, N - M + 1, M) <> Wd Then Exit;
  If N = M Then EndsWord := True
  Else EndsWord := Not IsIdCh(T[N - M]);
End;

{ le texte T commence-t-il par le mot Wd ? }
Function StartsWord(Const T, Wd : String) : Boolean;
Var M : LongInt;
Begin
  M := Length(Wd);
  StartsWord := (Copy(T, 1, M) = Wd) And ((Length(T) = M) Or Not IsIdCh(T[M + 1]));
End;

{ le mot N (1 = premier) du texte T (sans le point final) }
Function WordN(Const T : String; N : LongInt) : String;
Var K, J, I : LongInt;
Begin
  WordN := '';
  K := 1;
  I := 0;
  While K <= Length(T) Do
  Begin
    While (K <= Length(T)) And Not IsIdCh(T[K]) Do Inc(K);
    If K > Length(T) Then Exit;
    J := K;
    While (J <= Length(T)) And IsIdCh(T[J]) Do Inc(J);
    Inc(I);
    If I = N Then
    Begin
      WordN := Copy(T, K, J - K);
      Exit;
    End;
    K := J;
  End;
End;

{ nombre de mots de T }
Function WordCount(Const T : String) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (N < 40) And (WordN(T, N + 1) <> '') Do Inc(N);
  WordCount := N;
End;

{ en-tete de division ("xxx DIVISION ...") ? T : code en majuscules }
Function IsDivHead(Const T : String) : Boolean;
Begin
  IsDivHead := (WordN(T, 2) = 'DIVISION') And ((WordN(T, 1) = 'IDENTIFICATION') Or (WordN(T, 1) = 'ID') Or
               (WordN(T, 1) = 'ENVIRONMENT') Or (WordN(T, 1) = 'DATA') Or (WordN(T, 1) = 'PROCEDURE'));
End;

{ en-tete de section ("xxx SECTION." , "xxx SECTION nn.") ? }
Function IsSectHead(Const T : String) : Boolean;
Begin
  IsSectHead := (WordN(T, 2) = 'SECTION') And (T[Length(T)] = '.');
End;

{ nom de paragraphe : un mot seul suivi d'un point, qui n'est pas un mot
  reserve }
Function IsParaHead(Const T : String) : Boolean;
Var Wd : String;
Begin
  IsParaHead := False;
  If (Length(T) < 2) Or (T[Length(T)] <> '.') Then Exit;
  Wd := Trim(Copy(T, 1, Length(T) - 1));
  If (Wd = '') Or (WordN(Wd, 1) <> Wd) Then Exit;
  IsParaHead := Not IsCobKw(Wd) And Not AllDigits(Wd);
End;

{ phrases conditionnelles qui ouvrent un niveau (AT END, INVALID KEY...) }
Function IsCondPhrase(Const T : String) : Boolean;
Const PH = '|AT END|NOT AT END|END|INVALID KEY|NOT INVALID KEY|INVALID|NOT INVALID|ON SIZE ERROR|' +
           'NOT ON SIZE ERROR|SIZE ERROR|NOT SIZE ERROR|ON EXCEPTION|NOT ON EXCEPTION|EXCEPTION|' +
           'ON OVERFLOW|NOT ON OVERFLOW|OVERFLOW|AT END-OF-PAGE|AT EOP|NOT AT END-OF-PAGE|';
Begin
  IsCondPhrase := (T <> '') And (Pos('|' + T + '|', PH) > 0);
End;

{ une ligne de code (CodeOf, en majuscules) ouvre-t-elle un niveau ? (la
  suivante prend 4 colonnes de plus) : IF, ELSE, EVALUATE, WHEN, PERFORM
  en ligne (UNTIL, VARYING, TIMES, WITH TEST, seul), phrases
  conditionnelles ; jamais une ligne terminee par un point }
Function CobOpens(Const T : String) : Boolean;
Var W1, W2 : String;
Begin
  CobOpens := False;
  If (T = '') Or (T[Length(T)] = '.') Then Exit;
  W1 := WordN(T, 1);
  If (W1 = 'IF') Or (W1 = 'ELSE') Or (W1 = 'EVALUATE') Or (W1 = 'WHEN') Then
  Begin
    { IF ... END-IF sur une seule ligne : rien a ouvrir }
    CobOpens := (Pos('END-IF', T) = 0) And (Pos('END-EVALUATE', T) = 0);
    Exit;
  End;
  If W1 = 'PERFORM' Then
  Begin
    W2 := WordN(T, 2);
    CobOpens := ((W2 = '') Or (W2 = 'UNTIL') Or (W2 = 'VARYING') Or (W2 = 'WITH') Or (W2 = 'TEST') Or
                 (W2 = 'FOREVER') Or (AllDigits(W2) And (WordN(T, 3) = 'TIMES'))) And (Pos('END-PERFORM', T) = 0);
    Exit;
  End;
  CobOpens := IsCondPhrase(T);
End;

{ une ligne qui commence par ELSE, WHEN (apres une instruction) ou
  END-xxx (sauf END PROGRAM) ferme le niveau precedent }
Function CobCloser(Const T : String; PrevOpens : Boolean) : Boolean;
Var W1 : String;
Begin
  W1 := WordN(T, 1);
  CobCloser := (W1 = 'ELSE') Or (Copy(W1, 1, 4) = 'END-') Or ((W1 = 'WHEN') And Not PrevOpens) Or
               ((W1 = 'NOT') And IsCondPhrase(T) And Not PrevOpens);
End;

{ ligne de code qui precede L (-1 : aucune) }
Function PrevCodeLine(W, L : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  PrevCodeLine := -1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 500) Do
  Begin
    If CodeOf(W, K) <> '' Then
    Begin
      PrevCodeLine := K;
      Exit;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ colonnes des zones A et B selon le format (0 = premiere colonne) }
Function ZoneA(Free : Boolean) : LongInt;
Begin
  If Free Then ZoneA := 0 Else ZoneA := COL_A - 1;
End;

Function ZoneB(Free : Boolean) : LongInt;
Begin
  If Free Then ZoneB := TABSZ Else ZoneB := COL_B - 1;
End;

{ retrait de la ligne qui suit une ligne de code T (en majuscules) dont le
  code commence en colonne I ; Proc : dans la PROCEDURE DIVISION }
Function IndentAfter(Const T : String; I : LongInt; Proc, Free : Boolean) : LongInt;
Var R : LongInt; W1 : String;
Begin
  R := I;
  If T <> '' Then
  Begin
    W1 := WordN(T, 1);
    If IsDivHead(T) Or IsSectHead(T) Then R := ZoneA(Free)
    Else If Proc And IsParaHead(T) Then R := ZoneB(Free)
    Else If CobOpens(T) Then R := I + TABSZ
    Else If Proc And (T[Length(T)] = '.') Then R := ZoneB(Free)
    Else If AllDigits(W1) And (T[Length(T)] = '.') And (W1 <> '88') And (W1 <> '66') And (W1 <> '77') And
            (Pos(' PIC ', T + ' ') = 0) And (Pos(' PICTURE ', T + ' ') = 0) And (Pos(' VALUE ', T + ' ') = 0) And
            (Pos(' COPY ', ' ' + T + ' ') = 0) Then
      R := I + TABSZ;                  { article de groupe : ses membres un niveau plus loin }
  End;
  If R < ZoneA(Free) Then R := ZoneA(Free);
  IndentAfter := R;
End;

{ la ligne qui ouvre le niveau ferme par la ligne L (ELSE -> IF,
  END-xxx -> xxx, WHEN -> EVALUATE ou SEARCH) ; -1 : introuvable (une
  phrase terminee par un point ferme tous les niveaux) }
Function FindOpener(W, L : LongInt; Const T : String) : LongInt;
Var K, N, D : LongInt; W1, Op, Cl, U, V1, V2 : String;
Begin
  FindOpener := -1;
  W1 := WordN(T, 1);
  If W1 = 'ELSE' Then Begin Op := 'IF'; Cl := 'END-IF'; End
  Else If W1 = 'WHEN' Then Begin Op := 'EVALUATE'; Cl := 'END-EVALUATE'; End
  Else If Copy(W1, 1, 4) = 'END-' Then Begin Op := Copy(W1, 5, 255); Cl := W1; End
  Else Exit;
  K := L - 1;
  N := 0; D := 0;
  While (K >= 0) And (N < 300) Do
  Begin
    U := CodeOf(W, K);
    If U <> '' Then
    Begin
      If U[Length(U)] = '.' Then Exit;
      V1 := WordN(U, 1); V2 := WordN(U, 2);
      If (V1 = Cl) Or ((W1 = 'WHEN') And (V1 = 'END-SEARCH')) Then Inc(D)
      Else If (V1 = Op) Or ((V1 = 'ELSE') And (V2 = Op)) Or ((W1 = 'WHEN') And (V1 = 'SEARCH')) Then
      Begin
        If D = 0 Then
        Begin
          FindOpener := K;
          Exit;
        End;
        Dec(D);
      End;
    End;
    Dec(K);
    Inc(N);
  End;
End;

{ retrait voulu pour la ligne L d'apres les lignes de code precedentes
  (Closer : la ligne L ferme un niveau ou est un en-tete) ; -1 : rien a
  dire }
Function WantIndent(W, L : LongInt; Var Closer : Boolean) : LongInt;
Var P, I, O, St : LongInt; T, PT : String; Op, Free : Boolean;
Begin
  WantIndent := -1;
  Closer := False;
  T := CodeOf(W, L);
  Free := FreeAt(W, L);
  If IsDivHead(T) Or IsSectHead(T) Then
  Begin
    Closer := True;
    WantIndent := ZoneA(Free);
    Exit;
  End;
  P := PrevCodeLine(W, L);
  If P < 0 Then Exit;
  PT := CodeOf(W, P);
  Op := CobOpens(PT);
  St := StateAt(W, P);
  I := IndentAfter(PT, MaxI(0, CodeCol(W, P)), ((St And ST_PROC) <> 0) Or IsDivHead(PT), Free);
  Closer := CobCloser(T, Op);
  If Closer Then
  Begin
    O := FindOpener(W, L, T);
    If O >= 0 Then
    Begin
      I := MaxI(0, CodeCol(W, O));
      If WordN(T, 1) = 'WHEN' Then I := I + TABSZ;
    End
    Else I := MaxI(ZoneB(Free), I - TABSZ);
  End;
  WantIndent := I;
End;

{ mots qui ferment un niveau des qu'ils sont acheves au clavier }
Function CloserWord(Const U : String) : Boolean;
Const CW1 = '|ELSE|WHEN|END-IF|END-PERFORM|END-EVALUATE|END-READ|END-WRITE|END-REWRITE|END-DELETE|' +
            'END-START|END-SEARCH|END-STRING|END-UNSTRING|END-CALL|END-COMPUTE|END-ADD|END-SUBTRACT|';
      CW2 = '|END-MULTIPLY|END-DIVIDE|END-RETURN|END-ACCEPT|END-DISPLAY|END-RECEIVE|';
Begin
  CloserWord := (U <> '') And ((Pos('|' + U + '|', CW1) > 0) Or (Pos('|' + U + '|', CW2) > 0));
End;

{ ramener le code de la ligne L de W (qui commence en colonne Ind) a la
  colonne Want en retirant des blancs ; le curseur suit }
Procedure Reindent(W, L, Ind, Want : LongInt);
Var S : String;
Begin
  If (Want < 0) Or (Want >= Ind) Then Exit;
  S := GetLine(W, L);
  If Trim(Copy(S, Want + 1, Ind - Want)) <> '' Then Exit;
  SetLine(W, L, Copy(S, 1, Want) + Copy(S, Ind + 1, 255));
  If Wins[W].CY = L Then Wins[W].CX := MaxI(0, Wins[W].CX - (Ind - Want));
End;

Var OptUpper : Boolean;                { majuscules automatiques }

{ frappe d'un caractere ; avec les majuscules automatiques, une lettre
  tapee hors d'un litteral, d'un commentaire et des zones de numerotation
  et d'identification passe en majuscule ; ELSE, WHEN ou END-xxx acheve
  seul sur sa ligne revient aussitot au retrait du niveau qu'il ferme }
Procedure TypeChar(W : LongInt; C : Char);
Var S, T : String; Ind, Want, X : LongInt; Cl, Fx : Boolean;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  X := Wins[W].CX + 1;
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, X);
  End
  Else S[X] := C;
  If OptUpper And (C >= 'a') And (C <= 'z') And (Wins[W].Caption = '') Then
  Begin
    Dummy := LexLine(S, StateAt(W, Wins[W].CY), True);
    If (Col[X] <> C_STR) And (Col[X] <> C_CMT) And (Col[X] <> C_SEQ) And (Col[X] <> C_PRAG) Then
      S[X] := UpCase(C);
  End;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  If (UpCase(C) >= 'A') And (UpCase(C) <= 'Z') And (Wins[W].CX = Length(S)) Then
  Begin
    Fx := Not FreeAt(W, Wins[W].CY);
    T := UpStr(Trim(Copy(S, LeadOf(S, Fx) + 1, 255)));
    If CloserWord(T) Then
    Begin
      Ind := LeadOf(S, Fx);
      Want := WantIndent(W, Wins[W].CY, Cl);
      If Cl And (Want >= 0) And (Want < Ind) Then Reindent(W, Wins[W].CY, Ind, Want);
    End;
  End;
  ShowCursor(W);
End;

{ Entree : la ligne courante qui ferme un niveau (ELSE, END-IF...) ou qui
  est un en-tete de division ou de section revient a sa place ; puis la
  ligne est coupee et la nouvelle prend le retrait voulu (zone A apres un
  en-tete, zone B apres un paragraphe ou une phrase terminee, un niveau
  de plus apres IF, ELSE, EVALUATE, WHEN, PERFORM en ligne...) ; en
  format fixe, la zone de numerotation n'est jamais recopiee }
Procedure NewLine(W : LongInt);
Var S, Before, After, T : String; K, I, Ind, Want, St : LongInt; Cl, Fx, Free : Boolean;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  Free := FreeAt(W, Wins[W].CY);
  Fx := Not Free;
  Ind := LeadOf(S, Fx);
  If (Ind < Length(S)) And (Wins[W].CX > Ind) Then
  Begin
    Want := WantIndent(W, Wins[W].CY, Cl);
    If Cl And (Want >= 0) And (Want < Ind) Then
    Begin
      Reindent(W, Wins[W].CY, Ind, Want);
      S := GetLine(W, Wins[W].CY);
    End;
  End;
  Before := TrimR(Copy(S, 1, Wins[W].CX));
  After := Trim(Copy(S, Wins[W].CX + 1, 255));
  St := StateAt(W, Wins[W].CY);
  T := CodeOfSt(Before, St);
  If T <> '' Then
    K := IndentAfter(T, LeadOf(Before, Fx), ((St And ST_PROC) <> 0) Or IsDivHead(T), Free)
  Else
  Begin
    { ligne sans code : le retrait de la ligne (ou du curseur) }
    K := LeadOf(S, Fx);
    If K > Wins[W].CX Then K := Wins[W].CX;
    If Fx And (K < COL_A - 1) Then K := COL_A - 1;
  End;
  If K + Length(After) > MAXLEN Then K := 0;
  I := Wins[W].CY + 1;
  If Not DocIns(W, I, Spaces(K) + After) Then Exit;
  SetLine(W, Wins[W].CY, Before);
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;

{ taquet de tabulation qui suit (Dir > 0) ou precede (Dir < 0) la colonne
  X (0 = premiere) : format fixe 7 (colonne 8), 11 (colonne 12), puis de
  4 en 4 ; format libre de 4 en 4 }
Function TabStop(X : LongInt; Fixed : Boolean; Dir : LongInt) : LongInt;
Var T : LongInt;
Begin
  If Dir > 0 Then
  Begin
    If Fixed And (X < COL_A - 1) Then T := COL_A - 1
    Else If Fixed And (X < COL_B - 1) Then T := COL_B - 1
    Else If Fixed Then T := COL_B - 1 + ((X - (COL_B - 1)) Div TABSZ + 1) * TABSZ
    Else T := (X Div TABSZ + 1) * TABSZ;
  End
  Else
  Begin
    If Fixed And (X <= COL_A - 1) Then T := 0
    Else If Fixed And (X <= COL_B - 1) Then T := COL_A - 1
    Else If Fixed Then T := COL_B - 1 + ((X - (COL_B - 1) - 1) Div TABSZ) * TABSZ
    Else T := ((X - 1) Div TABSZ) * TABSZ;
    If T < 0 Then T := 0;
  End;
  TabStop := T;
End;

Procedure BackSpace(W : LongInt);
Var S, P : String; N, T, B : LongInt; Fx : Boolean;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    Fx := Not FreeAt(W, Wins[W].CY);
    If Fx Then B := COL_A - 1 Else B := 0;
    { dans le retrait du code : revenir au taquet precedent }
    If (Wins[W].CX <= Length(S)) And (Wins[W].CX > B) And (Trim(Copy(S, B + 1, Wins[W].CX - B)) = '') Then
    Begin
      T := MaxI(B, TabStop(Wins[W].CX, Fx, -1));
      N := Wins[W].CX - T;
      Delete(S, T + 1, N);
      SetLine(W, Wins[W].CY, S);
      Wins[W].CX := T;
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

{ Tab : jusqu'au taquet suivant (colonnes 8, 12, 16... en format fixe) }
Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TabStop(Wins[W].CX, Not FreeAt(W, Wins[W].CY), 1) - Wins[W].CX;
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

{ indenter (D > 0) ou desindenter (D < 0) les lignes selectionnees de 4
  colonnes ; en format fixe, les blancs sont ajoutes ou retires en
  colonne 8 : la zone de numerotation et l'indicateur ne bougent pas, et
  une ligne de commentaire n'est pas touchee }
Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N, B : LongInt; S : String; Fx : Boolean;
Begin
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    Fx := Not FreeAt(W, K);
    If Fx Then
    Begin
      If (Length(S) < COL_A) Or (S[COL_IND] = '*') Or (S[COL_IND] = '/') Then Continue;
      B := COL_A - 1;
    End
    Else B := 0;
    If D > 0 Then
    Begin
      If (Trim(Copy(S, B + 1, 255)) <> '') And (Length(S) + TABSZ <= MAXLEN) Then
        SetLine(W, K, Copy(S, 1, B) + Spaces(TABSZ) + Copy(S, B + 1, 255));
    End
    Else
    Begin
      N := 0;
      While (N < TABSZ) And (B + N < Length(S)) And (S[B + N + 1] = ' ') Do Inc(N);
      If N > 0 Then SetLine(W, K, Copy(S, 1, B) + Copy(S, B + N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Wins[W].CX := Wins[W].CX + TABSZ
  Else Wins[W].CX := MaxI(0, Wins[W].CX - TABSZ);
  ClampCursor(W);
End;

{ commenter ou decommenter les lignes selectionnees : en format fixe, "*"
  en colonne 7 (decommenter : "*" ou "/" en colonne 7 redevient un
  blanc) ; en format libre, "*> " au retrait le plus petit des lignes non
  vides (decommenter : "*>" et le blanc qui suit sont retires) }
Procedure CommentBlock(W : LongInt; On : Boolean);
Var L1, L2, K, M, P : LongInt; S, T : String;
Begin
  SelLines(W, L1, L2);
  M := MAXLEN;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If (Trim(S) <> '') And FreeAt(W, K) Then M := MinI(M, IndentOf(S));
  End;
  If M = MAXLEN Then M := 0;
  For K := L1 To L2 Do
  Begin
    S := TrimR(GetLine(W, K));
    If Not FreeAt(W, K) Then
    Begin
      If On Then
      Begin
        If Trim(S) <> '' Then
        Begin
          S := PadTo(S, COL_IND);
          If S[COL_IND] = ' ' Then
          Begin
            S[COL_IND] := '*';
            SetLine(W, K, S);
          End;
        End;
      End
      Else If (Length(S) >= COL_IND) And ((S[COL_IND] = '*') Or (S[COL_IND] = '/')) Then
      Begin
        S[COL_IND] := ' ';
        SetLine(W, K, TrimR(S));
      End;
      Continue;
    End;
    If On Then
    Begin
      If (Trim(S) <> '') And (Length(S) + 3 <= MAXLEN) Then
        SetLine(W, K, Copy(PadTo(S, M), 1, M) + '*> ' + Copy(S, M + 1, 255));
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Copy(T, 1, 2) = '*>' Then
      Begin
        T := Copy(T, 3, 255);
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        SetLine(W, K, Spaces(P) + T);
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
{ Fenetre Messages et diagnostics de COBOLC                               }
{ ==================================================================== }

Var DiagDir : String;                  { repertoire courant de COBOLC (chemins relatifs) }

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

{ Analyse d'une ligne de la sortie de COBOLC (contrat) :
    CHEMIN(ligne,col): erreur: message
    CHEMIN(ligne,col): avertissement: message
    COBOLC: erreur: message              (sans position)
    COBLIB(ligne,col): erreur: message      (bibliotheque integree)
    Compilation reussie : 0 erreur(s), 1 avertissement(s) ...   (bilan)
  Rend le genre (MK_*) ; Fi, Ln, Cl : chemin, ligne, colonne (0 : aucune) ;
  Cd : code eventuel ("erreur E123: ...") ; Tx : message. Accepte aussi
  "error"/"warning", "CHEMIN(ligne)" et "CHEMIN:ligne:col: erreur: ...". }
Function ParseDiag(S : String; Var Fi : String; Var Ln, Cl : LongInt; Var Cd, Tx : String) : LongInt;
Const
  NKW = 5;
  KwTxt : Array[1..NKW] Of String[20] = (': erreur fatale', ': erreur', ': avertissement', ': error', ': warning');
  KwKind : Array[1..NKW] Of LongInt = (MK_ERR, MK_ERR, MK_WARN, MK_ERR, MK_WARN);
Var P, K, Q, E, V, I, N : LongInt; U, Head, Pos2 : String; Kind : LongInt;
Begin
  ParseDiag := MK_INFO;
  Fi := ''; Ln := 0; Cl := 0; Cd := ''; Tx := Trim(S);
  U := LowStr(S);
  Kind := MK_INFO; P := 0; Q := 0;
  For I := 1 To NKW Do
    If Kind = MK_INFO Then
    Begin
      K := Pos(KwTxt[I], U);
      If K > 0 Then
      Begin
        Q := K + Length(KwTxt[I]);
        { le mot doit finir la (pas "erreurs") }
        If (Q > Length(U)) Or (U[Q] = ':') Or (U[Q] = ' ') Then
        Begin
          Kind := KwKind[I];
          P := K;
        End;
      End;
    End;
  If Kind = MK_INFO Then
  Begin
    { bilan : "n erreur(s), m avertissement(s)" (ou "Compilation reussie/echouee") }
    K := Pos('erreur(s)', U);
    If (K > 0) And (Pos('avertissement(s)', U) > 0) Then
    Begin
      Q := K - 1;
      While (Q > 0) And (U[Q] = ' ') Do Dec(Q);
      N := 0; V := 1; E := 0;
      While (Q > 0) And IsDigit(U[Q]) Do
      Begin
        N := N + (Ord(U[Q]) - 48) * V;
        V := V * 10;
        Inc(E);
        Dec(Q);
      End;
      If E > 0 Then
      Begin
        If N = 0 Then ParseDiag := MK_OK Else ParseDiag := MK_FAIL;
        Exit;
      End;
    End;
    If Pos('compilation ', U) = 1 Then
    Begin
      If (Pos('compilation r', U) = 1) And (Pos('ussi', U) > 0) Then ParseDiag := MK_OK
      Else If Pos('chou', U) > 0 Then ParseDiag := MK_FAIL;
    End;
    Exit;
  End;
  Head := Copy(S, 1, P - 1);
  { code eventuel entre le mot et les deux-points }
  K := Q;
  If (K <= Length(S)) And (S[K] = ' ') Then
  Begin
    While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
    E := K;
    While (E <= Length(S)) And (S[E] <> ':') And (S[E] <> ' ') Do Inc(E);
    If (E <= Length(S)) And (S[E] = ':') And (E > K) Then
    Begin
      Cd := UpStr(Copy(S, K, E - K));
      K := E + 1;
    End
    Else K := Q;
  End
  Else If (K <= Length(S)) And (S[K] = ':') Then Inc(K);
  Tx := Trim(Copy(S, K, 255));
  { position : CHEMIN(ligne,col), CHEMIN(ligne) ou CHEMIN:ligne:col }
  Head := TrimR(Head);
  If (Head <> '') And (Head[Length(Head)] = ')') Then
  Begin
    K := Length(Head);
    While (K > 0) And (Head[K] <> '(') Do Dec(K);
    If K > 0 Then
    Begin
      Pos2 := Copy(Head, K + 1, Length(Head) - K - 1);
      Fi := Trim(Copy(Head, 1, K - 1));
      Q := Pos(',', Pos2);
      If Q > 0 Then
      Begin
        Val(Trim(Copy(Pos2, 1, Q - 1)), V, E);
        If E = 0 Then Ln := V;
        Val(Trim(Copy(Pos2, Q + 1, 255)), V, E);
        If E = 0 Then Cl := V;
      End
      Else
      Begin
        Val(Trim(Pos2), V, E);
        If E = 0 Then Ln := V;
      End;
    End;
  End
  Else If (Length(Head) > 3) And IsDigit(Head[Length(Head)]) Then
  Begin
    { style GNAT : FICHIER:12:5 }
    K := Length(Head);
    While (K > 2) And (Head[K] <> ':') Do Dec(K);
    Val(Copy(Head, K + 1, 255), V, E);
    If (K > 2) And (E = 0) Then
    Begin
      Q := K - 1;
      While (Q > 2) And (Head[Q] <> ':') Do Dec(Q);
      If (Q > 2) And (Q < K - 1) Then
      Begin
        Val(Copy(Head, Q + 1, K - Q - 1), N, E);
        If E = 0 Then
        Begin
          Ln := N; Cl := V; Fi := Trim(Copy(Head, 1, Q - 1));
        End
        Else
        Begin
          Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
        End;
      End
      Else
      Begin
        Ln := V; Fi := Trim(Copy(Head, 1, K - 1));
      End;
    End
    Else Fi := Head;
  End
  Else If (UpStr(Head) <> 'COBOLC') And (UpStr(Head) <> 'COBOLC.EXE') Then Fi := Head;
  ParseDiag := Kind;
End;

{ ajouter une ligne de COBOLC a la fenetre Messages (chemins abreges en
  NOM.CBL) ; rend le genre }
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
    If UpStr(Fi) = 'COBLIB' Then
    Begin
      { bibliotheque integree a COBOLC : pas de fichier a ouvrir }
      If Ln > 0 Then T := 'COBLIB(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
      Else T := 'COBLIB: ' + T + ': ' + Tx;
      MsgAdd(T, Kind, -1, -1, 0);
      Exit;
    End;
    { chemin relatif (COBOLC sans /FULLPATHS) : relatif au repertoire de COBOLC }
    If (Fi <> '') And (Pos(':', Fi) = 0) And (Fi[1] <> '\') Then Fi := DiagDir + Fi;
    If Fi <> '' Then F := AddMsgFile(FullPath(Fi));
    If Fi = '' Then T := 'COBOLC: ' + T + ': ' + Tx
    Else If Ln > 0 Then T := NameOf(Fi) + '(' + IStr(Ln) + ',' + IStr(Cl) + '): ' + T + ': ' + Tx
    Else T := NameOf(Fi) + ': ' + T + ': ' + Tx;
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
    StatusMsg := Acc('Aucun message : compilez d''abord (F9)');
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
{ Reglages (COBOLDEV.INI) et fichiers recents                              }
{ ==================================================================== }

Var
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;   { position enregistree de la fenetre }
  CobcFixed : String;                              { chemin de COBOLC choisi dans les Options }
  OptNoWarn, OptNoChecks : Boolean;                { /NOWARN, /NOCHECKS }
  OptStack : LongInt;                              { /STACK:octets (0 : valeur de COBOLC) }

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
    IniPath := WorkDir + 'COBOLDEV.INI';
    Assign(F, IniPath);
    {$I-} Rewrite(F); {$I+}
    If IOResult <> 0 Then Exit;
  End;
  WriteLn(F, '; Cobol Developer - reglages');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Inclure=', OptInc);
  WriteLn(F, 'LimiteErreurs=', OptErrLim);
  WriteLn(F, 'Sortie=', OptOut);
  WriteLn(F, 'Autres=', OptExtra);
  WriteLn(F, 'Pause=', BoolStr(OptPause));
  WriteLn(F, 'Parametres=', RunParams);
  WriteLn(F, 'Cobolc=', CobcFixed);
  WriteLn(F, 'SansAvertissements=', BoolStr(OptNoWarn));
  WriteLn(F, 'SansControles=', BoolStr(OptNoChecks));
  WriteLn(F, 'Pile=', OptStack);
  WriteLn(F, 'Outils=', BoolStr(ShowTool));
  WriteLn(F, 'Etat=', BoolStr(ShowStatus));
  WriteLn(F, 'Numeros=', BoolStr(ShowLines));
  WriteLn(F, 'Regle=', BoolStr(ShowRuler));
  WriteLn(F, 'FormatLibre=', BoolStr(OptFreeNew));
  WriteLn(F, 'Majuscules=', BoolStr(OptUpper));
  WriteLn(F, 'Fenetre=', WinPosX, ',', WinPosY, ',', WinPosW, ',', WinPosH);
  WriteLn(F, 'Dossier=', DlgDir);
  For K := 1 To MAXREC Do
    If Recent[K] <> '' Then WriteLn(F, 'Recent', K, '=', Recent[K]);
  Close(F);
End;

Procedure IniLoad;
Var F : Text; S, Key, V : String; P, N, E, K : LongInt; A : Array[0..3] Of LongInt;
Begin
  IniPath := ExeDir + 'COBOLDEV.INI';
  If Not FileExists(IniPath) And FileExists(WorkDir + 'COBOLDEV.INI') Then IniPath := WorkDir + 'COBOLDEV.INI';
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
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then Target := TG_WIN Else If V = 'DOS' Then Target := TG_DOS Else Target := TG_OS2;
    End
    Else If Key = 'INCLURE' Then OptInc := V
    Else If Key = 'LIMITEERREURS' Then
    Begin
      If (N >= 1) And (N <= 1000) Then OptErrLim := N;
    End
    Else If Key = 'SORTIE' Then OptOut := V
    Else If Key = 'AUTRES' Then OptExtra := V
    Else If Key = 'PAUSE' Then OptPause := N <> 0
    Else If Key = 'PARAMETRES' Then RunParams := V
    Else If Key = 'COBOLC' Then CobcFixed := V
    Else If Key = 'SANSAVERTISSEMENTS' Then OptNoWarn := N <> 0
    Else If Key = 'SANSCONTROLES' Then OptNoChecks := N <> 0
    Else If Key = 'PILE' Then
    Begin
      If (N = 0) Or ((N >= 4096) And (N <= 16777216)) Then OptStack := N;
    End
    Else If Key = 'OUTILS' Then ShowTool := N <> 0
    Else If Key = 'ETAT' Then ShowStatus := N <> 0
    Else If Key = 'NUMEROS' Then ShowLines := N <> 0
    Else If Key = 'REGLE' Then ShowRuler := N <> 0
    Else If Key = 'FORMATLIBRE' Then OptFreeNew := N <> 0
    Else If Key = 'MAJUSCULES' Then OptUpper := N <> 0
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
    End;
  End;
  Close(F);
End;

{ ==================================================================== }
{ Projet (.CBP)                                                         }
{ ==================================================================== }
{ Fichier texte :
    ; Cobol Developer - projet
    Cible=OS2
    Sortie=PAIE.EXE
    Principal=PAIE.CBL
    Fichier=PAIE.CBL
    Fichier=CALCUL.CBL
    Fichier=EMPLOYE.CPY
  Les chemins sont relatifs au repertoire du projet ; Principal (le
  programme principal, celui que compile COBOLC) est facultatif : sans
  lui, le premier programme principal (PROCEDURE DIVISION sans USING)
  du projet ; les sous-programmes du projet sont donnes a COBOLC a la
  suite du programme principal. }

Function ProjHas(N : String) : Boolean;
Var K : LongInt;
Begin
  ProjHas := False;
  For K := 1 To ProjN Do
    If ProjF[K] = N Then ProjHas := True;
End;

Function ProjSave : Boolean;
Var F : Text; K : LongInt; D : String;
Begin
  ProjSave := False;
  If ProjName = '' Then Exit;
  D := DirOf(ProjName);
  Assign(F, ProjName);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible d''^ecrire le projet ') + ProjName + '.', 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  WriteLn(F, '; Cobol Developer - projet');
  WriteLn(F, 'Cible=', TargetOpt(Target));
  WriteLn(F, 'Sortie=', ProjOut);
  WriteLn(F, 'Principal=', RelTo(ProjMain, D));
  For K := 1 To ProjN Do WriteLn(F, 'Fichier=', RelTo(ProjF[K], D));
  Close(F);
  ProjSave := IOResult = 0;
End;

Procedure SetTarget(T : LongInt); Forward;

Function ProjLoad(N : String) : Boolean;
Var F : Text; S, Key, V, D : String; P : LongInt;
Begin
  ProjLoad := False;
  N := FullPath(N);
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Projet introuvable : ') + N, 'Projet', MB_OK Or MB_ERROR);
    Exit;
  End;
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  D := DirOf(N);
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If (P = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If Key = 'CIBLE' Then
    Begin
      V := UpStr(V);
      If (V = 'WIN') Or (V = 'WIN32') Then SetTarget(TG_WIN) Else If V = 'DOS' Then SetTarget(TG_DOS)
      Else SetTarget(TG_OS2);
    End
    Else If Key = 'SORTIE' Then ProjOut := V
    Else If (Key = 'PRINCIPAL') And (V <> '') Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      ProjMain := FullPath(V);
    End
    Else If (Key = 'FICHIER') And (V <> '') And (ProjN < MAXPF) Then
    Begin
      If (Pos(':', V) = 0) And (V[1] <> '\') Then V := D + V;
      Inc(ProjN);
      ProjF[ProjN] := FullPath(V);
    End;
  End;
  Close(F);
  ProjLoad := True;
End;

{ ==================================================================== }
{ Compilation (COBOLC.EXE en asynchrone) et execution                     }
{ ==================================================================== }

Var
  RunKind : LongInt;                   { travail de COBOLC en cours (RK_*) }
  CompPid, CompT0, CompKillT : LongInt;
  CompCancel, CompKilled, PendRun : Boolean;
  CompOutN : String;                   { sortie standard de COBOLC (COBDEVOU.TXT) }
  CompOutF : File;
  CompFiles : Array[1..MAXPF] Of String;
  CompN : LongInt;
  CompDir : String;                    { repertoire courant de COBOLC (source principal) }
  CompExe : String;
  CompNote : String;                   { remarque de l'EDI sur la compilation (programme choisi...) }
  { derniere compilation }
  LastOk, LastDone : Boolean;
  LastKind, LastCode, LastErrs, LastWarns, LastTime, LastSeq, LastTarget, LastLines, LastSize : LongInt;
  LastExe, LastSig, LastCmd, LastBilan : String;
  CompSig : String;

{ --- ligne de commande de COBOLC : ArgBuf = "programme#0arguments#0#0" ;
  les arguments peuvent depasser 255 caracteres --- }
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

{ les arguments (255 premiers caracteres) }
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

{ un nom qui contient des blancs est mis entre guillemets }
Function QuoteArg(S : String) : String;
Begin
  If Pos(' ', S) > 0 Then QuoteArg := '"' + S + '"' Else QuoteArg := S;
End;

{ genre d'un source COBOL d'apres ses premieres lignes de code :
  programme principal (PROCEDURE DIVISION sans USING), sous-programme
  (PROCEDURE DIVISION USING ou LINKAGE SECTION), livre de copie (ni
  IDENTIFICATION DIVISION, ni PROGRAM-ID, ni PROCEDURE DIVISION) ; le
  premier programme du fichier decide (programmes imbriques) }
Var KfProg, KfProc, KfUsing, KfLink, KfAny, KfDone, KfPend : Boolean;

Procedure KindReset;
Begin
  KfProg := False; KfProc := False; KfUsing := False; KfLink := False; KfAny := False;
  KfDone := False; KfPend := False;
End;

{ une ligne de code (en majuscules) ; KfDone : le genre est connu }
Procedure KindFeed(Const T : String);
Var W1 : String;
Begin
  If (T = '') Or KfDone Then Exit;
  KfAny := True;
  W1 := WordN(T, 1);
  If KfPend Then
  Begin
    { PROCEDURE DIVISION seul sur sa ligne : USING a la ligne suivante ? }
    If W1 = 'USING' Then KfUsing := True;
    KfDone := True;
    Exit;
  End;
  If (W1 = 'PROGRAM-ID') Or ((WordN(T, 2) = 'DIVISION') And ((W1 = 'IDENTIFICATION') Or (W1 = 'ID'))) Then
    KfProg := True;
  If (W1 = 'LINKAGE') And (WordN(T, 2) = 'SECTION') Then KfLink := True;
  If (W1 = 'PROCEDURE') And (WordN(T, 2) = 'DIVISION') Then
  Begin
    KfProc := True;
    If WordN(T, 3) = 'USING' Then
    Begin
      KfUsing := True;
      KfDone := True;
    End
    Else If T[Length(T)] = '.' Then KfDone := True
    Else KfPend := True;
  End;
End;

Function KindResult : LongInt;
Begin
  If KfProc And (KfUsing Or KfLink) Then KindResult := MD_SUB
  Else If KfProc Or KfProg Then KindResult := MD_PROGRAM
  Else If KfAny Then KindResult := MD_COPY
  Else KindResult := MD_NONE;
End;

{ genre du source du document W }
Function DocModKind(W : LongInt) : LongInt;
Var K, St : LongInt; S : String;
Begin
  DocModKind := MD_NONE;
  If (W < 0) Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then Exit;
  If ExtOf(Wins[W].FileName) = '.CPY' Then
  Begin
    DocModKind := MD_COPY;
    Exit;
  End;
  KindReset;
  St := InitSt(W);
  For K := 0 To MinI(Wins[W].NLines, 4000) - 1 Do
  Begin
    S := GetLine(W, K);
    KindFeed(CodeOfSt(S, St));
    If KfDone Then Break;
    St := LexLine(S, St, False);
  End;
  DocModKind := KindResult;
End;

{ fichier COBOL : .CBL, .COB (sources) et .CPY (livres de copie) }
Function IsCobFile(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsCobFile := (E = '.CBL') Or (E = '.COB') Or (E = '.CPY');
End;

{ source qui se compile (pas un livre de copie) }
Function IsCobSrc(N : String) : Boolean;
Var E : String;
Begin
  E := ExtOf(N);
  IsCobSrc := (E = '.CBL') Or (E = '.COB');
End;

{ genre du source du fichier N : document ouvert, sinon lecture du
  fichier ; .CPY : livre de copie }
Function ModKindOf(N : String) : LongInt;
Var W, K, St : LongInt; S : String;
Begin
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    ModKindOf := DocModKind(W);
    Exit;
  End;
  If ExtOf(N) = '.CPY' Then
  Begin
    ModKindOf := MD_COPY;
    Exit;
  End;
  ModKindOf := MD_NONE;
  If Not ROpen(N) Then Exit;
  KindReset;
  DetReset;
  St := ST_NORMAL;
  K := 0;
  While (K < 4000) And RLine(S) Do
  Begin
    S := ExpandTabs(S);
    If Not DetDone Then
    Begin
      DetFeed(S);
      If DetFree Then St := St Or ST_FREE;
    End;
    KindFeed(CodeOfSt(S, St));
    If KfDone Then Break;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
  ModKindOf := KindResult;
End;

{ format libre du fichier N (document ouvert : son reglage) }
Function FileFree(N : String) : Boolean;
Var W, K : LongInt; S : String;
Begin
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    FileFree := Wins[W].Free;
    Exit;
  End;
  FileFree := False;
  If Not ROpen(N) Then Exit;
  DetReset;
  K := 0;
  While (K < 200) And Not DetDone And RLine(S) Do
  Begin
    DetFeed(ExpandTabs(S));
    Inc(K);
  End;
  RClose;
  FileFree := DetFree;
End;

Function KindWord(K : LongInt) : String;
Begin
  Case K Of
    MD_PROGRAM : KindWord := 'programme principal';
    MD_SUB : KindWord := 'sous-programme';
    MD_COPY : KindWord := 'livre de copie';
  Else
    KindWord := 'fichier';
  End;
End;

{ repertoire sans "\" final (sauf la racine "C:\") : COBOLC recoit
  /I:"C:\COPIES;D:\MES LIVRES" ; un "\" devant le guillemet fermant
  serait lu comme un guillemet echappe par les programmes C }
Function NoSlash(T : String) : String;
Begin
  If (Length(T) > 3) And (T[Length(T)] = '\') Then Delete(T, Length(T), 1);
  NoSlash := T;
End;

{ repertoires des livres de copie (/I:) : ceux des Options, puis ceux des
  livres de copie (.CPY) ouverts qui ne sont pas dans le repertoire du
  source compile ; separes par des points-virgules }
Function IncList : String;
Var D, T, R : String; K, J : LongInt;
Begin
  R := '';
  D := Trim(OptInc);
  While D <> '' Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ';') And (D[K] <> ',') Do Inc(K);
    T := NoSlash(Trim(Copy(D, 1, K - 1)));
    If (T <> '') And (Length(R) + Length(T) < 240) Then
    Begin
      If R <> '' Then R := R + ';';
      R := R + T;
    End;
    D := Trim(Copy(D, K + 1, 255));
  End;
  For J := 0 To MAXWIN - 1 Do
    If Wins[J].Used And (Wins[J].Kind = WK_EDIT) And (Wins[J].Caption = '') And (Wins[J].FileName <> '') And
       (ExtOf(Wins[J].FileName) = '.CPY') Then
    Begin
      T := DirOf(Wins[J].FileName);
      If (T <> '') And (UpStr(T) <> UpStr(CompDir)) Then T := NoSlash(T) Else T := '';
      If (T <> '') And (Pos(UpStr(';' + T + ';'), UpStr(';' + R + ';')) = 0) And
         (Length(R) + Length(T) < 240) Then
      Begin
        If R <> '' Then R := R + ';';
        R := R + T;
      End;
    End;
  IncList := R;
End;

{ options de COBOLC tirees des reglages (contrat) ; Syntax : /SYNTAX
  (pas de /O:) ; Free : /FREE (format libre) ; les sources sont ajoutes
  ensuite }
Procedure BuildCobArgs(Syntax : Boolean; OutN : String; Free : Boolean);
Var T : String;
Begin
  ArgAdd('/NOLOGO');
  ArgAdd('/PRG');
  ArgAdd('/FULLPATHS');
  ArgAdd('/ERRLIMIT:' + IStr(OptErrLim));
  ArgAdd('/T:' + TargetOpt(Target));
  If Syntax Then ArgAdd('/SYNTAX') Else ArgAdd('/O:' + QuoteArg(OutN));
  If Free Then ArgAdd('/FREE');
  If OptNoWarn Then ArgAdd('/NOWARN');
  If OptNoChecks Then ArgAdd('/NOCHECKS');
  If (OptStack > 0) And Not Syntax Then ArgAdd('/STACK:' + IStr(OptStack));
  { repertoires des livres de copie (/I:), separes par des points-virgules }
  T := IncList;
  If T <> '' Then ArgAdd('/I:' + QuoteArg(T));
  { hors contrat : seulement si l'utilisateur les demande }
  If Trim(OptExtra) <> '' Then ArgAdd(Trim(OptExtra));
End;

Function KindName(K : LongInt) : String;
Begin
  If K = RK_SYNTAX Then KindName := Acc('V^erification de la syntaxe') Else KindName := 'Compilation';
End;

Procedure CompBoxOpen; Forward;
Procedure CompBoxClose; Forward;
Procedure CompileDone(Code, Term : LongInt); Forward;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes
  (un fichier du CD-ROM ou un programme en cours d'execution ne peut pas
  etre remplace) }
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

{ chemin de COBOLC.EXE : choisi dans les Options, sinon a cote de l'EDI,
  sinon C:\COBOLC.EXE, sinon dans un repertoire du PATH }
Function FindCobc : String;
Var P, D : String; K : LongInt;
Begin
  FindCobc := '';
  If (CobcFixed <> '') And FileExists(CobcFixed) Then FindCobc := CobcFixed
  Else If FileExists(ExeDir + 'COBOLC.EXE') Then FindCobc := ExeDir + 'COBOLC.EXE'
  Else If FileExists('C:\COBOLC.EXE') Then FindCobc := 'C:\COBOLC.EXE'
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
      If FileExists(D + 'COBOLC.EXE') Then
      Begin
        FindCobc := UpStr(D) + 'COBOLC.EXE';
        Exit;
      End;
    End;
  End;
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

{ lancer COBOLC (arguments deja dans ArgBuf) en asynchrone, sortie
  standard dans CompOutN ; faux si impossible }
Function LaunchCobc(Kind : LongInt; Cobc : String) : Boolean;
Var R, K, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  LaunchCobc := False;
  CompOutN := WorkDir + 'COBDEVOU.TXT';
  Assign(CompOutF, CompOutN);
  {$I-} Rewrite(CompOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer ') + CompOutN + '.', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  { progression : signature de l'EDI et zeros (COBOLC ecrit la sienne) }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 31 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, PRG_SIG);
  End;
  CompLastCnt := -1; CompLastPaint := 0;
  RunKind := Kind;
  CompCancel := False; CompKilled := False;
  If CompDir <> '' Then GoDir(CompDir);
  { sortie standard de COBOLC -> fichier (heritee par le processus fils) }
  PL := @CompOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  { EXEC_ASYNCRESULT : la fin est lue par DosWaitChild (minuterie 7) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cobc));
  Dummy := SetStdHandle(-11, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(CompOutF);
    If IOResult <> 0 Then ;
    RunKind := RK_NONE;
    ShowMsg(Acc('Impossible de lancer ') + Cobc + ' (erreur ' + IStr(R) + ').', KindName(Kind), MB_OK Or MB_ERROR);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LaunchCobc := True;
  SetWait(True);
  CompBoxOpen;
  Dummy := WinStartTimer(Hab, Client, 7, 100);
  RedrawToolbar;
  RedrawStatus;
End;

Function FindDocOrFile(N : String) : Boolean;
Begin
  FindDocOrFile := (N <> '') And ((FindDoc(N) >= 0) Or FileExists(N));
End;

Procedure CompAddFile(N : String);
Var K : LongInt;
Begin
  If (N = '') Or (CompN >= MAXPF) Then Exit;
  For K := 1 To CompN Do
    If CompFiles[K] = N Then Exit;
  Inc(CompN);
  CompFiles[CompN] := N;
End;

Var
  CompForceSyntax : Boolean;           { pas de programme principal : verification seulement }
  { Compiler tout : suite d'appels de COBOLC (un par fichier) }
  BatchF : Array[1..MAXPF] Of String;
  BatchK : Array[1..MAXPF] Of LongInt; { RK_SYNTAX ou RK_COMPILE }
  BatchN, BatchI : LongInt;            { BatchN = 0 : pas de suite en cours }
  BatchErrs, BatchWarns, BatchT0, BatchLines : LongInt;
  BatchOk : Boolean;
  BatchExe : String;

{ programme principal du projet : Principal=, sinon le premier programme
  principal (PROCEDURE DIVISION sans USING) parmi ses fichiers ; '' :
  aucun }
Function ProjMainModule : String;
Var K : LongInt;
Begin
  ProjMainModule := '';
  If (ProjMain <> '') And ProjHas(ProjMain) Then
  Begin
    ProjMainModule := ProjMain;
    Exit;
  End;
  For K := 1 To ProjN Do
    If IsCobSrc(ProjF[K]) And (ModKindOf(ProjF[K]) = MD_PROGRAM) Then
    Begin
      ProjMainModule := ProjF[K];
      Exit;
    End;
End;

{ le programme principal ouvert le plus recemment actif ('' : aucun) }
Function OpenMainModule : String;
Var K, W : LongInt;
Begin
  OpenMainModule := '';
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       IsCobSrc(Wins[W].FileName) And (DocModKind(W) = MD_PROGRAM) Then
    Begin
      OpenMainModule := Wins[W].FileName;
      Exit;
    End;
  End;
End;

{ sous-programmes a donner a COBOLC apres le programme principal : ceux
  du projet, et les sous-programmes ouverts (enregistres) qui ne sont pas
  dans le repertoire du programme (COBOLC y cherche lui-meme les
  programmes appeles par CALL) }
Procedure AddSubprograms(Main : String; Proj : Boolean);
Var K, W : LongInt; D : String;
Begin
  D := UpStr(DirOf(Main));
  If Proj Then
  Begin
    For K := 1 To ProjN Do
      If (ProjF[K] <> Main) And IsCobSrc(ProjF[K]) And (ModKindOf(ProjF[K]) = MD_SUB) Then CompAddFile(ProjF[K]);
    Exit;
  End;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
       (Wins[W].FileName <> Main) And IsCobSrc(Wins[W].FileName) And (UpStr(DirOf(Wins[W].FileName)) <> D) And
       (DocModKind(W) = MD_SUB) Then
      CompAddFile(Wins[W].FileName);
  End;
End;

{ fichiers a compiler (CompFiles[1] : le programme principal) : celui du
  projet, sinon le fichier actif s'il est un programme principal, sinon
  le dernier programme principal ouvert (le fichier actif est un
  sous-programme ou un livre de copie), sinon le sous-programme actif en
  verification (CompForceSyntax) ; les sous-programmes suivent
  (AddSubprograms). Rend le nombre de fichiers, 0 si rien (message deja
  affiche), -1 si un document sans nom doit d'abord etre enregistre. }
Function CollectFiles : LongInt;
Var W, K : LongInt; N, M : String;
Begin
  CollectFiles := 0;
  CompN := 0;
  CompNote := '';
  CompForceSyntax := False;
  W := SrcWin;
  If (ProjName <> '') And (ProjN > 0) And
     ((W < 0) Or (Wins[W].FileName = '') Or ProjHas(Wins[W].FileName) Or (Wins[W].Caption <> '')) Then
  Begin
    N := ProjMainModule;
    If N = '' Then
    Begin
      K := 1;
      While (K < ProjN) And Not IsCobSrc(ProjF[K]) Do Inc(K);
      N := ProjF[K];
      CompForceSyntax := True;
      CompNote := Acc('Le projet n''a pas de programme principal : v^erification de ') + NameOf(N) + '.';
      CompAddFile(N);
    End
    Else
    Begin
      CompAddFile(N);
      AddSubprograms(N, True);
    End;
    CollectFiles := CompN;
    Exit;
  End;
  If (W < 0) Or (Wins[W].Caption <> '') Then
  Begin
    ShowMsg(Acc('Aucun source COBOL ^a compiler : ouvrez ou cr^eez un fichier .CBL.'), 'Compiler',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].FileName = '' Then
  Begin
    Activate(W);
    CollectFiles := -1;
    Exit;
  End;
  N := Wins[W].FileName;
  K := DocModKind(W);
  If K = MD_PROGRAM Then
  Begin
    CompAddFile(N);
    AddSubprograms(N, False);
    CollectFiles := CompN;
    Exit;
  End;
  M := OpenMainModule;
  If M <> '' Then
  Begin
    CompAddFile(M);
    If K = MD_SUB Then CompAddFile(N);
    AddSubprograms(M, False);
    If K = MD_COPY Then
      CompNote := NameOf(N) + Acc(' est un livre de copie : compilation du programme ') + NameOf(M) + '.'
    Else
      CompNote := NameOf(N) + ' est un ' + KindWord(K) + ' : compilation du programme principal ' + NameOf(M) + '.';
    CollectFiles := CompN;
    Exit;
  End;
  If K = MD_COPY Then
  Begin
    MsgClear;
    MsgAdd(NameOf(N) + Acc(' est un livre de copie (COPY) : il ne se compile pas seul.'), MK_INFO, -1, -1, 0);
    MsgAdd(Acc('Ouvrez le programme qui le copie (COPY ') + UpStr(ChangeExt(NameOf(N), '')) + ').', MK_INFO, -1, -1, 0);
    ShowMessages;
    StatusMsg := Acc('Livre de copie : ouvrez le programme qui le copie');
    Redraw;
    Exit;
  End;
  CompAddFile(N);
  CompForceSyntax := True;
  CompNote := NameOf(N) + Acc(' est un sous-programme (PROCEDURE DIVISION USING) : v^erification seulement ; ') +
              Acc('ouvrez le programme qui l''appelle pour compiler.');
  CollectFiles := 1;
End;

{ enregistrer les documents COBOL modifies (COBOLC lit sur le disque
  le source compile, les sous-programmes et les livres de copie) ; un repertoire en
  lecture seule (CD-ROM) : le source va dans le repertoire de travail ;
  faux si un enregistrement echoue }
Function SaveForCompile : Boolean;
Var K, J, W : LongInt; Old : String;
Begin
  SaveForCompile := False;
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And Wins[W].Modified And
       (Wins[W].FileName <> '') And IsCobFile(Wins[W].FileName) Then
    Begin
      Old := Wins[W].FileName;
      If Not DirWritable(DirOf(Old)) And (DirOf(Old) <> WorkDir) Then
      Begin
        Wins[W].FileName := WorkDir + NameOf(Old);
        For J := 1 To ProjN Do
          If ProjF[J] = Old Then ProjF[J] := Wins[W].FileName;
        For K := 1 To CompN Do
          If CompFiles[K] = Old Then CompFiles[K] := Wins[W].FileName;
        For K := 1 To BatchN Do
          If BatchF[K] = Old Then BatchF[K] := Wins[W].FileName;
        StatusMsg := Acc('R^epertoire en lecture seule : enregistr^e sous ') + Wins[W].FileName;
      End;
      If Not SaveFile(W, Wins[W].FileName) Then Exit;
    End;
  SaveForCompile := True;
End;

{ executable produit : Options (Sortie), projet, sinon le nom du source ;
  repertoire en lecture seule ou .EXE en cours d'execution : le
  repertoire de travail }
Function OutPath : String;
Var N, D : String;
Begin
  N := '';
  If (ProjName <> '') And (ProjOut <> '') And (CompN > 0) And ProjHas(CompFiles[1]) Then N := ProjOut
  Else If (Trim(OptOut) <> '') And (BatchN = 0) Then N := Trim(OptOut);
  If N = '' Then N := NameOf(ChangeExt(CompFiles[1], '.EXE'))
  Else If Not HasExt(N) Then N := N + '.EXE';
  If (Pos(':', N) = 0) And (Pos('\', N) <> 1) Then
  Begin
    If (ProjName <> '') And ProjHas(CompFiles[1]) Then D := DirOf(ProjName) Else D := DirOf(CompFiles[1]);
    N := D + N;
  End;
  N := FullPath(N);
  D := DirOf(N);
  If Not DirWritable(D) Then N := WorkDir + NameOf(N)
  Else If Not CanReplace(N) Then
  Begin
    If D <> WorkDir Then N := WorkDir + NameOf(N);
  End;
  OutPath := N;
End;

{ lignes du source compile (pour la boite Compilation) }
Function SrcLines : LongInt;
Var K, W, N : LongInt;
Begin
  N := 0;
  For K := 1 To CompN Do
  Begin
    W := FindDoc(CompFiles[K]);
    If W >= 0 Then N := N + Wins[W].NLines;
  End;
  SrcLines := N;
End;

{ signature d'une compilation (fichier, cible, options) : Executer
  recompile si elle change }
Function MakeSig : String;
Var K : LongInt; S : String;
Begin
  S := ArgText;
  For K := 1 To CompN Do S := Copy(S + '|' + CompFiles[K], 1, 255);
  MakeSig := S;
End;

{ COBOLC.EXE introuvable : la fenetre Messages le dit (pas de boite
  bloquante) }
Procedure NoCompiler;
Begin
  MsgClear;
  MsgAdd(Acc('Le compilateur COBOL (COBOLC.EXE) est introuvable.'), MK_FAIL, -1, -1, 0);
  If UpStr(ExeDir) = 'C:\' Then
    MsgAdd(Acc('Cherch^e : C:\COBOLC.EXE, puis les r^epertoires du PATH.'), MK_INFO, -1, -1, 0)
  Else
    MsgAdd(Acc('Cherch^e : ') + ExeDir + Acc('COBOLC.EXE, C:\COBOLC.EXE, puis les r^epertoires du PATH.'),
           MK_INFO, -1, -1, 0);
  If CobcFixed <> '' Then MsgAdd(Acc('Chemin des Options (absent) : ') + CobcFixed, MK_INFO, -1, -1, 0);
  MsgAdd(Acc('Installez COBOLC.EXE dans C:\ ou indiquez son chemin dans Compiler, Options du compilateur.'),
         MK_INFO, -1, -1, 0);
  StatusMsg := Acc('COBOLC.EXE introuvable : voir la fen^xtre Messages');
  PendRun := False;
  BatchN := 0;
  ShowMessages;
  Redraw;
End;

{ lancer COBOLC sur CompFiles[1] (Kind : RK_COMPILE ou RK_SYNTAX) ;
  les fichiers sont deja enregistres }
Function LaunchJob(Kind : LongInt) : Boolean;
Var Cobc : String; K : LongInt;
Begin
  LaunchJob := False;
  Cobc := FindCobc;
  If Cobc = '' Then
  Begin
    NoCompiler;
    Exit;
  End;
  CompDir := DirOf(CompFiles[1]);
  DiagDir := CompDir;
  If Kind = RK_COMPILE Then CompExe := OutPath Else CompExe := '';
  ArgBegin(Cobc);
  BuildCobArgs(Kind = RK_SYNTAX, RelTo(CompExe, CompDir), FileFree(CompFiles[1]));
  For K := 1 To CompN Do ArgAdd(QuoteArg(RelTo(CompFiles[K], CompDir)));
  CompSig := MakeSig;
  LastCmd := 'COBOLC ' + ArgText;
  LastKind := Kind; LastTarget := Target; LastExe := CompExe;
  LastLines := SrcLines; LastSize := 0; LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  LastSeq := EditSeq; LastBilan := '';
  StatusMsg := KindName(Kind) + ' de ' + NameOf(CompFiles[1]);
  If BatchN > 0 Then StatusMsg := StatusMsg + ' (' + IStr(BatchI) + '/' + IStr(BatchN) + ')';
  StatusMsg := StatusMsg + '...';
  Redraw;
  If Not LaunchCobc(Kind, Cobc) Then Exit;
  LaunchJob := True;
End;

{ etape I de Compiler tout }
Function BatchStep(I : LongInt) : Boolean;
Begin
  BatchI := I;
  CompN := 1;
  CompFiles[1] := BatchF[I];
  CompNote := '';
  If BatchK[I] = RK_COMPILE Then AddSubprograms(BatchF[I], (ProjName <> '') And ProjHas(BatchF[I]));
  BatchStep := LaunchJob(BatchK[I]);
End;

Procedure BatchAdd(N : String; K : LongInt);
Var J : LongInt;
Begin
  If (N = '') Or (BatchN >= MAXPF) Or Not IsCobSrc(N) Then Exit;
  For J := 1 To BatchN Do
    If BatchF[J] = N Then Exit;
  Inc(BatchN);
  BatchF[BatchN] := N;
  BatchK[BatchN] := K;
End;

{ Compiler tout : sous-programmes (verifies, /SYNTAX), puis programmes
  principaux (compiles ; le fichier actif ou le principal du projet en
  dernier : c'est lui qu'Executer lance) ; les livres de copie sont
  laisses de cote (ils sont lus par les programmes qui les copient) ; les
  fichiers du projet s'il y en a un, sinon les fichiers COBOL ouverts }
Function BatchStart : Boolean;
Var Fl : Array[1..MAXPF] Of String; Kd : Array[1..MAXPF] Of LongInt;
  N, K, P, W : LongInt; Last : String;
Begin
  BatchStart := False;
  N := 0;
  Last := '';
  If (ProjName <> '') And (ProjN > 0) Then
  Begin
    For K := 1 To ProjN Do
      If (N < MAXPF) And IsCobSrc(ProjF[K]) Then
      Begin
        Inc(N);
        Fl[N] := ProjF[K];
      End;
    Last := ProjMainModule;
  End
  Else
  Begin
    For K := 0 To NZ - 1 Do
    Begin
      W := ZOrd[K];
      If (N < MAXPF) And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') And
         IsCobSrc(Wins[W].FileName) Then
      Begin
        Inc(N);
        Fl[N] := Wins[W].FileName;
      End;
    End;
    W := SrcWin;
    If (W >= 0) And (Wins[W].FileName <> '') And (DocModKind(W) = MD_PROGRAM) Then Last := Wins[W].FileName;
  End;
  If N = 0 Then
  Begin
    ShowMsg(Acc('Aucun source COBOL (.CBL, .COB) enregistr^e n''est ouvert.'), 'Compiler tout',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For K := 1 To N Do Kd[K] := ModKindOf(Fl[K]);
  BatchN := 0;
  For P := 1 To 2 Do
    For K := 1 To N Do
      If (P = 1) And ((Kd[K] = MD_SUB) Or (Kd[K] = MD_NONE)) Then BatchAdd(Fl[K], RK_SYNTAX)
      Else If (P = 2) And (Kd[K] = MD_PROGRAM) And (Fl[K] <> Last) Then BatchAdd(Fl[K], RK_COMPILE);
  If Last <> '' Then BatchAdd(Last, RK_COMPILE);
  If Not SaveForCompile Then
  Begin
    BatchN := 0;
    Exit;
  End;
  BatchErrs := 0; BatchWarns := 0; BatchOk := True; BatchExe := ''; BatchT0 := KTicks; BatchLines := 0;
  MsgClear;
  If Not BatchStep(1) Then
  Begin
    BatchN := 0;
    Exit;
  End;
  BatchStart := True;
End;

{ compiler (Kind = RK_COMPILE) ou verifier la syntaxe (RK_SYNTAX) ;
  Scope : 0 programme principal (fichier actif ou projet), 1 Compiler tout }
Function CompileStart(Kind, Scope : LongInt) : Boolean;
Var R : LongInt;
Begin
  CompileStart := False;
  If CompBusy Then
  Begin
    StatusMsg := Acc('COBOLC travaille d^ej^a (^Echap ou Annuler pour l''arr^xter)...');
    RedrawStatus;
    If CompFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, CompFr);
    Exit;
  End;
  BatchN := 0;
  If Scope = 1 Then
  Begin
    { un document sans nom : Enregistrer sous, puis la commande reprend }
    R := SrcWin;
    If (R >= 0) And (Wins[R].Caption = '') And (Wins[R].FileName = '') And (ProjName = '') Then
    Begin
      PendCmd := CM_COMPALL;
      If SaveDoc(R) Then ;
      Exit;
    End;
    CompileStart := BatchStart;
    Exit;
  End;
  R := CollectFiles;
  If R < 0 Then
  Begin
    { document sans nom : Enregistrer sous, puis la commande reprend }
    If Kind = RK_SYNTAX Then PendCmd := CM_SYNTAX Else PendCmd := CM_COMPILE;
    If SaveDoc(SrcWin) Then ;
    Exit;
  End;
  If R = 0 Then Exit;
  { un sous-programme seul ne donne pas de programme : verification }
  If (Kind = RK_COMPILE) And CompForceSyntax Then
  Begin
    Kind := RK_SYNTAX;
    PendRun := False;
  End;
  If Not SaveForCompile Then Exit;
  If Not LaunchJob(Kind) Then Exit;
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

{ minuterie 7 : COBOLC a-t-il fini ? (DosWaitChild sans attente) ; sinon
  la boite Compilation est redessinee si la progression a change }
Procedure CompilePoll;
Var Res : Array[0..1] Of LongInt; Pid, R, Cnt, A : LongInt;
Begin
  If Not CompBusy Then Exit;
  { boite de message ouverte : rien (pas de dialogue par-dessus) }
  If InModal > 0 Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  { DCWA_PROCESS, DCWW_NOWAIT }
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
  If (R = 129) And Not (CompKilled And (KTicks - CompKillT > 3000)) Then
  Begin
    { ERROR_CHILD_NOT_COMPLETE : COBOLC travaille encore }
    { un clic dans la fenetre principale la fait passer devant la boite
      de progression : celle-ci revient au premier plan (sans prendre le
      clavier), comme une fenetre possedee d'OS/2 }
    A := WinQueryActiveWindow(HWND_DESKTOP);
    If (CompFr <> 0) And (A = Frame) And (CompPrevAct <> Frame) Then
      Dummy := WinSetWindowPos(CompFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER);
    CompPrevAct := A;
    If (PrgMem <> 0) And (CompCl <> 0) Then
    Begin
      Cnt := RdL(PrgMem + 36);
      If (Cnt <> CompLastCnt) Or (KTicks - CompLastPaint >= 500) Then
      Begin
        CompLastCnt := Cnt;
        CompLastPaint := KTicks;
        Dummy := WinInvalidateRect(CompCl, 0, 0);
      End;
    End;
    Exit;
  End;
  Dummy := WinStopTimer(Hab, Client, 7);
  CompBusy := False;
  If R <> 0 Then
  Begin
    Res[0] := 0; Res[1] := -1;
  End;
  CompileDone(Res[1], Res[0]);
End;

{ bouton Annuler, Echap ou fermeture de la boite : tuer COBOLC ; la
  minuterie recoltera sa fin (pas d'attente ici) }
Procedure CompileAbort;
Begin
  If Not CompBusy Or CompKilled Then Exit;
  CompCancel := True;
  CompKilled := True;
  CompKillT := KTicks;
  Dummy := DosKillProcess(1, CompPid);
  StatusMsg := Acc('Arr^xt de la compilation...');
  RedrawStatus;
  If CompCl <> 0 Then Dummy := WinInvalidateRect(CompCl, 0, 0);
End;

Procedure RunProgram; Forward;

{ fin d'un appel de COBOLC : sa sortie va dans la fenetre Messages ;
  pendant Compiler tout, l'appel suivant est lance (les messages
  s'ajoutent) et le bilan vient a la fin }
Procedure CompileDone(Code, Term : LongInt);
Var K, Kind, E, Wn, E0, W0 : LongInt; S : String; Ok, More, WasBatch : Boolean;
Begin
  LastTime := KTicks - CompT0;
  WasBatch := BatchN > 0;
  LastCode := Code;
  Kind := RunKind;
  RunKind := RK_NONE;
  Close(CompOutF);
  If IOResult <> 0 Then ;
  More := (BatchN > 0) And (BatchI < BatchN) And Not CompCancel;
  If Not More Then
  Begin
    CompBoxClose;
    SetWait(False);
  End;
  RedrawToolbar;
  If (BatchN = 0) Or (BatchI = 1) Then MsgClear;
  If Kind = RK_SYNTAX Then S := Acc('V^erification de la syntaxe : ') Else S := 'Compilation : ';
  If BatchN > 0 Then S := '[' + IStr(BatchI) + '/' + IStr(BatchN) + '] ' + S;
  S := S + NameOf(CompFiles[1]);
  If Kind = RK_COMPILE Then S := S + ' -> ' + LastExe;
  S := S + ' (' + TargetName(LastTarget) + ')';
  MsgAdd(S, MK_INFO, -1, -1, 0);
  If CompNote <> '' Then MsgAdd(CompNote, MK_INFO, -1, -1, 0);
  If CompCancel Then
  Begin
    MsgAdd(Acc('Compilation interrompue : COBOLC a ^et^e arr^xt^e (Annuler).'), MK_FAIL, -1, -1, 0);
    StatusMsg := 'Compilation interrompue.';
    PendRun := False;
    LastOk := False;
    LastSig := '';
    BatchN := 0;
    ShowMessages;
    Redraw;
    Exit;
  End;
  { sortie de COBOLC }
  Dummy := MsgCounts(E0, W0);
  If ROpen(CompOutN) Then
  Begin
    While RLine(S) Do
    Begin
      K := AddCompilerLine(S);
      If (K = MK_OK) Or (K = MK_FAIL) Then LastBilan := Trim(S);
    End;
    RClose;
  End;
  Dummy := MsgCounts(E, Wn);
  LastErrs := E - E0; LastWarns := Wn - W0;
  If Term <> 0 Then
  Begin
    MsgAdd(Acc('COBOLC s''est arr^xt^e anormalement (exception, code ') + IStr(Code) + ').', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If Code = 2 Then
  Begin
    MsgAdd(Acc('Erreur de la ligne de commande de COBOLC (code 2, usage) : ') + LastCmd, MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End
  Else If (Code <> 0) And (LastErrs = 0) Then
  Begin
    MsgAdd(Acc('COBOLC s''est termin^e avec le code ') + IStr(Code) + '.', MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  If Kind = RK_SYNTAX Then Ok := (Code = 0) And (Term = 0) And (LastErrs = 0)
  Else Ok := (Code = 0) And (Term = 0) And (LastErrs = 0) And FileExists(LastExe);
  If (Kind = RK_COMPILE) And (Code = 0) And (Term = 0) And (LastErrs = 0) And Not FileExists(LastExe) Then
  Begin
    MsgAdd(Acc('COBOLC a r^eussi mais ') + LastExe + Acc(' est introuvable.'), MK_FAIL, -1, -1, 0);
    Inc(LastErrs);
  End;
  LastOk := Ok;
  If Ok And (Kind = RK_COMPILE) Then LastSize := FileSizeOf(LastExe);
  If Ok And (Kind = RK_COMPILE) Then LastSig := CompSig
  Else If Kind = RK_COMPILE Then LastSig := '';
  If BatchN > 0 Then
  Begin
    { Compiler tout : resultat de l'etape, puis l'appel suivant }
    BatchErrs := BatchErrs + LastErrs;
    BatchWarns := BatchWarns + LastWarns;
    BatchLines := BatchLines + LastLines;
    If Not Ok Then BatchOk := False;
    If Ok And (Kind = RK_COMPILE) Then BatchExe := LastExe;
    If Ok Then S := '  ' + NameOf(CompFiles[1]) + ' : '
    Else S := '  ' + NameOf(CompFiles[1]) + ' : ' + IStr(LastErrs) + ' erreur(s), ';
    If Ok And (Kind = RK_SYNTAX) Then S := S + Acc('syntaxe correcte, ')
    Else If Ok Then S := S + NameOf(LastExe) + ' (' + NStr(LastSize) + ' octets), ';
    S := S + IStr(LastWarns) + ' avertissement(s)';
    If Ok Then MsgAdd(S, MK_OK, -1, -1, 0) Else MsgAdd(S, MK_FAIL, -1, -1, 0);
    If More Then
    Begin
      If BatchStep(BatchI + 1) Then Exit;
      { lancement impossible : fin de la suite }
      CompBoxClose;
      SetWait(False);
      BatchOk := False;
    End;
    LastErrs := BatchErrs; LastWarns := BatchWarns; LastTime := KTicks - BatchT0; LastLines := BatchLines;
    Ok := BatchOk;
    LastOk := Ok And (BatchExe <> '');
    If BatchExe <> '' Then
    Begin
      LastExe := BatchExe;
      LastKind := RK_COMPILE;
      LastSize := FileSizeOf(LastExe);
    End;
    If Ok Then S := Acc('Compiler tout r^eussi : ') Else S := Acc('Compiler tout : ');
    S := S + IStr(BatchN) + ' fichier(s), ' + IStr(LastErrs) + ' erreur(s), ' + IStr(LastWarns) +
         ' avertissement(s), ' + SecStr(LastTime);
    If Ok Then MsgAdd(S, MK_OK, -1, -1, 0) Else MsgAdd(S, MK_FAIL, -1, -1, 0);
    StatusMsg := S;
    BatchN := 0;
    PendRun := False;
  End
  Else If Ok Then
  Begin
    { bilan de l'EDI (apres celui de COBOLC) }
    If Kind = RK_SYNTAX Then S := Acc('Syntaxe correcte : ') Else S := Acc('Compilation r^eussie : ');
    S := S + NStr(LastLines) + ' lignes, ' + IStr(LastWarns) + ' avertissement(s), ' + SecStr(LastTime);
    If Kind = RK_COMPILE Then S := S + ' -> ' + NameOf(LastExe) + ' (' + NStr(LastSize) + ' octets)';
    MsgAdd(S, MK_OK, -1, -1, 0);
    StatusMsg := S;
  End
  Else
  Begin
    MsgAdd(KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + ' erreur(s), ' + IStr(LastWarns) +
           ' avertissement(s).', MK_FAIL, -1, -1, 0);
    StatusMsg := KindName(Kind) + Acc(' ^echou^ee : ') + IStr(LastErrs) + Acc(' erreur(s) (F8 : erreur suivante)');
    PendRun := False;
  End;
  If (Not Ok) Or (LastWarns > 0) Or WasBatch Then
  Begin
    ShowMessages;
    { premiere erreur avec une position : y aller }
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
  { Executer apres la compilation }
  If PendRun Then
  Begin
    PendRun := False;
    If Ok And (Kind = RK_COMPILE) Then RunProgram;
  End;
End;

{ faut-il compiler avant d'executer ? }
Function NeedCompile : Boolean;
Var R : LongInt;
Begin
  NeedCompile := True;
  If Not LastOk Or (LastKind <> RK_COMPILE) Or (LastSeq <> EditSeq) Or (LastTarget <> Target) Then Exit;
  If Not FileExists(LastExe) Then Exit;
  { meme programme principal, memes sous-programmes et memes options ? }
  R := CollectFiles;
  If (R <= 0) Or CompForceSyntax Then Exit;
  CompDir := DirOf(CompFiles[1]);
  ArgBegin('COBOLC');
  BuildCobArgs(False, RelTo(LastExe, CompDir), FileFree(CompFiles[1]));
  For R := 1 To CompN Do ArgAdd(QuoteArg(RelTo(CompFiles[R], CompDir)));
  NeedCompile := MakeSig <> LastSig;
End;

Var ShieldOk : Boolean;
    RunSes : LongInt;                  { session du programme lance (-1 : aucune) }

{ minuterie 8 : la session du programme lance est-elle finie (fenetre
  fermee) ? Alors l'EDI redevient la fenetre active et reprend le clavier }
Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  { la console detruite rend l'activation sans repeindre le cadre : le
    titre est redessine (actif) }
  Dummy := WinInvalidateRect(Frame, 0, 1);
  StatusMsg := Acc('Programme termin^e.');
  RedrawStatus;
End;

{ Executer : compiler d'abord si besoin (asynchrone : l'execution suit la
  fin de la compilation), puis lancer le programme dans une nouvelle
  session OS/2 en fenetre ; avec la pause de fin, CMD.EXE execute
  COBRUN.CMD (le programme puis PAUSE) }
Procedure RunProgram;
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Exe, Cmd, Bat, D, Line : String; BatF : Text;
Begin
  If CompBusy Then
  Begin
    PendRun := True;
    Exit;
  End;
  If NeedCompile Then
  Begin
    PendRun := True;
    If Not CompileStart(RK_COMPILE, 0) Then
      If Not CompBusy And (PendCmd = 0) Then PendRun := False
      { Enregistrer sous d'abord (source sans nom) : c'est Executer qui
        reprend ensuite, pas Compiler seul (qui oublierait l'execution) }
      Else If Not CompBusy And (PendCmd = CM_COMPILE) Then PendCmd := CM_RUN;
    Exit;
  End;
  Exe := LastExe;
  { repeindre l'EDI maintenant : sinon le dessin en attente passerait
    par-dessus la fenetre du programme }
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  Line := Exe;
  If RunParams <> '' Then Line := Line + ' ' + RunParams;
  If OptPause Then
  Begin
    Cmd := GetEnv('COMSPEC');
    If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
    If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
    { CMD.EXE n'enchaine pas deux commandes sur /C : COBRUN.CMD lance le
      programme puis fait PAUSE }
    D := DirOf(Exe);
    If Not DirWritable(D) Then D := WorkDir;
    Bat := D + 'COBRUN.CMD';
    Assign(BatF, Bat);
    {$I-} Rewrite(BatF); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(BatF, '@ECHO OFF');
      WriteLn(BatF, Line);
      WriteLn(BatF, 'ECHO.');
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
    { sans pause : le programme lui-meme dans la session }
    Cmd := Exe;
    ArgBegin(Exe);
    ArgAdd(RunParams);
  End;
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { repertoire courant : celui du programme (ses fichiers) }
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
  If WinCreateConsole(HWND_DESKTOP, Z(NameOf(Exe)), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  If LastTarget = TG_DOS Then
    StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + Acc(' (DOS : machine virtuelle DOS en fen^xtre)')
  Else
    StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (' + TargetName(LastTarget) + Acc(', session en fen^xtre)');
  RedrawStatus;
End;

{ ==================================================================== }
{ Boites : dessin commun                                                }
{ ==================================================================== }

Const
  PIC_W = 144; PIC_H = 176;
  LogoC : Array[0..6] Of String[5] = (' ####', '#    ', '#    ', '#    ', '#    ', '#    ', ' ####');
  LogoB : Array[0..6] Of String[5] = ('#### ', '#   #', '#   #', '#### ', '#   #', '#   #', '#### ');
  LogoL : Array[0..6] Of String[5] = ('#    ', '#    ', '#    ', '#    ', '#    ', '#    ', '#####');
  { identificateurs des controles des boites }
  ID_DREM = 3;
  ID_OOS2 = 30; ID_OWIN = 31; ID_ODOS = 32; ID_ONOWARN = 34; ID_ONOCHK = 35; ID_OSTACK = 36; ID_OFIXED = 37; ID_OFREE = 38; ID_OUPPER = 39; ID_OPAUSE = 40; ID_OINC = 41; ID_OERR = 42;
  ID_OOUT = 43; ID_OEXTRA = 45; ID_OCOBC = 46; ID_ODEF = 47; ID_OHELP = 48; ID_OGRP = 49;
  ID_FTEXT = 50; ID_FREPL = 51; ID_FCASE = 52; ID_FWORD = 53; ID_FREP = 54; ID_FALL = 55;
  DM_PADD = 10;
  CM_PADDF = 412;
  CM_TGTMENU = 420;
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

{ logo "CBL" (lettres de 5 x 7 carres) }
Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    If Ch = 'C' Then S := LogoC[R] Else If Ch = 'B' Then S := LogoB[R] Else S := LogoL[R];
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

{ image de la boite A propos : "CBL" sur un panneau bleu et une feuille de
  source coloree, avec les reperes des colonnes 7 et 12 du format fixe }
Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy, C : LongInt;
Begin
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  LogoChar(Hps, Hh, X + 15, Y + 10, 7, CLR_BLACK, 'C');
  LogoChar(Hps, Hh, X + 57, Y + 10, 7, CLR_BLACK, 'B');
  LogoChar(Hps, Hh, X + 99, Y + 10, 7, CLR_BLACK, 'L');
  LogoChar(Hps, Hh, X + 12, Y + 7, 7, CLR_YELLOW, 'C');
  LogoChar(Hps, Hh, X + 54, Y + 7, 7, CLR_YELLOW, 'B');
  LogoChar(Hps, Hh, X + 96, Y + 7, 7, CLR_YELLOW, 'L');
  { feuille de source : lignes colorees comme dans l'editeur }
  ABox(Hps, Hh, X + 20, Y + 70, X + 132, Y + 170, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 16, Y + 66, X + 128, Y + 166, CLR_WHITE);
  For K := 0 To 8 Do
  Begin
    Yy := Y + 72 + K * 10;
    Case K Mod 4 Of
      0 : C := CLR_DARKBLUE;
      1 : C := CLR_DARKCYAN;
      2 : C := CLR_DARKRED;
    Else
      C := CLR_DARKGREEN;
    End;
    ABox(Hps, Hh, X + 22 + (K Mod 3) * 8, Yy, X + 46 + (K Mod 3) * 8, Yy + 4, C);
    ABox(Hps, Hh, X + 52 + (K Mod 3) * 8, Yy, X + 84 + (K * 7) Mod 30, Yy + 4, CLR_BLACK);
  End;
  { reperes des colonnes (indicateur et zone B) et numeros de sequence }
  ABox(Hps, Hh, X + 19, Y + 66, X + 20, Y + 166, CLR_PALEGRAY);
  ABox(Hps, Hh, X + 37, Y + 66, X + 38, Y + 166, CLR_PALEGRAY);
  For K := 0 To 8 Do ABox(Hps, Hh, X + 17, Y + 72 + K * 10, X + 19, Y + 76 + K * 10, CLR_DARKGRAY);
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
{ Boite Compilation (non modale) : progression lue dans ZCOBC.PRG      }
{ ==================================================================== }

Function StepName(St : LongInt) : String;
Begin
  Case St Of
    0 : StepName := Acc('D^emarrage de COBOLC');
    1 : StepName := 'Lecture des sources';
    2 : StepName := 'Analyse syntaxique';
    3 : StepName := Acc('Analyse s^emantique (types)');
    4 : StepName := Acc('G^en^eration du code');
    5 : StepName := Acc('Biblioth^gques int^egr^ees');
    6 : StepName := Acc('^Ecriture de l''ex^ecutable');
    7 : StepName := Acc('Termin^e (r^eussi)');
    8 : StepName := Acc('Termin^e (erreurs)');
  Else
    StepName := Acc('^Etape ') + IStr(St);
  End;
End;

Function CompProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Bw, Y, St, Ln, Tot, Pc, T, Fn, Nf, Er, Wr : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  CompProc := 0;
  Case Msg Of
    WM_CREATE :
      Dummy := MkButton(H, ID_DCANCEL, 330, 8, 92, 'Annuler', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3]; Bw := Rc[2];
        St := 0; Ln := 0; Tot := 0; Pc := 0; Fn := 0; Nf := 0; Er := 0; Wr := 0; S := '';
        If (PrgMem <> 0) And (RdL(PrgMem) <> 0) Then
        Begin
          St := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
          Pc := RdL(PrgMem + 16); Er := RdL(PrgMem + 20); Wr := RdL(PrgMem + 24);
          Fn := RdL(PrgMem + 28); Nf := RdL(PrgMem + 32);
          If RdB(PrgMem + 103) = 0 Then S := GetZ(PrgMem + 40);
        End;
        If S = '' Then S := CompFiles[1];
        If Nf <= 0 Then Nf := CompN;
        If Fn <= 0 Then Fn := 1;
        If BatchN > 0 Then
        Begin
          { Compiler tout : etape de la suite d'appels }
          Fn := BatchI; Nf := BatchN;
        End;
        Y := 10;
        InfoLine(Hps, Hh, Y, 'Fichier :', NameOf(S) + ' (' + IStr(Fn) + '/' + IStr(Nf) + ')'); Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
        If CompKilled Then InfoLine(Hps, Hh, Y, Acc('^Etape :'), Acc('Arr^xt de COBOLC...'))
        Else InfoLine(Hps, Hh, Y, Acc('^Etape :'), StepName(St));
        Y := Y + 20;
        If Tot > 0 Then InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot))
        Else InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln));
        Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(Er) + '    Avertissements : ' + IStr(Wr)); Y := Y + 20;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(T)); Y := Y + 26;
        { barre de progression (pourcentage global de COBOLC) }
        If Pc < 0 Then Pc := 0;
        If Pc > 100 Then Pc := 100;
        Rc[0] := 16; Rc[2] := Bw - 16; Rc[3] := Hh - Y; Rc[1] := Rc[3] - 18;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[0] := 17; Rc[1] := Rc[1] + 1; Rc[3] := Rc[3] - 1; Rc[2] := Bw - 17;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Rc[2] := 17 + ((Bw - 34) * Pc) Div 100;
        If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, IStr(Pc) + ' %', CLR_BLACK);
        Y := Y + 22;
        DlgText(Hps, Hh, 16, Y, Acc('La souris et le bureau restent disponibles.'), CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    { Annuler, Echap ou fermeture : arreter COBOLC ; sinon la boite se ferme
      d'elle-meme a la fin }
    WM_COMMAND, WM_CLOSE : CompileAbort;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then CompileAbort
      Else CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CompBoxOpen;
Begin
  If TestMode Then Exit;
  If (CompFr <> 0) And (BatchN > 0) Then
  Begin
    { Compiler tout : la boite reste ouverte d'un appel a l'autre }
    Dummy := WinSetWindowText(CompFr, Z(KindName(RunKind) + ' (COBOLC)'));
    Dummy := WinInvalidateRect(CompCl, 0, 0);
    Exit;
  End;
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('CBCOMP', KindName(RunKind) + ' (COBOLC)', 440, 262, CompCl);
  CompPrevAct := CompFr;
End;

Procedure CompBoxClose;
Begin
  KillBox(CompFr);
  CompFr := 0; CompCl := 0;
  If Not TestMode Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
End;

{ ==================================================================== }
{ Information et A propos                                               }
{ ==================================================================== }

Function InfoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, W, K, N : LongInt; Rc : Array[0..3] Of LongInt; S, T : String;
Begin
  InfoProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 210, 8, 84, 'OK', True);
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
          DlgText(Hps, Hh, 16, Y, Acc('Aucune compilation depuis le d^emarrage.'), CLR_BLACK);
          Y := Y + 26;
          If W >= 0 Then
          Begin
            InfoLine(Hps, Hh, Y, 'Source :', DocTitle(W)); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Lignes :', NStr(Wins[W].NLines)); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(Target)); Y := Y + 20;
          S := FindCobc;
          If S = '' Then S := Acc('COBOLC.EXE introuvable');
          InfoLine(Hps, Hh, Y, 'Compilateur :', S); Y := Y + 28;
          DlgText(Hps, Hh, 16, Y, Acc('F9 compile, Maj+F9 v^erifie la syntaxe, Ctrl+F9 ex^ecute.'), CLR_DARKGRAY);
        End
        Else
        Begin
          If LastOk Then S := Acc('r^eussie') Else S := Acc('^echou^ee');
          InfoLine(Hps, Hh, Y, KindName(LastKind) + ' :', S); Y := Y + 20;
          S := NameOf(CompFiles[1]);
          If CompN > 1 Then S := S + ' + ' + IStr(CompN - 1) + ' fichier(s)';
          InfoLine(Hps, Hh, Y, 'Sources :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Lignes :', NStr(LastLines)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Cible :', TargetName(LastTarget)); Y := Y + 20;
          If LastKind = RK_COMPILE Then
          Begin
            InfoLine(Hps, Hh, Y, 'Programme :', Copy(LastExe, 1, 36)); Y := Y + 20;
            If LastOk Then S := NStr(LastSize) + ' octets' Else S := '-';
            InfoLine(Hps, Hh, Y, 'Taille :', S); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(LastErrs) + '    Avertissements : ' + IStr(LastWarns)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), SecStr(LastTime)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Code de sortie :', IStr(LastCode)); Y := Y + 26;
          DlgText(Hps, Hh, 16, Y, Acc('Ligne de commande :'), CLR_BLACK); Y := Y + 18;
          { coupee aux espaces, 58 caracteres par ligne, 4 lignes au plus }
          T := LastCmd;
          For K := 1 To 4 Do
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
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 350, 10, 90, 'OK', True);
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
        DlgText(Hps, Hh, X, 72, 'COBOL pour OS2-Zero (COBOLC).', CLR_BLACK);
        DlgText(Hps, Hh, X, 96, Acc('COBOL-85 : programmes OS/2 (LX),'), CLR_DARKRED);
        DlgText(Hps, Hh, X, 114, 'Windows (PE) et DOS (MZ).', CLR_DARKRED);
        DlgText(Hps, Hh, X, 132, Acc('Aide : r^ef^erence du COBOL.'), CLR_DARKRED);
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
  InfoFr := OpenBox('CBINFO', 'Information', 500, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('CBABOUT', Acc('A propos de ') + PRODUCT, 470, 254, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ==================================================================== }
{ Modeles, aide et reference du langage                                 }
{ ==================================================================== }
{ TplText : une ligne '@' + nom commence un modele ; HlpText : une ligne
  '@' + nom commence une section de l'aide (accents : notation de Acc) }

Const
  TPL_LINES = 159;
  TplText : Array[1..TPL_LINES] Of String[90] = (
    '@~Programme principal',
    '      *****************************************************************',
    '      * Programme principal COBOL : affiche un message',
    '      *****************************************************************',
    '       IDENTIFICATION DIVISION.',
    '       PROGRAM-ID. BONJOUR.',
    '       AUTHOR. OS2-ZERO.',
    '',
    '       ENVIRONMENT DIVISION.',
    '       CONFIGURATION SECTION.',
    '       SOURCE-COMPUTER. OS2-ZERO.',
    '       OBJECT-COMPUTER. OS2-ZERO.',
    '',
    '       DATA DIVISION.',
    '       WORKING-STORAGE SECTION.',
    '       01  WS-NOM              PIC X(20) VALUE "OS2-Zero".',
    '       01  WS-COMPTEUR         PIC 9(3)  VALUE ZERO.',
    '',
    '       PROCEDURE DIVISION.',
    '       PRINCIPAL.',
    '           DISPLAY "Bonjour, " WS-NOM',
    '           PERFORM VARYING WS-COMPTEUR FROM 1 BY 1',
    '                   UNTIL WS-COMPTEUR > 3',
    '               DISPLAY "Ligne " WS-COMPTEUR',
    '           END-PERFORM',
    '           STOP RUN.',
    '@~Sous-programme (LINKAGE SECTION)',
    '      *****************************************************************',
    '      * Sous-programme : appele par CALL "CALCUL" USING MONTANT TAXE',
    '      *****************************************************************',
    '       IDENTIFICATION DIVISION.',
    '       PROGRAM-ID. CALCUL.',
    '',
    '       DATA DIVISION.',
    '       WORKING-STORAGE SECTION.',
    '       01  WS-TAUX             PIC V999 VALUE .150.',
    '',
    '       LINKAGE SECTION.',
    '       01  LK-MONTANT          PIC 9(7)V99.',
    '       01  LK-TAXE             PIC 9(7)V99.',
    '',
    '       PROCEDURE DIVISION USING LK-MONTANT LK-TAXE.',
    '       DEBUT.',
    '           COMPUTE LK-TAXE ROUNDED = LK-MONTANT * WS-TAUX',
    '           GOBACK.',
    '@Programme ^a ~fichiers',
    '      *****************************************************************',
    '      * Lecture d''un fichier sequentiel : CLIENTS.DAT',
    '      *****************************************************************',
    '       IDENTIFICATION DIVISION.',
    '       PROGRAM-ID. FICHIERS.',
    '',
    '       ENVIRONMENT DIVISION.',
    '       INPUT-OUTPUT SECTION.',
    '       FILE-CONTROL.',
    '           SELECT F-CLIENTS ASSIGN TO "CLIENTS.DAT"',
    '               ORGANIZATION IS LINE SEQUENTIAL',
    '               FILE STATUS IS WS-STATUT.',
    '',
    '       DATA DIVISION.',
    '       FILE SECTION.',
    '       FD  F-CLIENTS.',
    '       01  E-CLIENT.',
    '           05  E-CODE          PIC 9(5).',
    '           05  E-NOM           PIC X(25).',
    '',
    '       WORKING-STORAGE SECTION.',
    '       01  WS-STATUT           PIC XX.',
    '       01  WS-FIN              PIC X VALUE "N".',
    '           88  FIN-FICHIER           VALUE "O".',
    '       01  WS-NOMBRE           PIC 9(5) VALUE ZERO.',
    '',
    '       PROCEDURE DIVISION.',
    '       PRINCIPAL.',
    '           OPEN INPUT F-CLIENTS',
    '           IF WS-STATUT NOT = "00"',
    '               DISPLAY "Fichier CLIENTS.DAT introuvable"',
    '               STOP RUN',
    '           END-IF',
    '           PERFORM UNTIL FIN-FICHIER',
    '               READ F-CLIENTS',
    '                   AT END',
    '                       SET FIN-FICHIER TO TRUE',
    '                   NOT AT END',
    '                       ADD 1 TO WS-NOMBRE',
    '                       DISPLAY E-CODE " " E-NOM',
    '               END-READ',
    '           END-PERFORM',
    '           CLOSE F-CLIENTS',
    '           DISPLAY WS-NOMBRE " client(s)"',
    '           STOP RUN.',
    '@~Rapport (lignes ^edit^ees)',
    '      *****************************************************************',
    '      * Rapport : table, totaux et zones editees (Z, virgule, point)',
    '      *****************************************************************',
    '       IDENTIFICATION DIVISION.',
    '       PROGRAM-ID. RAPPORT.',
    '',
    '       DATA DIVISION.',
    '       WORKING-STORAGE SECTION.',
    '       01  WS-I                PIC 99.',
    '       01  WS-TOTAL            PIC 9(7)V99 VALUE ZERO.',
    '       01  WS-TABLE.',
    '           05  WS-MONTANT      PIC 9(5)V99 OCCURS 4 TIMES.',
    '       01  L-TITRE             PIC X(30) VALUE "RAPPORT DES VENTES".',
    '       01  L-DETAIL.',
    '           05  FILLER          PIC X(9)  VALUE "Trimestre".',
    '           05  L-TRIM          PIC Z9.',
    '           05  FILLER          PIC X(3)  VALUE SPACES.',
    '           05  L-MONTANT       PIC ZZ,ZZ9.99.',
    '       01  L-TOTAL.',
    '           05  FILLER          PIC X(11) VALUE "Total".',
    '           05  L-SOMME         PIC Z,ZZZ,ZZ9.99.',
    '',
    '       PROCEDURE DIVISION.',
    '       PRINCIPAL.',
    '           MOVE 1250.50 TO WS-MONTANT(1)',
    '           MOVE 980.25  TO WS-MONTANT(2)',
    '           MOVE 1430.00 TO WS-MONTANT(3)',
    '           MOVE 2010.75 TO WS-MONTANT(4)',
    '           DISPLAY L-TITRE',
    '           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4',
    '               MOVE WS-I TO L-TRIM',
    '               MOVE WS-MONTANT(WS-I) TO L-MONTANT',
    '               ADD WS-MONTANT(WS-I) TO WS-TOTAL',
    '               DISPLAY L-DETAIL',
    '           END-PERFORM',
    '           MOVE WS-TOTAL TO L-SOMME',
    '           DISPLAY L-TOTAL',
    '           STOP RUN.',
    '@Livre de ~copie (.CPY)',
    '      *****************************************************************',
    '      * Livre de copie : enregistrement CLIENT (COPY CLIENT.)',
    '      * Enregistrez-le sous CLIENT.CPY a cote du programme.',
    '      *****************************************************************',
    '       01  CLIENT.',
    '           05  CLI-CODE            PIC 9(5).',
    '           05  CLI-NOM             PIC X(25).',
    '           05  CLI-VILLE           PIC X(20).',
    '           05  CLI-SOLDE           PIC S9(7)V99.',
    '@Programme en format l~ibre',
    '>>SOURCE FORMAT FREE',
    '*> Programme en format libre : le code commence en colonne 1,',
    '*> les commentaires commencent par *> n''importe ou dans la ligne.',
    'IDENTIFICATION DIVISION.',
    'PROGRAM-ID. LIBRE.',
    '',
    'DATA DIVISION.',
    'WORKING-STORAGE SECTION.',
    '01 WS-N        PIC 99 VALUE 5.',
    '01 WS-FACT     PIC 9(10) VALUE 1.',
    '',
    'PROCEDURE DIVISION.',
    'PRINCIPAL.',
    '    PERFORM VARYING WS-N FROM 5 BY -1 UNTIL WS-N = 0',
    '        MULTIPLY WS-N BY WS-FACT',
    '    END-PERFORM',
    '    DISPLAY "5! = " WS-FACT      *> 120',
    '    STOP RUN.');

Const
  HLP_LINES = 341;
  HlpText : Array[1..HLP_LINES] Of String[90] = (
    '@AIDE',
    'Cobol Developer - aide',
    '======================',
    '',
    'L''environnement compile vos programmes COBOL avec le compilateur COBOLC',
    '(COBOLC.EXE, cherch^e ^a c^ot^e de COBOLDEV.EXE, dans C:\ puis dans le PATH) et',
    'ex^ecute le programme produit. Il n''appelle aucun autre programme pour compiler.',
    '',
    'Fen^xtres (MDI)',
    '  Plusieurs sources ouverts ^a la fois, chacun dans sa fen^xtre (barre de',
    '  titre : fermer ^a gauche, agrandir ^a droite ; coin bas droit : taille).',
    '  Fen^xtre, Cascade / Mosa^tque / Suivante (F6) / Liste (Alt+0).',
    '  La fen^xtre Messages re^coit les diagnostics de COBOLC : double clic ou',
    '  Entr^ee sur une ligne -> le fichier s''ouvre ^a la ligne et ^a la colonne.',
    '  Erreurs en rouge, avertissements en brun ; F8 / Maj+F8 : suivant.',
    '  La fen^xtre Plan (F11) montre les divisions, sections, paragraphes,',
    '  fichiers (FD) et donn^ees de niveau 01 et 77 : double clic ou Entr^ee',
    '  pour y aller.',
    '',
    'Fichiers COBOL',
    '  .CBL ou .COB : programme principal (PROCEDURE DIVISION sans USING) ou',
    '  sous-programme (PROCEDURE DIVISION USING ..., appel^e par CALL "NOM").',
    '  .CPY : livre de copie, recopi^e dans le source par COPY NOM. ; il ne se',
    '  compile pas seul. Maj+F12 ouvre le livre de copie de la ligne du curseur',
    '  (NOM, NOM.CPY, NOM.CBL, NOM.COB : r^epertoire du source puis r^epertoires',
    '  /I: des Options).',
    '',
    'Format fixe et format libre',
    '  Format fixe (par d^efaut) : colonnes 1-6 num^erotation, 7 indicateur',
    '  (* ou / commentaire, D d^ebogage, - suite d''un litt^eral), 8-11 zone A',
    '  (divisions, sections, paragraphes, niveaux 01 et 77, FD), 12-72 zone B',
    '  (instructions), 73-80 identification. Des rep^gres discrets marquent les',
    '  colonnes 7, 8, 12 et 72 (Outils, R^egle des colonnes) ; la barre d''^etat',
    '  donne la zone du curseur (Fixe Num, Ind, A, B, Id). Tab va aux colonnes',
    '  8, 12, puis de 4 en 4. Edition, Num^eroter remplit les colonnes 1-6',
    '  (000010, 000020...) ; Effacer la num^erotation les vide.',
    '  Format libre : le code commence en colonne 1, *> commence un commentaire.',
    '  Il est choisi par >>SOURCE FORMAT FREE en t^xte du source, par Outils,',
    '  Format libre (document actif) ou dans les Options (nouveaux documents) ;',
    '  ^a l''ouverture, un source dont le code commence en colonne 1 est lu en',
    '  format libre. COBOLC re^coit alors /FREE.',
    '',
    'Compilation (menu Compiler)',
    '  F9 compile le programme principal : celui du projet, sinon le fichier',
    '  actif s''il est un programme principal, sinon le dernier programme',
    '  principal ouvert (le fichier actif est un sous-programme ou un livre de',
    '  copie). Les sous-programmes ouverts d''un autre r^epertoire suivent sur la',
    '  ligne de commande ; COBOLC cherche les autres dans le r^epertoire du',
    '  source. Sans programme principal, le sous-programme actif est seulement',
    '  v^erifi^e. Maj+F9 v^erifie la syntaxe (/SYNTAX). Compiler tout appelle',
    '  COBOLC pour chaque fichier : sous-programmes v^erifi^es, puis programmes',
    '  principaux compil^es. Les fichiers modifi^es sont enregistr^es avant.',
    '  COBOLC travaille en arri^gre-plan : la bo^ite Compilation montre l''^etape,',
    '  la ligne et la progression ; la souris et le bureau restent libres.',
    '  Annuler (ou ^Echap) arr^xte COBOLC. Apr^gs la compilation, les lignes en',
    '  erreur ont leur num^ero sur fond rouge (avertissement : brun) et la',
    '  colonne fautive est soulign^ee.',
    '',
    'Ex^ecution (menu Ex^ecuter)',
    '  Ctrl+F9 ex^ecute le programme (compil^e d''abord si un source a chang^e)',
    '  dans une session en fen^xtre ; Param^gtres d''ex^ecution, Pause apr^gs',
    '  l''ex^ecution. Cible OS/2 (LX), Windows (PE) ou DOS (MZ, dans la machine',
    '  virtuelle DOS en fen^xtre) : les trois s''ex^ecutent sous OS2-Zero.',
    '',
    'Projet',
    '  Un projet .CBP r^eunit le programme principal, ses sous-programmes et ses',
    '  livres de copie, la cible et l''ex^ecutable (Projet, Fichier actif =',
    '  principal). Options du compilateur : cible, format, r^epertoires des',
    '  livres de copie (/I:), nom de l''ex^ecutable (/O:), limite d''erreurs, sans',
    '  avertissements (/NOWARN), sans contr^oles ^a l''ex^ecution (/NOCHECKS),',
    '  pile (/STACK:), majuscules automatiques, chemin de COBOLC.EXE.',
    '',
    '^Edition',
    '  Ctrl+Z annuler, Ctrl+Y r^etablir (plusieurs niveaux), Ctrl+X/C/V',
    '  presse-papiers, Ctrl+A tout s^electionner, Ctrl+K commenter (* en colonne',
    '  7, *> en format libre), Ctrl+U d^ecommenter, Tab / Maj+Tab d^ecaler la',
    '  s^election de 4 colonnes (les colonnes 1-7 ne bougent pas), Ins :',
    '  insertion / refrappe. Retrait automatique : apr^gs un en-t^xte de',
    '  division ou de section, Entr^ee va en zone A ; apr^gs un paragraphe ou une',
    '  phrase termin^ee par un point, en zone B ; apr^gs IF, ELSE, EVALUATE,',
    '  WHEN, PERFORM en ligne, AT END, INVALID KEY... un niveau de plus ; ELSE,',
    '  WHEN et END-xxx reculent d''un niveau d^es que le mot est tap^e.',
    '  Majuscules automatiques (Outils) : les lettres tap^ees hors des',
    '  litt^eraux et des commentaires passent en majuscules ; Edition, Mots en',
    '  MAJUSCULES convertit tout le code (litt^eraux et commentaires gard^es).',
    '',
    'Recherche et navigation',
    '  Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la',
    '  ligne, Ctrl+B parenth^gse correspondante, Ctrl+P aller ^a un paragraphe',
    '  ou une section (liste), F11 plan du programme, F12 aller ^a la',
    '  d^efinition du mot sous le curseur : paragraphe ou section (PERFORM X,',
    '  GO TO X), donn^ee (niveaux 01-49, 66, 77, 88, FD, SD, SELECT), cherch^ee',
    '  dans le source, les autres fen^xtres puis les livres de copie ; sur COPY',
    '  NOM : le livre de copie ; sur CALL "NOM" : le source du sous-programme.',
    '',
    'Fichiers',
    '  Ctrl+N nouveau, Fichier, Nouveau ^a partir d''un mod^gle (programme,',
    '  sous-programme, programme ^a fichiers, rapport, livre de copie, format',
    '  libre), Ctrl+O ouvrir, Fichier, Exemples (C:\COBOL ou D:\COBOL), F2',
    '  enregistrer, Alt+F3 fermer, fichiers r^ecents dans le menu Fichier, Alt+X',
    '  quitter. Les r^eglages sont gard^es dans COBOLDEV.INI.',
    '',
    'Aide',
    '  Langage COBOL : structure d''un programme et format. Clauses et PICTURE :',
    '  la DATA DIVISION. Verbes : la PROCEDURE DIVISION. Fonctions',
    '  intrins^gques et registres sp^eciaux. Compilateur COBOLC : ses options.',
    '  Ctrl+F cherche dans ces fen^xtres.',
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
    '@LANG',
    'Le langage COBOL (r^esum^e)',
    '==========================',
    '',
    'Structure d''un programme',
    '  Un programme a quatre divisions, dans cet ordre :',
    '    IDENTIFICATION DIVISION.   nom du programme (PROGRAM-ID. NOM.), AUTHOR...',
    '    ENVIRONMENT DIVISION.      CONFIGURATION SECTION, INPUT-OUTPUT SECTION',
    '                               (FILE-CONTROL : SELECT ... ASSIGN TO ...)',
    '    DATA DIVISION.             FILE SECTION (FD), WORKING-STORAGE SECTION,',
    '                               LOCAL-STORAGE SECTION, LINKAGE SECTION',
    '    PROCEDURE DIVISION.        sections, paragraphes, phrases, instructions',
    '  Seules IDENTIFICATION DIVISION et PROGRAM-ID sont obligatoires. Un',
    '  programme se termine par STOP RUN (programme principal) ou GOBACK (aussi',
    '  dans un sous-programme). END PROGRAM NOM. ferme un programme (programmes',
    '  imbriqu^es ou plusieurs programmes dans un fichier).',
    '',
    'Format fixe (r^ef^erence)',
    '  Colonnes 1-6   zone de num^erotation (num^eros de s^equence, ignor^es)',
    '  Colonne 7      indicateur : * ou / commentaire, D ligne de d^ebogage,',
    '                 - suite d''un litt^eral ou d''un mot coup^e',
    '  Colonnes 8-11  zone A : DIVISION, SECTION, noms de paragraphes, FD, SD,',
    '                 niveaux 01 et 77',
    '  Colonnes 12-72 zone B : instructions, niveaux 02 ^a 49, 66, 88',
    '  Colonnes 73-80 zone d''identification (ignor^ee)',
    '  Format libre : >>SOURCE FORMAT FREE ; *> commentaire de fin de ligne',
    '  (admis aussi en format fixe).',
    '',
    'Mots et ponctuation',
    '  Un mot COBOL a jusqu''^a 30 lettres, chiffres et tirets (pas au d^ebut ni ^a',
    '  la fin) : WS-TOTAL, CALCUL-TAXE. La casse ne compte pas. Une phrase se',
    '  termine par un point (suivi d''un blanc) ; une instruction peut s''^etendre',
    '  sur plusieurs lignes. Les virgules et points-virgules s^eparateurs sont',
    '  facultatifs. Un paragraphe est un nom suivi d''un point en zone A ; une',
    '  section est NOM SECTION.',
    '',
    'Litt^eraux',
    '  Num^eriques : 12, -3.5, +0.25 (le point d^ecimal ; DECIMAL-POINT IS COMMA',
    '  dans SPECIAL-NAMES l''^echange avec la virgule). Alphanum^eriques : "texte"',
    '  ou ''texte'' (le guillemet doubl^e ^ecrit un guillemet : "il dit ""oui""").',
    '  Hexad^ecimaux : X"41". Constantes figuratives : ZERO, ZEROS, SPACE(S),',
    '  HIGH-VALUE(S), LOW-VALUE(S), QUOTE(S), ALL "x" (le caract^gre r^ep^et^e).',
    '',
    'Conditions',
    '  Relations : =, <, >, <=, >=, NOT =, EQUAL TO, GREATER THAN, LESS THAN.',
    '  Classes : IS NUMERIC, IS ALPHABETIC, ALPHABETIC-LOWER / -UPPER.',
    '  Signe : IS POSITIVE, NEGATIVE, ZERO. Noms de condition (niveau 88) :',
    '    01 WS-REPONSE PIC X.   88 OUI VALUE "O" "o".   ...   IF OUI ...',
    '  Combinaisons : AND, OR, NOT, parenth^gses ; abr^eviation A = 1 OR 2.',
    '',
    'Programmes et sous-programmes',
    '  CALL "NOM" USING A B [BY CONTENT C] [BY VALUE N] appelle un',
    '  sous-programme ; celui-ci re^coit les param^gtres dans sa LINKAGE SECTION',
    '  et leur ordre dans PROCEDURE DIVISION USING ... ; il rend la main par',
    '  GOBACK (ou EXIT PROGRAM). RETURN-CODE passe un code au syst^gme.',
    '  COPY NOM. recopie le livre de copie NOM.CPY ; COPY NOM REPLACING ==A==',
    '  BY ==B==. remplace des mots ^a la copie.',
    '@CLAUSES',
    'Clauses de la DATA DIVISION et PICTURE',
    '======================================',
    '',
    'Niveaux',
    '  01 et 77 en zone A : article (01, avec des niveaux subordonn^es) ou donn^ee',
    '  ind^ependante (77). 02 ^a 49 : membres d''un groupe (l''usage : 05, 10, 15).',
    '  66 : RENAMES (autre nom d''une suite de membres). 88 : nom de condition.',
    '  Un article de groupe n''a pas de PICTURE : il est alphanum^erique et sa',
    '  longueur est la somme de ses membres. FILLER (ou pas de nom) : zone sans',
    '  nom.',
    '',
    'PICTURE (PIC) : caract^gres',
    '  9  chiffre                   X  caract^gre quelconque     A  lettre ou blanc',
    '  S  signe (en t^xte, ne prend pas de place sauf SIGN SEPARATE)',
    '  V  virgule d^ecimale implicite (pas de place) : PIC 9(5)V99 = 12345,67',
    '  P  position d^ecimale suppos^ee (facteur d''^echelle)',
    '  (n) r^ep^etition : X(20) = vingt X, 9(7) = sept 9',
    '  ^Edition (zones affich^ees) :',
    '  Z  z^ero de t^xte remplac^e par un blanc     *  z^ero remplac^e par *',
    '  .  point d^ecimal r^eel     ,  s^eparateur des milliers     B  blanc ins^er^e',
    '  0  z^ero ins^er^e     /  barre ins^er^ee',
    '  + -  signe (en t^xte ou en fin, flottant si r^ep^et^e : ----9)',
    '  CR DB  cr^edit / d^ebit en fin si n^egatif     $  symbole mon^etaire (flottant)',
    '  Exemples : PIC ZZ,ZZ9.99   PIC -(5)9   PIC $$,$$9.99   PIC 99/99/9999',
    '',
    'USAGE',
    '  DISPLAY (d^efaut : un caract^gre par chiffre), COMP ou BINARY (binaire),',
    '  COMP-3 ou PACKED-DECIMAL (deux chiffres par octet), COMP-1 / COMP-2',
    '  (virgule flottante), COMP-5 (binaire natif), INDEX, POINTER.',
    '',
    'Autres clauses',
    '  VALUE "x" / VALUE 0 / VALUE SPACES : valeur initiale (WORKING-STORAGE).',
    '  OCCURS n TIMES : table (indice : NOM(I), de 1 ^a n) ; OCCURS 1 TO n',
    '  DEPENDING ON N ; INDEXED BY IX ; ASCENDING KEY IS K (pour SEARCH ALL).',
    '  REDEFINES A : la m^xme m^emoire vue autrement.',
    '  JUSTIFIED RIGHT : cadrage ^a droite d''une zone alphanum^erique.',
    '  BLANK WHEN ZERO, SIGN IS LEADING / TRAILING [SEPARATE CHARACTER],',
    '  SYNCHRONIZED, EXTERNAL, GLOBAL.',
    '',
    'Fichiers (FILE SECTION, FILE-CONTROL)',
    '  SELECT F ASSIGN TO "NOM.DAT"',
    '      ORGANIZATION IS SEQUENTIAL | LINE SEQUENTIAL | RELATIVE | INDEXED',
    '      ACCESS MODE IS SEQUENTIAL | RANDOM | DYNAMIC',
    '      RECORD KEY IS CLE   RELATIVE KEY IS N   FILE STATUS IS ST.',
    '  FD F [RECORD CONTAINS n CHARACTERS] [BLOCK CONTAINS ...].',
    '  01 ENREGISTREMENT. ...  (un ou plusieurs articles par fichier).',
    '  FILE STATUS : "00" correct, "10" fin de fichier, "23" cl^e absente,',
    '  "35" fichier introuvable.',
    '@VERBES',
    'Verbes de la PROCEDURE DIVISION',
    '===============================',
    '',
    'Donn^ees',
    '  MOVE A TO B C              copie (conversion et ^edition selon les PIC)',
    '  MOVE CORRESPONDING G1 TO G2    membres de m^xme nom',
    '  INITIALIZE G [REPLACING NUMERIC DATA BY 0]',
    '  SET I TO 1 / SET I UP BY 1 / SET COND TO TRUE / SET ADRESSE...',
    'Calcul',
    '  ADD A B TO C [GIVING D]    SUBTRACT A FROM B [GIVING C]',
    '  MULTIPLY A BY B [GIVING C]     DIVIDE A INTO B [GIVING C] [REMAINDER R]',
    '  COMPUTE X ROUNDED = (A + B) * C / 2 ** 3',
    '  Options : ROUNDED, ON SIZE ERROR ... NOT ON SIZE ERROR ... END-ADD',
    'Contr^ole',
    '  IF condition [THEN] ... [ELSE ...] END-IF',
    '  EVALUATE X  WHEN 1  ...  WHEN 2 THRU 5  ...  WHEN OTHER  ...  END-EVALUATE',
    '  EVALUATE TRUE  WHEN A > B  ...  WHEN ALSO ...',
    '  PERFORM PARA [THRU PARA-FIN]       appel d''un paragraphe ou d''une section',
    '  PERFORM PARA n TIMES / UNTIL condition / VARYING I FROM 1 BY 1 UNTIL I > N',
    '  PERFORM UNTIL condition  ...  END-PERFORM      (boucle en ligne)',
    '  PERFORM WITH TEST AFTER UNTIL ...  (le test apr^gs le corps)',
    '  GO TO PARA [DEPENDING ON N]    CONTINUE    NEXT SENTENCE    EXIT',
    '  STOP RUN    GOBACK    EXIT PROGRAM    CALL "SP" USING ...    CANCEL "SP"',
    'Entr^ees et sorties',
    '  DISPLAY "Texte" X [UPON CONSOLE] [WITH NO ADVANCING]',
    '  ACCEPT X [FROM DATE | DAY | TIME | DAY-OF-WEEK | DATE YYYYMMDD]',
    '  OPEN INPUT | OUTPUT | I-O | EXTEND F    CLOSE F',
    '  READ F [NEXT] [INTO X] AT END ... NOT AT END ... END-READ',
    '  READ F KEY IS K INVALID KEY ... END-READ      (fichier index^e)',
    '  WRITE ENR [FROM X] [AFTER ADVANCING n LINES | PAGE]',
    '  REWRITE ENR    DELETE F    START F KEY >= K',
    'Cha^ines',
    '  STRING A DELIMITED BY SIZE " " DELIMITED BY SIZE INTO B [POINTER P]',
    '  UNSTRING A DELIMITED BY "," INTO B C D [TALLYING IN N]',
    '  INSPECT A TALLYING N FOR ALL "x" / REPLACING ALL "a" BY "b"',
    '  INSPECT A CONVERTING "abc" TO "ABC"',
    'Tables et tri',
    '  SEARCH T VARYING IX AT END ... WHEN T-CLE(IX) = K ... END-SEARCH',
    '  SEARCH ALL T WHEN T-CLE(IX) = K ...   (recherche dichotomique)',
    '  SORT F-TRI ON ASCENDING KEY K USING F-ENTREE GIVING F-SORTIE',
    '  SORT ... INPUT PROCEDURE IS P1 OUTPUT PROCEDURE IS P2 (RELEASE, RETURN)',
    '  MERGE ...',
    '@FONC',
    'Fonctions intrins^gques et registres sp^eciaux',
    '==============================================',
    '',
    'Une fonction s''appelle par FUNCTION NOM(arguments) l^a o^U une donn^ee est',
    'admise : COMPUTE X = FUNCTION SQRT(Y). MOVE FUNCTION UPPER-CASE(N) TO N.',
    '',
    'Cha^ines',
    '  LENGTH(x)  longueur      UPPER-CASE(x) / LOWER-CASE(x)     REVERSE(x)',
    '  TRIM(x [LEADING | TRAILING])    CONCATENATE(a b ...)     ORD(c)  CHAR(n)',
    '  NUMVAL("12.5")  NUMVAL-C("1,234.50 $")  : texte -> nombre',
    'Math^ematiques',
    '  ABS  SQRT  EXP  EXP10  LOG  LOG10  FACTORIAL  INTEGER  INTEGER-PART',
    '  FRACTION-PART  MOD(a b)  REM(a b)  PI  E  RANDOM[(graine)]',
    '  SIN  COS  TAN  ASIN  ACOS  ATAN (radians)',
    'Statistiques',
    '  MAX(a b ...)  MIN  MEAN  MEDIAN  MIDRANGE  RANGE  SUM  VARIANCE',
    '  STANDARD-DEVIATION  ORD-MAX  ORD-MIN (position du plus grand / petit)',
    'Finances',
    '  ANNUITY(taux n)   PRESENT-VALUE(taux montants ...)',
    'Dates',
    '  CURRENT-DATE (AAAAMMJJhhmmsscc+hhmm)   WHEN-COMPILED',
    '  INTEGER-OF-DATE(AAAAMMJJ)  DATE-OF-INTEGER(n)  : jours depuis 1601',
    '  INTEGER-OF-DAY(AAAAJJJ)  DAY-OF-INTEGER(n)',
    '  DATE-TO-YYYYMMDD  DAY-TO-YYYYDDD  YEAR-TO-YYYY (fen^xtre de si^gcle)',
    '',
    'Registres sp^eciaux',
    '  RETURN-CODE  code rendu au syst^gme (ou par un sous-programme)',
    '  TALLY        compteur d''EXAMINE / INSPECT (ancien COBOL)',
    '  LINAGE-COUNTER  ligne courante d''un fichier avec LINAGE',
    '  SORT-RETURN  r^esultat de SORT / MERGE',
    '  WHEN-COMPILED  date et heure de la compilation',
    '@OPT',
    'Le compilateur COBOLC',
    '=====================',
    '',
    'COBOLC compile un programme principal COBOL et ses sous-programmes en un',
    'ex^ecutable natif, sans autre programme. Les biblioth^gques de base du COBOL',
    '(affichage, fichiers, calcul d^ecimal, fonctions intrins^gques) sont',
    'int^egr^ees au compilateur.',
    '',
    '  COBOLC [options] programme.cbl [autres sources ...]',
    '',
    'Options',
    '  /T:OS2         ex^ecutable OS/2 (LX), la cible par d^efaut',
    '  /T:WIN         ex^ecutable Windows (PE)',
    '  /T:DOS         ex^ecutable DOS (MZ)',
    '  /O:sortie.exe  nom de l''ex^ecutable',
    '  /I:r^ep1;r^ep2  r^epertoires des livres de copie (COPY)',
    '  /FREE /FIXED   format libre ou fixe du source',
    '  /SYNTAX        v^erification seulement (pas d''ex^ecutable)',
    '  /ERRLIMIT:n    arr^xt apr^gs n erreurs',
    '  /FULLPATHS     chemins complets dans les messages',
    '  /NOWARN        sans avertissements',
    '  /NOCHECKS      sans contr^oles ^a l''ex^ecution (indices, num^eriques)',
    '  /STACK:octets  taille de la pile',
    '  /NOLOGO        sans banni^gre       /V  d^etails      /TIME  dur^ees',
    '  /PRG           progression dans \SHAREMEM\ZCOBC.PRG (pour l''EDI)',
    '',
    'Messages',
    '  fichier.cbl(ligne,colonne): erreur: message',
    '  fichier.cbl(ligne,colonne): avertissement: message',
    '  COBOLC: erreur: message (sans position)',
    '  Compilation r^eussie | ^echou^ee : n erreur(s), m avertissement(s)',
    '  Code de sortie : 0 r^eussi, 1 erreurs, 2 ligne de commande incorrecte.',
    '',
    'Extensions',
    '  .CBL, .COB : programmes et sous-programmes ; .CPY : livres de copie.',
    '  Les sous-programmes appel^es par CALL "NOM" sont les autres sources',
    '  donn^es ^a COBOLC ou NOM.CBL / NOM.COB trouv^es dans le r^epertoire du',
    '  programme.',
    '  COBLIB(ligne,colonne): erreur: message   (biblioth^gque int^egr^ee)',
    '',
    'Ligne de commande utilis^ee par l''EDI : menu Compiler, Information.');

Function TplCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then Inc(N);
  TplCount := N;
End;

Function TplName(I : LongInt) : String;
Var K, N : LongInt;
Begin
  TplName := '';
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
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
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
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
  { format du modele (>>SOURCE FORMAT FREE) }
  Wins[W].Free := DetectFree(W);
  Wins[W].StValid := 0;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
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
  FirstOpen : Boolean;                 { premier Ouvrir : C:\COBOL }

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    KillBox(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgEf := 0; DlgLb := 0; DlgLbW := 444;
End;

Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode; DlgPrompt := Prompt;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('CBINPUT', Title, 460, 130, Cl);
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
  If DlgMode = DM_POPEN Then OpenMask := '*.CBP'
  Else OpenMask := '*.CBL;*.COB;*.CPY';
End;

{ repertoires puis fichiers de DlgDir (.CBL, .COB, .CPY, .CBP, .TXT, .DAT ;
  projet : .CBP) }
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
      If DlgMode = DM_POPEN Then
      Begin
        If E = '.CBP' Then ListAdd(SR.Name);
      End
      Else If DlgMode = DM_PADD Then
      Begin
        If (E = '.CBL') Or (E = '.COB') Or (E = '.CPY') Then ListAdd(SR.Name);
      End
      Else If (E = '.CBL') Or (E = '.COB') Or (E = '.CPY') Or (E = '.CBP') Or (E = '.TXT') Or (E = '.INI') Or
              (E = '.DAT') Or
              (E = '.CMD') Then ListAdd(SR.Name);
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

{ repertoire des exemples : C:\COBOL, sinon D:\COBOL (CD-ROM) ; '' :
  aucun }
Function SampleDir : String;
Begin
  If IsDir('C:\COBOL') Then SampleDir := 'C:\COBOL\'
  Else If IsDir('D:\COBOL') Then SampleDir := 'D:\COBOL\'
  Else SampleDir := '';
End;

{ premiere ligne de commentaire d'un exemple (sa description) : "*" en
  colonne 7 ou "*>" ; les etoiles d'encadrement sont sautees }
Function SampleDesc(N : String) : String;
Var S, T : String; K, P : LongInt;
Begin
  SampleDesc := '';
  If Not ROpen(N) Then Exit;
  K := 0;
  While (K < 30) And RLine(S) Do
  Begin
    Inc(K);
    { un exemple en UTF-8 : accents en page 850 }
    S := ExpandTabs(U8Line(S));
    T := '';
    If (Length(S) >= 7) And ((S[7] = '*') Or (S[7] = '/')) Then T := Copy(S, 8, 65)
    Else
    Begin
      P := Pos('*>', S);
      If (P > 0) And (Trim(Copy(S, 1, P - 1)) = '') Then T := Copy(S, P + 2, 255);
    End;
    While (T <> '') And ((T[1] = '*') Or (T[1] = ' ') Or (T[1] = '-') Or (T[1] = '=')) Do Delete(T, 1, 1);
    { "BONJOUR.CBL - premier programme..." : sans le nom du fichier }
    If (T <> '') And (UpStr(Copy(T, 1, Length(NameOf(N)))) = UpStr(NameOf(N))) Then
    Begin
      Delete(T, 1, Length(NameOf(N)));
      While (T <> '') And ((T[1] = ' ') Or (T[1] = '-') Or (T[1] = ':')) Do Delete(T, 1, 1);
    End;
    T := TrimR(T);
    While (T <> '') And ((T[Length(T)] = '*') Or (T[Length(T)] = ' ') Or (T[Length(T)] = '.') Or
          (T[Length(T)] = ':') Or (T[Length(T)] = ',')) Do
      Delete(T, Length(T), 1);
    If T <> '' Then T[1] := UpCase(T[1]);
    If T <> '' Then
    Begin
      SampleDesc := Copy(T, 1, 60);
      Break;
    End;
  End;
  RClose;
End;

{ Fichier, Exemples : les programmes COBOL du repertoire des exemples
  (C:\COBOL ou D:\COBOL), avec la premiere ligne de commentaire de
  chacun ; Ouvrir ouvre l'exemple choisi }
Procedure SamplesDlg;
Var Cl, NN, J : LongInt; D, N, S : String; SR : SearchRec; Names : Array[1..128] Of String[63];
Begin
  D := SampleDir;
  If D = '' Then
  Begin
    ShowMsg(Acc('Le r^epertoire des exemples (C:\COBOL ou D:\COBOL) est introuvable.'), 'Exemples',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  CloseDlg;
  DlgMode := DM_SAMPLES;
  DlgLbW := 524;
  DlgFr := OpenBox('CBLIST', Acc('Exemples COBOL - ') + D, 550, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  { noms tries (l'ordre du repertoire change quand un exemple est
    enregistre) }
  NN := 0;
  FindFirst(D + '*.*', AnyFile, SR);
  While (DosError = 0) And (NN < 128) Do
  Begin
    N := UpStr(SR.Name);
    If ((SR.Attr And Directory) = 0) And IsCobFile(N) Then
    Begin
      J := NN;
      While (J > 0) And (Names[J] > N) Do
      Begin
        Names[J + 1] := Names[J];
        Dec(J);
      End;
      Names[J + 1] := N;
      Inc(NN);
    End;
    FindNext(SR);
  End;
  For J := 1 To NN Do
  Begin
    N := Names[J];
    { une ligne de liste de PM fait au plus 63 caracteres }
    S := SampleDesc(D + N);
    If Length(S) > 50 Then S := Copy(S, 1, 47) + '...';
    ListAdd(Copy(N + '            ', 1, 13) + S);
    DlgItems[DlgNItems - 1] := D + N;
  End;
  If DlgNItems = 0 Then ListAdd(Acc('(aucun exemple)'));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  { premiere ouverture : C:\COBOL (ou D:\COBOL : exemples) s'il existe,
    sinon C:\ }
  If FirstOpen Or (DlgDir = '') Or Not IsDir(DlgDir) Then
  Begin
    DlgDir := SampleDir;
    If DlgDir = '' Then DlgDir := 'C:\';
    FirstOpen := False;
  End;
  Case Mode Of
    DM_POPEN : DlgFr := OpenBox('CBOPEN', 'Ouvrir un projet', 470, 360, Cl);
    DM_PADD : DlgFr := OpenBox('CBOPEN', 'Ajouter un fichier au projet', 470, 360, Cl);
  Else
    DlgFr := OpenBox('CBOPEN', 'Ouvrir un fichier', 470, 360, Cl);
  End;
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
  DlgFr := OpenBox('CBLIST', Acc('Fen^xtres'), 470, 300, Cl);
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

{ fichiers du projet : Ouvrir, Retirer }
Procedure ProjFilesDlg;
Var Cl, K : LongInt;
Begin
  CloseDlg;
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert (Projet, Nouveau projet ou Ouvrir un projet).'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DlgMode := DM_PFILES;
  DlgFr := OpenBox('CBLIST', 'Fichiers du projet ' + NameOf(ProjName), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To ProjN Do ListAdd(RelTo(ProjF[K], DirOf(ProjName)));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Ouvrir'));
  Dummy := MkButton(Cl, ID_DREM, 184, 8, 84, 'Retirer', False);
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure Command(Id : LongInt); Forward;
Procedure ProjAddFile(N : String); Forward;
Procedure OpenAny(N : String); Forward;

Procedure OpenChoice(S : String);
Var P, M : String; K : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque (*.CBL;*.COB;*.CPY C:\X\Y.CBL) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (BONJOUR.CBL*.CBL;*.COB;*.CPY) }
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
  K := DlgMode;
  CloseDlg;
  If K = DM_PADD Then
  Begin
    If Not HasExt(P) Then P := P + '.CBL';
    ProjAddFile(FullPath(P));
  End
  Else If K = DM_POPEN Then
  Begin
    If Not HasExt(P) Then P := P + '.CBP';
    OpenAny(P);
  End
  Else OpenAny(P);
End;

Procedure ProjNewNamed(N : String); Forward;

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
        If Not HasExt(S) Then
        Begin
          If DocModKind(W) = MD_COPY Then S := S + '.CPY' Else S := S + '.CBL';
        End;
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
    DM_PNEW :
      Begin
        CloseDlg;
        If S <> '' Then ProjNewNamed(S);
      End;
    DM_OPEN, DM_POPEN, DM_PADD :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If ((S = '') Or (Pos('*', S) > 0)) And (I >= 0) And (I < DlgNItems) Then
        Begin
          { la ligne choisie dans la liste, si la zone n'a que le masque }
          If (S = '') Or (UpStr(S) = OpenMask) Then S := DlgItems[I];
        End;
        OpenChoice(S);
      End;
    DM_PFILES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < ProjN) Then If OpenDoc(ProjF[I + 1], False) >= 0 Then ;
      End;
    DM_SAMPLES :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (Pos('\', DlgItems[I]) > 0) Then
        Begin
          DlgDir := DirOf(DlgItems[I]);
          OpenAny(DlgItems[I]);
        End;
      End;
    DM_PARAS :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) And (ParaSrc >= 0) And Wins[ParaSrc].Used Then
        Begin
          Val(DlgItems[I], V, E);
          If E = 0 Then
          Begin
            Activate(ParaSrc);
            GotoLineCol(ParaSrc, V + 1, IndentOf(GetLine(ParaSrc, V)) + 1);
          End;
        End;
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

Procedure ProjRemoveAt(I : LongInt); Forward;

Function ListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        If DlgLbW < 444 Then DlgLbW := 444;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, DlgLbW, 210, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := MkButton(H, ID_DOK, DlgLbW - 168, 8, 84, 'Activer', True);
        Dummy := MkButton(H, ID_DCANCEL, DlgLbW - 76, 8, 84, 'Annuler', False);
        DlgLbW := 444;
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
      Else If Lo16(Mp1) = ID_DREM Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < ProjN) Then
        Begin
          ProjRemoveAt(I + 1);
          ProjFilesDlg;
        End;
      End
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
  If Repl Then FindFr := OpenBox('CBFIND', 'Remplacer', 470, 196, Cl)
  Else FindFr := OpenBox('CBFIND', 'Rechercher', 470, 196, Cl);
  If FindCl <> 0 Then
  Begin
    Dummy := WinSendMsg(WinWindowFromID(FindCl, ID_FTEXT), EM_SETSEL, Length(FindText) Shl 16, 0);
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(FindCl, ID_FTEXT));
  End;
End;

{ ==================================================================== }
{ Options du compilateur                                                }
{ ==================================================================== }

Procedure OptFill(H : LongInt; Def : Boolean);
Var T : LongInt;
Begin
  If Def Then
  Begin
    T := TG_OS2;
    SetCheck(H, ID_OPAUSE, True);
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OINC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OOUT), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OERR), Z('100'));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OEXTRA), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OCOBC), Z(''));
    Dummy := WinSetWindowText(WinWindowFromID(H, ID_OSTACK), Z(''));
    SetCheck(H, ID_ONOWARN, False);
    SetCheck(H, ID_ONOCHK, False);
    SetCheck(H, ID_OFIXED, True);
    SetCheck(H, ID_OFREE, False);
    SetCheck(H, ID_OUPPER, False);
  End
  Else T := Target;
  SetCheck(H, ID_OOS2, T = TG_OS2);
  SetCheck(H, ID_OWIN, T = TG_WIN);
  SetCheck(H, ID_ODOS, T = TG_DOS);
End;

Procedure OptClose(Ok : Boolean);
Var S : String; V, E : LongInt;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    OptPause := CtlChecked(OptCl, ID_OPAUSE);
    OptInc := CtlText(OptCl, ID_OINC);
    OptOut := CtlText(OptCl, ID_OOUT);
    Val(CtlText(OptCl, ID_OERR), V, E);
    If (E = 0) And (V >= 1) And (V <= 1000) Then OptErrLim := V;
    OptExtra := CtlText(OptCl, ID_OEXTRA);
    S := CtlText(OptCl, ID_OCOBC);
    If S <> '' Then CobcFixed := UpStr(FullPath(S)) Else CobcFixed := '';
    OptNoWarn := CtlChecked(OptCl, ID_ONOWARN);
    OptNoChecks := CtlChecked(OptCl, ID_ONOCHK);
    OptFreeNew := CtlChecked(OptCl, ID_OFREE);
    OptUpper := CtlChecked(OptCl, ID_OUPPER);
    S := CtlText(OptCl, ID_OSTACK);
    Val(S, V, E);
    If S = '' Then OptStack := 0
    Else If (E = 0) And (V >= 4096) And (V <= 16777216) Then OptStack := V;
    If CtlChecked(OptCl, ID_OWIN) Then SetTarget(TG_WIN)
    Else If CtlChecked(OptCl, ID_ODOS) Then SetTarget(TG_DOS)
    Else SetTarget(TG_OS2);
    { la prochaine execution recompile }
    LastSig := '';
    IniSave;
    StatusMsg := 'Options de COBOLC : /T:' + TargetOpt(Target) + ' /ERRLIMIT:' + IStr(OptErrLim);
    If OptNoWarn Then StatusMsg := StatusMsg + ' /NOWARN';
    If OptNoChecks Then StatusMsg := StatusMsg + ' /NOCHECKS';
    If OptStack > 0 Then StatusMsg := StatusMsg + ' /STACK:' + IStr(OptStack);
    If Trim(OptInc) <> '' Then StatusMsg := StatusMsg + ' /I:' + Trim(OptInc);
    If OptFreeNew Then StatusMsg := StatusMsg + ' ; nouveaux sources en format libre';
  End;
  KillBox(OptFr);
  OptFr := 0; OptCl := 0;
  MenuStates;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure MenuStates; Forward;

Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        OptCl := H;
        Dummy := WinCreateWindow(H, WC_STATIC, Z('Cible'), WS_VISIBLE Or SS_GROUPBOX, 8, 268, 458, 48, H, HWND_TOP,
                                 ID_OGRP, 0, 0);
        Dummy := MkRadio(H, ID_OOS2, 20, 276, 140, 'OS/2 (LX)', Target = TG_OS2, True);
        Dummy := MkRadio(H, ID_OWIN, 170, 276, 140, 'Windows (PE)', Target = TG_WIN, False);
        Dummy := MkRadio(H, ID_ODOS, 320, 276, 130, 'DOS (MZ)', Target = TG_DOS, False);
        Dummy := WinCreateWindow(H, WC_STATIC, Z('Format des nouveaux sources'), WS_VISIBLE Or SS_GROUPBOX, 8, 320, 296,
                                 48, H, HWND_TOP, ID_OGRP, 0, 0);
        Dummy := MkRadio(H, ID_OFIXED, 20, 328, 130, 'Fixe (7-72)', Not OptFreeNew, True);
        Dummy := MkRadio(H, ID_OFREE, 160, 328, 130, 'Libre', OptFreeNew, False);
        Dummy := MkCheck(H, ID_OUPPER, 314, 328, 156, 'Majuscules auto.', OptUpper);
        Dummy := MkCheck(H, ID_OPAUSE, 12, 240, 226, Acc('Pause apr^gs l''ex^ecution'), OptPause);
        If OptStack > 0 Then Dummy := MkEntry(H, ID_OSTACK, 374, 241, 90, IStr(OptStack))
        Else Dummy := MkEntry(H, ID_OSTACK, 374, 241, 90, '');
        Dummy := MkCheck(H, ID_ONOWARN, 12, 214, 226, 'Sans avertissements', OptNoWarn);
        Dummy := MkCheck(H, ID_ONOCHK, 236, 214, 236, Acc('Sans contr^oles (/NOCHECKS)'), OptNoChecks);
        Dummy := MkEntry(H, ID_OINC, 214, 184, 250, OptInc);
        Dummy := MkEntry(H, ID_OOUT, 214, 158, 250, OptOut);
        Dummy := MkEntry(H, ID_OERR, 214, 132, 60, IStr(OptErrLim));
        Dummy := MkEntry(H, ID_OEXTRA, 214, 106, 250, OptExtra);
        Dummy := MkEntry(H, ID_OCOBC, 214, 80, 250, CobcFixed);
        Dummy := MkButton(H, ID_DOK, 12, 10, 84, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 102, 10, 84, 'Annuler', False);
        Dummy := MkButton(H, ID_ODEF, 192, 10, 100, Acc('Par d^efaut'), False);
        Dummy := MkButton(H, ID_OHELP, 330, 10, 134, 'Aide de COBOLC', False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 240, Hh - 258, 'Pile (/STACK:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 202, Acc('R^epertoires (/I:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 176, Acc('Ex^ecutable (/O:) :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 150, Acc('Limite d''erreurs :'), CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 124, 'Autres options :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 98, 'Compilateur :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 72, Acc('R^epertoires s^epar^es par des ; - Ex^ecutable vide :'), CLR_DARKGRAY);
        DlgText(Hps, Hh, 12, Hh - 56, Acc('nom du source. Compilateur vide : EDI, C:\ puis PATH.'),
                CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : OptClose(True);
        ID_ODEF : OptFill(H, True);
        ID_OHELP : ShowTextWin('Le compilateur COBOLC', 'OPT');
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
  OptFr := OpenBox('CBOPTS', 'Options du compilateur COBOL (COBOLC)', 480, 400, Cl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OINC));
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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

Procedure MItem(Style, Attr, Id : LongInt; S : String);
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
Var W : LongInt;
Begin
  { Fichier, Encodage : le source actif }
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_STOP, MIA_DISABLED, Not CompBusy);
  MenuAttr(CM_VTOOL, MIA_CHECKED, ShowTool);
  MenuAttr(CM_VSTATUS, MIA_CHECKED, ShowStatus);
  MenuAttr(CM_VLINES, MIA_CHECKED, ShowLines);
  MenuAttr(CM_TOS2, MIA_CHECKED, Target = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, Target = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, Target = TG_DOS);
  MenuAttr(CM_PAUSE, MIA_CHECKED, OptPause);
  MenuAttr(CM_PADD, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PADDF, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PREMOVE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PFILES, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PCLOSE, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_PMAIN, MIA_DISABLED, ProjName = '');
  MenuAttr(CM_VRULER, MIA_CHECKED, ShowRuler);
  MenuAttr(CM_AUTOUP, MIA_CHECKED, OptUpper);
  FmtState;
End;

Var FmtShown : LongInt;                { coche Format libre affichee (-1 : inconnue) }

{ coche de Outils, Format libre : celle du source actif }
Procedure FmtState;
Var W, F : LongInt;
Begin
  W := CodeWin;
  F := 0;
  If (W >= 0) And Wins[W].Free Then F := 1;
  If F = FmtShown Then Exit;
  FmtShown := F;
  MenuAttr(CM_FREEFMT, MIA_CHECKED, F = 1);
End;

{ barre de menus a la facon d'OS/2 : Fichier, Edition, Recherche, Projet,
  Compiler, Executer, Outils, Fenetre, Aide (neuf menus : la barre tient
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
  If N > 8 Then N := 8;
  For K := 1 To N Do MItem(MIS_TEXT, 0, CM_TPL0 + K - 1, TplName(K));
  MenuClose(H2, N);
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, CM_SAMPLES, 'E~xemples...');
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
  MItem(MIS_TEXT, 0, CM_COMMENT, 'Co~mmenter (* ou *>)' + Chr(9) + 'Ctrl+K');
  MItem(MIS_TEXT, 0, CM_UNCOMMENT, Acc('~D^ecommenter') + Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, CM_INDENT, '~Indenter' + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, CM_UNINDENT, Acc('D^esi~ndenter') + Chr(9) + 'Maj+Tab');
  MSep;
  MItem(MIS_TEXT, 0, CM_KWCASE, 'Mots en MA~JUSCULES');
  MItem(MIS_TEXT, 0, CM_RENUM, Acc('N~um^eroter (colonnes 1-6)'));
  MItem(MIS_TEXT, 0, CM_UNNUM, Acc('~Effacer la num^erotation'));
  MenuClose(H1, 17);
  { Recherche }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 250, '~Recherche');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, 'Rechercher le ~suivant' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_REPLACE, 'Re~mplacer...' + Chr(9) + 'Ctrl+H');
  MSep;
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MItem(MIS_TEXT, 0, CM_PARALIST, Acc('Aller ^a un ~paragraphe...') + Chr(9) + 'Ctrl+P');
  MItem(MIS_TEXT, 0, CM_MATCH, Acc('Parenth^gse ~correspondante') + Chr(9) + 'Ctrl+B');
  MSep;
  MItem(MIS_TEXT, 0, CM_PLAN, 'P~lan du programme' + Chr(9) + 'F11');
  MItem(MIS_TEXT, 0, CM_GODEF, Acc('~D^efinition') + Chr(9) + 'F12');
  MItem(MIS_TEXT, 0, CM_COPYBK, 'Livre de c~opie (COPY)' + Chr(9) + 'Maj+F12');
  MenuClose(H1, 11);
  { Projet }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Projet');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_PNEW, '~Nouveau projet...');
  MItem(MIS_TEXT, 0, CM_POPEN, 'Ou~vrir un projet...');
  MItem(MIS_TEXT, 0, CM_PADD, '~Ajouter le fichier actif');
  MItem(MIS_TEXT, 0, CM_PADDF, 'Ajouter des ~fichiers...');
  MItem(MIS_TEXT, 0, CM_PREMOVE, '~Retirer le fichier actif');
  MItem(MIS_TEXT, 0, CM_PMAIN, Acc('Fichier actif = ~principal'));
  MItem(MIS_TEXT, 0, CM_PFILES, 'Fichiers du pro~jet...');
  MItem(MIS_TEXT, 0, CM_PCLOSE, 'F~ermer le projet');
  MenuClose(H1, 8);
  { Compiler }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, '~Compiler');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COMPILE, '~Compiler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_COMPALL, 'Compiler ~tout');
  MSep;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_TGTMENU, 'Ci~ble');
  H2 := MenuOpen;
  MItem(MIS_TEXT, ChkA(Target = TG_OS2), CM_TOS2, '~OS/2 (LX)');
  MItem(MIS_TEXT, ChkA(Target = TG_WIN), CM_TWIN, '~Windows (PE)');
  MItem(MIS_TEXT, ChkA(Target = TG_DOS), CM_TDOS, '~DOS (MZ)');
  MenuClose(H2, 3);
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options du compilateur...');
  MSep;
  MItem(MIS_TEXT, MIA_DISABLED, CM_STOP, Acc('~Arr^xter') + Chr(9) + Acc('^Echap'));
  MSep;
  MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
  MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
  MSep;
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MenuClose(H1, 13);
  { Executer }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 550, Acc('E~x^ecuter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_PARAMS, Acc('~Param^gtres d''ex^ecution...'));
  MSep;
  MItem(MIS_TEXT, ChkA(OptPause), CM_PAUSE, Acc('P~ause apr^gs l''ex^ecution'));
  MenuClose(H1, 4);
  { Outils }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_VMSG, Acc('Fen^xtre ~Messages'));
  MItem(MIS_TEXT, ChkA(ShowTool), CM_VTOOL, '~Barre d''outils');
  MItem(MIS_TEXT, ChkA(ShowStatus), CM_VSTATUS, Acc('Barre d''^e~tat'));
  MItem(MIS_TEXT, ChkA(ShowLines), CM_VLINES, Acc('~Num^eros de ligne'));
  MItem(MIS_TEXT, ChkA(ShowRuler), CM_VRULER, Acc('~R^egle des colonnes (7, 8, 12, 72)'));
  MSep;
  MItem(MIS_TEXT, 0, CM_FREEFMT, 'Format ~libre (source actif)');
  MItem(MIS_TEXT, ChkA(OptUpper), CM_AUTOUP, '~Majuscules automatiques');
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, Acc('~Options (cible, format, r^epertoires)...'));
  MenuClose(H1, 10);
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
  MItem(MIS_TEXT, 0, CM_HELP, '~Aide de Cobol Developer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_LANG, '~Langage COBOL (structure, format)');
  MItem(MIS_TEXT, 0, CM_ATTRS, '~Clauses et PICTURE');
  MItem(MIS_TEXT, 0, CM_PRAGMAS, '~Verbes');
  MItem(MIS_TEXT, 0, CM_LIBS, Acc('~Fonctions intrins^gques'));
  MItem(MIS_TEXT, 0, CM_HELPOPT, 'C~ompilateur COBOLC (options)');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Cobol Developer...');
  MenuClose(H1, 10);
  MenuClose(H0, 9);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
  BuildRecentMenu;
  UpdateWinMenu;
End;

Procedure SetTarget(T : LongInt);
Begin
  Target := T;
  MenuAttr(CM_TOS2, MIA_CHECKED, T = TG_OS2);
  MenuAttr(CM_TWIN, MIA_CHECKED, T = TG_WIN);
  MenuAttr(CM_TDOS, MIA_CHECKED, T = TG_DOS);
  StatusMsg := 'Cible : ' + TargetName(T);
  Redraw;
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
    MItem(MIS_TEXT, 0, CM_NEXTERR, 'Erreur ~suivante' + Chr(9) + 'F8');
    MItem(MIS_TEXT, 0, CM_PREVERR, Acc('Erreur ~pr^ec^edente') + Chr(9) + 'Maj+F8');
    MSep;
    MItem(MIS_TEXT, 0, CM_MSGCLR, '~Effacer les messages');
    N := 7;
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
    MItem(MIS_TEXT, 0, CM_MATCH, Acc('Parenth^gse co~rrespondante') + Chr(9) + 'Ctrl+B');
    MItem(MIS_TEXT, 0, CM_GODEF, Acc('Aller ^a la d^e~finition') + Chr(9) + 'F12');
    MItem(MIS_TEXT, 0, CM_COPYBK, 'Livre de co~pie' + Chr(9) + 'Maj+F12');
    MSep;
    MItem(MIS_TEXT, 0, CM_FIND, 'Rec~hercher...' + Chr(9) + 'Ctrl+F');
    MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
    MSep;
    MItem(MIS_TEXT, 0, CM_COMPILE, 'Compil~er' + Chr(9) + 'F9');
    MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
    MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
    N := 18;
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
  LAdd(Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, ^Echap arr^xter COBOLC, ') +
       Acc('F8 / Maj+F8 erreur suivante / pr^ec^edente. '));
  LAdd(Acc('Ctrl+Z annuler, Ctrl+Y r^etablir, Ctrl+X/C/V presse-papiers, Ctrl+A tout s^electionner, ') +
       Acc('Ctrl+F rechercher, F3 suivant, Ctrl+H remplacer, Ctrl+G aller ^a la ligne. '));
  LAdd(Acc('Ctrl+K commenter (* en colonne 7, *> en format libre), Ctrl+U d^ecommenter, Tab : colonnes 8, 12 ') +
       Acc('puis de 4 en 4, Maj+Tab d^esindenter, Ctrl+B parenth^gse correspondante, Ins insertion/refrappe. '));
  LAdd(Acc('Ctrl+P aller ^a un paragraphe, F11 plan du programme, F12 d^efinition (paragraphe, donn^ee, ') +
       Acc('COPY, CALL), Maj+F12 livre de copie de la ligne. '));
  LAdd(Acc('Bouton 2 ou Maj+F10 : menu contextuel.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Outils propres au COBOL : nom de fichier d'un programme, plan,        }
{ paragraphes, definitions, livres de copie, majuscules, numerotation   }
{ ==================================================================== }

{ le nom (mot COBOL) qui commence en K dans S (blancs sautes) }
Function NameAt(Const S : String; K : LongInt) : String;
Var J : LongInt;
Begin
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And IsIdCh(S[J]) Do Inc(J);
  NameAt := Copy(S, K, J - K);
End;

{ fenetre de source la plus haute (ni Messages, ni aide, ni plan) }
Function CodeWin : LongInt;
Var K, W : LongInt;
Begin
  CodeWin := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') Then
    Begin
      CodeWin := W;
      Exit;
    End;
  End;
End;

{ nom de fichier propose pour le document W : PROGRAM-ID. PAIE. ->
  PAIE.CBL ; un livre de copie (pas de PROGRAM-ID, un article 01 NOM) ->
  NOM.CPY (8 caracteres au plus : noms 8.3 d'OS2-Zero ; les guillemets
  d'un PROGRAM-ID "Nom" sont retires) }
Function UnitFileName(W : LongInt) : String;
Var K, St : LongInt; S, T, Nm, W1 : String;
Begin
  UnitFileName := 'SANSNOM' + IStr(Wins[W].Untitled) + '.CBL';
  St := InitSt(W);
  Nm := '';
  For K := 0 To MinI(Wins[W].NLines, 300) - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    St := LexLine(S, St, False);
    If T = '' Then Continue;
    W1 := WordN(T, 1);
    If W1 = 'PROGRAM-ID' Then
    Begin
      Nm := WordN(T, 2);
      If Nm = '' Then
      Begin
        { PROGRAM-ID. "Nom". : le nom est un litteral }
        Nm := UpStr(S);
        Nm := Copy(Nm, Pos('PROGRAM-ID', Nm) + 10, 255);
        While (Nm <> '') And Not IsIdCh(Nm[1]) Do Delete(Nm, 1, 1);
        Nm := NameAt(Nm, 1);
      End;
      If Nm <> '' Then UnitFileName := UpStr(Copy(Nm, 1, 8)) + '.CBL';
      Exit;
    End;
    If (W1 = '01') And (DocModKind(W) = MD_COPY) Then
    Begin
      Nm := WordN(T, 2);
      If Nm <> '' Then UnitFileName := UpStr(Copy(Nm, 1, 8)) + '.CPY';
      Exit;
    End;
  End;
End;

{ --- plan du programme ---
  ScanOutline parcourt le source W et range dans Out* les elements du
  plan : programmes (PROGRAM-ID), divisions, sections, paragraphes de la
  PROCEDURE DIVISION, FD et SD, articles de niveau 01 et 77 de la DATA
  DIVISION, COPY (livres de copie). }
Var
  OutLn : Array[0..MAXPLAN - 1] Of LongInt;
  OutKd : Array[0..MAXPLAN - 1] Of Byte;
  OutDp : Array[0..MAXPLAN - 1] Of Byte;     { niveau d'indentation }
  OutTx : Array[0..MAXPLAN - 1] Of String[60];
  OutN : LongInt;

Procedure OutAdd(L, Kd, Dp : LongInt; Tx : String);
Begin
  If OutN >= MAXPLAN Then Exit;
  OutLn[OutN] := L; OutKd[OutN] := Kd; OutDp[OutN] := Dp; OutTx[OutN] := Copy(Tx, 1, 60);
  Inc(OutN);
End;

{ nom du livre de copie de la ligne S (etat St) : le mot ou le litteral qui
  suit COPY (sans le point final) ; '' : pas de COPY }
Function CopyNameOf(S : String; St : LongInt) : String;
Var K, J, N : LongInt; R : String; Q : Char;
Begin
  CopyNameOf := '';
  Dummy := LexLine(S, St, True);
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    If (Col[K] = C_KW) And (UpCase(S[K]) = 'C') And (UpStr(Copy(S, K, 4)) = 'COPY') And
       ((K = 1) Or Not IsIdCh(S[K - 1])) And ((K + 4 > N) Or Not IsIdCh(S[K + 4])) Then
    Begin
      J := K + 4;
      While (J <= N) And (S[J] = ' ') Do Inc(J);
      If J > N Then Exit;
      If (S[J] = '"') Or (S[J] = '''') Then
      Begin
        Q := S[J];
        R := Copy(S, J + 1, 255);
        If Pos(Q, R) > 0 Then R := Copy(R, 1, Pos(Q, R) - 1);
      End
      Else
      Begin
        R := '';
        While (J <= N) And (S[J] <> ' ') And (S[J] <> '.') Do
        Begin
          R := R + S[J];
          Inc(J);
        End;
      End;
      CopyNameOf := Trim(R);
      Exit;
    End;
    Inc(K);
  End;
End;

Procedure ScanOutline(W : LongInt);
Var K, St, Dp, Sec, DivN : LongInt; S, T, W1, W2 : String; InProc, InData, InFd : Boolean;
Begin
  OutN := 0;
  If W < 0 Then Exit;
  St := InitSt(W);
  InProc := False; InData := False; InFd := False;
  Sec := 0; DivN := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    T := CodeOfSt(S, St);
    If T <> '' Then
    Begin
      W1 := WordN(T, 1); W2 := WordN(T, 2);
      If W1 = 'PROGRAM-ID' Then
      Begin
        W2 := Trim(Copy(T, Pos('PROGRAM-ID', T) + 10, 255));
        While (W2 <> '') And ((W2[1] = '.') Or (W2[1] = ' ')) Do Delete(W2, 1, 1);
        W2 := NameAt(W2, 1);
        If W2 = '' Then W2 := '(litt' + #130 + 'ral)';
        OutAdd(K, PK_PROG, 0, 'PROGRAM-ID ' + W2);
        InProc := False; InData := False; Sec := 0;
      End
      Else If IsDivHead(T) Then
      Begin
        OutAdd(K, PK_DIV, 1, W1 + ' DIVISION');
        InProc := W1 = 'PROCEDURE';
        InData := W1 = 'DATA';
        InFd := False;
        Sec := 0;
        Inc(DivN);
      End
      Else If IsSectHead(T) Then
      Begin
        OutAdd(K, PK_SECT, 2, W1 + ' SECTION');
        Sec := 1;
        InFd := False;
      End
      Else If (W1 = 'END') And (W2 = 'PROGRAM') Then
        OutAdd(K, PK_PROG, 0, 'END PROGRAM ' + WordN(T, 3))
      Else If InProc And IsParaHead(T) And ((St And ST_FREE) <> 0) Or (InProc And IsParaHead(T) And
              (CodeCol(W, K) < COL_B - 1)) Then
        OutAdd(K, PK_PARA, 2 + Sec, W1)
      Else If InData And ((W1 = 'FD') Or (W1 = 'SD') Or (W1 = 'RD')) Then
      Begin
        OutAdd(K, PK_FILE, 3, W1 + ' ' + W2);
        InFd := True;
      End
      Else If InData And ((W1 = '01') Or (W1 = '1') Or (W1 = '77')) And (W2 <> '') Then
      Begin
        If InFd Then Dp := 4 Else Dp := 3;
        If W1 = '77' Then Dp := 3;
        OutAdd(K, PK_DATA, Dp, W1 + ' ' + W2);
      End;
      If (Pos('COPY', T) > 0) Then
      Begin
        W2 := CopyNameOf(S, St);
        If W2 <> '' Then
        Begin
          If InProc Then Dp := 3 Else Dp := 4;
          OutAdd(K, PK_COPY, Dp, 'COPY ' + W2);
        End;
      End;
    End;
    St := LexLine(S, St, False);
  End;
End;

{ remplir la fenetre Plan PlanWin d'apres le source W }
Procedure FillPlan(W : LongInt);
Var K, L : LongInt; S : String;
Begin
  ScanOutline(W);
  UndoOff := True;
  While Wins[PlanWin].NLines > 0 Do DocDel(PlanWin, Wins[PlanWin].NLines - 1);
  PlanN := 0;
  L := 0;
  For K := 0 To OutN - 1 Do
  Begin
    S := IStr(OutLn[K] + 1);
    While Length(S) < 5 Do S := ' ' + S;
    S := S + ' ' + Spaces(OutDp[K] * 2) + OutTx[K];
    If Not DocIns(PlanWin, L, S) Then Break;
    PlanLn[L] := OutLn[K];
    PlanKd[L] := OutKd[K];
    Inc(L);
  End;
  PlanN := L;
  If L = 0 Then If DocIns(PlanWin, 0, Acc('(aucune division, section ni paragraphe)')) Then ;
  UndoOff := False;
  Wins[PlanWin].Modified := False;
  Wins[PlanWin].CY := 0; Wins[PlanWin].CX := 0; Wins[PlanWin].TopL := 0; Wins[PlanWin].LeftC := 0;
  Wins[PlanWin].SelOn := False;
  PlanSrc := W;
  If Wins[W].FileName <> '' Then Wins[PlanWin].Caption := 'Plan - ' + NameOf(Wins[W].FileName)
  Else Wins[PlanWin].Caption := 'Plan - SANSNOM' + IStr(Wins[W].Untitled) + '.CBL';
End;

{ F11 : fenetre Plan du source actif (refaite a chaque appel), a droite
  de la zone de travail ; la ligne du plan la plus proche du curseur est
  choisie }
Procedure ShowPlan;
Var W, P, K, Wd : LongInt;
Begin
  W := CodeWin;
  If (TopWin = PlanWin) And (PlanWin >= 0) And (PlanSrc >= 0) And Wins[PlanSrc].Used Then W := PlanSrc;
  If W < 0 Then
  Begin
    StatusMsg := Acc('Aucun source COBOL ouvert : pas de plan.');
    RedrawStatus;
    Exit;
  End;
  If PlanWin < 0 Then
  Begin
    P := NewFilledDoc(256);
    If P < 0 Then Exit;
    PlanWin := P;
    Wins[P].Caption := 'Plan';
    Wins[P].ReadOnly := True;
    If Not Wins[P].Max Then
    Begin
      Wd := MinI(CW, 36 * CHW + 2 * BRD + SBW);
      Wins[P].X := MaxI(0, CW - Wd);
      Wins[P].Y := 0;
      Wins[P].W := Wd;
      Wins[P].H := AreaH;
    End;
  End;
  FillPlan(W);
  { element qui contient la ligne du curseur du source }
  P := 0;
  For K := 0 To PlanN - 1 Do
    If PlanLn[K] <= Wins[W].CY Then P := K;
  Wins[PlanWin].CY := P;
  Wins[PlanWin].SelOn := True;
  Wins[PlanWin].SAY := P; Wins[PlanWin].SAX := 0;
  Wins[PlanWin].CX := LineLen(PlanWin, P);
  Activate(PlanWin);
  ShowCursor(PlanWin);
  UpdateWinMenu;
  StatusMsg := IStr(PlanN) + Acc(' ^el^ement(s) : double clic ou Entr^ee pour y aller, F11 pour refaire');
  Redraw;
End;

{ Entree ou double clic dans le plan : aller a la ligne du source }
Procedure PlanGo(L : LongInt);
Var W : LongInt; S : String;
Begin
  If (PlanWin < 0) Or (L < 0) Or (L >= PlanN) Then Exit;
  W := PlanSrc;
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Or (Wins[W].Caption <> '') Then
  Begin
    StatusMsg := Acc('Le source de ce plan est ferm^e (F11 refait le plan).');
    RedrawStatus;
    Exit;
  End;
  Activate(W);
  S := GetLine(W, PlanLn[L]);
  GotoLineCol(W, PlanLn[L] + 1, IndentOf(S) + 1);
End;

{ Ctrl+P : liste des sections et paragraphes du source actif }

Procedure ParaDlg;
Var Cl, K, W : LongInt; S : String;
Begin
  W := CodeWin;
  If W < 0 Then
  Begin
    StatusMsg := Acc('Aucun source COBOL ouvert.');
    RedrawStatus;
    Exit;
  End;
  ScanOutline(W);
  CloseDlg;
  DlgMode := DM_PARAS;
  ParaSrc := W;
  DlgFr := OpenBox('CBLIST', Acc('Aller ^a un paragraphe - ') + DocTitle(W), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 0 To OutN - 1 Do
    If (OutKd[K] = PK_PARA) Or (OutKd[K] = PK_SECT) Or (OutKd[K] = PK_DIV) Or (OutKd[K] = PK_PROG) Then
    Begin
      S := OutTx[K];
      If OutKd[K] = PK_PARA Then S := '    ' + S Else If OutKd[K] = PK_SECT Then S := '  ' + S;
      S := S + '  (ligne ' + IStr(OutLn[K] + 1) + ')';
      ListAdd(S);
      DlgItems[DlgNItems - 1] := IStr(OutLn[K]);
      If (OutLn[K] <= Wins[W].CY) Then Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, DlgNItems - 1, 1);
    End;
  If DlgNItems = 0 Then ListAdd(Acc('(aucun paragraphe)'));
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z('Aller'));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ --- livres de copie et sous-programmes --- }

{ repertoires ou chercher un livre de copie : celui du source, puis ceux
  des Options (/I:) ; Idx 0, 1, 2... ; '' : plus de repertoire }
Function SearchDir(Src : String; Idx : LongInt) : String;
Var D, T : String; K, N : LongInt;
Begin
  SearchDir := '';
  If Idx = 0 Then
  Begin
    If Src <> '' Then SearchDir := DirOf(Src)
    Else If DlgDir <> '' Then SearchDir := DlgDir
    Else SearchDir := WorkDir;
    Exit;
  End;
  D := Trim(OptInc);
  N := 0;
  While D <> '' Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ';') And (D[K] <> ',') Do Inc(K);
    T := Trim(Copy(D, 1, K - 1));
    D := Trim(Copy(D, K + 1, 255));
    If T = '' Then Continue;
    Inc(N);
    If N = Idx Then
    Begin
      If T[Length(T)] <> '\' Then T := T + '\';
      SearchDir := T;
      Exit;
    End;
  End;
End;

{ fichier du livre de copie (ou du sous-programme, Prog) Nm cite par le
  source Src : NOM tel quel, puis NOM.CPY, NOM.CBL, NOM.COB (Prog :
  NOM.CBL, NOM.COB) dans le repertoire du source puis les repertoires
  /I: ; un document ouvert de ce nom compte aussi ; '' : introuvable }
Function FindCopyFile(Src, Nm : String; Prog : Boolean) : String;
Var K, E, W, NX : LongInt; D, F : String; X : Array[1..4] Of String[4];
Begin
  FindCopyFile := '';
  Nm := Trim(Nm);
  If Nm = '' Then Exit;
  If (Pos(':', Nm) > 0) Or (Nm[1] = '\') Then
  Begin
    If FileExists(Nm) Then FindCopyFile := FullPath(Nm);
    Exit;
  End;
  If HasExt(Nm) Then
  Begin
    NX := 1; X[1] := '';
  End
  Else If Prog Then
  Begin
    NX := 2; X[1] := '.CBL'; X[2] := '.COB';
  End
  Else
  Begin
    NX := 4; X[1] := '.CPY'; X[2] := '.CBL'; X[3] := '.COB'; X[4] := '';
  End;
  For K := 0 To 8 Do
  Begin
    D := SearchDir(Src, K);
    If D = '' Then Break;
    For E := 1 To NX Do
    Begin
      F := FullPath(D + Nm + X[E]);
      If FileExists(F) Then
      Begin
        FindCopyFile := F;
        Exit;
      End;
    End;
  End;
  { document ouvert (non enregistre ailleurs) de ce nom }
  For W := 0 To MAXWIN - 1 Do
    If Wins[W].Used And (Wins[W].Kind = WK_EDIT) And (Wins[W].Caption = '') And (Wins[W].FileName <> '') Then
    Begin
      F := UpStr(NameOf(Wins[W].FileName));
      If (F = UpStr(Nm)) Or (UpStr(ChangeExt(F, '')) = UpStr(Nm)) Then
        If (Prog And IsCobSrc(F)) Or (Not Prog And IsCobFile(F)) Then
        Begin
          FindCopyFile := Wins[W].FileName;
          Exit;
        End;
    End;
End;

{ ouvrir le livre de copie Nm cite par le document W }
Function OpenCopy(W : LongInt; Nm : String; Prog : Boolean) : Boolean;
Var F : String; N : LongInt;
Begin
  OpenCopy := False;
  F := FindCopyFile(Wins[W].FileName, Nm, Prog);
  If F = '' Then
  Begin
    If Prog Then
      StatusMsg := Acc('Sous-programme introuvable : ') + Nm + Acc('.CBL / .COB (r^epertoire du source et /I:)')
    Else
      StatusMsg := Acc('Livre de copie introuvable : ') + Nm + Acc(' (.CPY, .CBL, .COB ; r^epertoire du source et /I:)');
    RedrawStatus;
    Exit;
  End;
  N := OpenDoc(F, False);
  If N < 0 Then Exit;
  If Prog Then StatusMsg := 'Sous-programme : ' + F Else StatusMsg := 'Livre de copie : ' + F;
  Redraw;
  OpenCopy := True;
End;

{ Maj+F12 : livre de copie de la ligne du curseur (ou de la ligne de
  COPY qui la precede dans la meme phrase) }
Procedure OpenCopybook;
Var W, L : LongInt; Nm : String;
Begin
  W := CodeWin;
  If W < 0 Then Exit;
  Nm := '';
  L := Wins[W].CY;
  While (L >= 0) And (L > Wins[W].CY - 3) And (Nm = '') Do
  Begin
    Nm := CopyNameOf(GetLine(W, L), StateAt(W, L));
    Dec(L);
  End;
  If Nm = '' Then
  Begin
    StatusMsg := Acc('Pas de COPY sur cette ligne (COPY NOM. : Maj+F12 ouvre NOM.CPY)');
    RedrawStatus;
    Exit;
  End;
  If OpenCopy(W, Nm, False) Then ;
End;

{ nom du sous-programme d'un CALL "NOM" de la ligne S (litteral) ; '' :
  pas de CALL avec un litteral }
Function CallNameOf(S : String; St : LongInt) : String;
Var K, J : LongInt; Q : Char; R : String;
Begin
  CallNameOf := '';
  Dummy := LexLine(S, St, True);
  For K := 1 To Length(S) - 4 Do
    If (Col[K] = C_KW) And (UpStr(Copy(S, K, 4)) = 'CALL') And ((K = 1) Or Not IsIdCh(S[K - 1])) And
       Not IsIdCh(S[K + 4]) Then
    Begin
      J := K + 4;
      While (J <= Length(S)) And (S[J] = ' ') Do Inc(J);
      If (J <= Length(S)) And ((S[J] = '"') Or (S[J] = '''')) Then
      Begin
        Q := S[J];
        R := Copy(S, J + 1, 255);
        If Pos(Q, R) > 0 Then R := Copy(R, 1, Pos(Q, R) - 1);
        CallNameOf := Trim(R);
      End;
      Exit;
    End;
End;

{ la ligne de code T (en majuscules) definit-elle le nom Wd ? paragraphe
  ou section (Proc), donnee (niveau Wd), FD, SD, SELECT }
Function DefinesName(Const T, Wd : String; Proc : Boolean) : Boolean;
Var W1, W2 : String;
Begin
  DefinesName := False;
  If T = '' Then Exit;
  W1 := WordN(T, 1);
  W2 := WordN(T, 2);
  If Proc And (W1 = Wd) And (IsParaHead(T) Or IsSectHead(T)) Then DefinesName := True
  Else If (W2 = Wd) And AllDigits(W1) And (Length(W1) <= 2) Then DefinesName := True
  Else If (W2 = Wd) And ((W1 = 'FD') Or (W1 = 'SD') Or (W1 = 'RD') Or (W1 = 'SELECT')) Then DefinesName := True
  Else If (W1 = 'SELECT') And (W2 = 'OPTIONAL') And (WordN(T, 3) = Wd) Then DefinesName := True
  Else If (W1 = Wd) And IsSectHead(T) Then DefinesName := True;
End;

{ ligne (0 = premiere) de la definition de Wd dans le document W (-1) }
Function FindDefIn(W : LongInt; Const Wd : String) : LongInt;
Var K, St : LongInt; S : String;
Begin
  FindDefIn := -1;
  St := InitSt(W);
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    If DefinesName(CodeOfSt(S, St), Wd, (St And ST_PROC) <> 0) Then
    Begin
      FindDefIn := K;
      Exit;
    End;
    St := LexLine(S, St, False);
  End;
End;

{ ligne de la definition de Wd dans le fichier N (non ouvert) ; -1 }
Function FindDefFile(N : String; Const Wd : String) : LongInt;
Var K, St : LongInt; S : String;
Begin
  FindDefFile := -1;
  If Not ROpen(N) Then Exit;
  DetReset;
  St := ST_NORMAL;
  K := 0;
  While (K < 20000) And RLine(S) Do
  Begin
    S := ExpandTabs(S);
    If Not DetDone Then
    Begin
      DetFeed(S);
      If DetFree Then St := St Or ST_FREE;
    End;
    If DefinesName(CodeOfSt(S, St), Wd, (St And ST_PROC) <> 0) Then
    Begin
      FindDefFile := K;
      Break;
    End;
    St := LexLine(S, St, False);
    Inc(K);
  End;
  RClose;
End;

Procedure GoDefLine(W, L : LongInt; Const Wd : String);
Var S : String; P : LongInt;
Begin
  Activate(W);
  S := UpStr(GetLine(W, L));
  P := Pos(Wd, S);
  If P = 0 Then P := IndentOf(S) + 1;
  GotoLineCol(W, L + 1, P);
  StatusMsg := Acc('D^efinition de ') + Wd + ' : ' + DocTitle(W) + ', ligne ' + IStr(L + 1);
  RedrawStatus;
End;

{ F12 : aller a la definition du mot sous le curseur ; sur COPY NOM : le
  livre de copie ; sur CALL "NOM" : le source du sous-programme }
Procedure GoDefinition;
Var W, L, K, J, St, N : LongInt; Wd, S, Nm, F : String;
Begin
  W := CodeWin;
  If W < 0 Then
  Begin
    StatusMsg := Acc('Aucun source COBOL actif.');
    RedrawStatus;
    Exit;
  End;
  S := GetLine(W, Wins[W].CY);
  St := StateAt(W, Wins[W].CY);
  Wd := UpStr(WordAt(W, False));
  { CALL "NOM" : le curseur sur la ligne du CALL }
  Nm := CallNameOf(S, St);
  If (Nm <> '') And ((Wd = 'CALL') Or (Pos(UpStr(Nm), Wd) > 0) Or (Wd = UpStr(Nm)) Or (Wd = '')) Then
  Begin
    If OpenCopy(W, Nm, True) Then ;
    Exit;
  End;
  { COPY NOM }
  Nm := CopyNameOf(S, St);
  If (Nm <> '') And ((Wd = 'COPY') Or (Pos(Wd, UpStr(Nm)) > 0) Or (Wd = '')) Then
  Begin
    If OpenCopy(W, Nm, False) Then ;
    Exit;
  End;
  If (Wd = '') Or AllDigits(Wd) Then
  Begin
    StatusMsg := Acc('Placez le curseur sur un nom de paragraphe, de section ou de donn^ee.');
    RedrawStatus;
    Exit;
  End;
  If IsCobKw(Wd) Or IsFig(Wd) Then
  Begin
    StatusMsg := Wd + Acc(' est un mot r^eserv^e du COBOL (F1 : aide, Langage COBOL).');
    RedrawStatus;
    Exit;
  End;
  { le source, puis les autres fenetres de source }
  L := FindDefIn(W, Wd);
  If L >= 0 Then
  Begin
    GoDefLine(W, L, Wd);
    Exit;
  End;
  For K := 0 To MAXWIN - 1 Do
    If (K <> W) And Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption = '') Then
    Begin
      L := FindDefIn(K, Wd);
      If L >= 0 Then
      Begin
        GoDefLine(K, L, Wd);
        Exit;
      End;
    End;
  { les livres de copie cites par COPY dans le source }
  St := InitSt(W);
  For J := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, J);
    If Pos('COPY', UpStr(S)) > 0 Then
    Begin
      Nm := CopyNameOf(S, St);
      If Nm <> '' Then
      Begin
        F := FindCopyFile(Wins[W].FileName, Nm, False);
        If (F <> '') And (FindDoc(F) < 0) Then
        Begin
          L := FindDefFile(F, Wd);
          If L >= 0 Then
          Begin
            N := OpenDoc(F, True);
            If N >= 0 Then GoDefLine(N, L, Wd);
            Exit;
          End;
        End;
      End;
    End;
    St := LexLine(S, St, False);
  End;
  StatusMsg := Acc('D^efinition de ') + Wd + Acc(' introuvable (source, fen^xtres ouvertes, livres de copie)');
  RedrawStatus;
End;

{ Edition, Mots en MAJUSCULES : tout le code passe en majuscules (pas les
  litteraux, les commentaires, les zones de numerotation et
  d'identification) ; une seule action pour Annuler ; rend le nombre de
  lignes changees }
Function KwUpper(W : LongInt) : LongInt;
Var K, J, N, St, St2 : LongInt; S, T : String;
Begin
  KwUpper := 0;
  If (W < 0) Or Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  N := 0;
  St := InitSt(W);
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    St2 := LexLine(S, St, True);
    T := S;
    For J := 1 To Length(T) Do
      If (T[J] >= 'a') And (T[J] <= 'z') And (Col[J] <> C_STR) And (Col[J] <> C_CMT) And (Col[J] <> C_SEQ) And
         (Col[J] <> C_PRAG) Then T[J] := UpCase(T[J]);
    If T <> S Then
    Begin
      SetLine(W, K, T);
      Inc(N);
    End;
    St := St2;
  End;
  KwUpper := N;
End;

{ Edition, Numeroter : colonnes 1-6 = 000010, 000020... (format fixe) ;
  Effacer la numerotation : colonnes 1-6 en blanc ; les lignes en format
  libre ne sont pas touchees ; rend le nombre de lignes changees }
Function Renumber(W : LongInt; On : Boolean) : LongInt;
Var K, N, Q : LongInt; S, T, D : String;
Begin
  Renumber := 0;
  If (W < 0) Or Not CanEdit(W) Then Exit;
  UndoBegin(W, False);
  N := 0; Q := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    If FreeAt(W, K) Then Continue;
    S := GetLine(W, K);
    If On Then
    Begin
      Inc(Q);
      D := IStr(Q * 10);
      While Length(D) < 6 Do D := '0' + D;
      If Length(S) + 6 > MAXLEN Then Continue;
      T := D + Copy(PadTo(S, 6), 7, 255);
    End
    Else
    Begin
      If Length(S) <= 6 Then T := ''
      Else T := '      ' + Copy(S, 7, 255);
      T := TrimR(T);
    End;
    If T <> S Then
    Begin
      SetLine(W, K, T);
      Inc(N);
    End;
  End;
  Renumber := N;
End;

{ ==================================================================== }
{ Fichiers et projets : commandes                                       }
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
    Else D := D + UnitFileName(W);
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

{ ouvrir un source ou un projet (.CBP) ; un document vide sans nom et non
  modifie laisse sa place }
Procedure OpenAny(N : String);
Var W, K : LongInt;
Begin
  N := Trim(N);
  If N = '' Then Exit;
  If ExtOf(N) = '.CBP' Then
  Begin
    If Not ProjLoad(N) Then Exit;
    AddRecent(ProjName);
    For K := 1 To ProjN Do
      If K <= 8 Then If OpenDoc(ProjF[K], True) >= 0 Then ;
    If ProjN > 0 Then
    Begin
      W := FindDoc(ProjF[1]);
      If W >= 0 Then Activate(W);
    End;
    MenuStates;
    StatusMsg := 'Projet ' + NameOf(ProjName) + ' : ' + IStr(ProjN) + ' fichier(s), cible ' + TargetName(Target);
    Redraw;
    Exit;
  End;
  W := TopWin;
  If (NZ = 1) And (W >= 0) And (Wins[W].Kind = WK_EDIT) And (Wins[W].FileName = '') And (Wins[W].Caption = '') And
     Not Wins[W].Modified And (Wins[W].NLines <= 1) And (LineLen(W, 0) = 0) Then
  Begin
    If OpenDoc(N, False) >= 0 Then CloseWinNow(W);
  End
  Else If OpenDoc(N, False) >= 0 Then ;
End;

Procedure ProjNewNamed(N : String);
Var W : LongInt; D : String;
Begin
  If Not HasExt(N) Then N := N + '.CBP';
  W := SrcWin;
  If (W >= 0) And (Wins[W].FileName <> '') Then D := DirOf(Wins[W].FileName) Else D := DlgDir;
  If (Length(N) < 2) Or ((N[2] <> ':') And (N[1] <> '\')) Then N := D + N;
  N := FullPath(N);
  ProjName := N; ProjN := 0; ProjOut := ''; ProjMain := '';
  If (W >= 0) And (Wins[W].FileName <> '') And IsCobFile(Wins[W].FileName) Then
  Begin
    ProjN := 1;
    ProjF[1] := Wins[W].FileName;
    If DocModKind(W) = MD_PROGRAM Then ProjMain := ProjF[1];
  End;
  If ProjSave Then
  Begin
    AddRecent(ProjName);
    StatusMsg := Acc('Projet cr^e^e : ') + ProjName;
  End;
  MenuStates;
  Redraw;
End;

Procedure ProjAddFile(N : String);
Begin
  If ProjName = '' Then
  Begin
    ShowMsg(Acc('Aucun projet ouvert : Projet, Nouveau projet d''abord.'), 'Projet', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If N = '' Then Exit;
  If ProjHas(N) Then
  Begin
    StatusMsg := NameOf(N) + Acc(' est d^ej^a dans le projet');
    RedrawStatus;
    Exit;
  End;
  If ProjN >= MAXPF Then
  Begin
    ShowMsg(Acc('Le projet a d^ej^a ') + IStr(MAXPF) + ' fichiers.', 'Projet', MB_OK Or MB_WARNING);
    Exit;
  End;
  Inc(ProjN);
  ProjF[ProjN] := N;
  If ProjSave Then ;
  LastSig := '';
  StatusMsg := NameOf(N) + Acc(' ajout^e au projet ') + NameOf(ProjName) + ' (' + IStr(ProjN) + ' fichier(s))';
  RedrawStatus;
End;

Procedure ProjRemoveAt(I : LongInt);
Var K : LongInt;
Begin
  If (I < 1) Or (I > ProjN) Then Exit;
  StatusMsg := NameOf(ProjF[I]) + Acc(' retir^e du projet');
  If ProjF[I] = ProjMain Then ProjMain := '';
  For K := I To ProjN - 1 Do ProjF[K] := ProjF[K + 1];
  Dec(ProjN);
  If ProjSave Then ;
  LastSig := '';
  RedrawStatus;
End;

Procedure Quit;
Begin
  If CompBusy Then
  Begin
    If AskYesNo(Acc('COBOLC compile encore. L''arr^xter et quitter ?'), PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
    CompileAbort;
  End;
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

Procedure Command(Id : LongInt);
Var W, K : LongInt;
Begin
  W := ActEdit;
  Case Id Of
    CM_NEW : If NewDoc >= 0 Then ;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_SAMPLES : SamplesDlg;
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
    CM_VTOOL, CM_VSTATUS, CM_VLINES, CM_VRULER :
      Begin
        If Id = CM_VTOOL Then ShowTool := Not ShowTool
        Else If Id = CM_VSTATUS Then ShowStatus := Not ShowStatus
        Else If Id = CM_VRULER Then ShowRuler := Not ShowRuler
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
    CM_TOS2 : Begin SetTarget(TG_OS2); IniSave; End;
    CM_TWIN : Begin SetTarget(TG_WIN); IniSave; End;
    CM_TDOS : Begin SetTarget(TG_DOS); IniSave; End;
    CM_OPTIONS : ShowOptions;
    CM_PARAMS : OpenInput(DM_PARAMS, Acc('Param^gtres d''ex^ecution'), Acc('Param^gtres du programme :'), RunParams);
    CM_PNEW : OpenInput(DM_PNEW, 'Nouveau projet', Acc('Nom du projet (.CBP) :'), 'PROJET.CBP');
    CM_POPEN : OpenFileDlg(DM_POPEN);
    CM_PADD :
      If (SrcWin >= 0) And (Wins[SrcWin].FileName <> '') And (Wins[SrcWin].Caption = '') Then
        ProjAddFile(Wins[SrcWin].FileName)
      Else ShowMsg(Acc('Enregistrez d''abord le source actif.'), 'Projet', MB_OK Or MB_INFORMATION);
    CM_PADDF : OpenFileDlg(DM_PADD);
    CM_PREMOVE :
      If SrcWin >= 0 Then
        For K := 1 To ProjN Do
          If ProjF[K] = Wins[SrcWin].FileName Then
          Begin
            ProjRemoveAt(K);
            Break;
          End;
    CM_PFILES : ProjFilesDlg;
    CM_PMAIN :
      If (SrcWin >= 0) And (Wins[SrcWin].FileName <> '') And ProjHas(Wins[SrcWin].FileName) Then
      Begin
        ProjMain := Wins[SrcWin].FileName;
        If ProjSave Then ;
        LastSig := '';
        StatusMsg := Acc('Programme principal du projet : ') + NameOf(ProjMain);
        RedrawStatus;
      End
      Else ShowMsg(Acc('Le fichier actif n''est pas dans le projet (Projet, Ajouter le fichier actif).'), 'Projet',
                   MB_OK Or MB_INFORMATION);
    CM_PCLOSE :
      Begin
        ProjName := ''; ProjN := 0; ProjOut := ''; ProjMain := '';
        LastSig := '';
        StatusMsg := Acc('Projet ferm^e : F9 compile le source actif');
        Redraw;
      End;
    CM_COMPILE :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 0) Then ;
      End;
    CM_COMPALL :
      Begin
        PendRun := False;
        If CompileStart(RK_COMPILE, 1) Then ;
      End;
    CM_SYNTAX :
      Begin
        PendRun := False;
        If CompileStart(RK_SYNTAX, 0) Then ;
      End;
    CM_RUN : RunProgram;
    CM_STOP : CompileAbort;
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
    CM_HELP : ShowTextWin('Aide de Cobol Developer', 'AIDE');
    CM_KEYS : ShowKeys;
    CM_HELPOPT : ShowTextWin('Le compilateur COBOLC', 'OPT');
    CM_LIBS : ShowTextWin(Acc('Fonctions intrins^gques'), 'FONC');
    CM_LANG : ShowTextWin('Le langage COBOL', 'LANG');
    CM_ATTRS : ShowTextWin('Clauses et PICTURE', 'CLAUSES');
    CM_PRAGMAS : ShowTextWin('Verbes du COBOL', 'VERBES');
    CM_PLAN : ShowPlan;
    CM_PARALIST : ParaDlg;
    CM_GODEF : GoDefinition;
    CM_COPYBK : OpenCopybook;
    CM_KWCASE :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := KwUpper(W);
        StatusMsg := IStr(K) + Acc(' ligne(s) mise(s) en MAJUSCULES (litt^eraux et commentaires gard^es)');
        ClampCursor(W);
        Redraw;
      End;
    CM_RENUM, CM_UNNUM :
      If (W >= 0) And CanEdit(W) Then
      Begin
        K := Renumber(W, Id = CM_RENUM);
        If Id = CM_RENUM Then StatusMsg := IStr(K) + Acc(' ligne(s) num^erot^ee(s) (colonnes 1-6)')
        Else StatusMsg := IStr(K) + Acc(' num^ero(s) effac^e(s)');
        ClampCursor(W);
        Redraw;
      End;
    CM_FREEFMT :
      Begin
        W := CodeWin;
        If W >= 0 Then
        Begin
          Wins[W].Free := Not Wins[W].Free;
          Wins[W].StValid := 0;
          If Wins[W].Free Then StatusMsg := DocTitle(W) + ' : format libre (COBOLC recevra /FREE)'
          Else StatusMsg := DocTitle(W) + Acc(' : format fixe (colonnes 8-72)');
          LastSig := '';
          Redraw;
        End;
      End;
    CM_AUTOUP :
      Begin
        OptUpper := Not OptUpper;
        IniSave;
        If OptUpper Then StatusMsg := Acc('Majuscules automatiques : oui (hors litt^eraux et commentaires)')
        Else StatusMsg := 'Majuscules automatiques : non';
        RedrawStatus;
      End;
    CM_PAUSE :
      Begin
        OptPause := Not OptPause;
        IniSave;
        If OptPause Then StatusMsg := Acc('Pause apr^gs l''ex^ecution : oui')
        Else StatusMsg := Acc('Pause apr^gs l''ex^ecution : non');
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
    If (Id >= CM_TPL0) And (Id < CM_TPL0 + 8) Then NewFromTpl(Id - CM_TPL0 + 1)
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
  If (DlgFr = 0) And (InfoFr = 0) And (AboutFr = 0) And (OptFr = 0) And (FindFr = 0) And (CompFr = 0) And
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
    TextPos(W, X, Y, C, Ln0);
    If Wins[W].Kind = WK_MSG Then
    Begin
      If (Y - Y1) Div CHH + Wins[W].TopL < MsgCount Then MsgSel := Ln0;
      If Dbl Then MsgGo(MsgSel) Else Redraw;
      Exit;
    End;
    If Dbl Then
    Begin
      Wins[W].CX := C; Wins[W].CY := Ln0;
      { plan du programme : aller a l'element }
      If W = PlanWin Then
      Begin
        PlanGo(Ln0);
        Exit;
      End;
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
    TextPos(W, X, Y, C, L);
    If Wins[W].Kind = WK_MSG Then
    Begin
      If L < MsgCount Then MsgSel := L;
    End
    Else If Not InSel(W, L, C) Then CurTo(W, C, L, False);
    Redraw;
  End;
  ShowContext(PmX, PmY);
End;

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
          { plan du programme : aller a l'element }
          If W = PlanWin Then
          Begin
            PlanGo(Wins[W].CY);
            Exit;
          End;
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
    If (Vk = VK_F1 + 7) And Sh Then Begin Command(CM_PREVERR); Exit; End;
    If Vk = VK_F1 + 7 Then Begin Command(CM_NEXTERR); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_RUN); Exit; End;
    If (Vk = VK_F1 + 8) And Sh Then Begin Command(CM_SYNTAX); Exit; End;
    If Vk = VK_F1 + 8 Then Begin Command(CM_COMPILE); Exit; End;
    If (Vk = VK_F1 + 9) And Sh Then Begin ContextAtCursor; Exit; End;
    If Vk = VK_F1 + 10 Then Begin Command(CM_PLAN); Exit; End;
    If (Vk = VK_F1 + 11) And Sh Then Begin Command(CM_COPYBK); Exit; End;
    If Vk = VK_F1 + 11 Then Begin Command(CM_GODEF); Exit; End;
    If Vk = VK_ESC Then
    Begin
      If CompBusy Then CompileAbort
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
        'P' : Begin Command(CM_PARALIST); Exit; End;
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
        { aucune boite de COBOLDEV ouverte : la fenetre principale est active
          et son titre est redessine ; pas pendant l'execution d'un
          programme (Ctrl+F9 apres une compilation : la boite de progression
          fermee posterait ce message apres l'ouverture de la fenetre du
          programme, qui passerait derriere l'EDI) }
        If (DlgFr = 0) And (OptFr = 0) And (FindFr = 0) And (InfoFr = 0) And (AboutFr = 0) And
           (CompFr = 0) And (InModal = 0) And (RunSes < 0) Then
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
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        W := TopWin;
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

{ classes des caracteres d'une ligne coloree : . texte, k mot reserve,
  d division / section / paragraphe, f fonction ou registre special,
  s litteral, n nombre ou constante figurative, c commentaire, p chaine
  PICTURE, q zones de numerotation et d'identification, i indicateur D
  ou -, a directive ; St : etat du lexeur au debut de la ligne }
Function ColClassSt(S : String; St : LongInt) : String;
Var K : LongInt; R : String;
Begin
  Dummy := LexLine(S, St, True);
  R := '';
  For K := 1 To Length(S) Do
    If Col[K] = C_KW Then R := R + 'k'
    Else If Col[K] = C_DIV Then R := R + 'd'
    Else If Col[K] = C_FUNC Then R := R + 'f'
    Else If Col[K] = C_STR Then R := R + 's'
    Else If Col[K] = C_NUM Then R := R + 'n'
    Else If Col[K] = C_CMT Then R := R + 'c'
    Else If Col[K] = C_PIC Then R := R + 'p'
    Else If Col[K] = C_SEQ Then R := R + 'q'
    Else If Col[K] = C_IND Then R := R + 'i'
    Else If Col[K] = C_PRAG Then R := R + 'a'
    Else R := R + '.';
  ColClassSt := R;
End;

Procedure TColSt(S : String; St : LongInt; Exp : String);
Var R : String;
Begin
  R := ColClassSt(S, St);
  TCheck('couleur [' + S + ']', R = Exp, 'obtenu ' + R + ', attendu ' + Exp);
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
  D := WorkDir + 'U8TEST.CBL';
  S := '      * d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       '      * '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       '           MOVE 5 TO PRIX. *> 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #$09'DISPLAY "x".  '#10 + '           STOP RUN.'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = '      * d'#$82'pendance '#$8A' '#$85' '#$87' '#$93, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = '      * '#$C9#$CD#$BB' cadre') And
           (GetLine(W, 2) = '           MOVE 5 TO PRIX. *> 5 E ? total') And (GetLine(W, 3) = ExpandTabs(#$09'DISPLAY "x".  ')), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.CBL';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '           STOP RUN. *> fin');
    S := Copy(S, 1, Length(S) - 21) + '           STOP RUN. *> fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), TReadRaw(T));
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, '           ADD 5 TO PRIX. *> 5 E ? total');
    K := Pos('           MOVE 5 TO PRIX. ', S);
    S := Copy(S, 1, K - 1) + '           ADD' + Copy(S, K + 15, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    E := ExpandTabs(#$09'DISPLAY "y".  ');
    SetLine(W, 3, E);
    K := Pos(#$09'DISPLAY "x', S);
    S := Copy(S, 1, K + 9) + 'y' + Copy(S, K + 11, 255);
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
  D := WorkDir + 'U8TEST.CBL';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.CBL';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = '      * d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 22) = '      * d'#$82'pendance '#$8A' '#$85), Copy(TReadRaw(T), 1, 22));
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
Var W, K, W2 : LongInt; S, T : String; F : Text;
Begin
  TNb := 0; TBad := 0;
  Log('COBOLDEV /TEST - ' + PRODUCT + ' ' + VERSION);
  { 1. coloration syntaxique du COBOL (format fixe, format libre) }
  TCol('       IDENTIFICATION DIVISION.', 'qqqqqq.dddddddddddddd.dddddddd.');
  TCol('       01  WS-NOM   PIC X(20) VALUE "OS2".', 'qqqqqq.nn...........kkk.ppppp.kkkkk.sssss.');
  TCol('      * commentaire', 'qqqqqqccccccccccccc');
  TCol('000100     MOVE ZEROS TO WS-A.', 'qqqqqq.....kkkk.nnnnn.kk......');
  TCol('       DISPLAY "A"                                                      ABCD1234', 'qqqqqq.kkkkkkk.sss......................................................qqqqqqqq');
  TCol('           ADD 1 TO X *> ajout', 'qqqqqq.....kkk.n.kk...cccccccc');
  TCol('           COMPUTE X = FUNCTION SQRT(Y)', 'qqqqqq.....kkkkkkk.....ffffffff.ffff...');
  TCol('      D    DISPLAY X', 'qqqqqqi....kkkkkkk..');
  TColSt('*> libre', ST_FREE, 'cccccccc');
  TColSt('IDENTIFICATION DIVISION.', ST_FREE, 'dddddddddddddd.dddddddd.');
  TCol('       >>SOURCE FORMAT FREE', '.......aaaaaaaaaaaaaaaaaaaa');
  TColSt('           X(5).', ST_PIC, 'qqqqqq.....pppp.');
  TColSt('       PRINCIPAL.', ST_PROC, 'qqqqqq.ddddddddd.');
  TCol('           MOVE X"41" TO A HIGH-VALUES', 'qqqqqq.....kkkk.sssss.kk...nnnnnnnnnnn');
  TCol('           DISPLAY "il dit ""oui"""', 'qqqqqq.....kkkkkkk.ssssssssssssssss');
  TCol('           COMPUTE A = -1.5 + 2', 'qqqqqq.....kkkkkkk.....nnnn...n');
  TCol('           END-IF', 'qqqqqq.....kkkkkk');
  TCol('           MOVE WS-END TO X', 'qqqqqq.....kkkk........kk..');
  TCol('           MOVE 0 TO RETURN-CODE', 'qqqqqq.....kkkk.n.kk.fffffffffff');
  TCol('      -    "suite"', 'qqqqqqi....sssssss');
  TCol('       01  A PIC IS S9(3)V99 COMP-3.', 'qqqqqq.nn....kkk.kk.pppppppp.kkkkkk.');
  TColSt('PROCEDURE DIVISION.', ST_FREE, 'ddddddddd.dddddddd.');
  TCol('       01  T  PIC V999 VALUE .050.', 'qqqqqq.nn.....kkk.pppp.kkkkk.nnnn.');
  TCol('           05  :PFX:-TYPE PIC X.', 'qqqqqq.....nn.............kkk.p.');
  TCheck('etat : directive >>SOURCE FORMAT FREE', LexLine('       >>SOURCE FORMAT FREE', ST_NORMAL, False) = ST_FREE, '');
  TCheck('etat : PIC en fin de ligne', LexLine('       01  A PIC', ST_NORMAL, False) = ST_PIC, '');
  TCheck('etat : PROCEDURE DIVISION', LexLine('       PROCEDURE DIVISION.', ST_NORMAL, False) = ST_PROC, '');
  TCheck('etat : $SET SOURCEFORMAT', LexLine('      $SET SOURCEFORMAT"FREE"', ST_NORMAL, False) = ST_FREE, '');
  TCheck('etat : >>SOURCE FIXED', LexLine('>>SOURCE FORMAT IS FIXED', ST_FREE, False) = ST_NORMAL, '');
  TCheck('mots reserves et figuratives', IsCobKw('PERFORM') And IsCobKw('END-EVALUATE') And IsCobKw('GOBACK') And
         Not IsCobKw('WS-TOTAL') And IsFig('ZEROES') And IsFunc('CURRENT-DATE') And IsSpReg('TALLY'), '');
  { 2. colonnes du format fixe, tabulations }
  TCheck('zones des colonnes', (ZoneName(1) = 'Num') And (ZoneName(6) = 'Num') And (ZoneName(7) = 'Ind') And
         (ZoneName(8) = 'A') And (ZoneName(11) = 'A') And (ZoneName(12) = 'B') And (ZoneName(72) = 'B') And
         (ZoneName(73) = 'Id'), '');
  TCheck('taquets du format fixe', (TabStop(0, True, 1) = 7) And (TabStop(7, True, 1) = 11) And
         (TabStop(8, True, 1) = 11) And (TabStop(11, True, 1) = 15) And (TabStop(14, True, 1) = 15) And
         (TabStop(15, True, -1) = 11) And (TabStop(11, True, -1) = 7) And (TabStop(13, True, -1) = 11) And
         (TabStop(7, True, -1) = 0), '');
  TCheck('taquets du format libre', (TabStop(0, False, 1) = 4) And (TabStop(5, False, 1) = 8) And
         (TabStop(8, False, -1) = 4), '');
  W := TDoc('');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 0;
    TabKey(W);
    K := Wins[W].CX;
    TabKey(W);
    TCheck('Tab : colonnes 8 puis 12', (K = 7) And (Wins[W].CX = 11) And (GetLine(W, 0) = '           '),
           IStr(K) + ' ' + IStr(Wins[W].CX));
    TabKey(W);
    TCheck('Tab : puis de 4 en 4', Wins[W].CX = 15, IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  S := ExpandTabs('a' + Chr(9) + 'b' + Chr(9) + Chr(9) + 'c');
  TCheck('tabulations -> taquets de 4', S = 'a   b       c', S);
  { 3. lignes de diagnostic de COBOLC }
  TDiag('C:\COBOL\BONJOUR.CBL(12,12): erreur: point attendu', MK_ERR, 'C:\COBOL\BONJOUR.CBL', 12, 12, '');
  TDiag('C:\COBOL\PAIE.CBL(20,16): avertissement: donn'#130'e jamais utilis'#130'e', MK_WARN, 'C:\COBOL\PAIE.CBL', 20, 16, '');
  TDiag('COBOLC: erreur: fichier introuvable : X.CBL', MK_ERR, '', 0, 0, '');
  TDiag('COBLIB(120,7): erreur: MOVE incompatible', MK_ERR, 'COBLIB', 120, 7, '');
  TDiag('D:\MES DOCS\A.CBL(3,17): error: WS-Y is undefined', MK_ERR, 'D:\MES DOCS\A.CBL', 3, 17, '');
  TDiag('CLIENT.CPY(8): avertissement: niveau 05 sans PICTURE', MK_WARN, 'CLIENT.CPY', 8, 0, '');
  TDiag('Compilation r'#130'ussie : 0 erreur(s), 2 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation reussie : 0 erreur(s), 0 avertissement(s)', MK_OK, '', 0, 0, '');
  TDiag('Compilation echouee : 3 erreur(s), 0 avertissement(s)', MK_FAIL, '', 0, 0, '');
  TDiag('COBOLC - compilateur COBOL pour OS2-Zero', MK_INFO, '', 0, 0, '');
  { fenetre Messages : chemin abrege, position gardee }
  MsgClear;
  DiagDir := 'C:\COBOL\';
  K := AddCompilerLine('C:\COBOL\BONJOUR.CBL(12,12): erreur: point attendu');
  TCheck('message affiche', (MsgCount = 1) And (MsgText[0] = 'BONJOUR.CBL(12,12): erreur: point attendu') And
         (MsgLine[0] = 12) And (MsgCol[0] = 12) And (MsgFile[0] >= 0) And
         (MsgFiles[MsgFile[0]] = 'C:\COBOL\BONJOUR.CBL'), MsgText[0]);
  K := AddCompilerLine('calcul.cbl(3,8): erreur: x');
  TCheck('chemin relatif au repertoire de COBOLC', (MsgCount = 2) And (MsgFile[1] >= 0) And
         (MsgFiles[MsgFile[1]] = 'C:\COBOL\CALCUL.CBL'), MsgFiles[MsgFile[1]]);
  K := AddCompilerLine('COBLIB(120,7): erreur: MOVE incompatible');
  TCheck('message de la bibliotheque integree (COBLIB)', (MsgCount = 3) And (MsgFile[2] < 0) And
         (MsgText[2] = 'COBLIB(120,7): erreur: MOVE incompatible'), MsgText[2]);
  MsgClear;
  { 4. ligne de commande de COBOLC }
  Target := TG_WIN; OptErrLim := 50; OptInc := 'C:\COPIES\; D:\MES LIVRES'; OptExtra := ''; ProjMain := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  CompDir := 'C:\COBOL\';
  ArgBegin('C:\COBOLC.EXE');
  BuildCobArgs(False, RelTo('C:\COBOL\BONJOUR.EXE', CompDir), False);
  ArgAdd(QuoteArg(RelTo('C:\COBOL\BONJOUR.CBL', CompDir)));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:WIN /O:BONJOUR.EXE /I:"C:\COPIES;D:\MES LIVRES" BONJOUR.CBL';
  TCheck('ligne de commande', S = T, S);
  TCheck('bloc des arguments (programme#0arguments#0#0)', (GetZ(LongInt(@ArgBuf)) = 'C:\COBOLC.EXE') And
         (ArgBuf[ArgStart0 - 1] = 0) And (ArgBuf[ArgLen] = 0) And (ArgBuf[ArgLen + 1] = 0), '');
  Target := TG_DOS; OptInc := ''; OptNoWarn := True; OptNoChecks := True; OptStack := 65536;
  ArgBegin('C:\COBOLC.EXE');
  BuildCobArgs(True, 'D:\SORTIE\X.EXE', True);
  ArgAdd(QuoteArg('C:\MES SOURCES\Y.CBL'));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:DOS /SYNTAX /FREE /NOWARN /NOCHECKS "C:\MES SOURCES\Y.CBL"';
  TCheck('ligne de commande (syntaxe, DOS, format libre)', S = T, S);
  Target := TG_OS2;
  ArgBegin('C:\COBOLC.EXE');
  BuildCobArgs(False, 'PAIE.EXE', False);
  ArgAdd(QuoteArg('PAIE.CBL'));
  ArgAdd(QuoteArg('D:\SOUS\CALCUL.CBL'));
  S := ArgText;
  T := '/NOLOGO /PRG /FULLPATHS /ERRLIMIT:50 /T:OS2 /O:PAIE.EXE /NOWARN /NOCHECKS /STACK:65536 PAIE.CBL D:\SOUS\CALCUL.CBL';
  TCheck('ligne de commande (pile, OS/2, sous-programme)', S = T, S);
  OptErrLim := 100; OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  TCheck('fichiers COBOL', IsCobFile('A.CBL') And IsCobFile('b.cob') And IsCobFile('C.CPY') And Not IsCobFile('D.PAS') And
         IsCobSrc('X.COB') And Not IsCobSrc('C.CPY'), '');
  { 5. genres des sources, format libre devine }
  W := TDoc('       IDENTIFICATION DIVISION.|       PROGRAM-ID. PAIE.|       PROCEDURE DIVISION.|           STOP RUN.');
  If W >= 0 Then
  Begin
    TCheck('programme principal', DocModKind(W) = MD_PROGRAM, IStr(DocModKind(W)));
    TCheck('format fixe devine', Not DetectFree(W), '');
    TCheck('nom propose (PROGRAM-ID)', UnitFileName(W) = 'PAIE.CBL', UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('       IDENTIFICATION DIVISION.|       PROGRAM-ID. CALCULER-TAXE.|       DATA DIVISION.|' +
            '       LINKAGE SECTION.|       01  M PIC 9.|       PROCEDURE DIVISION USING M.|           GOBACK.');
  If W >= 0 Then
  Begin
    TCheck('sous-programme (USING)', DocModKind(W) = MD_SUB, IStr(DocModKind(W)));
    TCheck('nom propose (8.3)', UnitFileName(W) = 'CALCULER.CBL', UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('       PROGRAM-ID. S.|       PROCEDURE DIVISION|           USING A B.|           GOBACK.');
  If W >= 0 Then
  Begin
    TCheck('sous-programme (USING a la ligne suivante)', DocModKind(W) = MD_SUB, IStr(DocModKind(W)));
    CloseWinNow(W);
  End;
  W := TDoc('      * enregistrement client|       01  CLIENT-REC.|           05  CLI-CODE  PIC 9(5).');
  If W >= 0 Then
  Begin
    TCheck('livre de copie', DocModKind(W) = MD_COPY, IStr(DocModKind(W)));
    TCheck('nom propose (livre de copie)', UnitFileName(W) = 'CLIENT-R.CPY', UnitFileName(W));
    CloseWinNow(W);
  End;
  W := TDoc('*> format libre|IDENTIFICATION DIVISION.|PROGRAM-ID. LIBRE.');
  If W >= 0 Then
  Begin
    TCheck('format libre devine (code en colonne 1)', DetectFree(W), '');
    CloseWinNow(W);
  End;
  W := TDoc('       >>SOURCE FORMAT FREE|IDENTIFICATION DIVISION.');
  If W >= 0 Then
  Begin
    TCheck('format libre devine (>>SOURCE)', DetectFree(W), '');
    CloseWinNow(W);
  End;
  W := TDoc('000100 IDENTIFICATION DIVISION.|000200 PROGRAM-ID. X.');
  If W >= 0 Then
  Begin
    TCheck('format fixe devine (numeros de sequence)', Not DetectFree(W), '');
    CloseWinNow(W);
  End;
  { 6. plan, paragraphes, definitions, COPY, CALL }
  W := TDoc('       IDENTIFICATION DIVISION.|       PROGRAM-ID. PAIE.|       DATA DIVISION.|' +
            '       WORKING-STORAGE SECTION.|       01  WS-TOTAL     PIC 9(5).|       01  WS-TAB.|' +
            '           05  WS-X     PIC 9 OCCURS 3.|       COPY CLIENT.|       PROCEDURE DIVISION.');
  If W >= 0 Then
  Begin
    TAppend(W, '       DEBUT.|           PERFORM CALCUL|           CALL "SOUSPROG" USING WS-TOTAL|' +
               '           STOP RUN.|       CALCUL.|           MOVE 1 TO WS-TOTAL.');
    ScanOutline(W);
    S := '';
    For K := 0 To OutN - 1 Do S := Copy(S + IStr(OutKd[K]) + ':' + IStr(OutLn[K]) + ' ', 1, 255);
    TCheck('plan : elements', (OutN = 10) And (S = '2:0 1:1 2:2 3:3 5:4 5:5 7:7 2:8 4:9 4:13 '), IStr(OutN) + ' ' + S);
    TCheck('plan : textes', (OutTx[1] = 'PROGRAM-ID PAIE') And (OutTx[3] = 'WORKING-STORAGE SECTION') And
           (OutTx[4] = '01 WS-TOTAL') And (OutTx[6] = 'COPY CLIENT') And (OutTx[8] = 'DEBUT') And (OutTx[9] = 'CALCUL'),
           OutTx[1] + '|' + OutTx[4] + '|' + OutTx[6] + '|' + OutTx[9]);
    TCheck('definitions (paragraphe, donnees)', (FindDefIn(W, 'CALCUL') = 13) And (FindDefIn(W, 'WS-TOTAL') = 4) And
           (FindDefIn(W, 'WS-X') = 6) And (FindDefIn(W, 'DEBUT') = 9) And (FindDefIn(W, 'INCONNU') = -1),
           IStr(FindDefIn(W, 'CALCUL')) + ' ' + IStr(FindDefIn(W, 'WS-TOTAL')));
    Activate(W);
    Wins[W].CY := 10; Wins[W].CX := 21;
    GoDefinition;
    TCheck('F12 : PERFORM CALCUL -> paragraphe', (Wins[W].CY = 13) And (Wins[W].CX = 7), IStr(Wins[W].CY) + ':' + IStr(Wins[W].CX));
    Wins[W].CY := 14; Wins[W].CX := 24;
    GoDefinition;
    TCheck('F12 : WS-TOTAL -> niveau 01', (Wins[W].CY = 4) And (Wins[W].CX = 11), IStr(Wins[W].CY) + ':' + IStr(Wins[W].CX));
    TCheck('COPY et CALL de la ligne', (CopyNameOf(GetLine(W, 7), ST_NORMAL) = 'CLIENT') And
           (CopyNameOf('           COPY "CLIENT.CPY".', ST_NORMAL) = 'CLIENT.CPY') And
           (CopyNameOf('      *    COPY X.', ST_NORMAL) = '') And
           (CallNameOf(GetLine(W, 11), StateAt(W, 11)) = 'SOUSPROG'), CopyNameOf(GetLine(W, 7), ST_NORMAL));
    CloseWinNow(W);
  End;
  { livre de copie cherche dans le repertoire du source }
  Assign(F, WorkDir + 'ESSAICPY.CPY');
  {$I-} Rewrite(F); {$I+}
  If IOResult = 0 Then
  Begin
    WriteLn(F, '       01  ESSAI-REC.');
    WriteLn(F, '           05  ESSAI-CODE  PIC 9(4).');
    Close(F);
    S := FindCopyFile(WorkDir + 'ESSAI.CBL', 'essaicpy', False);
    TCheck('livre de copie : NOM -> NOM.CPY', S = WorkDir + 'ESSAICPY.CPY', S);
    TCheck('definition dans un livre de copie', FindDefFile(WorkDir + 'ESSAICPY.CPY', 'ESSAI-CODE') = 1, '');
    TCheck('livre de copie absent', FindCopyFile(WorkDir + 'ESSAI.CBL', 'ABSENT99', False) = '', '');
    Erase(F);
    If IOResult <> 0 Then ;
  End
  Else TCheck('fichier de travail (livre de copie)', False, WorkDir);
  { 7. retrait automatique, annuler / retablir }
  W := TDoc('       PROCEDURE DIVISION.');
  If W >= 0 Then
  Begin
    Wins[W].CY := 0; Wins[W].CX := 26;
    TEnter(W);
    TCheck('apres une division : zone A', Wins[W].CX = 7, IStr(Wins[W].CX));
    TType(W, 'DEBUT.');
    TEnter(W);
    TCheck('apres un paragraphe : zone B', Wins[W].CX = 11, IStr(Wins[W].CX));
    TType(W, 'IF A > 0');
    TEnter(W); TType(W, 'DISPLAY A');
    TEnter(W); TType(W, 'ELSE');
    TCheck('ELSE recule des la frappe', (GetLine(W, Wins[W].CY) = '           ELSE') And (Wins[W].CX = 15),
           GetLine(W, Wins[W].CY) + ' CX=' + IStr(Wins[W].CX));
    TEnter(W); TType(W, 'DISPLAY B');
    TEnter(W); TType(W, 'END-IF');
    TEnter(W); TType(W, 'STOP RUN.');
    TEnter(W);
    S := DocText(W);
    TCheck('retrait : IF, ELSE, END-IF, phrase', (S = '       PROCEDURE DIVISION.|       DEBUT.|           IF A > 0|' +
           '               DISPLAY A|           ELSE|               DISPLAY B|           END-IF|           STOP RUN.|' +
           '           ') And (Wins[W].CX = 11), S + ' CX=' + IStr(Wins[W].CX));
    TCheck('annuler (Entree)', UndoStep(W, False) And (Wins[W].NLines = 8), IStr(Wins[W].NLines));
    TCheck('annuler (frappe)', UndoStep(W, False) And (GetLine(W, 7) = '           '), GetLine(W, 7));
    TCheck('retablir', UndoStep(W, True) And (GetLine(W, 7) = '           STOP RUN.'), GetLine(W, 7));
    CloseWinNow(W);
  End;
  W := TDoc('       DATA DIVISION.|       WORKING-STORAGE SECTION.|       01  WS-GROUPE.');
  If W >= 0 Then
  Begin
    Wins[W].CY := 2; Wins[W].CX := LineLen(W, 2);
    TEnter(W);
    TCheck('article de groupe : un niveau de plus', Wins[W].CX = 11, IStr(Wins[W].CX));
    TType(W, '05  WS-A  PIC 9.');
    TEnter(W);
    TCheck('apres une donnee elementaire : meme niveau', Wins[W].CX = 11, IStr(Wins[W].CX));
    CloseWinNow(W);
  End;
  W := TDoc('           EVALUATE X|           WHEN 1');
  If W >= 0 Then
  Begin
    Wins[W].CY := 1; Wins[W].CX := LineLen(W, 1);
    TEnter(W);
    TCheck('WHEN : un niveau de plus', Wins[W].CX = 15, IStr(Wins[W].CX));
    TType(W, 'DISPLAY "UN"');
    TEnter(W); TType(W, 'WHEN');
    TCheck('WHEN recule sous EVALUATE + 4', (GetLine(W, 3) = '               WHEN'), GetLine(W, 3));
    CloseWinNow(W);
  End;
  { 8. commentaires, indentation de bloc, majuscules, numerotation }
  W := TDoc('       DISPLAY X|       DISPLAY Y');
  If W >= 0 Then
  Begin
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 1; Wins[W].CX := 5;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := DocText(W);
    TCheck('commenter (* en colonne 7)', S = '      *DISPLAY X|      *DISPLAY Y', S);
    UndoBegin(W, False);
    CommentBlock(W, False);
    S := DocText(W);
    TCheck('decommenter', S = '       DISPLAY X|       DISPLAY Y', S);
    Wins[W].SelOn := True; Wins[W].SAY := 0; Wins[W].SAX := 0; Wins[W].CY := 1; Wins[W].CX := 5;
    UndoBegin(W, False);
    IndentBlock(W, 1);
    S := DocText(W);
    TCheck('indenter (zone de code seulement)', S = '           DISPLAY X|           DISPLAY Y', S);
    UndoBegin(W, False);
    IndentBlock(W, -1);
    S := DocText(W);
    TCheck('desindenter', S = '       DISPLAY X|       DISPLAY Y', S);
    CloseWinNow(W);
  End;
  W := TDoc('    MOVE 1 TO X');
  If W >= 0 Then
  Begin
    Wins[W].Free := True; Wins[W].StValid := 0;
    UndoBegin(W, False);
    CommentBlock(W, True);
    S := DocText(W);
    TCheck('commenter en format libre (*>)', S = '    *> MOVE 1 TO X', S);
    UndoBegin(W, False);
    CommentBlock(W, False);
    TCheck('decommenter en format libre', DocText(W) = '    MOVE 1 TO X', DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('       ');
  If W >= 0 Then
  Begin
    OptUpper := True;
    Wins[W].CY := 0; Wins[W].CX := 7;
    TType(W, 'move "abc" to x *> fin');
    OptUpper := False;
    S := GetLine(W, 0);
    TCheck('majuscules automatiques (hors litteraux et commentaires)', S = '       MOVE "abc" TO X *> fin', S);
    CloseWinNow(W);
  End;
  W := TDoc('       procedure division.|           display "bonjour" *> fin|       a.');
  If W >= 0 Then
  Begin
    K := KwUpper(W);
    S := DocText(W);
    TCheck('mots en MAJUSCULES', (K = 3) And
           (S = '       PROCEDURE DIVISION.|           DISPLAY "bonjour" *> fin|       A.'), IStr(K) + ' ' + S);
    TCheck('annuler les majuscules (une action)', UndoStep(W, False) And
           (DocText(W) = '       procedure division.|           display "bonjour" *> fin|       a.'), DocText(W));
    CloseWinNow(W);
  End;
  W := TDoc('       A.|      * c|       B.');
  If W >= 0 Then
  Begin
    K := Renumber(W, True);
    S := DocText(W);
    TCheck('numeroter les colonnes 1-6', (K = 3) And (S = '000010 A.|000020* c|000030 B.'), IStr(K) + ' ' + S);
    K := Renumber(W, False);
    S := DocText(W);
    TCheck('effacer la numerotation', (K = 3) And (S = '       A.|      * c|       B.'), IStr(K) + ' ' + S);
    CloseWinNow(W);
  End;
  { 9. recherche (mots avec tirets) }
  FindCase := False; FindWord := True;
  TCheck('recherche mot entier (tirets)', FindIn('end', 'MOVE WS-END TO X END', 1) = 18,
         IStr(FindIn('end', 'MOVE WS-END TO X END', 1)));
  FindWord := False;
  W2 := 0;
  TestUtf8;
  Log('');
  Log('COBOLDEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TNb - TBad) + ' reussis, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('COBOLDEV /TEST : TOUT VA BIEN') Else Log('COBOLDEV /TEST : ECHECS');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, K, X, Y, Wd, Ht : LongInt;
  S : String;
  HasFile : Boolean;

BEGIN
  FileMode := 0;
  ForceEnc := -1;
  InsMode := True;
  Target := TG_OS2;
  MsgWin := -1; MsgSel := -1; MsgCount := 0;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0; CloseCmd := CM_CLOSE; PendRun := False; CompBusy := False; RunKind := RK_NONE; RunSes := -1;
  ShowTool := True; ShowStatus := True; ShowLines := True; ShowRuler := True;
  OptFreeNew := False; OptUpper := False;
  PlanWin := -1; PlanSrc := -1; PlanN := 0; ParaSrc := -1; FmtShown := -1;
  OptPause := True; OptErrLim := 100;
  OptInc := ''; OptOut := ''; OptExtra := ''; RunParams := ''; CobcFixed := '';
  OptNoWarn := False; OptNoChecks := False; OptStack := 0;
  For K := 1 To MAXREC Do Recent[K] := '';
  ProjName := ''; ProjN := 0; ProjOut := ''; ProjMain := '';
  LastDone := False; LastOk := False; LastSig := ''; LastExe := ''; LastCmd := '';
  WinPosX := -1; WinPosY := -1; WinPosW := -1; WinPosH := -1;
  TbHot := -1; TbSaved := ''; FirstOpen := True;
  Frame := 0; Client := 0; MenuHw := 0;
  DiagDir := '';
  ExeDir := UpStr(DirOf(FullPath(ParamStr(0))));
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  { lance sans fichier : dans C:\COBOL (ou D:\COBOL : exemples du CD)
    s'il existe }
  HasFile := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then HasFile := True;
  End;
  If Not HasFile And Not TestMode And (SampleDir <> '') Then
  Begin
    S := SampleDir;
    ChDir(Copy(S, 1, Length(S) - 1));
    If IOResult <> 0 Then ;
    DlgDir := S;
  End;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  StartDir := WorkDir;
  { CD-ROM (lecture seule) : le disque virtuel D: pour les fichiers de travail }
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
  { les exemples l'emportent sur le dossier memorise au lancement sans fichier }
  If S <> '' Then DlgDir := S;
  If DlgDir <> '' Then FirstOpen := False;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('COBOLDEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBOPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBINPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBOPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBLIST'), LongInt(@ListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBINFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBCOMP'), LongInt(@CompProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CBFIND'), LongInt(@FindProc), 0, 0);
  { memoire partagee de la progression de COBOLC (/PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZCOBC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\ZCOBC.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0; InfoFr := 0; AboutFr := 0; OptFr := 0; FindFr := 0; DlgFr := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('COBOLDEV'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MenuStates;
  { position : celle de COBOLDEV.INI (ramenee dans l'ecran), sinon tout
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
  { fichiers et projets de la ligne de commande, sinon un document vide }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S <> '') And (S[1] <> '/') Then OpenAny(S);
  End;
  If NZ = 0 Then If NewDoc >= 0 Then ;
  If FindCobc = '' Then
    StatusMsg := Acc('Attention : COBOLC.EXE introuvable (ni dans C:\, ni ^a c^ot^e de COBOLDEV.EXE, ni dans le PATH)');
  MenuStates;
  UpdateWinMenu;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
